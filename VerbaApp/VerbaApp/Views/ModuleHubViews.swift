import SwiftUI
import VerbaCore
import VerbaCurriculum
import VerbaSpeech
import VerbaAI
import VerbaUI

// MARK: - Compact A1 / A2 / B1 / B2 Selector & Collapsible Section

struct CompactTierBar: View {
    @Binding var selectedTier: DifficultyTier?

    var body: some View {
        HStack(spacing: 6) {
            pill(label: "All", color: .accentColor, isSelected: selectedTier == nil) {
                selectedTier = nil
            }
            ForEach(DifficultyTier.allCases) { tier in
                pill(label: tier.rawValue, color: tier.accentColor, isSelected: selectedTier == tier) {
                    selectedTier = (selectedTier == tier) ? nil : tier
                }
            }
        }
    }

    private func pill(label: String, color: Color, isSelected: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(label)
                .font(.caption.weight(.bold))
                .frame(maxWidth: .infinity)
                .padding(.vertical, 8)
                .background(isSelected ? color : color.opacity(0.12), in: RoundedRectangle(cornerRadius: 10, style: .continuous))
                .foregroundStyle(isSelected ? .white : .primary)
        }
        .buttonStyle(.plain)
    }
}

struct CollapsibleTierSection<Content: View>: View {
    let tier: DifficultyTier
    let completedCount: Int
    let totalCount: Int
    let isExpanded: Bool
    let onToggle: () -> Void
    @ViewBuilder let content: () -> Content

    var body: some View {
        VStack(spacing: 8) {
            Button(action: onToggle) {
                HStack(spacing: 10) {
                    Text(tier.rawValue)
                        .font(.subheadline.weight(.bold))
                        .foregroundStyle(.white)
                        .frame(width: 34, height: 26)
                        .background(tier.accentColor, in: RoundedRectangle(cornerRadius: 8, style: .continuous))

                    Text("\(completedCount)/\(totalCount)")
                        .font(.caption.monospacedDigit().weight(.semibold))
                        .foregroundStyle(.secondary)

                    Spacer()

                    Image(systemName: isExpanded ? "chevron.up" : "chevron.down")
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(.secondary)
                }
                .padding(.horizontal, 12)
                .padding(.vertical, 10)
                .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
            }
            .buttonStyle(.plain)

            if isExpanded {
                VStack(spacing: 8) {
                    content()
                }
            }
        }
    }
}

struct AILabBannerCard: View {
    let title: String
    let subtitle: String
    let icon: String
    let colors: [Color]

    var body: some View {
        let primaryColor = colors.first ?? .accentColor
        let secondaryColor = colors.last ?? primaryColor

        HStack(spacing: 12) {
            Image(systemName: icon)
                .font(.headline.weight(.bold))
                .foregroundStyle(.white)
                .frame(width: 36, height: 36)
                .background(
                    LinearGradient(colors: [primaryColor, secondaryColor], startPoint: .topLeading, endPoint: .bottomTrailing),
                    in: RoundedRectangle(cornerRadius: 10, style: .continuous)
                )

            VStack(alignment: .leading, spacing: 1) {
                HStack(spacing: 6) {
                    Text(title)
                        .font(.subheadline.weight(.bold))
                        .foregroundStyle(.primary)
                    Text("AFM")
                        .font(.system(size: 10, weight: .bold))
                        .padding(.horizontal, 6)
                        .padding(.vertical, 2)
                        .background(primaryColor.opacity(0.18), in: Capsule())
                        .foregroundStyle(primaryColor)
                }
                Text(subtitle)
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
            }

            Spacer()

            Image(systemName: "chevron.right")
                .font(.caption.weight(.semibold))
                .foregroundStyle(.tertiary)
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 10)
        .background(
            LinearGradient(
                colors: [primaryColor.opacity(0.10), secondaryColor.opacity(0.06)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            ),
            in: RoundedRectangle(cornerRadius: 14, style: .continuous)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .stroke(primaryColor.opacity(0.25), lineWidth: 1)
        )
    }
}

/// Preserves an `ImmersionGridViewModel` across parent re-renders (e.g. background AFM pre-fetching).
struct StableImmersionGridHost: View {
    @State private var viewModel: ImmersionGridViewModel
    private let onCorrectSelection: (() -> Void)?

