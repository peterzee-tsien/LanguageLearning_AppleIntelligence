#if canImport(SwiftUI)
import SwiftUI
import Observation
import VerbaCore
import VerbaCurriculum
import VerbaSpeech
import VerbaAI

// MARK: - Progressive Hint Ladder State

public enum HintLadderStage: Int, Comparable, Sendable {
    /// Pure zero-translation immersion (default).
    case none = 0
    /// Tap 1: Highlight the contrasting visual cue and replay target utterance at 0.75× slow articulation.
    case visualHighlightAndSlowAudio = 1
    /// Tap 2: Reveal target-language micro-hint pill (still zero L1 translation).
    case targetLanguageHint = 2

    public static func < (lhs: HintLadderStage, rhs: HintLadderStage) -> Bool {
        lhs.rawValue < rhs.rawValue
    }
}

// MARK: - Observable ViewModel

@MainActor
@Observable
public final class ImmersionGridViewModel {
    public let grid: MinimalPairGrid
    public var showGermanGenderMicroCues: Bool

    public private(set) var hintStage: HintLadderStage = .none
    public private(set) var isEmergencyPeekVisible: Bool = false
    public private(set) var selectedSlotIndex: Int?
    public private(set) var consecutiveMistakes: Int = 0
    public private(set) var isCorrectAnswer: Bool = false
    public private(set) var isPlayingAudio: Bool = false

    // Inline Contrast Repair Sheet state
    public var activeRepairResult: ContrastRepairResult?
    public var isGeneratingRepair: Bool = false

    private let ttsEngine: any SpeechSynthesizing
    private let tutorEngine: TutorEngine
    private let fsrsStore: MultiDimensionalFSRSStore
    private let masterySnapshot: LearnerMasterySnapshot

    public init(
        grid: MinimalPairGrid,
        ttsEngine: any SpeechSynthesizing,
        tutorEngine: TutorEngine,
        fsrsStore: MultiDimensionalFSRSStore,
        masterySnapshot: LearnerMasterySnapshot,
        showGermanGenderMicroCues: Bool = true
    ) {
        self.grid = grid
        self.ttsEngine = ttsEngine
        self.tutorEngine = tutorEngine
        self.fsrsStore = fsrsStore
        self.masterySnapshot = masterySnapshot
        self.showGermanGenderMicroCues = showGermanGenderMicroCues
    }

    public func playTargetPrompt(slow: Bool = false) async {
        guard let target = grid.targetSlot else { return }
        await playText(target.sentence.text, slow: slow)
    }

    public func playText(_ text: String, slow: Bool = false) async {
        isPlayingAudio = true
        defer { isPlayingAudio = false }
        try? await ttsEngine.speak(
            text,
            dialect: grid.dialect,
            rate: slow ? .slowArticulation : .natural,
            voiceID: nil
        )
    }

    public func selectSlot(at index: Int) async {
        selectedSlotIndex = index
        guard let target = grid.targetSlot else { return }

        if index == grid.targetSlotIndex {
            isCorrectAnswer = true
            let rating: ReviewRating = (hintStage == .none && consecutiveMistakes == 0) ? .good : .hard
            await recordFSRS(for: target.sentence, rating: rating)
        } else {
            isCorrectAnswer = false
            consecutiveMistakes += 1
            await recordFSRS(for: target.sentence, rating: .again)

            // Step through progressive hint ladder before surfacing Contrast Repair.
            if hintStage == .none {
                await advanceHintLadder()
            } else if consecutiveMistakes >= 2 {
                await launchContrastRepair(concept: target.scene.conceptKey)
            }
        }
    }

    /// Tap 1 -> Highlight + 0.75× slow audio; Tap 2 -> Target-language hint pill.
    public func advanceHintLadder() async {
        switch hintStage {
        case .none:
            hintStage = .visualHighlightAndSlowAudio
            await playTargetPrompt(slow: true)
        case .visualHighlightAndSlowAudio:
            hintStage = .targetLanguageHint
        case .targetLanguageHint:
            await playTargetPrompt(slow: true)
        }
    }

    public func setEmergencyPeek(active: Bool) {
        isEmergencyPeekVisible = active
    }

    public func launchContrastRepair(concept: String) async {
        isGeneratingRepair = true
        defer { isGeneratingRepair = false }
        activeRepairResult = await tutorEngine.generateContrastRepair(
            mistakeAxis: grid.contrastAxis,
            concept: concept,
            language: grid.language,
            dialect: grid.dialect,
            mastery: masterySnapshot
        )
    }

    private func recordFSRS(for sentence: VerifiedSentence, rating: ReviewRating) async {
        let lexical = Dictionary(uniqueKeysWithValues: sentence.lemmas.map { ($0, rating) })
        let morpho: [String: ReviewRating] = [grid.contrastAxis.rawValue: rating]
        let obs = UtteranceObservation(lexicalRatings: lexical, morphosyntaxRatings: morpho)
        await fsrsStore.record(observation: obs, language: grid.language)
    }
}

