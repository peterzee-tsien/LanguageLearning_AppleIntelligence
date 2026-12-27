import Foundation
import VerbaCore
#if canImport(GRDB)
import GRDB
#endif

// MARK: - Scene Graph & Lexicon Models

/// A curated AVIF visual scene from the shared EFIGS scene bank (~4,000 scenes) or a per-language cultural pack.
public struct SceneAsset: Identifiable, Codable, Hashable, Sendable {
    public let id: String
    /// Language-neutral semantic concept key, e.g. "eat_apple", "park_motion_into", "cat_on_table".
    public let conceptKey: String
    /// Relative path inside the `BackgroundAssets` core pack or per-language bundle.
    public let avifResourcePath: String
    /// Short verified captions per EFIGS language (used for compact tool context).
    public let captionsByLanguage: [EFIGSLanguage: String]
    /// Contrastive grammar tags indexed for minimal-pair lookup (e.g. `.caseMotion: "accusative_motion"`).
    public let contrastTags: [ContrastAxis: String]
    /// True if the scene comes from a per-language cultural pack (e.g. Parisian boulangerie, Milan espresso bar).
    public let isCulturalAsset: Bool
    /// Dominant color tags for Camera Immersion matching.
    public let dominantColors: [String]
    /// Spatial relation keywords (e.g. "on_top_of", "next_to") for Camera Immersion matching.
    public let spatialTags: [String]

    public init(
        id: String,
        conceptKey: String,
        avifResourcePath: String,
        captionsByLanguage: [EFIGSLanguage: String] = [:],
        contrastTags: [ContrastAxis: String] = [:],
        isCulturalAsset: Bool = false,
        dominantColors: [String] = [],
        spatialTags: [String] = []
    ) {
        self.id = id
        self.conceptKey = conceptKey
        self.avifResourcePath = avifResourcePath
        self.captionsByLanguage = captionsByLanguage
        self.contrastTags = contrastTags
        self.isCulturalAsset = isCulturalAsset
        self.dominantColors = dominantColors
        self.spatialTags = spatialTags
    }
}

/// One card slot inside a 2×2 (or 2-card repair) Rosetta-style minimal-pair immersion grid.
public struct MinimalPairSlot: Identifiable, Codable, Hashable, Sendable {
    public var id: String { "\(scene.id)::\(sentence.id)" }
    public let scene: SceneAsset
    public let sentence: VerifiedSentence
    /// Value along the grid's `contrastAxis` (e.g. "singular" vs "plural", "dative_location" vs "accusative_motion").
    public let contrastValue: String

    public init(scene: SceneAsset, sentence: VerifiedSentence, contrastValue: String) {
        self.scene = scene
        self.sentence = sentence
        self.contrastValue = contrastValue
    }
}

/// A 2×2 (or 2-card) minimal-pair immersion grid contrasting one target grammar or semantic feature.
public struct MinimalPairGrid: Identifiable, Codable, Hashable, Sendable {
    public let id: String
    public let language: EFIGSLanguage
    public let dialect: EFIGSDialect
    public let contrastAxis: ContrastAxis
    public let cefrLevel: CEFRLevel
    public let slots: [MinimalPairSlot]
    /// Index into `slots` matching the spoken/prompted target sentence.
    public let targetSlotIndex: Int
    /// Target-language hint shown at Hint Ladder Step 2 (never an L1 translation).
    public let targetLanguageHint: String

    public init(
        id: String,
        language: EFIGSLanguage,
        dialect: EFIGSDialect,
        contrastAxis: ContrastAxis,
        cefrLevel: CEFRLevel,
        slots: [MinimalPairSlot],
        targetSlotIndex: Int,
        targetLanguageHint: String
    ) {
        self.id = id
        self.language = language
        self.dialect = dialect
        self.contrastAxis = contrastAxis
        self.cefrLevel = cefrLevel
        self.slots = slots
        self.targetSlotIndex = targetSlotIndex
        self.targetLanguageHint = targetLanguageHint
    }

    public var targetSlot: MinimalPairSlot? {
        guard slots.indices.contains(targetSlotIndex) else { return nil }
        return slots[targetSlotIndex]
    }
}

/// Grammatical part-of-speech classification for verified lexicon entries.
public enum PartOfSpeech: String, Codable, Hashable, Sendable {
    case noun
    case verb
    case adjective
    case adverb
    case determiner
    case pronoun
    case preposition
    case conjunction
    case interjection
    case numeral
}

/// Verified lemma record stored in the per-language SQLite kernel (CEFR A1–B2).
public struct LexiconEntry: Identifiable, Codable, Hashable, Sendable {
    public let id: String
    public let language: EFIGSLanguage
    public let lemma: String
    public let partOfSpeech: PartOfSpeech
    public let cefrLevel: CEFRLevel
    public let gender: GrammaticalGender?
    /// Canonical broad IPA for the citation form.
    public let canonicalIPA: String
    /// Optional dialect-specific IPA overrides (e.g. `es-ES` /θ/ vs `es-MX` /s/, `en-GB` non-rhotic).
    public let dialectIPA: [EFIGSDialect: String]
    /// True if this French determiner/pronoun/adjective triggers mandatory liaison before a vowel-initial word.
    public let triggersLiaison: Bool
    /// Liaison consonant added before a vowel-initial word (e.g. "z" for *les*, "n" for *un*, "t" for *petit*).
    public let liaisonConsonant: String?
    /// Short English gloss (reserved exclusively for Emergency Peek & tool grounding).
    public let englishGloss: String
    public let frequencyRank: Int