    init(
        grid: MinimalPairGrid,
        mastery: LearnerMasterySnapshot,
        services: VerbaAppServices,
        onCorrectSelection: (() -> Void)? = nil
    ) {
        _viewModel = State(initialValue: services.makeImmersionViewModel(grid: grid, mastery: mastery))
        self.onCorrectSelection = onCorrectSelection
    }

    var body: some View {
        ImmersionGridView(viewModel: viewModel, onCorrectSelection: onCorrectSelection)
    }
}

/// Preserves a `PhonemeStudioViewModel` across parent re-renders (e.g. background AFM pre-fetching).
struct StablePhonemeStudioHost: View {
    @State private var viewModel: PhonemeStudioViewModel

    init(sentence: VerifiedSentence, dialect: EFIGSDialect, services: VerbaAppServices) {
        _viewModel = State(initialValue: services.makePhonemeViewModel(sentence: sentence, dialect: dialect))
    }

    var body: some View {
        PhonemeStudioView(viewModel: viewModel)
    }
}

// MARK: - 1. Immersion Hub & Runner

struct ImmersionHubView: View {
    let language: EFIGSLanguage
    let dialect: EFIGSDialect
    let services: VerbaAppServices
    let progress: CurriculumProgressStore

    @State private var selectedTier: DifficultyTier?
    @State private var expandedTiers: Set<DifficultyTier> = [.a1]

    private var allModules: [ImmersionModule] {
        CurriculumCatalog.immersionModules(for: language, dialect: dialect)
    }

    private var visibleTiers: [DifficultyTier] {
        selectedTier.map { [$0] } ?? DifficultyTier.allCases
    }

    var body: some View {
        ScrollView {
            LazyVStack(alignment: .leading, spacing: 12) {
                NavigationLink(value: AIImmersionLabRoute(language: language, dialect: dialect)) {
                    AILabBannerCard(
                        title: "AI Immersion",
                        subtitle: "Randomize A1–B2 drills",
                        icon: "square.grid.2x2.fill",
                        colors: [.indigo, .blue]
                    )
                }
                .buttonStyle(.plain)

                CompactTierBar(selectedTier: $selectedTier)

                ForEach(visibleTiers) { tier in
                    let tierModules = allModules.filter { $0.tier == tier }
                    if !tierModules.isEmpty {
                        CollapsibleTierSection(
                            tier: tier,
                            completedCount: progress.completionCount(in: tierModules.map(\.id)),
                            totalCount: tierModules.count,
                            isExpanded: selectedTier != nil || expandedTiers.contains(tier),
                            onToggle: { toggleTier(tier) }
                        ) {
                            ForEach(tierModules) { module in
                                NavigationLink(value: module) {
                                    ImmersionModuleRow(
                                        module: module,
                                        isCompleted: progress.isCompleted(module.id)
                                    )
                                }
                                .buttonStyle(.plain)
                            }
                        }
                    }
                }
            }
            .padding(14)
        }
        .navigationDestination(for: AIImmersionLabRoute.self) { route in
            AIImmersionLabView(language: route.language, dialect: route.dialect, services: services)
        }
        .navigationDestination(for: ImmersionModule.self) { module in
            ImmersionSessionRunnerView(module: module, services: services, progress: progress)
        }
    }

    private func toggleTier(_ tier: DifficultyTier) {
        withAnimation(.easeInOut(duration: 0.2)) {
            if expandedTiers.contains(tier) {
                expandedTiers.remove(tier)
            } else {
                expandedTiers.insert(tier)
            }
        }
    }
}

private struct AIImmersionLabRoute: Hashable {
    let language: EFIGSLanguage
    let dialect: EFIGSDialect
}

private struct ImmersionModuleRow: View {
    let module: ImmersionModule
    let isCompleted: Bool

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: module.icon)
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(module.tier.accentColor)
                .frame(width: 34, height: 34)
                .background(module.tier.accentColor.opacity(0.14), in: RoundedRectangle(cornerRadius: 9, style: .continuous))

