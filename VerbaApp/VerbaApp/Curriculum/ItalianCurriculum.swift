import Foundation
import VerbaCore
import VerbaCurriculum

enum ItalianCurriculum {
    private static let B = CurriculumBuilder.self

    static func immersionModules(dialect: EFIGSDialect = .itIT) -> [ImmersionModule] {
        let a1Mastery = LearnerMasterySnapshot(language: .italian, cefrLevel: .a1, knownLemmas: ["il", "un", "uomo", "donna", "mela", "acqua", "mangiare", "bere", "palla", "pala", "essere", "rosso"])
        let a2Mastery = LearnerMasterySnapshot(language: .italian, cefrLevel: .a2, knownLemmas: a1Mastery.knownLemmas.union(["libro", "tazza", "bianco", "non", "parco", "tavolo", "caffè", "cornetto"]))
        let b1Mastery = LearnerMasterySnapshot(language: .italian, cefrLevel: .b1, knownLemmas: a2Mastery.knownLemmas.union(["volere", "treno", "biglietto", "ieri", "domani", "conto"]))
        let b2Mastery = LearnerMasterySnapshot(language: .italian, cefrLevel: .b2, knownLemmas: b1Mastery.knownLemmas.union(["riunione", "piatto", "film", "pensare", "benché", "potere"]))

        return [
            // MARK: A1
            ImmersionModule(
                id: "it_imm_a1_articles_plurals", language: .italian, tier: .a1,
                title: "Gender, Vowel Plurals & Allomorphs",
                subtitle: "Contrast l'uomo / gli uomini, la donna / le donne (-o→-i, -a→-e)",
                contrastAxis: .gender, icon: "person.2.fill",
                drills: [
                    B.grid(
                        id: "it_a1_g1", language: .italian, dialect: dialect, axis: .gender, cefr: .a1, targetIndex: 2,
                        hint: "Plurale maschile davanti a vocale: gli uomini.",
                        slots: [
                            B.slot(sceneID: "scn_u1_man_eat_apple", conceptKey: "man_eat_apple", contrastValue: "masc_sg",
                                   sentence: B.sentence(id: "it_g1_1", language: .italian, dialect: dialect, text: "L'uomo mangia una mela rossa.", cefr: .a1, ipa: "/l‿ˈwɔ.mo ˈman.dʒa ˈu.na ˈme.la ˈrosːa/", lemmas: ["il", "uomo", "mangiare", "mela", "rosso"], gender: .masculine, gloss: "The man eats a red apple."), axis: .gender, colors: ["red"]),
                            B.slot(sceneID: "scn_u1_woman_eat_apple", conceptKey: "woman_eat_apple", contrastValue: "fem_sg",
                                   sentence: B.sentence(id: "it_g1_2", language: .italian, dialect: dialect, text: "La donna mangia una mela rossa.", cefr: .a1, ipa: "/la ˈdɔnːa ˈman.dʒa ˈu.na ˈme.la ˈrosːa/", lemmas: ["il", "donna", "mangiare", "mela", "rosso"], gender: .feminine, gloss: "The woman eats a red apple."), axis: .gender, colors: ["red"]),
                            B.slot(sceneID: "scn_u1_men_eat_apples", conceptKey: "men_eat_apples_plural", contrastValue: "masc_pl_gli",
                                   sentence: B.sentence(id: "it_g1_3", language: .italian, dialect: dialect, text: "Gli uomini mangiano le mele.", cefr: .a1, ipa: "/ʎi ˈwɔ.mi.ni ˈman.dʒa.no le ˈme.le/", lemmas: ["il", "uomo", "mangiare", "mela"], gender: .masculine, gloss: "The men eat the apples."), axis: .number, colors: ["red"]),
                            B.slot(sceneID: "scn_u1_women_eat_apples", conceptKey: "women_eat_apples_plural", contrastValue: "fem_pl_le",
                                   sentence: B.sentence(id: "it_g1_4", language: .italian, dialect: dialect, text: "Le donne mangiano le mele.", cefr: .a1, ipa: "/le ˈdɔnːe ˈman.dʒa.no le ˈme.le/", lemmas: ["il", "donna", "mangiare", "mela"], gender: .feminine, gloss: "The women eat the apples."), axis: .number, colors: ["red"])
                        ]
                    )
                ],
                mastery: a1Mastery
            ),

            ImmersionModule(
                id: "it_imm_a1_geminate_pairs", language: .italian, tier: .a1,
                title: "Geminate Minimal Pairs (palla vs. pala)",
                subtitle: "Hear and distinguish double vs. single consonants visually",
                contrastAxis: .phoneme, icon: "soccerball",
                drills: [
                    B.grid(
                        id: "it_a1_gem1", language: .italian, dialect: dialect, axis: .phoneme, cefr: .a1, targetIndex: 0,
                        hint: "Ascolta la doppia L lunga in « pal-la ».",
                        slots: [
                            B.slot(sceneID: "scn_ball_red", conceptKey: "ball_red", contrastValue: "geminate_palla",
                                   sentence: B.sentence(id: "it_gem_1", language: .italian, dialect: dialect, text: "La palla è rossa.", cefr: .a1, ipa: "/la ˈpalːa ɛ ˈrosːa/", lemmas: ["il", "palla", "essere", "rosso"], axes: [.phoneme], gender: .feminine, gloss: "The ball is red."), axis: .phoneme, colors: ["red"]),
                            B.slot(sceneID: "scn_shovel_new", conceptKey: "shovel_new", contrastValue: "singleton_pala",
                                   sentence: B.sentence(id: "it_gem_2", language: .italian, dialect: dialect, text: "La pala è nuova.", cefr: .a1, ipa: "/la ˈpa.la ɛ ˈnwɔ.va/", lemmas: ["il", "pala", "essere"], axes: [.phoneme], gender: .feminine, gloss: "The shovel is new."), axis: .phoneme),
                            B.slot(sceneID: "scn_coffee_cup_desk", conceptKey: "cup_coffee_table", contrastValue: "geminate_tazza",
                                   sentence: B.sentence(id: "it_gem_3", language: .italian, dialect: dialect, text: "La tazza è sul tavolo.", cefr: .a1, ipa: "/la ˈtatːsa ɛ sul ˈta.vo.lo/", lemmas: ["il", "tazza", "essere"], gender: .feminine, gloss: "The cup is on the table."), axis: .phoneme),
                            B.slot(sceneID: "scn_u1_woman_drink_water", conceptKey: "woman_drink_water", contrastValue: "geminate_donna",
                                   sentence: B.sentence(id: "it_gem_4", language: .italian, dialect: dialect, text: "La donna beve l'acqua.", cefr: .a1, ipa: "/la ˈdɔnːa ˈbe.ve l‿ˈakːwa/", lemmas: ["il", "donna", "bere", "acqua"], gender: .feminine, gloss: "The woman drinks water."), axis: .phoneme)
                        ]
                    )
                ],
                mastery: a1Mastery
            ),

            // MARK: A2
            ImmersionModule(
                id: "it_imm_a2_concord_negation", language: .italian, tier: .a2,
                title: "Adjective Concord & Non Negation",
                subtitle: "Contrast bianco / bianca and direct pre-verbal non",
                contrastAxis: .negation, icon: "paintpalette.fill",
                drills: [
                    B.grid(
                        id: "it_a2_n1", language: .italian, dialect: dialect, axis: .negation, cefr: .a2, targetIndex: 1,
                        hint: "« Non » precede sempre il verbo.",
                        slots: [
                            B.slot(sceneID: "scn_u1_man_drink_water", conceptKey: "man_drink_water", contrastValue: "affirmative",
                                   sentence: B.sentence(id: "it_n1_1", language: .italian, dialect: dialect, text: "L'uomo beve l'acqua.", cefr: .a2, ipa: "/l‿ˈwɔ.mo ˈbe.ve l‿ˈakːwa/", lemmas: ["uomo", "bere", "acqua"], gloss: "The man drinks water."), axis: .negation),
                            B.slot(sceneID: "scn_u2_man_no_drink", conceptKey: "man_no_drink_water", contrastValue: "negated_non",
                                   sentence: B.sentence(id: "it_n1_2", language: .italian, dialect: dialect, text: "L'uomo non beve l'acqua.", cefr: .a2, ipa: "/l‿ˈwɔ.mo non ˈbe.ve l‿ˈakːwa/", lemmas: ["uomo", "non", "bere", "acqua"], gloss: "The man does not drink water."), axis: .negation),
                            B.slot(sceneID: "scn_u2_book_white", conceptKey: "book_white", contrastValue: "masc_bianco",
                                   sentence: B.sentence(id: "it_n1_3", language: .italian, dialect: dialect, text: "Il libro è bianco.", cefr: .a2, ipa: "/il ˈli.bro ɛ ˈbjan.ko/", lemmas: ["libro", "essere", "bianco"], gender: .masculine, gloss: "The book is white."), axis: .gender),
                            B.slot(sceneID: "scn_u2_cup_white", conceptKey: "cup_white", contrastValue: "fem_bianca",
                                   sentence: B.sentence(id: "it_n1_4", language: .italian, dialect: dialect, text: "La tazza è bianca.", cefr: .a2, ipa: "/la ˈtatːsa ɛ ˈbjan.ka/", lemmas: ["tazza", "essere", "bianco"], gender: .feminine, gloss: "The cup is white."), axis: .gender)
                        ]
                    )
                ],
                mastery: a2Mastery
            ),

            ImmersionModule(
                id: "it_imm_a2_preposizioni_articolate", language: .italian, tier: .a2,
                title: "Preposizioni Articolate",
                subtitle: "Combine prepositions + articles cleanly (nel, sul, sotto il)",
                contrastAxis: .preposition, icon: "map.fill",
                drills: [
                    B.grid(
                        id: "it_a2_p1", language: .italian, dialect: dialect, axis: .preposition, cefr: .a2, targetIndex: 0,
                        hint: "in + il = nel ; su + il = sul.",
                        slots: [
                            B.slot(sceneID: "scn_u3_woman_walk_in_park", conceptKey: "woman_walk_in_park", contrastValue: "nel_parco",
                                   sentence: B.sentence(id: "it_p1_1", language: .italian, dialect: dialect, text: "La donna cammina nel parco.", cefr: .a2, ipa: "/la ˈdɔnːa kamˈmi.na nel ˈpar.ko/", lemmas: ["donna", "camminare", "in", "parco"], gloss: "The woman walks in the park."), axis: .preposition),
                            B.slot(sceneID: "scn_u3_book_on_table", conceptKey: "book_on_table", contrastValue: "sul_tavolo",
                                   sentence: B.sentence(id: "it_p1_2", language: .italian, dialect: dialect, text: "Il libro è sul tavolo.", cefr: .a2, ipa: "/il ˈli.bro ɛ sul ˈta.vo.lo/", lemmas: ["libro", "essere", "tavolo"], gloss: "The book is on the table."), axis: .preposition),
                            B.slot(sceneID: "scn_u3_cat_under_table", conceptKey: "cat_under_table", contrastValue: "sotto_tavolo",
                                   sentence: B.sentence(id: "it_p1_3", language: .italian, dialect: dialect, text: "Il gatto dorme sotto il tavolo.", cefr: .a2, ipa: "/il ˈɡatːo ˈdɔr.me ˈsotːo il ˈta.vo.lo/", lemmas: ["gatto", "dormire", "tavolo"], gloss: "The cat sleeps under the table."), axis: .preposition),
                            B.slot(sceneID: "scn_u4_cafe_enter_greet", conceptKey: "cafe_al_bar", contrastValue: "al_bar",
                                   sentence: B.sentence(id: "it_p1_4", language: .italian, dialect: dialect, text: "Andiamo al bar vicino al parco.", cefr: .a2, ipa: "/anˈdja.mo al bar viˈtʃi.no al ˈpar.ko/", lemmas: ["andare", "bar", "parco"], gloss: "We go to the café near the park."), axis: .preposition)
                        ]
                    )
                ],
                mastery: a2Mastery
            ),

            // MARK: B1
            ImmersionModule(
                id: "it_imm_b1_passato_prossimo", language: .italian, tier: .b1,
                title: "Timeline: Passato Prossimo & Futuro",
                subtitle: "Contrast sta per bere (future), beve (present), and ha bevuto (past)",
                contrastAxis: .verbTense, icon: "clock.arrow.circlepath",
                drills: [
                    B.grid(
                        id: "it_b1_t1", language: .italian, dialect: dialect, axis: .verbTense, cefr: .b1, targetIndex: 2,
                        hint: "« Ha bevuto » indica un'azione già conclusa (tazza vuota).",
                        slots: [
                            B.slot(sceneID: "scn_u4_woman_future_coffee", conceptKey: "woman_future_coffee", contrastValue: "future_berrà",
                                   sentence: B.sentence(id: "it_t1_1", language: .italian, dialect: dialect, text: "Tra poco berrà il caffè.", cefr: .b1, ipa: "/tra ˈpɔ.ko berˈra il kafˈfɛ/", lemmas: ["bere", "caffè"], gloss: "Soon she will drink the coffee."), axis: .verbTense),
                            B.slot(sceneID: "scn_u4_woman_present_coffee", conceptKey: "woman_present_coffee", contrastValue: "present_beve",
                                   sentence: B.sentence(id: "it_t1_2", language: .italian, dialect: dialect, text: "Adesso beve il caffè caldo.", cefr: .b1, ipa: "/aˈdɛsːo ˈbe.ve il kafˈfɛ ˈkal.do/", lemmas: ["bere", "caffè"], gloss: "Now she drinks the hot coffee."), axis: .verbTense),
                            B.slot(sceneID: "scn_u4_woman_past_coffee", conceptKey: "woman_past_coffee", contrastValue: "past_ha_bevuto",
                                   sentence: B.sentence(id: "it_t1_3", language: .italian, dialect: dialect, text: "Ha già bevuto tutto il caffè.", cefr: .b1, ipa: "/a dʒa beˈvu.to ˈtutːo il kafˈfɛ/", lemmas: ["avere", "bere", "caffè"], gloss: "She already drank all the coffee."), axis: .verbTense),
                            B.slot(sceneID: "scn_u4_cafe_pay_bill", conceptKey: "cafe_pay_bill_past", contrastValue: "past_ha_pagato",
                                   sentence: B.sentence(id: "it_t1_4", language: .italian, dialect: dialect, text: "Ha pagato il conto con la carta.", cefr: .b1, ipa: "/a paˈɡa.to il ˈkon.to/", lemmas: ["pagare", "conto"], gloss: "She paid the bill by card."), axis: .verbTense)
                        ]
                    )
                ],
                mastery: b1Mastery
            ),

            ImmersionModule(
                id: "it_imm_b1_polite_conditional", language: .italian, tier: .b1,
                title: "Polite Requests (vorrei / potrebbe)",
                subtitle: "Contrast formal Lei conditional with informal tu",
                contrastAxis: .register, icon: "tram.fill",
                drills: [
                    B.grid(
                        id: "it_b1_r1", language: .italian, dialect: dialect, axis: .register, cefr: .b1, targetIndex: 0,
                        hint: "« Vorrei » è la forma cortese per ordinare al bar.",
                        slots: [
                            B.slot(sceneID: "scn_u4_cafe_order_drink", conceptKey: "cafe_order_formal", contrastValue: "formal_vorrei",
                                   sentence: B.sentence(id: "it_r1_1", language: .italian, dialect: dialect, text: "Vorrei un espresso e un cornetto, per favore.", cefr: .b1, ipa: "/vorˈrɛj un esˈprɛsːo e un korˈnetːo/", lemmas: ["volere", "caffè"], gloss: "I would like an espresso and a croissant, please."), axis: .register),
                            B.slot(sceneID: "scn_u4_cafe_enter_greet", conceptKey: "cafe_greet_informal", contrastValue: "informal_tu",
                                   sentence: B.sentence(id: "it_r1_2", language: .italian, dialect: dialect, text: "Ciao! Prendi un caffè con me?", cefr: .b1, ipa: "/ˈtʃa.o ˈprɛn.di un kafˈfɛ/", lemmas: ["prendere", "caffè"], gloss: "Hi! Are you having a coffee with me?"), axis: .register),
                            B.slot(sceneID: "scn_train_ticket", conceptKey: "train_ticket_formal", contrastValue: "formal_potrebbe",
                                   sentence: B.sentence(id: "it_r1_3", language: .italian, dialect: dialect, text: "Potrebbe cambiare il mio biglietto del treno?", cefr: .b1, ipa: "/poˈtrɛbːe kamˈbja.re il ˈmi.o biʎˈʎetːo/", lemmas: ["potere", "biglietto", "treno"], gloss: "Could you change my train ticket?"), axis: .register),
                            B.slot(sceneID: "scn_u4_cafe_pay_bill", conceptKey: "cafe_bill_formal", contrastValue: "formal_conto",
                                   sentence: B.sentence(id: "it_r1_4", language: .italian, dialect: dialect, text: "Mi porterebbe il conto, per cortesia?", cefr: .b1, ipa: "/mi por.teˈrɛbːe il ˈkon.to/", lemmas: ["portare", "conto"], gloss: "Would you bring me the bill, please?"), axis: .register)
                        ]
                    )
                ],
                mastery: b1Mastery
            ),

            // MARK: B2
            ImmersionModule(
                id: "it_imm_b2_congiuntivo", language: .italian, tier: .b2,
                title: "Congiuntivo & Opinions",
                subtitle: "Contrast penso che + congiuntivo against indicative certainty",
                contrastAxis: .verbTense, icon: "crown.fill",
                drills: [
                    B.grid(
                        id: "it_b2_s1", language: .italian, dialect: dialect, axis: .verbTense, cefr: .b2, targetIndex: 0,
                        hint: "« Penso che » e « benché » richiedono il congiuntivo (sia).",
                        slots: [
                            B.slot(sceneID: "scn_film_debate", conceptKey: "film_debate_congiuntivo", contrastValue: "congiuntivo_sia",
                                   sentence: B.sentence(id: "it_s1_1", language: .italian, dialect: dialect, text: "Penso che questo film sia davvero brillante.", cefr: .b2, ipa: "/ˈpɛn.so ke ˈkwes.to film ˈsi.a brilˈlan.te/", lemmas: ["pensare", "film", "essere"], gloss: "I think this film is truly brilliant."), axis: .verbTense),
                            B.slot(sceneID: "scn_train_station", conceptKey: "train_indicative", contrastValue: "indicative_parte",
                                   sentence: B.sentence(id: "it_s1_2", language: .italian, dialect: dialect, text: "So che il treno parte dal binario tre.", cefr: .b2, ipa: "/sɔ ke il ˈtrɛ.no ˈpar.te/", lemmas: ["sapere", "treno", "partire"], gloss: "I know the train leaves from platform three."), axis: .verbTense),
                            B.slot(sceneID: "scn_restaurant_complaint", conceptKey: "restaurant_benche", contrastValue: "congiuntivo_benche",
                                   sentence: B.sentence(id: "it_s1_3", language: .italian, dialect: dialect, text: "Benché il piatto sia ottimo, è tiepido.", cefr: .b2, ipa: "/beŋˈke il ˈpjatːo ˈsi.a ˈɔtːi.mo/", lemmas: ["benché", "piatto", "essere"], gloss: "Although the dish is great, it is lukewarm."), axis: .verbTense),
                            B.slot(sceneID: "scn_office_meeting", conceptKey: "office_bisogna", contrastValue: "congiuntivo_finisca",
                                   sentence: B.sentence(id: "it_s1_4", language: .italian, dialect: dialect, text: "Bisogna che finiamo la relazione oggi.", cefr: .b2, ipa: "/biˈzoɲ.ɲa ke fiˈnja.mo/", lemmas: ["finire", "relazione"], gloss: "We need to finish the report today."), axis: .verbTense)
                        ]
                    )
                ],
                mastery: b2Mastery
            ),

            ImmersionModule(
                id: "it_imm_b2_formal_lei", language: .italian, tier: .b2,
                title: "Formal Lei vs. Informal Tu",
                subtitle: "Navigate workplace & hospitality register smoothly",
                contrastAxis: .register, icon: "briefcase.fill",
                drills: [
                    B.grid(
                        id: "it_b2_r1", language: .italian, dialect: dialect, axis: .register, cefr: .b2, targetIndex: 1,
                        hint: "Nel registro formale usiamo « Lei » e il verbo alla 3ª persona.",
                        slots: [
                            B.slot(sceneID: "scn_cafe_informal", conceptKey: "cafe_informal", contrastValue: "informal_tu",
                                   sentence: B.sentence(id: "it_b2r_1", language: .italian, dialect: dialect, text: "Ci vediamo al bar verso le otto?", cefr: .b2, ipa: "/tʃi veˈdja.mo al bar ˈvɛr.so le ˈɔtːo/", lemmas: ["vedere", "bar"], gloss: "Shall we meet at the bar around eight?"), axis: .register),
                            B.slot(sceneID: "scn_office_formal", conceptKey: "office_formal", contrastValue: "formal_lei",
                                   sentence: B.sentence(id: "it_b2r_2", language: .italian, dialect: dialect, text: "Potrebbe confermare l'orario della riunione?", cefr: .b2, ipa: "/poˈtrɛbːe koɱ.ferˈma.re l‿oˈra.rjo/", lemmas: ["potere", "confermare", "riunione"], gloss: "Could you confirm the meeting time?"), axis: .register),
                            B.slot(sceneID: "scn_restaurant_formal", conceptKey: "restaurant_diplomatic", contrastValue: "formal_scusi",
                                   sentence: B.sentence(id: "it_b2r_3", language: .italian, dialect: dialect, text: "Mi scusi, temo ci sia un errore sul conto.", cefr: .b2, ipa: "/mi ˈsku.zi ˈtɛ.mo tʃi ˈsi.a un erˈro.re/", lemmas: ["scusare", "errore", "conto"], gloss: "Excuse me, I'm afraid there's a mistake on the bill."), axis: .register),
                            B.slot(sceneID: "scn_book_review", conceptKey: "book_casual", contrastValue: "informal_opinion",
                                   sentence: B.sentence(id: "it_b2r_4", language: .italian, dialect: dialect, text: "Sinceramente, questo romanzo mi ha colpito.", cefr: .b2, ipa: "/sin.tʃe.raˈmen.te ˈkwes.to roˈman.dzo/", lemmas: ["romanzo", "colpire"], gloss: "Honestly, this novel struck me."), axis: .register)
                        ]
                    )
                ],
                mastery: b2Mastery
            )
        ]
    }

