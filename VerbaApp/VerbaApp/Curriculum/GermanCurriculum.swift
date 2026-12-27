import Foundation
import VerbaCore
import VerbaCurriculum

enum GermanCurriculum {
    private static let B = CurriculumBuilder.self

    static func immersionModules(dialect: EFIGSDialect = .deDE) -> [ImmersionModule] {
        let a1Mastery = LearnerMasterySnapshot(language: .german, cefrLevel: .a1, knownLemmas: ["der", "ein", "mann", "frau", "kind", "apfel", "wasser", "brot", "essen", "trinken"])
        let a2Mastery = LearnerMasterySnapshot(language: .german, cefrLevel: .a2, knownLemmas: a1Mastery.knownLemmas.union(["sie", "gehen", "sein", "in", "auf", "unter", "park", "tisch", "buch", "tasse", "legen", "liegen", "rad"]))
        let b1Mastery = LearnerMasterySnapshot(language: .german, cefrLevel: .b1, knownLemmas: a2Mastery.knownLemmas.union(["kaffee", "mitnehmen", "zug", "fahrkarte", "gestern", "morgen", "möchten"]))
        let b2Mastery = LearnerMasterySnapshot(language: .german, cefrLevel: .b2, knownLemmas: b1Mastery.knownLemmas.union(["termin", "rechnung", "gericht", "meinung", "obwohl", "würden"]))

        return [
            // MARK: A1
            ImmersionModule(
                id: "de_imm_a1_three_genders", language: .german, tier: .a1,
                title: "Three Genders: der / die / das",
                subtitle: "Distinguish masculine, feminine, and neuter nouns visually",
                contrastAxis: .gender, icon: "square.grid.2x2.fill",
                drills: [
                    B.grid(
                        id: "de_a1_g1", language: .german, dialect: dialect, axis: .gender, cefr: .a1, targetIndex: 2,
                        hint: "« Das Kind » und « das Brot » sind Neutrum (grünes Symbol).",
                        slots: [
                            B.slot(sceneID: "scn_u1_man_eat_apple", conceptKey: "man_eat_apple", contrastValue: "masculine_der",
                                   sentence: B.sentence(id: "de_g1_1", language: .german, dialect: dialect, text: "Der Mann isst einen Apfel.", cefr: .a1, ipa: "/deːɐ̯ man ɪst ˈaɪ̯nən ˈapfəl/", lemmas: ["der", "mann", "essen", "ein", "apfel"], gender: .masculine, germanCase: .nominative, gloss: "The man eats an apple."), axis: .gender, colors: ["red"]),
                            B.slot(sceneID: "scn_u1_woman_eat_apple", conceptKey: "woman_eat_apple", contrastValue: "feminine_die",
                                   sentence: B.sentence(id: "de_g1_2", language: .german, dialect: dialect, text: "Die Frau isst einen Apfel.", cefr: .a1, ipa: "/diː fʁaʊ̯ ɪst ˈaɪ̯nən ˈapfəl/", lemmas: ["der", "frau", "essen", "ein", "apfel"], gender: .feminine, germanCase: .nominative, gloss: "The woman eats an apple."), axis: .gender, colors: ["red"]),
                            B.slot(sceneID: "scn_u1_child_eat_bread", conceptKey: "child_eat_bread", contrastValue: "neuter_das",
                                   sentence: B.sentence(id: "de_g1_3", language: .german, dialect: dialect, text: "Das Kind isst das Brot.", cefr: .a1, ipa: "/das kɪnt ɪst das bʁoːt/", lemmas: ["der", "kind", "essen", "brot"], gender: .neuter, germanCase: .nominative, gloss: "The child eats the bread."), axis: .gender),
                            B.slot(sceneID: "scn_u1_children_drink_water", conceptKey: "children_drink_water_plural", contrastValue: "plural_die",
                                   sentence: B.sentence(id: "de_g1_4", language: .german, dialect: dialect, text: "Die Kinder trinken Wasser.", cefr: .a1, ipa: "/diː ˈkɪndɐ ˈtʁɪŋkən ˈvasɐ/", lemmas: ["der", "kind", "trinken", "wasser"], gender: .neuter, germanCase: .nominative, gloss: "The children drink water."), axis: .number)
                        ]
                    )
                ],
                mastery: a1Mastery
            ),

            ImmersionModule(
                id: "de_imm_a1_negation_adjectives", language: .german, tier: .a1,
                title: "Colors, Objects & kein / nicht",
                subtitle: "Practice mixed adjective endings and German negation",
                contrastAxis: .negation, icon: "paintpalette.fill",
                drills: [
                    B.grid(
                        id: "de_a1_n1", language: .german, dialect: dialect, axis: .negation, cefr: .a1, targetIndex: 0,
                        hint: "« Kein » verneint Nomen ohne Artikel (kein Wasser).",
                        slots: [
                            B.slot(sceneID: "scn_u2_man_no_drink", conceptKey: "man_no_drink_water", contrastValue: "negated_kein",
                                   sentence: B.sentence(id: "de_n1_1", language: .german, dialect: dialect, text: "Der Mann trinkt kein Wasser.", cefr: .a1, ipa: "/deːɐ̯ man tʁɪŋkt kaɪ̯n ˈvasɐ/", lemmas: ["der", "mann", "trinken", "kein", "wasser"], gender: .masculine, gloss: "The man drinks no water."), axis: .negation),
                            B.slot(sceneID: "scn_u1_man_drink_water", conceptKey: "man_drink_water", contrastValue: "affirmative",
                                   sentence: B.sentence(id: "de_n1_2", language: .german, dialect: dialect, text: "Der Mann trinkt Wasser.", cefr: .a1, ipa: "/deːɐ̯ man tʁɪŋkt ˈvasɐ/", lemmas: ["der", "mann", "trinken", "wasser"], gender: .masculine, gloss: "The man drinks water."), axis: .negation),
                            B.slot(sceneID: "scn_u2_book_white", conceptKey: "book_white", contrastValue: "neuter_es",
                                   sentence: B.sentence(id: "de_n1_3", language: .german, dialect: dialect, text: "Das ist ein weißes Buch.", cefr: .a1, ipa: "/das ɪst aɪ̯n ˈvaɪ̯səs buːx/", lemmas: ["das", "sein", "ein", "weiß", "buch"], gender: .neuter, gloss: "That is a white book."), axis: .gender),
                            B.slot(sceneID: "scn_u2_cup_white", conceptKey: "cup_white", contrastValue: "feminine_e",
                                   sentence: B.sentence(id: "de_n1_4", language: .german, dialect: dialect, text: "Das ist eine weiße Tasse.", cefr: .a1, ipa: "/das ɪst ˈaɪ̯nə ˈvaɪ̯sə ˈtasə/", lemmas: ["das", "sein", "ein", "weiß", "tasse"], gender: .feminine, gloss: "That is a white cup."), axis: .gender)
                        ]
                    )
                ],
                mastery: a1Mastery
            ),

            // MARK: A2
            ImmersionModule(
                id: "de_imm_a2_wechselpraepositionen", language: .german, tier: .a2,
                title: "Wechselpräpositionen (Akk vs. Dat)",
                subtitle: "Motion into/onto (Accusative) vs. static location (Dative)",
                contrastAxis: .caseMotion, icon: "arrow.right.circle.fill",
                drills: [
                    B.grid(
                        id: "de_a2_c1", language: .german, dialect: dialect, axis: .caseMotion, cefr: .a2, targetIndex: 0,
                        hint: "Wohin? Bewegung → Akkusativ (in den Park). Wo? Ort → Dativ (in dem Park).",
                        slots: [
                            B.slot(sceneID: "scn_park_walk_into", conceptKey: "park_motion_into", contrastValue: "accusative_motion",
                                   sentence: B.sentence(id: "de_c1_1", language: .german, dialect: dialect, text: "Sie geht in den Park.", cefr: .a2, ipa: "/ziː ɡeːt ɪn deːn paʁk/", lemmas: ["sie", "gehen", "in", "der", "park"], axes: [.caseMotion], gender: .masculine, germanCase: .accusative, gloss: "She walks into the park."), axis: .caseMotion),
                            B.slot(sceneID: "scn_park_standing_in", conceptKey: "park_static_in", contrastValue: "dative_location",
                                   sentence: B.sentence(id: "de_c1_2", language: .german, dialect: dialect, text: "Sie ist in dem Park.", cefr: .a2, ipa: "/ziː ɪst ɪn deːm paʁk/", lemmas: ["sie", "sein", "in", "der", "park"], axes: [.caseMotion], gender: .masculine, germanCase: .dative, gloss: "She is in the park."), axis: .caseMotion),
                            B.slot(sceneID: "scn_u3_man_put_book_on_table", conceptKey: "put_book_on_table_motion", contrastValue: "accusative_legen",
                                   sentence: B.sentence(id: "de_c1_3", language: .german, dialect: dialect, text: "Er legt das Buch auf den Tisch.", cefr: .a2, ipa: "/eːɐ̯ leːkt das buːx aʊ̯f deːn tɪʃ/", lemmas: ["er", "legen", "buch", "auf", "tisch"], axes: [.caseMotion], gender: .masculine, germanCase: .accusative, gloss: "He puts the book onto the table."), axis: .caseMotion),
                            B.slot(sceneID: "scn_u3_book_on_table", conceptKey: "book_on_table_static", contrastValue: "dative_liegen",
                                   sentence: B.sentence(id: "de_c1_4", language: .german, dialect: dialect, text: "Das Buch liegt auf dem Tisch.", cefr: .a2, ipa: "/das buːx liːkt aʊ̯f deːm tɪʃ/", lemmas: ["der", "buch", "liegen", "auf", "tisch"], axes: [.caseMotion], gender: .neuter, germanCase: .dative, gloss: "The book lies on the table."), axis: .caseMotion)
                        ]
                    ),
                    B.grid(
                        id: "de_a2_c2", language: .german, dialect: dialect, axis: .preposition, cefr: .a2, targetIndex: 2,
                        hint: "« Unter dem Tisch » = Dativ (statischer Ort).",
                        slots: [
                            B.slot(sceneID: "scn_coffee_cup_desk", conceptKey: "cup_on_table", contrastValue: "on_table_dat",
                                   sentence: B.sentence(id: "de_c2_1", language: .german, dialect: dialect, text: "Die Tasse steht auf dem Tisch.", cefr: .a2, ipa: "/diː ˈtasə ʃteːt aʊ̯f deːm tɪʃ/", lemmas: ["tasse", "stehen", "auf", "tisch"], gender: .feminine, germanCase: .dative, gloss: "The cup stands on the table."), axis: .preposition),
                            B.slot(sceneID: "scn_u3_book_on_table", conceptKey: "book_on_table_static", contrastValue: "book_on_dat",
                                   sentence: B.sentence(id: "de_c2_2", language: .german, dialect: dialect, text: "Das Buch liegt auf dem Tisch.", cefr: .a2, ipa: "/das buːx liːkt aʊ̯f deːm tɪʃ/", lemmas: ["buch", "liegen", "auf", "tisch"], gender: .neuter, germanCase: .dative, gloss: "The book lies on the table."), axis: .preposition),
                            B.slot(sceneID: "scn_u3_cat_under_table", conceptKey: "cat_under_table_static", contrastValue: "under_table_dat",
                                   sentence: B.sentence(id: "de_c2_3", language: .german, dialect: dialect, text: "Die Katze schläft unter dem Tisch.", cefr: .a2, ipa: "/diː ˈkatsə ʃlɛːft ˈʊntɐ deːm tɪʃ/", lemmas: ["katze", "schlafen", "unter", "tisch"], gender: .feminine, germanCase: .dative, gloss: "The cat sleeps under the table."), axis: .preposition),
                            B.slot(sceneID: "scn_rad_neuter", conceptKey: "bike_wheel_neuter", contrastValue: "neuter_rad",
                                   sentence: B.sentence(id: "de_c2_4", language: .german, dialect: dialect, text: "Das Rad steht neben dem Haus.", cefr: .a2, ipa: "/das ʁaːt ʃteːt ˈneːbən deːm haʊ̯s/", lemmas: ["rad", "stehen", "haus"], gender: .neuter, germanCase: .dative, gloss: "The bike stands next to the house."), axis: .preposition)
                        ]
                    )
                ],
                mastery: a2Mastery
            ),

            ImmersionModule(
                id: "de_imm_a2_separable_verbs", language: .german, tier: .a2,
                title: "Separable Verb Brackets",
                subtitle: "Spot V2 stem + clause-final prefix (nehme … mit, kaufe … ein)",
                contrastAxis: .verbTense, icon: "arrow.left.and.right",
                drills: [
                    B.grid(
                        id: "de_a2_sv1", language: .german, dialect: dialect, axis: .verbTense, cefr: .a2, targetIndex: 0,
                        hint: "Bei « mitnehmen » wandert « mit » ans Satzende.",
                        slots: [
                            B.slot(sceneID: "scn_u4_cafe_order_drink", conceptKey: "cafe_coffee_takeaway", contrastValue: "mitnehmen_bracket",
                                   sentence: B.sentence(id: "de_sv_1", language: .german, dialect: dialect, text: "Ich nehme den Kaffee mit.", cefr: .a2, ipa: "/ɪç ˈneːmə deːn ˈkafe mɪt/", lemmas: ["ich", "mitnehmen", "kaffee"], gender: .masculine, germanCase: .accusative, gloss: "I am taking the coffee to go."), axis: .verbTense),
                            B.slot(sceneID: "scn_u4_woman_present_coffee", conceptKey: "woman_present_coffee", contrastValue: "trinken_here",
                                   sentence: B.sentence(id: "de_sv_2", language: .german, dialect: dialect, text: "Sie trinkt den Kaffee hier.", cefr: .a2, ipa: "/ziː tʁɪŋkt deːn ˈkafe hiːɐ̯/", lemmas: ["sie", "trinken", "kaffee"], gender: .masculine, gloss: "She drinks the coffee here."), axis: .verbTense),
                            B.slot(sceneID: "scn_market_shop", conceptKey: "market_einkaufen", contrastValue: "einkaufen_bracket",
                                   sentence: B.sentence(id: "de_sv_3", language: .german, dialect: dialect, text: "Wir kaufen heute im Markt ein.", cefr: .a2, ipa: "/viːɐ̯ ˈkaʊ̯fən ˈhɔʏ̯tə ɪm maʁkt aɪ̯n/", lemmas: ["wir", "einkaufen", "markt"], gloss: "We are shopping at the market today."), axis: .verbTense),
                            B.slot(sceneID: "scn_train_station", conceptKey: "train_abfahren", contrastValue: "abfahren_bracket",
                                   sentence: B.sentence(id: "de_sv_4", language: .german, dialect: dialect, text: "Der Zug fährt um acht Uhr ab.", cefr: .a2, ipa: "/deːɐ̯ tsuːk fɛːɐ̯t ʊm axt uːɐ̯ ap/", lemmas: ["zug", "abfahren"], gender: .masculine, gloss: "The train departs at eight o'clock."), axis: .verbTense)
                        ]
                    )
                ],
                mastery: a2Mastery
            ),

            // MARK: B1
            ImmersionModule(
                id: "de_imm_b1_perfekt_bracket", language: .german, tier: .b1,
                title: "Perfekt: haben vs. sein",
                subtitle: "Contrast motion verbs (ist gegangen) with transitive verbs (hat getrunken)",
                contrastAxis: .verbTense, icon: "clock.arrow.circlepath",
                drills: [
                    B.grid(
                        id: "de_b1_p1", language: .german, dialect: dialect, axis: .verbTense, cefr: .b1, targetIndex: 1,
                        hint: "Bewegung nutzt « sein » (ist gegangen), Trinken nutzt « haben » (hat getrunken).",
                        slots: [
                            B.slot(sceneID: "scn_u4_woman_future_coffee", conceptKey: "woman_future_coffee", contrastValue: "future_wird",
                                   sentence: B.sentence(id: "de_bp_1", language: .german, dialect: dialect, text: "Sie wird gleich Kaffee trinken.", cefr: .b1, ipa: "/ziː vɪʁt ɡlaɪ̯ç ˈkafe ˈtʁɪŋkən/", lemmas: ["sie", "werden", "kaffee", "trinken"], gloss: "She will drink coffee soon."), axis: .verbTense),
                            B.slot(sceneID: "scn_u4_woman_past_coffee", conceptKey: "woman_past_coffee", contrastValue: "perfekt_haben",
                                   sentence: B.sentence(id: "de_bp_2", language: .german, dialect: dialect, text: "Sie hat den Kaffee schon getrunken.", cefr: .b1, ipa: "/ziː hat deːn ˈkafe ʃoːn ɡəˈtʁʊŋkən/", lemmas: ["sie", "haben", "kaffee", "trinken"], gloss: "She already drank the coffee."), axis: .verbTense),
                            B.slot(sceneID: "scn_u3_woman_walk_into_park", conceptKey: "park_past_motion", contrastValue: "perfekt_sein",
                                   sentence: B.sentence(id: "de_bp_3", language: .german, dialect: dialect, text: "Sie ist in den Park gegangen.", cefr: .b1, ipa: "/ziː ɪst ɪn deːn paʁk ɡəˈɡaŋən/", lemmas: ["sie", "sein", "park", "gehen"], gloss: "She walked into the park."), axis: .verbTense),
                            B.slot(sceneID: "scn_u4_cafe_pay_bill", conceptKey: "cafe_past_pay", contrastValue: "perfekt_bezahlt",
                                   sentence: B.sentence(id: "de_bp_4", language: .german, dialect: dialect, text: "Sie hat die Rechnung bezahlt.", cefr: .b1, ipa: "/ziː hat diː ˈʁɛçnʊŋ bəˈtsaːlt/", lemmas: ["sie", "rechnung", "bezahlen"], gender: .feminine, gloss: "She paid the bill."), axis: .verbTense)
                        ]
                    )
                ],
                mastery: b1Mastery
            ),

            ImmersionModule(
                id: "de_imm_b1_subordinate_clauses", language: .german, tier: .b1,
                title: "Subordinate Clauses (weil / dass)",
                subtitle: "Move the finite verb to the final position in Nebensätze",
                contrastAxis: .verbTense, icon: "arrow.turn.down.right",
                drills: [
                    B.grid(
                        id: "de_b1_sub1", language: .german, dialect: dialect, axis: .verbTense, cefr: .b1, targetIndex: 0,
                        hint: "Nach « weil » steht das konjugierte Verb ganz am Ende.",
                        slots: [
                            B.slot(sceneID: "scn_weather_rain", conceptKey: "weather_rain_cafe", contrastValue: "weil_verb_final",
                                   sentence: B.sentence(id: "de_sub_1", language: .german, dialect: dialect, text: "Wir bleiben im Café, weil es regnet.", cefr: .b1, ipa: "/viːɐ̯ ˈblaɪ̯bən ɪm ˈkafe vaɪ̯l ɛs ˈʁeːɡnət/", lemmas: ["wir", "bleiben", "café", "regnen"], gloss: "We stay in the café because it is raining."), axis: .verbTense),
                            B.slot(sceneID: "scn_train_station", conceptKey: "train_dass_clause", contrastValue: "dass_verb_final",
                                   sentence: B.sentence(id: "de_sub_2", language: .german, dialect: dialect, text: "Ich hoffe, dass der Zug pünktlich kommt.", cefr: .b1, ipa: "/ɪç ˈhɔfə das deːɐ̯ tsuːk ˈpʏŋktlɪç kɔmt/", lemmas: ["hoffen", "zug", "kommen"], gloss: "I hope that the train arrives on time."), axis: .verbTense),
                            B.slot(sceneID: "scn_u3_woman_walk_in_park", conceptKey: "weather_sun_park", contrastValue: "wenn_clause",
                                   sentence: B.sentence(id: "de_sub_3", language: .german, dialect: dialect, text: "Wenn die Sonne scheint, gehen wir spazieren.", cefr: .b1, ipa: "/vɛn diː ˈzɔnə ʃaɪ̯nt ˈɡeːən viːɐ̯ ʃpaˈtsiːʁən/", lemmas: ["sonne", "scheinen", "gehen"], gloss: "When the sun shines, we go for a walk."), axis: .verbTense),
                            B.slot(sceneID: "scn_u4_cafe_order_drink", conceptKey: "cafe_ob_clause", contrastValue: "ob_clause",
                                   sentence: B.sentence(id: "de_sub_4", language: .german, dialect: dialect, text: "Ich frage, ob es noch Brot gibt.", cefr: .b1, ipa: "/ɪç ˈfʁaːɡə ɔp ɛs nɔx bʁoːt ɡiːpt/", lemmas: ["fragen", "brot", "geben"], gloss: "I ask whether there is still bread."), axis: .verbTense)
                        ]
                    )
                ],
                mastery: b1Mastery
            ),

            // MARK: B2
            ImmersionModule(
                id: "de_imm_b2_konjunktiv2", language: .german, tier: .b2,
                title: "Konjunktiv II & Diplomacy",
                subtitle: "Use könnten / hätten / würden for polite negotiation and hypotheticals",
                contrastAxis: .register, icon: "crown.fill",
                drills: [
                    B.grid(
                        id: "de_b2_k1", language: .german, dialect: dialect, axis: .register, cefr: .b2, targetIndex: 0,
                        hint: "Konjunktiv II (« Könnten Sie… ») macht Bitten höflich und diplomatisch.",
                        slots: [
                            B.slot(sceneID: "scn_office_meeting", conceptKey: "office_formal_konjunktiv", contrastValue: "formal_koennten",
                                   sentence: B.sentence(id: "de_k_1", language: .german, dialect: dialect, text: "Könnten wir den Termin auf Freitag verschieben?", cefr: .b2, ipa: "/ˈkœntən viːɐ̯ deːn tɛʁˈmiːn fɛɐ̯ˈʃiːbən/", lemmas: ["können", "termin", "verschieben"], gloss: "Could we move the appointment to Friday?"), axis: .register),
                            B.slot(sceneID: "scn_restaurant_complaint", conceptKey: "restaurant_formal_haette", contrastValue: "formal_haette",
                                   sentence: B.sentence(id: "de_k_2", language: .german, dialect: dialect, text: "Ich hätte eine Frage zur Rechnung.", cefr: .b2, ipa: "/ɪç ˈhɛtə ˈaɪ̯nə ˈfʁaːɡə tsuːɐ̯ ˈʁɛçnʊŋ/", lemmas: ["haben", "frage", "rechnung"], gloss: "I would have a question regarding the bill."), axis: .register),
                            B.slot(sceneID: "scn_cafe_informal", conceptKey: "cafe_informal_du", contrastValue: "informal_direct",
                                   sentence: B.sentence(id: "de_k_3", language: .german, dialect: dialect, text: "Kommst du morgen mit ins Kino?", cefr: .b2, ipa: "/kɔmst duː ˈmɔʁɡən mɪt ɪns ˈkiːno/", lemmas: ["kommen", "kino"], gloss: "Are you coming to the cinema tomorrow?"), axis: .register),
                            B.slot(sceneID: "scn_train_ticket", conceptKey: "train_hypothetical", contrastValue: "hypothetical_waere",
                                   sentence: B.sentence(id: "de_k_4", language: .german, dialect: dialect, text: "Wenn der Zug früher wäre, hätten wir Zeit.", cefr: .b2, ipa: "/vɛn deːɐ̯ tsuːk ˈfʁyːɐ̯ ˈvɛːʁə ˈhɛtən viːɐ̯ tsaɪ̯t/", lemmas: ["zug", "sein", "haben", "zeit"], gloss: "If the train were earlier, we would have time."), axis: .register)
                        ]
                    )
                ],
                mastery: b2Mastery
            ),

            ImmersionModule(
                id: "de_imm_b2_genitive_passive", language: .german, tier: .b2,
                title: "Genitive Prepositions & Passive",
                subtitle: "Master trotz / während + Genitive and Vorgangspassiv",
                contrastAxis: .caseMotion, icon: "briefcase.fill",
                drills: [
                    B.grid(
                        id: "de_b2_gp1", language: .german, dialect: dialect, axis: .caseMotion, cefr: .b2, targetIndex: 1,
                        hint: "« Trotz » verlangt den Genitiv: trotz des Regens.",
                        slots: [
                            B.slot(sceneID: "scn_office_meeting", conceptKey: "office_passive", contrastValue: "passive_wird",
                                   sentence: B.sentence(id: "de_gp_1", language: .german, dialect: dialect, text: "Der Bericht wird heute noch geprüft.", cefr: .b2, ipa: "/deːɐ̯ bəˈʁɪçt vɪʁt ˈhɔʏ̯tə nɔx ɡəˈpʁyːft/", lemmas: ["bericht", "werden", "prüfen"], gender: .masculine, gloss: "The report is still being reviewed today."), axis: .caseMotion),
                            B.slot(sceneID: "scn_weather_rain", conceptKey: "weather_rain_genitive", contrastValue: "genitive_trotz",
                                   sentence: B.sentence(id: "de_gp_2", language: .german, dialect: dialect, text: "Trotz des Regens gehen wir in den Park.", cefr: .b2, ipa: "/tʁɔts dɛs ˈʁeːɡəns ˈɡeːən viːɐ̯ ɪn deːn paʁk/", lemmas: ["trotz", "regen", "gehen", "park"], germanCase: .genitive, gloss: "Despite the rain we walk into the park."), axis: .caseMotion),
                            B.slot(sceneID: "scn_film_debate", conceptKey: "film_waehrend_genitive", contrastValue: "genitive_waehrend",
                                   sentence: B.sentence(id: "de_gp_3", language: .german, dialect: dialect, text: "Während des Films blieb der Saal still.", cefr: .b2, ipa: "/ˈvɛːʁənt dɛs fɪlms bliːp deːɐ̯ zaːl ʃtɪl/", lemmas: ["während", "film", "bleiben"], germanCase: .genitive, gloss: "During the film the hall stayed quiet."), axis: .caseMotion),
                            B.slot(sceneID: "scn_restaurant_formal", conceptKey: "restaurant_passive", contrastValue: "passive_serviert",
                                   sentence: B.sentence(id: "de_gp_4", language: .german, dialect: dialect, text: "Das Abendessen wird frisch serviert.", cefr: .b2, ipa: "/das ˈaːbəntˌʔɛsən vɪʁt fʁɪʃ zɛʁˈviːɐ̯t/", lemmas: ["abendessen", "servieren"], gender: .neuter, gloss: "Dinner is served fresh."), axis: .caseMotion)
                        ]
                    )
                ],
                mastery: b2Mastery
            )
        ]
    }

