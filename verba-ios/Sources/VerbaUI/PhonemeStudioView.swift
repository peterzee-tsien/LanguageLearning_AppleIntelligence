#if canImport(SwiftUI)
import SwiftUI
import Observation
import VerbaCore
import VerbaSpeech
import VerbaAI

// MARK: - Observable ViewModel

@MainActor
@Observable
public final class PhonemeStudioViewModel {
    public let targetSentence: VerifiedSentence
    public let dialect: EFIGSDialect

    public private(set) var isListening: Bool = false
    public private(set) var isPreparingMic: Bool = false
    public private(set) var audioLevel: Float = 0.0
    public private(set) var volatileTranscript: String = ""
    public private(set) var evaluation: PronunciationEvaluation?
    public private(set) var selectedPhoneme: PhonemeScore?
    public private(set) var coachingTip: ArticulationCoachingTip?
    public private(set) var errorMessage: String?

    private let speechSession: SpeechEvaluationSession
    private let ttsEngine: any SpeechSynthesizing
    private let tutorEngine: TutorEngine
    private let fsrsStore: MultiDimensionalFSRSStore

    public init(
        targetSentence: VerifiedSentence,
        dialect: EFIGSDialect,
        speechSession: SpeechEvaluationSession,
        ttsEngine: any SpeechSynthesizing,
        tutorEngine: TutorEngine,
        fsrsStore: MultiDimensionalFSRSStore
    ) {
        self.targetSentence = targetSentence
        self.dialect = dialect
        self.speechSession = speechSession
        self.ttsEngine = ttsEngine
        self.tutorEngine = tutorEngine
        self.fsrsStore = fsrsStore
    }

    public func toggleRecording() async {
        if isListening {
            await speechSession.stopListening()
            return
        }

        errorMessage = nil
        volatileTranscript = ""
        isPreparingMic = true

        do {
            let result = try await speechSession.evaluateUtterance(
                targetSentence: targetSentence,
                dialect: dialect,
                onReadyToSpeak: { [weak self] in
                    Task { @MainActor in
                        self?.isPreparingMic = false
                        self?.isListening = true
                    }
                },
                onVolatileText: { [weak self] text in
                    Task { @MainActor in
                        self?.volatileTranscript = text
                    }
                },
                onAudioLevel: { [weak self] level in
                    Task { @MainActor in
                        self?.audioLevel = level
                    }
                }
            )
            isPreparingMic = false
            isListening = false
            audioLevel = 0.0
            evaluation = result

            // Update `.phoneme` FSRS nodes independently based on local TruAccent GOP scores.
            await recordPhonemeFSRS(from: result.acoustics)

            if let weakest = result.acoustics.weakestPhoneme {
                await inspect(phoneme: weakest)
            }
        } catch {
            isPreparingMic = false
            isListening = false
            audioLevel = 0.0
            errorMessage = error.localizedDescription
        }
    }

    public func inspect(phoneme: PhonemeScore) async {
        selectedPhoneme = phoneme
        coachingTip = await tutorEngine.generateArticulationTip(
            targetIPA: phoneme.targetIPA,
            observedIPA: phoneme.observedIPA,
            language: targetSentence.language,
            dialect: dialect
        )
    }

    public func playText(_ text: String, slow: Bool) async {
        try? await ttsEngine.speak(
            text,
            dialect: dialect,
            rate: slow ? .slowArticulation : .natural,
            voiceID: nil
        )
    }

    private func recordPhonemeFSRS(from report: AcousticPronunciationReport) async {
        var ratings: [String: ReviewRating] = [:]
        for score in report.phonemeScores {
            let rating: ReviewRating
            switch score.trafficLight {
            case .green: rating = score.normalizedScore >= 0.92 ? .easy : .good
            case .amber: rating = .hard
            case .red: rating = .again
            }
            ratings[score.targetIPA] = rating
        }
        await fsrsStore.record(
            observation: UtteranceObservation(phonemeRatings: ratings),
            language: targetSentence.language
        )
    }
}

// MARK: - Local TruAccent Phoneme Studio View

public struct PhonemeStudioView: View {
    @Bindable private var viewModel: PhonemeStudioViewModel

    public init(viewModel: PhonemeStudioViewModel) {
        self.viewModel = viewModel
    }

