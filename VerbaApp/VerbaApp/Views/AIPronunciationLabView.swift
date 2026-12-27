import SwiftUI
import VerbaCore
import VerbaCurriculum
import VerbaSpeech
import VerbaAI
import VerbaUI

/// Endless on-device pronunciation practice generator powered by Apple Foundation Models (AFM).
/// Users pick a CEFR difficulty tier (A1–B2) and target phoneme focus (or Random Mix) to generate
/// fresh, non-repeating sentences calibrated to difficulty criteria and score them live in PhonemeStudioView.
struct AIPronunciationLabView: View {
    let language: EFIGSLanguage
    let dialect: EFIGSDialect
    let services: VerbaAppServices

    @State private var selectedTier: DifficultyTier = .a1
    @State private var selectedFocusID: String = "random_mix"
    @State private var generatedHistory: [GeneratedPronunciationOutcome] = []
    @State private var activeIndex: Int = 0
    @State private var isGenerating: Bool = false
    @State private var afmStatus: TutorAvailabilityStatus?
    @State private var showEnglishGloss: Bool = false

    private var languageModules: [PhonemeModule] {
        CurriculumCatalog.phonemeModules(for: language, dialect: dialect)
    }

    private var activeProfile: PronunciationDifficultyProfile {
        PronunciationDifficultyProfile.profile(for: selectedTier.cefrLevel)
    }

    private var activeOutcome: GeneratedPronunciationOutcome? {
        guard generatedHistory.indices.contains(activeIndex) else { return nil }
        return generatedHistory[activeIndex]
    }

    var body: some View {
        VStack(spacing: 0) {
            controlsPanel
            Divider()
            if let outcome = activeOutcome {
                generatedMetadataStrip(outcome)
                StablePhonemeStudioHost(
                    sentence: outcome.sentence,
                    dialect: dialect,
                    services: services
                )
                .id(outcome.sentence.id)
            } else {
                emptyPromptState
            }
        }
        .navigationTitle("AI Pronunciation Lab")
        .navigationBarTitleDisplayMode(.inline)
        .task(id: dialect) {
            afmStatus = await services.tutorEngine.availabilityStatus(for: dialect)
            if generatedHistory.isEmpty {
                await generateNext()
            }
        }
        .task(id: activeIndex) {
            if !generatedHistory.isEmpty && activeIndex + 1 >= generatedHistory.count {
                await prefetchNext()
            }
        }
    }

    // MARK: Controls Panel

