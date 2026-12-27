import SwiftUI
import Observation
import VerbaCore
import VerbaCurriculum

// MARK: - Difficulty Tiers (CEFR A1 -> B2)

enum DifficultyTier: String, CaseIterable, Identifiable, Hashable, Sendable {
    case a1 = "A1"
    case a2 = "A2"
    case b1 = "B1"
    case b2 = "B2"

    var id: String { rawValue }

    var cefrLevel: CEFRLevel {
        switch self {
        case .a1: .a1
        case .a2: .a2
        case .b1: .b1
        case .b2: .b2
        }
    }

    var title: String {
        switch self {
        case .a1: "Foundations"
        case .a2: "Elementary"
        case .b1: "Intermediate"
        case .b2: "Upper-Intermediate"
        }
    }

    var fullTitle: String {
        "\(rawValue) · \(title)"
    }

    var subtitle: String {
        switch self {
        case .a1: "Core people, actions, gender, and foundational sounds"
        case .a2: "Objects, negation, spatial motion, and duration contrasts"
        case .b1: "Tense shifts, connected speech, travel, and problem-solving"
        case .b2: "Register, nuance, rapid contrasts, and open discussion"
        }
    }

    var accentColor: Color {
        switch self {
        case .a1: .green
        case .a2: .blue
        case .b1: .orange
        case .b2: .purple
        }
    }

    var badgeIcon: String {
        switch self {
        case .a1: "leaf.fill"
        case .a2: "flame.fill"
        case .b1: "bolt.fill"
        case .b2: "crown.fill"
        }
    }
}

// MARK: - Section Module Definitions

struct ImmersionModule: Identifiable, Hashable, Sendable {
    let id: String
    let language: EFIGSLanguage
    let tier: DifficultyTier
    let title: String
    let subtitle: String
    let contrastAxis: ContrastAxis
    let icon: String
    let drills: [MinimalPairGrid]
    let mastery: LearnerMasterySnapshot
}

struct PhonemeModule: Identifiable, Hashable, Sendable {
    let id: String
    let language: EFIGSLanguage
    let tier: DifficultyTier
    let title: String
    let subtitle: String
    let targetIPABadge: String
    let contrastPair: String
    let articulationFocus: String
    let icon: String
    let sentences: [VerifiedSentence]
}

struct RoleplayModule: Identifiable, Hashable, Sendable {
    let id: String
    let language: EFIGSLanguage
    let tier: DifficultyTier
    let title: String
    let subtitle: String
    let personaName: String
    let objective: String
    let scenarioBrief: String
    let openingLine: String
    let validSceneIDs: [String]
    let starterPrompts: [String]
    let mastery: LearnerMasterySnapshot
    let icon: String
}

// MARK: - Persistent Module Progress Store

@MainActor
@Observable
final class CurriculumProgressStore {
    private static let storageKey = "com.verba.completedModuleIDs.v1"

    private(set) var completedModuleIDs: Set<String>

    init() {
        let saved = UserDefaults.standard.stringArray(forKey: Self.storageKey) ?? []
        self.completedModuleIDs = Set(saved)
    }

    func isCompleted(_ moduleID: String) -> Bool {
        completedModuleIDs.contains(moduleID)
    }

    func markCompleted(_ moduleID: String) {
        guard !completedModuleIDs.contains(moduleID) else { return }
        completedModuleIDs.insert(moduleID)
        UserDefaults.standard.set(Array(completedModuleIDs).sorted(), forKey: Self.storageKey)
    }

    func completionCount(in moduleIDs: [String]) -> Int {
        moduleIDs.filter { completedModuleIDs.contains($0) }.count
    }

    func resetAll() {
        completedModuleIDs.removeAll()
        UserDefaults.standard.removeObject(forKey: Self.storageKey)
    }
}