            VStack(alignment: .leading, spacing: 2) {
                HStack(spacing: 6) {
                    Text(module.title)
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(.primary)
                        .lineLimit(1)
                    if isCompleted {
                        Image(systemName: "checkmark.circle.fill")
                            .font(.caption2)
                            .foregroundStyle(.green)
                    }
                }
                Text(module.contrastAxis.rawValue.replacingOccurrences(of: "_", with: " "))
                    .font(.caption2.weight(.medium))
                    .foregroundStyle(.secondary)
            }

            Spacer()

            Image(systemName: "chevron.right")
                .font(.caption2.weight(.semibold))
                .foregroundStyle(.tertiary)
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 10)
        .background(.background, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 12, style: .continuous)
                .stroke(isCompleted ? Color.green.opacity(0.32) : Color.secondary.opacity(0.14), lineWidth: 1)
        )
    }
}

struct ImmersionSessionRunnerView: View {
    let module: ImmersionModule
    let services: VerbaAppServices
    let progress: CurriculumProgressStore

    @Environment(\.dismiss) private var dismiss
    @State private var drills: [MinimalPairGrid] = []
    @State private var aiMasteryByGridID: [String: LearnerMasterySnapshot] = [:]
    @State private var currentIndex: Int = 0
    @State private var solvedCount: Int = 0
    @State private var solvedCurrentDrill: Bool = false
    @State private var isGeneratingAI: Bool = false
    @State private var isWaitingForNext: Bool = false
    @State private var autoAdvance: Bool = true
    @State private var prefetchTask: Task<Void, Never>?

    private var activeDrills: [MinimalPairGrid] {
        drills.isEmpty ? module.drills : drills
    }

