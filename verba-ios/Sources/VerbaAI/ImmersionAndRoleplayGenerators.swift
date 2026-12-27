import Foundation
import VerbaCore
import VerbaCurriculum

// MARK: - 1. AFM Randomized 2x2 Immersion Drill Criteria & Models

/// CEFR A1–B2 criteria governing Apple Foundation Models 2x2 minimal-pair immersion drill generation.
public struct ImmersionDifficultyProfile: Sendable, Equatable {
    public let cefrLevel: CEFRLevel
    public let wordRange: ClosedRange<Int>
    public let grammarGuidance: String
    public let vocabularyGuidance: String
    public let recommendedAxes: [ContrastAxis]
    public let themePool: [String]
    public let samplingTemperature: Double

    public static func profile(for level: CEFRLevel, language: EFIGSLanguage) -> ImmersionDifficultyProfile {
        switch level {
        case .a1:
            return ImmersionDifficultyProfile(
                cefrLevel: .a1,
                wordRange: 4...6,
                grammarGuidance: "Contrast a single transparent feature: singular vs. plural, masculine vs. feminine (or German neuter), or basic present-tense action.",
                vocabularyGuidance: "Concrete everyday A1 nouns and verbs (man, woman, child, apple, bread, water, coffee, cup, book, eat, drink).",
                recommendedAxes: language.hasGrammaticalGender ? [.gender, .number, .verbTense] : [.number, .negation, .preposition],
                themePool: [
                    "park picnic", "breakfast table", "fruit bowl", "coffee counter",
                    "sunny bench", "kitchen shelf", "neighborhood bakery", "reading corner"
                ],
                samplingTemperature: 0.85
            )
        case .a2:
            return ImmersionDifficultyProfile(
                cefrLevel: .a2,
                wordRange: 6...9,
                grammarGuidance: language == .german
                    ? "Contrast German two-way prepositions (Accusative motion vs. Dative location), adjective endings, or kein/nicht negation."
                    : "Contrast spatial prepositions (on/under/into/in), color adjective concord, or affirmative vs. negative polarity.",
                vocabularyGuidance: "Everyday A2 objects, colors, rooms, cafés, parks, animals, and basic errands.",
                recommendedAxes: language == .german ? [.caseMotion, .preposition, .negation, .gender] : [.preposition, .negation, .gender, .verbTense],
                themePool: [
                    "walking into the park", "cat under the table", "market fruit stall",
                    "white cup on desk", "rainy afternoon café", "placing a book on a table",
                    "bicycle near the house", "ordering pastry and drink"
                ],
                samplingTemperature: 0.90
            )
        case .b1:
            return ImmersionDifficultyProfile(
                cefrLevel: .b1,
                wordRange: 8...12,
                grammarGuidance: "Contrast past vs. present vs. future timelines, polite requests vs. casual phrasing, or cause-and-effect clauses.",
                vocabularyGuidance: "Intermediate B1 travel, train stations, weather, work routines, and social plans.",
                recommendedAxes: [.verbTense, .register, .preposition, .negation],
                themePool: [
                    "train station departure", "coffee timeline past/present/future", "rainy commute",
                    "hotel check-in desk", "exchanging a ticket", "planning a weekend trip",
                    "restaurant table order", "pharmacy visit"
                ],
                samplingTemperature: 0.95
            )
        case .b2:
            return ImmersionDifficultyProfile(
                cefrLevel: .b2,
                wordRange: 11...16,
                grammarGuidance: "Contrast indicative certainty vs. subjunctive/conditional nuance, formal diplomacy vs. casual speech, or passive/concessive clauses.",
                vocabularyGuidance: "Upper-intermediate B2 workplace meetings, cinema/book reviews, polite complaints, and nuanced debate.",
                recommendedAxes: [.register, .verbTense, .caseMotion, .negation],
                themePool: [
                    "rescheduling a client meeting", "diplomatic restaurant complaint",
                    "film club critique", "book club reflection", "project deadline discussion",
                    "formal billing inquiry", "missed express connection", "museum exhibition talk"
                ],
                samplingTemperature: 1.00
            )
        }
    }
}

public struct ImmersionGenerationRequest: Sendable, Equatable {
    public let language: EFIGSLanguage
    public let dialect: EFIGSDialect
    public let cefrLevel: CEFRLevel
    /// Optional explicit contrast axis; `nil` picks randomly from the difficulty tier's recommended axes.
    public let contrastAxis: ContrastAxis?
    /// Optional theme override; `nil` picks randomly from the difficulty tier's theme pool.
    public let themeOverride: String?
    /// Recently generated target sentences to prevent repetition.
    public let recentTargetSentences: [String]

    public init(
        language: EFIGSLanguage,
        dialect: EFIGSDialect,
        cefrLevel: CEFRLevel,
        contrastAxis: ContrastAxis? = nil,
        themeOverride: String? = nil,
        recentTargetSentences: [String] = []
    ) {
        self.language = language
        self.dialect = dialect
        self.cefrLevel = cefrLevel
        self.contrastAxis = contrastAxis
        self.themeOverride = themeOverride
        self.recentTargetSentences = recentTargetSentences
    }
}

public struct GeneratedImmersionOutcome: Sendable, Equatable {
    public let grid: MinimalPairGrid
    public let mastery: LearnerMasterySnapshot
    public let themeUsed: String
    public let source: PronunciationGenerationSource
    public let generationTimeMs: Double

    public init(
        grid: MinimalPairGrid,
        mastery: LearnerMasterySnapshot,
        themeUsed: String,
        source: PronunciationGenerationSource,
        generationTimeMs: Double
    ) {
        self.grid = grid
        self.mastery = mastery
        self.themeUsed = themeUsed
        self.source = source
        self.generationTimeMs = generationTimeMs
    }
}

// MARK: - 2. AFM Randomized Roleplay Scenario Criteria & Models

public enum RoleplaySettingCategory: String, CaseIterable, Identifiable, Sendable {
    case random = "Random Mix"
    case foodAndCafe = "Café & Dining"
    case travelAndTransit = "Travel & Transit"
    case errandsAndCity = "City & Errands"
    case workAndCulture = "Work & Culture"

    public var id: String { rawValue }
}

