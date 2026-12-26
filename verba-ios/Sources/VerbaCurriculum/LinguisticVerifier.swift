import Foundation
import VerbaCore

// MARK: - Verification Issues & Results

/// Snapshot of learner mastery supplied to `LinguisticVerifier` for deterministic `i+1` gating.
public struct LearnerMasterySnapshot: Codable, Hashable, Sendable {
    public let language: EFIGSLanguage
    public let cefrLevel: CEFRLevel
    public let knownLemmas: Set<String>

    public init(language: EFIGSLanguage, cefrLevel: CEFRLevel, knownLemmas: Set<String>) {
        self.language = language
        self.cefrLevel = cefrLevel
        self.knownLemmas = Set(knownLemmas.map { $0.lowercased() })
    }
}

/// Concrete rule failure detected by the deterministic neuro-symbolic verifier.
public enum VerificationIssue: Equatable, Hashable, Sendable, CustomStringConvertible {
    case emptyUtterance
    case unknownSurfaceForm(token: String)
    case missingCanonicalIPA(token: String)
    case insufficientKnownRatio(actual: Double, required: Double, unknownLemmas: [String])
    case tooManyNewLemmas(count: Int, maxAllowed: Int, newLemmas: [String])
    case invalidSceneReference(sceneID: String)
    case identicalContrastSentences
    case exceededWordBudget(count: Int, maxWords: Int)

    public var description: String {
        switch self {
        case .emptyUtterance:
            "Utterance contains no verifiable lexical tokens."
        case .unknownSurfaceForm(let token):
            "Surface form '\(token)' is not in the verified EFIGS inflection table."
        case .missingCanonicalIPA(let token):
            "Token '\(token)' is missing canonical IPA for local TruAccent alignment."
        case .insufficientKnownRatio(let actual, let required, let unknown):
            "Known lemma ratio \(String(format: "%.2f", actual)) is below \(String(format: "%.2f", required)) (unknown: \(unknown.joined(separator: ", ")))."
        case .tooManyNewLemmas(let count, let maxAllowed, let newLemmas):
            "Found \(count) new lemmas (max \(maxAllowed) for i+1): \(newLemmas.joined(separator: ", "))."
        case .invalidSceneReference(let sceneID):
            "Scene ID '\(sceneID)' does not exist in the curated Scene Graph."
        case .identicalContrastSentences:
            "Minimal-pair contrast sentences A and B must differ by at least one grammar feature."
        case .exceededWordBudget(let count, let maxWords):
            "Text has \(count) words, exceeding the \(maxWords)-word micro-hint budget."
        }
    }
}

/// Output of verifying a single AI-generated target-language utterance.
public struct SentenceVerificationResult: Sendable, Equatable {
    public let isValid: Bool
    public let knownLemmaRatio: Double
    public let resolvedLemmas: [String]
    public let newLemmas: [String]
    public let detectedLiaisonPairs: [(String, String)]
    public let verifiedSentence: VerifiedSentence?
    public let issues: [VerificationIssue]

    public static func == (lhs: SentenceVerificationResult, rhs: SentenceVerificationResult) -> Bool {
        lhs.isValid == rhs.isValid
            && abs(lhs.knownLemmaRatio - rhs.knownLemmaRatio) < 1e-9
            && lhs.resolvedLemmas == rhs.resolvedLemmas
            && lhs.newLemmas == rhs.newLemmas
            && lhs.verifiedSentence == rhs.verifiedSentence
            && lhs.issues == rhs.issues
    }
}

/// Output of verifying a 2-card Contrast Repair Drill from `FoundationModels`.
public struct ContrastRepairVerificationResult: Sendable, Equatable {
    public let isValid: Bool
    public let sentenceA: SentenceVerificationResult
    public let sentenceB: SentenceVerificationResult
    public let issues: [VerificationIssue]
}

// MARK: - Deterministic Neuro-Symbolic Linguistic Verifier