    public init(
        id: String,
        language: EFIGSLanguage,
        lemma: String,
        partOfSpeech: PartOfSpeech,
        cefrLevel: CEFRLevel,
        gender: GrammaticalGender? = nil,
        canonicalIPA: String,
        dialectIPA: [EFIGSDialect: String] = [:],
        triggersLiaison: Bool = false,
        liaisonConsonant: String? = nil,
        englishGloss: String,
        frequencyRank: Int = 500
    ) {
        self.id = id
        self.language = language
        self.lemma = lemma
        self.partOfSpeech = partOfSpeech
        self.cefrLevel = cefrLevel
        self.gender = gender
        self.canonicalIPA = canonicalIPA
        self.dialectIPA = dialectIPA
        self.triggersLiaison = triggersLiaison
        self.liaisonConsonant = liaisonConsonant
        self.englishGloss = englishGloss
        self.frequencyRank = frequencyRank
    }

    public func ipa(for dialect: EFIGSDialect) -> String {
        dialectIPA[dialect] ?? canonicalIPA
    }
}

/// Verified surface form mapping a conjugated/declined token back to its lemma, features, and IPA.
public struct InflectionRecord: Identifiable, Codable, Hashable, Sendable {
    public let id: String
    public let language: EFIGSLanguage
    public let lemma: String
    /// Lowercased normalized surface form (e.g. "mangent", "den", "palla", "comí").
    public let surfaceForm: String
    public let partOfSpeech: PartOfSpeech
    public let gender: GrammaticalGender?
    public let germanCase: GermanCase?
    public let number: GrammaticalNumber?
    public let tense: String?
    public let person: String?
    public let canonicalIPA: String
    public let dialectIPA: [EFIGSDialect: String]
    public let hasFinalDevoicing: Bool
    public let hasGeminate: Bool
    public let triggersLiaison: Bool
    public let liaisonConsonant: String?

    public init(
        id: String,
        language: EFIGSLanguage,
        lemma: String,
        surfaceForm: String,
        partOfSpeech: PartOfSpeech,
        gender: GrammaticalGender? = nil,
        germanCase: GermanCase? = nil,
        number: GrammaticalNumber? = nil,
        tense: String? = nil,
        person: String? = nil,
        canonicalIPA: String,
        dialectIPA: [EFIGSDialect: String] = [:],
        hasFinalDevoicing: Bool = false,
        hasGeminate: Bool = false,
        triggersLiaison: Bool = false,
        liaisonConsonant: String? = nil
    ) {
        self.id = id
        self.language = language
        self.lemma = lemma
        self.surfaceForm = surfaceForm.lowercased()
        self.partOfSpeech = partOfSpeech
        self.gender = gender
        self.germanCase = germanCase
        self.number = number
        self.tense = tense
        self.person = person
        self.canonicalIPA = canonicalIPA
        self.dialectIPA = dialectIPA
        self.hasFinalDevoicing = hasFinalDevoicing
        self.hasGeminate = hasGeminate
        self.triggersLiaison = triggersLiaison
        self.liaisonConsonant = liaisonConsonant
    }

    public func ipa(for dialect: EFIGSDialect) -> String {
        dialectIPA[dialect] ?? canonicalIPA
    }
}

// MARK: - Compact Tool Payloads (< 180 Tokens for 4K FoundationModels Budget)

/// Minimal-footprint scene summary returned by `SceneGraphTool` to preserve the 4,096-token budget.
public struct MinimalPairCandidate: Codable, Hashable, Sendable {
    public let id: String
    public let tag: String
    public let caption: String

    public init(id: String, tag: String, caption: String) {
        self.id = id
        self.tag = tag
        self.caption = caption
    }
}

public extension Array where Element == MinimalPairCandidate {
    /// Serializes candidates into compact JSON capped strictly under 620 UTF-8 characters (~155 tokens).
    var compactJSON: String {
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.sortedKeys]
        guard let data = try? encoder.encode(self),
              let json = String(data: data, encoding: .utf8) else {
            return "[]"
        }
        if json.count <= 620 {
            return json
        }
        // Gracefully trim trailing items if payload risks exceeding the 180-token tool budget.
        var trimmed = self
        while trimmed.count > 1 {
            trimmed.removeLast()
            if let d = try? encoder.encode(trimmed),
               let s = String(data: d, encoding: .utf8),
               s.count <= 620 {
                return s
            }
        }
        return String(json.prefix(620))
    }
}

/// Deterministic fallback drill template returned when `FoundationModels` is unavailable or fails verification.
public struct FallbackRepairTemplate: Codable, Hashable, Sendable {
    public let sentenceA: String
    public let sceneAId: String
    public let sentenceB: String
    public let sceneBId: String
    public let microHint: String

    public init(
        sentenceA: String,
        sceneAId: String,
        sentenceB: String,
        sceneBId: String,
        microHint: String
    ) {
        self.sentenceA = sentenceA
        self.sceneAId = sceneAId
        self.sentenceB = sentenceB
        self.sceneBId = sceneBId
        self.microHint = microHint
    }
}

// MARK: - SceneGraphRepository Protocol

/// Async, `Sendable` data access contract bridging `GRDB` SQLite kernels to `LinguisticVerifier`,
/// `FoundationModels` tools, `CameraImmersionPipeline`, and SwiftUI views.
public protocol SceneGraphRepository: Sendable {
    func findMinimalPairs(
        axis: String,
        concept: String,
        language: EFIGSLanguage,
        limit: Int
    ) async throws -> [MinimalPairCandidate]