/// CEFR A1–B2 criteria governing Apple Foundation Models randomized roleplay scenario generation.
public struct RoleplayDifficultyProfile: Sendable, Equatable {
    public let cefrLevel: CEFRLevel
    public let registerRule: String
    public let turnComplexityRule: String
    public let settingPools: [RoleplaySettingCategory: [String]]
    public let samplingTemperature: Double

    public func pickSetting(category: RoleplaySettingCategory) -> String {
        if category == .random {
            let all = settingPools.values.flatMap { $0 }
            return all.randomElement() ?? "sunny neighborhood café"
        }
        return settingPools[category]?.randomElement() ?? "sunny neighborhood café"
    }

    public static func profile(for level: CEFRLevel) -> RoleplayDifficultyProfile {
        switch level {
        case .a1:
            return RoleplayDifficultyProfile(
                cefrLevel: .a1,
                registerRule: "Warm, clear, friendly everyday phrasing using short present-tense questions.",
                turnComplexityRule: "1 short opening sentence (6–10 words) and 3 simple 4–7 word starter replies.",
                settingPools: [
                    .foodAndCafe: ["sunny bakery counter", "park picnic bench", "corner espresso bar", "ice cream stand"],
                    .travelAndTransit: ["local bus stop", "bike rental kiosk", "hotel lobby welcome"],
                    .errandsAndCity: ["small fruit stall", "neighborhood flower shop", "corner bookstore"],
                    .workAndCulture: ["language club hello", "library check-out desk", "museum ticket window"]
                ],
                samplingTemperature: 0.88
            )
        case .a2:
            return RoleplayDifficultyProfile(
                cefrLevel: .a2,
                registerRule: "Everyday polite forms (please / would like) with colors, quantities, locations, or negation.",
                turnComplexityRule: "1–2 clear sentences (8–14 words) and 3 practical 6–9 word starter replies.",
                settingPools: [
                    .foodAndCafe: ["busy piazza café", "weekend farmers market", "neighborhood bistro lunch", "patisserie cake counter"],
                    .travelAndTransit: ["regional train platform", "asking directions near the park", "checking into a guesthouse"],
                    .errandsAndCity: ["buying a winter scarf", "local pharmacy counter", "post office parcel desk"],
                    .workAndCulture: ["borrowing a novel at the library", "choosing concert seats", "inviting a friend to dinner"]
                ],
                samplingTemperature: 0.92
            )
        case .b1:
            return RoleplayDifficultyProfile(
                cefrLevel: .b1,
                registerRule: "Natural conversational register with past/future narration, cause-and-effect, and practical problem-solving.",
                turnComplexityRule: "1–2 engaging sentences (10–18 words) setting up a minor complication to solve; 3 varied starter replies.",
                settingPools: [
                    .foodAndCafe: ["changing a dinner reservation for allergies", "asking the chef about regional dishes", "splitting a group café bill"],
                    .travelAndTransit: ["rebooking a missed express train", "reporting a delayed suitcase", "swapping to a quieter hotel room"],
                    .errandsAndCity: ["returning a jacket without a receipt", "explaining symptoms to a pharmacist", "renting an apartment for a month"],
                    .workAndCulture: ["coordinating a team lunch", "recommending a favorite film", "planning a weekend mountain itinerary"]
                ],
                samplingTemperature: 0.96
            )
        case .b2:
            return RoleplayDifficultyProfile(
                cefrLevel: .b2,
                registerRule: "Polite formal register or articulate debate using conditionals, subjunctive, concession, and diplomacy.",
                turnComplexityRule: "2 nuanced sentences (14–22 words) presenting a delicate social, workplace, or cultural dilemma; 3 articulate starter replies.",
                settingPools: [
                    .foodAndCafe: ["diplomatically resolving a cold dish and bill error", "negotiating a private banquet menu", "debating sustainable coffee sourcing"],
                    .travelAndTransit: ["requesting compensation for a canceled connection", "mediating a double-booked train seat", "discussing urban transit reform"],
                    .errandsAndCity: ["negotiating lease renewal terms", "resolving a mistaken bank charge", "disputing a repair estimate tactfully"],
                    .workAndCulture: ["rescheduling a critical client review", "debating a polarizing independent film ending", "giving tactful peer feedback on a proposal"]
                ],
                samplingTemperature: 1.00
            )
        }
    }
}

public struct RoleplayGenerationRequest: Sendable, Equatable {
    public let language: EFIGSLanguage
    public let dialect: EFIGSDialect
    public let cefrLevel: CEFRLevel
    public let settingCategory: RoleplaySettingCategory
    public let recentTitles: [String]

    public init(
        language: EFIGSLanguage,
        dialect: EFIGSDialect,
        cefrLevel: CEFRLevel,
        settingCategory: RoleplaySettingCategory = .random,
        recentTitles: [String] = []
    ) {
        self.language = language
        self.dialect = dialect
        self.cefrLevel = cefrLevel
        self.settingCategory = settingCategory
        self.recentTitles = recentTitles
    }
}

public struct GeneratedRoleplayOutcome: Sendable, Equatable {
    public let id: String
    public let title: String
    public let personaName: String
    public let objective: String
    public let scenarioBrief: String
    public let openingLine: String
    public let starterPrompts: [String]
    public let validSceneIDs: [String]
    public let mastery: LearnerMasterySnapshot
    public let settingUsed: String
    public let source: PronunciationGenerationSource
    public let generationTimeMs: Double

    public init(
        id: String = "ai_rp_\(UUID().uuidString.prefix(8))",
        title: String,
        personaName: String,
        objective: String,
        scenarioBrief: String,
        openingLine: String,
        starterPrompts: [String],
        validSceneIDs: [String],
        mastery: LearnerMasterySnapshot,
        settingUsed: String,
        source: PronunciationGenerationSource,
        generationTimeMs: Double
    ) {
        self.id = id
        self.title = title
        self.personaName = personaName
        self.objective = objective
        self.scenarioBrief = scenarioBrief
        self.openingLine = openingLine
        self.starterPrompts = starterPrompts
        self.validSceneIDs = validSceneIDs
        self.mastery = mastery
        self.settingUsed = settingUsed
        self.source = source
        self.generationTimeMs = generationTimeMs
    }
}

