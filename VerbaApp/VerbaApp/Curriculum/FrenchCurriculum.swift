import Foundation
import VerbaCore
import VerbaCurriculum

enum FrenchCurriculum {
    private static let B = CurriculumBuilder.self

    static func immersionModules(dialect: EFIGSDialect = .frFR) -> [ImmersionModule] {
        let a1Mastery = LearnerMasterySnapshot(language: .french, cefrLevel: .a1, knownLemmas: ["le", "un", "homme", "femme", "ami", "manger", "boire", "pomme", "eau", "pain"])
        let a2Mastery = LearnerMasterySnapshot(language: .french, cefrLevel: .a2, knownLemmas: a1Mastery.knownLemmas.union(["livre", "tasse", "table", "parc", "rouge", "vert", "blanc", "dans", "sur", "sous", "ne", "pas"]))
        let b1Mastery = LearnerMasterySnapshot(language: .french, cefrLevel: .b1, knownLemmas: a2Mastery.knownLemmas.union(["café", "croissant", "train", "billet", "aller", "vouloir", "prendre", "hier", "demain"]))
        let b2Mastery = LearnerMasterySnapshot(language: .french, cefrLevel: .b2, knownLemmas: b1Mastery.knownLemmas.union(["réunion", "film", "avis", "falloir", "pouvoir", "souhaiter", "service", "table"]))

        return [
            // MARK: A1 Modules
            ImmersionModule(
                id: "fr_imm_a1_gender_number",
                language: .french,
                tier: .a1,
                title: "Gender & Plurality",
                subtitle: "Contrast l'homme / la femme and silent plural -s/-ent with les‿amis",
                contrastAxis: .gender,
                icon: "person.2.fill",
                drills: [
                    B.grid(
                        id: "fr_a1_g1", language: .french, dialect: dialect, axis: .gender, cefr: .a1, targetIndex: 1,
                        hint: "Regarde l'article : la femme (féminin) vs l'homme (masculin).",
                        slots: [
                            B.slot(sceneID: "scn_u1_man_eat_apple", conceptKey: "man_eat_apple", contrastValue: "masculine_sg",
                                   sentence: B.sentence(id: "fr_g1_1", language: .french, dialect: dialect, text: "L'homme mange une pomme rouge.", cefr: .a1, ipa: "/l‿ɔm mɑ̃ʒ yn pɔm ʁuʒ/", lemmas: ["le", "homme", "manger", "un", "pomme", "rouge"], axes: [.gender], gender: .masculine, gloss: "The man eats a red apple."), axis: .gender, colors: ["red"]),
                            B.slot(sceneID: "scn_u1_woman_eat_apple", conceptKey: "woman_eat_apple", contrastValue: "feminine_sg",
                                   sentence: B.sentence(id: "fr_g1_2", language: .french, dialect: dialect, text: "La femme mange une pomme rouge.", cefr: .a1, ipa: "/la fam mɑ̃ʒ yn pɔm ʁuʒ/", lemmas: ["le", "femme", "manger", "un", "pomme", "rouge"], axes: [.gender], gender: .feminine, gloss: "The woman eats a red apple."), axis: .gender, colors: ["red"]),
                            B.slot(sceneID: "scn_u1_men_eat_apples", conceptKey: "men_eat_apples_plural", contrastValue: "masculine_pl",
                                   sentence: B.sentence(id: "fr_g1_3", language: .french, dialect: dialect, text: "Les hommes mangent des pommes.", cefr: .a1, ipa: "/le.z‿ɔm mɑ̃ʒ de pɔm/", lemmas: ["le", "homme", "manger", "pomme"], axes: [.number], gender: .masculine, gloss: "The men eat apples."), axis: .number, colors: ["red"]),
                            B.slot(sceneID: "scn_u1_women_eat_apples", conceptKey: "women_eat_apples_plural", contrastValue: "feminine_pl",
                                   sentence: B.sentence(id: "fr_g1_4", language: .french, dialect: dialect, text: "Les femmes mangent des pommes.", cefr: .a1, ipa: "/le fam mɑ̃ʒ de pɔm/", lemmas: ["le", "femme", "manger", "pomme"], axes: [.number], gender: .feminine, gloss: "The women eat apples."), axis: .number, colors: ["red"])
                        ]
                    ),
                    B.grid(
                        id: "fr_a1_g2", language: .french, dialect: dialect, axis: .number, cefr: .a1, targetIndex: 0,
                        hint: "Écoute la liaison au pluriel : les‿amis.",
                        slots: [
                            B.slot(sceneID: "scn_friends_eat_apple", conceptKey: "friends_eat_apple_plural", contrastValue: "plural_liaison",
                                   sentence: B.sentence(id: "fr_g2_1", language: .french, dialect: dialect, text: "Les amis mangent la pomme.", cefr: .a1, ipa: "/le.z‿a.mi mɑ̃ʒ la pɔm/", lemmas: ["le", "ami", "manger", "pomme"], axes: [.number, .phoneme], gloss: "The friends eat the apple."), axis: .number),
                            B.slot(sceneID: "scn_friend_eat_apple", conceptKey: "friend_eat_apple_sg", contrastValue: "singular",
                                   sentence: B.sentence(id: "fr_g2_2", language: .french, dialect: dialect, text: "L'ami mange la pomme.", cefr: .a1, ipa: "/l‿a.mi mɑ̃ʒ la pɔm/", lemmas: ["le", "ami", "manger", "pomme"], axes: [.number], gloss: "The friend eats the apple."), axis: .number),
                            B.slot(sceneID: "scn_u1_man_drink_water", conceptKey: "man_drink_water", contrastValue: "drink_sg",
                                   sentence: B.sentence(id: "fr_g2_3", language: .french, dialect: dialect, text: "L'homme boit de l'eau.", cefr: .a1, ipa: "/l‿ɔm bwa də l‿o/", lemmas: ["le", "homme", "boire", "eau"], axes: [.verbTense], gloss: "The man drinks water."), axis: .number),
                            B.slot(sceneID: "scn_u1_children_drink_water", conceptKey: "children_drink_water_plural", contrastValue: "drink_pl",
                                   sentence: B.sentence(id: "fr_g2_4", language: .french, dialect: dialect, text: "Les enfants boivent de l'eau.", cefr: .a1, ipa: "/le.z‿ɑ̃.fɑ̃ bwav də l‿o/", lemmas: ["le", "enfant", "boire", "eau"], axes: [.number], gloss: "The children drink water."), axis: .number)
                        ]
                    )
                ],
                mastery: a1Mastery
            ),

            ImmersionModule(
                id: "fr_imm_a1_actions_food",
                language: .french,
                tier: .a1,
                title: "Daily Actions & Drinks",
                subtitle: "Distinguish manger vs. boire with un/une and du/de l'",
                contrastAxis: .verbTense,
                icon: "cup.and.saucer.fill",
                drills: [
                    B.grid(
                        id: "fr_a1_a1", language: .french, dialect: dialect, axis: .verbTense, cefr: .a1, targetIndex: 2,
                        hint: "Boire = liquide (eau), manger = nourriture (pain, pomme).",
                        slots: [
                            B.slot(sceneID: "scn_u1_child_eat_bread", conceptKey: "child_eat_bread", contrastValue: "eat_bread",
                                   sentence: B.sentence(id: "fr_a1_1", language: .french, dialect: dialect, text: "L'enfant mange du pain.", cefr: .a1, ipa: "/l‿ɑ̃.fɑ̃ mɑ̃ʒ dy pɛ̃/", lemmas: ["le", "enfant", "manger", "pain"], gloss: "The child eats bread."), axis: .verbTense),
                            B.slot(sceneID: "scn_u1_woman_eat_apple", conceptKey: "woman_eat_apple", contrastValue: "eat_apple",
                                   sentence: B.sentence(id: "fr_a1_2", language: .french, dialect: dialect, text: "La femme mange une pomme.", cefr: .a1, ipa: "/la fam mɑ̃ʒ yn pɔm/", lemmas: ["le", "femme", "manger", "pomme"], gloss: "The woman eats an apple."), axis: .verbTense),
                            B.slot(sceneID: "scn_u1_woman_drink_water", conceptKey: "woman_drink_water", contrastValue: "drink_water",
                                   sentence: B.sentence(id: "fr_a1_3", language: .french, dialect: dialect, text: "La femme boit de l'eau.", cefr: .a1, ipa: "/la fam bwa də l‿o/", lemmas: ["le", "femme", "boire", "eau"], gloss: "The woman drinks water."), axis: .verbTense),
                            B.slot(sceneID: "scn_u4_woman_present_coffee", conceptKey: "woman_drink_coffee", contrastValue: "drink_coffee",
                                   sentence: B.sentence(id: "fr_a1_4", language: .french, dialect: dialect, text: "Elle boit un café chaud.", cefr: .a1, ipa: "/ɛl bwa œ̃ ka.fe ʃo/", lemmas: ["elle", "boire", "café"], gloss: "She drinks a hot coffee."), axis: .verbTense)
                        ]
                    )
                ],
                mastery: a1Mastery
            ),

            // MARK: A2 Modules
            ImmersionModule(
                id: "fr_imm_a2_colors_negation",
                language: .french,
                tier: .a2,
                title: "Adjective Concord & Negation",
                subtitle: "Master blanc/blanche agreement and ne … pas de polarity",
                contrastAxis: .negation,
                icon: "paintpalette.fill",
                drills: [
                    B.grid(
                        id: "fr_a2_n1", language: .french, dialect: dialect, axis: .gender, cefr: .a2, targetIndex: 1,
                        hint: "Une tasse est féminin : blanc → blanche.",
                        slots: [
                            B.slot(sceneID: "scn_u2_book_white", conceptKey: "book_white", contrastValue: "masc_blanc",
                                   sentence: B.sentence(id: "fr_n1_1", language: .french, dialect: dialect, text: "Le livre est blanc.", cefr: .a2, ipa: "/lə livʁ ɛ blɑ̃/", lemmas: ["le", "livre", "être", "blanc"], gender: .masculine, gloss: "The book is white."), axis: .gender),
                            B.slot(sceneID: "scn_u2_cup_white", conceptKey: "cup_white", contrastValue: "fem_blanche",
                                   sentence: B.sentence(id: "fr_n1_2", language: .french, dialect: dialect, text: "La tasse est blanche.", cefr: .a2, ipa: "/la tas ɛ blɑ̃ʃ/", lemmas: ["le", "tasse", "être", "blanc"], gender: .feminine, gloss: "The cup is white."), axis: .gender),
                            B.slot(sceneID: "scn_u2_apple_red", conceptKey: "apple_red", contrastValue: "red_apple",
                                   sentence: B.sentence(id: "fr_n1_3", language: .french, dialect: dialect, text: "La pomme est rouge.", cefr: .a2, ipa: "/la pɔm ɛ ʁuʒ/", lemmas: ["le", "pomme", "être", "rouge"], gender: .feminine, gloss: "The apple is red."), axis: .gender, colors: ["red"]),
                            B.slot(sceneID: "scn_u2_apple_green", conceptKey: "apple_green", contrastValue: "green_apple",
                                   sentence: B.sentence(id: "fr_n1_4", language: .french, dialect: dialect, text: "La pomme est verte.", cefr: .a2, ipa: "/la pɔm ɛ vɛʁt/", lemmas: ["le", "pomme", "être", "vert"], gender: .feminine, gloss: "The apple is green."), axis: .gender, colors: ["green"])
                        ]
                    ),
                    B.grid(
                        id: "fr_a2_n2", language: .french, dialect: dialect, axis: .negation, cefr: .a2, targetIndex: 0,
                        hint: "Repère « ne … pas » autour du verbe.",
                        slots: [
                            B.slot(sceneID: "scn_u2_man_no_drink", conceptKey: "man_no_drink_water", contrastValue: "negated_drink",
                                   sentence: B.sentence(id: "fr_n2_1", language: .french, dialect: dialect, text: "L'homme ne boit pas d'eau.", cefr: .a2, ipa: "/l‿ɔm nə bwa pa d‿o/", lemmas: ["le", "homme", "ne", "boire", "pas", "eau"], gloss: "The man does not drink water."), axis: .negation),
                            B.slot(sceneID: "scn_u1_man_drink_water", conceptKey: "man_drink_water", contrastValue: "affirmative_drink",
                                   sentence: B.sentence(id: "fr_n2_2", language: .french, dialect: dialect, text: "L'homme boit de l'eau.", cefr: .a2, ipa: "/l‿ɔm bwa də l‿o/", lemmas: ["le", "homme", "boire", "eau"], gloss: "The man drinks water."), axis: .negation),
                            B.slot(sceneID: "scn_u1_woman_eat_apple", conceptKey: "woman_eat_apple", contrastValue: "affirmative_eat",
                                   sentence: B.sentence(id: "fr_n2_3", language: .french, dialect: dialect, text: "La femme mange la pomme.", cefr: .a2, ipa: "/la fam mɑ̃ʒ la pɔm/", lemmas: ["le", "femme", "manger", "pomme"], gloss: "The woman eats the apple."), axis: .negation),
                            B.slot(sceneID: "scn_u2_apple_green", conceptKey: "apple_green_no_red", contrastValue: "negated_color",
                                   sentence: B.sentence(id: "fr_n2_4", language: .french, dialect: dialect, text: "La pomme n'est pas rouge.", cefr: .a2, ipa: "/la pɔm n‿ɛ pa ʁuʒ/", lemmas: ["le", "pomme", "ne", "être", "pas", "rouge"], gloss: "The apple is not red."), axis: .negation, colors: ["green"])
                        ]
                    )
                ],
                mastery: a2Mastery
            ),

            ImmersionModule(
                id: "fr_imm_a2_space_prepositions",
                language: .french,
                tier: .a2,
                title: "Spatial Prepositions & Contractions",
                subtitle: "Contrast sur / sous / dans and au / du contractions",
                contrastAxis: .preposition,
                icon: "map.fill",
                drills: [
                    B.grid(
                        id: "fr_a2_p1", language: .french, dialect: dialect, axis: .preposition, cefr: .a2, targetIndex: 2,
                        hint: "« Sous » = en dessous de la table ; « sur » = au-dessus.",
                        slots: [
                            B.slot(sceneID: "scn_coffee_cup_desk", conceptKey: "cup_on_table", contrastValue: "on_top_of",
                                   sentence: B.sentence(id: "fr_p1_1", language: .french, dialect: dialect, text: "La tasse est sur la table.", cefr: .a2, ipa: "/la tas ɛ syʁ la tabl/", lemmas: ["le", "tasse", "être", "sur", "table"], gloss: "The cup is on the table."), axis: .preposition),
                            B.slot(sceneID: "scn_u3_book_on_table", conceptKey: "book_on_table", contrastValue: "book_on_top",
                                   sentence: B.sentence(id: "fr_p1_2", language: .french, dialect: dialect, text: "Le livre est sur la table.", cefr: .a2, ipa: "/lə livʁ ɛ syʁ la tabl/", lemmas: ["le", "livre", "être", "sur", "table"], gloss: "The book is on the table."), axis: .preposition),
                            B.slot(sceneID: "scn_u3_cat_under_table", conceptKey: "cat_under_table", contrastValue: "under_table",
                                   sentence: B.sentence(id: "fr_p1_3", language: .french, dialect: dialect, text: "Le chat dort sous la table.", cefr: .a2, ipa: "/lə ʃa dɔʁ su la tabl/", lemmas: ["le", "chat", "dormir", "sous", "table"], gloss: "The cat sleeps under the table."), axis: .preposition),
                            B.slot(sceneID: "scn_u3_woman_walk_into_park", conceptKey: "woman_walk_into_park", contrastValue: "into_park",
                                   sentence: B.sentence(id: "fr_p1_4", language: .french, dialect: dialect, text: "Elle entre dans le parc.", cefr: .a2, ipa: "/ɛl ɑ̃tʁ dɑ̃ lə paʁk/", lemmas: ["elle", "entrer", "dans", "le", "parc"], gloss: "She walks into the park."), axis: .preposition)
                        ]
                    )
                ],
                mastery: a2Mastery
            ),

            // MARK: B1 Modules
            ImmersionModule(
                id: "fr_imm_b1_tense_timeline",
                language: .french,
                tier: .b1,
                title: "Visual Timeline: Past, Present & Future",
                subtitle: "Contrast futur proche (va boire), présent, and passé composé (a bu)",
                contrastAxis: .verbTense,
                icon: "clock.arrow.circlepath",
                drills: [
                    B.grid(
                        id: "fr_b1_t1", language: .french, dialect: dialect, axis: .verbTense, cefr: .b1, targetIndex: 2,
                        hint: "Passé composé (« a bu ») : la tasse est déjà vide.",
                        slots: [
                            B.slot(sceneID: "scn_u4_woman_future_coffee", conceptKey: "woman_future_coffee", contrastValue: "future_va_boire",
                                   sentence: B.sentence(id: "fr_t1_1", language: .french, dialect: dialect, text: "Elle va boire son café.", cefr: .b1, ipa: "/ɛl va bwaʁ sɔ̃ ka.fe/", lemmas: ["elle", "aller", "boire", "café"], gloss: "She is going to drink her coffee."), axis: .verbTense),
                            B.slot(sceneID: "scn_u4_woman_present_coffee", conceptKey: "woman_present_coffee", contrastValue: "present_boit",
                                   sentence: B.sentence(id: "fr_t1_2", language: .french, dialect: dialect, text: "Elle boit son café maintenant.", cefr: .b1, ipa: "/ɛl bwa sɔ̃ ka.fe mɛ̃t.nɑ̃/", lemmas: ["elle", "boire", "café"], gloss: "She is drinking her coffee now."), axis: .verbTense),
                            B.slot(sceneID: "scn_u4_woman_past_coffee", conceptKey: "woman_past_coffee", contrastValue: "past_a_bu",
                                   sentence: B.sentence(id: "fr_t1_3", language: .french, dialect: dialect, text: "Elle a bu tout son café.", cefr: .b1, ipa: "/ɛl a by tu sɔ̃ ka.fe/", lemmas: ["elle", "avoir", "boire", "café"], gloss: "She drank all her coffee."), axis: .verbTense),
                            B.slot(sceneID: "scn_u4_cafe_pay_bill", conceptKey: "cafe_pay_bill_past", contrastValue: "finished_pay",
                                   sentence: B.sentence(id: "fr_t1_4", language: .french, dialect: dialect, text: "Elle a payé l'addition.", cefr: .b1, ipa: "/ɛl a pe.je l‿a.di.sjɔ̃/", lemmas: ["elle", "payer", "addition"], gloss: "She paid the bill."), axis: .verbTense)
                        ]
                    )
                ],
                mastery: b1Mastery
            ),

            ImmersionModule(
                id: "fr_imm_b1_travel_register",
                language: .french,
                tier: .b1,
                title: "Polite Requests & Travel Decisions",
                subtitle: "Contrast conditionnel de politesse (je voudrais) vs. direct imperative",
                contrastAxis: .register,
                icon: "tram.fill",
                drills: [
                    B.grid(
                        id: "fr_b1_r1", language: .french, dialect: dialect, axis: .register, cefr: .b1, targetIndex: 0,
                        hint: "« Je voudrais » est la forme polie pour commander.",
                        slots: [
                            B.slot(sceneID: "scn_u4_cafe_order_drink", conceptKey: "cafe_order_formal", contrastValue: "formal_voudrais",
                                   sentence: B.sentence(id: "fr_r1_1", language: .french, dialect: dialect, text: "Je voudrais un café et un croissant, s'il vous plaît.", cefr: .b1, ipa: "/ʒə vu.dʁɛ œ̃ ka.fe e œ̃ kʁwa.sɑ̃/", lemmas: ["je", "vouloir", "café", "croissant"], gloss: "I would like a coffee and a croissant, please."), axis: .register),
                            B.slot(sceneID: "scn_u4_cafe_enter_greet", conceptKey: "cafe_greet_informal", contrastValue: "informal_tu",
                                   sentence: B.sentence(id: "fr_r1_2", language: .french, dialect: dialect, text: "Salut, tu prends un café ?", cefr: .b1, ipa: "/sa.ly ty pʁɑ̃ œ̃ ka.fe/", lemmas: ["tu", "prendre", "café"], gloss: "Hi, are you having a coffee?"), axis: .register),
                            B.slot(sceneID: "scn_train_ticket", conceptKey: "train_ticket_formal", contrastValue: "formal_ticket",
                                   sentence: B.sentence(id: "fr_r1_3", language: .french, dialect: dialect, text: "Pourriez-vous changer mon billet de train ?", cefr: .b1, ipa: "/pu.ʁje vu ʃɑ̃.ʒe mɔ̃ bi.jɛ/", lemmas: ["pouvoir", "changer", "billet", "train"], gloss: "Could you change my train ticket?"), axis: .register),
                            B.slot(sceneID: "scn_u4_cafe_pay_bill", conceptKey: "cafe_bill_formal", contrastValue: "formal_bill",
                                   sentence: B.sentence(id: "fr_r1_4", language: .french, dialect: dialect, text: "L'addition, s'il vous plaît.", cefr: .b1, ipa: "/l‿a.di.sjɔ̃ s‿il vu plɛ/", lemmas: ["le", "addition"], gloss: "The bill, please."), axis: .register)
                        ]
                    )
                ],
                mastery: b1Mastery
            ),

            // MARK: B2 Modules
            ImmersionModule(
                id: "fr_imm_b2_subjunctive_nuance",
                language: .french,
                tier: .b2,
                title: "Subjunctive & Workplace Nuance",
                subtitle: "Contrast certainty (indicative) vs. necessity/doubt (subjonctif)",
                contrastAxis: .verbTense,
                icon: "briefcase.fill",
                drills: [
                    B.grid(
                        id: "fr_b2_s1", language: .french, dialect: dialect, axis: .verbTense, cefr: .b2, targetIndex: 0,
                        hint: "« Il faut que » déclenche le subjonctif : fasse / parte.",
                        slots: [
                            B.slot(sceneID: "scn_office_meeting", conceptKey: "office_meeting_subjunctive", contrastValue: "subjunctive_necessity",
                                   sentence: B.sentence(id: "fr_s1_1", language: .french, dialect: dialect, text: "Il faut que nous finissions le rapport avant midi.", cefr: .b2, ipa: "/il fo kə nu fi.ni.sjɔ̃ lə ʁa.pɔʁ/", lemmas: ["falloir", "finir", "rapport"], gloss: "We must finish the report before noon."), axis: .verbTense),
                            B.slot(sceneID: "scn_train_station", conceptKey: "train_station_indicative", contrastValue: "indicative_fact",
                                   sentence: B.sentence(id: "fr_s1_2", language: .french, dialect: dialect, text: "Je sais que le train part à l'heure.", cefr: .b2, ipa: "/ʒə sɛ kə lə tʁɛ̃ paʁ a l‿œʁ/", lemmas: ["savoir", "train", "partir"], gloss: "I know that the train leaves on time."), axis: .verbTense),
                            B.slot(sceneID: "scn_restaurant_formal", conceptKey: "restaurant_polite_conditional", contrastValue: "conditional_request",
                                   sentence: B.sentence(id: "fr_s1_3", language: .french, dialect: dialect, text: "Bien que le plat soit bon, il est froid.", cefr: .b2, ipa: "/bjɛ̃ kə lə pla swa bɔ̃/", lemmas: ["plat", "être", "bon", "froid"], gloss: "Although the dish is good, it is cold."), axis: .verbTense),
                            B.slot(sceneID: "scn_film_debate", conceptKey: "film_debate_opinion", contrastValue: "doubt_subjunctive",
                                   sentence: B.sentence(id: "fr_s1_4", language: .french, dialect: dialect, text: "Je ne pense pas que ce film soit trop long.", cefr: .b2, ipa: "/ʒə nə pɑ̃s pa kə sə film swa tʁo lɔ̃/", lemmas: ["penser", "film", "être", "long"], gloss: "I don't think this film is too long."), axis: .verbTense)
                        ]
                    )
                ],
                mastery: b2Mastery
            ),

            ImmersionModule(
                id: "fr_imm_b2_register_pragmatics",
                language: .french,
                tier: .b2,
                title: "Pragmatic Register Shifts",
                subtitle: "Distinguish soutenu (formal diplomacy) from familier (casual speech)",
                contrastAxis: .register,
                icon: "crown.fill",
                drills: [
                    B.grid(
                        id: "fr_b2_r1", language: .french, dialect: dialect, axis: .register, cefr: .b2, targetIndex: 1,
                        hint: "Repère l'inversion et « auriez-vous » pour le registre soutenu.",
                        slots: [
                            B.slot(sceneID: "scn_cafe_informal", conceptKey: "cafe_informal", contrastValue: "informal_familiar",
                                   sentence: B.sentence(id: "fr_b2r_1", language: .french, dialect: dialect, text: "On se retrouve au café vers huit heures ?", cefr: .b2, ipa: "/ɔ̃ sə ʁə.tʁuv o ka.fe/", lemmas: ["on", "retrouver", "café"], gloss: "Shall we meet up at the café around eight?"), axis: .register),
                            B.slot(sceneID: "scn_office_formal", conceptKey: "office_formal", contrastValue: "formal_soutenu",
                                   sentence: B.sentence(id: "fr_b2r_2", language: .french, dialect: dialect, text: "Auriez-vous l'amabilité de confirmer l'horaire ?", cefr: .b2, ipa: "/o.ʁje vu l‿a.ma.bi.li.te/", lemmas: ["avoir", "confirmer", "horaire"], gloss: "Would you be so kind as to confirm the schedule?"), axis: .register),
                            B.slot(sceneID: "scn_restaurant_complaint", conceptKey: "restaurant_diplomatic", contrastValue: "formal_diplomatic",
                                   sentence: B.sentence(id: "fr_b2r_3", language: .french, dialect: dialect, text: "Excusez-moi, il semble y avoir une erreur sur la note.", cefr: .b2, ipa: "/ɛk.sky.ze mwa il sɑ̃bl i a.vwaʁ yn ɛ.ʁœʁ/", lemmas: ["excuser", "sembler", "erreur"], gloss: "Excuse me, there seems to be a mistake on the bill."), axis: .register),
                            B.slot(sceneID: "scn_book_review", conceptKey: "book_casual", contrastValue: "informal_reaction",
                                   sentence: B.sentence(id: "fr_b2r_4", language: .french, dialect: dialect, text: "Franchement, ce roman m'a beaucoup surpris.", cefr: .b2, ipa: "/fʁɑ̃ʃ.mɑ̃ sə ʁɔ.mɑ̃ m‿a bo.ku syʁ.pʁi/", lemmas: ["roman", "surprendre"], gloss: "Honestly, this novel really surprised me."), axis: .register)
                        ]
                    )
                ],
                mastery: b2Mastery
            )
        ]
    }