    func scene(id: String) async throws -> SceneAsset?

    func scenes(matchingConcepts concepts: [String], limit: Int) async throws -> [SceneAsset]

    func lookupLexicon(query: String, language: EFIGSLanguage) async throws -> [LexiconEntry]

    func lookupInflection(surfaceForm: String, language: EFIGSLanguage) async throws -> InflectionRecord?

    func inflections(forLemma lemma: String, language: EFIGSLanguage) async throws -> [InflectionRecord]

    func fallbackRepairTemplate(
        axis: ContrastAxis,
        language: EFIGSLanguage,
        dialect: EFIGSDialect
    ) async throws -> FallbackRepairTemplate
}

// MARK: - GRDB SQLite Implementation Outline

#if canImport(GRDB)
/// Production SQLite/GRDB repository reading the shared EFIGS scene graph and per-language kernels
/// in WAL mode with zero blocking on the main actor.
public final class GRDBSceneGraphRepository: SceneGraphRepository, @unchecked Sendable {
    private let dbPool: DatabasePool

    public init(databasePath: String) throws {
        var config = Configuration()
        config.prepareDatabase { db in
            try db.execute(sql: "PRAGMA foreign_keys = ON")
            try db.execute(sql: "PRAGMA cache_size = -16000") // ~16 MB page cache
        }
        self.dbPool = try DatabasePool(path: databasePath, configuration: config)
        try Self.migrator.migrate(dbPool)
    }

    public static var migrator: DatabaseMigrator {
        var migrator = DatabaseMigrator()
        migrator.registerMigration("v1_efigs_scene_graph_and_lexicon") { db in
            try db.create(table: "scene_assets", ifNotExists: true) { t in
                t.column("id", .text).primaryKey()
                t.column("concept_key", .text).notNull().indexed()
                t.column("avif_resource_path", .text).notNull()
                t.column("captions_json", .text).notNull()
                t.column("contrast_tags_json", .text).notNull()
                t.column("is_cultural_asset", .boolean).notNull().defaults(to: false)
                t.column("dominant_colors_json", .text).notNull().defaults(to: "[]")
                t.column("spatial_tags_json", .text).notNull().defaults(to: "[]")
            }

            try db.create(table: "lexicon_entries", ifNotExists: true) { t in
                t.column("id", .text).primaryKey()
                t.column("language", .text).notNull().indexed()
                t.column("lemma", .text).notNull().indexed()
                t.column("part_of_speech", .text).notNull()
                t.column("cefr_level", .text).notNull()
                t.column("gender", .text)
                t.column("canonical_ipa", .text).notNull()
                t.column("dialect_ipa_json", .text).notNull().defaults(to: "{}")
                t.column("triggers_liaison", .boolean).notNull().defaults(to: false)
                t.column("liaison_consonant", .text)
                t.column("english_gloss", .text).notNull().indexed()
                t.column("frequency_rank", .integer).notNull().defaults(to: 500)
            }

            try db.create(table: "inflection_records", ifNotExists: true) { t in
                t.column("id", .text).primaryKey()
                t.column("language", .text).notNull()
                t.column("lemma", .text).notNull()
                t.column("surface_form", .text).notNull()
                t.column("part_of_speech", .text).notNull()
                t.column("gender", .text)
                t.column("german_case", .text)
                t.column("number", .text)
                t.column("tense", .text)
                t.column("person", .text)
                t.column("canonical_ipa", .text).notNull()
                t.column("dialect_ipa_json", .text).notNull().defaults(to: "{}")
                t.column("has_final_devoicing", .boolean).notNull().defaults(to: false)
                t.column("has_geminate", .boolean).notNull().defaults(to: false)
                t.column("triggers_liaison", .boolean).notNull().defaults(to: false)
                t.column("liaison_consonant", .text)
            }
            try db.create(
                index: "idx_inflections_lang_surface",
                on: "inflection_records",
                columns: ["language", "surface_form"],
                ifNotExists: true
            )
            try db.create(
                index: "idx_inflections_lang_lemma",
                on: "inflection_records",
                columns: ["language", "lemma"],
                ifNotExists: true
            )

            try db.create(table: "fsrs_nodes", ifNotExists: true) { t in
                t.column("node_id", .text).primaryKey()
                t.column("dimension", .text).notNull().indexed()
                t.column("language", .text).notNull().indexed()
                t.column("node_key", .text).notNull()
                t.column("stability", .double).notNull()
                t.column("difficulty", .double).notNull()
                t.column("elapsed_days", .double).notNull()
                t.column("scheduled_days", .double).notNull()
                t.column("reps", .integer).notNull()
                t.column("lapses", .integer).notNull()
                t.column("state", .text).notNull()
                t.column("last_review_date", .datetime)
                t.column("due_date", .datetime).notNull().indexed()
            }
        }
        return migrator
    }