// MARK: - Pre-Assigned Visual Contrast Slot Templates & Uniqueness Validator

/// One guaranteed-distinct visual & grammatical slot assigned to AFM when building a 2×2 immersion grid.
public struct ImmersionSlotSpec: Sendable, Equatable {
    public let sceneConceptKey: String
    public let contrastLabel: String
    public let scenePrompt: String

    public init(sceneConceptKey: String, contrastLabel: String, scenePrompt: String) {
        self.sceneConceptKey = sceneConceptKey
        self.contrastLabel = contrastLabel
        self.scenePrompt = scenePrompt
    }
}

/// Supplies guaranteed-distinct 4-slot visual contrast templates per `(ContrastAxis, CEFRLevel)`
/// so on-device AFM never collapses all 4 cards onto the same artwork or label.
public enum ImmersionSlotTemplateLibrary {
    public static func templates(for axis: ContrastAxis, level: CEFRLevel) -> [[ImmersionSlotSpec]] {
        switch axis {
        case .verbTense:
            if level == .a1 {
                return [
                    [
                        ImmersionSlotSpec(sceneConceptKey: "man_eat_apple", contrastLabel: "eat_apple", scenePrompt: "a man eating a red apple"),
                        ImmersionSlotSpec(sceneConceptKey: "woman_drink_water", contrastLabel: "drink_water", scenePrompt: "a woman drinking cold water"),
                        ImmersionSlotSpec(sceneConceptKey: "child_eat_bread", contrastLabel: "eat_bread", scenePrompt: "a child eating fresh bread"),
                        ImmersionSlotSpec(sceneConceptKey: "woman_present_coffee", contrastLabel: "drink_coffee", scenePrompt: "a woman drinking hot coffee")
                    ],
                    [
                        ImmersionSlotSpec(sceneConceptKey: "woman_walk_in_park", contrastLabel: "walk_in_park", scenePrompt: "a woman walking in the park"),
                        ImmersionSlotSpec(sceneConceptKey: "man_read_book", contrastLabel: "read_book", scenePrompt: "a man reading a book"),
                        ImmersionSlotSpec(sceneConceptKey: "cat_under_table", contrastLabel: "cat_sleeps", scenePrompt: "a cat sleeping under the table"),
                        ImmersionSlotSpec(sceneConceptKey: "dog_park", contrastLabel: "dog_runs", scenePrompt: "a dog running in the park")
                    ]
                ]
            } else {
                return [
                    [
                        ImmersionSlotSpec(sceneConceptKey: "woman_past_coffee", contrastLabel: "past_tense", scenePrompt: "she already drank her coffee earlier (past tense)"),
                        ImmersionSlotSpec(sceneConceptKey: "woman_present_coffee", contrastLabel: "present_tense", scenePrompt: "she is drinking coffee right now (present tense)"),
                        ImmersionSlotSpec(sceneConceptKey: "woman_future_coffee", contrastLabel: "future_tense", scenePrompt: "she will drink coffee tomorrow (future tense)"),
                        ImmersionSlotSpec(sceneConceptKey: "woman_no_coffee", contrastLabel: "negated", scenePrompt: "she does not drink coffee (negative)")
                    ],
                    [
                        ImmersionSlotSpec(sceneConceptKey: "train_past_station", contrastLabel: "past_departure", scenePrompt: "the train already left the station (past tense)"),
                        ImmersionSlotSpec(sceneConceptKey: "train_present_station", contrastLabel: "present_arrival", scenePrompt: "the train is arriving at the station right now (present tense)"),
                        ImmersionSlotSpec(sceneConceptKey: "train_future_station", contrastLabel: "future_trip", scenePrompt: "the train will depart tomorrow morning (future tense)"),
                        ImmersionSlotSpec(sceneConceptKey: "weather_rain_past", contrastLabel: "rainy_past", scenePrompt: "it was raining heavily outside the café (past)")
                    ]
                ]
            }

        case .gender:
            return [
                [
                    ImmersionSlotSpec(sceneConceptKey: "man_eat_apple", contrastLabel: "masculine_singular", scenePrompt: "one man eating a red apple"),
                    ImmersionSlotSpec(sceneConceptKey: "woman_eat_apple", contrastLabel: "feminine_singular", scenePrompt: "one woman eating a red apple"),
                    ImmersionSlotSpec(sceneConceptKey: "men_eat_apples_plural", contrastLabel: "masculine_plural", scenePrompt: "several men eating red apples"),
                    ImmersionSlotSpec(sceneConceptKey: "women_eat_apples_plural", contrastLabel: "feminine_plural", scenePrompt: "several women eating red apples")
                ],
                [
                    ImmersionSlotSpec(sceneConceptKey: "man_drink_water", contrastLabel: "masculine_man", scenePrompt: "the man drinks cold water"),
                    ImmersionSlotSpec(sceneConceptKey: "woman_drink_water", contrastLabel: "feminine_woman", scenePrompt: "the woman drinks cold water"),
                    ImmersionSlotSpec(sceneConceptKey: "child_eat_bread", contrastLabel: "child_bread", scenePrompt: "the child eats fresh bread"),
                    ImmersionSlotSpec(sceneConceptKey: "book_white", contrastLabel: "white_book", scenePrompt: "a white book is on the desk")
                ]
            ]

        case .number:
            return [
                [
                    ImmersionSlotSpec(sceneConceptKey: "man_eat_apple", contrastLabel: "one_man", scenePrompt: "one man eats one red apple (singular)"),
                    ImmersionSlotSpec(sceneConceptKey: "men_eat_apples_plural", contrastLabel: "many_men", scenePrompt: "the men eat red apples (plural)"),
                    ImmersionSlotSpec(sceneConceptKey: "woman_eat_apple_green", contrastLabel: "one_woman", scenePrompt: "one woman eats one green apple (singular)"),
                    ImmersionSlotSpec(sceneConceptKey: "women_eat_apples_green_plural", contrastLabel: "many_women", scenePrompt: "the women eat green apples (plural)")
                ],
                [
                    ImmersionSlotSpec(sceneConceptKey: "cat_under_table", contrastLabel: "one_cat", scenePrompt: "one cat sleeps under the table (singular)"),
                    ImmersionSlotSpec(sceneConceptKey: "cats_plural_home", contrastLabel: "many_cats", scenePrompt: "two cats play together at home (plural)"),
                    ImmersionSlotSpec(sceneConceptKey: "book_white", contrastLabel: "one_book", scenePrompt: "one white book sits on the desk (singular)"),
                    ImmersionSlotSpec(sceneConceptKey: "books_plural_library", contrastLabel: "many_books", scenePrompt: "several books are in the library (plural)")
                ]
            ]

        case .preposition:
            return [
                [
                    ImmersionSlotSpec(sceneConceptKey: "cup_on_table", contrastLabel: "on_table", scenePrompt: "the cup is on top of the table"),
                    ImmersionSlotSpec(sceneConceptKey: "cat_under_table", contrastLabel: "under_table", scenePrompt: "the cat is under the table"),
                    ImmersionSlotSpec(sceneConceptKey: "woman_walk_into_park_motion", contrastLabel: "into_park", scenePrompt: "the woman walks into the park"),
                    ImmersionSlotSpec(sceneConceptKey: "woman_standing_in_park_static", contrastLabel: "in_park", scenePrompt: "the woman stands inside the park")
                ],
                [
                    ImmersionSlotSpec(sceneConceptKey: "ball_red_on_table", contrastLabel: "ball_on_top", scenePrompt: "the red ball is on the table"),
                    ImmersionSlotSpec(sceneConceptKey: "dog_under_table", contrastLabel: "dog_under", scenePrompt: "the dog rests under the table"),
                    ImmersionSlotSpec(sceneConceptKey: "bike_near_house", contrastLabel: "near_house", scenePrompt: "the bicycle is near the house"),
                    ImmersionSlotSpec(sceneConceptKey: "book_in_library", contrastLabel: "in_library", scenePrompt: "the book is inside the library")
                ]
            ]

        case .caseMotion:
            return [
                [
                    ImmersionSlotSpec(sceneConceptKey: "woman_walk_into_park_motion", contrastLabel: "motion_into", scenePrompt: "she walks into the park (directional motion)"),
                    ImmersionSlotSpec(sceneConceptKey: "woman_standing_in_park_static", contrastLabel: "static_in", scenePrompt: "she stands in the park (static location)"),
                    ImmersionSlotSpec(sceneConceptKey: "put_book_on_table_motion", contrastLabel: "motion_onto", scenePrompt: "he puts the book onto the table (directional motion)"),
                    ImmersionSlotSpec(sceneConceptKey: "book_on_table_static", contrastLabel: "static_on", scenePrompt: "the book lies on the table (static location)")
                ]
            ]

        case .negation:
            return [
                [
                    ImmersionSlotSpec(sceneConceptKey: "man_no_drink_water", contrastLabel: "negated_water", scenePrompt: "the man does not drink water (negative)"),
                    ImmersionSlotSpec(sceneConceptKey: "man_drink_water", contrastLabel: "affirmative_water", scenePrompt: "the man drinks cold water (affirmative)"),
                    ImmersionSlotSpec(sceneConceptKey: "woman_no_eat_apple", contrastLabel: "negated_apple", scenePrompt: "the woman does not eat the apple (negative)"),
                    ImmersionSlotSpec(sceneConceptKey: "woman_eat_apple_green", contrastLabel: "affirmative_apple", scenePrompt: "the woman eats a green apple (affirmative)")
                ],
                [
                    ImmersionSlotSpec(sceneConceptKey: "woman_no_coffee", contrastLabel: "no_coffee", scenePrompt: "she does not drink coffee today (negative)"),
                    ImmersionSlotSpec(sceneConceptKey: "woman_present_coffee", contrastLabel: "drinks_coffee", scenePrompt: "she drinks hot coffee today (affirmative)"),
                    ImmersionSlotSpec(sceneConceptKey: "weather_no_rain", contrastLabel: "not_raining", scenePrompt: "it is not raining outside (negative)"),
                    ImmersionSlotSpec(sceneConceptKey: "weather_rain_cafe", contrastLabel: "raining", scenePrompt: "it is raining heavily outside (affirmative)")
                ]
            ]

        case .register:
            return [
                [
                    ImmersionSlotSpec(sceneConceptKey: "office_meeting_formal", contrastLabel: "formal_office", scenePrompt: "a polite formal request to reschedule a client meeting"),
                    ImmersionSlotSpec(sceneConceptKey: "cafe_informal_friend", contrastLabel: "casual_friend", scenePrompt: "a casual informal greeting to a close friend at a café"),
                    ImmersionSlotSpec(sceneConceptKey: "train_ticket_formal", contrastLabel: "formal_transit", scenePrompt: "a polite formal question to a train station agent"),
                    ImmersionSlotSpec(sceneConceptKey: "restaurant_formal_menu", contrastLabel: "formal_dining", scenePrompt: "a polite formal request to a restaurant server")
                ]
            ]

        case .phoneme:
            return [
                [
                    ImmersionSlotSpec(sceneConceptKey: "ball_red_on_table", contrastLabel: "red_ball", scenePrompt: "the red ball on the table"),
                    ImmersionSlotSpec(sceneConceptKey: "shovel_under_table", contrastLabel: "shovel_under", scenePrompt: "the shovel under the table"),
                    ImmersionSlotSpec(sceneConceptKey: "wheel_bike", contrastLabel: "bicycle", scenePrompt: "the bicycle near the street"),
                    ImmersionSlotSpec(sceneConceptKey: "house_home", contrastLabel: "quiet_house", scenePrompt: "the quiet house on the corner")
                ]
            ]
        }
    }