    public var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                targetPhraseCard
                if let acoustics = viewModel.evaluation?.acoustics {
                    overallScoreBanner(acoustics)
                    phonemeTrafficLightStrip(acoustics.phonemeScores)
                    if !acoustics.durationMetrics.isEmpty {
                        durationComparisonSection(acoustics.durationMetrics)
                    }
                    if !acoustics.stressReport.syllableEnergiesDB.isEmpty {
                        stressContourSection(acoustics.stressReport)
                    }
                }
                if let tip = viewModel.coachingTip {
                    articulationTipCard(tip)
                }
                if let errorMessage = viewModel.errorMessage {
                    Text(errorMessage)
                        .font(.footnote)
                        .foregroundStyle(.red)
                }
            }
            .padding(16)
        }
        .safeAreaInset(edge: .bottom) {
            recordingControlsBar
        }
        .navigationTitle("Phoneme Studio")
    }

    // MARK: Sections

    private var targetPhraseCard: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text(viewModel.targetSentence.text)
                    .font(.title3.weight(.semibold))
                Spacer()
                Button {
                    Task { await viewModel.playText(viewModel.targetSentence.text, slow: true) }
                } label: {
                    Label("0.75×", systemImage: "tortoise.fill")
                        .font(.caption.weight(.semibold))
                }
                .buttonStyle(.bordered)
                .controlSize(.small)
            }

            Text(viewModel.targetSentence.ipaTranscription)
                .font(.system(.subheadline, design: .monospaced))
                .foregroundStyle(.secondary)

            if !viewModel.volatileTranscript.isEmpty {
                Text(viewModel.volatileTranscript)
                    .font(.footnote)
                    .foregroundStyle(.tint)
                    .padding(.top, 2)
            }
        }
        .padding(14)
        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 16))
    }

    private func overallScoreBanner(_ report: AcousticPronunciationReport) -> some View {
        HStack {
            VStack(alignment: .leading, spacing: 2) {
                Text("Local TruAccent Score")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(.secondary)
                Text("\(Int(report.overallScore * 100))%")
                    .font(.title.bold())
                    .foregroundStyle(scoreColor(report.overallScore))
            }
            Spacer()
            Text(String(format: "%.0f ms ANE", report.processingTimeMs))
                .font(.caption.monospacedDigit())
                .padding(.horizontal, 10)
                .padding(.vertical, 5)
                .background(Color.secondary.opacity(0.14), in: Capsule())
        }
        .padding(14)
        .background(.background, in: RoundedRectangle(cornerRadius: 14))
        .overlay(RoundedRectangle(cornerRadius: 14).stroke(Color.secondary.opacity(0.18)))
    }

    private func phonemeTrafficLightStrip(_ scores: [PhonemeScore]) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Phoneme Traffic-Light Alignment (Tap to Inspect)")
                .font(.subheadline.weight(.semibold))

            LazyVGrid(columns: [GridItem(.adaptive(minimum: 54), spacing: 8)], spacing: 8) {
                ForEach(scores) { item in
                    Button {
                        Task { await viewModel.inspect(phoneme: item) }
                    } label: {
                        VStack(spacing: 3) {
                            Text("/\(item.targetIPA)/")
                                .font(.system(.body, design: .monospaced).weight(.bold))
                            Text("\(Int(item.normalizedScore * 100))")
                                .font(.caption2.monospacedDigit())
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 8)
                        .background(trafficColor(item.trafficLight).opacity(0.18), in: RoundedRectangle(cornerRadius: 10))
                        .foregroundStyle(trafficColor(item.trafficLight))
                        .overlay(
                            RoundedRectangle(cornerRadius: 10)
                                .stroke(
                                    viewModel.selectedPhoneme?.id == item.id ? trafficColor(item.trafficLight) : .clear,
                                    lineWidth: 2
                                )
                        )
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }

    private func durationComparisonSection(_ metrics: [DurationRatioMetric]) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Geminate & Vowel-Length Duration Ratios")
                .font(.subheadline.weight(.semibold))

            ForEach(metrics) { metric in
                VStack(alignment: .leading, spacing: 6) {
                    HStack {
                        Text(metric.label)
                            .font(.caption.weight(.medium))
                        Spacer()
                        Text(String(format: "%.2f× (target %.1f–%.1f×)", metric.measuredRatio, metric.targetMinRatio, metric.targetMaxRatio))
                            .font(.caption.monospacedDigit())
                            .foregroundStyle(metric.passed ? .green : .orange)
                    }

                    GeometryReader { geo in
                        let maxScale = max(metric.targetMaxRatio * 1.15, metric.measuredRatio * 1.1, 3.0)
                        let targetStart = (metric.targetMinRatio / maxScale) * geo.size.width
                        let targetWidth = ((metric.targetMaxRatio - metric.targetMinRatio) / maxScale) * geo.size.width
                        let measuredWidth = min(geo.size.width, (metric.measuredRatio / maxScale) * geo.size.width)

                        ZStack(alignment: .leading) {
                            Capsule().fill(Color.secondary.opacity(0.16))
                            RoundedRectangle(cornerRadius: 4)
                                .fill(Color.green.opacity(0.28))
                                .frame(width: max(8, targetWidth))
                                .offset(x: targetStart)
                            Capsule()
                                .fill(metric.passed ? Color.green : Color.orange)
                                .frame(width: max(6, measuredWidth), height: 8)
                        }
                    }
                    .frame(height: 14)
                }
                .padding(12)
                .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 12))
            }
        }
    }

    private func stressContourSection(_ stress: StressContourReport) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text("Syllable Stress Energy (vDSP)")
                    .font(.subheadline.weight(.semibold))
                Spacer()
                Text("\(Int(stress.stressAccuracyScore * 100))% match")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(scoreColor(stress.stressAccuracyScore))
            }

            HStack(alignment: .bottom, spacing: 10) {
                ForEach(Array(stress.syllableEnergiesDB.enumerated()), id: \.offset) { idx, db in
                    let normalized = max(0.15, min(1.0, (db + 60.0) / 55.0))
                    let isExpected = (idx == stress.expectedPrimaryStressIndex)
                    VStack(spacing: 4) {
                        RoundedRectangle(cornerRadius: 6)
                            .fill(isExpected ? Color.accentColor : Color.secondary.opacity(0.45))
                            .frame(height: CGFloat(normalized * 52.0))
                        Text("S\(idx + 1)")
                            .font(.caption2.weight(isExpected ? .bold : .regular))
                    }
                    .frame(maxWidth: .infinity)
                }
            }
            .frame(height: 70, alignment: .bottom)
            .padding(12)
            .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 12))
        }
    }

    private func articulationTipCard(_ tip: ArticulationCoachingTip) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Label("Articulation Coach \(tip.targetPhoneme)", systemImage: "waveform.and.magnifyingglass")
                    .font(.subheadline.weight(.semibold))
                Spacer()
            }

            Text(tip.mouthPositionCue)
                .font(.subheadline)

            if let diag = viewModel.selectedPhoneme?.substitutionDiagnostic {
                Text(diag)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            // Tap-to-Hear Contrast Minimal Pair Buttons
            HStack(spacing: 10) {
                contrastPlayButton(word: tip.minimalPairWordA, badge: "Target")
                contrastPlayButton(word: tip.minimalPairWordB, badge: "Contrast")
            }
        }
        .padding(14)
        .background(Color.accentColor.opacity(0.10), in: RoundedRectangle(cornerRadius: 16))
    }

    private func contrastPlayButton(word: String, badge: String) -> some View {
        Button {
            Task { await viewModel.playText(word, slow: true) }
        } label: {
            HStack {
                Image(systemName: "speaker.wave.2.fill")
                VStack(alignment: .leading, spacing: 1) {
                    Text(badge)
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                    Text(word)
                        .font(.subheadline.weight(.semibold))
                }
                Spacer()
            }
            .padding(10)
            .background(.background, in: RoundedRectangle(cornerRadius: 12))
        }
        .buttonStyle(.plain)
    }

    private var recordingControlsBar: some View {
        HStack(spacing: 14) {
            // Live microphone RMS indicator
            Capsule()
                .fill(viewModel.isListening ? Color.red.opacity(0.85) : Color.secondary.opacity(0.25))
                .frame(width: max(12, CGFloat(viewModel.audioLevel) * 90.0), height: 10)
                .animation(.linear(duration: 0.08), value: viewModel.audioLevel)

            Spacer()

            Button {
                Task { await viewModel.toggleRecording() }
            } label: {
                HStack(spacing: 8) {
                    if viewModel.isPreparingMic {
                        ProgressView().controlSize(.small)
                    } else {
                        Image(systemName: viewModel.isListening ? "stop.fill" : "mic.fill")
                    }
                    Text(viewModel.isPreparingMic ? "Warming ANE…" : (viewModel.isListening ? "Stop" : "Speak"))
                        .font(.headline)
                }
                .padding(.horizontal, 22)
                .padding(.vertical, 12)
                .background(viewModel.isListening ? Color.red : Color.accentColor, in: Capsule())
                .foregroundStyle(.white)
            }
            .disabled(viewModel.isPreparingMic)
        }
        .padding(.horizontal, 18)
        .padding(.vertical, 12)
        .background(.bar)
    }

    private func trafficColor(_ light: PhonemeTrafficLight) -> Color {
        switch light {
        case .green: .green
        case .amber: .orange
        case .red: .red
        }
    }

    private func scoreColor(_ score: Double) -> Color {
        if score >= 0.80 { return .green }
        if score >= 0.55 { return .orange }
        return .red
    }
}
#endif