    static func phonemeModules(dialect: EFIGSDialect = .frFR) -> [PhonemeModule] {
        [
            PhonemeModule(
                id: "fr_pho_a1_front_rounded", language: .french, tier: .a1,
                title: "Front Rounded /y/ vs. /u/",
                subtitle: "Keep tongue forward like /i/ while rounding lips tightly",
                targetIPABadge: "/y/ vs /u/", contrastPair: "tu /ty/ · tout /tu/",
                articulationFocus: "Avoid drifting toward English /u/; project lips forward while keeping the tongue high and front.",
                icon: "mouth.fill",
                sentences: [
                    B.sentence(id: "fr_p_a1_1", language: .french, dialect: dialect, text: "Tu bois tout le jus.", cefr: .a1, ipa: "/ty bwa tu lə ʒy/", lemmas: ["tu", "boire", "tout", "jus"], gloss: "You drink all the juice."),
                    B.sentence(id: "fr_p_a1_2", language: .french, dialect: dialect, text: "La rue est sur le pont.", cefr: .a1, ipa: "/la ʁy ɛ syʁ lə pɔ̃/", lemmas: ["rue", "être", "sur", "pont"], gloss: "The street is on the bridge.")
                ]
            ),
            PhonemeModule(
                id: "fr_pho_a1_nasals", language: .french, tier: .a1,
                title: "Core Nasal Vowels /ɑ̃, ɛ̃, ɔ̃/",
                subtitle: "Resonate cleanly through the nose with zero trailing /n/",
                targetIPABadge: "/ɑ̃ · ɛ̃ · ɔ̃/", contrastPair: "vent /vɑ̃/ · vin /vɛ̃/ · bon /bɔ̃/",
                articulationFocus: "Lower the velum throughout the vowel without letting the tongue tip close against the alveolar ridge.",
                icon: "waveform",
                sentences: [
                    B.sentence(id: "fr_p_a1_3", language: .french, dialect: dialect, text: "Un bon pain blanc.", cefr: .a1, ipa: "/œ̃ bɔ̃ pɛ̃ blɑ̃/", lemmas: ["un", "bon", "pain", "blanc"], gloss: "A good white bread."),
                    B.sentence(id: "fr_p_a1_4", language: .french, dialect: dialect, text: "L'enfant mange un croissant.", cefr: .a1, ipa: "/l‿ɑ̃.fɑ̃ mɑ̃ʒ œ̃ kʁwa.sɑ̃/", lemmas: ["enfant", "manger", "croissant"], gloss: "The child eats a croissant.")
                ]
            ),
            PhonemeModule(
                id: "fr_pho_a2_liaison", language: .french, tier: .a2,
                title: "Mandatory Liaison /z/ & /n/",
                subtitle: "Link determiner + vowel-initial noun seamlessly across word boundaries",
                targetIPABadge: "/z‿ · n‿/", contrastPair: "les‿amis · un‿homme",
                articulationFocus: "Resyllabify the liaison consonant as the onset of the next word; never insert a liaison after 'et'.",
                icon: "link",
                sentences: [
                    B.sentence(id: "fr_p_a2_1", language: .french, dialect: dialect, text: "Les amis mangent la pomme.", cefr: .a2, ipa: "/le.z‿a.mi mɑ̃ʒ la pɔm/", lemmas: ["le", "ami", "manger", "pomme"], gloss: "The friends eat the apple."),
                    B.sentence(id: "fr_p_a2_2", language: .french, dialect: dialect, text: "Les enfants arrivent à l'école.", cefr: .a2, ipa: "/le.z‿ɑ̃.fɑ̃ a.ʁiv a l‿e.kɔl/", lemmas: ["enfant", "arriver", "école"], gloss: "The children arrive at school.")
                ]
            ),
            PhonemeModule(
                id: "fr_pho_a2_uvular_r", language: .french, tier: .a2,
                title: "Uvular Fricative /ʁ/",
                subtitle: "Anchor tongue tip behind lower teeth for crisp French /ʁ/",
                targetIPABadge: "/ʁ/", contrastPair: "rouge /ʁuʒ/ · paris /pa.ʁi/",
                articulationFocus: "Keep the tongue tip resting against the lower incisors while gently narrowing the back of the throat.",
                icon: "wind",
                sentences: [
                    B.sentence(id: "fr_p_a2_3", language: .french, dialect: dialect, text: "La pomme rouge arrive à Paris.", cefr: .a2, ipa: "/la pɔm ʁuʒ a.ʁiv a pa.ʁi/", lemmas: ["pomme", "rouge", "arriver"], gloss: "The red apple arrives in Paris."),
                    B.sentence(id: "fr_p_a2_4", language: .french, dialect: dialect, text: "Trois croissants frais, merci.", cefr: .a2, ipa: "/tʁwa kʁwa.sɑ̃ fʁɛ mɛʁ.si/", lemmas: ["trois", "croissant", "merci"], gloss: "Three fresh croissants, thank you.")
                ]
            ),
            PhonemeModule(
                id: "fr_pho_b1_mid_rounded", language: .french, tier: .b1,
                title: "Mid Front Rounded /ø/ vs. /œ/",
                subtitle: "Contrast closed /ø/ (deux, peu) against open /œ/ (heure, cœur)",
                targetIPABadge: "/ø/ vs /œ/", contrastPair: "deux /dø/ · heure /œʁ/",
                articulationFocus: "Use tighter lip rounding in open syllables (/ø/) and relax the jaw slightly before a final consonant (/œ/).",
                icon: "circle.lefthalf.filled",
                sentences: [
                    B.sentence(id: "fr_p_b1_1", language: .french, dialect: dialect, text: "Deux heures à Paris, c'est peu.", cefr: .b1, ipa: "/dø.z‿œʁ a pa.ʁi s‿ɛ pø/", lemmas: ["deux", "heure", "peu"], gloss: "Two hours in Paris is little."),
                    B.sentence(id: "fr_p_b1_2", language: .french, dialect: dialect, text: "Elle veut un jeune professeur.", cefr: .b1, ipa: "/ɛl vø œ̃ ʒœn pʁɔ.fɛ.sœʁ/", lemmas: ["vouloir", "jeune", "professeur"], gloss: "She wants a young teacher.")
                ]
            ),
            PhonemeModule(
                id: "fr_pho_b1_glide_palatal", language: .french, tier: .b1,
                title: "Labiopalatal Glide /ɥ/ vs. /w/",
                subtitle: "Separate lui /lɥi/ and nuit /nɥi/ from Louis /lwi/",
                targetIPABadge: "/ɥ/ vs /w/", contrastPair: "lui /lɥi/ · Louis /lwi/",
                articulationFocus: "Start the glide from /y/ (front tongue) rather than /u/ (back tongue) before releasing into /i/.",
                icon: "sparkles",
                sentences: [
                    B.sentence(id: "fr_p_b1_3", language: .french, dialect: dialect, text: "Huit nuits de pluie avec lui.", cefr: .b1, ipa: "/ɥi nɥi də plɥi a.vɛk lɥi/", lemmas: ["huit", "nuit", "pluie", "lui"], gloss: "Eight nights of rain with him."),
                    B.sentence(id: "fr_p_b1_4", language: .french, dialect: dialect, text: "Aujourd'hui la cuisine est ouverte.", cefr: .b1, ipa: "/o.ʒuʁ.dɥi la kɥi.zin ɛ u.vɛʁt/", lemmas: ["cuisine", "ouvert"], gloss: "Today the kitchen is open.")
                ]
            ),
            PhonemeModule(
                id: "fr_pho_b2_forbidden_liaison", language: .french, tier: .b2,
                title: "Forbidden Liaison & Enchaînement",
                subtitle: "Never link after 'et' or before aspirate-h while preserving fluid phrasing",
                targetIPABadge: "et | · h-aspiré", contrastPair: "un café et | un croissant",
                articulationFocus: "Keep 'et' strictly unlinked (/e œ̃/) and separate aspirate-h words (les | haricots) cleanly.",
                icon: "scissors",
                sentences: [
                    B.sentence(id: "fr_p_b2_1", language: .french, dialect: dialect, text: "Un café et un croissant chauds, s'il vous plaît.", cefr: .b2, ipa: "/œ̃ ka.fe e œ̃ kʁwa.sɑ̃ ʃo/", lemmas: ["café", "et", "croissant"], gloss: "A hot coffee and croissant, please."),
                    B.sentence(id: "fr_p_b2_2", language: .french, dialect: dialect, text: "Ils arrivent en haut de la rue.", cefr: .b2, ipa: "/il.z‿a.ʁiv ɑ̃ o də la ʁy/", lemmas: ["arriver", "haut", "rue"], gloss: "They arrive at the top of the street.")
                ]
            ),
            PhonemeModule(
                id: "fr_pho_b2_voicing_prosody", language: .french, tier: .b2,
                title: "Voiced /ʒ/ & Phrase-Final Prosody",
                subtitle: "Maintain full vocal-fold vibration on /ʒ/ and smooth oxytonic stress",
                targetIPABadge: "/ʒ/ · prosody", contrastPair: "je /ʒə/ · chez /ʃe/",
                articulationFocus: "Place gentle lengthening exclusively on the final syllable of each rhythmic group.",
                icon: "music.note",
                sentences: [
                    B.sentence(id: "fr_p_b2_3", language: .french, dialect: dialect, text: "Je voyage déjà chaque jeudi.", cefr: .b2, ipa: "/ʒə vwa.jaʒ de.ʒa ʃak ʒø.di/", lemmas: ["voyager", "jeudi"], gloss: "I already travel every Thursday."),
                    B.sentence(id: "fr_p_b2_4", language: .french, dialect: dialect, text: "Nous partageons une décision majeure.", cefr: .b2, ipa: "/nu paʁ.ta.ʒɔ̃ yn de.si.zjɔ̃ ma.ʒœʁ/", lemmas: ["partager", "décision"], gloss: "We share a major decision.")
                ]
            )
        ]
    }

