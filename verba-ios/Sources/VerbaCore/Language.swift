import Foundation

// MARK: - Core EFIGS Languages & CEFR

/// The five supported v1 languages in Verba (5 × 4 = 20 bidirectional pairs).
public enum EFIGSLanguage: String, CaseIterable, Codable, Hashable, Sendable, Identifiable {
    case english = "en"
    case french = "fr"
    case italian = "it"
    case german = "de"
    case spanish = "es"

    public var id: String { rawValue }

    /// Native autonym displayed inside target-language UI surfaces.
    public var nativeName: String {
        switch self {
        case .english: "English"
        case .french: "Français"
        case .italian: "Italiano"
        case .german: "Deutsch"
        case .spanish: "Español"
        }
    }

    /// English name used in system settings and diagnostics.
    public var englishName: String {
        switch self {
        case .english: "English"
        case .french: "French"
        case .italian: "Italian"
        case .german: "German"
        case .spanish: "Spanish"
        }
    }

    /// Default regional dialect when the learner hasn't explicitly chosen a variant.
    public var defaultDialect: EFIGSDialect {
        switch self {
        case .english: .enUS
        case .french: .frFR
        case .italian: .itIT
        case .german: .deDE
        case .spanish: .esES
        }
    }

    /// Supported dialects for this language.
    public var dialects: [EFIGSDialect] {
        EFIGSDialect.allCases.filter { $0.language == self }
    }

    /// Whether nouns carry grammatical gender that requires article/adjective agreement.
    public var hasGrammaticalGender: Bool {
        switch self {
        case .english: false
        case .french, .italian, .german, .spanish: true
        }
    }

    /// Whether the language has a productive morphological case system (nominative/accusative/dative/genitive).
    public var hasCaseSystem: Bool {
        self == .german
    }

    /// Whether mandatory liaison rules alter surface IPA across word boundaries.
    public var supportsLiaison: Bool {
        self == .french
    }

    /// Whether consonant gemination is phonemically contrastive (e.g., *pala* vs. *palla*).
    public var hasGeminateContrasts: Bool {
        self == .italian
    }

    /// Whether vowel duration is phonemically contrastive (e.g., *Staat* vs. *Stadt*).
    public var hasVowelLengthContrasts: Bool {
        self == .german
    }
}

/// Supported regional dialects mapped to iOS 26 `SpeechAnalyzer` / `AssetInventory` locales.
public enum EFIGSDialect: String, CaseIterable, Codable, Hashable, Sendable, Identifiable {
    case frFR = "fr-FR"
    case frCA = "fr-CA"
    case itIT = "it-IT"
    case esES = "es-ES"
    case esMX = "es-MX"
    case deDE = "de-DE"
    case deAT = "de-AT"
    case enUS = "en-US"
    case enGB = "en-GB"

    public var id: String { rawValue }

    public var language: EFIGSLanguage {
        switch self {
        case .frFR, .frCA: .french
        case .itIT: .italian
        case .esES, .esMX: .spanish
        case .deDE, .deAT: .german
        case .enUS, .enGB: .english
        }
    }

    public var locale: Locale {
        Locale(identifier: rawValue)
    }

    public var displayName: String {
        switch self {
        case .frFR: "Français (France)"
        case .frCA: "Français (Canada)"
        case .itIT: "Italiano (Italia)"
        case .esES: "Español (España)"
        case .esMX: "Español (México)"
        case .deDE: "Deutsch (Deutschland)"
        case .deAT: "Deutsch (Österreich)"
        case .enUS: "English (US)"
        case .enGB: "English (UK)"
        }
    }

