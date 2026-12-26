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
            guard model.supportsLocale(dialect.locale) else {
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
        scenarioBrief: String
    ) async {
        activeLanguage = language
        activeCEFR = cefrLevel

        guard case .available(let ctxSize) = await availabilityStatus(for: dialect) else {
            return
        }
        if compactor.contextSize != ctxSize {
            compactor = ContextWindowCompactor(contextSize: ctxSize)
        }

        #if canImport(FoundationModels)
        let session = makeSession(
            language: language,
            cefrLevel: cefrLevel,
            instructions: roleplayInstructions(language: language, cefrLevel: cefrLevel, scenarioBrief: scenarioBrief)
        )
        roleplaySession = session
        session.prewarm()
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
        Always call fetchMinimalPairScenes and lookupVerifiedLexicon before answering.
        Produce a 2-card minimal-pair drill contrasting ONLY \(mistakeAxis.promptDescription).
        Use verified vocabulary at \(mastery.cefrLevel.rawValue). Never output English translations.
        """
        let prompt = "Contrast axis: \(mistakeAxis.rawValue). Concept: \(concept). Known lemmas sample: \(mastery.knownLemmas.prefix(20).joined(separator: ", "))."

        // Allow at most 1 retry if LinguisticVerifier flags an unverified inflection or i+1 overflow.
        for attempt in 0..<2 {
            do {
                let session = makeSession(language: language, cefrLevel: mastery.cefrLevel, instructions: instructions)
                let adjustedPrompt = attempt == 0
                    ? prompt
                    : "\(prompt) STRICT RETRY: use ONLY inflections returned by lookupVerifiedLexicon and exact scene IDs from fetchMinimalPairScenes."

                let response = try await session.respond(to: adjustedPrompt, generating: ContrastRepairDrill.self)
                let drill = response.content

                let verification = try await verifier.verifyContrastRepair(
                    sentenceA: drill.sentenceA,
                    sceneAId: drill.sceneAId,
                    sentenceB: drill.sentenceB,
                    sceneBId: drill.sceneBId,
                    microHint: drill.microHint,
                    language: language,
                    dialect: dialect,
                    mastery: mastery,
                    contrastAxis: mistakeAxis
                )
                if verification.isValid {
                    return ContrastRepairResult(drill: drill, usedDeterministicFallback: false)
                }
            } catch let genError as LanguageModelSession.GenerationError {
                switch genError {
                case .exceededContextWindowSize, .guardrailViolation, .unsupportedLanguageOrLocale:
                    return await deterministicRepairFallback(
                        axis: mistakeAxis,
                        language: language,
                        dialect: dialect,
                        reason: "generation_error:\(genError)"
                    )
                default:
                    continue
                }
            } catch {
                break
            }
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
        compactor.appendTurn(role: .learner, text: learnerTranscript)
        var didCompact = false

        let status = await availabilityStatus(for: dialect)
        guard case .available = status else {
            return scriptedMilestoneFallback(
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
        Allowed nextSceneId values: [\(allowedScenes)]
        Reply in character in \(language.nativeName), 1-2 short sentences, strictly i+1 (<= 1 new word).
        """

        do {
            let response = try await session.respond(to: prompt, generating: MilestoneReply.self)
            let reply = response.content

            let check = try await verifier.verifyMilestoneReply(
                spokenReply: reply.spokenReply,
                nextSceneId: reply.nextSceneId,
                validSceneIDs: Set(validSceneIDs),
                language: language,
                dialect: dialect,
                mastery: mastery
            )
            if check.isValid {
                compactor.appendTurn(role: .tutor, text: reply.spokenReply)
                return MilestoneTurnResult(
                    reply: reply,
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
                if let retry = try? await fresh.respond(to: prompt, generating: MilestoneReply.self) {
                    compactor.appendTurn(role: .tutor, text: retry.content.spokenReply)
                    return MilestoneTurnResult(
                        reply: retry.content,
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
            validSceneIDs: validSceneIDs,
            language: language,
            didCompact: didCompact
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
        let fullInstructions = carryover.isEmpty ? base : "\(base)\n\nCarryover Memory:\n\(carryover)"
        let fresh = makeSession(language: language, cefrLevel: cefrLevel, instructions: fullInstructions)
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
        validSceneIDs: [String],
        language: EFIGSLanguage,
        didCompact: Bool
    ) -> MilestoneTurnResult {
        let nextScene = validSceneIDs.first ?? "scn_coffee_cup_desk"
        let replyText: String
        switch language {
        case .french: replyText = "Très bien ! Tu veux la pomme ou la tasse ?"
        case .german: replyText = "Sehr gut! Gehst du jetzt in den Park?"
        case .italian: replyText = "Perfetto! Vuoi la palla rossa?"
        case .spanish: replyText = "¡Muy bien! ¿Qué prefieres ahora?"
        case .english: replyText = "Great! What would you like next?"
        }
        let reply = MilestoneReply(
            spokenReply: replyText,
            recastCorrection: nil,
            nextSceneId: nextScene,
            objectiveMet: false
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