    static func phonemeModules(dialect: EFIGSDialect = .itIT) -> [PhonemeModule] {
        [
            PhonemeModule(
                id: "it_pho_a1_geminate_ll", language: .italian, tier: .a1,
                title: "Geminate /lː/ vs. Singleton /l/",
                subtitle: "Hold double-L ≥ 1.65× longer to separate palla from pala",
                targetIPABadge: "/lː/ vs /l/", contrastPair: "palla /ˈpalːa/ · pala /ˈpa.la/",
                articulationFocus: "Keep the tongue tip anchored against the alveolar ridge for a distinct beat before releasing.",
                icon: "timer",
                sentences: [
                    B.sentence(id: "it_p_a1_1", language: .italian, dialect: dialect, text: "La palla è rossa.", cefr: .a1, ipa: "/la ˈpalːa ɛ ˈrosːa/", lemmas: ["palla", "rosso"], gloss: "The ball is red."),
                    B.sentence(id: "it_p_a1_2", language: .italian, dialect: dialect, text: "La pala è bella e nuova.", cefr: .a1, ipa: "/la ˈpa.la ɛ ˈbɛlːa/", lemmas: ["pala", "bello"], gloss: "The shovel is nice and new.")
                ]
            ),
            PhonemeModule(
                id: "it_pho_a1_pure_vowels", language: .italian, tier: .a1,
                title: "Pure Unstressed Vowels",
                subtitle: "Keep final /a, e, i, o/ crisp without English schwa reduction",
                targetIPABadge: "/a · e · i · o/", contrastPair: "mela · mele · libro · libri",
                articulationFocus: "Final vowels carry gender and number; never relax them into /ə/.",
                icon: "waveform",
                sentences: [
                    B.sentence(id: "it_p_a1_3", language: .italian, dialect: dialect, text: "La donna mangia una mela.", cefr: .a1, ipa: "/la ˈdɔnːa ˈman.dʒa ˈu.na ˈme.la/", lemmas: ["donna", "mangiare", "mela"], gloss: "The woman eats an apple."),
                    B.sentence(id: "it_p_a1_4", language: .italian, dialect: dialect, text: "Il libro bianco è nuovo.", cefr: .a1, ipa: "/il ˈli.bro ˈbjan.ko ɛ ˈnwɔ.vo/", lemmas: ["libro", "bianco"], gloss: "The white book is new.")
                ]
            ),
            PhonemeModule(
                id: "it_pho_a2_geminate_stops", language: .italian, tier: .a2,
                title: "Geminate Stops /tː, kː, pː/",
                subtitle: "Sustain silent closure before burst in caffè, tazza, gatto, acqua",
                targetIPABadge: "/tː · kː/", contrastPair: "fatto /ˈfatːo/ · fato /ˈfa.to/",
                articulationFocus: "Double stops are heard through a longer silent hold before release.",
                icon: "pause.circle.fill",
                sentences: [
                    B.sentence(id: "it_p_a2_1", language: .italian, dialect: dialect, text: "Il gatto dorme sotto il tavolo.", cefr: .a2, ipa: "/il ˈɡatːo ˈdɔr.me ˈsotːo il ˈta.vo.lo/", lemmas: ["gatto", "sotto"], gloss: "The cat sleeps under the table."),
                    B.sentence(id: "it_p_a2_2", language: .italian, dialect: dialect, text: "Un caffè nella tazza bianca.", cefr: .a2, ipa: "/uŋ kafˈfɛ ˈnelːa ˈtatːsa ˈbjan.ka/", lemmas: ["caffè", "tazza"], gloss: "A coffee in the white cup.")
                ]
            ),
            PhonemeModule(
                id: "it_pho_a2_palatal_gli_gn", language: .italian, tier: .a2,
                title: "Palatals /ʎ/ (gli) & /ɲ/ (gn)",
                subtitle: "Press tongue blade flat against the hard palate",
                targetIPABadge: "/ʎ · ɲ/", contrastPair: "gli /ʎi/ · biglietto · ogni",
                articulationFocus: "Keep the tongue tip down behind the lower teeth while raising the middle of the tongue.",
                icon: "mouth.fill",
                sentences: [
                    B.sentence(id: "it_p_a2_3", language: .italian, dialect: dialect, text: "Gli amici prendono il biglietto.", cefr: .a2, ipa: "/ʎi aˈmi.tʃi ˈprɛn.do.no il biʎˈʎetːo/", lemmas: ["amico", "biglietto"], gloss: "The friends take the ticket."),
                    B.sentence(id: "it_p_a2_4", language: .italian, dialect: dialect, text: "Ogni mattina bevo un caffè.", cefr: .a2, ipa: "/ˈoɲːi matˈti.na ˈbe.vo uŋ kafˈfɛ/", lemmas: ["mattina", "bere", "caffè"], gloss: "Every morning I drink a coffee.")
                ]
            ),
            PhonemeModule(
                id: "it_pho_b1_trill_r", language: .italian, tier: .b1,
                title: "Alveolar Tap /ɾ/ & Trill /r/",
                subtitle: "Replace English /ɹ/ with crisp anterior tongue-tip taps & trills",
                targetIPABadge: "/r/ vs /ɾ/", contrastPair: "caro /ˈka.ɾo/ · carro /ˈkarːo/",
                articulationFocus: "Relax the tongue tip right behind the upper teeth and let airflow vibrate it.",
                icon: "wind",
                sentences: [
                    B.sentence(id: "it_p_b1_1", language: .italian, dialect: dialect, text: "Vorrei arrivare a Roma presto.", cefr: .b1, ipa: "/vorˈrɛj ar.riˈva.re a ˈro.ma ˈprɛs.to/", lemmas: ["volere", "arrivare"], gloss: "I would like to arrive in Rome early."),
                    B.sentence(id: "it_p_b1_2", language: .italian, dialect: dialect, text: "Il treno rosso corre rapido.", cefr: .b1, ipa: "/il ˈtrɛ.no ˈrosːo ˈkorːe ˈra.pi.do/", lemmas: ["treno", "rosso"], gloss: "The red train runs fast.")
                ]
            ),
            PhonemeModule(
                id: "it_pho_b1_affricates_c_g", language: .italian, tier: .b1,
                title: "Soft/Hard c, g & /tʃ, dʒ, ts/",
                subtitle: "Contrast cena /ˈtʃe.na/ vs. chiesa and tazza /ˈtatːsa/",
                targetIPABadge: "/tʃ · dʒ · ts/", contrastPair: "cena · gelato · piazza",
                articulationFocus: "Keep 'ch/gh' velar (/k, ɡ/) before i/e and 'ci/gi' palatal (/tʃ, dʒ/).",
                icon: "sparkles",
                sentences: [
                    B.sentence(id: "it_p_b1_3", language: .italian, dialect: dialect, text: "Ci vediamo in piazza per cena.", cefr: .b1, ipa: "/tʃi veˈdja.mo im ˈpjatːsa per ˈtʃe.na/", lemmas: ["vedere", "piazza", "cena"], gloss: "See you in the square for dinner."),
                    B.sentence(id: "it_p_b1_4", language: .italian, dialect: dialect, text: "Mangiamo un gelato al cioccolato.", cefr: .b1, ipa: "/manˈdʒa.mo un dʒeˈla.to al tʃokːoˈla.to/", lemmas: ["mangiare", "gelato"], gloss: "We eat chocolate gelato.")
                ]
            ),
            PhonemeModule(
                id: "it_pho_b2_raddoppiamento", language: .italian, tier: .b2,
                title: "Raddoppiamento Fonosintattico",
                subtitle: "Lengthen initial consonants after stressed monosyllables (è, a, che)",
                targetIPABadge: "è ˈCː", contrastPair: "è vero → /ɛ ˈvːe.ro/",
                articulationFocus: "In natural central/southern Italian, stressed final vowels double the following consonant onset.",
                icon: "link",
                sentences: [
                    B.sentence(id: "it_p_b2_1", language: .italian, dialect: dialect, text: "È davvero buono questo caffè!", cefr: .b2, ipa: "/ɛ dːavˈve.ro ˈbwɔ.no ˈkwes.to kafˈfɛ/", lemmas: ["essere", "buono", "caffè"], gloss: "This coffee is truly good!"),
                    B.sentence(id: "it_p_b2_2", language: .italian, dialect: dialect, text: "Andiamo a casa subito.", cefr: .b2, ipa: "/anˈdja.mo a ˈkːa.za ˈsu.bi.to/", lemmas: ["andare", "casa"], gloss: "Let's go home right away.")
                ]
            ),
            PhonemeModule(
                id: "it_pho_b2_stress_prosody", language: .italian, tier: .b2,
                title: "Antepenultimate Stress & Intonation",
                subtitle: "Distinguish sdrucciole (ˈta.vo.lo, ˈsubito) from penultimate stress",
                targetIPABadge: "ˈσ.σ.σ", contrastPair: "ˈsubito · ˈtavolo · ˈattimo",
                articulationFocus: "Lengthen stressed open syllables smoothly while keeping unstressed vowels crisp.",
                icon: "music.note",
                sentences: [
                    B.sentence(id: "it_p_b2_3", language: .italian, dialect: dialect, text: "Un attimo, controlliamo subito il tavolo.", cefr: .b2, ipa: "/un ˈatːi.mo kon.trolˈlja.mo ˈsu.bi.to il ˈta.vo.lo/", lemmas: ["attimo", "tavolo"], gloss: "One moment, let's check the table right away."),
                    B.sentence(id: "it_p_b2_4", language: .italian, dialect: dialect, text: "La musica classica è magnifica.", cefr: .b2, ipa: "/la ˈmu.zi.ka ˈklasːi.ka ɛ maɲˈɲi.fi.ka/", lemmas: ["musica", "classico"], gloss: "Classical music is magnificent.")
                ]
            )
        ]
    }