    public func findMinimalPairs(
        axis: String,
        concept: String,
        language: EFIGSLanguage,
        limit: Int
    ) async throws -> [MinimalPairCandidate] {
        let clampedLimit = min(max(limit, 1), 4)
        let conceptPattern = "%\(concept.lowercased())%"
        let axisPattern = "%\"\(axis)\"%"

        return try await dbPool.read { db in
            let rows = try Row.fetchAll(
                db,
                sql: """
                SELECT id, captions_json, contrast_tags_json
                FROM scene_assets
                WHERE LOWER(concept_key) LIKE ? OR contrast_tags_json LIKE ?
                ORDER BY CASE WHEN LOWER(concept_key) LIKE ? THEN 0 ELSE 1 END
                LIMIT ?
                """,
                arguments: [conceptPattern, axisPattern, conceptPattern, clampedLimit]
            )
            let decoder = JSONDecoder()
            return rows.compactMap { row in
                guard let id: String = row["id"],
                      let captionsRaw: String = row["captions_json"],
                      let tagsRaw: String = row["contrast_tags_json"] else {
                    return nil
                }
                let captions = (try? decoder.decode([String: String].self, from: Data(captionsRaw.utf8))) ?? [:]
                let tags = (try? decoder.decode([String: String].self, from: Data(tagsRaw.utf8))) ?? [:]
                let caption = captions[language.rawValue] ?? captions["en"] ?? id
                let tag = tags[axis] ?? tags.values.first ?? axis
                return MinimalPairCandidate(id: id, tag: tag, caption: caption)
            }
        }
    }

    public func scene(id: String) async throws -> SceneAsset? {
        try await dbPool.read { db in
            guard let row = try Row.fetchOne(db, sql: "SELECT * FROM scene_assets WHERE id = ?", arguments: [id]) else {
                return nil
            }
            return Self.decodeScene(row: row)
        }
    }

    public func scenes(matchingConcepts concepts: [String], limit: Int) async throws -> [SceneAsset] {
        guard !concepts.isEmpty else { return [] }
        return try await dbPool.read { db in
            var results: [SceneAsset] = []
            for concept in concepts {
                let pattern = "%\(concept.lowercased())%"
                let rows = try Row.fetchAll(
                    db,
                    sql: "SELECT * FROM scene_assets WHERE LOWER(concept_key) LIKE ? LIMIT ?",
                    arguments: [pattern, limit]
                )
                results.append(contentsOf: rows.compactMap(Self.decodeScene(row:)))
                if results.count >= limit { break }
            }
            return Array(results.prefix(limit))
        }
    }

    public func lookupLexicon(query: String, language: EFIGSLanguage) async throws -> [LexiconEntry] {
        let normalized = query.lowercased().trimmingCharacters(in: .whitespacesAndNewlines)
        return try await dbPool.read { db in
            let rows = try Row.fetchAll(
                db,
                sql: """
                SELECT * FROM lexicon_entries
                WHERE language = ? AND (LOWER(lemma) = ? OR LOWER(english_gloss) LIKE ?)
                ORDER BY frequency_rank ASC
                LIMIT 6
                """,
                arguments: [language.rawValue, normalized, "%\(normalized)%"]
            )
            return rows.compactMap(Self.decodeLexicon(row:))
        }
    }

    public func lookupInflection(surfaceForm: String, language: EFIGSLanguage) async throws -> InflectionRecord? {
        let normalized = surfaceForm.lowercased()
        return try await dbPool.read { db in
            guard let row = try Row.fetchOne(
                db,
                sql: "SELECT * FROM inflection_records WHERE language = ? AND surface_form = ? LIMIT 1",
                arguments: [language.rawValue, normalized]
            ) else {
                return nil
            }
            return Self.decodeInflection(row: row)
        }
    }

    public func inflections(forLemma lemma: String, language: EFIGSLanguage) async throws -> [InflectionRecord] {
        let normalized = lemma.lowercased()
        return try await dbPool.read { db in
            let rows = try Row.fetchAll(
                db,
                sql: "SELECT * FROM inflection_records WHERE language = ? AND LOWER(lemma) = ? LIMIT 12",
                arguments: [language.rawValue, normalized]
            )
            return rows.compactMap(Self.decodeInflection(row:))
        }
    }

    public func fallbackRepairTemplate(
        axis: ContrastAxis,
        language: EFIGSLanguage,
        dialect: EFIGSDialect
    ) async throws -> FallbackRepairTemplate {
        InMemorySceneGraphRepository.defaultFallbackTemplate(axis: axis, language: language)
    }

    private static func decodeScene(row: Row) -> SceneAsset? {
        guard let id: String = row["id"],
              let conceptKey: String = row["concept_key"],
              let avifPath: String = row["avif_resource_path"],
              let captionsRaw: String = row["captions_json"],
              let tagsRaw: String = row["contrast_tags_json"] else {
            return nil
        }
        let decoder = JSONDecoder()
        let rawCaptions = (try? decoder.decode([String: String].self, from: Data(captionsRaw.utf8))) ?? [:]
        var captions: [EFIGSLanguage: String] = [:]
        for (k, v) in rawCaptions {
            if let lang = EFIGSLanguage(rawValue: k) { captions[lang] = v }
        }
        let rawTags = (try? decoder.decode([String: String].self, from: Data(tagsRaw.utf8))) ?? [:]
        var tags: [ContrastAxis: String] = [:]
        for (k, v) in rawTags {
            if let axis = ContrastAxis(rawValue: k) { tags[axis] = v }
        }
        let colors = (try? decoder.decode([String].self, from: Data(((row["dominant_colors_json"] as String?) ?? "[]").utf8))) ?? []
        let spatial = (try? decoder.decode([String].self, from: Data(((row["spatial_tags_json"] as String?) ?? "[]").utf8))) ?? []
        return SceneAsset(
            id: id,
            conceptKey: conceptKey,
            avifResourcePath: avifPath,
            captionsByLanguage: captions,
            contrastTags: tags,
            isCulturalAsset: row["is_cultural_asset"] ?? false,
            dominantColors: colors,
            spatialTags: spatial
        )
    }

