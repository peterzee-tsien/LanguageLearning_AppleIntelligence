import SwiftUI
import VerbaCore
import VerbaCurriculum
import VerbaAI
import VerbaUI

/// Endless on-demand 2x2 minimal-pair immersion drill generator powered by Apple Foundation Models (AFM).
struct AIImmersionLabView: View {
    let language: EFIGSLanguage
    let dialect: EFIGSDialect
    let services: VerbaAppServices

    @State private var selectedTier: DifficultyTier = .a1
    @State private var selectedAxis: ContrastAxis? = nil
    @State private var generatedHistory: [GeneratedImmersionOutcome] = []
    @State private var activeIndex: Int = 0
    @State private var solvedCurrent: Bool = false
    @State private var isGenerating: Bool = false
    @State private var autoAdvance: Bool = true
    @State private var prefetchTask: Task<Void, Never>?
    @State private var afmStatus: TutorAvailabilityStatus?

    private var activeProfile: ImmersionDifficultyProfile {
        ImmersionDifficultyProfile.profile(for: selectedTier.cefrLevel, language: language)
    }

    private var activeOutcome: GeneratedImmersionOutcome? {
        guard generatedHistory.indices.contains(activeIndex) else { return nil }
        return generatedHistory[activeIndex]
    }

    private var selectableAxes: [ContrastAxis] {
        var axes: [ContrastAxis] = [.gender, .number, .verbTense, .preposition, .negation, .register]
        if language == .german {
            axes.insert(.caseMotion, at: 0)
        }
        return axes
    }

    var body: some View {
        VStack(spacing: 0) {
            controlsPanel
            Divider()
            if let outcome = activeOutcome {
                ScrollView {
                    VStack(spacing: 10) {
                        metadataStrip(outcome)

                        StableImmersionGridHost(
                            grid: outcome.grid,
                            mastery: outcome.mastery,
                            services: services,
                            onCorrectSelection: {
                                guard !solvedCurrent else { return }
                                solvedCurrent = true
                                if autoAdvance {
                                    Task {
                                        try? await Task.sleep(for: .milliseconds(850))
                                        await advanceToNext()
                                    }
                                }
                            }
                        )
                        .id(outcome.grid.id)

                        if solvedCurrent && !autoAdvance {
                            Button {
                                Task { await advanceToNext() }
                            } label: {
                                Label("Next AI Drill", systemImage: "sparkles")
                                    .font(.headline)
                                    .frame(maxWidth: .infinity)
                                    .padding(.vertical, 6)
                            }
                            .buttonStyle(.borderedProminent)
                            .tint(.green)
                            .padding(.horizontal, 16)
                            .disabled(isGenerating)
                        }
                    }
                    .padding(.bottom, 24)
                }
            } else {
                emptyState
            }
        }
        .navigationTitle("AI Immersion Lab")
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
                Toggle(isOn: $autoAdvance) {
                    Text("Auto-Next")
                        .font(.caption2.weight(.bold))
                }
                .toggleStyle(.button)
                .tint(.indigo)
                .controlSize(.mini)
                Spacer()
                if !generatedHistory.isEmpty {
                    HStack(spacing: 6) {
                        Button {
                            if activeIndex > 0 {
                                activeIndex -= 1
                                solvedCurrent = false
                            }
                        } label: {
                            Image(systemName: "chevron.left")
                        }
                        .disabled(activeIndex == 0)

                        Text("\(activeIndex + 1)/\(generatedHistory.count)")
                            .font(.caption.monospacedDigit().weight(.semibold))
                            .foregroundStyle(.secondary)

                        Button {
                            if activeIndex + 1 < generatedHistory.count {
                                activeIndex += 1
                                solvedCurrent = false
                            }
                        } label: {
                            Image(systemName: "chevron.right")
                        }
                        .disabled(activeIndex + 1 >= generatedHistory.count)
                    }
                    .buttonStyle(.bordered)
                    .controlSize(.mini)
                }
            }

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