    var body: some View {
        ScrollView {
            VStack(spacing: 12) {
                HStack(spacing: 8) {
                    Text(module.tier.rawValue)
                        .font(.caption.weight(.bold))
                        .padding(.horizontal, 8)
                        .padding(.vertical, 3)
                        .background(module.tier.accentColor.opacity(0.16), in: Capsule())
                        .foregroundStyle(module.tier.accentColor)

                    Toggle(isOn: $autoAdvance) {
                        Label("Auto AFM", systemImage: "sparkles")
                            .font(.caption2.weight(.bold))
                    }
                    .toggleStyle(.button)
                    .tint(.indigo)
                    .controlSize(.mini)

                    Spacer()

                    if isGeneratingAI {
                        ProgressView()
                            .controlSize(.mini)
                    }

                    Text("Q\(currentIndex + 1)")
                        .font(.caption.monospacedDigit().weight(.semibold))
                        .foregroundStyle(.secondary)

                    if solvedCount > 0 {
                        Label("\(solvedCount)", systemImage: "checkmark.circle.fill")
                            .font(.caption.monospacedDigit().weight(.bold))
                            .foregroundStyle(.green)
                    }
                }
                .padding(.horizontal, 16)

                if isWaitingForNext {
                    VStack(spacing: 12) {
                        ProgressView()
                        Text("Generating next \(module.tier.rawValue) question…")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(44)
                } else if activeDrills.indices.contains(currentIndex) {
                    let drill = activeDrills[currentIndex]
                    let mastery = aiMasteryByGridID[drill.id] ?? module.mastery
                    StableImmersionGridHost(
                        grid: drill,
                        mastery: mastery,
                        services: services,
                        onCorrectSelection: {
                            handleCorrectAnswer()
                        }
                    )
                    .id(drill.id)

                    if solvedCurrentDrill && !autoAdvance {
                        Button {
                            Task { await advanceToNextQuestion() }
                        } label: {
                            Label("Next Question", systemImage: "arrow.right.circle.fill")
                                .font(.headline)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 6)
                        }
                        .buttonStyle(.borderedProminent)
                        .tint(.green)
                        .padding(.horizontal, 16)
                    }
                }
            }
            .padding(.top, 8)
            .padding(.bottom, 24)
        }
        .navigationTitle(module.title)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button("Done") { dismiss() }
                    .font(.subheadline.weight(.semibold))
            }
        }
        .onAppear {
            if drills.isEmpty { drills = module.drills }
        }
        .task(id: currentIndex) {
            if drills.isEmpty { drills = module.drills }
            // Always keep at least one freshly generated AFM drill queued ahead of the user.
            if currentIndex + 1 >= drills.count {
                await prefetchNextAIDrill()
            }
        }
    }

    private func handleCorrectAnswer() {
        guard !solvedCurrentDrill else { return }
        solvedCurrentDrill = true
        solvedCount += 1
        if solvedCount >= module.drills.count {
            progress.markCompleted(module.id)
        }
        if autoAdvance {
            Task {
                try? await Task.sleep(for: .milliseconds(850))
                await advanceToNextQuestion()
            }
        }
    }

    private func advanceToNextQuestion() async {
        if currentIndex + 1 < drills.count {
            currentIndex += 1
            solvedCurrentDrill = false
            return
        }
        isWaitingForNext = true
        if let activeTask = prefetchTask {
            await activeTask.value
        } else {
            await prefetchNextAIDrill()
        }
        isWaitingForNext = false
        if currentIndex + 1 < drills.count {
            currentIndex += 1
            solvedCurrentDrill = false
        }
    }

    private func prefetchNextAIDrill() async {
        if let existing = prefetchTask {
            await existing.value
            return
        }
        if drills.isEmpty { drills = module.drills }
        let task = Task { @MainActor in
            isGeneratingAI = true
            defer {
                isGeneratingAI = false
                prefetchTask = nil
            }
            let dialect = drills.first?.dialect ?? module.language.defaultDialect
            let recent = drills.compactMap { $0.targetSlot?.sentence.text }
            let request = ImmersionGenerationRequest(
                language: module.language,
                dialect: dialect,
                cefrLevel: module.tier.cefrLevel,
                contrastAxis: module.contrastAxis,
                recentTargetSentences: recent
            )
            let outcome = await services.tutorEngine.generateRandomizedImmersionDrill(request: request)
            drills.append(outcome.grid)
            aiMasteryByGridID[outcome.grid.id] = outcome.mastery
        }
        prefetchTask = task
        await task.value
    }
}

// MARK: - 2. Phoneme Studio Hub & Runner

struct PhonemeHubView: View {
    let language: EFIGSLanguage
    let dialect: EFIGSDialect
    let services: VerbaAppServices
    let progress: CurriculumProgressStore

    @State private var selectedTier: DifficultyTier?
    @State private var expandedTiers: Set<DifficultyTier> = [.a1]

    private var allModules: [PhonemeModule] {
        CurriculumCatalog.phonemeModules(for: language, dialect: dialect)
    }

    private var visibleTiers: [DifficultyTier] {
        selectedTier.map { [$0] } ?? DifficultyTier.allCases
    }

    var body: some View {
        ScrollView {
            LazyVStack(alignment: .leading, spacing: 12) {
                NavigationLink(value: AIPronunciationLabRoute(language: language, dialect: dialect)) {
                    AILabBannerCard(
                        title: "AI Pronunciation",
                        subtitle: "Randomize A1–B2 phrases",
                        icon: "sparkles",
                        colors: [.purple, .indigo]
                    )
                }
                .buttonStyle(.plain)

                CompactTierBar(selectedTier: $selectedTier)

                ForEach(visibleTiers) { tier in
                    let tierModules = allModules.filter { $0.tier == tier }
                    if !tierModules.isEmpty {
                        CollapsibleTierSection(
                            tier: tier,
                            completedCount: progress.completionCount(in: tierModules.map(\.id)),
                            totalCount: tierModules.count,
                            isExpanded: selectedTier != nil || expandedTiers.contains(tier),
                            onToggle: { toggleTier(tier) }
                        ) {
                            ForEach(tierModules) { module in
                                NavigationLink(value: module) {
                                    PhonemeModuleRow(
                                        module: module,
                                        isCompleted: progress.isCompleted(module.id)
                                    )
                                }
                                .buttonStyle(.plain)
                            }
                        }
                    }
                }
            }
            .padding(14)
        }
        .navigationDestination(for: AIPronunciationLabRoute.self) { route in
            AIPronunciationLabView(language: route.language, dialect: route.dialect, services: services)
        }
        .navigationDestination(for: PhonemeModule.self) { module in
            PhonemeSessionRunnerView(module: module, dialect: dialect, services: services, progress: progress)
        }
    }