// MARK: - 2x2 Minimal-Pair Immersion Grid View

public struct ImmersionGridView: View {
    @Bindable private var viewModel: ImmersionGridViewModel

    private let columns = [
        GridItem(.flexible(), spacing: 14),
        GridItem(.flexible(), spacing: 14)
    ]

    public init(viewModel: ImmersionGridViewModel) {
        self.viewModel = viewModel
    }

    public var body: some View {
        VStack(spacing: 16) {
            promptHeader
            hintBanner
            sceneGrid
            actionFooter
        }
        .padding(16)
        .sheet(item: Binding(
            get: { viewModel.activeRepairResult.map(IdentifiableRepair.init) },
            set: { if $0 == nil { viewModel.activeRepairResult = nil } }
        )) { wrapped in
            ContrastRepairSheet(
                result: wrapped.result,
                dialect: viewModel.grid.dialect,
                onSpeak: { text, slow in
                    Task { await viewModel.playText(text, slow: slow) }
                },
                onDismiss: { viewModel.activeRepairResult = nil }
            )
            .presentationDetents([.medium, .large])
        }
    }

    // MARK: Subviews

    private var promptHeader: some View {
        VStack(spacing: 8) {
            HStack {
                Label(viewModel.grid.dialect.displayName, systemImage: "globe.europe.africa.fill")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(.secondary)
                Spacer()
                if viewModel.grid.language == .german {
                    Toggle("der/die/das", isOn: $viewModel.showGermanGenderMicroCues)
                        .labelsHidden()
                        .toggleStyle(.switch)
                        .scaleEffect(0.8)
                    Text("Gender Cues")
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                }
            }

            if let target = viewModel.grid.targetSlot {
                HStack(spacing: 12) {
                    Button {
                        Task { await viewModel.playTargetPrompt(slow: false) }
                    } label: {
                        Image(systemName: viewModel.isPlayingAudio ? "waveform.circle.fill" : "speaker.wave.2.circle.fill")
                            .font(.system(size: 34))
                            .foregroundStyle(.tint)
                    }
                    .accessibilityLabel("Play prompt audio")

                    VStack(alignment: .leading, spacing: 4) {
                        Text(target.sentence.text)
                            .font(.title3.weight(.semibold))
                            .fixedSize(horizontal: false, vertical: true)

                        if viewModel.isEmergencyPeekVisible, let gloss = target.sentence.emergencyGloss {
                            Text(gloss)
                                .font(.footnote.italic())
                                .foregroundStyle(.orange)
                                .transition(.opacity)
                        }
                    }
                    Spacer()
                }
                .padding(14)
                .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
            }
        }
    }

    @ViewBuilder
    private var hintBanner: some View {
        if viewModel.hintStage >= .targetLanguageHint {
            HStack(spacing: 8) {
                Image(systemName: "lightbulb.fill")
                    .foregroundStyle(.yellow)
                Text(viewModel.grid.targetLanguageHint)
                    .font(.subheadline.weight(.medium))
                Spacer()
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 8)
            .background(Color.yellow.opacity(0.14), in: RoundedRectangle(cornerRadius: 12, style: .continuous))
            .transition(.move(edge: .top).combined(with: .opacity))
        }
    }

    private var sceneGrid: some View {
        LazyVGrid(columns: columns, spacing: 14) {
            ForEach(Array(viewModel.grid.slots.enumerated()), id: \.element.id) { index, slot in
                MinimalPairCard(
                    slot: slot,
                    isSelected: viewModel.selectedSlotIndex == index,
                    isTarget: index == viewModel.grid.targetSlotIndex,
                    isCorrectSelection: viewModel.isCorrectAnswer && viewModel.selectedSlotIndex == index,
                    highlightContrastCue: viewModel.hintStage >= .visualHighlightAndSlowAudio && index == viewModel.grid.targetSlotIndex,
                    showGermanGenderCue: viewModel.grid.language == .german && viewModel.showGermanGenderMicroCues
                ) {
                    Task { await viewModel.selectSlot(at: index) }
                }
            }
        }
    }

    private var actionFooter: some View {
        HStack(spacing: 12) {
            // Progressive Hint Ladder Button (Tap 1: Highlight + 0.75× audio; Tap 2: Target-language hint)
            Button {
                Task { await viewModel.advanceHintLadder() }
            } label: {
                Label(
                    viewModel.hintStage == .none ? "Slow & Highlight" : "Target Hint",
                    systemImage: viewModel.hintStage == .none ? "tortoise.fill" : "sparkles"
                )
                .font(.subheadline.weight(.semibold))
                .frame(maxWidth: .infinity)
            }
            .buttonStyle(.bordered)

            // Long-Press Emergency Peek (zero-translation by default; L1 gloss only while pressed)
            Label("Hold to Peek", systemImage: "eye.fill")
                .font(.subheadline.weight(.medium))
                .padding(.horizontal, 14)
                .padding(.vertical, 9)
                .background(Color.secondary.opacity(0.14), in: Capsule())
                .onLongPressGesture(minimumDuration: 0.45, pressing: { pressing in
                    withAnimation(.easeInOut(duration: 0.15)) {
                        viewModel.setEmergencyPeek(active: pressing)
                    }
                }, perform: {})
                .accessibilityHint("Hold to briefly peek at the meaning without breaking immersion.")
        }
    }
}

