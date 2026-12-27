import Foundation
import VerbaCore

// MARK: - Difficulty Criteria for AFM Pronunciation Generation

/// Pedagogical and acoustic constraints mapped to each CEFR difficulty level (A1 -> B2),
/// injected directly into Apple Foundation Models (`SystemLanguageModel.default`) prompts.
public struct PronunciationDifficultyProfile: Sendable, Equatable {
    public let cefrLevel: CEFRLevel
    public let wordRange: ClosedRange<Int>
    public let targetSoundHits: ClosedRange<Int>
    public let vocabularyRule: String
    public let syntaxRule: String
    public let prosodyRule: String
    public let samplingTemperature: Double
    public let topicPool: [String]
    public let sentenceForms: [String]

    public static func profile(for level: CEFRLevel) -> PronunciationDifficultyProfile {
        switch level {
        case .a1:
            return PronunciationDifficultyProfile(
                cefrLevel: .a1,
                wordRange: 4...6,
                targetSoundHits: 1...2,
                vocabularyRule: "Use only high-frequency concrete A1 words (food, drinks, family, colors, numbers, everyday objects).",
                syntaxRule: "One short present-tense simple clause; no subordinate clauses or rare idioms.",
                prosodyRule: "Clear, unhurried word boundaries ideal for isolated phoneme clarity.",
                samplingTemperature: 0.85,
                topicPool: [
                    "morning coffee", "fruit basket", "sunny park bench", "kitchen table",
                    "neighborhood bakery", "red apple snack", "glass of cold water", "friendly cat",
                    "small bookstore", "city bus stop", "blue bicycle", "fresh bread"
                ],
                sentenceForms: ["simple statement", "friendly yes/no question", "short observation"]
            )
        case .a2:
            return PronunciationDifficultyProfile(
                cefrLevel: .a2,
                wordRange: 6...9,
                targetSoundHits: 2...3,
                vocabularyRule: "Everyday A2 vocabulary covering shopping, cafés, travel, directions, colors, and weather.",
                syntaxRule: "Include adjective agreement, negation, or a spatial preposition (in, on, under, into).",
                prosodyRule: "Natural everyday phrasing with 2–3 clear occurrences of the target sound or minimal-pair contrast.",
                samplingTemperature: 0.92,
                topicPool: [
                    "open-air fruit market", "ordering at a café", "walking into a quiet park",
                    "rainy afternoon walk", "choosing a white cup", "local library desk",
                    "weekend train trip", "cooking soup at home", "corner flower shop",
                    "bakery morning rush", "buying fresh bread", "visiting a friend"
                ],
                sentenceForms: ["everyday statement", "polite café request", "simple comparison", "question with location"]
            )
        case .b1:
            return PronunciationDifficultyProfile(
                cefrLevel: .b1,
                wordRange: 9...13,
                targetSoundHits: 3...4,
                vocabularyRule: "Intermediate B1 vocabulary covering travel disruptions, work schedules, habits, and experiences.",
                syntaxRule: "Use past or future tense, or a subordinate clause (because / when / that) with smooth word linking.",
                prosodyRule: "Include connected-speech transitions (liaison, stress shifts, consonant clusters, or vowel length).",
                samplingTemperature: 0.96,
                topicPool: [
                    "rebooking a missed train", "explaining a rainy detour", "planning a weekend hike",
                    "describing a memorable trip", "calling a pharmacy", "recommending a quiet bistro",
                    "preparing a morning presentation", "returning a borrowed book", "catching a coastal ferry",
                    "discussing neighborhood architecture", "changing a hotel check-in", "meeting at the museum"
                ],
                sentenceForms: ["past narrative", "cause-and-effect sentence", "polite travel inquiry", "future plan"]
            )
        case .b2:
            return PronunciationDifficultyProfile(
                cefrLevel: .b2,
                wordRange: 12...17,
                targetSoundHits: 3...5,
                vocabularyRule: "Upper-intermediate B2 vocabulary covering diplomacy, cinema/literature critique, workplace negotiation, and nuance.",
                syntaxRule: "Use a complex structure (subjunctive, polite conditional, concession 'although', or counterfactual).",
                prosodyRule: "Natural rapid conversational cadence with challenging minimal-pair contrasts and phrase-level stress.",
                samplingTemperature: 1.00,
                topicPool: [
                    "diplomatically rescheduling a review", "debating an independent film ending",
                    "resolving a restaurant billing mistake", "reviewing a contemporary novel",
                    "negotiating a project deadline", "comparing urban transit policies",
                    "reflecting on an art exhibition", "giving tactful peer feedback",
                    "discussing sustainable café sourcing", "weighing two travel itineraries",
                    "hosting an international colleague", "analyzing a theater performance"
                ],
                sentenceForms: ["diplomatic conditional request", "concessive contrast ('although...')", "nuanced opinion", "counterfactual reflection"]
            )
        }
    }
}