    private func toggleTier(_ tier: DifficultyTier) {
        withAnimation(.easeInOut(duration: 0.2)) {
            if expandedTiers.contains(tier) {
                expandedTiers.remove(tier)
            } else {
                expandedTiers.insert(tier)
            }
        }
    }
}

private struct AIPronunciationLabRoute: Hashable {
    let language: EFIGSLanguage
    let dialect: EFIGSDialect
}

private struct PhonemeModuleRow: View {
    let module: PhonemeModule
    let isCompleted: Bool

    var body: some View {
        HStack(spacing: 12) {
            Text(module.targetIPABadge)
                .font(.system(.caption2, design: .monospaced).weight(.bold))
                .foregroundStyle(module.tier.accentColor)
                .lineLimit(1)
                .minimumScaleFactor(0.7)
                .frame(width: 56, height: 34)
                .background(module.tier.accentColor.opacity(0.14), in: RoundedRectangle(cornerRadius: 9, style: .continuous))

            VStack(alignment: .leading, spacing: 2) {
                HStack(spacing: 6) {
                    Text(module.title)
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(.primary)
                        .lineLimit(1)
                    if isCompleted {
                        Image(systemName: "checkmark.circle.fill")
                            .font(.caption2)
                            .foregroundStyle(.green)
                    }
                }
                Text(module.contrastPair)
                    .font(.system(.caption2, design: .monospaced))
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
            }

            Spacer()

            Image(systemName: "chevron.right")
                .font(.caption2.weight(.semibold))
                .foregroundStyle(.tertiary)
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 10)
        .background(.background, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 12, style: .continuous)
                .stroke(isCompleted ? Color.green.opacity(0.32) : Color.secondary.opacity(0.14), lineWidth: 1)
        )
    }
}

struct PhonemeSessionRunnerView: View {
    let module: PhonemeModule
    let dialect: EFIGSDialect
    let services: VerbaAppServices
    let progress: CurriculumProgressStore

    @State private var phrases: [VerifiedSentence] = []
    @State private var aiNotesBySentenceID: [String: String] = [:]
    @State private var aiSourcesBySentenceID: [String: PronunciationGenerationSource] = [:]
    @State private var phraseIndex: Int = 0
    @State private var isGeneratingAI: Bool = false

    private var activePhrases: [VerifiedSentence] {
        phrases.isEmpty ? module.sentences : phrases
    }