    /// Selects a randomized 4-slot template and rotates a random slot into index 0 (the target prompt).
    public static func pickRotatedTemplate(for axis: ContrastAxis, level: CEFRLevel) -> [ImmersionSlotSpec] {
        let pool = templates(for: axis, level: level)
        let chosen = pool.randomElement() ?? templates(for: .gender, level: .a1)[0]
        let targetIdx = Int.random(in: 0..<chosen.count)
        return Array(chosen[targetIdx...]) + Array(chosen[..<targetIdx])
    }
}

/// Validates and repairs AFM-generated 2×2 immersion quads so all 4 options are strictly distinct
/// in sentence text, scene concept artwork key, and contrast label.
public enum ImmersionQuadValidator {
    public static func normalizeSentence(_ text: String) -> String {
        text
            .lowercased()
            .components(separatedBy: CharacterSet.alphanumerics.inverted)
            .filter { !$0.isEmpty }
            .joined(separator: " ")
    }

    /// Binds AFM's generated sentences to the pre-assigned distinct visual template slots
    /// and rejects the quad if any sentences are empty or duplicated.
    public static func bindAndValidate(
        raw: GeneratedImmersionQuad,
        assignedSlots: [ImmersionSlotSpec]
    ) -> GeneratedImmersionQuad? {
        guard raw.cards.count == 4, assignedSlots.count == 4 else { return nil }

        let boundCards: [GeneratedImmersionCard] = zip(raw.cards, assignedSlots).map { card, slot in
            GeneratedImmersionCard(
                sentence: card.sentence.trimmingCharacters(in: .whitespacesAndNewlines),
                sceneConceptKey: slot.sceneConceptKey,
                contrastLabel: slot.contrastLabel,
                englishGloss: card.englishGloss.trimmingCharacters(in: .whitespacesAndNewlines)
            )
        }

        let boundQuad = GeneratedImmersionQuad(
            cards: boundCards,
            targetLanguageHint: raw.targetLanguageHint.trimmingCharacters(in: .whitespacesAndNewlines)
        )
        return isStrictlyDistinct(boundQuad) ? boundQuad : nil
    }