    private static func decodeLexicon(row: Row) -> LexiconEntry? {
        guard let id: String = row["id"],
              let langRaw: String = row["language"],
              let language = EFIGSLanguage(rawValue: langRaw),
              let lemma: String = row["lemma"],
              let posRaw: String = row["part_of_speech"],
              let pos = PartOfSpeech(rawValue: posRaw),
              let cefrRaw: String = row["cefr_level"],
              let cefr = CEFRLevel(rawValue: cefrRaw),
              let ipa: String = row["canonical_ipa"],
              let gloss: String = row["english_gloss"] else {
            return nil
        }
        let gender = (row["gender"] as String?).flatMap(GrammaticalGender.init(rawValue:))
        return LexiconEntry(
            id: id,
            language: language,
            lemma: lemma,
            partOfSpeech: pos,
            cefrLevel: cefr,
            gender: gender,
            canonicalIPA: ipa,
            triggersLiaison: row["triggers_liaison"] ?? false,
            liaisonConsonant: row["liaison_consonant"],
            englishGloss: gloss,
            frequencyRank: row["frequency_rank"] ?? 500
        )
    }

    private static func decodeInflection(row: Row) -> InflectionRecord? {
        guard let id: String = row["id"],
              let langRaw: String = row["language"],
              let language = EFIGSLanguage(rawValue: langRaw),
              let lemma: String = row["lemma"],
              let surface: String = row["surface_form"],
              let posRaw: String = row["part_of_speech"],
              let pos = PartOfSpeech(rawValue: posRaw),
              let ipa: String = row["canonical_ipa"] else {
            return nil
        }
        return InflectionRecord(
            id: id,
            language: language,
            lemma: lemma,
            surfaceForm: surface,
            partOfSpeech: pos,
            gender: (row["gender"] as String?).flatMap(GrammaticalGender.init(rawValue:)),
            germanCase: (row["german_case"] as String?).flatMap(GermanCase.init(rawValue:)),
            number: (row["number"] as String?).flatMap(GrammaticalNumber.init(rawValue:)),
            tense: row["tense"],
            person: row["person"],
            canonicalIPA: ipa,
            hasFinalDevoicing: row["has_final_devoicing"] ?? false,
            hasGeminate: row["has_geminate"] ?? false,
            triggersLiaison: row["triggers_liaison"] ?? false,
            liaisonConsonant: row["liaison_consonant"]
        )
    }
}
#endif

// MARK: - In-Memory Seeded Repository (Tests, Previews & Offline Simulator)

