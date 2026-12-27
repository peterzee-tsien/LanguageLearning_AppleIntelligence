import Foundation
import VerbaCore
import VerbaCurriculum

enum EnglishCurriculum {
    private static let B = CurriculumBuilder.self

    static func immersionModules(dialect: EFIGSDialect = .enUS) -> [ImmersionModule] {
        let a1Mastery = LearnerMasterySnapshot(language: .english, cefrLevel: .a1, knownLemmas: ["a", "the", "man", "woman", "apple", "water", "eat", "drink", "cup", "table", "be", "on"])
        let a2Mastery = LearnerMasterySnapshot(language: .english, cefrLevel: .a2, knownLemmas: a1Mastery.knownLemmas.union(["book", "cat", "under", "park", "into", "walk", "red", "green", "not"]))
        let b1Mastery = LearnerMasterySnapshot(language: .english, cefrLevel: .b1, knownLemmas: a2Mastery.knownLemmas.union(["coffee", "train", "ticket", "yesterday", "bill", "would"]))
        let b2Mastery = LearnerMasterySnapshot(language: .english, cefrLevel: .b2, knownLemmas: b1Mastery.knownLemmas.union(["meeting", "report", "film", "dish", "could", "although"]))

        return [
            // MARK: A1
            ImmersionModule(
                id: "en_imm_a1_articles_plurals", language: .english, tier: .a1,
                title: "a / an & Irregular Plurals",
                subtitle: "Contrast a vs. an by onset sound and man/men, woman/women",
                contrastAxis: .number, icon: "person.2.fill",
                drills: [
                    B.grid(
                        id: "en_a1_g1", language: .english, dialect: dialect, axis: .number, cefr: .a1, targetIndex: 2,
                        hint: "Notice irregular plural 'men' + 'are eating' vs. 'man is eating'.",
                        slots: [
                            B.slot(sceneID: "scn_u1_man_eat_apple", conceptKey: "man_eat_apple", contrastValue: "singular_man",
                                   sentence: B.sentence(id: "en_g1_1", language: .english, dialect: dialect, text: "The man is eating an apple.", cefr: .a1, ipa: "/ðə mæn ɪz ˈiː.tɪŋ ən ˈæ.pəl/", lemmas: ["the", "man", "be", "eat", "a", "apple"], gloss: "The man is eating an apple."), axis: .number, colors: ["red"]),
                            B.slot(sceneID: "scn_u1_woman_eat_apple", conceptKey: "woman_eat_apple", contrastValue: "singular_woman",
                                   sentence: B.sentence(id: "en_g1_2", language: .english, dialect: dialect, text: "The woman is eating an apple.", cefr: .a1, ipa: "/ðə ˈwʊ.mən ɪz ˈiː.tɪŋ ən ˈæ.pəl/", lemmas: ["the", "woman", "be", "eat", "a", "apple"], gloss: "The woman is eating an apple."), axis: .number, colors: ["red"]),
                            B.slot(sceneID: "scn_u1_men_eat_apples", conceptKey: "men_eat_apples_plural", contrastValue: "plural_men",
                                   sentence: B.sentence(id: "en_g1_3", language: .english, dialect: dialect, text: "The men are eating apples.", cefr: .a1, ipa: "/ðə mɛn ɑɹ ˈiː.tɪŋ ˈæ.pəlz/", lemmas: ["the", "man", "be", "eat", "apple"], gloss: "The men are eating apples."), axis: .number, colors: ["red"]),
                            B.slot(sceneID: "scn_u1_women_eat_apples", conceptKey: "women_eat_apples_plural", contrastValue: "plural_women",
                                   sentence: B.sentence(id: "en_g1_4", language: .english, dialect: dialect, text: "The women are eating apples.", cefr: .a1, ipa: "/ðə ˈwɪ.mɪn ɑɹ ˈiː.tɪŋ ˈæ.pəlz/", lemmas: ["the", "woman", "be", "eat", "apple"], gloss: "The women are eating apples."), axis: .number, colors: ["red"])
                        ]
                    )
                ],
                mastery: a1Mastery
            ),

            ImmersionModule(
                id: "en_imm_a1_negation_objects", language: .english, tier: .a1,
                title: "Pre-Nominal Colors & Negation",
                subtitle: "Practice invariant adjectives and isn't / doesn't negation",
                contrastAxis: .negation, icon: "paintpalette.fill",
                drills: [
                    B.grid(
                        id: "en_a1_n1", language: .english, dialect: dialect, axis: .negation, cefr: .a1, targetIndex: 0,
                        hint: "Watch for auxiliary negation: 'is not drinking' / 'isn't'.",
                        slots: [
                            B.slot(sceneID: "scn_u2_man_no_drink", conceptKey: "man_no_drink_water", contrastValue: "negated_isnt",
                                   sentence: B.sentence(id: "en_n1_1", language: .english, dialect: dialect, text: "The man isn't drinking water.", cefr: .a1, ipa: "/ðə mæn ˈɪ.zənt ˈdɹɪŋ.kɪŋ ˈwɔː.təɹ/", lemmas: ["the", "man", "be", "not", "drink", "water"], gloss: "The man isn't drinking water."), axis: .negation),
                            B.slot(sceneID: "scn_u1_man_drink_water", conceptKey: "man_drink_water", contrastValue: "affirmative",
                                   sentence: B.sentence(id: "en_n1_2", language: .english, dialect: dialect, text: "The man is drinking water.", cefr: .a1, ipa: "/ðə mæn ɪz ˈdɹɪŋ.kɪŋ ˈwɔː.təɹ/", lemmas: ["the", "man", "be", "drink", "water"], gloss: "The man is drinking water."), axis: .negation),
                            B.slot(sceneID: "scn_u2_apple_red", conceptKey: "apple_red", contrastValue: "red_apple",
                                   sentence: B.sentence(id: "en_n1_3", language: .english, dialect: dialect, text: "It is a red apple.", cefr: .a1, ipa: "/ɪt ɪz ə ɹɛd ˈæ.pəl/", lemmas: ["be", "a", "red", "apple"], gloss: "It is a red apple."), axis: .negation, colors: ["red"]),
                            B.slot(sceneID: "scn_u2_apple_green", conceptKey: "apple_green", contrastValue: "green_apple",
                                   sentence: B.sentence(id: "en_n1_4", language: .english, dialect: dialect, text: "It is a green apple.", cefr: .a1, ipa: "/ɪt ɪz ə ɡɹiːn ˈæ.pəl/", lemmas: ["be", "a", "green", "apple"], gloss: "It is a green apple."), axis: .negation, colors: ["green"])
                        ]
                    )
                ],
                mastery: a1Mastery
            ),

            // MARK: A2
            ImmersionModule(
                id: "en_imm_a2_motion_prepositions", language: .english, tier: .a2,
                title: "Motion Particles: into vs. in / on vs. under",
                subtitle: "Contrast directional movement against static position",
                contrastAxis: .preposition, icon: "arrow.right.circle.fill",
                drills: [
                    B.grid(
                        id: "en_a2_p1", language: .english, dialect: dialect, axis: .preposition, cefr: .a2, targetIndex: 0,
                        hint: "'Into' shows crossing the boundary; 'in' shows being inside already.",
                        slots: [
                            B.slot(sceneID: "scn_park_walk_into", conceptKey: "park_motion_into", contrastValue: "into_motion",
                                   sentence: B.sentence(id: "en_p1_1", language: .english, dialect: dialect, text: "She walks into the park.", cefr: .a2, ipa: "/ʃiː wɔːks ˈɪn.tuː ðə pɑɹk/", lemmas: ["she", "walk", "into", "the", "park"], gloss: "She walks into the park."), axis: .preposition),
                            B.slot(sceneID: "scn_park_standing_in", conceptKey: "park_static_in", contrastValue: "in_static",
                                   sentence: B.sentence(id: "en_p1_2", language: .english, dialect: dialect, text: "She is walking in the park.", cefr: .a2, ipa: "/ʃiː ɪz ˈwɔː.kɪŋ ɪn ðə pɑɹk/", lemmas: ["she", "walk", "in", "park"], gloss: "She is walking in the park."), axis: .preposition),
                            B.slot(sceneID: "scn_coffee_cup_desk", conceptKey: "cup_on_table", contrastValue: "on_table",
                                   sentence: B.sentence(id: "en_p1_3", language: .english, dialect: dialect, text: "The cup is on the table.", cefr: .a2, ipa: "/ðə kʌp ɪz ɑn ðə ˈte.bəl/", lemmas: ["the", "cup", "be", "on", "table"], gloss: "The cup is on the table."), axis: .preposition),
                            B.slot(sceneID: "scn_u3_cat_under_table", conceptKey: "cat_under_table", contrastValue: "under_table",
                                   sentence: B.sentence(id: "en_p1_4", language: .english, dialect: dialect, text: "The cat sleeps under the table.", cefr: .a2, ipa: "/ðə kæt sliːps ˈʌn.dəɹ ðə ˈte.bəl/", lemmas: ["cat", "sleep", "under", "table"], gloss: "The cat sleeps under the table."), axis: .preposition)
                        ]
                    )
                ],
                mastery: a2Mastery
            ),

            ImmersionModule(
                id: "en_imm_a2_irregular_past", language: .english, tier: .a2,
                title: "Timeline: going to, -ing & Irregular Past",
                subtitle: "Contrast is going to drink, is drinking, and drank",
                contrastAxis: .verbTense, icon: "clock.arrow.circlepath",
                drills: [
                    B.grid(
                        id: "en_a2_t1", language: .english, dialect: dialect, axis: .verbTense, cefr: .a2, targetIndex: 2,
                        hint: "Irregular past 'drank' matches the empty cup.",
                        slots: [
                            B.slot(sceneID: "scn_u4_woman_future_coffee", conceptKey: "woman_future_coffee", contrastValue: "future_going_to",
                                   sentence: B.sentence(id: "en_t1_1", language: .english, dialect: dialect, text: "She is going to drink her coffee.", cefr: .a2, ipa: "/ʃiː ɪz ˈɡo.ɪŋ tuː dɹɪŋk həɹ ˈkɔː.fi/", lemmas: ["she", "go", "drink", "coffee"], gloss: "She is going to drink her coffee."), axis: .verbTense),
                            B.slot(sceneID: "scn_u4_woman_present_coffee", conceptKey: "woman_present_coffee", contrastValue: "present_drinking",
                                   sentence: B.sentence(id: "en_t1_2", language: .english, dialect: dialect, text: "She is drinking her coffee now.", cefr: .a2, ipa: "/ʃiː ɪz ˈdɹɪŋ.kɪŋ həɹ ˈkɔː.fi naʊ/", lemmas: ["she", "drink", "coffee"], gloss: "She is drinking her coffee now."), axis: .verbTense),
                            B.slot(sceneID: "scn_u4_woman_past_coffee", conceptKey: "woman_past_coffee", contrastValue: "past_drank",
                                   sentence: B.sentence(id: "en_t1_3", language: .english, dialect: dialect, text: "She drank all of her coffee.", cefr: .a2, ipa: "/ʃiː dɹæŋk ɔːl əv həɹ ˈkɔː.fi/", lemmas: ["she", "drink", "coffee"], gloss: "She drank all of her coffee."), axis: .verbTense),
                            B.slot(sceneID: "scn_u4_cafe_pay_bill", conceptKey: "cafe_pay_bill_past", contrastValue: "past_paid",
                                   sentence: B.sentence(id: "en_t1_4", language: .english, dialect: dialect, text: "She paid the bill by card.", cefr: .a2, ipa: "/ʃiː peɪd ðə bɪl baɪ kɑɹd/", lemmas: ["she", "pay", "bill"], gloss: "She paid the bill by card."), axis: .verbTense)
                        ]
                    )
                ],
                mastery: a2Mastery
            ),

            // MARK: B1
            ImmersionModule(
                id: "en_imm_b1_present_perfect", language: .english, tier: .b1,
                title: "Present Perfect vs. Past Simple",
                subtitle: "Contrast finished time (missed yesterday) with present relevance (have lost)",
                contrastAxis: .verbTense, icon: "tram.fill",
                drills: [
                    B.grid(
                        id: "en_b1_pp1", language: .english, dialect: dialect, axis: .verbTense, cefr: .b1, targetIndex: 0,
                        hint: "'Just missed' with 'have' links directly to the present moment.",
                        slots: [
                            B.slot(sceneID: "scn_train_station", conceptKey: "train_present_perfect", contrastValue: "present_perfect",
                                   sentence: B.sentence(id: "en_pp_1", language: .english, dialect: dialect, text: "I have just missed my train.", cefr: .b1, ipa: "/aɪ hæv dʒʌst mɪst maɪ tɹeɪn/", lemmas: ["have", "miss", "train"], gloss: "I have just missed my train."), axis: .verbTense),
                            B.slot(sceneID: "scn_train_ticket", conceptKey: "train_past_simple", contrastValue: "past_simple",
                                   sentence: B.sentence(id: "en_pp_2", language: .english, dialect: dialect, text: "I bought this ticket yesterday morning.", cefr: .b1, ipa: "/aɪ bɔːt ðɪs ˈtɪ.kɪt ˈjɛs.təɹ.deɪ/", lemmas: ["buy", "ticket", "yesterday"], gloss: "I bought this ticket yesterday morning."), axis: .verbTense),
                            B.slot(sceneID: "scn_weather_rain", conceptKey: "weather_past_continuous", contrastValue: "past_continuous",
                                   sentence: B.sentence(id: "en_pp_3", language: .english, dialect: dialect, text: "It was raining when we reached the café.", cefr: .b1, ipa: "/ɪt wʌz ˈɹeɪ.nɪŋ wɛn wiː ɹiːtʃt/", lemmas: ["rain", "reach", "coffee"], gloss: "It was raining when we reached the café."), axis: .verbTense),
                            B.slot(sceneID: "scn_u4_cafe_order_drink", conceptKey: "cafe_polite_would", contrastValue: "polite_would",
                                   sentence: B.sentence(id: "en_pp_4", language: .english, dialect: dialect, text: "I would like a coffee to go, please.", cefr: .b1, ipa: "/aɪ wʊd laɪk ə ˈkɔː.fi/", lemmas: ["would", "like", "coffee"], gloss: "I would like a coffee to go, please."), axis: .register)
                        ]
                    )
                ],
                mastery: b1Mastery
            ),

            ImmersionModule(
                id: "en_imm_b1_phrasal_verbs", language: .english, tier: .b1,
                title: "High-Frequency Phrasal Verbs",
                subtitle: "Distinguish put off, pick up, look into, and run out of in context",
                contrastAxis: .verbTense, icon: "sparkles",
                drills: [
                    B.grid(
                        id: "en_b1_pv1", language: .english, dialect: dialect, axis: .verbTense, cefr: .b1, targetIndex: 1,
                        hint: "'Put off' means postpone; 'pick up' means collect.",
                        slots: [
                            B.slot(sceneID: "scn_u4_cafe_order_drink", conceptKey: "cafe_pick_up", contrastValue: "pick_up",
                                   sentence: B.sentence(id: "en_pv_1", language: .english, dialect: dialect, text: "I'll pick up two coffees on my way.", cefr: .b1, ipa: "/aɪl pɪk ʌp tuː ˈkɔː.fiz/", lemmas: ["pick", "coffee"], gloss: "I'll pick up two coffees on my way."), axis: .verbTense),
                            B.slot(sceneID: "scn_office_meeting", conceptKey: "office_put_off", contrastValue: "put_off",
                                   sentence: B.sentence(id: "en_pv_2", language: .english, dialect: dialect, text: "We had to put off the meeting until Friday.", cefr: .b1, ipa: "/wiː hæd tuː pʊt ɔːf ðə ˈmiː.tɪŋ/", lemmas: ["put", "meeting"], gloss: "We had to postpone the meeting until Friday."), axis: .verbTense),
                            B.slot(sceneID: "scn_restaurant_complaint", conceptKey: "restaurant_look_into", contrastValue: "look_into",
                                   sentence: B.sentence(id: "en_pv_3", language: .english, dialect: dialect, text: "Let me look into the bill right away.", cefr: .b1, ipa: "/lɛt miː lʊk ˈɪn.tuː ðə bɪl/", lemmas: ["look", "bill"], gloss: "Let me investigate the bill right away."), axis: .verbTense),
                            B.slot(sceneID: "scn_market_shop", conceptKey: "market_run_out", contrastValue: "run_out_of",
                                   sentence: B.sentence(id: "en_pv_4", language: .english, dialect: dialect, text: "We just ran out of green apples.", cefr: .b1, ipa: "/wiː dʒʌst ɹæn aʊt əv ɡɹiːn ˈæ.pəlz/", lemmas: ["run", "green", "apple"], gloss: "We just ran out of green apples."), axis: .verbTense)
                        ]
                    )
                ],
                mastery: b1Mastery
            ),

            // MARK: B2
            ImmersionModule(
                id: "en_imm_b2_hedging_diplomacy", language: .english, tier: .b2,
                title: "Diplomatic Hedging & Modals",
                subtitle: "Soften workplace requests and complaints with might / would you mind",
                contrastAxis: .register, icon: "crown.fill",
                drills: [
                    B.grid(
                        id: "en_b2_r1", language: .english, dialect: dialect, axis: .register, cefr: .b2, targetIndex: 0,
                        hint: "Softeners like 'Would you mind…' and 'appears to be' signal diplomatic register.",
                        slots: [
                            B.slot(sceneID: "scn_office_formal", conceptKey: "office_formal_hedging", contrastValue: "formal_diplomatic",
                                   sentence: B.sentence(id: "en_b2r_1", language: .english, dialect: dialect, text: "Would you mind confirming the schedule by noon?", cefr: .b2, ipa: "/wʊd juː maɪnd kənˈfɜːɹ.mɪŋ/", lemmas: ["would", "confirm", "schedule"], gloss: "Would you mind confirming the schedule by noon?"), axis: .register),
                            B.slot(sceneID: "scn_cafe_informal", conceptKey: "cafe_informal", contrastValue: "informal_casual",
                                   sentence: B.sentence(id: "en_b2r_2", language: .english, dialect: dialect, text: "Wanna grab coffee around eight?", cefr: .b2, ipa: "/ˈwɑ.nə ɡɹæb ˈkɔː.fi/", lemmas: ["want", "coffee"], gloss: "Want to grab coffee around eight?"), axis: .register),
                            B.slot(sceneID: "scn_restaurant_complaint", conceptKey: "restaurant_diplomatic", contrastValue: "formal_complaint",
                                   sentence: B.sentence(id: "en_b2r_3", language: .english, dialect: dialect, text: "I'm afraid there appears to be a charge we didn't order.", cefr: .b2, ipa: "/aɪm əˈfɹeɪd ðɛɹ əˈpɪɹz tuː biː/", lemmas: ["afraid", "appear", "order"], gloss: "I'm afraid there appears to be a charge we didn't order."), axis: .register),
                            B.slot(sceneID: "scn_film_debate", conceptKey: "film_concession", contrastValue: "nuanced_although",
                                   sentence: B.sentence(id: "en_b2r_4", language: .english, dialect: dialect, text: "Although the pacing felt slow, the ending was brilliant.", cefr: .b2, ipa: "/ɔːlˈðoʊ ðə ˈpeɪ.sɪŋ fɛlt sloʊ/", lemmas: ["although", "slow", "brilliant"], gloss: "Although the pacing felt slow, the ending was brilliant."), axis: .register)
                        ]
                    )
                ],
                mastery: b2Mastery
            ),

            ImmersionModule(
                id: "en_imm_b2_conditionals_inversion", language: .english, tier: .b2,
                title: "Mixed Conditionals & Inversion",
                subtitle: "Express counterfactual regret and formal conditional nuance",
                contrastAxis: .verbTense, icon: "briefcase.fill",
                drills: [
                    B.grid(
                        id: "en_b2_c1", language: .english, dialect: dialect, axis: .verbTense, cefr: .b2, targetIndex: 1,
                        hint: "Third conditional ('Had we left… would have caught') expresses past counterfactuals.",
                        slots: [
                            B.slot(sceneID: "scn_train_station", conceptKey: "train_first_cond", contrastValue: "first_conditional",
                                   sentence: B.sentence(id: "en_c_1", language: .english, dialect: dialect, text: "If we hurry, we'll catch the express train.", cefr: .b2, ipa: "/ɪf wiː ˈhɜː.ɹi wiːl kætʃ ðə tɹeɪn/", lemmas: ["hurry", "catch", "train"], gloss: "If we hurry, we'll catch the express train."), axis: .verbTense),
                            B.slot(sceneID: "scn_train_ticket", conceptKey: "train_third_cond", contrastValue: "counterfactual_had",
                                   sentence: B.sentence(id: "en_c_2", language: .english, dialect: dialect, text: "Had we left earlier, we would have caught the train.", cefr: .b2, ipa: "/hæd wiː lɛft ˈɜːɹ.li.əɹ/", lemmas: ["leave", "catch", "train"], gloss: "Had we left earlier, we would have caught the train."), axis: .verbTense),
                            B.slot(sceneID: "scn_office_meeting", conceptKey: "office_second_cond", contrastValue: "second_conditional",
                                   sentence: B.sentence(id: "en_c_3", language: .english, dialect: dialect, text: "If we moved the review to Friday, we could finish testing.", cefr: .b2, ipa: "/ɪf wiː muːvd ðə ɹɪˈvjuː/", lemmas: ["move", "finish"], gloss: "If we moved the review to Friday, we could finish testing."), axis: .verbTense),
                            B.slot(sceneID: "scn_book_review", conceptKey: "book_inversion", contrastValue: "negative_inversion",
                                   sentence: B.sentence(id: "en_c_4", language: .english, dialect: dialect, text: "Rarely have I read such an engaging novel.", cefr: .b2, ipa: "/ˈɹɛɹ.li hæv aɪ ɹɛd/", lemmas: ["read", "novel"], gloss: "Rarely have I read such an engaging novel."), axis: .verbTense)
                        ]
                    )
                ],
                mastery: b2Mastery
            )
        ]
    }