            HStack(spacing: 10) {
                Menu {
                    Button {
                        selectedAxis = nil
                    } label: {
                        HStack {
                            Text("Random Grammar Axis")
                            if selectedAxis == nil { Image(systemName: "checkmark") }
                        }
                    }
                    Divider()
                    ForEach(selectableAxes, id: \.self) { axis in
                        Button {
                            selectedAxis = axis
                        } label: {
                            HStack {
                                Text(axis.rawValue.replacingOccurrences(of: "_", with: " ").capitalized)
                                if selectedAxis == axis { Image(systemName: "checkmark") }
                            }
                        }
                    }
                } label: {
                    HStack(spacing: 6) {
                        Image(systemName: "slider.horizontal.3")
                            .font(.caption)
                        Text(selectedAxis.map { "Axis: \($0.rawValue.replacingOccurrences(of: "_", with: " ").capitalized)" } ?? "Axis: Random")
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
                        Text(isGenerating ? "Building…" : "Randomize")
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

    private func metadataStrip(_ outcome: GeneratedImmersionOutcome) -> some View {
        VStack(alignment: .leading, spacing: 4) {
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

                Text(outcome.grid.contrastAxis.rawValue.replacingOccurrences(of: "_", with: " "))
                    .font(.caption2.weight(.semibold))
                    .padding(.horizontal, 7)
                    .padding(.vertical, 3)
                    .background(selectedTier.accentColor.opacity(0.14), in: Capsule())
                    .foregroundStyle(selectedTier.accentColor)

                Text(outcome.themeUsed)
                    .font(.caption2)
                    .foregroundStyle(.secondary)
                    .lineLimit(1)

                Spacer()

                Text(String(format: "%.0f ms", outcome.generationTimeMs))
                    .font(.caption2.monospacedDigit())
                    .foregroundStyle(.secondary)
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

    private var emptyState: some View {
        VStack(spacing: 14) {
            Spacer()
            if isGenerating {
                ProgressView("Generating \(selectedTier.rawValue) 2×2 immersion grid with AFM…")
                    .font(.subheadline)
            } else {
                Image(systemName: "square.grid.2x2.fill")
                    .font(.system(size: 42))
                    .foregroundStyle(selectedTier.accentColor)
                Text("Generate Infinite 2×2 Immersion Grids")
                    .font(.headline)
                Text("Choose any CEFR tier (A1–B2) and grammar contrast axis to build fresh minimal-pair drills on-device.")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 32)
            }
            Spacer()
        }
    }

    private func advanceToNext() async {
        if activeIndex + 1 < generatedHistory.count {
            activeIndex += 1
            solvedCurrent = false
            return
        }
        if let activeTask = prefetchTask {
            await activeTask.value
            if activeIndex + 1 < generatedHistory.count {
                activeIndex += 1
                solvedCurrent = false
                return
            }
        }
        await generateNext()
    }

    private func prefetchNext() async {
        if let existing = prefetchTask {
            await existing.value
            return
        }
        let task = Task { @MainActor in
            isGenerating = true
            defer {
                isGenerating = false
                prefetchTask = nil
            }
            let recentTargets = generatedHistory.compactMap { $0.grid.targetSlot?.sentence.text }
            let request = ImmersionGenerationRequest(
                language: language,
                dialect: dialect,
                cefrLevel: selectedTier.cefrLevel,
                contrastAxis: selectedAxis,
                recentTargetSentences: recentTargets
            )
            let outcome = await services.tutorEngine.generateRandomizedImmersionDrill(request: request)
            generatedHistory.append(outcome)
        }
        prefetchTask = task
        await task.value
    }

    private func generateNext() async {
        isGenerating = true
        solvedCurrent = false
        defer { isGenerating = false }

        let recentTargets = generatedHistory.compactMap { $0.grid.targetSlot?.sentence.text }
        let request = ImmersionGenerationRequest(
            language: language,
            dialect: dialect,
            cefrLevel: selectedTier.cefrLevel,
            contrastAxis: selectedAxis,
            recentTargetSentences: recentTargets
        )
        let outcome = await services.tutorEngine.generateRandomizedImmersionDrill(request: request)
        generatedHistory.append(outcome)
        activeIndex = generatedHistory.count - 1
    }
}
