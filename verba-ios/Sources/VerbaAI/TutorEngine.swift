import Foundation
import VerbaCore
import VerbaCurriculum
#if canImport(FoundationModels)
import FoundationModels
#endif

// MARK: - Availability & Output Containers

/// Reflects whether Apple's on-device `SystemLanguageModel.default` can serve the target EFIGS dialect.
public enum TutorAvailabilityStatus: Sendable, Equatable {
    case available(contextSize: Int)
    case appleIntelligenceNotEnabled
    case deviceNotEligible
    case modelNotReady
    case unsupportedLocale(String)
    case degradedByThermalGuard
    case frameworkUnavailable

    public var isUsable: Bool {
        if case .available = self { return true }
        return false
    }
}

/// Verified drill returned to the UI, indicating whether AI or deterministic SQLite template produced it.
public struct ContrastRepairResult: Sendable, Equatable {
    public let drill: ContrastRepairDrill
    public let usedDeterministicFallback: Bool
    public let fallbackReason: String?

    public init(
        drill: ContrastRepairDrill,
        usedDeterministicFallback: Bool,
        fallbackReason: String? = nil
    ) {
        self.drill = drill
        self.usedDeterministicFallback = usedDeterministicFallback
        self.fallbackReason = fallbackReason
    }
}

/// Verified Milestone Roleplay turn with compaction telemetry for diagnostics & UI badges.
public struct MilestoneTurnResult: Sendable, Equatable {
    public let reply: MilestoneReply
    public let usedDeterministicFallback: Bool
    public let didCompactContext: Bool
    public let estimatedTokenUsageRatio: Double

    public init(
        reply: MilestoneReply,
        usedDeterministicFallback: Bool,
        didCompactContext: Bool,
        estimatedTokenUsageRatio: Double
    ) {
        self.reply = reply
        self.usedDeterministicFallback = usedDeterministicFallback
        self.didCompactContext = didCompactContext
        self.estimatedTokenUsageRatio = estimatedTokenUsageRatio
    }
}

// MARK: - 4,096-Token Rolling Context Window Compactor

public struct ConversationTurn: Codable, Hashable, Sendable {
    public enum Role: String, Codable, Hashable, Sendable {
        case learner
        case tutor
    }

    public let role: Role
    public let text: String
    public let timestamp: Date
    public let estimatedTokens: Int

    public init(role: Role, text: String, timestamp: Date = Date()) {
        self.role = role
        self.text = text
        self.timestamp = timestamp
        self.estimatedTokens = ContextWindowCompactor.estimateTokens(for: text)
    }
}

/// Tracks token usage across instructions, tool schemas, rolling summary, and conversation turns,
/// automatically compacting older turns into a ≤ 60-token summary + last 3 turns whenever
/// usage crosses **68%** of `contextSize` (default 4,096 tokens).
public struct ContextWindowCompactor: Sendable {
    public let contextSize: Int
    public let compactionThreshold: Double
    public let retainedRecentTurns: Int
    public let fixedOverheadTokens: Int

    public private(set) var rollingSummary: String = ""
    public private(set) var activeFocusPoints: [String] = []
    public private(set) var recentTurns: [ConversationTurn] = []

    public init(
        contextSize: Int = 4_096,
        compactionThreshold: Double = 0.68,
        retainedRecentTurns: Int = 3,
        fixedOverheadTokens: Int = 780 // System instructions + tool schemas + @Generable definitions
    ) {
        self.contextSize = max(contextSize, 1_024)
        self.compactionThreshold = compactionThreshold
        self.retainedRecentTurns = max(1, retainedRecentTurns)
        self.fixedOverheadTokens = fixedOverheadTokens
    }

    public var estimatedTotalTokens: Int {
        let summaryTokens = Self.estimateTokens(for: rollingSummary)
        let focusTokens = activeFocusPoints.reduce(0) { $0 + Self.estimateTokens(for: $1) }
        let turnTokens = recentTurns.reduce(0) { $0 + $1.estimatedTokens }
        return fixedOverheadTokens + summaryTokens + focusTokens + turnTokens
    }

    public var usageRatio: Double {
        Double(estimatedTotalTokens) / Double(contextSize)
    }

    public var needsCompaction: Bool {
        usageRatio >= compactionThreshold && recentTurns.count > retainedRecentTurns
    }

    public mutating func appendTurn(role: ConversationTurn.Role, text: String) {
        recentTurns.append(ConversationTurn(role: role, text: text))
    }

    /// Compresses older turns using a supplied summary (≤ 60 tokens), keeping only the last 3 turns verbatim.
    public mutating func applyCompaction(summary: SessionCompactionSummary) {
        rollingSummary = Self.truncateToTokenLimit(summary.compactNarrative, maxTokens: 60)
        activeFocusPoints = Array(summary.activeFocusPoints.prefix(3))
        if recentTurns.count > retainedRecentTurns {
            recentTurns = Array(recentTurns.suffix(retainedRecentTurns))
        }
    }

    /// Deterministic local fallback compactor when the LLM itself throws `exceededContextWindowSize`.
    public mutating func deterministicCompact() {
        let dropped = recentTurns.dropLast(min(retainedRecentTurns, recentTurns.count))
        let snippet = dropped.suffix(4).map { "\($0.role.rawValue): \($0.text)" }.joined(separator: " | ")
        let merged = rollingSummary.isEmpty ? snippet : "\(rollingSummary) | \(snippet)"
        rollingSummary = Self.truncateToTokenLimit(merged, maxTokens: 60)
        recentTurns = Array(recentTurns.suffix(retainedRecentTurns))
    }

    /// Renders compact rolling memory header to seed a fresh `LanguageModelSession`.
    public func renderCarryoverContext() -> String {
        var lines: [String] = []
        if !rollingSummary.isEmpty {
            lines.append("Prior summary: \(rollingSummary)")
        }
        if !activeFocusPoints.isEmpty {
            lines.append("Focus: \(activeFocusPoints.joined(separator: "; "))")
        }
        for turn in recentTurns {
            lines.append("\(turn.role == .learner ? "Learner" : "Tutor"): \(turn.text)")
        }
        return lines.joined(separator: "\n")
    }

    /// Conservative subword token estimator (~3.6 characters/token for EFIGS languages with accents).
    public static func estimateTokens(for text: String) -> Int {
        guard !text.isEmpty else { return 0 }
        return max(1, Int(ceil(Double(text.count) / 3.6)))
    }

    public static func truncateToTokenLimit(_ text: String, maxTokens: Int) -> String {
        let charBudget = max(24, Int(Double(maxTokens) * 3.5))
        guard text.count > charBudget else { return text }
        return String(text.prefix(charBudget - 1)) + "…"
    }
}

// MARK: - Neuro-Symbolic TutorEngine Actor