/// Lightweight actor-backed repository preloaded with curated EFIGS minimal pairs,
/// liaison triggers, Italian geminates, and German case-motion inflections.
public actor InMemorySceneGraphRepository: SceneGraphRepository {
    private var scenesByID: [String: SceneAsset]
    private var lexiconByLang: [EFIGSLanguage: [LexiconEntry]]
    private var inflectionsByKey: [String: InflectionRecord]

    public init(
        scenes: [SceneAsset] = InMemorySceneGraphRepository.seedScenes(),
        lexicon: [LexiconEntry] = InMemorySceneGraphRepository.seedLexicon(),
        inflections: [InflectionRecord] = InMemorySceneGraphRepository.seedInflections()
    ) {
        self.scenesByID = Dictionary(scenes.map { ($0.id, $0) }, uniquingKeysWith: { _, latest in latest })
        self.lexiconByLang = Dictionary(grouping: lexicon, by: \.language)
        self.inflectionsByKey = Dictionary(
            inflections.map { ("\($0.language.rawValue):\($0.surfaceForm.lowercased())", $0) },
            uniquingKeysWith: { _, latest in latest }
        )
    }

    public func findMinimalPairs(
        axis: String,
        concept: String,
        language: EFIGSLanguage,
        limit: Int
    ) async throws -> [MinimalPairCandidate] {
        let lowerConcept = concept.lowercased()
        let matches = scenesByID.values.filter { scene in
            let conceptHit = scene.conceptKey.lowercased().contains(lowerConcept)
            let axisHit = scene.contrastTags.keys.contains { $0.rawValue == axis }
            return conceptHit || axisHit
        }
        .sorted { lhs, rhs in
            let lConcept = lhs.conceptKey.lowercased().contains(lowerConcept)
            let rConcept = rhs.conceptKey.lowercased().contains(lowerConcept)
            if lConcept != rConcept { return lConcept }
            return lhs.id < rhs.id
        }

        return matches.prefix(min(max(limit, 1), 4)).map { scene in
            let tag = scene.contrastTags.first { $0.key.rawValue == axis }?.value
                ?? scene.contrastTags.values.first
                ?? axis
            let caption = scene.captionsByLanguage[language] ?? scene.conceptKey
            return MinimalPairCandidate(id: scene.id, tag: tag, caption: caption)
        }
    }

    public func scene(id: String) async throws -> SceneAsset? {
        scenesByID[id]
    }

    public func scenes(matchingConcepts concepts: [String], limit: Int) async throws -> [SceneAsset] {
        let lower = Set(concepts.map { $0.lowercased() })
        let matched = scenesByID.values.filter { scene in
            lower.contains { scene.conceptKey.lowercased().contains($0) }
        }
        if matched.isEmpty {
            return Array(scenesByID.values.sorted { $0.id < $1.id }.prefix(limit))
        }
        return Array(matched.prefix(limit))
    }

    public func lookupLexicon(query: String, language: EFIGSLanguage) async throws -> [LexiconEntry] {
        let q = query.lowercased().trimmingCharacters(in: .whitespacesAndNewlines)
        return (lexiconByLang[language] ?? []).filter { entry in
            entry.lemma.lowercased() == q || entry.englishGloss.lowercased().contains(q)
        }
    }

    public func lookupInflection(surfaceForm: String, language: EFIGSLanguage) async throws -> InflectionRecord? {
        inflectionsByKey["\(language.rawValue):\(surfaceForm.lowercased())"]
    }

    public func inflections(forLemma lemma: String, language: EFIGSLanguage) async throws -> [InflectionRecord] {
        let lower = lemma.lowercased()
        return inflectionsByKey.values.filter { $0.language == language && $0.lemma.lowercased() == lower }
    }

    public func fallbackRepairTemplate(
        axis: ContrastAxis,
        language: EFIGSLanguage,
        dialect: EFIGSDialect
    ) async throws -> FallbackRepairTemplate {
        Self.defaultFallbackTemplate(axis: axis, language: language)
    }

    public static func defaultFallbackTemplate(axis: ContrastAxis, language: EFIGSLanguage) -> FallbackRepairTemplate {
        switch (language, axis) {
        case (.german, .caseMotion):
            return FallbackRepairTemplate(
                sentenceA: "Sie geht in den Park.",
                sceneAId: "scn_park_walk_into",
                sentenceB: "Sie ist in dem Park.",
                sceneBId: "scn_park_standing_in",
                microHint: "Bewegung: in den Park. Ort: in dem Park."
            )
        case (.french, .number), (.french, .phoneme):
            return FallbackRepairTemplate(
                sentenceA: "Les amis mangent la pomme.",
                sceneAId: "scn_friends_eat_apple",
                sentenceB: "L'ami mange la pomme.",
                sceneBId: "scn_friend_eat_apple",
                microHint: "Écoute la liaison : les‿amis."
            )
        case (.italian, .phoneme):
            return FallbackRepairTemplate(
                sentenceA: "La palla è rossa.",
                sceneAId: "scn_ball_red",
                sentenceB: "La pala è nuova.",
                sceneBId: "scn_shovel_new",
                microHint: "Ascolta la doppia consonante: pal-la."
            )
        case (.spanish, .phoneme):
            return FallbackRepairTemplate(
                sentenceA: "El perro corre.",
                sceneAId: "scn_dog_runs",
                sentenceB: "Pero ella camina.",
                sceneBId: "scn_woman_walks",
                microHint: "Nota la erre vibrante en perro."
            )
        default:
            return FallbackRepairTemplate(
                sentenceA: "She eats the red apple.",
                sceneAId: "scn_apple_red",
                sentenceB: "They eat the red apples.",
                sceneBId: "scn_apples_red",
                microHint: "Notice singular vs. plural agreement."
            )
        }
    }

    // MARK: Curated Seed Data

    public static func seedScenes() -> [SceneAsset] {
        [
            SceneAsset(
                id: "scn_park_walk_into",
                conceptKey: "park_motion_into",
                avifResourcePath: "scenes/scn_park_walk_into.avif",
                captionsByLanguage: [
                    .german: "Sie geht in den Park.",
                    .english: "She walks into the park.",
                    .french: "Elle entre dans le parc."
                ],
                contrastTags: [.caseMotion: "accusative_motion", .preposition: "into"]
            ),
            SceneAsset(
                id: "scn_park_standing_in",
                conceptKey: "park_static_in",
                avifResourcePath: "scenes/scn_park_standing_in.avif",
                captionsByLanguage: [
                    .german: "Sie ist in dem Park.",
                    .english: "She is in the park.",
                    .french: "Elle est dans le parc."
                ],
                contrastTags: [.caseMotion: "dative_location", .preposition: "in"]
            ),
            SceneAsset(
                id: "scn_friends_eat_apple",
                conceptKey: "eat_apple_plural",
                avifResourcePath: "scenes/scn_friends_eat_apple.avif",
                captionsByLanguage: [
                    .french: "Les amis mangent la pomme.",
                    .english: "The friends eat the apple."
                ],
                contrastTags: [.number: "plural", .phoneme: "liaison_z"]
            ),
            SceneAsset(
                id: "scn_friend_eat_apple",
                conceptKey: "eat_apple_singular",
                avifResourcePath: "scenes/scn_friend_eat_apple.avif",
                captionsByLanguage: [
                    .french: "L'ami mange la pomme.",
                    .english: "The friend eats the apple."
                ],
                contrastTags: [.number: "singular"]
            ),
            SceneAsset(
                id: "scn_ball_red",
                conceptKey: "ball_red",
                avifResourcePath: "scenes/scn_ball_red.avif",
                captionsByLanguage: [.italian: "La palla è rossa.", .english: "The ball is red."],
                contrastTags: [.phoneme: "geminate_ll", .gender: "feminine"],
                dominantColors: ["red"]
            ),
            SceneAsset(
                id: "scn_shovel_new",
                conceptKey: "shovel_new",
                avifResourcePath: "scenes/scn_shovel_new.avif",
                captionsByLanguage: [.italian: "La pala è nuova.", .english: "The shovel is new."],
                contrastTags: [.phoneme: "singleton_l", .gender: "feminine"]
            ),
            SceneAsset(
                id: "scn_coffee_cup_desk",
                conceptKey: "cup_coffee_table",
                avifResourcePath: "scenes/scn_coffee_cup_desk.avif",
                captionsByLanguage: [
                    .french: "La tasse est sur la table.",
                    .german: "Die Tasse ist auf dem Tisch.",
                    .english: "The cup is on the table."
                ],
                contrastTags: [.preposition: "on_top_of", .gender: "feminine"],
                dominantColors: ["white", "brown"],
                spatialTags: ["on_top_of"]
            )
        ]
    }

    public static func seedLexicon() -> [LexiconEntry] {
        [
            // French
            LexiconEntry(id: "fr_le", language: .french, lemma: "le", partOfSpeech: .determiner, cefrLevel: .a1, gender: .masculine, canonicalIPA: "lə", triggersLiaison: true, liaisonConsonant: "z", englishGloss: "the", frequencyRank: 1),
            LexiconEntry(id: "fr_ami", language: .french, lemma: "ami", partOfSpeech: .noun, cefrLevel: .a1, gender: .masculine, canonicalIPA: "a.mi", englishGloss: "friend", frequencyRank: 80),
            LexiconEntry(id: "fr_manger", language: .french, lemma: "manger", partOfSpeech: .verb, cefrLevel: .a1, canonicalIPA: "mɑ̃.ʒe", englishGloss: "eat", frequencyRank: 95),
            LexiconEntry(id: "fr_pomme", language: .french, lemma: "pomme", partOfSpeech: .noun, cefrLevel: .a1, gender: .feminine, canonicalIPA: "pɔm", englishGloss: "apple", frequencyRank: 210),
            LexiconEntry(id: "fr_tasse", language: .french, lemma: "tasse", partOfSpeech: .noun, cefrLevel: .a1, gender: .feminine, canonicalIPA: "tas", englishGloss: "cup", frequencyRank: 240),
            LexiconEntry(id: "fr_table", language: .french, lemma: "table", partOfSpeech: .noun, cefrLevel: .a1, gender: .feminine, canonicalIPA: "tabl", englishGloss: "table", frequencyRank: 120),
            LexiconEntry(id: "fr_etre", language: .french, lemma: "être", partOfSpeech: .verb, cefrLevel: .a1, canonicalIPA: "ɛtʁ", englishGloss: "be", frequencyRank: 2),
            LexiconEntry(id: "fr_sur", language: .french, lemma: "sur", partOfSpeech: .preposition, cefrLevel: .a1, canonicalIPA: "syʁ", englishGloss: "on", frequencyRank: 18),
            // German
            LexiconEntry(id: "de_sie", language: .german, lemma: "sie", partOfSpeech: .pronoun, cefrLevel: .a1, canonicalIPA: "ziː", englishGloss: "she", frequencyRank: 4),
            LexiconEntry(id: "de_gehen", language: .german, lemma: "gehen", partOfSpeech: .verb, cefrLevel: .a1, canonicalIPA: "ɡeː.ən", englishGloss: "go", frequencyRank: 30),
            LexiconEntry(id: "de_sein", language: .german, lemma: "sein", partOfSpeech: .verb, cefrLevel: .a1, canonicalIPA: "zaɪ̯n", englishGloss: "be", frequencyRank: 2),
            LexiconEntry(id: "de_in", language: .german, lemma: "in", partOfSpeech: .preposition, cefrLevel: .a1, canonicalIPA: "ɪn", englishGloss: "in", frequencyRank: 6),
            LexiconEntry(id: "de_der", language: .german, lemma: "der", partOfSpeech: .determiner, cefrLevel: .a1, gender: .masculine, canonicalIPA: "deːɐ̯", englishGloss: "the", frequencyRank: 1),
            LexiconEntry(id: "de_park", language: .german, lemma: "park", partOfSpeech: .noun, cefrLevel: .a1, gender: .masculine, canonicalIPA: "paʁk", englishGloss: "park", frequencyRank: 280),
            LexiconEntry(id: "de_rad", language: .german, lemma: "rad", partOfSpeech: .noun, cefrLevel: .a1, gender: .neuter, canonicalIPA: "ʁaːt", englishGloss: "wheel", frequencyRank: 310),
            // Italian
            LexiconEntry(id: "it_la", language: .italian, lemma: "il", partOfSpeech: .determiner, cefrLevel: .a1, gender: .feminine, canonicalIPA: "la", englishGloss: "the", frequencyRank: 1),
            LexiconEntry(id: "it_palla", language: .italian, lemma: "palla", partOfSpeech: .noun, cefrLevel: .a1, gender: .feminine, canonicalIPA: "ˈpal.la", englishGloss: "ball", frequencyRank: 260),
            LexiconEntry(id: "it_pala", language: .italian, lemma: "pala", partOfSpeech: .noun, cefrLevel: .a2, gender: .feminine, canonicalIPA: "ˈpa.la", englishGloss: "shovel", frequencyRank: 620),
            LexiconEntry(id: "it_essere", language: .italian, lemma: "essere", partOfSpeech: .verb, cefrLevel: .a1, canonicalIPA: "ˈɛs.se.re", englishGloss: "be", frequencyRank: 2),
            LexiconEntry(id: "it_rosso", language: .italian, lemma: "rosso", partOfSpeech: .adjective, cefrLevel: .a1, canonicalIPA: "ˈros.so", englishGloss: "red", frequencyRank: 190)
        ]
    }

    public static func seedInflections() -> [InflectionRecord] {
        [
            // French
            InflectionRecord(id: "fr_les", language: .french, lemma: "le", surfaceForm: "les", partOfSpeech: .determiner, number: .plural, canonicalIPA: "le", triggersLiaison: true, liaisonConsonant: "z"),
            InflectionRecord(id: "fr_la", language: .french, lemma: "le", surfaceForm: "la", partOfSpeech: .determiner, gender: .feminine, number: .singular, canonicalIPA: "la"),
            InflectionRecord(id: "fr_l", language: .french, lemma: "le", surfaceForm: "l", partOfSpeech: .determiner, number: .singular, canonicalIPA: "l"),
            InflectionRecord(id: "fr_amis", language: .french, lemma: "ami", surfaceForm: "amis", partOfSpeech: .noun, gender: .masculine, number: .plural, canonicalIPA: "a.mi"),
            InflectionRecord(id: "fr_ami_sg", language: .french, lemma: "ami", surfaceForm: "ami", partOfSpeech: .noun, gender: .masculine, number: .singular, canonicalIPA: "a.mi"),
            InflectionRecord(id: "fr_mangent", language: .french, lemma: "manger", surfaceForm: "mangent", partOfSpeech: .verb, number: .plural, tense: "present", person: "3pl", canonicalIPA: "mɑ̃ʒ"),
            InflectionRecord(id: "fr_mange", language: .french, lemma: "manger", surfaceForm: "mange", partOfSpeech: .verb, number: .singular, tense: "present", person: "3sg", canonicalIPA: "mɑ̃ʒ"),
            InflectionRecord(id: "fr_pomme_sg", language: .french, lemma: "pomme", surfaceForm: "pomme", partOfSpeech: .noun, gender: .feminine, number: .singular, canonicalIPA: "pɔm"),
            InflectionRecord(id: "fr_tasse_sg", language: .french, lemma: "tasse", surfaceForm: "tasse", partOfSpeech: .noun, gender: .feminine, number: .singular, canonicalIPA: "tas"),
            InflectionRecord(id: "fr_table_sg", language: .french, lemma: "table", surfaceForm: "table", partOfSpeech: .noun, gender: .feminine, number: .singular, canonicalIPA: "tabl"),
            InflectionRecord(id: "fr_est", language: .french, lemma: "être", surfaceForm: "est", partOfSpeech: .verb, number: .singular, tense: "present", person: "3sg", canonicalIPA: "ɛ"),
            InflectionRecord(id: "fr_sur_prep", language: .french, lemma: "sur", surfaceForm: "sur", partOfSpeech: .preposition, canonicalIPA: "syʁ"),
            // German
            InflectionRecord(id: "de_sie_p", language: .german, lemma: "sie", surfaceForm: "sie", partOfSpeech: .pronoun, canonicalIPA: "ziː"),
            InflectionRecord(id: "de_geht", language: .german, lemma: "gehen", surfaceForm: "geht", partOfSpeech: .verb, number: .singular, tense: "present", person: "3sg", canonicalIPA: "ɡeːt"),
            InflectionRecord(id: "de_ist", language: .german, lemma: "sein", surfaceForm: "ist", partOfSpeech: .verb, number: .singular, tense: "present", person: "3sg", canonicalIPA: "ɪst"),
            InflectionRecord(id: "de_in_p", language: .german, lemma: "in", surfaceForm: "in", partOfSpeech: .preposition, canonicalIPA: "ɪn"),
            InflectionRecord(id: "de_den", language: .german, lemma: "der", surfaceForm: "den", partOfSpeech: .determiner, gender: .masculine, germanCase: .accusative, number: .singular, canonicalIPA: "deːn"),
            InflectionRecord(id: "de_dem", language: .german, lemma: "der", surfaceForm: "dem", partOfSpeech: .determiner, gender: .masculine, germanCase: .dative, number: .singular, canonicalIPA: "deːm"),
            InflectionRecord(id: "de_das", language: .german, lemma: "der", surfaceForm: "das", partOfSpeech: .determiner, gender: .neuter, germanCase: .nominative, number: .singular, canonicalIPA: "das"),
            InflectionRecord(id: "de_park_sg", language: .german, lemma: "park", surfaceForm: "park", partOfSpeech: .noun, gender: .masculine, number: .singular, canonicalIPA: "paʁk"),
            InflectionRecord(id: "de_rad_sg", language: .german, lemma: "rad", surfaceForm: "rad", partOfSpeech: .noun, gender: .neuter, number: .singular, canonicalIPA: "ʁaːt", hasFinalDevoicing: true),
            // Italian
            InflectionRecord(id: "it_la_f", language: .italian, lemma: "il", surfaceForm: "la", partOfSpeech: .determiner, gender: .feminine, number: .singular, canonicalIPA: "la"),
            InflectionRecord(id: "it_palla_f", language: .italian, lemma: "palla", surfaceForm: "palla", partOfSpeech: .noun, gender: .feminine, number: .singular, canonicalIPA: "ˈpal.la", hasGeminate: true),
            InflectionRecord(id: "it_pala_f", language: .italian, lemma: "pala", surfaceForm: "pala", partOfSpeech: .noun, gender: .feminine, number: .singular, canonicalIPA: "ˈpa.la", hasGeminate: false),
            InflectionRecord(id: "it_e", language: .italian, lemma: "essere", surfaceForm: "è", partOfSpeech: .verb, number: .singular, tense: "present", person: "3sg", canonicalIPA: "ɛ"),
            InflectionRecord(id: "it_rossa", language: .italian, lemma: "rosso", surfaceForm: "rossa", partOfSpeech: .adjective, gender: .feminine, number: .singular, canonicalIPA: "ˈros.sa", hasGeminate: true)
        ]
    }
}