    static func phonemeModules(dialect: EFIGSDialect = .enUS) -> [PhonemeModule] {
        [
            PhonemeModule(
                id: "en_pho_a1_interdentals", language: .english, tier: .a1,
                title: "Interdentals /θ/ & /ð/ (think / the)",
                subtitle: "Place tongue tip gently between teeth instead of /s, t, z, d/",
                targetIPABadge: "/θ · ð/", contrastPair: "think /θɪŋk/ · sink /sɪŋk/",
                articulationFocus: "Maintain continuous gentle airflow past the upper teeth edge without stopping air.",
                icon: "mouth.fill",
                sentences: [
                    B.sentence(id: "en_p_a1_1", language: .english, dialect: dialect, text: "I think that this cup is on the table.", cefr: .a1, ipa: "/aɪ θɪŋk ðæt ðɪs kʌp ɪz ɑn ðə ˈte.bəl/", lemmas: ["think", "cup", "table"], gloss: "I think that this cup is on the table."),
                    B.sentence(id: "en_p_a1_2", language: .english, dialect: dialect, text: "Three friends thanked them on Thursday.", cefr: .a1, ipa: "/θɹiː fɹɛndz θæŋkt ðɛm ɑn ˈθɜːɹz.deɪ/", lemmas: ["three", "friend"], gloss: "Three friends thanked them on Thursday.")
                ]
            ),
            PhonemeModule(
                id: "en_pho_a1_tense_lax", language: .english, tier: .a1,
                title: "Tense /iː/ vs. Lax /ɪ/ (sheep / ship)",
                subtitle: "Separate tense long /iː/ from relaxed shorter /ɪ/",
                targetIPABadge: "/iː/ vs /ɪ/", contrastPair: "sheep /ʃiːp/ · ship /ʃɪp/",
                articulationFocus: "For /iː/, spread lips and keep tongue high; for /ɪ/, relax the tongue slightly lower and shorter.",
                icon: "timer",
                sentences: [
                    B.sentence(id: "en_p_a1_3", language: .english, dialect: dialect, text: "She eats green apples and drinks crisp water.", cefr: .a1, ipa: "/ʃiː iːts ɡɹiːn ˈæ.pəlz ænd dɹɪŋks kɹɪsp ˈwɔː.təɹ/", lemmas: ["eat", "green", "drink", "water"], gloss: "She eats green apples and drinks crisp water."),
                    B.sentence(id: "en_p_a1_4", language: .english, dialect: dialect, text: "Leave the big sheep by the ship.", cefr: .a1, ipa: "/liːv ðə bɪɡ ʃiːp baɪ ðə ʃɪp/", lemmas: ["leave", "sheep", "ship"], gloss: "Leave the big sheep by the ship.")
                ]
            ),
            PhonemeModule(
                id: "en_pho_a2_ae_vs_eh", language: .english, tier: .a2,
                title: "Open Front /æ/ vs. /ɛ/ (bad / bed)",
                subtitle: "Drop the jaw wider for /æ/ in apple, man, and cat",
                targetIPABadge: "/æ/ vs /ɛ/", contrastPair: "man /mæn/ · men /mɛn/",
                articulationFocus: "English distinguishes singular 'man' /mæn/ from plural 'men' /mɛn/ purely by jaw openness.",
                icon: "waveform",
                sentences: [
                    B.sentence(id: "en_p_a2_1", language: .english, dialect: dialect, text: "The man handed ten red apples to the men.", cefr: .a2, ipa: "/ðə mæn ˈhæn.dɪd tɛn ɹɛd ˈæ.pəlz tuː ðə mɛn/", lemmas: ["man", "red", "apple"], gloss: "The man handed ten red apples to the men."),
                    B.sentence(id: "en_p_a2_2", language: .english, dialect: dialect, text: "The black cat sat next to the bed.", cefr: .a2, ipa: "/ðə blæk kæt sæt nɛkst tuː ðə bɛd/", lemmas: ["cat", "bed"], gloss: "The black cat sat next to the bed.")
                ]
            ),
            PhonemeModule(
                id: "en_pho_a2_schwa_rhythm", language: .english, tier: .a2,
                title: "Stress-Timed Schwa Reduction /ə/",
                subtitle: "Reduce unstressed function words (a, the, of, to) cleanly to /ə/",
                targetIPABadge: "/ə/ rhythm", contrastPair: "a cup of water → /ə kʌp əv/",
                articulationFocus: "Keep content words strong and let small grammar words stay quick and relaxed.",
                icon: "music.note",
                sentences: [
                    B.sentence(id: "en_p_a2_3", language: .english, dialect: dialect, text: "A cup of coffee and a glass of water.", cefr: .a2, ipa: "/ə kʌp əv ˈkɔː.fi ənd ə ɡlæs əv ˈwɔː.təɹ/", lemmas: ["cup", "coffee", "water"], gloss: "A cup of coffee and a glass of water."),
                    B.sentence(id: "en_p_a2_4", language: .english, dialect: dialect, text: "She walked into the park to meet a friend.", cefr: .a2, ipa: "/ʃiː wɔːkt ˈɪn.tuː ðə pɑɹk tə miːt ə fɹɛnd/", lemmas: ["walk", "park", "friend"], gloss: "She walked into the park to meet a friend.")
                ]
            ),
            PhonemeModule(
                id: "en_pho_b1_v_w_h", language: .english, tier: .b1,
                title: "Approximant /w/ vs. /v/ & Initial /h/",
                subtitle: "Prevent /v/↔/b/, /w/↔/v/, and French h-dropping",
                targetIPABadge: "/w · v · h/", contrastPair: "wine /waɪn/ · vine /vaɪn/ · heat /hiːt/",
                articulationFocus: "Round both lips for /w/; touch upper teeth to lower lip for /v/; breathe out clearly on /h/.",
                icon: "wind",
                sentences: [
                    B.sentence(id: "en_p_b1_1", language: .english, dialect: dialect, text: "We visited a very warm village house.", cefr: .b1, ipa: "/wiː ˈvɪ.zɪ.tɪd ə ˈvɛ.ɹi wɔːɹm ˈvɪ.lɪdʒ haʊs/", lemmas: ["visit", "house"], gloss: "We visited a very warm village house."),
                    B.sentence(id: "en_p_b1_2", language: .english, dialect: dialect, text: "He heats white wine while waiting.", cefr: .b1, ipa: "/hiː hiːts waɪt waɪn waɪl ˈweɪ.tɪŋ/", lemmas: ["heat", "wait"], gloss: "He heats white wine while waiting.")
                ]
            ),
            PhonemeModule(
                id: "en_pho_b1_rhotic_dialect", language: .english, tier: .b1,
                title: dialect == .enGB ? "Non-Rhotic Linking /ɹ/ (UK)" : "Bunched Approximant /ɹ/ (US)",
                subtitle: "Master English /ɹ/ without tapping or uvular friction",
                targetIPABadge: "/ɹ/", contrastPair: "park · train · early",
                articulationFocus: "Keep the tongue tip slightly curled or bunched back without touching the roof of the mouth.",
                icon: "globe",
                sentences: [
                    B.sentence(id: "en_p_b1_3", language: .english, dialect: dialect, text: "Our train arrives early near the green park.", cefr: .b1, ipa: dialect == .enGB ? "/aʊə tɹeɪn əˈɹaɪvz ˈɜː.li nɪə ðə ɡɹiːn pɑːk/" : "/aʊɹ tɹeɪn əˈɹaɪvz ˈɜːɹ.li nɪɹ ðə ɡɹiːn pɑɹk/", lemmas: ["train", "arrive", "park"], gloss: "Our train arrives early near the green park."),
                    B.sentence(id: "en_p_b1_4", language: .english, dialect: dialect, text: "Read the red report right before Friday.", cefr: .b1, ipa: "/ɹiːd ðə ɹɛd ɹɪˈpɔːɹt ɹaɪt bɪˈfɔːɹ ˈfɹaɪ.deɪ/", lemmas: ["read", "report"], gloss: "Read the red report right before Friday.")
                ]
            ),
            PhonemeModule(
                id: "en_pho_b2_noun_verb_stress", language: .english, tier: .b2,
                title: "Noun vs. Verb Stress Shifts",
                subtitle: "Contrast ˈPREsent / preˈSENT and ˈREcord / reˈCORD via vDSP energy",
                targetIPABadge: "ˈN vs Vˈ", contrastPair: "ˈREcord · reˈCORD",
                articulationFocus: "Shift both pitch/energy peak AND vowel reduction cleanly when switching from noun to verb.",
                icon: "bolt.fill",
                sentences: [
                    B.sentence(id: "en_p_b2_1", language: .english, dialect: dialect, text: "We will present a clear report on the current record.", cefr: .b2, ipa: "/wiː wɪl pɹɪˈzɛnt ə klɪɹ ɹɪˈpɔːɹt ɑn ðə ˈkɜː.ɹənt ˈɹɛ.kəɹd/", lemmas: ["present", "report", "record"], gloss: "We will present a clear report on the current record."),
                    B.sentence(id: "en_p_b2_2", language: .english, dialect: dialect, text: "Please record the project progress before noon.", cefr: .b2, ipa: "/pliːz ɹɪˈkɔːɹd ðə ˈpɹɑ.dʒɛkt ˈpɹɑ.ɡɹɛs/", lemmas: ["record", "project"], gloss: "Please record the project progress before noon.")
                ]
            ),
            PhonemeModule(
                id: "en_pho_b2_connected_assimilation", language: .english, tier: .b2,
                title: "Connected Speech & Polite Intonation",
                subtitle: "Link 'would you' /ˈwʊ.dʒə/ and rising diplomatic phrasing naturally",
                targetIPABadge: "would‿you", contrastPair: "would you mind · could we",
                articulationFocus: "Use smooth falling-rising pitch on diplomatic hedges so requests sound warm rather than abrupt.",
                icon: "sparkles",
                sentences: [
                    B.sentence(id: "en_p_b2_3", language: .english, dialect: dialect, text: "Would you mind confirming the schedule before Friday?", cefr: .b2, ipa: "/ˈwʊ.dʒə maɪnd kənˈfɜːɹ.mɪŋ ðə ˈskɛ.dʒuːl/", lemmas: ["would", "confirm", "schedule"], gloss: "Would you mind confirming the schedule before Friday?"),
                    B.sentence(id: "en_p_b2_4", language: .english, dialect: dialect, text: "Although the pacing felt slow, the ending was brilliant.", cefr: .b2, ipa: "/ɔːlˈðoʊ ðə ˈpeɪ.sɪŋ fɛlt sloʊ ðə ˈɛn.dɪŋ wʌz ˈbɹɪl.jənt/", lemmas: ["although", "brilliant"], gloss: "Although the pacing felt slow, the ending was brilliant.")
                ]
            )
        ]
    }

