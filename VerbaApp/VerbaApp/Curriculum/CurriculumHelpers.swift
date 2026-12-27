import Foundation
import VerbaCore
import VerbaCurriculum

/// Compact factory helpers used across EFIGS curriculum builders to construct verified sentences,
/// IPA token streams, and 2x2 minimal-pair grids without boilerplate.
enum CurriculumBuilder {
    static func ipaTokens(
        _ symbols: [(symbol: String, word: Int, syl: Int, dur: PhonemeDurationClass, stress: SyllableStress, liaison: Bool, devoiced: Bool)]
    ) -> [IPAPhonemeToken] {
        symbols.enumerated().map { idx, item in
            IPAPhonemeToken(
                id: "tok_\(idx)_\(item.symbol)",
                symbol: item.symbol,
                wordIndex: item.word,
                syllableIndex: item.syl,
                durationClass: item.dur,
                stress: item.stress,
                isLiaisonSegment: item.liaison,
                isFinalDevoiced: item.devoiced
            )
        }
    }

    /// Parses a space-separated broad IPA string into `IPAPhonemeToken`s while tagging
    /// long vowels (`ː`), Italian geminates (`lː/tː/sː/nː/pː/kː`), stress (`ˈ`), and liaisons (`‿`).
    static func parseIPA(
        _ ipa: String,
        language: EFIGSLanguage
    ) -> [IPAPhonemeToken] {
        let cleaned = ipa
            .trimmingCharacters(in: CharacterSet(charactersIn: "/[] "))
            .replacingOccurrences(of: "  ", with: " ")
        let words = cleaned.split(separator: " ")
        var tokens: [IPAPhonemeToken] = []
        var syllableIndex = 0
        var counter = 0

        for (wIdx, wordSub) in words.enumerated() {
            let word = String(wordSub)
            var symbols: [String] = []
            for ch in word {
                if (ch == "ː" || ch == "\u{0303}" || ch == "\u{032F}"), let last = symbols.popLast() {
                    symbols.append(last + String(ch))
                } else {
                    symbols.append(String(ch))
                }
            }

            var nextStress: SyllableStress = .unstressed
            var nextIsLiaison = false

            for (sIdx, sym) in symbols.enumerated() {
                if sym == "ˈ" {
                    nextStress = .primary
                    continue
                }
                if sym == "ˌ" {
                    nextStress = .secondary
                    continue
                }
                if sym == "." {
                    syllableIndex += 1
                    continue
                }
                if sym == "‿" {
                    nextIsLiaison = true
                    continue
                }

                let isGeminate = language == .italian && ["lː", "tː", "sː", "pː", "kː", "nː"].contains(sym)
                let dur: PhonemeDurationClass
                if isGeminate {
                    dur = .geminateConsonant
                } else if sym.hasSuffix("ː") {
                    dur = .longVowel
                } else if language == .german && ["ɪ", "ʏ", "ɛ", "ɔ", "ʊ", "a"].contains(sym) {
                    dur = .shortVowel
                } else {
                    dur = .normal
                }

                let isDevoiced = language == .german && sIdx == symbols.count - 1 && ["t", "p", "k"].contains(sym)
                tokens.append(
                    IPAPhonemeToken(
                        id: "p_\(counter)_\(sym)",
                        symbol: sym,
                        wordIndex: wIdx,
                        syllableIndex: syllableIndex,
                        durationClass: dur,
                        stress: nextStress,
                        isLiaisonSegment: nextIsLiaison,
                        isFinalDevoiced: isDevoiced
                    )
                )
                counter += 1
                nextStress = .unstressed
                nextIsLiaison = false
            }
            syllableIndex += 1
        }
        return tokens
    }

    static func sentence(
        id: String,
        language: EFIGSLanguage,
        dialect: EFIGSDialect? = nil,
        text: String,
        cefr: CEFRLevel,
        ipa: String,
        lemmas: [String],
        axes: [ContrastAxis] = [],
        gender: GrammaticalGender? = nil,
        germanCase: GermanCase? = nil,
        gloss: String
    ) -> VerifiedSentence {
        VerifiedSentence(
            id: id,
            language: language,
            dialect: dialect ?? language.defaultDialect,
            text: text,
            cefrLevel: cefr,
            lemmas: lemmas,
            ipaTokens: parseIPA(ipa, language: language),
            ipaTranscription: ipa,
            contrastAxes: axes,
            primaryGender: gender,
            germanCase: germanCase,
            emergencyGloss: gloss
        )
    }

    static func slot(
        sceneID: String,
        conceptKey: String,
        contrastValue: String,
        sentence: VerifiedSentence,
        axis: ContrastAxis,
        colors: [String] = []
    ) -> MinimalPairSlot {
        MinimalPairSlot(
            scene: SceneAsset(
                id: sceneID,
                conceptKey: conceptKey,
                avifResourcePath: "scenes/\(sceneID).avif",
                captionsByLanguage: [sentence.language: sentence.text],
                contrastTags: [axis: contrastValue],
                dominantColors: colors
            ),
            sentence: sentence,
            contrastValue: contrastValue
        )
    }

    static func grid(
        id: String,
        language: EFIGSLanguage,
        dialect: EFIGSDialect? = nil,
        axis: ContrastAxis,
        cefr: CEFRLevel,
        targetIndex: Int = 0,
        hint: String,
        slots: [MinimalPairSlot]
    ) -> MinimalPairGrid {
        MinimalPairGrid(
            id: id,
            language: language,
            dialect: dialect ?? language.defaultDialect,
            contrastAxis: axis,
            cefrLevel: cefr,
            slots: slots,
            targetSlotIndex: targetIndex,
            targetLanguageHint: hint
        )
    }
}