    /// Returns true iff the quad has exactly 4 non-empty cards with 4 unique normalized sentences,
    /// 4 unique `sceneConceptKey`s, and 4 unique `contrastLabel`s.
    public static func isStrictlyDistinct(_ quad: GeneratedImmersionQuad) -> Bool {
        guard quad.cards.count == 4 else { return false }

        let normalizedSentences = quad.cards.map { normalizeSentence($0.sentence) }
        guard normalizedSentences.allSatisfy({ !$0.isEmpty }),
              Set(normalizedSentences).count == 4 else {
            return false
        }

        let conceptKeys = quad.cards.map { $0.sceneConceptKey.trimmingCharacters(in: .whitespacesAndNewlines).lowercased() }
        guard conceptKeys.allSatisfy({ !$0.isEmpty }),
              Set(conceptKeys).count == 4 else {
            return false
        }

        let labels = quad.cards.map { $0.contrastLabel.trimmingCharacters(in: .whitespacesAndNewlines).lowercased() }
        guard labels.allSatisfy({ !$0.isEmpty }),
              Set(labels).count == 4 else {
            return false
        }

        return true
    }
}

// MARK: - Helpers & Offline Procedural Fallbacks

enum GenderInferenceHelper {
    /// Infers grammatical gender cues from leading German/Romance determiners for card badges.
    static func inferGender(from sentence: String, language: EFIGSLanguage) -> GrammaticalGender? {
        let words = sentence.lowercased().split(separator: " ").map(String.init)
        guard !words.isEmpty else { return nil }
        switch language {
        case .german:
            if words.contains("der") || words.contains("den") || words.contains("einen") { return .masculine }
            if words.contains("das") { return .neuter }
            if words.contains("die") || words.contains("eine") { return .feminine }
            return nil
        case .french:
            if words.contains("la") || words.contains("une") { return .feminine }
            if words.contains("le") || words.contains("un") { return .masculine }
            return nil
        case .italian:
            if words.contains("la") || words.contains("una") { return .feminine }
            if words.contains("il") || words.contains("un") || words.contains("lo") { return .masculine }
            return nil
        case .spanish:
            if words.contains("la") || words.contains("una") || words.contains("las") { return .feminine }
            if words.contains("el") || words.contains("un") || words.contains("los") { return .masculine }
            return nil
        case .english:
            return nil
        }
    }
}

enum ProceduralImmersionFallback {
    static func generateQuad(for request: ImmersionGenerationRequest, axis: ContrastAxis) -> GeneratedImmersionQuad {
        let pool = quadPool(for: request.language, level: request.cefrLevel)
        let recentNormalized = Set(request.recentTargetSentences.map(ImmersionQuadValidator.normalizeSentence))

        // Build all 4 target rotations across every quad in the pool and prefer unseen target sentences.
        var candidates: [GeneratedImmersionQuad] = []
        for quad in pool where quad.cards.count == 4 {
            for targetIdx in 0..<4 {
                let rotated = Array(quad.cards[targetIdx...]) + Array(quad.cards[..<targetIdx])
                candidates.append(GeneratedImmersionQuad(cards: rotated, targetLanguageHint: quad.targetLanguageHint))
            }
        }
        let unseen = candidates.filter { !recentNormalized.contains(ImmersionQuadValidator.normalizeSentence($0.cards[0].sentence)) }
        if let picked = (unseen.isEmpty ? candidates : unseen).randomElement() {
            return picked
        }
        return pool[0]
    }