    static func phonemeModules(dialect: EFIGSDialect = .deDE) -> [PhonemeModule] {
        [
            PhonemeModule(
                id: "de_pho_a1_final_devoicing", language: .german, tier: .a1,
                title: "Final Devoicing (Auslautverhärtung)",
                subtitle: "Devoice final b/d/g cleanly to /p, t, k/ (Kind, Brot, Rad)",
                targetIPABadge: "d → /t/", contrastPair: "Rad /ʁaːt/ · Kind /kɪnt/",
                articulationFocus: "Stop vocal-fold vibration completely on syllable-final voiced obstruents.",
                icon: "waveform",
                sentences: [
                    B.sentence(id: "de_p_a1_1", language: .german, dialect: dialect, text: "Das Kind isst das Brot.", cefr: .a1, ipa: "/das kɪnt ɪst das bʁoːt/", lemmas: ["kind", "essen", "brot"], gloss: "The child eats the bread."),
                    B.sentence(id: "de_p_a1_2", language: .german, dialect: dialect, text: "Das Rad steht am Wald.", cefr: .a1, ipa: "/das ʁaːt ʃteːt am valt/", lemmas: ["rad", "stehen", "wald"], gloss: "The bike stands by the forest.")
                ]
            ),
            PhonemeModule(
                id: "de_pho_a1_ich_ach", language: .german, tier: .a1,
                title: "Ich-Laut /ç/ vs. Ach-Laut /x/",
                subtitle: "Front palatal /ç/ after i/e/ü vs. back velar /x/ after a/o/u",
                targetIPABadge: "/ç/ vs /x/", contrastPair: "ich /ɪç/ · Buch /buːx/",
                articulationFocus: "For /ç/, whisper the start of 'huge' with unrounded lips; for /x/, narrow the velum after back vowels.",
                icon: "mouth.fill",
                sentences: [
                    B.sentence(id: "de_p_a1_3", language: .german, dialect: dialect, text: "Ich lese das Buch heute noch.", cefr: .a1, ipa: "/ɪç ˈleːzə das buːx ˈhɔʏ̯tə nɔx/", lemmas: ["ich", "lesen", "buch"], gloss: "I am still reading the book today."),
                    B.sentence(id: "de_p_a1_4", language: .german, dialect: dialect, text: "Ich möchte ein leichtes Gericht.", cefr: .a1, ipa: "/ɪç ˈmœçtə aɪ̯n ˈlaɪ̯çtəs ɡəˈʁɪçt/", lemmas: ["ich", "möchten", "gericht"], gloss: "I would like a light dish.")
                ]
            ),
            PhonemeModule(
                id: "de_pho_a2_vowel_length", language: .german, tier: .a2,
                title: "Vowel Length Duration (Staat / Stadt)",
                subtitle: "Sustain tense long vowels ≥ 1.6× longer than lax short vowels",
                targetIPABadge: "/aː/ vs /a/", contrastPair: "Staat /ʃtaːt/ · Stadt /ʃtat/",
                articulationFocus: "Pair duration with quality: long vowels stay tense and steady; short vowels clip crisply into the consonant.",
                icon: "timer",
                sentences: [
                    B.sentence(id: "de_p_a2_1", language: .german, dialect: dialect, text: "Sie geht in den Park.", cefr: .a2, ipa: "/ziː ɡeːt ɪn deːn paʁk/", lemmas: ["sie", "gehen", "in", "der", "park"], gloss: "She walks into the park."),
                    B.sentence(id: "de_p_a2_2", language: .german, dialect: dialect, text: "Die Stadt liegt im Staat.", cefr: .a2, ipa: "/diː ʃtat liːkt ɪm ʃtaːt/", lemmas: ["stadt", "liegen", "staat"], gloss: "The city lies in the state.")
                ]
            ),
            PhonemeModule(
                id: "de_pho_a2_umlauts", language: .german, tier: .a2,
                title: "Front Rounded Umlauts /yː, øː/",
                subtitle: "Contrast Tür /tyːɐ̯/ against Tour /tuːɐ̯/ and schön /ʃøːn/",
                targetIPABadge: "/yː · øː/", contrastPair: "Tür /tyːɐ̯/ · Tour /tuːɐ̯/",
                articulationFocus: "Hold tense /iː/ or /eː/ tongue position while projecting tightly rounded lips.",
                icon: "circle.lefthalf.filled",
                sentences: [
                    B.sentence(id: "de_p_a2_3", language: .german, dialect: dialect, text: "Die grüne Tür ist schön.", cefr: .a2, ipa: "/diː ˈɡʁyːnə tyːɐ̯ ɪst ʃøːn/", lemmas: ["grün", "tür", "schön"], gloss: "The green door is pretty."),
                    B.sentence(id: "de_p_a2_4", language: .german, dialect: dialect, text: "Fünf Bücher liegen drüben.", cefr: .a2, ipa: "/fʏnf ˈbyːçɐ ˈliːɡən ˈdʁyːbən/", lemmas: ["fünf", "buch", "liegen"], gloss: "Five books lie over there.")
                ]
            ),
            PhonemeModule(
                id: "de_pho_b1_glottal_onset", language: .german, tier: .b1,
                title: "Glottal Stop Onsets /ʔ/ & Prefixes",
                subtitle: "Separate vowel-initial stems and separable prefixes cleanly",
                targetIPABadge: "/ʔ/", contrastPair: "ein‿Apfel → /ʔaɪ̯n ʔapfəl/",
                articulationFocus: "Unlike French liaison, German inserts a crisp glottal onset before stressed initial vowels.",
                icon: "bolt.fill",
                sentences: [
                    B.sentence(id: "de_p_b1_1", language: .german, dialect: dialect, text: "Ein Apfel am Abend ist gesund.", cefr: .b1, ipa: "/ʔaɪ̯n ˈʔapfəl ʔam ˈʔaːbənt ɪst ɡəˈzʊnt/", lemmas: ["apfel", "abend", "gesund"], gloss: "An apple in the evening is healthy."),
                    B.sentence(id: "de_p_b1_2", language: .german, dialect: dialect, text: "Wir kaufen ein und essen auswärts.", cefr: .b1, ipa: "/viːɐ̯ ˈkaʊ̯fən ʔaɪ̯n ʔʊnt ˈʔɛsən ˈʔaʊ̯svɛʁts/", lemmas: ["einkaufen", "essen"], gloss: "We shop and eat out.")
                ]
            ),
            PhonemeModule(
                id: "de_pho_b1_affricates", language: .german, tier: .b1,
                title: "Affricates /pf/ & /ts/",
                subtitle: "Release crisp bilabial-labiodental /pf/ and alveolar /ts/ clusters",
                targetIPABadge: "/pf · ts/", contrastPair: "Apfel · Zug · Platz",
                articulationFocus: "Always articulate the initial /p/ stop before /f/ in Pferd and Apfel.",
                icon: "sparkles",
                sentences: [
                    B.sentence(id: "de_p_b1_3", language: .german, dialect: dialect, text: "Der Zug hält am zentralen Platz.", cefr: .b1, ipa: "/deːɐ̯ tsuːk hɛlt ʔam tsɛnˈtʁaːlən plats/", lemmas: ["zug", "halten", "platz"], gloss: "The train stops at the central square."),
                    B.sentence(id: "de_p_b1_4", language: .german, dialect: dialect, text: "Ein Apfelkuchen mit Pfeffer? Nein!", cefr: .b1, ipa: "/ʔaɪ̯n ˈʔapfəlˌkuːxən mɪt ˈpfɛfɐ naɪ̯n/", lemmas: ["apfel", "pfeffer"], gloss: "An apple cake with pepper? No!")
                ]
            ),
            PhonemeModule(
                id: "de_pho_b2_r_vocalization", language: .german, tier: .b2,
                title: "Coda /r/ Vocalization /ɐ/",
                subtitle: "Soften unstressed -er and post-vocalic r into open-central /ɐ/",
                targetIPABadge: "/ɐ/", contrastPair: "Wasser /ˈvasɐ/ · Tür /tyːɐ̯/",
                articulationFocus: "Avoid curling the tongue tip as in English; relax coda -r into an open vowel glide.",
                icon: "wind",
                sentences: [
                    B.sentence(id: "de_p_b2_1", language: .german, dialect: dialect, text: "Unser Lehrer fährt lieber früher weiter.", cefr: .b2, ipa: "/ˈʔʊnzɐ ˈleːʁɐ fɛːɐ̯t ˈliːbɐ ˈfʁyːɐ̯ ˈvaɪ̯tɐ/", lemmas: ["lehrer", "fahren", "früh"], gloss: "Our teacher prefers traveling onward earlier."),
                    B.sentence(id: "de_p_b2_2", language: .german, dialect: dialect, text: "Der Kellner bringt kaltes Wasser her.", cefr: .b2, ipa: "/deːɐ̯ ˈkɛlnɐ bʁɪŋkt ˈkaltəs ˈvasɐ heːɐ̯/", lemmas: ["kellner", "wasser"], gloss: "The waiter brings cold water over.")
                ]
            ),
            PhonemeModule(
                id: "de_pho_b2_compound_stress", language: .german, tier: .b2,
                title: "Compound Noun Stress Contours",
                subtitle: "Anchor primary stress on the first element of long compounds",
                targetIPABadge: "ˈCompound", contrastPair: "ˈHauptbahnhof · ˈStadtpark",
                articulationFocus: "Give the determining first noun clear energy peak while keeping secondary stress balanced.",
                icon: "music.note",
                sentences: [
                    B.sentence(id: "de_p_b2_3", language: .german, dialect: dialect, text: "Der Hauptbahnhof liegt neben dem Stadtpark.", cefr: .b2, ipa: "/deːɐ̯ ˈhaʊ̯ptˌbaːnhoːf liːkt ˈneːbən deːm ˈʃtatˌpaʁk/", lemmas: ["hauptbahnhof", "stadtpark"], gloss: "The main station lies next to the city park."),
                    B.sentence(id: "de_p_b2_4", language: .german, dialect: dialect, text: "Unsere Besprechungszeit bleibt unverändert.", cefr: .b2, ipa: "/ˈʔʊnzəʁə bəˈʃpʁɛçʊŋsˌtsaɪ̯t blaɪ̯pt ˈʔʊnfɛɐ̯ˌʔɛndɐt/", lemmas: ["zeit", "bleiben"], gloss: "Our meeting time remains unchanged.")
                ]
            )
        ]
    }

