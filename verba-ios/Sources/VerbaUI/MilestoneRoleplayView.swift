#if canImport(SwiftUI)
import SwiftUI
import Observation
import VerbaCore
import VerbaCurriculum
import VerbaSpeech
import VerbaAI

// MARK: - Roleplay Message Model

public struct RoleplayBubble: Identifiable, Hashable, Sendable {
    public enum Sender: String, Sendable {
        case learner
        case tutor
    }

    public let id: UUID
    public let sender: Sender
    public let text: String
    /// Gentle target-language recast badge (shown unobtrusively when `MilestoneReply.recastCorrection != nil`).
    public let gentleRecast: String?
    public let timestamp: Date

    public init(
        id: UUID = UUID(),
        sender: Sender,
        text: String,
        gentleRecast: String? = nil,
        timestamp: Date = Date()
    ) {
        self.id = id
        self.sender = sender
        self.text = text
        self.gentleRecast = gentleRecast
        self.timestamp = timestamp
    }
}

// MARK: - Observable ViewModel

@MainActor
@Observable
public final class MilestoneRoleplayViewModel {
    public let scenarioTitle: String
    public let scenarioBrief: String
    public let language: EFIGSLanguage
    public let dialect: EFIGSDialect
    public let validSceneIDs: [String]

    public private(set) var currentSceneID: String
    public private(set) var messages: [RoleplayBubble] = []
    public private(set) var liveVolatileTranscript: String = ""
    public private(set) var isListening: Bool = false
    public private(set) var isThinking: Bool = false
    public private(set) var objectiveMet: Bool = false
    public private(set) var didCompactContext: Bool = false
    public private(set) var contextUsageRatio: Double = 0.0
    public var slowTutorPlayback: Bool = false

    private let speechSession: SpeechEvaluationSession
    private let tutorEngine: TutorEngine
    private let ttsEngine: any SpeechSynthesizing
    private let masterySnapshot: LearnerMasterySnapshot

    public init(
        scenarioTitle: String,
        scenarioBrief: String,
        openingTutorLine: String,
        validSceneIDs: [String],
        language: EFIGSLanguage,
        dialect: EFIGSDialect,
        speechSession: SpeechEvaluationSession,
        tutorEngine: TutorEngine,
        ttsEngine: any SpeechSynthesizing,
        masterySnapshot: LearnerMasterySnapshot
    ) {
        self.scenarioTitle = scenarioTitle
        self.scenarioBrief = scenarioBrief
        self.validSceneIDs = validSceneIDs
        self.currentSceneID = validSceneIDs.first ?? "scn_coffee_cup_desk"
        self.language = language
        self.dialect = dialect
        self.speechSession = speechSession
        self.tutorEngine = tutorEngine
        self.ttsEngine = ttsEngine
        self.masterySnapshot = masterySnapshot
        self.messages = [RoleplayBubble(sender: .tutor, text: openingTutorLine)]
    }

    /// Pre-warms `LanguageModelSession` KV prefixes on the Neural Engine while speaking the opening line.
    public func startScenario() async {
        async let prewarm: Void = tutorEngine.prewarmRoleplaySession(
            language: language,
            dialect: dialect,
            cefrLevel: masterySnapshot.cefrLevel,
            scenarioBrief: scenarioBrief
        )
        if let opening = messages.first?.text {
            try? await ttsEngine.speak(
                opening,
                dialect: dialect,
                rate: slowTutorPlayback ? .slowArticulation : .natural,
                voiceID: nil
            )
        }
        _ = await prewarm
    }