/// Orchestrates Apple iOS 26 `FoundationModels` (`SystemLanguageModel.default`), session prewarming,
/// 4,096-token compaction, deterministic verification via `LinguisticVerifier`, and zero-crash
/// SQLite fallbacks across all Verba AI workflows.
public actor TutorEngine {
    private let repository: any SceneGraphRepository
    private let verifier: LinguisticVerifier
    private let fsrsStore: MultiDimensionalFSRSStore
    private let thermalGuard: ThermalAndMemoryGuard

    private var compactor: ContextWindowCompactor
    private var activeLanguage: EFIGSLanguage = .french
    private var activeCEFR: CEFRLevel = .a1
    private var activeScenarioKey: String = ""

    #if canImport(FoundationModels)
    private var roleplaySession: LanguageModelSession?
    #endif

    public init(
        repository: any SceneGraphRepository,
        verifier: LinguisticVerifier? = nil,
        fsrsStore: MultiDimensionalFSRSStore = MultiDimensionalFSRSStore(),
        thermalGuard: ThermalAndMemoryGuard = .shared
    ) {
        self.repository = repository
        self.verifier = verifier ?? LinguisticVerifier(repository: repository)
        self.fsrsStore = fsrsStore
        self.thermalGuard = thermalGuard
        self.compactor = ContextWindowCompactor(contextSize: 4_096)
    }

    // MARK: Model Availability & Locale Verification

    public func availabilityStatus(for dialect: EFIGSDialect) async -> TutorAvailabilityStatus {
        let policy = await thermalGuard.currentPolicy()
        guard policy.allowFoundationModels else {
            return .degradedByThermalGuard
        }

        #if canImport(FoundationModels)
        let model = SystemLanguageModel.default
        switch model.availability {
        case .available:
            let supportsDialect = model.supportsLocale(dialect.locale)
            let supportsBaseLang = model.supportsLocale(Locale(identifier: dialect.language.rawValue))
            guard supportsDialect || supportsBaseLang else {
                return .unsupportedLocale(dialect.rawValue)
            }
            return .available(contextSize: resolveContextSize(for: model))
        case .unavailable(let reason):
            switch reason {
            case .appleIntelligenceNotEnabled:
                return .appleIntelligenceNotEnabled
            case .deviceNotEligible:
                return .deviceNotEligible
            case .modelNotReady:
                return .modelNotReady
            @unknown default:
                return .modelNotReady
            }
        }
        #else
        return .frameworkUnavailable
        #endif
    }

    /// Pre-warms KV cache on the Neural Engine while TTS finishes speaking so reply latency is masked.
    public func prewarmRoleplaySession(
        language: EFIGSLanguage,
        dialect: EFIGSDialect,
        cefrLevel: CEFRLevel,
        scenarioBrief: String,
        openingLine: String? = nil
    ) async {
        activeLanguage = language
        activeCEFR = cefrLevel
        let scenarioKey = "\(language.rawValue)::\(cefrLevel.rawValue)::\(scenarioBrief)"
        activeScenarioKey = scenarioKey

        let ctxSize: Int
        if case .available(let resolved) = await availabilityStatus(for: dialect) {
            ctxSize = resolved
        } else {
            ctxSize = 4_096
        }

        // Reset rolling memory cleanly for each new scenario and seed the tutor's opening line.
        compactor = ContextWindowCompactor(contextSize: ctxSize, fixedOverheadTokens: 420)
        if let openingLine, !openingLine.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            compactor.appendTurn(role: .tutor, text: openingLine)
        }

        guard case .available = await availabilityStatus(for: dialect) else {
            #if canImport(FoundationModels)
            roleplaySession = nil
            #endif
            return
        }

        #if canImport(FoundationModels)
        _ = rebuildRoleplaySessionFromCompactor(
            language: language,
            cefrLevel: cefrLevel,
            scenarioBrief: scenarioBrief
        )
        #endif
    }

    // MARK: 1. On-the-Fly Contrast Repair Drill

    public func generateContrastRepair(
        mistakeAxis: ContrastAxis,
        concept: String,
        language: EFIGSLanguage,
        dialect: EFIGSDialect,
        mastery: LearnerMasterySnapshot
    ) async -> ContrastRepairResult {
        let status = await availabilityStatus(for: dialect)
        guard status.isUsable else {
            return await deterministicRepairFallback(
                axis: mistakeAxis,
                language: language,
                dialect: dialect,
                reason: "model_unavailable:\(status)"
            )
        }

        #if canImport(FoundationModels)
        let instructions = """
        You are Verba's zero-translation EFIGS immersion engine for \(language.nativeName) (\(dialect.rawValue)).
        Produce a 2-card minimal-pair repair drill contrasting ONLY \(mistakeAxis.promptDescription).
        Use clear, natural \(language.nativeName) at CEFR \(mastery.cefrLevel.rawValue). Never include English translations in sentenceA, sentenceB, or microHint.
        For sceneAId and sceneBId, output short descriptive snake_case scene keys (e.g. park_motion_into, park_static_in, woman_eat_apple, man_no_drink_water, cup_on_table, cat_under_table).
        """
        let prompt = """
        Grammar contrast axis: \(mistakeAxis.rawValue) (\(mistakeAxis.promptDescription)).
        Concept: \(concept).
        CEFR level: \(mastery.cefrLevel.rawValue).
        Make sentenceA and sentenceB differ clearly on the target contrast feature.
        """
        let options = GenerationOptions(
            sampling: .random(probabilityThreshold: 0.90, seed: UInt64.random(in: 1...UInt64.max)),
            temperature: 0.85,
            maximumResponseTokens: 240
        )

        do {
            let session = LanguageModelSession(instructions: instructions)
            let response = try await session.respond(
                to: prompt,
                generating: ContrastRepairDrill.self,
                options: options
            )
            let drill = response.content
            let a = drill.sentenceA.trimmingCharacters(in: .whitespacesAndNewlines)
            let b = drill.sentenceB.trimmingCharacters(in: .whitespacesAndNewlines)
            if !a.isEmpty, !b.isEmpty, a.lowercased() != b.lowercased() {
                return ContrastRepairResult(drill: drill, usedDeterministicFallback: false)
            }
        } catch let genError as LanguageModelSession.GenerationError {
            return await deterministicRepairFallback(
                axis: mistakeAxis,
                language: language,
                dialect: dialect,
                reason: "generation_error:\(genError)"
            )
        } catch {
            // Fall through to deterministic fallback below.
        }
        #endif

        return await deterministicRepairFallback(
            axis: mistakeAxis,
            language: language,
            dialect: dialect,
            reason: "verifier_rejected_or_unavailable"
        )
    }

    // MARK: 2. Visual Milestone Roleplay Turn (with 68% Auto-Compaction)

    public func generateMilestoneReply(
        learnerTranscript: String,
        scenarioBrief: String,
        validSceneIDs: [String],
        language: EFIGSLanguage,
        dialect: EFIGSDialect,
        mastery: LearnerMasterySnapshot
    ) async -> MilestoneTurnResult {
        let scenarioKey = "\(language.rawValue)::\(mastery.cefrLevel.rawValue)::\(scenarioBrief)"
        if activeScenarioKey != scenarioKey {
            activeScenarioKey = scenarioKey
            compactor = ContextWindowCompactor(contextSize: compactor.contextSize, fixedOverheadTokens: 420)
            #if canImport(FoundationModels)
            roleplaySession = nil
            #endif
        }

        compactor.appendTurn(role: .learner, text: learnerTranscript)
        var didCompact = false

        let status = await availabilityStatus(for: dialect)
        guard case .available = status else {
            return scriptedMilestoneFallback(
                learnerTranscript: learnerTranscript,
                validSceneIDs: validSceneIDs,
                language: language,
                didCompact: false
            )
        }

        #if canImport(FoundationModels)
        // Auto-compact BEFORE sending prompt if session usage crossed 68% of contextSize.
        if compactor.needsCompaction {
            await performSessionCompaction(language: language, cefrLevel: mastery.cefrLevel, scenarioBrief: scenarioBrief)
            didCompact = true
        }

        let session = ensureActiveRoleplaySession(
            language: language,
            cefrLevel: mastery.cefrLevel,
            scenarioBrief: scenarioBrief
        )
        let allowedScenes = validSceneIDs.prefix(6).joined(separator: ", ")
        let prompt = """
        Learner said: "\(learnerTranscript)"
        Choose nextSceneId from: [\(allowedScenes)]
        Respond naturally in character in \(language.nativeName) (\(dialect.rawValue)) to what the learner just said (1-2 short CEFR \(mastery.cefrLevel.rawValue) sentences). Advance the conversation; do not repeat previous lines.
        """
        let options = GenerationOptions(
            sampling: .random(probabilityThreshold: 0.90),
            temperature: 0.75,
            maximumResponseTokens: 180
        )

        do {
            let response = try await session.respond(
                to: prompt,
                generating: MilestoneReply.self,
                options: options
            )
            if let sanitized = sanitizeMilestoneReply(response.content, validSceneIDs: validSceneIDs) {
                compactor.appendTurn(role: .tutor, text: sanitized.spokenReply)
                return MilestoneTurnResult(
                    reply: sanitized,
                    usedDeterministicFallback: false,
                    didCompactContext: didCompact,
                    estimatedTokenUsageRatio: compactor.usageRatio
                )
            }
        } catch let genError as LanguageModelSession.GenerationError {
            if case .exceededContextWindowSize = genError {
                // Emergency instant compaction + single retry in a fresh LanguageModelSession.
                compactor.deterministicCompact()
                didCompact = true
                let fresh = rebuildRoleplaySessionFromCompactor(
                    language: language,
                    cefrLevel: mastery.cefrLevel,
                    scenarioBrief: scenarioBrief
                )
                if let retry = try? await fresh.respond(to: prompt, generating: MilestoneReply.self, options: options),
                   let sanitized = sanitizeMilestoneReply(retry.content, validSceneIDs: validSceneIDs) {
                    compactor.appendTurn(role: .tutor, text: sanitized.spokenReply)
                    return MilestoneTurnResult(
                        reply: sanitized,
                        usedDeterministicFallback: false,
                        didCompactContext: true,
                        estimatedTokenUsageRatio: compactor.usageRatio
                    )
                }
            }
        } catch {
            // Fall through to deterministic scripted branch.
        }
        #endif

        return scriptedMilestoneFallback(
            learnerTranscript: learnerTranscript,
            validSceneIDs: validSceneIDs,
            language: language,
            didCompact: didCompact
        )
    }

    /// Cleans AFM's roleplay reply: guarantees non-empty speech, clamps `nextSceneId` to valid scenes,
    /// and clears sentinel strings ("none", "nil", "n/a") from optional `recastCorrection`.
    private func sanitizeMilestoneReply(
        _ raw: MilestoneReply,
        validSceneIDs: [String]
    ) -> MilestoneReply? {
        let spoken = raw.spokenReply.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !spoken.isEmpty else { return nil }

        let resolvedScene: String
        if validSceneIDs.isEmpty || validSceneIDs.contains(raw.nextSceneId) {
            resolvedScene = raw.nextSceneId.isEmpty ? (validSceneIDs.first ?? "scn_coffee_cup_desk") : raw.nextSceneId
        } else {
            resolvedScene = validSceneIDs.first ?? "scn_coffee_cup_desk"
        }

        var cleanedRecast = raw.recastCorrection?.trimmingCharacters(in: .whitespacesAndNewlines)
        if let recast = cleanedRecast {
            let lower = recast.lowercased()
            if lower.isEmpty || lower == "nil" || lower == "null" || lower == "none" || lower == "n/a" || lower == "no error" {
                cleanedRecast = nil
            }
        }

        return MilestoneReply(
            spokenReply: spoken,
            recastCorrection: cleanedRecast,
            nextSceneId: resolvedScene,
            objectiveMet: raw.objectiveMet
        )
    }

    // MARK: 3. Phoneme Studio Articulation Coaching Tip

    public func generateArticulationTip(
        targetIPA: String,
        observedIPA: String,
        language: EFIGSLanguage,
        dialect: EFIGSDialect
    ) async -> ArticulationCoachingTip {
        #if canImport(FoundationModels)
        if case .available = await availabilityStatus(for: dialect) {
            let session = LanguageModelSession(
                instructions: "You are a concise EFIGS phonetics coach. Give one mouth-position cue and a real minimal pair."
            )
            let prompt = "Language: \(language.nativeName) (\(dialect.rawValue)). Target IPA: /\(targetIPA)/. Learner produced: /\(observedIPA)/."
            if let response = try? await session.respond(to: prompt, generating: ArticulationCoachingTip.self) {
                return response.content
            }
        }
        #endif

        return deterministicPhoneticTip(targetIPA: targetIPA, language: language)
    }

    // MARK: 3B. Randomized AFM Pronunciation Practice Generator (Difficulty-Calibrated)

    /// Generates a fresh, randomized pronunciation practice sentence using on-device Apple Foundation Models
    /// (`SystemLanguageModel.default`) guided by CEFR A1–B2 criteria, stochastic nucleus sampling,
    /// randomized topic/mood entropy, and recent-sentence anti-repetition.
    public func generateRandomizedPronunciationDrill(
        request: PronunciationGenerationRequest
    ) async -> GeneratedPronunciationOutcome {
        let start = Date()
        let profile = PronunciationDifficultyProfile.profile(for: request.cefrLevel)
        let chosenTopic = request.topicOverride ?? (profile.topicPool.randomElement() ?? "everyday café")
        let chosenForm = profile.sentenceForms.randomElement() ?? "natural statement"
        let status = await availabilityStatus(for: request.dialect)

        #if canImport(FoundationModels)
        if case .available = status {
            let instructions = """
            You are Verba's on-device EFIGS phonetics coach for \(request.language.nativeName) (\(request.dialect.rawValue)).
            Generate ONE fresh, natural pronunciation practice sentence in \(request.language.nativeName) tailored strictly to CEFR \(profile.cefrLevel.rawValue).
            Criteria:
            - Word count: \(profile.wordRange.lowerBound) to \(profile.wordRange.upperBound) words.
            - Target sound density: include \(profile.targetSoundHits.lowerBound) to \(profile.targetSoundHits.upperBound) words containing the target phoneme/contrast.
            - Vocabulary: \(profile.vocabularyRule)
            - Syntax: \(profile.syntaxRule)
            - Prosody: \(profile.prosodyRule)
            - IPA: provide accurate broad IPA in slashes matching \(request.dialect.rawValue) with ˈ primary stress and ː for long vowels or Italian geminates.
            Never repeat prior sentences or openings.
            """

            var promptLines = [
                "Language & dialect: \(request.language.nativeName) (\(request.dialect.rawValue))",
                "CEFR difficulty: \(profile.cefrLevel.rawValue)",
                "Target phoneme focus: \(request.targetPhonemeFocus)",
                "Theme / setting: \(chosenTopic)",
                "Sentence form: \(chosenForm)",
                "Variation nonce: \(UInt32.random(in: 1000...999_999))"
            ]
            if let pair = request.contrastPairHint, !pair.isEmpty {
                promptLines.append("Reference minimal pair: \(pair)")
            }
            if !request.recentSentences.isEmpty {
                let avoidList = request.recentSentences.suffix(6).joined(separator: " | ")
                promptLines.append("Do NOT repeat or paraphrase these recent sentences: \(avoidList)")
            }

            let options = GenerationOptions(
                sampling: .random(
                    probabilityThreshold: 0.90,
                    seed: UInt64.random(in: 1...UInt64.max)
                ),
                temperature: profile.samplingTemperature,
                maximumResponseTokens: 260
            )

            let session = LanguageModelSession(instructions: instructions)
            do {
                let response = try await session.respond(
                    to: promptLines.joined(separator: "\n"),
                    generating: GeneratedPronunciationDrill.self,
                    options: options
                )
                let drill = response.content
                let cleanSentence = drill.sentence.trimmingCharacters(in: .whitespacesAndNewlines)
                let rawIPA = drill.ipaTranscription.trimmingCharacters(in: .whitespacesAndNewlines)
                let formattedIPA = rawIPA.hasPrefix("/") ? rawIPA : "/\(rawIPA)/"
                let tokens = PronunciationIPAParser.tokenize(ipa: formattedIPA, language: request.language)

                if !cleanSentence.isEmpty, !tokens.isEmpty {
                    var seenLemmas = Set<String>()
                    let lemmas = cleanSentence
                        .lowercased()
                        .components(separatedBy: CharacterSet.alphanumerics.inverted)
                        .filter { !$0.isEmpty && seenLemmas.insert($0).inserted }
                    let verified = VerifiedSentence(
                        id: "afm_\(UUID().uuidString.prefix(8))",
                        language: request.language,
                        dialect: request.dialect,
                        text: cleanSentence,
                        cefrLevel: request.cefrLevel,
                        lemmas: lemmas,
                        ipaTokens: tokens,
                        ipaTranscription: formattedIPA,
                        contrastAxes: [.phoneme],
                        emergencyGloss: drill.englishGloss
                    )
                    let elapsed = Date().timeIntervalSince(start) * 1000.0
                    return GeneratedPronunciationOutcome(
                        sentence: verified,
                        focusCue: drill.focusCue,
                        targetWords: drill.targetWords,
                        topicUsed: chosenTopic,
                        source: .appleFoundationModels,
                        generationTimeMs: elapsed
                    )
                }
            } catch {
                return buildProceduralOutcome(
                    request: request,
                    topic: chosenTopic,
                    reason: "AFM error: \(error.localizedDescription)",
                    start: start
                )
            }
        }
        #endif

        return buildProceduralOutcome(
            request: request,
            topic: chosenTopic,
            reason: describeUnavailableStatus(status),
            start: start
        )
    }

    private func buildProceduralOutcome(
        request: PronunciationGenerationRequest,
        topic: String,
        reason: String,
        start: Date
    ) -> GeneratedPronunciationOutcome {
        let entry = ProceduralPronunciationFallback.generate(for: request, topic: topic)
        let tokens = PronunciationIPAParser.tokenize(ipa: entry.ipa, language: request.language)
        var seenLemmas = Set<String>()
        let lemmas = entry.text
            .lowercased()
            .components(separatedBy: CharacterSet.alphanumerics.inverted)
            .filter { !$0.isEmpty && seenLemmas.insert($0).inserted }
        let verified = VerifiedSentence(
            id: "proc_\(UUID().uuidString.prefix(8))",
            language: request.language,
            dialect: request.dialect,
            text: entry.text,
            cefrLevel: request.cefrLevel,
            lemmas: lemmas,
            ipaTokens: tokens,
            ipaTranscription: entry.ipa,
            contrastAxes: [.phoneme],
            emergencyGloss: entry.gloss
        )
        return GeneratedPronunciationOutcome(
            sentence: verified,
            focusCue: entry.cue,
            targetWords: entry.words,
            topicUsed: topic,
            source: .proceduralFallback(reason: reason),
            generationTimeMs: Date().timeIntervalSince(start) * 1000.0
        )
    }

    private func describeUnavailableStatus(_ status: TutorAvailabilityStatus) -> String {
        switch status {
        case .available: "fallback"
        case .appleIntelligenceNotEnabled: "Apple Intelligence is turned off in Settings"
        case .deviceNotEligible: "Device does not support Apple Intelligence"
        case .modelNotReady: "On-device model is still downloading"
        case .unsupportedLocale(let loc): "Apple Foundation Models does not support \(loc) yet"
        case .degradedByThermalGuard: "Paused temporarily due to thermal/memory guard"
        case .frameworkUnavailable: "FoundationModels unavailable on this platform"
        }
    }

    // MARK: 3C. Randomized AFM 2x2 Immersion Minimal-Pair Generator

    /// Generates a fresh 2x2 minimal-pair immersion drill using on-device Apple Foundation Models
    /// calibrated to CEFR A1–B2 criteria and randomly shuffles the 4 slots in Swift.
    public func generateRandomizedImmersionDrill(
        request: ImmersionGenerationRequest
    ) async -> GeneratedImmersionOutcome {
        let start = Date()
        let profile = ImmersionDifficultyProfile.profile(for: request.cefrLevel, language: request.language)
        let chosenAxis = request.contrastAxis ?? (profile.recommendedAxes.randomElement() ?? .gender)
        let chosenTheme = request.themeOverride ?? (profile.themePool.randomElement() ?? "everyday café")
        let assignedSlots = ImmersionSlotTemplateLibrary.pickRotatedTemplate(for: chosenAxis, level: request.cefrLevel)
        let status = await availabilityStatus(for: request.dialect)

        #if canImport(FoundationModels)
        if case .available = status {
            let slotSpecLines = assignedSlots.enumerated().map { idx, slot in
                "Card \(idx): MUST describe \(slot.scenePrompt) (sceneConceptKey=\"\(slot.sceneConceptKey)\", contrastLabel=\"\(slot.contrastLabel)\")"
            }.joined(separator: "\n")

            let instructions = """
            You are Verba's zero-translation EFIGS immersion drill designer for \(request.language.nativeName) (\(request.dialect.rawValue)).
            Create a 4-card (2x2) Rosetta-style minimal-pair drill at CEFR \(profile.cefrLevel.rawValue).
            STRICT RULES:
            - You MUST follow the 4 distinct card assignments given in the prompt (Card 0 through Card 3).
            - All 4 sentences MUST be completely different from each other and accurately depict their assigned scene.
            - Word count per card: \(profile.wordRange.lowerBound) to \(profile.wordRange.upperBound) words.
            - Grammar: \(profile.grammarGuidance)
            - Write targetLanguageHint strictly in \(request.language.nativeName) (zero English) pointing to the cue on Card 0.
            """

            var promptLines = [
                "Language: \(request.language.nativeName) (\(request.dialect.rawValue))",
                "CEFR level: \(profile.cefrLevel.rawValue)",
                "Grammar contrast axis: \(chosenAxis.rawValue)",
                "Theme inspiration: \(chosenTheme)",
                "REQUIRED 4 DISTINCT CARDS:",
                slotSpecLines,
                "Variation nonce: \(UInt32.random(in: 1000...999_999))"
            ]
            if !request.recentTargetSentences.isEmpty {
                let avoid = request.recentTargetSentences.suffix(5).joined(separator: " | ")
                promptLines.append("Do NOT repeat these recent Card 0 target sentences: \(avoid)")
            }

            let session = LanguageModelSession(instructions: instructions)
            for attempt in 0..<2 {
                let options = GenerationOptions(
                    sampling: .random(
                        probabilityThreshold: 0.90,
                        seed: UInt64.random(in: 1...UInt64.max)
                    ),
                    temperature: attempt == 0 ? profile.samplingTemperature : max(0.65, profile.samplingTemperature - 0.15),
                    maximumResponseTokens: 480
                )
                let attemptPrompt = attempt == 0
                    ? promptLines.joined(separator: "\n")
                    : promptLines.joined(separator: "\n") + "\nCRITICAL: Every card MUST have a DIFFERENT sentence matching its own assigned scene above. Never repeat a sentence."

                do {
                    let response = try await session.respond(
                        to: attemptPrompt,
                        generating: GeneratedImmersionQuad.self,
                        options: options
                    )
                    if let validated = ImmersionQuadValidator.bindAndValidate(
                        raw: response.content,
                        assignedSlots: assignedSlots
                    ) {
                        return assembleImmersionOutcome(
                            quad: validated,
                            request: request,
                            axis: chosenAxis,
                            theme: chosenTheme,
                            source: .appleFoundationModels,
                            start: start
                        )
                    }
                } catch {
                    let fallbackQuad = ProceduralImmersionFallback.generateQuad(for: request, axis: chosenAxis)
                    return assembleImmersionOutcome(
                        quad: fallbackQuad,
                        request: request,
                        axis: chosenAxis,
                        theme: chosenTheme,
                        source: .proceduralFallback(reason: "AFM error: \(error.localizedDescription)"),
                        start: start
                    )
                }
            }
        }
        #endif

        let fallbackQuad = ProceduralImmersionFallback.generateQuad(for: request, axis: chosenAxis)
        return assembleImmersionOutcome(
            quad: fallbackQuad,
            request: request,
            axis: chosenAxis,
            theme: chosenTheme,
            source: .proceduralFallback(reason: describeUnavailableStatus(status)),
            start: start
        )
    }

    private func assembleImmersionOutcome(
        quad: GeneratedImmersionQuad,
        request: ImmersionGenerationRequest,
        axis: ContrastAxis,
        theme: String,
        source: PronunciationGenerationSource,
        start: Date
    ) -> GeneratedImmersionOutcome {
        let gridUUID = UUID().uuidString.prefix(8)
        let enumeratedCards = Array(quad.cards.prefix(4).enumerated()).shuffled()
        let newTargetIndex = enumeratedCards.firstIndex(where: { $0.offset == 0 }) ?? 0

        var collectedLemmas = Set<String>()
        let slots: [MinimalPairSlot] = enumeratedCards.enumerated().map { slotIdx, pair in
            let card = pair.element
            let cleanSentence = card.sentence.trimmingCharacters(in: .whitespacesAndNewlines)
            var seenTokens = Set<String>()
            let uniqueTokens = cleanSentence
                .lowercased()
                .components(separatedBy: CharacterSet.alphanumerics.inverted)
                .filter { !$0.isEmpty && seenTokens.insert($0).inserted }
            collectedLemmas.formUnion(uniqueTokens)

            let sceneID = "ai_scn_\(gridUUID)_\(slotIdx)"
            let scene = SceneAsset(
                id: sceneID,
                conceptKey: card.sceneConceptKey,
                avifResourcePath: "scenes/\(card.sceneConceptKey).avif",
                captionsByLanguage: [request.language: cleanSentence],
                contrastTags: [axis: card.contrastLabel]
            )
            let verified = VerifiedSentence(
                id: "ai_sent_\(gridUUID)_\(slotIdx)",
                language: request.language,
                dialect: request.dialect,
                text: cleanSentence,
                cefrLevel: request.cefrLevel,
                lemmas: uniqueTokens,
                ipaTokens: [],
                ipaTranscription: "",
                contrastAxes: [axis],
                primaryGender: GenderInferenceHelper.inferGender(from: cleanSentence, language: request.language),
                emergencyGloss: card.englishGloss
            )
            return MinimalPairSlot(
                scene: scene,
                sentence: verified,
                contrastValue: card.contrastLabel
            )
        }

        let grid = MinimalPairGrid(
            id: "ai_grid_\(gridUUID)",
            language: request.language,
            dialect: request.dialect,
            contrastAxis: axis,
            cefrLevel: request.cefrLevel,
            slots: slots,
            targetSlotIndex: newTargetIndex,
            targetLanguageHint: quad.targetLanguageHint
        )
        let mastery = LearnerMasterySnapshot(
            language: request.language,
            cefrLevel: request.cefrLevel,
            knownLemmas: collectedLemmas
        )
        return GeneratedImmersionOutcome(
            grid: grid,
            mastery: mastery,
            themeUsed: theme,
            source: source,
            generationTimeMs: Date().timeIntervalSince(start) * 1000.0
        )
    }

    // MARK: 3D. Randomized AFM Roleplay Scenario Generator

    /// Generates a fresh interactive roleplay scenario calibrated to CEFR A1–B2 criteria
    /// using on-device Apple Foundation Models, ready to launch in `MilestoneRoleplayView`.
    public func generateRandomizedRoleplayScenario(
        request: RoleplayGenerationRequest
    ) async -> GeneratedRoleplayOutcome {
        let start = Date()
        let profile = RoleplayDifficultyProfile.profile(for: request.cefrLevel)
        let chosenSetting = profile.pickSetting(category: request.settingCategory)
        let status = await availabilityStatus(for: request.dialect)

        #if canImport(FoundationModels)
        if case .available = status {
            let instructions = """
            You are Verba's interactive roleplay scenario designer for \(request.language.nativeName) (\(request.dialect.rawValue)).
            Design ONE fresh, engaging conversational roleplay calibrated strictly to CEFR \(profile.cefrLevel.rawValue).
            Criteria:
            - Register: \(profile.registerRule)
            - Complexity: \(profile.turnComplexityRule)
            - Write title, openingLine, and all 3 starterPrompts strictly in natural \(request.language.nativeName).
            - Write objective and scenarioBrief concisely in English.
            """

            var promptLines = [
                "Language: \(request.language.nativeName) (\(request.dialect.rawValue))",
                "CEFR difficulty: \(profile.cefrLevel.rawValue)",
                "Setting: \(chosenSetting)",
                "Variation nonce: \(UInt32.random(in: 1000...999_999))"
            ]
            if !request.recentTitles.isEmpty {
                promptLines.append("Avoid repeating these recent scenario titles: \(request.recentTitles.suffix(6).joined(separator: " | "))")
            }

            let options = GenerationOptions(
                sampling: .random(
                    probabilityThreshold: 0.90,
                    seed: UInt64.random(in: 1...UInt64.max)
                ),
                temperature: profile.samplingTemperature,
                maximumResponseTokens: 380
            )

            let session = LanguageModelSession(instructions: instructions)
            do {
                let response = try await session.respond(
                    to: promptLines.joined(separator: "\n"),
                    generating: GeneratedRoleplayScenario.self,
                    options: options
                )
                let scenario = response.content
                if !scenario.openingLine.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                    return assembleRoleplayOutcome(
                        scenario: scenario,
                        request: request,
                        setting: chosenSetting,
                        source: .appleFoundationModels,
                        start: start
                    )
                }
            } catch {
                let fallback = ProceduralRoleplayFallback.generate(for: request, setting: chosenSetting)
                return assembleRoleplayOutcome(
                    scenario: fallback,
                    request: request,
                    setting: chosenSetting,
                    source: .proceduralFallback(reason: "AFM error: \(error.localizedDescription)"),
                    start: start
                )
            }
        }
        #endif

        let fallback = ProceduralRoleplayFallback.generate(for: request, setting: chosenSetting)
        return assembleRoleplayOutcome(
            scenario: fallback,
            request: request,
            setting: chosenSetting,
            source: .proceduralFallback(reason: describeUnavailableStatus(status)),
            start: start
        )
    }

    private func assembleRoleplayOutcome(
        scenario: GeneratedRoleplayScenario,
        request: RoleplayGenerationRequest,
        setting: String,
        source: PronunciationGenerationSource,
        start: Date
    ) -> GeneratedRoleplayOutcome {
        let allText = ([scenario.openingLine] + scenario.starterPrompts).joined(separator: " ")
        let knownTokens = Set(
            allText
                .lowercased()
                .components(separatedBy: CharacterSet.alphanumerics.inverted)
                .filter { !$0.isEmpty }
        )
        let mastery = LearnerMasterySnapshot(
            language: request.language,
            cefrLevel: request.cefrLevel,
            knownLemmas: knownTokens
        )
        let primaryScene = scenario.sceneConceptKey.trimmingCharacters(in: .whitespacesAndNewlines)
        let validScenes = [
            primaryScene.isEmpty ? "cafe_order" : primaryScene,
            "scn_coffee_cup_desk",
            "scn_park_walk_into"
        ]
        return GeneratedRoleplayOutcome(
            title: scenario.title,
            personaName: scenario.personaName,
            objective: scenario.objective,
            scenarioBrief: scenario.scenarioBrief,
            openingLine: scenario.openingLine,
            starterPrompts: scenario.starterPrompts,
            validSceneIDs: validScenes,
            mastery: mastery,
            settingUsed: setting,
            source: source,
            generationTimeMs: Date().timeIntervalSince(start) * 1000.0
        )
    }

    // MARK: 3E. TEF / TCF Expression Orale Simulator (Subject, Examiner Turn, Official Rubric)

    /// Generates an authentic randomized TEF Section A/B or TCF Tâche 1/2/3 prompt document in French.
    public func generateExamSubject(
        taskType: FrenchExamTaskType,
        targetLevel: CEFRLevel,
        dialect: EFIGSDialect = .frCA,
        recentTitles: [String] = []
    ) async -> ExamSubjectOutcome {
        let start = Date()
        let topic = taskType.topicPool.randomElement() ?? "vie quotidienne et services"
        let status = await availabilityStatus(for: dialect)

        #if canImport(FoundationModels)
        if case .available = status {
            let instructions = """
            You are an official \(taskType.suite.fullName) Expression Orale exam author writing exclusively in natural French (\(dialect.rawValue)).
            Task format: \(taskType.shortLabel) — \(taskType.frenchTitle).
            Required register: \(taskType.requiredRegisterLabel).
            Target difficulty: CEFR \(targetLevel.rawValue).
            Keep documentTitle concise (3-7 words, no awkward punctuation) and helpfulStarters very short (max 8 words each).
            """

            var promptLines = [
                "Exam task: \(taskType.suite.rawValue) \(taskType.shortLabel) (\(taskType.frenchTitle))",
                "Topic seed: \(topic)",
                "Target CEFR level: \(targetLevel.rawValue)",
                "Variation nonce: \(UInt32.random(in: 1000...999_999))"
            ]
            if !recentTitles.isEmpty {
                promptLines.append("Do not repeat these previous titles: \(recentTitles.suffix(5).joined(separator: " | "))")
            }

            let options = GenerationOptions(
                sampling: .random(probabilityThreshold: 0.90, seed: UInt64.random(in: 1...UInt64.max)),
                temperature: 0.92,
                maximumResponseTokens: 420
            )
            let session = LanguageModelSession(instructions: instructions)
            do {
                let response = try await session.respond(
                    to: promptLines.joined(separator: "\n"),
                    generating: GeneratedExamSubject.self,
                    options: options
                )
                let subject = response.content
                if !subject.documentBody.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                    return ExamSubjectOutcome(
                        taskType: taskType,
                        targetLevel: targetLevel,
                        dialect: dialect,
                        subject: subject,
                        topicUsed: topic,
                        source: .appleFoundationModels,
                        generationTimeMs: Date().timeIntervalSince(start) * 1000.0
                    )
                }
            } catch {
                let fallback = ProceduralTEFTCFFallback.subject(for: taskType, topic: topic)
                return ExamSubjectOutcome(
                    taskType: taskType,
                    targetLevel: targetLevel,
                    dialect: dialect,
                    subject: fallback,
                    topicUsed: topic,
                    source: .proceduralFallback(reason: "AFM error: \(error.localizedDescription)"),
                    generationTimeMs: Date().timeIntervalSince(start) * 1000.0
                )
            }
        }
        #endif

        let fallback = ProceduralTEFTCFFallback.subject(for: taskType, topic: topic)
        return ExamSubjectOutcome(
            taskType: taskType,
            targetLevel: targetLevel,
            dialect: dialect,
            subject: fallback,
            topicUsed: topic,
            source: .proceduralFallback(reason: describeUnavailableStatus(status)),
            generationTimeMs: Date().timeIntervalSince(start) * 1000.0
        )
    }

    /// Generates one live in-character examiner reply for a TEF/TCF speaking task.
    public func generateExamExaminerReply(
        candidateUtterance: String,
        exam: ExamSubjectOutcome,
        transcript: [ExamTranscriptEntry]
    ) async -> ExamExaminerTurnOutcome {
        let start = Date()
        let status = await availabilityStatus(for: exam.dialect)
        let candidateCount = transcript.filter { $0.speaker == .candidate }.count

        #if canImport(FoundationModels)
        if case .available = status {
            let instructions = """
            \(exam.taskType.examinerBehaviorPrompt)
            Persona: \(exam.subject.examinerPersona)
            Exam Document: \(exam.subject.documentTitle) — \(exam.subject.documentBody)
            Target difficulty: CEFR \(exam.targetLevel.rawValue). Dialect: \(exam.dialect.rawValue).
            Stay 100% in French. Never break character. Do not repeat prior replies.
            """

            let recentLines = transcript.suffix(8).map { entry in
                let who = entry.speaker == .candidate ? "Candidat" : "Examinateur"
                return "\(who): \(entry.text)"
            }.joined(separator: "\n")

            let prompt = """
            Recent dialogue:
            \(recentLines)

            Latest candidate turn: "\(candidateUtterance)"
            Reply in character now in French (1-3 crisp sentences).
            """
            let options = GenerationOptions(
                sampling: .random(probabilityThreshold: 0.90),
                temperature: 0.78,
                maximumResponseTokens: 200
            )
            let session = LanguageModelSession(instructions: instructions)
            do {
                let response = try await session.respond(
                    to: prompt,
                    generating: ExamExaminerTurn.self,
                    options: options
                )
                var turn = response.content
                let cleanReply = turn.examinerReply.trimmingCharacters(in: .whitespacesAndNewlines)
                if !cleanReply.isEmpty {
                    var cleanRecast = turn.grammarRecast?.trimmingCharacters(in: .whitespacesAndNewlines)
                    if let r = cleanRecast?.lowercased(), ["", "nil", "null", "none", "n/a", "aucune", "ras"].contains(r) {
                        cleanRecast = nil
                    }
                    turn = ExamExaminerTurn(
                        examinerReply: cleanReply,
                        grammarRecast: cleanRecast,
                        raisedChallenge: turn.raisedChallenge
                    )
                    return ExamExaminerTurnOutcome(
                        turn: turn,
                        source: .appleFoundationModels,
                        generationTimeMs: Date().timeIntervalSince(start) * 1000.0
                    )
                }
            } catch {
                let fallback = ProceduralTEFTCFFallback.examinerTurn(for: exam.taskType, turnIndex: max(0, candidateCount - 1))
                return ExamExaminerTurnOutcome(
                    turn: fallback,
                    source: .proceduralFallback(reason: "AFM error: \(error.localizedDescription)"),
                    generationTimeMs: Date().timeIntervalSince(start) * 1000.0
                )
            }
        }
        #endif

        let fallback = ProceduralTEFTCFFallback.examinerTurn(for: exam.taskType, turnIndex: max(0, candidateCount - 1))
        return ExamExaminerTurnOutcome(
            turn: fallback,
            source: .proceduralFallback(reason: describeUnavailableStatus(status)),
            generationTimeMs: Date().timeIntervalSince(start) * 1000.0
        )
    }

    /// Evaluates the full TEF/TCF speaking transcript using a hybrid deterministic + AFM grader:
    /// computes objective completion metrics, isolates ONLY candidate utterances to prevent speaker bleed,
    /// and deterministically calibrates CEFR <-> NCLC via official IRCC bands.
    public func evaluateExamPerformance(
        exam: ExamSubjectOutcome,
        transcript: [ExamTranscriptEntry],
        elapsedSeconds: Int = 0
    ) async -> ExamEvaluationOutcome {
        let start = Date()
        let metrics = ExamObjectiveMetrics.compute(
            transcript: transcript,
            taskType: exam.taskType,
            elapsedSeconds: elapsedSeconds
        )
        let status = await availabilityStatus(for: exam.dialect)

        #if canImport(FoundationModels)
        if case .available = status {
            let instructions = """
            You are a strict, certified \(exam.taskType.suite.fullName) Expression Orale grader.
            CRITICAL RULES:
            1. Evaluate ONLY the section titled 'PAROLES DU CANDIDAT UNIQUEMENT'. NEVER quote or credit examiner lines as candidate strengths.
            2. Respect the objective completion metrics provided below: if the candidate stopped early or asked too few questions, score taskCompletionScore strictly low (1-5).
            3. Score each of the 4 criteria honestly from 1 to 10.
            4. Write overallSummary, strengths, and improvements concisely in French, quoting actual errors from the candidate's own lines with improved French rewrites.
            """

            let candidateLines = transcript
                .filter { $0.speaker == .candidate }
                .enumerated()
                .map { idx, entry in "[\(idx + 1)] \(entry.text)" }
                .joined(separator: "\n")

            let examinerContext = transcript
                .filter { $0.speaker == .examiner }
                .suffix(5)
                .map { "- \($0.text)" }
                .joined(separator: "\n")

            let completionPct = Int((metrics.completionRatio * 100.0).rounded())
            let targetQInfo = metrics.targetQuestions.map { "Questions posées par le candidat : \(metrics.questionsAsked)/\($0)." } ?? "Interventions candidat : \(metrics.candidateTurns)."

            let prompt = """
            Épreuve : \(exam.taskType.suite.rawValue) \(exam.taskType.shortLabel) (\(exam.taskType.frenchTitle)) — Registre requis : \(exam.taskType.requiredRegisterLabel)
            Sujet : \(exam.subject.documentTitle)
            Consigne : \(exam.subject.candidateInstructions)
            Métriques objectives : \(targetQInfo) Mots du candidat : \(metrics.candidateWords). Complétion estimée : \(completionPct)% (\(metrics.isPartialEvaluation ? "ÉPREUVE INCOMPLÈTE / PARTIELLE" : "Épreuve substantielle")).

            === PAROLES DU CANDIDAT UNIQUEMENT (À ÉVALUER) ===
            \(candidateLines.isEmpty ? "(Aucune parole enregistrée)" : candidateLines)

            === CONTEXTE EXAMINATEUR (NE PAS NOTER / NE PAS CRÉDITER AU CANDIDAT) ===
            \(examinerContext)

            Produis maintenant le rapport d'évaluation strict.
            """
            let options = GenerationOptions(
                sampling: .random(probabilityThreshold: 0.85),
                temperature: 0.35,
                maximumResponseTokens: 420
            )
            let session = LanguageModelSession(instructions: instructions)
            do {
                let response = try await session.respond(
                    to: prompt,
                    generating: ExamEvaluationReport.self,
                    options: options
                )
                let calibrated = IRCCScoreCalibrator.calibrate(
                    raw: response.content,
                    metrics: metrics
                )
                return ExamEvaluationOutcome(
                    report: calibrated,
                    metrics: metrics,
                    source: .appleFoundationModels,
                    generationTimeMs: Date().timeIntervalSince(start) * 1000.0
                )
            } catch {
                let fallback = ProceduralTEFTCFFallback.evaluation(
                    transcript: transcript,
                    taskType: exam.taskType,
                    metrics: metrics
                )
                return ExamEvaluationOutcome(
                    report: fallback,
                    metrics: metrics,
                    source: .proceduralFallback(reason: "AFM error: \(error.localizedDescription)"),
                    generationTimeMs: Date().timeIntervalSince(start) * 1000.0
                )
            }
        }
        #endif

        let fallback = ProceduralTEFTCFFallback.evaluation(
            transcript: transcript,
            taskType: exam.taskType,
            metrics: metrics
        )
        return ExamEvaluationOutcome(
            report: fallback,
            metrics: metrics,
            source: .proceduralFallback(reason: describeUnavailableStatus(status)),
            generationTimeMs: Date().timeIntervalSince(start) * 1000.0
        )
    }

    /// Evaluates any general EFIGS Roleplay conversation (FR, DE, IT, ES, EN) on-device with AFM
    /// using isolated candidate turns and calibrated CEFR bands.
    public func evaluateRoleplayConversation(
        language: EFIGSLanguage,
        dialect: EFIGSDialect,
        targetLevel: CEFRLevel,
        scenarioBrief: String,
        learnerUtterances: [String]
    ) async -> ExamEvaluationOutcome {
        let start = Date()
        let syntheticTranscript = learnerUtterances.map { ExamTranscriptEntry(speaker: .candidate, text: $0) }
        let metrics = ExamObjectiveMetrics.compute(
            transcript: syntheticTranscript,
            taskType: .tcfTache1,
            elapsedSeconds: 0
        )
        let status = await availabilityStatus(for: dialect)

        #if canImport(FoundationModels)
        if case .available = status {
            let instructions = """
            You are a certified \(language.englishName) (\(dialect.rawValue)) CEFR speaking evaluator.
            Evaluate ONLY the learner's lines below against CEFR A1–C1 criteria.
            Score all 4 criteria honestly from 1 to 10.
            Write overallSummary, strengths, and improvements clearly in English with concrete corrected \(language.nativeName) phrasing examples.
            """
            let numbered = learnerUtterances.enumerated().map { "[\($0.offset + 1)] \($0.element)" }.joined(separator: "\n")
            let prompt = """
            Language: \(language.nativeName) (\(dialect.rawValue)) | Target: \(targetLevel.rawValue)
            Scenario: \(scenarioBrief)
            Learner words: \(metrics.candidateWords) across \(metrics.candidateTurns) turns.

            Learner turns:
            \(numbered.isEmpty ? "(none)" : numbered)
            """
            let options = GenerationOptions(
                sampling: .random(probabilityThreshold: 0.85),
                temperature: 0.35,
                maximumResponseTokens: 400
            )
            let session = LanguageModelSession(instructions: instructions)
            do {
                let response = try await session.respond(
                    to: prompt,
                    generating: ExamEvaluationReport.self,
                    options: options
                )
                let calibrated = IRCCScoreCalibrator.calibrate(raw: response.content, metrics: metrics)
                return ExamEvaluationOutcome(
                    report: calibrated,
                    metrics: metrics,
                    source: .appleFoundationModels,
                    generationTimeMs: Date().timeIntervalSince(start) * 1000.0
                )
            } catch {
                // Fall through to deterministic estimate below.
            }
        }
        #endif

        let base = metrics.candidateWords >= 45 ? 7 : (metrics.candidateWords >= 20 ? 5 : 4)
        let raw = ExamEvaluationReport(
            estimatedCEFR: targetLevel.rawValue,
            estimatedNCLC: "NCLC 5",
            taskCompletionScore: base,
            fluencyCoherenceScore: base,
            lexicalRangeScore: base,
            grammarAccuracyScore: base,
            overallSummary: "You completed \(metrics.candidateTurns) turns (\(metrics.candidateWords) words) in \(language.nativeName). Keep expanding each response with connectors and complete clauses.",
            strengths: ["Active participation in \(language.nativeName).", "Relevant vocabulary for the scenario."],
            improvements: ["Aim for 3+ full-sentence turns with logical connectors.", "Practice natural register and verb tense consistency."]
        )
        return ExamEvaluationOutcome(
            report: IRCCScoreCalibrator.calibrate(raw: raw, metrics: metrics),
            metrics: metrics,
            source: .proceduralFallback(reason: describeUnavailableStatus(status)),
            generationTimeMs: Date().timeIntervalSince(start) * 1000.0
        )
    }

    // MARK: 4. Live Camera Immersion Drill Proposal

    public func generateCameraDrill(
        compactSceneJSON: String,
        primaryConcept: String,
        language: EFIGSLanguage,
        dialect: EFIGSDialect,
        mastery: LearnerMasterySnapshot
    ) async -> CameraDrillProposal {
        #if canImport(FoundationModels)
        if case .available = await availabilityStatus(for: dialect) {
            let instructions = """
            Map detected camera objects into one short \(language.nativeName) sentence at \(mastery.cefrLevel.rawValue).
            Call fetchMinimalPairScenes and lookupVerifiedLexicon to pick up to 3 contrasting curated scene IDs.
            """
            let session = makeSession(language: language, cefrLevel: mastery.cefrLevel, instructions: instructions)
            let prompt = "Camera scene JSON: \(compactSceneJSON)"
            if let response = try? await session.respond(to: prompt, generating: CameraDrillProposal.self),
               let check = try? await verifier.verifySentence(
                   response.content.targetSentence,
                   language: language,
                   dialect: dialect,
                   mastery: mastery
               ),
               check.isValid {
                return response.content
            }
        }
        #endif

        // Deterministic Camera fallback grounded directly in SceneGraphRepository.
        let candidates = (try? await repository.findMinimalPairs(
            axis: ContrastAxis.preposition.rawValue,
            concept: primaryConcept,
            language: language,
            limit: 3
        )) ?? []
        let fallbackSentence: String
        switch language {
        case .french: fallbackSentence = "La tasse est sur la table."
        case .german: fallbackSentence = "Sie geht in den Park."
        case .italian: fallbackSentence = "La palla è rossa."
        case .spanish: fallbackSentence = "La taza está en la mesa."
        case .english: fallbackSentence = "The cup is on the table."
        }
        return CameraDrillProposal(
            targetSentence: fallbackSentence,
            contrastAxis: ContrastAxis.preposition.rawValue,
            detectedConcept: primaryConcept,
            contrastingSceneIds: candidates.map(\.id),
            microHint: language == .french ? "Regarde l'objet devant toi." : "Focus on the object in your photo."
        )
    }

    // MARK: Private Session & Compaction Helpers

    #if canImport(FoundationModels)
    private func resolveContextSize(for model: SystemLanguageModel) -> Int {
        // iOS 26.4+ / iOS 27 exposes dynamic contextSize; default safely to 4,096 tokens.
        4_096
    }

    private func makeSession(
        language: EFIGSLanguage,
        cefrLevel: CEFRLevel,
        instructions: String
    ) -> LanguageModelSession {
        let tools: [any Tool] = [
            SceneGraphTool(repository: repository, language: language),
            LexiconLookupTool(repository: repository, language: language),
            LearnerMasteryTool(fsrsStore: fsrsStore, language: language, cefrLevel: cefrLevel)
        ]
        return LanguageModelSession(tools: tools, instructions: instructions)
    }

    private func roleplayInstructions(
        language: EFIGSLanguage,
        cefrLevel: CEFRLevel,
        scenarioBrief: String
    ) -> String {
        """
        You are an in-character \(language.nativeName) partner in a visual immersion story (\(cefrLevel.rawValue)).
        Scenario: \(scenarioBrief)
        Rules: Stay 100% in \(language.nativeName). Keep replies to 1-2 short sentences (i+1). Gently recast grammar errors in recastCorrection without lecturing.
        """
    }

    private func ensureActiveRoleplaySession(
        language: EFIGSLanguage,
        cefrLevel: CEFRLevel,
        scenarioBrief: String
    ) -> LanguageModelSession {
        if let roleplaySession { return roleplaySession }
        let created = rebuildRoleplaySessionFromCompactor(
            language: language,
            cefrLevel: cefrLevel,
            scenarioBrief: scenarioBrief
        )
        return created
    }

    private func performSessionCompaction(
        language: EFIGSLanguage,
        cefrLevel: CEFRLevel,
        scenarioBrief: String
    ) async {
        let historyText = compactor.renderCarryoverContext()
        let summarySession = LanguageModelSession(
            instructions: "Compress the conversation into <= 60 tokens preserving story state and up to 3 grammar focus points."
        )
        if let response = try? await summarySession.respond(
            to: historyText,
            generating: SessionCompactionSummary.self
        ) {
            compactor.applyCompaction(summary: response.content)
        } else {
            compactor.deterministicCompact()
        }
        _ = rebuildRoleplaySessionFromCompactor(
            language: language,
            cefrLevel: cefrLevel,
            scenarioBrief: scenarioBrief
        )
    }

    @discardableResult
    private func rebuildRoleplaySessionFromCompactor(
        language: EFIGSLanguage,
        cefrLevel: CEFRLevel,
        scenarioBrief: String
    ) -> LanguageModelSession {
        let carryover = compactor.renderCarryoverContext()
        let base = roleplayInstructions(language: language, cefrLevel: cefrLevel, scenarioBrief: scenarioBrief)
        let fullInstructions = carryover.isEmpty ? base : "\(base)\n\nConversation so far:\n\(carryover)"
        // Tool-free session keeps roleplay replies fast, focused, and maximizes the 4,096-token budget.
        let fresh = LanguageModelSession(instructions: fullInstructions)
        fresh.prewarm()
        roleplaySession = fresh
        return fresh
    }
    #endif

    // MARK: Deterministic Fallbacks (Zero-Crash Guarantee)

    private func deterministicRepairFallback(
        axis: ContrastAxis,
        language: EFIGSLanguage,
        dialect: EFIGSDialect,
        reason: String
    ) async -> ContrastRepairResult {
        let template = (try? await repository.fallbackRepairTemplate(
            axis: axis,
            language: language,
            dialect: dialect
        )) ?? InMemorySceneGraphRepository.defaultFallbackTemplate(axis: axis, language: language)

        let drill = ContrastRepairDrill(
            sentenceA: template.sentenceA,
            sceneAId: template.sceneAId,
            sentenceB: template.sentenceB,
            sceneBId: template.sceneBId,
            microHint: template.microHint
        )
        return ContrastRepairResult(drill: drill, usedDeterministicFallback: true, fallbackReason: reason)
    }

    private func scriptedMilestoneFallback(
        learnerTranscript: String,
        validSceneIDs: [String],
        language: EFIGSLanguage,
        didCompact: Bool
    ) -> MilestoneTurnResult {
        let turnCount = compactor.recentTurns.filter { $0.role == .learner }.count
        let nextScene = validSceneIDs.isEmpty
            ? "scn_coffee_cup_desk"
            : validSceneIDs[min(turnCount, validSceneIDs.count - 1)]
        let options: [String]
        switch language {
        case .french:
            options = [
                "D'accord ! Vous désirez autre chose avec cela ?",
                "Parfait, je vous prépare ça tout de suite ! Vous restez sur place ?",
                "Très bien ! Merci beaucoup, bonne journée !"
            ]
        case .german:
            options = [
                "Alles klar! Möchten Sie sonst noch etwas dazu?",
                "Sehr gut, ich mache das sofort fertig! Zum Hiertrinken oder zum Mitnehmen?",
                "Perfekt, vielen Dank und einen schönen Tag noch!"
            ]
        case .italian:
            options = [
                "Perfetto! Desidera qualcos'altro insieme?",
                "Benissimo, arriva subito! Si accomoda al tavolo?",
                "Ottimo! Grazie mille e buona giornata!"
            ]
        case .spanish:
            options = [
                "¡Perfecto! ¿Desea algo más para acompañar?",
                "¡Muy bien, enseguida se lo traigo! ¿Es para tomar aquí?",
                "¡Estupendo! Muchas gracias y que tenga un buen día."
            ]
        case .english:
            options = [
                "Sounds great! Would you like anything else with that?",
                "Got it, I'll get that right away! Is that for here or to go?",
                "Wonderful! Thank you so much, and have a great day!"
            ]
        }
        let replyText = options[min(max(turnCount - 1, 0), options.count - 1)]
        let reply = MilestoneReply(
            spokenReply: replyText,
            recastCorrection: nil,
            nextSceneId: nextScene,
            objectiveMet: turnCount >= 3
        )
        compactor.appendTurn(role: .tutor, text: replyText)
        return MilestoneTurnResult(
            reply: reply,
            usedDeterministicFallback: true,
            didCompactContext: didCompact,
            estimatedTokenUsageRatio: compactor.usageRatio
        )
    }

    private func deterministicPhoneticTip(targetIPA: String, language: EFIGSLanguage) -> ArticulationCoachingTip {
        switch (language, targetIPA) {
        case (.french, "y"):
            return ArticulationCoachingTip(
                targetPhoneme: "/y/",
                mouthPositionCue: "Say /i/ with your tongue forward, then tightly round your lips as for /u/.",
                minimalPairWordA: "tu",
                minimalPairWordB: "tout",
                encouragement: "Très bien, essaie encore une fois !"
            )
        case (.italian, "l"), (.italian, "lː"):
            return ArticulationCoachingTip(
                targetPhoneme: "/lː/",
                mouthPositionCue: "Hold the tongue tip against the ridge behind your top teeth twice as long.",
                minimalPairWordA: "palla",
                minimalPairWordB: "pala",
                encouragement: "Ottimo, allunga bene la doppia L!"
            )
        case (.german, "aː"):
            return ArticulationCoachingTip(
                targetPhoneme: "/aː/",
                mouthPositionCue: "Keep your jaw relaxed and sustain the vowel cleanly before closing into /t/.",
                minimalPairWordA: "Staat",
                minimalPairWordB: "Stadt",
                encouragement: "Sehr gut, dehne den langen Vokal!"
            )
        default:
            return ArticulationCoachingTip(
                targetPhoneme: "/\(targetIPA)/",
                mouthPositionCue: "Listen at 0.75× speed and match the exact lip shape and airflow duration.",
                minimalPairWordA: "pair A",
                minimalPairWordB: "pair B",
                encouragement: "Listen closely and try again."
            )
        }
    }
}
