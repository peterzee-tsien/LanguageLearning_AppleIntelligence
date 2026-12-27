import Foundation
import VerbaCore

/// Unified catalog providing difficulty-tiered (A1–B2) modules across all three Verba sections
/// (Immersion, Phonemes, Roleplay) for all 5 EFIGS languages and their regional dialects.
enum CurriculumCatalog {
    static func immersionModules(for language: EFIGSLanguage, dialect: EFIGSDialect) -> [ImmersionModule] {
        switch language {
        case .french: FrenchCurriculum.immersionModules(dialect: dialect)
        case .german: GermanCurriculum.immersionModules(dialect: dialect)
        case .italian: ItalianCurriculum.immersionModules(dialect: dialect)
        case .spanish: SpanishCurriculum.immersionModules(dialect: dialect)
        case .english: EnglishCurriculum.immersionModules(dialect: dialect)
        }
    }

    static func phonemeModules(for language: EFIGSLanguage, dialect: EFIGSDialect) -> [PhonemeModule] {
        switch language {
        case .french: FrenchCurriculum.phonemeModules(dialect: dialect)
        case .german: GermanCurriculum.phonemeModules(dialect: dialect)
        case .italian: ItalianCurriculum.phonemeModules(dialect: dialect)
        case .spanish: SpanishCurriculum.phonemeModules(dialect: dialect)
        case .english: EnglishCurriculum.phonemeModules(dialect: dialect)
        }
    }

    static func roleplayModules(for language: EFIGSLanguage, dialect: EFIGSDialect) -> [RoleplayModule] {
        switch language {
        case .french: FrenchCurriculum.roleplayModules(dialect: dialect)
        case .german: GermanCurriculum.roleplayModules(dialect: dialect)
        case .italian: ItalianCurriculum.roleplayModules(dialect: dialect)
        case .spanish: SpanishCurriculum.roleplayModules(dialect: dialect)
        case .english: EnglishCurriculum.roleplayModules(dialect: dialect)
        }
    }
}
