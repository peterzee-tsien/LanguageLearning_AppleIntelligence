import Foundation
import VerbaCore
import VerbaCurriculum
#if canImport(FoundationModels)
import FoundationModels
#endif

// MARK: - Compact Tool Budget Helper

/// Strictly caps JSON payloads returned to `FoundationModels` under ~160 tokens (~620 chars)
/// so tool calls never blow through Apple's 4,096-token on-device context window.
enum ToolPayloadBudget {
    static let maxCharacters = 620

    static func encodeCompact<T: Encodable>(_ value: T) -> String {
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.sortedKeys]
        guard let data = try? encoder.encode(value),
              let raw = String(data: data, encoding: .utf8) else {
            return "{}"
        }
        if raw.count <= maxCharacters {
            return raw
        }
        return String(raw.prefix(maxCharacters - 3)) + "..."
    }
}

// MARK: - FoundationModels.Tool Implementations

#if canImport(FoundationModels)

/// 1. Tool bridging `FoundationModels` directly to the local SQLite Scene Graph.
/// Keeps response strictly under 180 tokens (`pairs.compactJSON`).
public struct SceneGraphTool: Tool, Sendable {
    public let name = "fetchMinimalPairScenes"
    public let description = "Finds curated visual scene IDs contrasting one grammar feature (gender, number, case_motion, verb_tense, preposition)."

    @Generable
    public struct Arguments: Sendable {
        @Guide(description: "Grammar contrast axis: gender, number, case_motion, verb_tense, preposition, or phoneme.")
        public let contrastAxis: String

        @Guide(description: "Core concept keyword in English, e.g. 'eat', 'park', 'apple', 'cup'.")
        public let concept: String
    }

    private let repository: any SceneGraphRepository
    private let language: EFIGSLanguage

    public init(repository: any SceneGraphRepository, language: EFIGSLanguage) {
        self.repository = repository
        self.language = language
    }

    public func call(arguments: Arguments) async throws -> String {
        let pairs = try await repository.findMinimalPairs(
            axis: arguments.contrastAxis,
            concept: arguments.concept,
            language: language,
            limit: 4
        )
        return pairs.compactJSON
    }
}

/// 2. Tool grounding `FoundationModels` in verified EFIGS lemmas, grammatical genders, and inflections
/// so the 3B model never invents unverified conjugations or wrong articles.
public struct LexiconLookupTool: Tool, Sendable {
    public let name = "lookupVerifiedLexicon"
    public let description = "Looks up verified EFIGS lemmas, grammatical genders, and allowed inflected forms."

    @Generable
    public struct Arguments: Sendable {
        @Guide(description: "English concept or target-language lemma to look up (single word).")
        public let query: String
    }

    private struct CompactLexiconItem: Codable {
        let lemma: String
        let pos: String
        let gender: String?
        let forms: [String]
    }

    private let repository: any SceneGraphRepository
    private let language: EFIGSLanguage

    public init(repository: any SceneGraphRepository, language: EFIGSLanguage) {
        self.repository = repository
        self.language = language
    }

    public func call(arguments: Arguments) async throws -> String {
        let entries = try await repository.lookupLexicon(query: arguments.query, language: language)
        var compact: [CompactLexiconItem] = []
        for entry in entries.prefix(3) {
            let inflections = try await repository.inflections(forLemma: entry.lemma, language: language)
            let surfaceForms = Array(Set(inflections.map(\.surfaceForm))).sorted().prefix(5)
            compact.append(
                CompactLexiconItem(
                    lemma: entry.lemma,
                    pos: entry.partOfSpeech.rawValue,
                    gender: entry.gender?.shortCode,
                    forms: Array(surfaceForms)
                )
            )
        }
        return ToolPayloadBudget.encodeCompact(compact)
    }
}

/// 3. Tool exposing a tiny snapshot of the learner's FSRS mastery state so `FoundationModels`
/// respects `i+1` boundaries and prioritizes overdue grammar or phoneme contrasts.
public struct LearnerMasteryTool: Tool, Sendable {
    public let name = "fetchLearnerMastery"
    public let description = "Returns the learner's CEFR band, sample known lemmas, and top due grammar/phoneme nodes."

    @Generable
    public struct Arguments: Sendable {
        @Guide(description: "Dimension to inspect: lexical, morphosyntax, or phoneme.")
        public let dimension: String
    }

    private struct CompactMasteryPayload: Codable {
        let lang: String
        let cefr: String
        let knownCount: Int
        let knownSample: [String]
        let dueFocus: [String]
    }

    private let fsrsStore: MultiDimensionalFSRSStore
    private let language: EFIGSLanguage
    private let cefrLevel: CEFRLevel

    public init(
        fsrsStore: MultiDimensionalFSRSStore,
        language: EFIGSLanguage,
        cefrLevel: CEFRLevel
    ) {
        self.fsrsStore = fsrsStore
        self.language = language
        self.cefrLevel = cefrLevel
    }

    public func call(arguments: Arguments) async throws -> String {
        let dim = KnowledgeDimension(rawValue: arguments.dimension) ?? .morphosyntax
        let known = await fsrsStore.masteredLemmas(for: language)
        let weakest = await fsrsStore.weakestNodes(language: language, dimension: dim, limit: 4)
        let payload = CompactMasteryPayload(
            lang: language.rawValue,
            cefr: cefrLevel.rawValue,
            knownCount: known.count,
            knownSample: Array(known.sorted().prefix(18)),
            dueFocus: weakest.map(\.nodeID.key)
        )
        return ToolPayloadBudget.encodeCompact(payload)
    }
}

#endif