    var body: some View {
        VStack(spacing: 0) {
            VStack(alignment: .leading, spacing: 8) {
                HStack(spacing: 8) {
                    Text(module.tier.rawValue)
                        .font(.caption.weight(.bold))
                        .padding(.horizontal, 7)
                        .padding(.vertical, 2)
                        .background(module.tier.accentColor.opacity(0.16), in: Capsule())
                        .foregroundStyle(module.tier.accentColor)

                    Text(module.targetIPABadge)
                        .font(.system(.caption, design: .monospaced).weight(.bold))
                        .foregroundStyle(.secondary)

                    if let currentID = activePhrases[safe: phraseIndex]?.id,
                       let source = aiSourcesBySentenceID[currentID], source.isOnDeviceAI {
                        Text("AFM")
                            .font(.system(size: 10, weight: .bold))
                            .padding(.horizontal, 6)
                            .padding(.vertical, 2)
                            .background(Color.purple.opacity(0.16), in: Capsule())
                            .foregroundStyle(.purple)
                    }

                    Spacer()

                    Text("\(phraseIndex + 1)/\(activePhrases.count)")
                        .font(.caption.monospacedDigit().weight(.semibold))
                        .foregroundStyle(.secondary)
                }

                HStack(spacing: 8) {
                    Button {
                        if phraseIndex > 0 { phraseIndex -= 1 }
                    } label: {
                        Image(systemName: "chevron.left")
                    }
                    .buttonStyle(.bordered)
                    .controlSize(.small)
                    .disabled(phraseIndex == 0)

                    Button {
                        Task { await advanceOrGeneratePhrase() }
                    } label: {
                        Image(systemName: "chevron.right")
                    }
                    .buttonStyle(.bordered)
                    .controlSize(.small)
                    .disabled(isGeneratingAI)

                    Button {
                        Task { await generateAdditionalPhrase() }
                    } label: {
                        HStack(spacing: 4) {
                            if isGeneratingAI {
                                ProgressView().controlSize(.mini)
                            } else {
                                Image(systemName: "sparkles")
                            }
                            Text("AI Phrase")
                                .font(.caption.weight(.semibold))
                        }
                    }
                    .buttonStyle(.borderedProminent)
                    .tint(.purple)
                    .controlSize(.small)
                    .disabled(isGeneratingAI)

                    Spacer()

                    Button {
                        progress.markCompleted(module.id)
                    } label: {
                        Image(systemName: progress.isCompleted(module.id) ? "checkmark.circle.fill" : "checkmark.circle")
                    }
                    .buttonStyle(.bordered)
                    .tint(progress.isCompleted(module.id) ? .green : module.tier.accentColor)
                    .controlSize(.small)
                }
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 8)
            .background(.ultraThinMaterial)

            if activePhrases.indices.contains(phraseIndex) {
                let sentence = activePhrases[phraseIndex]
                StablePhonemeStudioHost(
                    sentence: sentence,
                    dialect: dialect,
                    services: services
                )
                .id(sentence.id)
            }
        }
        .navigationTitle(module.title)
        .navigationBarTitleDisplayMode(.inline)
        .onAppear {
            if phrases.isEmpty { phrases = module.sentences }
        }
        .task(id: phraseIndex) {
            if phrases.isEmpty { phrases = module.sentences }
            // Keep one fresh AFM phrase pre-fetched ahead whenever reaching the end.
            if phraseIndex + 1 >= phrases.count {
                await appendBackgroundAIPhrase()
            }
        }
    }

    private func advanceOrGeneratePhrase() async {
        if phrases.isEmpty { phrases = module.sentences }
        if phraseIndex + 1 < phrases.count {
            phraseIndex += 1
            return
        }
        await generateAdditionalPhrase()
    }

    private func appendBackgroundAIPhrase() async {
        guard !isGeneratingAI else { return }
        isGeneratingAI = true
        defer { isGeneratingAI = false }
        let request = PronunciationGenerationRequest(
            language: module.language,
            dialect: dialect,
            cefrLevel: module.tier.cefrLevel,
            targetPhonemeFocus: "\(module.title) (\(module.targetIPABadge))",
            contrastPairHint: module.contrastPair,
            recentSentences: phrases.map(\.text)
        )
        let outcome = await services.tutorEngine.generateRandomizedPronunciationDrill(request: request)
        phrases.append(outcome.sentence)
        aiNotesBySentenceID[outcome.sentence.id] = outcome.focusCue
        aiSourcesBySentenceID[outcome.sentence.id] = outcome.source
    }

    private func generateAdditionalPhrase() async {
        if phrases.isEmpty { phrases = module.sentences }
        await appendBackgroundAIPhrase()
        if phraseIndex + 1 < phrases.count {
            phraseIndex = phrases.count - 1
        }
    }
}

private extension Array {
    subscript(safe index: Int) -> Element? {
        indices.contains(index) ? self[index] : nil
    }
}

// MARK: - 3. Roleplay Hub & Runner

struct RoleplayHubView: View {
    let language: EFIGSLanguage
    let dialect: EFIGSDialect
    let services: VerbaAppServices
    let progress: CurriculumProgressStore

    @State private var selectedTier: DifficultyTier?
    @State private var expandedTiers: Set<DifficultyTier> = [.a1]