// MARK: - Generation Request & Outcome Types

public struct PronunciationGenerationRequest: Sendable, Equatable {
    public let language: EFIGSLanguage
    public let dialect: EFIGSDialect
    public let cefrLevel: CEFRLevel
    /// Human-readable phoneme focus, e.g. "/y/ vs /u/", "German /ç/ vs /x/", or "Random EFIGS contrast".
    public let targetPhonemeFocus: String
    /// Optional minimal-pair anchor, e.g. "tu /ty/ · tout /tu/".
    public let contrastPairHint: String?
    /// Optional explicit topic; if `nil`, a fresh topic is randomly drawn from the difficulty profile.
    public let topicOverride: String?
    /// Recently generated sentences in the current session to prevent repetition.
    public let recentSentences: [String]

    public init(
        language: EFIGSLanguage,
        dialect: EFIGSDialect,
        cefrLevel: CEFRLevel,
        targetPhonemeFocus: String,
        contrastPairHint: String? = nil,
        topicOverride: String? = nil,
        recentSentences: [String] = []
    ) {
        self.language = language
        self.dialect = dialect
        self.cefrLevel = cefrLevel
        self.targetPhonemeFocus = targetPhonemeFocus
        self.contrastPairHint = contrastPairHint
        self.topicOverride = topicOverride
        self.recentSentences = recentSentences
    }
}

public enum PronunciationGenerationSource: Sendable, Equatable {
    case appleFoundationModels
    case proceduralFallback(reason: String)

    public var isOnDeviceAI: Bool {
        if case .appleFoundationModels = self { return true }
        return false
    }
}

public struct GeneratedPronunciationOutcome: Sendable, Equatable {
    public let sentence: VerifiedSentence
    public let focusCue: String
    public let targetWords: [String]
    public let topicUsed: String
    public let source: PronunciationGenerationSource
    public let generationTimeMs: Double

    public init(
        sentence: VerifiedSentence,
        focusCue: String,
        targetWords: [String],
        topicUsed: String,
        source: PronunciationGenerationSource,
        generationTimeMs: Double
    ) {
        self.sentence = sentence
        self.focusCue = focusCue
        self.targetWords = targetWords
        self.topicUsed = topicUsed
        self.source = source
        self.generationTimeMs = generationTimeMs
    }
}

// MARK: - IPA Tokenizer & Procedural Fallback Combiner