    static func roleplayModules(dialect: EFIGSDialect = .itIT) -> [RoleplayModule] {
        let a1 = LearnerMasterySnapshot(language: .italian, cefrLevel: .a1, knownLemmas: ["ciao", "uomo", "donna", "mela", "acqua", "caffè", "grazie", "palla"])
        let a2 = LearnerMasterySnapshot(language: .italian, cefrLevel: .a2, knownLemmas: a1.knownLemmas.union(["rosso", "bianco", "tazza", "cornetto", "conto", "parco", "non"]))
        let b1 = LearnerMasterySnapshot(language: .italian, cefrLevel: .b1, knownLemmas: a2.knownLemmas.union(["vorrei", "treno", "biglietto", "stazione", "binario"]))
        let b2 = LearnerMasterySnapshot(language: .italian, cefrLevel: .b2, knownLemmas: b1.knownLemmas.union(["scusare", "piatto", "film", "riunione", "pensare"]))

        return [
            RoleplayModule(
                id: "it_rp_a1_park", language: .italian, tier: .a1,
                title: "Merenda al Parco", subtitle: "Greet a friend and choose apples or water",
                personaName: "Matteo", objective: "Greet Matteo and pick two items",
                scenarioBrief: "Afternoon break in a sunny park in Florence with fruit and water.",
                openingLine: "Ciao! Ho delle mele rosse e acqua fresca. Vuoi una mela o dell'acqua?",
                validSceneIDs: ["scn_u1_man_eat_apple", "scn_u1_woman_drink_water", "scn_ball_red"],
                starterPrompts: ["Ciao! Voglio una mela rossa, grazie.", "Dell'acqua fresca, per favore!", "La palla è rossa!"],
                mastery: a1, icon: "tree.fill"
            ),
            RoleplayModule(
                id: "it_rp_a1_bar", language: .italian, tier: .a1,
                title: "Al Bar di Milano", subtitle: "Order an espresso and cornetto at the counter",
                personaName: "Giulia", objective: "Order coffee and pastry politely",
                scenarioBrief: "Quick Italian morning breakfast standing at a lively Milan espresso bar.",
                openingLine: "Buongiorno! Cosa prendi stamattina? Un caffè o un cappuccino?",
                validSceneIDs: ["scn_u4_cafe_enter_greet", "scn_u4_cafe_order_drink", "scn_u4_cafe_pay_bill"],
                starterPrompts: ["Buongiorno! Un caffè e un cornetto.", "Un cappuccino, per favore.", "Grazie mille, buona giornata!"],
                mastery: a1, icon: "cup.and.saucer.fill"
            ),
            RoleplayModule(
                id: "it_rp_a2_market", language: .italian, tier: .a2,
                title: "Al Mercato Rionale", subtitle: "Specify colors and decline with non",
                personaName: "Paolo", objective: "Choose green apples and decline red ones",
                scenarioBrief: "Shopping at an open-air market in Bologna.",
                openingLine: "Buongiorno! Oggi ho mele rosse dolcissime. Ne prende un chilo?",
                validSceneIDs: ["scn_u2_apple_red", "scn_u2_apple_green", "scn_u2_man_no_drink"],
                starterPrompts: ["No, non voglio le mele rosse.", "Preferisco le mele verdi.", "Grazie, va benissimo così!"],
                mastery: a2, icon: "basket.fill"
            ),
            RoleplayModule(
                id: "it_rp_a2_cafe_milestone", language: .italian, tier: .a2,
                title: "Pausa Caffè in Piazza", subtitle: "Complete greeting, ordering, chatting, and paying",
                personaName: "Elena", objective: "Order with vorrei and ask for il conto",
                scenarioBrief: "Unit 4 Milestone at a sunlit piazza café in Rome.",
                openingLine: "Buongiorno! Si accomodi pure al tavolo. Che cosa desidera ordinare?",
                validSceneIDs: ["scn_u4_cafe_enter_greet", "scn_u4_cafe_order_drink", "scn_u4_woman_present_coffee", "scn_u4_cafe_pay_bill"],
                starterPrompts: ["Vorrei un caffè nella tazza bianca.", "È buonissimo, grazie!", "Il conto, per favore."],
                mastery: a2, icon: "storefront.fill"
            ),
            RoleplayModule(
                id: "it_rp_b1_station", language: .italian, tier: .b1,
                title: "Cambio Biglietto a Termini", subtitle: "Explain a delay in passato prossimo and exchange tickets",
                personaName: "Addetto Trenitalia", objective: "Rebook onto the next Frecciarossa",
                scenarioBrief: "You missed your high-speed train to Venice and need to exchange your ticket.",
                openingLine: "Buongiorno! Come posso aiutarla oggi allo sportello?",
                validSceneIDs: ["scn_train_station", "scn_train_ticket", "scn_u4_cafe_pay_bill"],
                starterPrompts: ["Ho perso il treno per Venezia.", "Potrebbe cambiare il mio biglietto?", "Da quale binario parte il prossimo?"],
                mastery: b1, icon: "tram.fill"
            ),
            RoleplayModule(
                id: "it_rp_b1_directions", language: .italian, tier: .b1,
                title: "Orientarsi nel Centro", subtitle: "Use articulated prepositions to confirm directions",
                personaName: "Marco", objective: "Find the route through the park to the station",
                scenarioBrief: "Asking a friendly local in Turin how to walk to the station.",
                openingLine: "Ciao! Cerchi la stazione centrale o il parco vicino al fiume?",
                validSceneIDs: ["scn_u3_woman_walk_in_park", "scn_u3_woman_walk_into_park", "scn_train_station"],
                starterPrompts: ["Cerco la stazione centrale.", "Devo passare nel parco?", "Perfetto, grazie mille!"],
                mastery: b1, icon: "map.fill"
            ),
            RoleplayModule(
                id: "it_rp_b2_trattoria", language: .italian, tier: .b2,
                title: "In Trattoria con Eleganza", subtitle: "Address a cold dish and bill mistake using formal Lei",
                personaName: "Cameriere", objective: "Use benché + congiuntivo and polite conditional",
                scenarioBrief: "At a historic trattoria, resolve a lukewarm dish and check a billing error graciously.",
                openingLine: "Buonasera! È tutto di Suo gradimento questa sera?",
                validSceneIDs: ["scn_restaurant_formal", "scn_restaurant_complaint", "scn_u4_cafe_pay_bill"],
                starterPrompts: ["Benché il piatto sia ottimo, è un po' tiepido.", "Potrebbe scaldarlo appena?", "Mi scusi, temo ci sia un errore sul conto."],
                mastery: b2, icon: "fork.knife"
            ),
            RoleplayModule(
                id: "it_rp_b2_cinema", language: .italian, tier: .b2,
                title: "Cineforum a Roma", subtitle: "Discuss a film using congiuntivo (penso che sia…)",
                personaName: "Chiara", objective: "Share a balanced critique and ask for a recommendation",
                scenarioBrief: "After an Italian cinema screening, exchange opinions with Chiara over espresso.",
                openingLine: "Allora, cosa ne pensi del film? A me il finale è sembrato sorprendente.",
                validSceneIDs: ["scn_film_debate", "scn_book_review", "scn_cafe_informal"],
                starterPrompts: ["Penso che il film sia davvero brillante.", "Benché sia lungo, mi ha coinvolto.", "Consigli un altro film italiano?"],
                mastery: b2, icon: "film.fill"
            )
        ]
    }
}
