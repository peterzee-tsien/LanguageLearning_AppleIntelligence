import SwiftUI
import VerbaCore
import VerbaCurriculum
import VerbaAI
import VerbaUI

/// On-demand interactive roleplay scenario generator powered by Apple Foundation Models (AFM).
/// Users pick CEFR difficulty (A1–B2) and setting category, roll a fresh scenario, and converse live.
struct AIRoleplayStudioView: View {
    let language: EFIGSLanguage
    let dialect: EFIGSDialect
    let services: VerbaAppServices

    @State private var selectedTier: DifficultyTier = .a1
    @State private var selectedCategory: RoleplaySettingCategory = .random
    @State private var generatedHistory: [GeneratedRoleplayOutcome] = []
    @State private var activeIndex: Int = 0
    @State private var isGenerating: Bool = false
    @State private var afmStatus: TutorAvailabilityStatus?
    @State private var activeViewModel: MilestoneRoleplayViewModel?
    @State private var isGrading: Bool = false
    @State private var evaluationOutcome: ExamEvaluationOutcome?

    private var activeOutcome: GeneratedRoleplayOutcome? {
        guard generatedHistory.indices.contains(activeIndex) else { return nil }
        return generatedHistory[activeIndex]
    }

    var body: some View {
        VStack(spacing: 0) {
            controlsPanel
            Divider()
            if let outcome = activeOutcome, let vm = activeViewModel {
                scenarioMetaBanner(outcome)
                MilestoneRoleplayView(
                    viewModel: vm,
                    starterPrompts: outcome.starterPrompts
                )
                .id(outcome.id)
            } else {
                emptyState
            }
        }
        .navigationTitle("AI Roleplay Studio")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button {
                    Task { await gradeCurrentRoleplay() }
                } label: {
                    HStack(spacing: 4) {
                        if isGrading {
                            ProgressView().controlSize(.mini)
                        } else {
                            Image(systemName: "checkmark.seal.fill")
                        }
                        Text("Grade")
                            .font(.caption.weight(.bold))
                    }
                }
                .disabled(isGrading || (activeViewModel?.messages.filter { $0.sender == .learner }.isEmpty ?? true))
            }
        }
        .sheet(item: Binding(
            get: { evaluationOutcome.map(IdentifiableExamEval.init) },
            set: { if $0 == nil { evaluationOutcome = nil } }
        )) { wrapped in
            ExamRubricSheet(
                outcome: wrapped.outcome,
                rubricTitle: "AFM Speaking Rubric (\(language.nativeName))",
                showNCLCBadge: language == .french,
                primaryActionTitle: "New AI Scenario",
                onPracticeAnother: {
                    evaluationOutcome = nil
                    Task { await generateNextScenario() }
                },
                onDismiss: { evaluationOutcome = nil }
            )
            .presentationDetents([.large])
        }
        .task(id: dialect) {
            afmStatus = await services.tutorEngine.availabilityStatus(for: dialect)
            if generatedHistory.isEmpty {
                await generateNextScenario()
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
                            if activeIndex > 0 {
                                activeIndex -= 1
                                bindViewModel(for: generatedHistory[activeIndex])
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
                                bindViewModel(for: generatedHistory[activeIndex])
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
                    ForEach(RoleplaySettingCategory.allCases) { category in
                        Button {
                            selectedCategory = category
                        } label: {
                            HStack {
                                Text(category.rawValue)
                                if selectedCategory == category { Image(systemName: "checkmark") }
                            }
                        }
                    }
                } label: {
                    HStack(spacing: 6) {
                        Image(systemName: "theatermasks.fill")
                            .font(.caption)
                        Text("Setting: \(selectedCategory.rawValue)")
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
                    Task { await generateNextScenario() }
                } label: {
                    HStack(spacing: 6) {
                        if isGenerating {
                            ProgressView().controlSize(.small)
                        } else {
                            Image(systemName: "sparkles")
                        }
                        Text(isGenerating ? "Creating…" : "New Scenario")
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

    private func scenarioMetaBanner(_ outcome: GeneratedRoleplayOutcome) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack(spacing: 6) {
                Label(
                    outcome.source.isOnDeviceAI ? "AFM On-Device" : "Offline Fallback",
                    systemImage: outcome.source.isOnDeviceAI ? "sparkles" : "bolt.fill"
                )
                .font(.caption2.weight(.bold))
                .padding(.horizontal, 7)
                .padding(.vertical, 2)
                .background((outcome.source.isOnDeviceAI ? Color.purple : Color.orange).opacity(0.16), in: Capsule())
                .foregroundStyle(outcome.source.isOnDeviceAI ? .purple : .orange)

                Label(outcome.personaName, systemImage: "person.fill")
                    .font(.caption2.weight(.semibold))
                    .foregroundStyle(.secondary)

                Spacer()

                Text(String(format: "%.0f ms", outcome.generationTimeMs))
                    .font(.caption2.monospacedDigit())
                    .foregroundStyle(.secondary)
            }

            Text("Goal: \(outcome.objective)")
                .font(.caption.weight(.medium))
                .foregroundStyle(.primary)
                .lineLimit(2)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 8)
        .background(Color.secondary.opacity(0.06))
    }

    private var emptyState: some View {
        VStack(spacing: 14) {
            Spacer()
            if isGenerating {
                ProgressView("Creating \(selectedTier.rawValue) roleplay scenario with AFM…")
                    .font(.subheadline)
            } else {
                Image(systemName: "bubble.left.and.bubble.right.fill")
                    .font(.system(size: 42))
                    .foregroundStyle(selectedTier.accentColor)
                Text("Generate Infinite Roleplay Scenarios")
                    .font(.headline)
                Text("Pick any CEFR level (A1–B2) and setting category to generate a custom persona, mission, and live on-device conversation.")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 32)
            }
            Spacer()
        }
    }

    private func generateNextScenario() async {
        isGenerating = true
        defer { isGenerating = false }

        let request = RoleplayGenerationRequest(
            language: language,
            dialect: dialect,
            cefrLevel: selectedTier.cefrLevel,
            settingCategory: selectedCategory,
            recentTitles: generatedHistory.map(\.title)
        )
        let outcome = await services.tutorEngine.generateRandomizedRoleplayScenario(request: request)
        generatedHistory.append(outcome)
        activeIndex = generatedHistory.count - 1
        bindViewModel(for: outcome)
    }

    private func bindViewModel(for outcome: GeneratedRoleplayOutcome) {
        activeViewModel = MilestoneRoleplayViewModel(
            scenarioTitle: outcome.title,
            scenarioBrief: outcome.scenarioBrief,
            openingTutorLine: outcome.openingLine,
            validSceneIDs: outcome.validSceneIDs,
            language: language,
            dialect: dialect,
            speechSession: services.speechSession,
            tutorEngine: services.tutorEngine,
            ttsEngine: services.ttsEngine,
            masterySnapshot: outcome.mastery
        )
    }

    private func gradeCurrentRoleplay() async {
        guard let vm = activeViewModel else { return }
        let learnerLines = vm.messages.filter { $0.sender == .learner }.map(\.text)
        guard !learnerLines.isEmpty else { return }
        isGrading = true
        defer { isGrading = false }

        evaluationOutcome = await services.tutorEngine.evaluateRoleplayConversation(
            language: language,
            dialect: dialect,
            targetLevel: selectedTier.cefrLevel,
            scenarioBrief: vm.scenarioBrief,
            learnerUtterances: learnerLines
        )
    }
}