    public func toggleVoiceTurn() async {
        if isListening {
            await speechSession.stopListening()
            return
        }

        liveVolatileTranscript = ""
        isListening = true

        // Build a lightweight open-turn sentinel sentence for SpeechAnalyzer + VAD capture.
        let openTurnSentence = VerifiedSentence(
            id: "roleplay_turn",
            language: language,
            dialect: dialect,
            text: "",
            cefrLevel: masterySnapshot.cefrLevel,
            lemmas: [],
            ipaTokens: [],
            ipaTranscription: ""
        )

        do {
            let evaluation = try await speechSession.evaluateUtterance(
                targetSentence: openTurnSentence,
                dialect: dialect,
                onReadyToSpeak: {},
                onVolatileText: { [weak self] partial in
                    Task { @MainActor in
                        self?.liveVolatileTranscript = partial
                    }
                }
            )
            isListening = false
            let spoken = evaluation.finalTranscript.trimmingCharacters(in: .whitespacesAndNewlines)
            let finalText = spoken.isEmpty ? liveVolatileTranscript : spoken
            liveVolatileTranscript = ""

            if !finalText.isEmpty {
                await submitLearnerUtterance(finalText)
            }
        } catch {
            isListening = false
            liveVolatileTranscript = ""
        }
    }

    public func submitLearnerUtterance(_ text: String) async {
        messages.append(RoleplayBubble(sender: .learner, text: text))
        isThinking = true
        defer { isThinking = false }

        let turnResult = await tutorEngine.generateMilestoneReply(
            learnerTranscript: text,
            scenarioBrief: scenarioBrief,
            validSceneIDs: validSceneIDs,
            language: language,
            dialect: dialect,
            mastery: masterySnapshot
        )

        didCompactContext = turnResult.didCompactContext
        contextUsageRatio = turnResult.estimatedTokenUsageRatio
        currentSceneID = turnResult.reply.nextSceneId
        objectiveMet = turnResult.reply.objectiveMet

        let tutorBubble = RoleplayBubble(
            sender: .tutor,
            text: turnResult.reply.spokenReply,
            gentleRecast: turnResult.reply.recastCorrection
        )
        messages.append(tutorBubble)

        try? await ttsEngine.speak(
            turnResult.reply.spokenReply,
            dialect: dialect,
            rate: slowTutorPlayback ? .slowArticulation : .natural,
            voiceID: nil
        )
    }

    public func replayTutorBubble(_ bubble: RoleplayBubble) async {
        try? await ttsEngine.speak(
            bubble.text,
            dialect: dialect,
            rate: slowTutorPlayback ? .slowArticulation : .natural,
            voiceID: nil
        )
    }
}

// MARK: - Visual Milestone Roleplay View

public struct MilestoneRoleplayView: View {
    @Bindable private var viewModel: MilestoneRoleplayViewModel

    public init(viewModel: MilestoneRoleplayViewModel) {
        self.viewModel = viewModel
    }

    public var body: some View {
        VStack(spacing: 0) {
            storySceneHeader
            conversationTranscript
            liveVolatileBanner
            voiceControlFooter
        }
        .navigationTitle(viewModel.scenarioTitle)
        .task {
            await viewModel.startScenario()
        }
    }

    // MARK: Subviews

    private var storySceneHeader: some View {
        ZStack(alignment: .bottomLeading) {
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .fill(Color.secondary.opacity(0.14))
                .frame(height: 150)
                .overlay {
                    VStack(spacing: 6) {
                        Image(systemName: "theatermasks.fill")
                            .font(.largeTitle)
                            .foregroundStyle(.secondary)
                        Text(viewModel.currentSceneID)
                            .font(.caption.monospaced())
                            .foregroundStyle(.secondary)
                    }
                }

            HStack {
                if viewModel.objectiveMet {
                    Label("Milestone Complete", systemImage: "checkmark.seal.fill")
                        .font(.caption.weight(.bold))
                        .padding(.horizontal, 10)
                        .padding(.vertical, 5)
                        .background(Color.green.opacity(0.9), in: Capsule())
                        .foregroundStyle(.white)
                } else {
                    Label(viewModel.dialect.displayName, systemImage: "bubble.left.and.bubble.right.fill")
                        .font(.caption.weight(.semibold))
                        .padding(.horizontal, 10)
                        .padding(.vertical, 5)
                        .background(.ultraThinMaterial, in: Capsule())
                }
                Spacer()
                if viewModel.didCompactContext {
                    Label("4K Compacted", systemImage: "arrow.triangle.2.circlepath")
                        .font(.caption2.weight(.semibold))
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .background(.ultraThinMaterial, in: Capsule())
                }
            }
            .padding(10)
        }
        .padding(.horizontal, 16)
        .padding(.top, 8)
    }