/// Sits strictly between iOS 26 `FoundationModels` output and the SwiftUI layer.
/// Guarantees that the 3B on-device model can NEVER surface hallucinated conjugations,
/// out-of-band vocabulary exceeding `i+1` (≥ 85% known lemmas), invalid scene IDs,
/// or sentences lacking canonical IPA / French liaison tokens.
public struct LinguisticVerifier: Sendable {
    private let repository: any SceneGraphRepository
    /// Minimum fraction of lemmas already mastered by the learner (`0.85` = 85% known).
    public let defaultMinKnownRatio: Double
    /// Maximum unseen lemmas tolerated in a single `i+1` sentence.
    public let defaultMaxNewLemmas: Int

    public init(
        repository: any SceneGraphRepository,
        defaultMinKnownRatio: Double = 0.85,
        defaultMaxNewLemmas: Int = 1
    ) {
        self.repository = repository
        self.defaultMinKnownRatio = defaultMinKnownRatio
        self.defaultMaxNewLemmas = defaultMaxNewLemmas
    }

    // MARK: Sentence Verification

    public func verifySentence(
        _ rawText: String,
        language: EFIGSLanguage,
        dialect: EFIGSDialect,
        mastery: LearnerMasterySnapshot,
        minKnownRatio: Double? = nil,
        maxNewLemmas: Int? = nil,
        contrastAxes: [ContrastAxis] = []
    ) async throws -> SentenceVerificationResult {
        let tokens = tokenize(rawText, language: language)
        guard !tokens.isEmpty else {
            return SentenceVerificationResult(
                isValid: false,
                knownLemmaRatio: 0.0,
                resolvedLemmas: [],
                newLemmas: [],
                detectedLiaisonPairs: [],
                verifiedSentence: nil,
                issues: [.emptyUtterance]
            )
        }

        let requiredRatio = minKnownRatio ?? defaultMinKnownRatio
        let allowedNew = maxNewLemmas ?? defaultMaxNewLemmas

        var issues: [VerificationIssue] = []
        var resolvedRecords: [(token: String, record: InflectionRecord)] = []
        var resolvedLemmas: [String] = []

        for token in tokens {
            guard let record = try await repository.lookupInflection(surfaceForm: token, language: language) else {
                issues.append(.unknownSurfaceForm(token: token))
                continue
            }
            let ipa = record.ipa(for: dialect).trimmingCharacters(in: .whitespacesAndNewlines)
            if ipa.isEmpty {
                issues.append(.missingCanonicalIPA(token: token))
            }
            resolvedRecords.append((token, record))
            resolvedLemmas.append(record.lemma.lowercased())
        }

        // Compute i+1 known-lemma ratio over unique lemmas.
        let uniqueLemmas = Array(Set(resolvedLemmas)).sorted()
        let knownCount = uniqueLemmas.filter { mastery.knownLemmas.contains($0) }.count
        let newLemmas = uniqueLemmas.filter { !mastery.knownLemmas.contains($0) }
        let knownRatio = uniqueLemmas.isEmpty ? 0.0 : Double(knownCount) / Double(uniqueLemmas.count)

        if !uniqueLemmas.isEmpty && knownRatio < requiredRatio {
            issues.append(.insufficientKnownRatio(actual: knownRatio, required: requiredRatio, unknownLemmas: newLemmas))
        }
        if newLemmas.count > allowedNew {
            issues.append(.tooManyNewLemmas(count: newLemmas.count, maxAllowed: allowedNew, newLemmas: newLemmas))
        }

        // Assemble canonical IPA tokens including French mandatory liaison and German final devoicing metadata.
        let (ipaTokens, ipaString, liaisonPairs) = buildIPASequence(
            from: resolvedRecords,
            language: language,
            dialect: dialect
        )

        let isValid = issues.isEmpty
        let verifiedSentence: VerifiedSentence? = isValid
            ? VerifiedSentence(
                id: "ver_\(UUID().uuidString.prefix(8))",
                language: language,
                dialect: dialect,
                text: rawText.trimmingCharacters(in: .whitespacesAndNewlines),
                cefrLevel: mastery.cefrLevel,
                lemmas: resolvedLemmas,
                ipaTokens: ipaTokens,
                ipaTranscription: "/\(ipaString)/",
                contrastAxes: contrastAxes,
                primaryGender: resolvedRecords.compactMap { $0.record.gender }.first,
                germanCase: resolvedRecords.compactMap { $0.record.germanCase }.first
            )
            : nil

        return SentenceVerificationResult(
            isValid: isValid,
            knownLemmaRatio: knownRatio,
            resolvedLemmas: resolvedLemmas,
            newLemmas: newLemmas,
            detectedLiaisonPairs: liaisonPairs,
            verifiedSentence: verifiedSentence,
            issues: issues
        )
    }

