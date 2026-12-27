import SwiftUI
import VerbaCore
import VerbaCurriculum
import VerbaSpeech
import VerbaAI
import VerbaUI

struct ContentView: View {
    @State private var selectedLanguage: EFIGSLanguage = .french
    @State private var selectedDialect: EFIGSDialect = .frFR
    @State private var selectedTab: AppTab = .immersion
    @State private var services = VerbaAppServices()
    @State private var progress = CurriculumProgressStore()

    enum AppTab: Hashable {
        case immersion
        case phonemes
        case roleplay
        case tefTcf
    }

    var body: some View {
        TabView(selection: $selectedTab) {
            NavigationStack {
                ImmersionHubView(
                    language: selectedLanguage,
                    dialect: selectedDialect,
                    services: services,
                    progress: progress
                )
                .navigationTitle("Immersion")
                .toolbar { languageToolbarItem }
            }
            .tabItem {
                Label("Immersion", systemImage: "square.grid.2x2.fill")
            }
            .tag(AppTab.immersion)

            NavigationStack {
                PhonemeHubView(
                    language: selectedLanguage,
                    dialect: selectedDialect,
                    services: services,
                    progress: progress
                )
                .navigationTitle("Phonemes")
                .toolbar { languageToolbarItem }
            }
            .tabItem {
                Label("Phonemes", systemImage: "waveform")
            }
            .tag(AppTab.phonemes)

            NavigationStack {
                RoleplayHubView(
                    language: selectedLanguage,
                    dialect: selectedDialect,
                    services: services,
                    progress: progress
                )
                .navigationTitle("Roleplay")
                .toolbar { languageToolbarItem }
            }
            .tabItem {
                Label("Roleplay", systemImage: "bubble.left.and.bubble.right.fill")
            }
            .tag(AppTab.roleplay)

            NavigationStack {
                TEFTCFHubView(
                    services: services,
                    progress: progress
                )
            }
            .tabItem {
                Label("TEF / TCF", systemImage: "graduationcap.fill")
            }
            .tag(AppTab.tefTcf)
        }
    }

    @ToolbarContentBuilder
    private var languageToolbarItem: some ToolbarContent {
        ToolbarItem(placement: .topBarTrailing) {
            Menu {
                ForEach(EFIGSLanguage.allCases) { language in
                    Section(language.nativeName) {
                        ForEach(language.dialects) { dialect in
                            Button {
                                selectedLanguage = language
                                selectedDialect = dialect
                            } label: {
                                HStack {
                                    Text(dialect.displayName)
                                    if dialect == selectedDialect {
                                        Image(systemName: "checkmark")
                                    }
                                }
                            }
                        }
                    }
                }
            } label: {
                Label(selectedDialect.rawValue, systemImage: "globe")
                    .font(.subheadline.weight(.semibold))
            }
        }
    }
}

@MainActor
final class VerbaAppServices {
    let repository: InMemorySceneGraphRepository
    let fsrsStore: MultiDimensionalFSRSStore
    let ttsEngine: LocalTTSEngine
    let speechSession: SpeechEvaluationSession
    let tutorEngine: TutorEngine

    init() {
        let repo = InMemorySceneGraphRepository()
        let fsrs = MultiDimensionalFSRSStore()
        self.repository = repo
        self.fsrsStore = fsrs
        self.ttsEngine = LocalTTSEngine()
        self.speechSession = SpeechEvaluationSession()
        self.tutorEngine = TutorEngine(repository: repo, fsrsStore: fsrs)
    }

    func makeImmersionViewModel(
        grid: MinimalPairGrid,
        mastery: LearnerMasterySnapshot
    ) -> ImmersionGridViewModel {
        ImmersionGridViewModel(
            grid: grid,
            ttsEngine: ttsEngine,
            tutorEngine: tutorEngine,
            fsrsStore: fsrsStore,
            masterySnapshot: mastery
        )
    }

    func makePhonemeViewModel(
        sentence: VerifiedSentence,
        dialect: EFIGSDialect
    ) -> PhonemeStudioViewModel {
        PhonemeStudioViewModel(
            targetSentence: sentence,
            dialect: dialect,
            speechSession: speechSession,
            ttsEngine: ttsEngine,
            tutorEngine: tutorEngine,
            fsrsStore: fsrsStore
        )
    }

    func makeRoleplayViewModel(
        module: RoleplayModule,
        dialect: EFIGSDialect
    ) -> MilestoneRoleplayViewModel {
        MilestoneRoleplayViewModel(
            scenarioTitle: module.title,
            scenarioBrief: module.scenarioBrief,
            openingTutorLine: module.openingLine,
            validSceneIDs: module.validSceneIDs,
            language: module.language,
            dialect: dialect,
            speechSession: speechSession,
            tutorEngine: tutorEngine,
            ttsEngine: ttsEngine,
            masterySnapshot: module.mastery
        )
    }
}