    private var conversationTranscript: some View {
        ScrollViewReader { proxy in
            ScrollView {
                LazyVStack(spacing: 12) {
                    ForEach(viewModel.messages) { bubble in
                        bubbleRow(bubble)
                            .id(bubble.id)
                    }
                    if viewModel.isThinking {
                        HStack {
                            ProgressView()
                                .controlSize(.small)
                            Text("Thinking on-device…")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                            Spacer()
                        }
                        .padding(.horizontal, 16)
                    }
                }
                .padding(16)
            }
            .onChange(of: viewModel.messages.count) { _, _ in
                if let lastID = viewModel.messages.last?.id {
                    withAnimation {
                        proxy.scrollTo(lastID, anchor: .bottom)
                    }
                }
            }
        }
    }

    private func bubbleRow(_ bubble: RoleplayBubble) -> some View {
        VStack(alignment: bubble.sender == .learner ? .trailing : .leading, spacing: 6) {
            if let recast = bubble.gentleRecast, !recast.isEmpty {
                HStack(spacing: 6) {
                    Image(systemName: "wand.and.stars")
                        .font(.caption2)
                    Text(recast)
                        .font(.caption.weight(.semibold))
                }
                .padding(.horizontal, 10)
                .padding(.vertical, 5)
                .background(Color.teal.opacity(0.16), in: Capsule())
                .foregroundStyle(.teal)
            }

            HStack {
                if bubble.sender == .learner { Spacer(minLength: 44) }
                HStack(spacing: 8) {
                    Text(bubble.text)
                        .font(.body)
                        .fixedSize(horizontal: false, vertical: true)

                    if bubble.sender == .tutor {
                        Button {
                            Task { await viewModel.replayTutorBubble(bubble) }
                        } label: {
                            Image(systemName: "speaker.wave.2.fill")
                                .font(.caption)
                        }
                        .buttonStyle(.plain)
                        .foregroundStyle(.tint)
                    }
                }
                .padding(.horizontal, 14)
                .padding(.vertical, 10)
                .background(
                    bubble.sender == .learner ? Color.accentColor : Color.secondary.opacity(0.14),
                    in: RoundedRectangle(cornerRadius: 16, style: .continuous)
                )
                .foregroundStyle(bubble.sender == .learner ? .white : .primary)

                if bubble.sender == .tutor { Spacer(minLength: 44) }
            }
        }
    }

    @ViewBuilder
    private var liveVolatileBanner: some View {
        if viewModel.isListening || !viewModel.liveVolatileTranscript.isEmpty {
            HStack(spacing: 8) {
                Circle()
                    .fill(Color.red)
                    .frame(width: 8, height: 8)
                Text(viewModel.liveVolatileTranscript.isEmpty ? "Listening via SpeechAnalyzer…" : viewModel.liveVolatileTranscript)
                    .font(.subheadline)
                    .foregroundStyle(.primary)
                    .lineLimit(2)
                Spacer()
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 10)
            .background(Color.red.opacity(0.08))
        }
    }

    private var voiceControlFooter: some View {
        HStack(spacing: 16) {
            Toggle(isOn: $viewModel.slowTutorPlayback) {
                Label("0.75×", systemImage: "tortoise.fill")
                    .font(.caption.weight(.semibold))
            }
            .toggleStyle(.button)
            .controlSize(.small)

            Spacer()

            Button {
                Task { await viewModel.toggleVoiceTurn() }
            } label: {
                Label(
                    viewModel.isListening ? "Finish Turn" : "Speak Reply",
                    systemImage: viewModel.isListening ? "stop.circle.fill" : "mic.circle.fill"
                )
                .font(.headline)
                .padding(.horizontal, 20)
                .padding(.vertical, 11)
                .background(viewModel.isListening ? Color.red : Color.accentColor, in: Capsule())
                .foregroundStyle(.white)
            }
            .disabled(viewModel.isThinking)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
        .background(.bar)
    }
}
#endif