    // MARK: Contrast Repair Drill Verification

    public func verifyContrastRepair(
        sentenceA: String,
        sceneAId: String,
        sentenceB: String,
        sceneBId: String,
        microHint: String,
        language: EFIGSLanguage,
        dialect: EFIGSDialect,
        mastery: LearnerMasterySnapshot,
        contrastAxis: ContrastAxis
    ) async throws -> ContrastRepairVerificationResult {
        async let checkA = verifySentence(
            sentenceA,
            language: language,
            dialect: dialect,
            mastery: mastery,
            contrastAxes: [contrastAxis]
        )
        async let checkB = verifySentence(
            sentenceB,
            language: language,
            dialect: dialect,
            mastery: mastery,
            contrastAxes: [contrastAxis]
        )
        async let sceneA = repository.scene(id: sceneAId)
        async let sceneB = repository.scene(id: sceneBId)

        let (resA, resB, foundSceneA, foundSceneB) = try await (checkA, checkB, sceneA, sceneB)
        var issues = resA.issues + resB.issues

        if foundSceneA == nil {
            issues.append(.invalidSceneReference(sceneID: sceneAId))
        }
        if foundSceneB == nil {
            issues.append(.invalidSceneReference(sceneID: sceneBId))
        }
        if sentenceA.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
            == sentenceB.trimmingCharacters(in: .whitespacesAndNewlines).lowercased() {
            issues.append(.identicalContrastSentences)
        }

        let hintWordCount = tokenize(microHint, language: language).count
        if hintWordCount > 14 {
            issues.append(.exceededWordBudget(count: hintWordCount, maxWords: 14))
        }

        return ContrastRepairVerificationResult(
            isValid: issues.isEmpty,
            sentenceA: resA,
            sentenceB: resB,
            issues: issues
        )
    }

    // MARK: Milestone Roleplay Verification

    public func verifyMilestoneReply(
        spokenReply: String,
        nextSceneId: String,
        validSceneIDs: Set<String>,
        language: EFIGSLanguage,
        dialect: EFIGSDialect,
        mastery: LearnerMasterySnapshot
    ) async throws -> SentenceVerificationResult {
        var result = try await verifySentence(
            spokenReply,
            language: language,
            dialect: dialect,
            mastery: mastery
        )
        if !validSceneIDs.isEmpty && !validSceneIDs.contains(nextSceneId) {
            let updatedIssues = result.issues + [.invalidSceneReference(sceneID: nextSceneId)]
            result = SentenceVerificationResult(
                isValid: false,
                knownLemmaRatio: result.knownLemmaRatio,
                resolvedLemmas: result.resolvedLemmas,
                newLemmas: result.newLemmas,
                detectedLiaisonPairs: result.detectedLiaisonPairs,
                verifiedSentence: nil,
                issues: updatedIssues
            )
        }
        return result
    }

    // MARK: EFIGS Tokenization & Phonological Assembly

    /// Splits an EFIGS utterance into lowercase lexical tokens, preserving French/Italian elisions (`l'ami` -> `["l", "ami"]`).
    public func tokenize(_ text: String, language: EFIGSLanguage) -> [String] {
        // Normalize curly apostrophes and Spanish inverted punctuation.
        let normalized = text
            .replacingOccurrences(of: "’", with: "'")
            .replacingOccurrences(of: "¿", with: " ")
            .replacingOccurrences(of: "¡", with: " ")

        let separators = CharacterSet.whitespacesAndNewlines
            .union(.punctuationCharacters)
            .subtracting(CharacterSet(charactersIn: "'"))

        var output: [String] = []
        for rawChunk in normalized.components(separatedBy: separators) where !rawChunk.isEmpty {
            if (language == .french || language == .italian), rawChunk.contains("'") {
                let parts = rawChunk.split(separator: "'").map { String($0).lowercased() }
                output.append(contentsOf: parts.filter { !$0.isEmpty })
            } else {
                let cleaned = rawChunk.trimmingCharacters(in: CharacterSet(charactersIn: "'")).lowercased()
                if !cleaned.isEmpty {
                    output.append(cleaned)
                }
            }
        }
        return output
    }