    static func roleplayModules(dialect: EFIGSDialect = .frFR) -> [RoleplayModule] {
        let a1 = LearnerMasterySnapshot(language: .french, cefrLevel: .a1, knownLemmas: ["bonjour", "je", "vouloir", "un", "pomme", "eau", "pain", "merci", "café"])
        let a2 = LearnerMasterySnapshot(language: .french, cefrLevel: .a2, knownLemmas: a1.knownLemmas.union(["rouge", "vert", "tasse", "croissant", "addition", "table", "parc"]))
        let b1 = LearnerMasterySnapshot(language: .french, cefrLevel: .b1, knownLemmas: a2.knownLemmas.union(["train", "billet", "heure", "aller", "changer", "droite", "gauche"]))
        let b2 = LearnerMasterySnapshot(language: .french, cefrLevel: .b2, knownLemmas: b1.knownLemmas.union(["erreur", "plat", "film", "avis", "horaire", "réunion"]))

        return [
            RoleplayModule(
                id: "fr_rp_a1_picnic", language: .french, tier: .a1,
                title: "Park Picnic Encounter", subtitle: "Greet a friend and share apples, bread, and water",
                personaName: "Lucas", objective: "Greet Lucas and pick two picnic snacks",
                scenarioBrief: "You meet your friend Lucas on a sunny bench in a Paris park with apples, bread, and cold water.",
                openingLine: "Bonjour ! J'ai des pommes rouges et du pain. Tu veux une pomme ou de l'eau ?",
                validSceneIDs: ["scn_u1_man_eat_apple", "scn_u1_child_eat_bread", "scn_u1_woman_drink_water"],
                starterPrompts: ["Bonjour ! Je veux une pomme.", "De l'eau, merci !", "Et du pain aussi."],
                mastery: a1, icon: "tree.fill"
            ),
            RoleplayModule(
                id: "fr_rp_a1_bakery", language: .french, tier: .a1,
                title: "Morning Boulangerie", subtitle: "Order a croissant and coffee using polite basics",
                personaName: "Camille", objective: "Order a pastry and drink and say thank you",
                scenarioBrief: "You step into a neighborhood Parisian boulangerie at 8 AM to order breakfast.",
                openingLine: "Bonjour ! Bienvenue à la boulangerie. Qu'est-ce que vous prenez ce matin ?",
                validSceneIDs: ["scn_u4_cafe_enter_greet", "scn_u4_cafe_order_drink", "scn_u4_cafe_pay_bill"],
                starterPrompts: ["Bonjour ! Un croissant, s'il vous plaît.", "Et un café, merci.", "Merci beaucoup, bonne journée !"],
                mastery: a1, icon: "storefront.fill"
            ),
            RoleplayModule(
                id: "fr_rp_a2_market", language: .french, tier: .a2,
                title: "At the Market Stall", subtitle: "Choose colors and politely decline an item with ne…pas",
                personaName: "Marc", objective: "Ask for green apples and decline red ones",
                scenarioBrief: "You are at an open-air French fruit market choosing apples and checking prices.",
                openingLine: "Bonjour ! J'ai de belles pommes rouges aujourd'hui. Vous en voulez ?",
                validSceneIDs: ["scn_u2_apple_red", "scn_u2_apple_green", "scn_u2_man_no_drink"],
                starterPrompts: ["Non, je ne veux pas de pommes rouges.", "Je préfère les pommes vertes.", "Merci, c'est parfait !"],
                mastery: a2, icon: "basket.fill"
            ),
            RoleplayModule(
                id: "fr_rp_a2_cafe_bill", language: .french, tier: .a2,
                title: "Au Café de la Gare", subtitle: "Complete the 5-turn café greeting, order, and bill flow",
                personaName: "Camille", objective: "Order coffee, ask for a croissant, and request the bill",
                scenarioBrief: "Classic Unit 4 Milestone at a busy French café: greet, order, react to your drink, and ask for l'addition.",
                openingLine: "Bonjour ! Installez-vous près de la fenêtre. Qu'est-ce que je vous sers ?",
                validSceneIDs: ["scn_u4_cafe_enter_greet", "scn_u4_cafe_order_drink", "scn_u4_woman_present_coffee", "scn_u4_cafe_pay_bill"],
                starterPrompts: ["Je voudrais un café et un croissant.", "C'est délicieux, merci !", "L'addition, s'il vous plaît."],
                mastery: a2, icon: "cup.and.saucer.fill"
            ),
            RoleplayModule(
                id: "fr_rp_b1_directions", language: .french, tier: .b1,
                title: "Finding the Café Near the Park", subtitle: "Ask for and confirm spatial landmarks across town",
                personaName: "Sophie", objective: "Ask how to reach the park and nearby café",
                scenarioBrief: "You are visiting Lyon and ask a local for walking directions to the park and a quiet café.",
                openingLine: "Bonjour ! Vous cherchez le parc de la Tête d'Or ou un café dans le quartier ?",
                validSceneIDs: ["scn_u3_woman_walk_into_park", "scn_u3_woman_walk_in_park", "scn_u4_cafe_enter_greet"],
                starterPrompts: ["Je cherche un café près du parc.", "Est-ce que c'est loin à pied ?", "Merci, je vais tout droit !"],
                mastery: b1, icon: "map.fill"
            ),
            RoleplayModule(
                id: "fr_rp_b1_train", language: .french, tier: .b1,
                title: "SNCF Ticket Change", subtitle: "Explain a missed train and exchange your ticket for later",
                personaName: "Agent SNCF", objective: "Explain what happened in passé composé and rebook",
                scenarioBrief: "Your metro was delayed and you missed the 14:10 TGV to Marseille. Rebook onto the next departure.",
                openingLine: "Bonjour ! En quoi puis-je vous aider aujourd'hui à la billetterie ?",
                validSceneIDs: ["scn_train_station", "scn_train_ticket", "scn_u4_cafe_pay_bill"],
                starterPrompts: ["J'ai raté mon train pour Marseille.", "Pourriez-vous changer mon billet ?", "Le prochain train part à quelle heure ?"],
                mastery: b1, icon: "tram.fill"
            ),
            RoleplayModule(
                id: "fr_rp_b2_restaurant", language: .french, tier: .b2,
                title: "Diplomatic Restaurant Fix", subtitle: "Politely address a cold dish and billing discrepancy",
                personaName: "Maître d'hôtel", objective: "Request a warm replacement diplomatically and confirm the bill",
                scenarioBrief: "At a bistro in Paris, your dish arrived lukewarm and an extra drink appears on the bill. Resolve it smoothly in formal French.",
                openingLine: "Bonsoir ! Est-ce que tout se passe bien à votre table ce soir ?",
                validSceneIDs: ["scn_restaurant_formal", "scn_restaurant_complaint", "scn_u4_cafe_pay_bill"],
                starterPrompts: ["Bien que le plat soit bon, il est un peu froid.", "Pourriez-vous le réchauffer, s'il vous plaît ?", "Il semble y avoir une erreur sur la note."],
                mastery: b2, icon: "fork.knife"
            ),
            RoleplayModule(
                id: "fr_rp_b2_cinema", language: .french, tier: .b2,
                title: "Parisian Film Club Debate", subtitle: "Share nuanced opinions using subjunctive and connectors",
                personaName: "Claire", objective: "Express agreement, doubt, and a recommendation",
                scenarioBrief: "After a French cinema screening, discuss the ending and pacing with a fellow film club member.",
                openingLine: "Alors, qu'as-tu pensé de la fin du film ? Moi, j'ai trouvé le rythme un peu lent.",
                validSceneIDs: ["scn_film_debate", "scn_book_review", "scn_cafe_informal"],
                starterPrompts: ["Je ne pense pas que le film soit trop long.", "Bien que la fin soit surprenante, j'ai aimé.", "Tu recommandes un autre film ?"],
                mastery: b2, icon: "film.fill"
            )
        ]
    }
}