    private var allModules: [RoleplayModule] {
        CurriculumCatalog.roleplayModules(for: language, dialect: dialect)
    }

    private var visibleTiers: [DifficultyTier] {
        selectedTier.map { [$0] } ?? DifficultyTier.allCases
    }

    var body: some View {
        ScrollView {
            LazyVStack(alignment: .leading, spacing: 12) {
                NavigationLink(value: AIRoleplayStudioRoute(language: language, dialect: dialect)) {
                    AILabBannerCard(
                        title: "AI Roleplay",
                        subtitle: "Custom A1–B2 scenarios",
                        icon: "bubble.left.and.bubble.right.fill",
                        colors: [.teal, .blue]
                    )
                }
                .buttonStyle(.plain)

                CompactTierBar(selectedTier: $selectedTier)

                ForEach(visibleTiers) { tier in
                    let tierModules = allModules.filter { $0.tier == tier }
                    if !tierModules.isEmpty {
                        CollapsibleTierSection(
                            tier: tier,
                            completedCount: progress.completionCount(in: tierModules.map(\.id)),
                            totalCount: tierModules.count,
                            isExpanded: selectedTier != nil || expandedTiers.contains(tier),
                            onToggle: { toggleTier(tier) }
                        ) {
                            ForEach(tierModules) { module in
                                NavigationLink(value: module) {
                                    RoleplayModuleRow(
                                        module: module,
                                        isCompleted: progress.isCompleted(module.id)
                                    )
                                }
                                .buttonStyle(.plain)
                            }
                        }
                    }
                }
            }
            .padding(14)
        }
        .navigationDestination(for: AIRoleplayStudioRoute.self) { route in
            AIRoleplayStudioView(language: route.language, dialect: route.dialect, services: services)
        }
        .navigationDestination(for: RoleplayModule.self) { module in
            RoleplaySessionRunnerView(module: module, dialect: dialect, services: services, progress: progress)
        }
    }

    private func toggleTier(_ tier: DifficultyTier) {
        withAnimation(.easeInOut(duration: 0.2)) {
            if expandedTiers.contains(tier) {
                expandedTiers.remove(tier)
            } else {
                expandedTiers.insert(tier)
            }
        }
    }
}

private struct AIRoleplayStudioRoute: Hashable {
    let language: EFIGSLanguage
    let dialect: EFIGSDialect
}

private struct RoleplayModuleRow: View {
    let module: RoleplayModule
    let isCompleted: Bool

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: module.icon)
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(module.tier.accentColor)
                .frame(width: 34, height: 34)
                .background(module.tier.accentColor.opacity(0.14), in: RoundedRectangle(cornerRadius: 9, style: .continuous))

            VStack(alignment: .leading, spacing: 2) {
                HStack(spacing: 6) {
                    Text(module.title)
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(.primary)
                        .lineLimit(1)
                    if isCompleted {
                        Image(systemName: "checkmark.circle.fill")
                            .font(.caption2)
                            .foregroundStyle(.green)
                    }
                }
                Text(module.personaName)
                    .font(.caption2.weight(.medium))
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
            }

            Spacer()

            Image(systemName: "chevron.right")
                .font(.caption2.weight(.semibold))
                .foregroundStyle(.tertiary)
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 10)
        .background(.background, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 12, style: .continuous)
                .stroke(isCompleted ? Color.green.opacity(0.32) : Color.secondary.opacity(0.14), lineWidth: 1)
        )
    }
}

struct RoleplaySessionRunnerView: View {
    let module: RoleplayModule
    let dialect: EFIGSDialect
    let services: VerbaAppServices
    let progress: CurriculumProgressStore

    @State private var viewModel: MilestoneRoleplayViewModel?
    @State private var activeStarterPrompts: [String] = []
    @State private var activeObjective: String = ""
    @State private var isRemixing: Bool = false
    @State private var isGrading: Bool = false
    @State private var evaluationOutcome: ExamEvaluationOutcome?