    private func buildIPASequence(
        from records: [(token: String, record: InflectionRecord)],
        language: EFIGSLanguage,
        dialect: EFIGSDialect
    ) -> ([IPAPhonemeToken], String, [(String, String)]) {
        var tokens: [IPAPhonemeToken] = []
        var transcriptionChunks: [String] = []
        var liaisonPairs: [(String, String)] = []
        var syllableCursor = 0

        for (wordIndex, item) in records.enumerated() {
            let wordIPA = item.record.ipa(for: dialect)
            transcriptionChunks.append(wordIPA)

            let parsedSymbols = splitIPASymbols(wordIPA)
            var nextIsPrimaryStress = false

            for (symIdx, symbol) in parsedSymbols.enumerated() {
                if symbol == "ˈ" {
                    nextIsPrimaryStress = true
                    continue
                }
                if symbol == "." || symbol == "ˌ" {
                    syllableCursor += 1
                    continue
                }

                let isLastInWord = (symIdx == parsedSymbols.count - 1)
                let durationClass: PhonemeDurationClass
                if item.record.hasGeminate && isGeminateSymbol(symbol, in: wordIPA) {
                    durationClass = .geminateConsonant
                } else if symbol.hasSuffix("ː") {
                    durationClass = .longVowel
                } else {
                    durationClass = .normal
                }

                let token = IPAPhonemeToken(
                    id: "w\(wordIndex)_p\(symIdx)",
                    symbol: symbol,
                    wordIndex: wordIndex,
                    syllableIndex: syllableCursor,
                    durationClass: durationClass,
                    stress: nextIsPrimaryStress ? .primary : .unstressed,
                    isLiaisonSegment: false,
                    isFinalDevoiced: item.record.hasFinalDevoicing && isLastInWord
                )
                tokens.append(token)
                nextIsPrimaryStress = false
            }

            // French mandatory liaison check (e.g. "les" + "amis" -> inserts liaison /z/).
            if dialect.phonologicalProfile.hasLiaison,
               item.record.triggersLiaison,
               let liaisonC = item.record.liaisonConsonant,
               wordIndex + 1 < records.count {
                let nextWord = records[wordIndex + 1]
                if startsWithVowelSound(nextWord.record.ipa(for: dialect)) {
                    liaisonPairs.append((item.token, nextWord.token))
                    tokens.append(
                        IPAPhonemeToken(
                            id: "w\(wordIndex)_liaison",
                            symbol: liaisonC,
                            wordIndex: wordIndex,
                            syllableIndex: syllableCursor + 1,
                            isLiaisonSegment: true
                        )
                    )
                    transcriptionChunks[transcriptionChunks.count - 1] += "‿\(liaisonC)"
                }
            }

            syllableCursor += 1
        }

        return (tokens, transcriptionChunks.joined(separator: " "), liaisonPairs)
    }

    private func splitIPASymbols(_ ipa: String) -> [String] {
        // Groups base IPA scalar with combining nasal tilde (̃) or length mark (ː).
        var result: [String] = []
        for ch in ipa {
            if (ch == "ː" || ch == "\u{0303}" || ch == "\u{032F}"), let last = result.popLast() {
                result.append(last + String(ch))
            } else {
                result.append(String(ch))
            }
        }
        return result
    }

    private func startsWithVowelSound(_ ipa: String) -> Bool {
        let vowels: Set<Character> = ["a", "ɑ", "e", "ɛ", "i", "o", "ɔ", "u", "y", "ø", "œ", "ə", "ɪ", "ʊ", "æ"]
        let cleaned = ipa.replacingOccurrences(of: "ˈ", with: "").replacingOccurrences(of: "ˌ", with: "")
        guard let first = cleaned.first else { return false }
        return vowels.contains(first)
    }

    private func isGeminateSymbol(_ symbol: String, in wordIPA: String) -> Bool {
        guard let scalar = symbol.first, symbol.count == 1 else { return false }
        return wordIPA.contains("\(scalar).\(scalar)") || wordIPA.contains("\(scalar)\(scalar)")
    }
}