// MARK: - Minimal Pair Card

private struct MinimalPairCard: View {
    let slot: MinimalPairSlot
    let isSelected: Bool
    let isTarget: Bool
    let isCorrectSelection: Bool
    let highlightContrastCue: Bool
    let showGermanGenderCue: Bool
    let onTap: () -> Void

    var body: some View {
        Button(action: onTap) {
            VStack(alignment: .leading, spacing: 8) {
                ZStack(alignment: .topTrailing) {
                    RoundedRectangle(cornerRadius: 14, style: .continuous)
                        .fill(Color.secondary.opacity(0.12))
                        .aspectRatio(4.0 / 3.0, contentMode: .fit)
                        .overlay {
                            VStack(spacing: 6) {
                                Image(systemName: "photo.fill")
                                    .font(.title2)
                                    .foregroundStyle(.secondary)
                                Text(slot.scene.conceptKey.replacingOccurrences(of: "_", with: " "))
                                    .font(.caption2)
                                    .foregroundStyle(.secondary)
                                    .lineLimit(1)
                            }
                            .padding(8)
                        }

                    if showGermanGenderCue, let gender = slot.sentence.primaryGender {
                        Text(gender.germanNominativeArticle)
                            .font(.caption2.weight(.bold))
                            .padding(.horizontal, 7)
                            .padding(.vertical, 3)
                            .background(genderColor(gender).opacity(0.22), in: Capsule())
                            .foregroundStyle(genderColor(gender))
                            .padding(8)
                    }
                }

                HStack {
                    Text(slot.contrastValue.replacingOccurrences(of: "_", with: " "))
                        .font(.caption.weight(.medium))
                        .foregroundStyle(highlightContrastCue ? .orange : .secondary)
                    Spacer()
                    if isSelected {
                        Image(systemName: isCorrectSelection ? "checkmark.circle.fill" : "xmark.circle.fill")
                            .foregroundStyle(isCorrectSelection ? .green : .red)
                    }
                }
            }
            .padding(10)
            .background(.background, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .stroke(borderColor, lineWidth: (isSelected || highlightContrastCue) ? 2.5 : 1.0)
            )
        }
        .buttonStyle(.plain)
    }

    private var borderColor: Color {
        if isSelected {
            return isCorrectSelection ? .green : .red
        }
        if highlightContrastCue {
            return .orange
        }
        return Color.secondary.opacity(0.22)
    }

    private func genderColor(_ gender: GrammaticalGender) -> Color {
        switch gender {
        case .masculine: .blue
        case .feminine: .pink
        case .neuter: .green
        }
    }
}

// MARK: - Inline Contrast Repair Sheet

private struct IdentifiableRepair: Identifiable {
    let id = UUID()
    let result: ContrastRepairResult
}

private struct ContrastRepairSheet: View {
    let result: ContrastRepairResult
    let dialect: EFIGSDialect
    let onSpeak: (String, Bool) -> Void
    let onDismiss: () -> Void

    var body: some View {
        NavigationStack {
            VStack(spacing: 16) {
                HStack(spacing: 8) {
                    Image(systemName: result.usedDeterministicFallback ? "books.vertical.fill" : "sparkles")
                        .foregroundStyle(.tint)
                    Text(result.drill.microHint)
                        .font(.subheadline.weight(.semibold))
                    Spacer()
                }
                .padding(12)
                .background(Color.accentColor.opacity(0.12), in: RoundedRectangle(cornerRadius: 12))

                HStack(spacing: 12) {
                    repairCard(label: "A", sentence: result.drill.sentenceA, sceneID: result.drill.sceneAId)
                    repairCard(label: "B", sentence: result.drill.sentenceB, sceneID: result.drill.sceneBId)
                }

                Spacer()
            }
            .padding(16)
            .navigationTitle("Contrast Repair")
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Got it", action: onDismiss)
                }
            }
        }
    }

    private func repairCard(label: String, sentence: String, sceneID: String) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Text(label)
                    .font(.caption.weight(.bold))
                    .padding(.horizontal, 8)
                    .padding(.vertical, 3)
                    .background(.tint.opacity(0.18), in: Capsule())
                Spacer()
                Button {
                    onSpeak(sentence, true)
                } label: {
                    Image(systemName: "tortoise.fill")
                }
                .accessibilityLabel("Play \(label) slowly")
            }

            RoundedRectangle(cornerRadius: 12)
                .fill(Color.secondary.opacity(0.12))
                .frame(height: 92)
                .overlay {
                    Text(sceneID)
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                }

            Text(sentence)
                .font(.headline)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(12)
        .frame(maxWidth: .infinity)
        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 16))
    }
}
#endif