    private static func quadPool(for language: EFIGSLanguage, level: CEFRLevel) -> [GeneratedImmersionQuad] {
        switch (language, level) {
        case (.french, .a1), (.french, .a2):
            return [
                GeneratedImmersionQuad(
                    cards: [
                        GeneratedImmersionCard(sentence: "L'homme mange une pomme rouge.", sceneConceptKey: "man_eat_apple", contrastLabel: "eat_apple", englishGloss: "The man eats a red apple."),
                        GeneratedImmersionCard(sentence: "La femme boit de l'eau fraîche.", sceneConceptKey: "woman_drink_water", contrastLabel: "drink_water", englishGloss: "The woman drinks cold water."),
                        GeneratedImmersionCard(sentence: "L'enfant mange du pain chaud.", sceneConceptKey: "child_eat_bread", contrastLabel: "eat_bread", englishGloss: "The child eats warm bread."),
                        GeneratedImmersionCard(sentence: "La femme boit un café chaud.", sceneConceptKey: "woman_present_coffee", contrastLabel: "drink_coffee", englishGloss: "The woman drinks a hot coffee.")
                    ],
                    targetLanguageHint: "Observe le sujet, le verbe et l'objet sur chaque image."
                ),
                GeneratedImmersionQuad(
                    cards: [
                        GeneratedImmersionCard(sentence: "Les femmes mangent des pommes vertes.", sceneConceptKey: "women_eat_apples_green_plural", contrastLabel: "feminine_plural", englishGloss: "The women eat green apples."),
                        GeneratedImmersionCard(sentence: "La femme mange une pomme rouge.", sceneConceptKey: "woman_eat_apple", contrastLabel: "feminine_singular", englishGloss: "The woman eats a red apple."),
                        GeneratedImmersionCard(sentence: "L'homme ne boit pas d'eau.", sceneConceptKey: "man_no_drink_water", contrastLabel: "negated", englishGloss: "The man does not drink water."),
                        GeneratedImmersionCard(sentence: "Le chat dort sous la table.", sceneConceptKey: "cat_under_table", contrastLabel: "under_table", englishGloss: "The cat sleeps under the table.")
                    ],
                    targetLanguageHint: "Repère le pluriel, la négation ou la position dans l'image."
                )
            ]
        case (.french, .b1), (.french, .b2):
            return [
                GeneratedImmersionQuad(
                    cards: [
                        GeneratedImmersionCard(sentence: "Elle a déjà bu tout son café avant de partir.", sceneConceptKey: "woman_past_coffee", contrastLabel: "past_tense", englishGloss: "She already drank all her coffee before leaving."),
                        GeneratedImmersionCard(sentence: "Elle va boire un café sur la terrasse demain.", sceneConceptKey: "woman_future_coffee", contrastLabel: "future_tense", englishGloss: "She is going to drink a coffee on the terrace tomorrow."),
                        GeneratedImmersionCard(sentence: "Bien que le film soit long, il reste captivant.", sceneConceptKey: "film_debate", contrastLabel: "subjunctive_film", englishGloss: "Although the film is long, it stays captivating."),
                        GeneratedImmersionCard(sentence: "Pourriez-vous confirmer l'horaire du train ?", sceneConceptKey: "train_ticket_formal", contrastLabel: "formal_train", englishGloss: "Could you confirm the train schedule?")
                    ],
                    targetLanguageHint: "Repère le temps du verbe et le contexte de la scène."
                ),
                GeneratedImmersionQuad(
                    cards: [
                        GeneratedImmersionCard(sentence: "Pourrions-nous déplacer la réunion à vendredi ?", sceneConceptKey: "office_meeting_formal", contrastLabel: "formal_office", englishGloss: "Could we move the meeting to Friday?"),
                        GeneratedImmersionCard(sentence: "Il pleuvait fort quand nous sommes entrés au café.", sceneConceptKey: "weather_rain_past", contrastLabel: "rainy_past", englishGloss: "It was raining heavily when we entered the café."),
                        GeneratedImmersionCard(sentence: "Elle ne prend jamais de café le soir.", sceneConceptKey: "woman_no_coffee", contrastLabel: "negated_coffee", englishGloss: "She never drinks coffee in the evening."),
                        GeneratedImmersionCard(sentence: "Le train partira demain matin à huit heures.", sceneConceptKey: "train_future_station", contrastLabel: "future_train", englishGloss: "The train will leave tomorrow morning at eight.")
                    ],
                    targetLanguageHint: "Identifie l'indice de temps ou de registre poli."
                )
            ]
        case (.german, .a1), (.german, .a2):
            return [
                GeneratedImmersionQuad(
                    cards: [
                        GeneratedImmersionCard(sentence: "Sie geht schnell in den Park.", sceneConceptKey: "woman_walk_into_park_motion", contrastLabel: "motion_into", englishGloss: "She walks quickly into the park."),
                        GeneratedImmersionCard(sentence: "Sie wartet ruhig in dem Park.", sceneConceptKey: "woman_standing_in_park_static", contrastLabel: "static_in", englishGloss: "She waits calmly in the park."),
                        GeneratedImmersionCard(sentence: "Das Kind isst frisches Brot.", sceneConceptKey: "child_eat_bread", contrastLabel: "eat_bread", englishGloss: "The child eats fresh bread."),
                        GeneratedImmersionCard(sentence: "Der Mann trinkt kein Wasser.", sceneConceptKey: "man_no_drink_water", contrastLabel: "negated_water", englishGloss: "The man drinks no water.")
                    ],
                    targetLanguageHint: "Achte auf Bewegung (Akkusativ), Ort (Dativ) oder Verneinung."
                )
            ]
        case (.german, .b1), (.german, .b2):
            return [
                GeneratedImmersionQuad(
                    cards: [
                        GeneratedImmersionCard(sentence: "Könnten wir den Termin auf Freitag verschieben?", sceneConceptKey: "office_meeting_formal", contrastLabel: "formal_office", englishGloss: "Could we move the appointment to Friday?"),
                        GeneratedImmersionCard(sentence: "Wir bleiben im Café, weil es stark regnet.", sceneConceptKey: "weather_rain_cafe", contrastLabel: "rainy_cafe", englishGloss: "We stay in the café because it is raining heavily."),
                        GeneratedImmersionCard(sentence: "Sie ist gestern in den Stadtpark gegangen.", sceneConceptKey: "park_past_motion", contrastLabel: "past_motion", englishGloss: "Yesterday she walked into the city park."),
                        GeneratedImmersionCard(sentence: "Trotz des Regens fährt der Zug pünktlich ab.", sceneConceptKey: "train_present_station", contrastLabel: "present_train", englishGloss: "Despite the rain the train departs on time.")
                    ],
                    targetLanguageHint: "Achte auf Zeitform, Konjunktiv II oder Kontext."
                )
            ]
        case (.italian, .a1), (.italian, .a2):
            return [
                GeneratedImmersionQuad(
                    cards: [
                        GeneratedImmersionCard(sentence: "La palla rossa è sul tavolo.", sceneConceptKey: "ball_red_on_table", contrastLabel: "on_table", englishGloss: "The red ball is on the table."),
                        GeneratedImmersionCard(sentence: "La pala nuova è sotto il tavolo.", sceneConceptKey: "shovel_under_table", contrastLabel: "under_table", englishGloss: "The new shovel is under the table."),
                        GeneratedImmersionCard(sentence: "L'uomo non beve l'acqua.", sceneConceptKey: "man_no_drink_water", contrastLabel: "negated_water", englishGloss: "The man does not drink water."),
                        GeneratedImmersionCard(sentence: "La donna cammina nel parco.", sceneConceptKey: "woman_walk_in_park", contrastLabel: "in_park", englishGloss: "The woman walks in the park.")
                    ],
                    targetLanguageHint: "Osserva l'oggetto, la posizione o la negazione."
                )
            ]
        case (.italian, .b1), (.italian, .b2):
            return [
                GeneratedImmersionQuad(
                    cards: [
                        GeneratedImmersionCard(sentence: "Penso che questo film sia davvero originale.", sceneConceptKey: "film_debate", contrastLabel: "subjunctive_film", englishGloss: "I think this film is truly original."),
                        GeneratedImmersionCard(sentence: "Ha già bevuto tutto il caffè espresso.", sceneConceptKey: "woman_past_coffee", contrastLabel: "past_coffee", englishGloss: "She already drank all the espresso."),
                        GeneratedImmersionCard(sentence: "Potrebbe cambiare il biglietto del treno?", sceneConceptKey: "train_ticket_formal", contrastLabel: "formal_train", englishGloss: "Could you change the train ticket?"),
                        GeneratedImmersionCard(sentence: "Benché il piatto sia buono, è tiepido.", sceneConceptKey: "restaurant_formal_menu", contrastLabel: "formal_dining", englishGloss: "Although the dish is good, it is lukewarm.")
                    ],
                    targetLanguageHint: "Nota il tempo verbale o il registro cortese."
                )
            ]
        case (.spanish, .a1), (.spanish, .a2):
            return [
                GeneratedImmersionQuad(
                    cards: [
                        GeneratedImmersionCard(sentence: "Ella va al parque con su perro.", sceneConceptKey: "woman_walk_into_park_motion", contrastLabel: "into_park", englishGloss: "She goes to the park with her dog."),
                        GeneratedImmersionCard(sentence: "La taza blanca está en la mesa.", sceneConceptKey: "cup_on_table", contrastLabel: "on_table", englishGloss: "The white cup is on the table."),
                        GeneratedImmersionCard(sentence: "El gato duerme debajo de la mesa.", sceneConceptKey: "cat_under_table", contrastLabel: "under_table", englishGloss: "The cat sleeps under the table."),
                        GeneratedImmersionCard(sentence: "El hombre no bebe agua fría.", sceneConceptKey: "man_no_drink_water", contrastLabel: "negated_water", englishGloss: "The man does not drink cold water.")
                    ],
                    targetLanguageHint: "Observa el movimiento, la posición o la negación."
                )
            ]
        case (.spanish, .b1), (.spanish, .b2):
            return [
                GeneratedImmersionQuad(
                    cards: [
                        GeneratedImmersionCard(sentence: "Espero que el tren llegue puntual hoy.", sceneConceptKey: "train_present_station", contrastLabel: "subjunctive_train", englishGloss: "I hope the train arrives on time today."),
                        GeneratedImmersionCard(sentence: "Llovía mucho cuando entramos al café.", sceneConceptKey: "weather_rain_past", contrastLabel: "rainy_past", englishGloss: "It was raining heavily when we entered the café."),
                        GeneratedImmersionCard(sentence: "Este café con leche es para mí.", sceneConceptKey: "woman_present_coffee", contrastLabel: "present_coffee", englishGloss: "This latte is for me."),
                        GeneratedImmersionCard(sentence: "Disculpe, creo que hay un error en la cuenta.", sceneConceptKey: "restaurant_formal_menu", contrastLabel: "formal_dining", englishGloss: "Excuse me, I think there is an error on the bill.")
                    ],
                    targetLanguageHint: "Fíjate en el tiempo verbal o el registro formal."
                )
            ]
        case (.english, .a1), (.english, .a2):
            return [
                GeneratedImmersionQuad(
                    cards: [
                        GeneratedImmersionCard(sentence: "She walks quickly into the sunny park.", sceneConceptKey: "woman_walk_into_park_motion", contrastLabel: "motion_into", englishGloss: "She walks quickly into the sunny park."),
                        GeneratedImmersionCard(sentence: "She is standing in the quiet park.", sceneConceptKey: "woman_standing_in_park_static", contrastLabel: "static_in", englishGloss: "She is standing in the quiet park."),
                        GeneratedImmersionCard(sentence: "The cat is sleeping under the wooden table.", sceneConceptKey: "cat_under_table", contrastLabel: "under_table", englishGloss: "The cat is sleeping under the wooden table."),
                        GeneratedImmersionCard(sentence: "The man isn't drinking his cold water.", sceneConceptKey: "man_no_drink_water", contrastLabel: "negated_water", englishGloss: "The man isn't drinking his cold water.")
                    ],
                    targetLanguageHint: "Notice the action, position, or negation clue."
                )
            ]
        case (.english, .b1), (.english, .b2):
            return [
                GeneratedImmersionQuad(
                    cards: [
                        GeneratedImmersionCard(sentence: "Would you mind moving our review meeting to Friday?", sceneConceptKey: "office_meeting_formal", contrastLabel: "formal_office", englishGloss: "Would you mind moving our review meeting to Friday?"),
                        GeneratedImmersionCard(sentence: "I have just missed the express train in the rain.", sceneConceptKey: "train_past_station", contrastLabel: "past_train", englishGloss: "I have just missed the express train in the rain."),
                        GeneratedImmersionCard(sentence: "Although the pacing felt slow, the film ending shone.", sceneConceptKey: "film_debate", contrastLabel: "concession_film", englishGloss: "Although the pacing felt slow, the film ending shone."),
                        GeneratedImmersionCard(sentence: "She drank all her espresso before paying the bill.", sceneConceptKey: "woman_past_coffee", contrastLabel: "past_coffee", englishGloss: "She drank all her espresso before paying the bill.")
                    ],
                    targetLanguageHint: "Spot the tense or diplomatic register clue."
                )
            ]
        }
    }
}