    /// Phonological features active for acoustic scoring and G2P rules in this dialect.
    public var phonologicalProfile: DialectPhonologyProfile {
        switch self {
        case .frFR:
            DialectPhonologyProfile(hasLiaison: true, usesSeseo: false, isRhotic: true, hasFinalObstruentDevoicing: false, hasGeminateContrast: false, hasVowelLengthContrast: false)
        case .frCA:
            DialectPhonologyProfile(hasLiaison: true, usesSeseo: false, isRhotic: true, hasFinalObstruentDevoicing: false, hasGeminateContrast: false, hasVowelLengthContrast: true)
        case .itIT:
            DialectPhonologyProfile(hasLiaison: false, usesSeseo: false, isRhotic: true, hasFinalObstruentDevoicing: false, hasGeminateContrast: true, hasVowelLengthContrast: false)
        case .esES:
            DialectPhonologyProfile(hasLiaison: false, usesSeseo: false, isRhotic: true, hasFinalObstruentDevoicing: false, hasGeminateContrast: false, hasVowelLengthContrast: false)
        case .esMX:
            DialectPhonologyProfile(hasLiaison: false, usesSeseo: true, isRhotic: true, hasFinalObstruentDevoicing: false, hasGeminateContrast: false, hasVowelLengthContrast: false)
        case .deDE, .deAT:
            DialectPhonologyProfile(hasLiaison: false, usesSeseo: false, isRhotic: false, hasFinalObstruentDevoicing: true, hasGeminateContrast: false, hasVowelLengthContrast: true)
        case .enUS:
            DialectPhonologyProfile(hasLiaison: false, usesSeseo: false, isRhotic: true, hasFinalObstruentDevoicing: false, hasGeminateContrast: false, hasVowelLengthContrast: false)
        case .enGB:
            DialectPhonologyProfile(hasLiaison: false, usesSeseo: false, isRhotic: false, hasFinalObstruentDevoicing: false, hasGeminateContrast: false, hasVowelLengthContrast: false)
        }
    }
}

public struct DialectPhonologyProfile: Codable, Hashable, Sendable {
    public let hasLiaison: Bool
    public let usesSeseo: Bool
    public let isRhotic: Bool
    public let hasFinalObstruentDevoicing: Bool
    public let hasGeminateContrast: Bool
    public let hasVowelLengthContrast: Bool

    public init(
        hasLiaison: Bool,
        usesSeseo: Bool,
        isRhotic: Bool,
        hasFinalObstruentDevoicing: Bool,
        hasGeminateContrast: Bool,
        hasVowelLengthContrast: Bool
    ) {
        self.hasLiaison = hasLiaison
        self.usesSeseo = usesSeseo
        self.isRhotic = isRhotic
        self.hasFinalObstruentDevoicing = hasFinalObstruentDevoicing
        self.hasGeminateContrast = hasGeminateContrast
        self.hasVowelLengthContrast = hasVowelLengthContrast
    }
}

/// CEFR proficiency bands covered by the v1 local EFIGS kernels.
public enum CEFRLevel: String, CaseIterable, Codable, Hashable, Comparable, Sendable {
    case a1 = "A1"
    case a2 = "A2"
    case b1 = "B1"
    case b2 = "B2"

    private var rank: Int {
        switch self {
        case .a1: 1
        case .a2: 2
        case .b1: 3
        case .b2: 4
        }
    }

    public static func < (lhs: CEFRLevel, rhs: CEFRLevel) -> Bool {
        lhs.rank < rhs.rank
    }
}

// MARK: - Grammar & Contrast Features

/// Grammatical gender categories across FR, IT, ES, and DE.
public enum GrammaticalGender: String, CaseIterable, Codable, Hashable, Sendable {
    case masculine
    case feminine
    case neuter

    /// Canonical German definite article in the nominative singular (used for optional micro-cues).
    public var germanNominativeArticle: String {
        switch self {
        case .masculine: "der"
        case .feminine: "die"
        case .neuter: "das"
        }
    }

    /// Short badge label for optional micro-cues.
    public var shortCode: String {
        switch self {
        case .masculine: "M"
        case .feminine: "F"
        case .neuter: "N"
        }
    }
}

/// Grammatical number for nominal and verbal agreement.
public enum GrammaticalNumber: String, CaseIterable, Codable, Hashable, Sendable {
    case singular
    case plural
}

/// Morphological cases for German (especially critical for two-way *Wechselpräpositionen*).
public enum GermanCase: String, CaseIterable, Codable, Hashable, Sendable {
    case nominative
    case accusative
    case dative
    case genitive

    public var shortLabel: String {
        switch self {
        case .nominative: "NOM"
        case .accusative: "AKK"
        case .dative: "DAT"
        case .genitive: "GEN"
        }
    }
}

/// Semantic/grammatical axis contrasted across cards in a 2×2 minimal-pair immersion grid.
public enum ContrastAxis: String, CaseIterable, Codable, Hashable, Sendable {
    case gender = "gender"
    case number = "number"
    case caseMotion = "case_motion"
    case verbTense = "verb_tense"
    case preposition = "preposition"
    case negation = "negation"
    case phoneme = "phoneme"
    case register = "register"