    static func roleplayModules(dialect: EFIGSDialect = .deDE) -> [RoleplayModule] {
        let a1 = LearnerMasterySnapshot(language: .german, cefrLevel: .a1, knownLemmas: ["hallo", "ich", "der", "ein", "apfel", "brot", "wasser", "kaffee", "danke"])
        let a2 = LearnerMasterySnapshot(language: .german, cefrLevel: .a2, knownLemmas: a1.knownLemmas.union(["sie", "gehen", "sein", "in", "park", "auf", "tisch", "mitnehmen", "tasse"]))
        let b1 = LearnerMasterySnapshot(language: .german, cefrLevel: .b1, knownLemmas: a2.knownLemmas.union(["zug", "fahrkarte", "bahnhof", "weil", "spät", "umsteigen"]))
        let b2 = LearnerMasterySnapshot(language: .german, cefrLevel: .b2, knownLemmas: b1.knownLemmas.union(["termin", "können", "rechnung", "gericht", "meinung"]))

        return [
            RoleplayModule(
                id: "de_rp_a1_picnic", language: .german, tier: .a1,
                title: "Picknick im Park", subtitle: "Practice der / die / das while sharing lunch outdoors",
                personaName: "Jonas", objective: "Accept an apple or bread and ask for water",
                scenarioBrief: "You are having a relaxed picnic with Jonas on a sunny afternoon in Berlin.",
                openingLine: "Hallo! Ich habe frisches Brot und rote Äpfel. Möchtest du einen Apfel oder Wasser?",
                validSceneIDs: ["scn_u1_man_eat_apple", "scn_u1_child_eat_bread", "scn_u1_man_drink_water"],
                starterPrompts: ["Hallo! Ich möchte einen Apfel, bitte.", "Und ein Glas Wasser, danke.", "Das Brot sieht gut aus!"],
                mastery: a1, icon: "tree.fill"
            ),
            RoleplayModule(
                id: "de_rp_a1_bakery", language: .german, tier: .a1,
                title: "In der Bäckerei", subtitle: "Order coffee to go using polite ich möchte",
                personaName: "Hannah", objective: "Order coffee and bread and specify mitnehmen",
                scenarioBrief: "Morning rush at a neighborhood German bakery.",
                openingLine: "Guten Morgen! Was darf es heute sein? Zum Hiertrinken oder zum Mitnehmen?",
                validSceneIDs: ["scn_u4_cafe_enter_greet", "scn_u4_cafe_order_drink", "scn_u4_cafe_pay_bill"],
                starterPrompts: ["Guten Morgen! Ich möchte einen Kaffee.", "Ich nehme den Kaffee mit.", "Und ein Brot, bitte. Danke!"],
                mastery: a1, icon: "storefront.fill"
            ),
            RoleplayModule(
                id: "de_rp_a2_park_cases", language: .german, tier: .a2,
                title: "Im Stadtpark (Akk vs. Dat)", subtitle: "Describe motion into the park vs. relaxing inside the park",
                personaName: "Lukas", objective: "Use both 'in den Park' and 'im / in dem Park'",
                scenarioBrief: "You call Lukas to coordinate where to meet at the city park.",
                openingLine: "Hallo! Gehst du gerade in den Park oder bist du schon in dem Park?",
                validSceneIDs: ["scn_park_walk_into", "scn_park_standing_in", "scn_coffee_cup_desk"],
                starterPrompts: ["Ich gehe jetzt in den Park.", "Ich bin schon in dem Park beim Café.", "Das Buch liegt auf dem Tisch."],
                mastery: a2, icon: "arrow.right.circle.fill"
            ),
            RoleplayModule(
                id: "de_rp_a2_cafe_order", language: .german, tier: .a2,
                title: "Im Café am Marktplatz", subtitle: "Order drinks, chat about what you drank, and pay",
                personaName: "Klara", objective: "Order coffee, ask for a table, and request die Rechnung",
                scenarioBrief: "Full Unit 4 Café milestone in Munich with separable verbs and polite ordering.",
                openingLine: "Grüß Gott! Haben Sie schon gewählt? Möchten Sie Kaffee oder Tee?",
                validSceneIDs: ["scn_u4_cafe_enter_greet", "scn_u4_cafe_order_drink", "scn_u4_woman_present_coffee", "scn_u4_cafe_pay_bill"],
                starterPrompts: ["Ich möchte einen Kaffee, bitte.", "Ich nehme den Kaffee mit.", "Die Rechnung, bitte!"],
                mastery: a2, icon: "cup.and.saucer.fill"
            ),
            RoleplayModule(
                id: "de_rp_b1_bahn", language: .german, tier: .b1,
                title: "ICE Verspätung am Bahnhof", subtitle: "Explain a missed connection using weil and Perfekt",
                personaName: "DB Service", objective: "Explain the delay and find the next direct train",
                scenarioBrief: "Your regional train arrived late at Frankfurt Hauptbahnhof and you missed your ICE.",
                openingLine: "Guten Tag! Wie kann ich Ihnen am Reisezentrum helfen?",
                validSceneIDs: ["scn_train_station", "scn_train_ticket", "scn_u4_cafe_pay_bill"],
                starterPrompts: ["Ich habe meinen Zug verpasst, weil der Bus spät war.", "Wann fährt der nächste ICE ab?", "Kann ich die Fahrkarte weiter nutzen?"],
                mastery: b1, icon: "tram.fill"
            ),
            RoleplayModule(
                id: "de_rp_b1_directions", language: .german, tier: .b1,
                title: "Wegbeschreibung in Wien", subtitle: "Ask and confirm directions using landmarks and cases",
                personaName: "Stefan", objective: "Confirm the route to the station and a café nearby",
                scenarioBrief: "You are exploring Vienna on foot and ask Stefan how to reach the park and main station.",
                openingLine: "Servus! Suchst du den Stadtpark oder den Hauptbahnhof?",
                validSceneIDs: ["scn_u3_woman_walk_into_park", "scn_u3_woman_walk_in_park", "scn_train_station"],
                starterPrompts: ["Ich suche den Weg zum Hauptbahnhof.", "Gehe ich erst durch den Park?", "Vielen Dank für die Hilfe!"],
                mastery: b1, icon: "map.fill"
            ),
            RoleplayModule(
                id: "de_rp_b2_meeting", language: .german, tier: .b2,
                title: "Termin verschieben (Konjunktiv II)", subtitle: "Reschedule a client review politely and diplomatically",
                personaName: "Frau Weber", objective: "Propose a new time using Konjunktiv II and confirm",
                scenarioBrief: "A critical report needs another day of testing. Negotiate moving Thursday's review to Friday morning.",
                openingLine: "Guten Tag! Bleibt es bei unserem Termin am Donnerstagvormittag?",
                validSceneIDs: ["scn_office_meeting", "scn_office_formal", "scn_book_review"],
                starterPrompts: ["Könnten wir den Termin auf Freitag verschieben?", "Der Bericht wird heute noch geprüft.", "Freitag um zehn Uhr wäre ideal."],
                mastery: b2, icon: "briefcase.fill"
            ),
            RoleplayModule(
                id: "de_rp_b2_restaurant", language: .german, tier: .b2,
                title: "Reklamation im Restaurant", subtitle: "Resolve a cold dish and bill issue gracefully in Sie register",
                personaName: "Oberkellner", objective: "Raise the issue politely using hätte / könnten",
                scenarioBrief: "At a restaurant in Hamburg, your main course arrived lukewarm and an extra item is on the bill.",
                openingLine: "Guten Abend! Schmeckt es Ihnen soweit, oder darf ich noch etwas bringen?",
                validSceneIDs: ["scn_restaurant_formal", "scn_restaurant_complaint", "scn_u4_cafe_pay_bill"],
                starterPrompts: ["Entschuldigung, das Gericht ist leider etwas kalt.", "Könnten Sie es bitte kurz aufwärmen?", "Ich hätte noch eine Frage zur Rechnung."],
                mastery: b2, icon: "fork.knife"
            )
        ]
    }
}