    var body: some View {
        VStack(spacing: 0) {
            HStack(spacing: 8) {
                Text(module.tier.rawValue)
                    .font(.caption2.weight(.bold))
                    .padding(.horizontal, 7)
                    .padding(.vertical, 3)
                    .background(module.tier.accentColor.opacity(0.16), in: Capsule())
                    .foregroundStyle(module.tier.accentColor)

                Text(activeObjective.isEmpty ? module.objective : activeObjective)
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .lineLimit(1)

                Spacer()

                Button {
                    Task { await gradeRoleplay() }
                } label: {
                    HStack(spacing: 4) {
                        if isGrading {
                            ProgressView().controlSize(.mini)
                        } else {
                            Image(systemName: "checkmark.seal.fill")
                        }
                        Text("Grade")
                            .font(.caption2.weight(.bold))
                    }
                }
                .buttonStyle(.borderedProminent)
                .tint(.green)
                .controlSize(.mini)
                .disabled(isGrading || (viewModel?.messages.filter { $0.sender == .learner }.isEmpty ?? true))
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 7)
            .background(.ultraThinMaterial)

            if let viewModel {
                MilestoneRoleplayView(
                    viewModel: viewModel,
                    starterPrompts: activeStarterPrompts.isEmpty ? module.starterPrompts : activeStarterPrompts
                )
                .onChange(of: viewModel.objectiveMet) { _, met in
                    if met { progress.markCompleted(module.id) }
                }
            }
        }
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button {
                    Task { await remixWithAFM() }
                } label: {
                    Label("Remix", systemImage: "sparkles")
                        .font(.caption.weight(.semibold))
                }
                .disabled(isRemixing)
            }
        }
        .sheet(item: Binding(
            get: { evaluationOutcome.map(IdentifiableExamEval.init) },
            set: { if $0 == nil { evaluationOutcome = nil } }
        )) { wrapped in
            ExamRubricSheet(
                outcome: wrapped.outcome,
                rubricTitle: "AFM Speaking Rubric (\(module.language.nativeName))",
                showNCLCBadge: module.language == .french,
                primaryActionTitle: "Remix Scenario",
                onPracticeAnother: {
                    evaluationOutcome = nil
                    Task { await remixWithAFM() }
                },
                onDismiss: { evaluationOutcome = nil }
            )
            .presentationDetents([.large])
        }
        .onAppear {
            if viewModel == nil {
                activeObjective = module.objective
                activeStarterPrompts = module.starterPrompts
                viewModel = services.makeRoleplayViewModel(module: module, dialect: dialect)
            }
        }
    }

    private func remixWithAFM() async {
        isRemixing = true
        defer { isRemixing = false }
        let request = RoleplayGenerationRequest(
            language: module.language,
            dialect: dialect,
            cefrLevel: module.tier.cefrLevel,
            settingCategory: .random,
            recentTitles: [module.title]
        )
        let outcome = await services.tutorEngine.generateRandomizedRoleplayScenario(request: request)
        activeObjective = outcome.objective
        activeStarterPrompts = outcome.starterPrompts
        viewModel = MilestoneRoleplayViewModel(
            scenarioTitle: outcome.title,
            scenarioBrief: outcome.scenarioBrief,
            openingTutorLine: outcome.openingLine,
            validSceneIDs: outcome.validSceneIDs,
            language: module.language,
            dialect: dialect,
            speechSession: services.speechSession,
            tutorEngine: services.tutorEngine,
            ttsEngine: services.ttsEngine,
            masterySnapshot: outcome.mastery
        )
    }

    private func gradeRoleplay() async {
        guard let vm = viewModel else { return }
        let learnerLines = vm.messages.filter { $0.sender == .learner }.map(\.text)
        guard !learnerLines.isEmpty else { return }
        isGrading = true
        defer { isGrading = false }
        let outcome = await services.tutorEngine.evaluateRoleplayConversation(
            language: module.language,
            dialect: dialect,
            targetLevel: module.tier.cefrLevel,
            scenarioBrief: vm.scenarioBrief,
            learnerUtterances: learnerLines
        )
        progress.markCompleted(module.id)
        evaluationOutcome = outcome
    }
}