    static func roleplayModules(dialect: EFIGSDialect = .enUS) -> [RoleplayModule] {
        let a1 = LearnerMasterySnapshot(language: .english, cefrLevel: .a1, knownLemmas: ["hello", "a", "the", "apple", "water", "coffee", "please", "thank"])
        let a2 = LearnerMasterySnapshot(language: .english, cefrLevel: .a2, knownLemmas: a1.knownLemmas.union(["cup", "table", "red", "green", "park", "into", "bill"]))
        let b1 = LearnerMasterySnapshot(language: .english, cefrLevel: .b1, knownLemmas: a2.knownLemmas.union(["train", "ticket", "missed", "station", "would", "could"]))
        let b2 = LearnerMasterySnapshot(language: .english, cefrLevel: .b2, knownLemmas: b1.knownLemmas.union(["schedule", "meeting", "report", "afraid", "although", "film"]))

        return [
            RoleplayModule(
                id: "en_rp_a1_picnic", language: .english, tier: .a1,
                title: "Park Picnic Encounter", subtitle: "Practice a/an and basic food offers",
                personaName: "Sam", objective: "Greet Sam and pick two picnic items",
                scenarioBrief: "Sunny afternoon picnic in Central Park with apples, bread, and water.",
                openingLine: "Hi there! I brought red apples and cold water. Would you like an apple or some water?",
                validSceneIDs: ["scn_u1_man_eat_apple", "scn_u1_woman_drink_water", "scn_u1_child_eat_bread"],
                starterPrompts: ["Hi! I would like an apple, please.", "Some cold water, thank you!", "The red apples look great."],
                mastery: a1, icon: "tree.fill"
            ),
            RoleplayModule(
                id: "en_rp_a1_coffee", language: .english, tier: .a1,
                title: "Corner Coffee Shop", subtitle: "Order coffee and pastry politely",
                personaName: "Maya", objective: "Order a drink and pastry and thank the barista",
                scenarioBrief: "Morning visit to a neighborhood coffee shop.",
                openingLine: "Good morning! What can I get started for you today?",
                validSceneIDs: ["scn_u4_cafe_enter_greet", "scn_u4_cafe_order_drink", "scn_u4_cafe_pay_bill"],
                starterPrompts: ["Good morning! I'd like a coffee, please.", "And a croissant to go.", "Thank you so much!"],
                mastery: a1, icon: "cup.and.saucer.fill"
            ),
            RoleplayModule(
                id: "en_rp_a2_market", language: .english, tier: .a2,
                title: "Farmers Market Stall", subtitle: "Ask for green apples and decline red ones politely",
                personaName: "Hannah", objective: "Use color adjectives and polite negation",
                scenarioBrief: "Browsing fresh produce at a Saturday farmers market.",
                openingLine: "Hey! Fresh red apples just came in this morning. Want a bag?",
                validSceneIDs: ["scn_u2_apple_red", "scn_u2_apple_green", "scn_u2_man_no_drink"],
                starterPrompts: ["No thanks, I don't need red apples today.", "Do you have green apples?", "That's perfect, thank you!"],
                mastery: a2, icon: "basket.fill"
            ),
            RoleplayModule(
                id: "en_rp_a2_cafe_bill", language: .english, tier: .a2,
                title: "Café Table & Check", subtitle: "Order, comment on your drink, and ask for the check",
                personaName: "Liam", objective: "Complete a full café sit-down interaction",
                scenarioBrief: "Unit 4 Milestone at a cozy neighborhood café.",
                openingLine: "Welcome in! Feel free to sit by the window. Are you ready to order?",
                validSceneIDs: ["scn_u4_cafe_enter_greet", "scn_u4_cafe_order_drink", "scn_u4_woman_present_coffee", "scn_u4_cafe_pay_bill"],
                starterPrompts: ["I'd like a hot coffee, please.", "The coffee was great!", "Could I have the check, please?"],
                mastery: a2, icon: "storefront.fill"
            ),
            RoleplayModule(
                id: "en_rp_b1_station", language: .english, tier: .b1,
                title: "Missed Express Train", subtitle: "Use present perfect and polite requests to rebook",
                personaName: "Ticket Agent", objective: "Explain your delay and switch to the next departure",
                scenarioBrief: "Rain slowed down your cab and you just missed the 2:10 express train.",
                openingLine: "Hello! How can I help you at the ticket counter today?",
                validSceneIDs: ["scn_train_station", "scn_train_ticket", "scn_weather_rain"],
                starterPrompts: ["I've just missed my train because of the rain.", "Could I exchange my ticket for the next one?", "Which platform does it leave from?"],
                mastery: b1, icon: "tram.fill"
            ),
            RoleplayModule(
                id: "en_rp_b1_directions", language: .english, tier: .b1,
                title: "Walking Through the Park", subtitle: "Confirm motion prepositions (into / across / past)",
                personaName: "Noah", objective: "Confirm the walking route to the station",
                scenarioBrief: "Asking a local for a shortcut through the park.",
                openingLine: "Hi! Are you trying to get to the train station or the coffee shop?",
                validSceneIDs: ["scn_park_walk_into", "scn_park_standing_in", "scn_train_station"],
                starterPrompts: ["I'm heading to the train station.", "Should I walk straight through the park?", "Thanks a lot for the directions!"],
                mastery: b1, icon: "map.fill"
            ),
            RoleplayModule(
                id: "en_rp_b2_meeting", language: .english, tier: .b2,
                title: "Rescheduling a Client Review", subtitle: "Use diplomatic hedging and phrasal verbs",
                personaName: "Ms. Bennett", objective: "Politely put off Thursday's meeting to Friday",
                scenarioBrief: "Your QA team needs one extra day on the report; propose Friday morning smoothly.",
                openingLine: "Hi there! Are we still on track for our review meeting tomorrow at ten?",
                validSceneIDs: ["scn_office_meeting", "scn_office_formal", "scn_book_review"],
                starterPrompts: ["Would you mind if we put off the meeting until Friday?", "We're still reviewing the final report.", "Friday morning would work much better."],
                mastery: b2, icon: "briefcase.fill"
            ),
            RoleplayModule(
                id: "en_rp_b2_restaurant", language: .english, tier: .b2,
                title: "Fine Dining Resolution", subtitle: "Address a lukewarm dish and billing mistake tactfully",
                personaName: "Server", objective: "Use 'I'm afraid…' and polite conditionals",
                scenarioBrief: "At a busy bistro, resolve a cold entrée and an extra charge calmly and warmly.",
                openingLine: "Good evening! How is everything tasting at your table so far?",
                validSceneIDs: ["scn_restaurant_formal", "scn_restaurant_complaint", "scn_u4_cafe_pay_bill"],
                starterPrompts: ["Although the flavor is great, the dish is a bit cold.", "Would you mind warming it up for a moment?", "I'm afraid there's an extra item on the bill."],
                mastery: b2, icon: "fork.knife"
            )
        ]
    }
}