    /// Tool-facing concise description used when prompting `FoundationModels`.
    public var promptDescription: String {
        switch self {
        case .gender: "grammatical gender agreement (articles and adjectives)"
        case .number: "singular vs. plural noun and verb agreement"
        case .caseMotion: "German accusative motion vs. dative static location"
        case .verbTense: "verb tense or aspect contrast (present, past, future)"
        case .preposition: "spatial or temporal preposition contrast"
        case .negation: "affirmative vs. negative sentence polarity"
        case .phoneme: "minimal-pair acoustic contrast (e.g. geminate, vowel length, nasal)"
        case .register: "formal vs. informal address register"
        }
    }
}

// MARK: - Phonemic & Verified Sentence Representation

/// Expected duration class for acoustic alignment checks (Italian geminates, German vowel length).
public enum PhonemeDurationClass: String, Codable, Hashable, Sendable {
    case normal
    case shortVowel
    case longVowel
    case geminateConsonant
}

/// Lexical stress level attached to vowel/syllable nucleus tokens.
public enum SyllableStress: String, Codable, Hashable, Sendable {
    case unstressed
    case secondary
    case primary
}

/// A single canonical IPA segment used by both `LinguisticVerifier` and `EFIGSPhonemeScorer`.
public struct IPAPhonemeToken: Codable, Hashable, Sendable, Identifiable {
    public let id: String
    /// Canonical IPA symbol present in the 72-phoneme EFIGS CTC vocabulary (e.g. "y", "ʁ", "θ", "ʎ").
    public let symbol: String
    /// Index of the surface word this phoneme belongs to.
    public let wordIndex: Int
    /// Syllable index within the utterance for `vDSP` stress envelope comparisons.
    public let syllableIndex: Int
    public let durationClass: PhonemeDurationClass
    public let stress: SyllableStress
    /// True when this phoneme is realized due to French mandatory liaison (e.g. /z/ in *les amis*).
    public let isLiaisonSegment: Bool
    /// True when German *Auslautverhärtung* devoices an underlying voiced obstruent (e.g. *Rad* -> /t/).
    public let isFinalDevoiced: Bool

    public init(
        id: String = UUID().uuidString,
        symbol: String,
        wordIndex: Int,
        syllableIndex: Int = 0,
        durationClass: PhonemeDurationClass = .normal,
        stress: SyllableStress = .unstressed,
        isLiaisonSegment: Bool = false,
        isFinalDevoiced: Bool = false
    ) {
        self.id = id
        self.symbol = symbol
        self.wordIndex = wordIndex
        self.syllableIndex = syllableIndex
        self.durationClass = durationClass
        self.stress = stress
        self.isLiaisonSegment = isLiaisonSegment
        self.isFinalDevoiced = isFinalDevoiced
    }
}

/// A linguistically verified target-language utterance bound to canonical lemmas and IPA.
public struct VerifiedSentence: Identifiable, Codable, Hashable, Sendable {
    public let id: String
    public let language: EFIGSLanguage
    public let dialect: EFIGSDialect
    public let text: String
    public let cefrLevel: CEFRLevel
    /// Lemmatized content and function words verified against the local SQLite lexicon.
    public let lemmas: [String]
    /// Canonical ordered IPA tokens for CTC forced alignment and TruAccent scoring.
    public let ipaTokens: [IPAPhonemeToken]
    /// Human-readable broad IPA string (e.g. "/le.z‿a.mi/").
    public let ipaTranscription: String
    /// Grammar/contrast axes exemplified by this utterance.
    public let contrastAxes: [ContrastAxis]
    /// Optional primary grammatical gender (for German micro-cues on noun-focused cards).
    public let primaryGender: GrammaticalGender?
    /// Optional German case tag (for *Wechselpräpositionen* drills).
    public let germanCase: GermanCase?
    /// Hidden by default in zero-translation mode; revealed only during Long-Press Emergency Peek.
    public let emergencyGloss: String?

    public init(
        id: String,
        language: EFIGSLanguage,
        dialect: EFIGSDialect,
        text: String,
        cefrLevel: CEFRLevel,
        lemmas: [String],
        ipaTokens: [IPAPhonemeToken],
        ipaTranscription: String,
        contrastAxes: [ContrastAxis] = [],
        primaryGender: GrammaticalGender? = nil,
        germanCase: GermanCase? = nil,
        emergencyGloss: String? = nil
    ) {
        self.id = id
        self.language = language
        self.dialect = dialect
        self.text = text
        self.cefrLevel = cefrLevel
        self.lemmas = lemmas
        self.ipaTokens = ipaTokens
        self.ipaTranscription = ipaTranscription
        self.contrastAxes = contrastAxes
        self.primaryGender = primaryGender
        self.germanCase = germanCase
        self.emergencyGloss = emergencyGloss
    }
}