enum ProceduralRoleplayFallback {
    static func generate(for request: RoleplayGenerationRequest, setting: String) -> GeneratedRoleplayScenario {
        switch (request.language, request.cefrLevel) {
        case (.french, .a1), (.french, .a2):
            return GeneratedRoleplayScenario(
                title: "Pause au Marché",
                personaName: "Claire",
                objective: "Greet Claire, pick two fresh items, and ask the price",
                scenarioBrief: "You are at a lively \(setting) choosing fresh fruit and bread.",
                openingLine: "Bonjour ! Tout est très frais ce matin. Vous voulez des pommes vertes ou du pain chaud ?",
                starterPrompts: ["Bonjour ! Je voudrais des pommes vertes.", "Et du pain chaud, s'il vous plaît.", "C'est combien, merci ?"],
                sceneConceptKey: "market_shop"
            )
        case (.french, .b1), (.french, .b2):
            return GeneratedRoleplayScenario(
                title: "Imprévu à la Gare",
                personaName: "Julien",
                objective: "Explain your delay politely and arrange a smooth alternative",
                scenarioBrief: "Handling an unexpected change at a \(setting) using polite conditionals.",
                openingLine: "Bonjour ! On dirait que votre correspondance a été perturbée. Comment puis-je vous aider ?",
                starterPrompts: ["Excusez-moi, j'ai raté ma correspondance.", "Pourriez-vous vérifier le prochain départ ?", "Je vous remercie beaucoup pour votre aide."],
                sceneConceptKey: "train_station"
            )
        case (.german, .a1), (.german, .a2):
            return GeneratedRoleplayScenario(
                title: "Am Bäckerstand",
                personaName: "Mia",
                objective: "Order two items using der/die/das and polite bitte",
                scenarioBrief: "A bright morning visit to a \(setting) in Germany.",
                openingLine: "Guten Morgen! Möchten Sie heute frisches Brot oder lieber einen warmen Kaffee?",
                starterPrompts: ["Guten Morgen! Ich möchte einen Kaffee.", "Ich nehme das Brot mit, bitte.", "Vielen Dank, schönen Tag noch!"],
                sceneConceptKey: "cafe_order"
            )
        case (.german, .b1), (.german, .b2):
            return GeneratedRoleplayScenario(
                title: "Planänderung im Büro",
                personaName: "Herr Klein",
                objective: "Negotiate a new schedule politely using Konjunktiv II",
                scenarioBrief: "Coordinating an urgent schedule adjustment during a \(setting).",
                openingLine: "Guten Tag! Schaffen wir die Präsentation morgen früh, oder sollten wir kurz umplanen?",
                starterPrompts: ["Könnten wir den Termin auf Freitag verschieben?", "Der Bericht wird heute noch geprüft.", "Vielen Dank für Ihr Verständnis!"],
                sceneConceptKey: "office_meeting"
            )
        case (.italian, .a1), (.italian, .a2):
            return GeneratedRoleplayScenario(
                title: "Colazione al Bar",
                personaName: "Sofia",
                objective: "Order espresso and pastry and ask where to sit",
                scenarioBrief: "Stopping by a lively \(setting) in Italy.",
                openingLine: "Buongiorno! Prende un caffè al banco o preferisce sedersi al tavolo?",
                starterPrompts: ["Buongiorno! Vorrei un caffè e un cornetto.", "Mi siedo al tavolo vicino alla finestra.", "Grazie mille, è buonissimo!"],
                sceneConceptKey: "cafe_order"
            )
        case (.italian, .b1), (.italian, .b2):
            return GeneratedRoleplayScenario(
                title: "Cambio di Programma",
                personaName: "Lorenzo",
                objective: "Resolve a schedule or reservation hiccup using polite Lei",
                scenarioBrief: "Navigating a diplomatic request during a \(setting).",
                openingLine: "Buonasera! Mi dica pure, c'è qualcosa che possiamo sistemare per Lei?",
                starterPrompts: ["Mi scusi, temo ci sia un piccolo malinteso.", "Potrebbe verificare la nostra prenotazione?", "La ringrazio molto per la cortesia."],
                sceneConceptKey: "restaurant_formal"
            )
        case (.spanish, .a1), (.spanish, .a2):
            return GeneratedRoleplayScenario(
                title: "Mañana en la Plaza",
                personaName: "Sofía",
                objective: "Order a drink and snack and ask for the check",
                scenarioBrief: "Relaxing at a sunlit \(setting).",
                openingLine: "¡Buenos días! ¿Qué le apetece tomar hoy en la terraza?",
                starterPrompts: ["¡Buenos días! Quiero un café con leche.", "Y una manzana verde, por favor.", "¿Me trae la cuenta, gracias?"],
                sceneConceptKey: "cafe_order"
            )
        case (.spanish, .b1), (.spanish, .b2):
            return GeneratedRoleplayScenario(
                title: "Ajuste de Viaje",
                personaName: "Mateo",
                objective: "Explain a disruption and negotiate the best next option",
                scenarioBrief: "Solving an unexpected travel or booking issue at a \(setting).",
                openingLine: "Buenas tardes. Veo que hubo un cambio en su reserva. ¿Cómo prefiere que lo solucionemos?",
                starterPrompts: ["Disculpe, perdí la conexión por la lluvia.", "¿Podría cambiarme al siguiente horario?", "Espero que podamos resolverlo pronto, gracias."],
                sceneConceptKey: "train_station"
            )
        case (.english, .a1), (.english, .a2):
            return GeneratedRoleplayScenario(
                title: "Neighborhood Café Stop",
                personaName: "Alex",
                objective: "Order a drink and snack and ask about seating",
                scenarioBrief: "Dropping into a friendly \(setting).",
                openingLine: "Good morning! Would you like hot coffee or cold water with your snack today?",
                starterPrompts: ["Good morning! I'd like a hot coffee, please.", "Can I sit at the table by the window?", "Thank you very much!"],
                sceneConceptKey: "cafe_order"
            )
        case (.english, .b1), (.english, .b2):
            return GeneratedRoleplayScenario(
                title: "Diplomatic Schedule Shift",
                personaName: "Jordan",
                objective: "Propose a thoughtful adjustment using polite hedging",
                scenarioBrief: "Working through a nuanced schedule or service issue at a \(setting).",
                openingLine: "Hi there! Thanks for flagging this early—how would you like to adjust our plan?",
                starterPrompts: ["Would you mind pushing our review to Friday morning?", "Although the draft is ready, we want one more check.", "I really appreciate your flexibility!"],
                sceneConceptKey: "office_meeting"
            )
        }
    }
}