public enum PronunciationIPAParser {
    /// Converts a broad IPA string (such as AFM's `ipaTranscription`) into `[IPAPhonemeToken]`
    /// compatible with `EFIGSPhonemeScorer`'s 72-phoneme CTC inventory and `vDSP` analyzers.
    public static func tokenize(ipa: String, language: EFIGSLanguage) -> [IPAPhonemeToken] {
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
                if sym == "(" || sym == ")" || sym == "," || sym == "?" || sym == "!" {
                    continue
                }

                let isGeminate = language == .italian && ["lː", "tː", "sː", "pː", "kː", "nː"].contains(sym)
                let durationClass: PhonemeDurationClass
                if isGeminate {
                    durationClass = .geminateConsonant
                } else if sym.hasSuffix("ː") {
                    durationClass = .longVowel
                } else if language == .german && ["ɪ", "ʏ", "ɛ", "ɔ", "ʊ", "a"].contains(sym) {
                    durationClass = .shortVowel
                } else {
                    durationClass = .normal
                }

                let isDevoiced = language == .german && sIdx == symbols.count - 1 && ["t", "p", "k"].contains(sym)
                tokens.append(
                    IPAPhonemeToken(
                        id: "ai_\(counter)_\(sym)",
                        symbol: sym,
                        wordIndex: wIdx,
                        syllableIndex: syllableIndex,
                        durationClass: durationClass,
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
}

/// Deterministic randomized fallback bank used on Simulator or when Apple Intelligence is unavailable,
/// ensuring endless non-repeating practice across all 5 EFIGS languages and CEFR A1–B2 tiers.
enum ProceduralPronunciationFallback {
    struct Entry {
        let text: String
        let ipa: String
        let gloss: String
        let cue: String
        let words: [String]
    }

    static func generate(for request: PronunciationGenerationRequest, topic: String) -> Entry {
        let pool = entries(for: request.language, level: request.cefrLevel, dialect: request.dialect)
        let recentSet = Set(request.recentSentences.map { $0.lowercased() })
        let unseen = pool.filter { !recentSet.contains($0.text.lowercased()) }
        return (unseen.isEmpty ? pool : unseen).randomElement() ?? pool[0]
    }

    private static func entries(for language: EFIGSLanguage, level: CEFRLevel, dialect: EFIGSDialect) -> [Entry] {
        switch (language, level) {
        case (.french, .a1):
            return [
                Entry(text: "Tu bois un jus pur.", ipa: "/ty bwa œ̃ ʒy pyʁ/", gloss: "You drink pure juice.", cue: "Round your lips tightly on /y/ in tu, jus, and pur.", words: ["Tu", "jus", "pur"]),
                Entry(text: "Un bon pain blanc.", ipa: "/œ̃ bɔ̃ pɛ̃ blɑ̃/", gloss: "A good white bread.", cue: "Resonate nasal vowels /ɔ̃, ɛ̃, ɑ̃/ without closing into /n/.", words: ["bon", "pain", "blanc"]),
                Entry(text: "La rue rouge est calme.", ipa: "/la ʁy ʁuʒ ɛ kalm/", gloss: "The red street is calm.", cue: "Keep tongue tip behind lower teeth for uvular /ʁ/.", words: ["rue", "rouge"]),
                Entry(text: "L'enfant mange une pomme.", ipa: "/l‿ɑ̃.fɑ̃ mɑ̃ʒ yn pɔm/", gloss: "The child eats an apple.", cue: "Contrast open nasal /ɑ̃/ with clean oral /ɔ/ in pomme.", words: ["enfant", "mange", "pomme"])
            ]
        case (.french, .a2):
            return [
                Entry(text: "Les amis arrivent dans un parc vert.", ipa: "/le.z‿a.mi a.ʁiv dɑ̃.z‿œ̃ paʁk vɛʁ/", gloss: "The friends arrive in a green park.", cue: "Link mandatory /z/ liaisons smoothly in les‿amis and dans‿un.", words: ["Les amis", "dans un", "vert"]),
                Entry(text: "Elle achète trois croissants chauds au marché.", ipa: "/ɛl a.ʃɛt tʁwa kʁwa.sɑ̃ ʃo o maʁ.ʃe/", gloss: "She buys three warm croissants at the market.", cue: "Keep /ʁ/ crisp after /t/ and /k/ without rolling.", words: ["trois", "croissants", "marché"]),
                Entry(text: "Nous buvons de l'eau fraîche sur la terrasse.", ipa: "/nu by.vɔ̃ də l‿o fʁɛʃ syʁ la tɛ.ʁas/", gloss: "We drink cool water on the terrace.", cue: "Front the tongue for /y/ in buvons and sur.", words: ["buvons", "sur", "fraîche"])
            ]
        case (.french, .b1):
            return [
                Entry(text: "Aujourd'hui, huit amis discutent deux heures sous la pluie.", ipa: "/o.ʒuʁ.dɥi ɥi.t‿a.mi dis.kyt dø.z‿œʁ su la plɥi/", gloss: "Today eight friends chat for two hours in the rain.", cue: "Contrast /ɥ/ (aujourd'hui, huit, pluie) with /ø/ (deux) and /œ/ (heures).", words: ["Aujourd'hui", "huit", "deux heures", "pluie"]),
                Entry(text: "Quand le train est parti, nous avons pris un café chaud.", ipa: "/kɑ̃ lə tʁɛ̃ ɛ paʁ.ti nu.z‿a.vɔ̃ pʁi œ̃ ka.fe ʃo/", gloss: "When the train left, we grabbed a hot coffee.", cue: "Connect nous‿avons with voiced /z/ while keeping nasal /ɑ̃, ɛ̃, ɔ̃/ distinct.", words: ["Quand", "train", "nous avons"])
            ]
        case (.french, .b2):
            return [
                Entry(text: "Bien que ce film soit surprenant, je doute qu'il plaise à tout le monde.", ipa: "/bjɛ̃ kə sə film swa syʁ.pʁə.nɑ̃ ʒə dut k‿il plɛz/", gloss: "Although this film is surprising, I doubt it pleases everyone.", cue: "Maintain voiced /ʒ/ in je and crisp /y/ in surprenant at conversational speed.", words: ["Bien", "surprenant", "je"]),
                Entry(text: "Auriez-vous l'amabilité de vérifier un café et un croissant sur la note ?", ipa: "/o.ʁje vu l‿a.ma.bi.li.te də ve.ʁi.fje œ̃ ka.fe e œ̃ kʁwa.sɑ̃/", gloss: "Would you kindly verify a coffee and croissant on the bill?", cue: "Keep 'et' strictly unlinked from 'un' (forbidden liaison) while preserving smooth prosody.", words: ["Auriez-vous", "et un", "croissant"])
            ]

        case (.german, .a1):
            return [
                Entry(text: "Das Kind isst das Brot.", ipa: "/das kɪnt ɪst das bʁoːt/", gloss: "The child eats the bread.", cue: "Devoice final d in Kind to crisp /t/ and sustain long /oː/ in Brot.", words: ["Kind", "Brot"]),
                Entry(text: "Ich lese ein gutes Buch.", ipa: "/ɪç ˈleːzə aɪ̯n ˈɡuːtəs buːx/", gloss: "I read a good book.", cue: "Contrast palatal ich-Laut /ç/ with back velar ach-Laut /x/ in Buch.", words: ["Ich", "Buch"]),
                Entry(text: "Das Rad steht am Wald.", ipa: "/das ʁaːt ʃteːt am valt/", gloss: "The bike stands by the forest.", cue: "Hold long /aː/ in Rad and devoice final d in Rad and Wald.", words: ["Rad", "Wald"])
            ]
        case (.german, .a2):
            return [
                Entry(text: "Sie geht durch die grüne Tür in den Park.", ipa: "/ziː ɡeːt dʊʁç diː ˈɡʁyːnə tyːɐ̯ ɪn deːn paʁk/", gloss: "She walks through the green door into the park.", cue: "Hold tense rounded /yː/ in grüne and Tür with clean /ç/ in durch.", words: ["durch", "grüne", "Tür"]),
                Entry(text: "Die alte Stadt liegt mitten im großen Staat.", ipa: "/diː ˈaltə ʃtat liːkt ˈmɪtən ɪm ˈɡʁoːsən ʃtaːt/", gloss: "The old city lies in the middle of the large state.", cue: "Contrast clipped short /a/ in Stadt against sustained /aː/ in Staat.", words: ["Stadt", "Staat", "liegt"])
            ]
        case (.german, .b1):
            return [
                Entry(text: "Am Abend kaufen wir frische Äpfel am zentralen Platz ein.", ipa: "/ʔam ˈʔaːbənt ˈkaʊ̯fən viːɐ̯ ˈfʁɪʃə ˈʔɛpfəl ʔam tsɛnˈtʁaːlən plats ʔaɪ̯n/", gloss: "In the evening we buy fresh apples at the central square.", cue: "Insert clean glottal onsets /ʔ/ on vowel-initial words and crisp /pf, ts/ affricates.", words: ["Abend", "Äpfel", "Platz", "ein"]),
                Entry(text: "Wir bleiben im Café, weil der Zug heute später abfährt.", ipa: "/viːɐ̯ ˈblaɪ̯bən ɪm ˈkafe vaɪ̯l deːɐ̯ tsuːk ˈhɔʏ̯tə ˈʃpɛːtɐ ˈapfɛːɐ̯t/", gloss: "We stay in the café because the train departs later today.", cue: "Soften final -er in später to /ɐ/ and anchor stress on the separable prefix ab-.", words: ["Zug", "später", "abfährt"])
            ]
        case (.german, .b2):
            return [
                Entry(text: "Könnten wir trotz des Regens den Termin am Hauptbahnhof verschieben?", ipa: "/ˈkœntən viːɐ̯ tʁɔts dɛs ˈʁeːɡəns deːn tɛʁˈmiːn ʔam ˈhaʊ̯ptˌbaːnhoːf fɛɐ̯ˈʃiːbən/", gloss: "Could we move the appointment at the main station despite the rain?", cue: "Place primary compound stress on ˈHaupt- and soften fɛɐ̯- vocalization cleanly.", words: ["Könnten", "Hauptbahnhof", "verschieben"]),
                Entry(text: "Ich hätte eine höfliche Frage, obwohl der Bericht schon geprüft wird.", ipa: "/ɪç ˈhɛtə ˈaɪ̯nə ˈhøːflɪçə ˈfʁaːɡə ʔɔpˈvoːl deːɐ̯ bəˈʁɪçt ʃoːn ɡəˈpʁyːft vɪʁt/", gloss: "I would have a polite question even though the report is already being reviewed.", cue: "Keep /ç/ sharp in ich, höfliche, and Bericht alongside tense /øː/ and /yː/.", words: ["höfliche", "Bericht", "geprüft"])
            ]

        case (.italian, .a1):
            return [
                Entry(text: "La palla rossa è bella.", ipa: "/la ˈpalːa ˈrosːa ɛ ˈbɛlːa/", gloss: "The red ball is beautiful.", cue: "Hold double l and double s clearly longer than single consonants.", words: ["palla", "rossa", "bella"]),
                Entry(text: "La donna beve l'acqua fresca.", ipa: "/la ˈdɔnːa ˈbe.ve l‿ˈakːwa ˈfres.ka/", gloss: "The woman drinks fresh water.", cue: "Sustain geminate /nː/ in donna and /kː/ in acqua while keeping final vowels pure.", words: ["donna", "acqua"]),
                Entry(text: "Il gatto dorme sotto il tavolo.", ipa: "/il ˈɡatːo ˈdɔr.me ˈsotːo il ˈta.vo.lo/", gloss: "The cat sleeps under the table.", cue: "Pause briefly on the closed /tː/ hold in gatto and sotto.", words: ["gatto", "sotto"])
            ]
        case (.italian, .a2):
            return [
                Entry(text: "Gli amici prendono un caffè nella tazza bianca.", ipa: "/ʎi aˈmi.tʃi ˈprɛn.do.no uŋ kafˈfɛ ˈnelːa ˈtatːsa ˈbjan.ka/", gloss: "The friends have a coffee in the white cup.", cue: "Flatten the middle of your tongue for /ʎ/ in gli and hold /tːs/ in tazza.", words: ["Gli", "caffè", "tazza"]),
                Entry(text: "Ogni mattina compro il biglietto vicino alla piazza.", ipa: "/ˈoɲːi matˈti.na ˈkom.pro il biʎˈʎetːo viˈtʃi.no ˈalːa ˈpjatːsa/", gloss: "Every morning I buy the ticket near the square.", cue: "Contrast palatal /ɲː/ (ogni) and /ʎː/ (biglietto) with crisp geminate holds.", words: ["Ogni", "biglietto", "piazza"])
            ]
        case (.italian, .b1):
            return [
                Entry(text: "Vorrei arrivare a Roma presto, perché il treno rosso corre rapido.", ipa: "/vorˈrɛj ar.riˈva.re a ˈro.ma ˈprɛs.to perˈke il ˈtrɛ.no ˈrosːo ˈkorːe ˈra.pi.do/", gloss: "I would like to arrive in Rome early because the red train runs fast.", cue: "Roll double r in vorrei, arrivare, and corre with anterior tongue-tip pulses.", words: ["Vorrei", "arrivare", "rosso", "corre"]),
                Entry(text: "Ci vediamo in piazza dopo cena per un gelato al cioccolato.", ipa: "/tʃi veˈdja.mo im ˈpjatːsa ˈdo.po ˈtʃe.na per un dʒeˈla.to al tʃokːoˈla.to/", gloss: "We'll meet in the square after dinner for chocolate gelato.", cue: "Keep soft c/g palatal (/tʃ, dʒ/) and sustain double /kː/ in cioccolato.", words: ["piazza", "cena", "cioccolato"])
            ]
        case (.italian, .b2):
            return [
                Entry(text: "Benché il piatto sia ottimo, mi scusi ma è davvero tiepido.", ipa: "/beŋˈke il ˈpjatːo ˈsi.a ˈɔtːi.mo mi ˈsku.zi ma ɛ dːavˈve.ro ˈtjɛ.pi.do/", gloss: "Although the dish is excellent, excuse me, it is really lukewarm.", cue: "Apply raddoppiamento after 'è' and keep antepenultimate stress crisp in ˈɔtːimo and ˈtjɛpido.", words: ["piatto", "ottimo", "è davvero"]),
                Entry(text: "Un attimo, controlliamo subito il tavolo e la musica classica.", ipa: "/un ˈatːi.mo kon.trolˈlja.mo ˈsu.bi.to il ˈta.vo.lo e la ˈmu.zi.ka ˈklasːi.ka/", gloss: "One moment, let's immediately check the table and classical music.", cue: "Hit antepenultimate stress peaks accurately on ˈattimo, ˈsubito, ˈtavolo, and ˈclassica.", words: ["attimo", "subito", "tavolo", "classica"])
            ]

        case (.spanish, .a1):
            return [
                Entry(text: "El perro rojo corre rápido.", ipa: "/el ˈpe.ro ˈro.xo ˈko.re ˈra.pi.ðo/", gloss: "The red dog runs fast.", cue: "Sustain a vibrant multi-tap trill /r/ on perro, rojo, corre, and rápido.", words: ["perro", "rojo", "corre", "rápido"]),
                Entry(text: "Pero la taza blanca está aquí.", ipa: dialect == .esMX ? "/ˈpe.ɾo la ˈta.sa ˈblaŋ.ka esˈta aˈki/" : "/ˈpe.ɾo la ˈta.θa ˈblaŋ.ka esˈta aˈki/", gloss: "But the white cup is here.", cue: "Use a single crisp flap /ɾ/ in pero and keep all five vowels pure.", words: ["Pero", "taza", "está"])
            ]
        case (.spanish, .a2):
            return [
                Entry(text: "La mujer elige cinco manzanas rojas en la plaza.", ipa: dialect == .esMX ? "/la muˈxeɾ eˈli.xe ˈsiŋ.ko manˈsa.nas ˈro.xas en la ˈpla.sa/" : "/la muˈxeɾ eˈli.xe ˈθiŋ.ko manˈθa.nas ˈro.xas en la ˈpla.θa/", gloss: "The woman picks five red apples in the square.", cue: "Produce crisp velar /x/ in mujer, elige, rojas and consistent dialect s/z.", words: ["mujer", "manzanas", "rojas", "plaza"]),
                Entry(text: "El gato descansa debajo de la mesa mientras bebo agua.", ipa: "/el ˈɡa.to desˈkan.sa deˈba.xo de la ˈme.sa ˈmjen.tɾas ˈbe.bo ˈa.ɣwa/", gloss: "The cat rests under the table while I drink water.", cue: "Soften intervocalic d, b, g smoothly in debajo, bebo, and agua.", words: ["debajo", "bebo", "agua"])
            ]
        case (.spanish, .b1):
            return [
                Entry(text: "Ayer perdí el tren por la lluvia y pagué otro billete.", ipa: "/aˈʝeɾ peɾˈði el tɾen poɾ la ˈʎu.bja i paˈɣe ˈo.tɾo biˈʎe.te/", gloss: "Yesterday I missed the train due to rain and paid for another ticket.", cue: "Hit sharp final-syllable stress peaks on perdí and pagué.", words: ["perdí", "lluvia", "pagué"]),
                Entry(text: "Cada sábado caminaba por el parque para tomar un café solo.", ipa: "/ˈka.ða ˈsa.ba.ðo ka.miˈna.ba poɾ el ˈpaɾ.ke ˈpa.ɾa toˈmaɾ uŋ kaˈfe ˈso.lo/", gloss: "Every Saturday I walked through the park to have a black coffee.", cue: "Keep intervocalic /ð/ gentle in cada sábado and single tap /ɾ/ in por/para.", words: ["sábado", "parque", "café"])
            ]
        case (.spanish, .b2):
            return [
                Entry(text: "Aunque el plato esté delicioso, disculpe pero llegó un poco frío.", ipa: "/ˈaʊ̯ŋ.ke el ˈpla.to esˈte de.liˈθjo.so disˈkul.pe ˈpe.ɾo ʎeˈɣo um ˈpo.ko ˈfɾi.o/", gloss: "Although the dish is delicious, excuse me, it arrived a bit cold.", cue: "Link adjacent vowels smoothly via sinalefa while contrasting final stress in esté and llegó.", words: ["Aunque", "esté", "llegó"]),
                Entry(text: "Mañana recorreremos las montañas de España en el ferrocarril regional.", ipa: "/maˈɲa.na re.ko.reˈɾe.mos las monˈta.ɲas de‿esˈpa.ɲa en el fe.ro.kaˈril/", gloss: "Tomorrow we will cross the mountains of Spain on the regional railway.", cue: "Contrast palatal /ɲ/ (mañana, montañas, España) with rapid trills in recorreremos and ferrocarril.", words: ["Mañana", "recorreremos", "España", "ferrocarril"])
            ]

        case (.english, .a1):
            return [
                Entry(text: "I think that this cup is on the table.", ipa: "/aɪ θɪŋk ðæt ðɪs kʌp ɪz ɑn ðə ˈte.bəl/", gloss: "I think that this cup is on the table.", cue: "Place tongue tip gently between teeth for voiceless /θ/ and voiced /ð/.", words: ["think", "that", "this", "the"]),
                Entry(text: "She eats green apples and drinks crisp water.", ipa: "/ʃiː iːts ɡɹiːn ˈæ.pəlz ænd dɹɪŋks kɹɪsp ˈwɔː.təɹ/", gloss: "She eats green apples and drinks crisp water.", cue: "Contrast long tense /iː/ (she, eats, green) with short lax /ɪ/ (drinks, crisp).", words: ["eats", "green", "drinks", "crisp"])
            ]
        case (.english, .a2):
            return [
                Entry(text: "The man handed ten red apples to the men.", ipa: "/ðə mæn ˈhæn.dɪd tɛn ɹɛd ˈæ.pəlz tuː ðə mɛn/", gloss: "The man handed ten red apples to the men.", cue: "Open your jaw wider for /æ/ in man/apples than for /ɛ/ in ten/men.", words: ["man", "ten", "apples", "men"]),
                Entry(text: "A cup of coffee and a glass of water on the desk.", ipa: "/ə kʌp əv ˈkɔː.fi ənd ə ɡlæs əv ˈwɔː.təɹ ɑn ðə dɛsk/", gloss: "A cup of coffee and a glass of water on the desk.", cue: "Reduce unstressed a, of, and, the cleanly to schwa /ə/.", words: ["of", "coffee", "water"])
            ]
        case (.english, .b1):
            return [
                Entry(text: "We visited a very warm village house while waiting for our train.", ipa: "/wiː ˈvɪ.zɪ.tɪd ə ˈvɛ.ɹi wɔːɹm ˈvɪ.lɪdʒ haʊs waɪl ˈweɪ.tɪŋ/", gloss: "We visited a very warm village house while waiting for our train.", cue: "Separate rounded /w/ (we, warm, while, waiting) from labiodental /v/ (visited, very, village) and audible /h/.", words: ["visited", "warm", "village", "house"]),
                Entry(text: "I have just missed my early train because of the heavy rain.", ipa: "/aɪ hæv dʒʌst mɪst maɪ ˈɜːɹ.li tɹeɪn bɪˈkɔːz əv ðə ˈhɛ.vi ɹeɪn/", gloss: "I have just missed my early train because of the heavy rain.", cue: "Bunch the tongue back smoothly for English /ɹ/ without tapping.", words: ["early", "train", "rain"])
            ]
        case (.english, .b2):
            return [
                Entry(text: "Would you mind confirming the schedule before we present our final report?", ipa: "/ˈwʊ.dʒə maɪnd kənˈfɜːɹ.mɪŋ ðə ˈskɛ.dʒuːl bɪˈfɔːɹ wiː pɹɪˈzɛnt/", gloss: "Would you mind confirming the schedule before we present our final report?", cue: "Link 'would you' smoothly into /ˈwʊ.dʒə/ and place verb stress on preˈSENT.", words: ["Would you", "confirming", "present"]),
                Entry(text: "Although the pacing felt surprisingly slow, rarely have I seen such a brilliant ending.", ipa: "/ɔːlˈðoʊ ðə ˈpeɪ.sɪŋ fɛlt səɹˈpɹaɪ.zɪŋ.li sloʊ ˈɹɛɹ.li hæv aɪ siːn/", gloss: "Although the pacing felt surprisingly slow, rarely have I seen such a brilliant ending.", cue: "Maintain voiced /ð/ in although/the and crisp stress peaks across the complex clause.", words: ["Although", "surprisingly", "rarely", "brilliant"])
            ]
        }
    }
}