    private var controlsPanel: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 8) {
                statusBadge
                Spacer()
                if !generatedHistory.isEmpty {
                    HStack(spacing: 6) {
                        Button {
                            if activeIndex > 0 { activeIndex -= 1 }
                        } label: {
                            Image(systemName: "chevron.left")
                        }
                        .disabled(activeIndex == 0)

                        Text("\(activeIndex + 1)/\(generatedHistory.count)")
                            .font(.caption.monospacedDigit().weight(.semibold))
                            .foregroundStyle(.secondary)

                        Button {
                            Task { await advanceOrGenerate() }
                        } label: {
                            Image(systemName: "chevron.right")
                        }
                        .disabled(isGenerating)
                    }
                    .buttonStyle(.bordered)
                    .controlSize(.mini)
                }
            }

            // Difficulty Tier Picker (A1 - B2)
            HStack(spacing: 6) {
                ForEach(DifficultyTier.allCases) { tier in
                    let isSelected = selectedTier == tier
                    Button {
                        selectedTier = tier
                    } label: {
                        Text(tier.rawValue)
                            .font(.caption.weight(.bold))
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 7)
                            .background(isSelected ? tier.accentColor : tier.accentColor.opacity(0.12), in: RoundedRectangle(cornerRadius: 9, style: .continuous))
                            .foregroundStyle(isSelected ? .white : .primary)
                    }
                    .buttonStyle(.plain)
                }
            }

            // Phoneme Focus Picker + Randomize Button
            HStack(spacing: 10) {
                Menu {
                    Button {
                        selectedFocusID = "random_mix"
                    } label: {
                        HStack {
                            Text("Random Mix (\(language.nativeName))")
                            if selectedFocusID == "random_mix" { Image(systemName: "checkmark") }
                        }
                    }

                    Divider()

                    ForEach(languageModules) { module in
                        Button {
                            selectedFocusID = module.id
                        } label: {
                            HStack {
                                Text("\(module.tier.rawValue) · \(module.title) (\(module.targetIPABadge))")
                                if selectedFocusID == module.id { Image(systemName: "checkmark") }
                            }
                        }
                    }
                } label: {
                    HStack(spacing: 6) {
                        Image(systemName: "slider.horizontal.3")
                            .font(.caption)
                        Text(selectedFocusLabel)
                            .font(.caption.weight(.semibold))
                            .lineLimit(1)
                        Image(systemName: "chevron.up.chevron.down")
                            .font(.caption2)
                    }
                    .padding(.horizontal, 10)
                    .padding(.vertical, 8)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(Color.secondary.opacity(0.12), in: RoundedRectangle(cornerRadius: 10, style: .continuous))
                }
                .foregroundStyle(.primary)

                Button {
                    Task { await generateNext() }
                } label: {
                    HStack(spacing: 6) {
                        if isGenerating {
                            ProgressView().controlSize(.small)
                        } else {
                            Image(systemName: "sparkles")
                        }
                        Text(isGenerating ? "Generating…" : "Randomize")
                            .font(.caption.weight(.bold))
                    }
                    .padding(.horizontal, 14)
                    .padding(.vertical, 9)
                    .background(selectedTier.accentColor, in: RoundedRectangle(cornerRadius: 10, style: .continuous))
                    .foregroundStyle(.white)
                }
                .disabled(isGenerating)
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 10)
        .background(.ultraThinMaterial)
    }

    private var selectedFocusLabel: String {
        if selectedFocusID == "random_mix" {
            return "Focus: Random Mix"
        }
        if let mod = languageModules.first(where: { $0.id == selectedFocusID }) {
            return "\(mod.targetIPABadge) · \(mod.title)"
        }
        return "Focus: Random Mix"
    }

    @ViewBuilder
    private var statusBadge: some View {
        switch afmStatus {
        case .available:
            Label("AFM", systemImage: "apple.intelligence")
                .font(.caption2.weight(.bold))
                .foregroundStyle(.green)
        case .none:
            Label("AFM…", systemImage: "hourglass")
                .font(.caption2)
                .foregroundStyle(.secondary)
        default:
            Label("Offline", systemImage: "bolt.horizontal.fill")
                .font(.caption2.weight(.semibold))
                .foregroundStyle(.orange)
        }
    }

    // MARK: Generated Metadata Strip

    private func generatedMetadataStrip(_ outcome: GeneratedPronunciationOutcome) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack(spacing: 6) {
                Label(
                    outcome.source.isOnDeviceAI ? "AFM On-Device" : "Offline Fallback",
                    systemImage: outcome.source.isOnDeviceAI ? "sparkles" : "bolt.fill"
                )
                .font(.caption2.weight(.bold))
                .padding(.horizontal, 8)
                .padding(.vertical, 3)
                .background(
                    (outcome.source.isOnDeviceAI ? Color.purple : Color.orange).opacity(0.16),
                    in: Capsule()
                )
                .foregroundStyle(outcome.source.isOnDeviceAI ? .purple : .orange)

                Text(outcome.topicUsed)
                    .font(.caption2.weight(.medium))
                    .padding(.horizontal, 8)
                    .padding(.vertical, 3)
                    .background(Color.secondary.opacity(0.12), in: Capsule())
                    .foregroundStyle(.secondary)
                    .lineLimit(1)

                Spacer()

                Text(String(format: "%.0f ms", outcome.generationTimeMs))
                    .font(.caption2.monospacedDigit())
                    .foregroundStyle(.secondary)
            }

            Text(outcome.focusCue)
                .font(.caption)
                .foregroundStyle(.primary)

            HStack(spacing: 6) {
                ForEach(outcome.targetWords.prefix(4), id: \.self) { word in
                    Text(word)
                        .font(.caption2.weight(.semibold))
                        .padding(.horizontal, 7)
                        .padding(.vertical, 2)
                        .background(selectedTier.accentColor.opacity(0.14), in: Capsule())
                        .foregroundStyle(selectedTier.accentColor)
                }

                Spacer()

                if let gloss = outcome.sentence.emergencyGloss, !gloss.isEmpty {
                    Button {
                        showEnglishGloss.toggle()
                    } label: {
                        Label(showEnglishGloss ? "Hide" : "Meaning", systemImage: showEnglishGloss ? "eye.slash" : "eye")
                            .font(.caption2.weight(.semibold))
                    }
                    .buttonStyle(.plain)
                    .foregroundStyle(.secondary)
                }
            }

            if showEnglishGloss, let gloss = outcome.sentence.emergencyGloss {
                Text(gloss)
                    .font(.caption.italic())
                    .foregroundStyle(.orange)
            }

            if case .proceduralFallback(let reason) = outcome.source {
                Text(reason)
                    .font(.caption2)
                    .foregroundStyle(.secondary)
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 8)
        .background(Color.secondary.opacity(0.06))
    }

    private var emptyPromptState: some View {
        VStack(spacing: 14) {
            Spacer()
            if isGenerating {
                ProgressView("Generating \(selectedTier.rawValue) pronunciation drill with AFM…")
                    .font(.subheadline)
            } else {
                Image(systemName: "sparkles")
                    .font(.system(size: 42))
                    .foregroundStyle(selectedTier.accentColor)
                Text("Generate Infinite Practice Phrases")
                    .font(.headline)
                Text("Pick any CEFR difficulty level (A1–B2) and tap Randomize to create fresh pronunciation drills on-device.")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 32)
            }
            Spacer()
        }
    }

    // MARK: AFM Generation Action

    private func advanceOrGenerate() async {
        if activeIndex + 1 < generatedHistory.count {
            activeIndex += 1
            showEnglishGloss = false
            return
        }
        await generateNext()
    }

    private func prefetchNext() async {
        guard !isGenerating else { return }
        isGenerating = true
        defer { isGenerating = false }

        let request = buildGenerationRequest()
        let outcome = await services.tutorEngine.generateRandomizedPronunciationDrill(request: request)
        generatedHistory.append(outcome)
    }

    private func generateNext() async {
        isGenerating = true
        showEnglishGloss = false
        defer { isGenerating = false }

        let request = buildGenerationRequest()
        let outcome = await services.tutorEngine.generateRandomizedPronunciationDrill(request: request)
        generatedHistory.append(outcome)
        activeIndex = generatedHistory.count - 1
    }

    private func buildGenerationRequest() -> PronunciationGenerationRequest {
        let targetFocus: String
        let contrastPair: String?
        if selectedFocusID == "random_mix" {
            let tierMatched = languageModules.filter { $0.tier == selectedTier }
            let picked = (tierMatched.isEmpty ? languageModules : tierMatched).randomElement()
            targetFocus = picked.map { "\($0.title) (\($0.targetIPABadge))" } ?? "core \(language.englishName) pronunciation contrasts"
            contrastPair = picked?.contrastPair
        } else if let mod = languageModules.first(where: { $0.id == selectedFocusID }) {
            targetFocus = "\(mod.title) (\(mod.targetIPABadge))"
            contrastPair = mod.contrastPair
        } else {
            targetFocus = "core \(language.englishName) pronunciation contrasts"
            contrastPair = nil
        }

        return PronunciationGenerationRequest(
            language: language,
            dialect: dialect,
            cefrLevel: selectedTier.cefrLevel,
            targetPhonemeFocus: targetFocus,
            contrastPairHint: contrastPair,
            recentSentences: generatedHistory.map(\.sentence.text)
        )
    }
}
