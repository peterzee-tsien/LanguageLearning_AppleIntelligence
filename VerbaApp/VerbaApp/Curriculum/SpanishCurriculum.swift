import Foundation
import VerbaCore
import VerbaCurriculum

enum SpanishCurriculum {
    private static let B = CurriculumBuilder.self

    static func immersionModules(dialect: EFIGSDialect = .esES) -> [ImmersionModule] {
        let a1Mastery = LearnerMasterySnapshot(language: .spanish, cefrLevel: .a1, knownLemmas: ["el", "un", "hombre", "mujer", "manzana", "agua", "comer", "beber", "perro", "correr"])
        let a2Mastery = LearnerMasterySnapshot(language: .spanish, cefrLevel: .a2, knownLemmas: a1Mastery.knownLemmas.union(["libro", "taza", "blanco", "rojo", "no", "parque", "mesa", "ir", "estar", "ser"]))
        let b1Mastery = LearnerMasterySnapshot(language: .spanish, cefrLevel: .b1, knownLemmas: a2Mastery.knownLemmas.union(["café", "tren", "billete", "ayer", "mañana", "cuenta", "querer"]))
        let b2Mastery = LearnerMasterySnapshot(language: .spanish, cefrLevel: .b2, knownLemmas: b1Mastery.knownLemmas.union(["reunión", "plato", "película", "esperar", "aunque", "poder"]))

        return [
            // MARK: A1
            ImmersionModule(
                id: "es_imm_a1_gender_number", language: .spanish, tier: .a1,
                title: "Gender, Plurals & el agua",
                subtitle: "Contrast el/la, los/las, and the stressed-a rule (el agua fría)",
                contrastAxis: .gender, icon: "person.2.fill",
                drills: [
                    B.grid(
                        id: "es_a1_g1", language: .spanish, dialect: dialect, axis: .gender, cefr: .a1, targetIndex: 1,
                        hint: "Observa el artículo y el plural: la mujer vs. las mujeres.",
                        slots: [
                            B.slot(sceneID: "scn_u1_man_eat_apple", conceptKey: "man_eat_apple", contrastValue: "masc_sg",
                                   sentence: B.sentence(id: "es_g1_1", language: .spanish, dialect: dialect, text: "El hombre come una manzana roja.", cefr: .a1, ipa: "/el ˈom.bɾe ˈko.me ˈu.na manˈθa.na ˈro.xa/", lemmas: ["el", "hombre", "comer", "manzana", "rojo"], gender: .masculine, gloss: "The man eats a red apple."), axis: .gender, colors: ["red"]),
                            B.slot(sceneID: "scn_u1_woman_eat_apple", conceptKey: "woman_eat_apple", contrastValue: "fem_sg",
                                   sentence: B.sentence(id: "es_g1_2", language: .spanish, dialect: dialect, text: "La mujer come una manzana roja.", cefr: .a1, ipa: "/la muˈxeɾ ˈko.me ˈu.na manˈθa.na ˈro.xa/", lemmas: ["el", "mujer", "comer", "manzana", "rojo"], gender: .feminine, gloss: "The woman eats a red apple."), axis: .gender, colors: ["red"]),
                            B.slot(sceneID: "scn_u1_men_eat_apples", conceptKey: "men_eat_apples_plural", contrastValue: "masc_pl",
                                   sentence: B.sentence(id: "es_g1_3", language: .spanish, dialect: dialect, text: "Los hombres comen manzanas.", cefr: .a1, ipa: "/los ˈom.bɾes ˈko.men manˈθa.nas/", lemmas: ["el", "hombre", "comer", "manzana"], gender: .masculine, gloss: "The men eat apples."), axis: .number, colors: ["red"]),
                            B.slot(sceneID: "scn_u1_woman_drink_water", conceptKey: "woman_drink_water", contrastValue: "stressed_a_agua",
                                   sentence: B.sentence(id: "es_g1_4", language: .spanish, dialect: dialect, text: "La mujer bebe el agua fría.", cefr: .a1, ipa: "/la muˈxeɾ ˈbe.be el ˈa.ɣwa ˈfɾi.a/", lemmas: ["el", "mujer", "beber", "agua"], gender: .feminine, gloss: "The woman drinks the cold water."), axis: .gender)
                        ]
                    )
                ],
                mastery: a1Mastery
            ),

            ImmersionModule(
                id: "es_imm_a1_ser_estar_colors", language: .spanish, tier: .a1,
                title: "ser vs. estar & Colors",
                subtitle: "Use ser for inherent color/traits and estar for physical location",
                contrastAxis: .preposition, icon: "paintpalette.fill",
                drills: [
                    B.grid(
                        id: "es_a1_se1", language: .spanish, dialect: dialect, axis: .preposition, cefr: .a1, targetIndex: 2,
                        hint: "« Está » indica ubicación (en la mesa); « es » describe color.",
                        slots: [
                            B.slot(sceneID: "scn_u2_book_white", conceptKey: "book_white", contrastValue: "ser_masc_blanco",
                                   sentence: B.sentence(id: "es_se_1", language: .spanish, dialect: dialect, text: "El libro es blanco.", cefr: .a1, ipa: "/el ˈli.bɾo es ˈblaŋ.ko/", lemmas: ["libro", "ser", "blanco"], gender: .masculine, gloss: "The book is white."), axis: .gender),
                            B.slot(sceneID: "scn_u2_cup_white", conceptKey: "cup_white", contrastValue: "ser_fem_blanca",
                                   sentence: B.sentence(id: "es_se_2", language: .spanish, dialect: dialect, text: "La taza es blanca.", cefr: .a1, ipa: "/la ˈta.θa es ˈblaŋ.ka/", lemmas: ["taza", "ser", "blanco"], gender: .feminine, gloss: "The cup is white."), axis: .gender),
                            B.slot(sceneID: "scn_coffee_cup_desk", conceptKey: "cup_on_table", contrastValue: "estar_en_mesa",
                                   sentence: B.sentence(id: "es_se_3", language: .spanish, dialect: dialect, text: "La taza está en la mesa.", cefr: .a1, ipa: "/la ˈta.θa esˈta en la ˈme.sa/", lemmas: ["taza", "estar", "mesa"], gender: .feminine, gloss: "The cup is on the table."), axis: .preposition),
                            B.slot(sceneID: "scn_u3_cat_under_table", conceptKey: "cat_under_table", contrastValue: "estar_debajo",
                                   sentence: B.sentence(id: "es_se_4", language: .spanish, dialect: dialect, text: "El gato está debajo de la mesa.", cefr: .a1, ipa: "/el ˈɡa.to esˈta deˈba.xo de la ˈme.sa/", lemmas: ["gato", "estar", "mesa"], gender: .masculine, gloss: "The cat is under the table."), axis: .preposition)
                        ]
                    )
                ],
                mastery: a1Mastery
            ),

            // MARK: A2
            ImmersionModule(
                id: "es_imm_a2_contractions_motion", language: .spanish, tier: .a2,
                title: "Motion (ir al) vs. Location (estar en)",
                subtitle: "Master obligatory contractions al (a+el) and del (de+el)",
                contrastAxis: .preposition, icon: "arrow.right.circle.fill",
                drills: [
                    B.grid(
                        id: "es_a2_m1", language: .spanish, dialect: dialect, axis: .preposition, cefr: .a2, targetIndex: 0,
                        hint: "a + el siempre se contrae en « al » (va al parque).",
                        slots: [
                            B.slot(sceneID: "scn_u3_woman_walk_into_park", conceptKey: "woman_walk_into_park", contrastValue: "motion_ir_al",
                                   sentence: B.sentence(id: "es_m1_1", language: .spanish, dialect: dialect, text: "Ella va al parque.", cefr: .a2, ipa: "/ˈe.ʎa ba al ˈpaɾ.ke/", lemmas: ["ir", "a", "el", "parque"], gloss: "She goes to the park."), axis: .preposition),
                            B.slot(sceneID: "scn_u3_woman_walk_in_park", conceptKey: "woman_walk_in_park", contrastValue: "static_en_el",
                                   sentence: B.sentence(id: "es_m1_2", language: .spanish, dialect: dialect, text: "Ella camina en el parque.", cefr: .a2, ipa: "/ˈe.ʎa kaˈmi.na en el ˈpaɾ.ke/", lemmas: ["caminar", "en", "parque"], gloss: "She walks in the park."), axis: .preposition),
                            B.slot(sceneID: "scn_u2_man_no_drink", conceptKey: "man_no_drink_water", contrastValue: "negated_no",
                                   sentence: B.sentence(id: "es_m1_3", language: .spanish, dialect: dialect, text: "El hombre no bebe agua.", cefr: .a2, ipa: "/el ˈom.bɾe no ˈbe.be ˈa.ɣwa/", lemmas: ["hombre", "no", "beber", "agua"], gloss: "The man does not drink water."), axis: .negation),
                            B.slot(sceneID: "scn_dog_runs", conceptKey: "dog_running", contrastValue: "trill_perro",
                                   sentence: B.sentence(id: "es_m1_4", language: .spanish, dialect: dialect, text: "El perro corre rápido.", cefr: .a2, ipa: "/el ˈpe.ro ˈko.re ˈra.pi.ðo/", lemmas: ["perro", "correr"], gloss: "The dog runs fast."), axis: .phoneme)
                        ]
                    )
                ],
                mastery: a2Mastery
            ),

            ImmersionModule(
                id: "es_imm_a2_future_past_intro", language: .spanish, tier: .a2,
                title: "Ir a + Infinitive vs. Pretérito",
                subtitle: "Connect visual timeline cues to va a beber, bebe, and bebió",
                contrastAxis: .verbTense, icon: "clock.arrow.circlepath",
                drills: [
                    B.grid(
                        id: "es_a2_t1", language: .spanish, dialect: dialect, axis: .verbTense, cefr: .a2, targetIndex: 2,
                        hint: "« Bebió » lleva acento final para el pasado completado.",
                        slots: [
                            B.slot(sceneID: "scn_u4_woman_future_coffee", conceptKey: "woman_future_coffee", contrastValue: "future_va_a",
                                   sentence: B.sentence(id: "es_t1_1", language: .spanish, dialect: dialect, text: "Va a beber su café.", cefr: .a2, ipa: "/ba a beˈbeɾ su kaˈfe/", lemmas: ["ir", "beber", "café"], gloss: "She is going to drink her coffee."), axis: .verbTense),
                            B.slot(sceneID: "scn_u4_woman_present_coffee", conceptKey: "woman_present_coffee", contrastValue: "present_bebe",
                                   sentence: B.sentence(id: "es_t1_2", language: .spanish, dialect: dialect, text: "Bebe su café caliente.", cefr: .a2, ipa: "/ˈbe.be su kaˈfe kaˈljen.te/", lemmas: ["beber", "café"], gloss: "She drinks her hot coffee."), axis: .verbTense),
                            B.slot(sceneID: "scn_u4_woman_past_coffee", conceptKey: "woman_past_coffee", contrastValue: "past_bebio",
                                   sentence: B.sentence(id: "es_t1_3", language: .spanish, dialect: dialect, text: "Ya bebió todo el café.", cefr: .a2, ipa: "/ʝa beˈbjo ˈto.ðo el kaˈfe/", lemmas: ["beber", "café"], gloss: "She already drank all the coffee."), axis: .verbTense),
                            B.slot(sceneID: "scn_u4_cafe_pay_bill", conceptKey: "cafe_pay_bill_past", contrastValue: "past_pago",
                                   sentence: B.sentence(id: "es_t1_4", language: .spanish, dialect: dialect, text: "Pagó la cuenta con tarjeta.", cefr: .a2, ipa: "/paˈɣo la ˈkwen.ta/", lemmas: ["pagar", "cuenta"], gloss: "She paid the bill by card."), axis: .verbTense)
                        ]
                    )
                ],
                mastery: a2Mastery
            ),

            // MARK: B1
            ImmersionModule(
                id: "es_imm_b1_preterito_imperfecto", language: .spanish, tier: .b1,
                title: "Pretérito vs. Imperfecto",
                subtitle: "Contrast completed events (perdí el tren) against background scenes (llovía)",
                contrastAxis: .verbTense, icon: "cloud.rain.fill",
                drills: [
                    B.grid(
                        id: "es_b1_pi1", language: .spanish, dialect: dialect, axis: .verbTense, cefr: .b1, targetIndex: 0,
                        hint: "« Llovía » describe el contexto; « entramos » es la acción puntual.",
                        slots: [
                            B.slot(sceneID: "scn_weather_rain", conceptKey: "weather_rain_past", contrastValue: "imperfecto_background",
                                   sentence: B.sentence(id: "es_pi_1", language: .spanish, dialect: dialect, text: "Llovía mucho cuando entramos al café.", cefr: .b1, ipa: "/ʎoˈbi.a ˈmu.tʃo ˈkwan.do enˈtɾa.mos/", lemmas: ["llover", "entrar", "café"], gloss: "It was raining heavily when we entered the café."), axis: .verbTense),
                            B.slot(sceneID: "scn_train_station", conceptKey: "train_past_missed", contrastValue: "preterito_event",
                                   sentence: B.sentence(id: "es_pi_2", language: .spanish, dialect: dialect, text: "Ayer perdí el tren de las ocho.", cefr: .b1, ipa: "/aˈʝeɾ peɾˈði el tɾen/", lemmas: ["perder", "tren"], gloss: "Yesterday I missed the eight o'clock train."), axis: .verbTense),
                            B.slot(sceneID: "scn_u3_woman_walk_in_park", conceptKey: "park_habitual_imperfecto", contrastValue: "imperfecto_habit",
                                   sentence: B.sentence(id: "es_pi_3", language: .spanish, dialect: dialect, text: "Antes caminaba por el parque cada tarde.", cefr: .b1, ipa: "/ˈan.tes ka.miˈna.ba poɾ el ˈpaɾ.ke/", lemmas: ["caminar", "parque"], gloss: "Before, I used to walk through the park every afternoon."), axis: .verbTense),
                            B.slot(sceneID: "scn_u4_cafe_order_drink", conceptKey: "cafe_polite_quisiera", contrastValue: "formal_quisiera",
                                   sentence: B.sentence(id: "es_pi_4", language: .spanish, dialect: dialect, text: "Quisiera un café solo y una tostada.", cefr: .b1, ipa: "/kiˈsje.ɾa uŋ kaˈfe ˈso.lo/", lemmas: ["querer", "café"], gloss: "I would like a black coffee and toast."), axis: .register)
                        ]
                    )
                ],
                mastery: b1Mastery
            ),

            ImmersionModule(
                id: "es_imm_b1_por_para", language: .spanish, tier: .b1,
                title: "Por vs. Para in Context",
                subtitle: "Distinguish purpose/destination (para) from route/cause (por)",
                contrastAxis: .preposition, icon: "map.fill",
                drills: [
                    B.grid(
                        id: "es_b1_pp1", language: .spanish, dialect: dialect, axis: .preposition, cefr: .b1, targetIndex: 1,
                        hint: "« Para » indica destinatario o propósito; « por » indica recorrido o causa.",
                        slots: [
                            B.slot(sceneID: "scn_u3_woman_walk_in_park", conceptKey: "park_route_por", contrastValue: "por_route",
                                   sentence: B.sentence(id: "es_pp_1", language: .spanish, dialect: dialect, text: "Caminamos por el parque al atardecer.", cefr: .b1, ipa: "/ka.miˈna.mos poɾ el ˈpaɾ.ke/", lemmas: ["caminar", "por", "parque"], gloss: "We walk through the park at sunset."), axis: .preposition),
                            B.slot(sceneID: "scn_u4_cafe_order_drink", conceptKey: "cafe_para_mi", contrastValue: "para_recipient",
                                   sentence: B.sentence(id: "es_pp_2", language: .spanish, dialect: dialect, text: "Este café con leche es para mí.", cefr: .b1, ipa: "/ˈes.te kaˈfe kon ˈle.tʃe es ˈpa.ɾa mi/", lemmas: ["café", "para"], gloss: "This latte is for me."), axis: .preposition),
                            B.slot(sceneID: "scn_train_ticket", conceptKey: "train_para_destination", contrastValue: "para_destination",
                                   sentence: B.sentence(id: "es_pp_3", language: .spanish, dialect: dialect, text: "El tren sale para Sevilla a las diez.", cefr: .b1, ipa: "/el tɾen ˈsa.le ˈpa.ɾa seˈbi.ʎa/", lemmas: ["tren", "salir", "para"], gloss: "The train leaves for Seville at ten."), axis: .preposition),
                            B.slot(sceneID: "scn_office_meeting", conceptKey: "office_por_cause", contrastValue: "por_reason",
                                   sentence: B.sentence(id: "es_pp_4", language: .spanish, dialect: dialect, text: "Gracias por confirmar la reunión.", cefr: .b1, ipa: "/ˈɡɾa.θjas poɾ koɱ.fiɾˈmaɾ/", lemmas: ["gracias", "por", "reunión"], gloss: "Thank you for confirming the meeting."), axis: .preposition)
                        ]
                    )
                ],
                mastery: b1Mastery
            ),

            // MARK: B2
            ImmersionModule(
                id: "es_imm_b2_subjuntivo", language: .spanish, tier: .b2,
                title: "Subjuntivo: Wishes, Doubt & Concession",
                subtitle: "Trigger subjunctive cleanly after espero que, no creo que, and aunque",
                contrastAxis: .verbTense, icon: "crown.fill",
                drills: [
                    B.grid(
                        id: "es_b2_s1", language: .spanish, dialect: dialect, axis: .verbTense, cefr: .b2, targetIndex: 0,
                        hint: "« Espero que » exige subjuntivo (llegue, sea).",
                        slots: [
                            B.slot(sceneID: "scn_train_station", conceptKey: "train_espero_que", contrastValue: "subjunctive_wish",
                                   sentence: B.sentence(id: "es_s1_1", language: .spanish, dialect: dialect, text: "Espero que el tren llegue a tiempo.", cefr: .b2, ipa: "/esˈpe.ɾo ke el tɾen ˈʎe.ɣe a ˈtjem.po/", lemmas: ["esperar", "tren", "llegar"], gloss: "I hope the train arrives on time."), axis: .verbTense),
                            B.slot(sceneID: "scn_film_debate", conceptKey: "film_no_creo_que", contrastValue: "subjunctive_doubt",
                                   sentence: B.sentence(id: "es_s1_2", language: .spanish, dialect: dialect, text: "No creo que esta película sea demasiado larga.", cefr: .b2, ipa: "/no ˈkɾe.o ke ˈes.ta peˈli.ku.la ˈse.a/", lemmas: ["creer", "película", "ser"], gloss: "I don't think this movie is too long."), axis: .verbTense),
                            B.slot(sceneID: "scn_restaurant_complaint", conceptKey: "restaurant_aunque", contrastValue: "subjunctive_concession",
                                   sentence: B.sentence(id: "es_s1_3", language: .spanish, dialect: dialect, text: "Aunque el plato esté rico, llegó frío.", cefr: .b2, ipa: "/ˈaʊ̯ŋ.ke el ˈpla.to esˈte ˈri.ko/", lemmas: ["aunque", "plato", "estar"], gloss: "Even though the dish is tasty, it arrived cold."), axis: .verbTense),
                            B.slot(sceneID: "scn_office_meeting", conceptKey: "office_es_necesario", contrastValue: "subjunctive_necessity",
                                   sentence: B.sentence(id: "es_s1_4", language: .spanish, dialect: dialect, text: "Es necesario que revisemos el informe hoy.", cefr: .b2, ipa: "/es ne.θeˈsa.ɾjo ke re.biˈse.mos/", lemmas: ["revisar", "informe"], gloss: "It is necessary that we review the report today."), axis: .verbTense)
                        ]
                    )
                ],
                mastery: b2Mastery
            ),

            ImmersionModule(
                id: "es_imm_b2_usted_register", language: .spanish, tier: .b2,
                title: "Formal Usted & Diplomatic Tone",
                subtitle: "Contrast formal usted + conditional against casual tú",
                contrastAxis: .register, icon: "briefcase.fill",
                drills: [
                    B.grid(
                        id: "es_b2_r1", language: .spanish, dialect: dialect, axis: .register, cefr: .b2, targetIndex: 1,
                        hint: "« ¿Podría usted…? » usa condicional de cortesía en registro formal.",
                        slots: [
                            B.slot(sceneID: "scn_cafe_informal", conceptKey: "cafe_informal", contrastValue: "informal_tu",
                                   sentence: B.sentence(id: "es_b2r_1", language: .spanish, dialect: dialect, text: "¿Quedamos en la plaza a las ocho?", cefr: .b2, ipa: "/keˈða.mos en la ˈpla.θa/", lemmas: ["quedar", "plaza"], gloss: "Shall we meet in the square at eight?"), axis: .register),
                            B.slot(sceneID: "scn_office_formal", conceptKey: "office_formal", contrastValue: "formal_usted",
                                   sentence: B.sentence(id: "es_b2r_2", language: .spanish, dialect: dialect, text: "¿Podría usted confirmar la hora de la reunión?", cefr: .b2, ipa: "/poˈðɾi.a usˈteð koɱ.fiɾˈmaɾ/", lemmas: ["poder", "confirmar", "reunión"], gloss: "Could you confirm the time of the meeting?"), axis: .register),
                            B.slot(sceneID: "scn_restaurant_formal", conceptKey: "restaurant_diplomatic", contrastValue: "formal_disculpe",
                                   sentence: B.sentence(id: "es_b2r_3", language: .spanish, dialect: dialect, text: "Disculpe, me parece que hay un error en la cuenta.", cefr: .b2, ipa: "/disˈkul.pe me paˈɾe.θe ke aj un eˈroɾ/", lemmas: ["disculpar", "error", "cuenta"], gloss: "Excuse me, I think there is an error on the bill."), axis: .register),
                            B.slot(sceneID: "scn_book_review", conceptKey: "book_casual", contrastValue: "informal_opinion",
                                   sentence: B.sentence(id: "es_b2r_4", language: .spanish, dialect: dialect, text: "La verdad, esa novela me sorprendió muchísimo.", cefr: .b2, ipa: "/la beɾˈðað ˈe.sa noˈbe.la/", lemmas: ["novela", "sorprender"], gloss: "Honestly, that novel surprised me a lot."), axis: .register)
                        ]
                    )
                ],
                mastery: b2Mastery
            )
        ]
    }

    static func phonemeModules(dialect: EFIGSDialect = .esES) -> [PhonemeModule] {
        [
            PhonemeModule(
                id: "es_pho_a1_tap_trill", language: .spanish, tier: .a1,
                title: "Tap /ɾ/ vs. Trill /r/ (pero / perro)",
                subtitle: "Contrast a single quick flap with a 2–3 pulse alveolar trill",
                targetIPABadge: "/r/ vs /ɾ/", contrastPair: "perro /ˈpe.ro/ · pero /ˈpe.ɾo/",
                articulationFocus: "Keep the tongue tip loose against the alveolar ridge and sustain airflow for rr and word-initial r.",
                icon: "waveform",
                sentences: [
                    B.sentence(id: "es_p_a1_1", language: .spanish, dialect: dialect, text: "El perro corre rápido.", cefr: .a1, ipa: "/el ˈpe.ro ˈko.re ˈra.pi.ðo/", lemmas: ["perro", "correr"], gloss: "The dog runs fast."),
                    B.sentence(id: "es_p_a1_2", language: .spanish, dialect: dialect, text: "Pero la manzana roja es cara.", cefr: .a1, ipa: "/ˈpe.ɾo la manˈθa.na ˈro.xa es ˈka.ɾa/", lemmas: ["manzana", "rojo"], gloss: "But the red apple is expensive.")
                ]
            ),
            PhonemeModule(
                id: "es_pho_a1_five_vowels", language: .spanish, tier: .a1,
                title: "Crisp Five-Vowel System /a, e, i, o, u/",
                subtitle: "Eliminate diphthongs and unstressed schwa reduction",
                targetIPABadge: "/a · e · i · o · u/", contrastPair: "mesa · taza · agua · libro",
                articulationFocus: "Hold every vowel short, pure, and steady—no English off-glides on /e/ or /o/.",
                icon: "mouth.fill",
                sentences: [
                    B.sentence(id: "es_p_a1_3", language: .spanish, dialect: dialect, text: "La taza blanca está en la mesa.", cefr: .a1, ipa: "/la ˈta.θa ˈblaŋ.ka esˈta en la ˈme.sa/", lemmas: ["taza", "blanco", "mesa"], gloss: "The white cup is on the table."),
                    B.sentence(id: "es_p_a1_4", language: .spanish, dialect: dialect, text: "El hombre come pan y bebe agua.", cefr: .a1, ipa: "/el ˈom.bɾe ˈko.me pan i ˈbe.be ˈa.ɣwa/", lemmas: ["hombre", "comer", "agua"], gloss: "The man eats bread and drinks water.")
                ]
            ),
            PhonemeModule(
                id: "es_pho_a2_distincion_seseo", language: .spanish, tier: .a2,
                title: "Castilian /θ/ vs. Latin American /s/",
                subtitle: "Practice z and ce/ci cleanly in your chosen Spanish dialect",
                targetIPABadge: dialect == .esMX ? "/s/ (seseo)" : "/θ/ (distinción)",
                contrastPair: "taza · manzana · plaza",
                articulationFocus: dialect == .esMX ? "Use a crisp alveolar /s/ consistently across s, z, and ce/ci." : "Place tongue tip lightly between teeth for z and ce/ci while keeping s alveolar.",
                icon: "globe",
                sentences: [
                    B.sentence(id: "es_p_a2_1", language: .spanish, dialect: dialect, text: "Una taza y cinco manzanas en la plaza.", cefr: .a2, ipa: dialect == .esMX ? "/ˈu.na ˈta.sa i ˈsiŋ.ko manˈsa.nas en la ˈpla.sa/" : "/ˈu.na ˈta.θa i ˈθiŋ.ko manˈθa.nas en la ˈpla.θa/", lemmas: ["taza", "manzana", "plaza"], gloss: "A cup and five apples in the square."),
                    B.sentence(id: "es_p_a2_2", language: .spanish, dialect: dialect, text: "Gracias, el azul me gusta mucho.", cefr: .a2, ipa: dialect == .esMX ? "/ˈɡɾa.sjas el aˈsul me ˈɡus.ta ˈmu.tʃo/" : "/ˈɡɾa.θjas el aˈθul me ˈɡus.ta ˈmu.tʃo/", lemmas: ["gracias", "azul"], gloss: "Thank you, I like the blue one a lot.")
                ]
            ),
            PhonemeModule(
                id: "es_pho_a2_jota_x", language: .spanish, tier: .a2,
                title: "Velar Fricative /x/ (jota & ge/gi)",
                subtitle: "Produce crisp velar friction rather than soft English /h/",
                targetIPABadge: "/x/", contrastPair: "rojo /ˈro.xo/ · mujer /muˈxeɾ/",
                articulationFocus: "Raise the back of the tongue toward the soft palate for audible airflow in rojo, mujer, and bajo.",
                icon: "wind",
                sentences: [
                    B.sentence(id: "es_p_a2_3", language: .spanish, dialect: dialect, text: "La mujer elige el libro rojo.", cefr: .a2, ipa: "/la muˈxeɾ eˈli.xe el ˈli.bɾo ˈro.xo/", lemmas: ["mujer", "libro", "rojo"], gloss: "The woman chooses the red book."),
                    B.sentence(id: "es_p_a2_4", language: .spanish, dialect: dialect, text: "El gato descansa debajo de la mesa.", cefr: .a2, ipa: "/el ˈɡa.to desˈkan.sa deˈba.xo de la ˈme.sa/", lemmas: ["gato", "mesa"], gloss: "The cat rests under the table.")
                ]
            ),
            PhonemeModule(
                id: "es_pho_b1_lexical_stress", language: .spanish, tier: .b1,
                title: "Lexical Stress Shifts (bebio vs. bebió)",
                subtitle: "Match vDSP syllable energy peaks to written tilde accents",
                targetIPABadge: "ˈStress", contrastPair: "ˈhablo · haˈbló · caˈfé",
                articulationFocus: "Spanish stress changes verb tense and person—hit the accented syllable with clean energy.",
                icon: "bolt.fill",
                sentences: [
                    B.sentence(id: "es_p_b1_1", language: .spanish, dialect: dialect, text: "Ayer bebió café y pagó la cuenta.", cefr: .b1, ipa: "/aˈʝeɾ beˈbjo kaˈfe i paˈɣo la ˈkwen.ta/", lemmas: ["beber", "café", "pagar"], gloss: "Yesterday she drank coffee and paid the bill."),
                    B.sentence(id: "es_p_b1_2", language: .spanish, dialect: dialect, text: "El médico llegó rápido al hospital.", cefr: .b1, ipa: "/el ˈme.ði.ko ʎeˈɣo ˈra.pi.ðo/", lemmas: ["llegar", "rápido"], gloss: "The doctor arrived quickly at the hospital.")
                ]
            ),
            PhonemeModule(
                id: "es_pho_b1_lenition", language: .spanish, tier: .b1,
                title: "Intervocalic Softening /β, ð, ɣ/",
                subtitle: "Soften b/v, d, g between vowels into smooth approximants",
                targetIPABadge: "/β · ð · ɣ/", contrastPair: "todo /ˈto.ðo/ · agua /ˈa.ɣwa/",
                articulationFocus: "Keep airflow moving gently through intervocalic b/d/g instead of full English stop bursts.",
                icon: "sparkles",
                sentences: [
                    B.sentence(id: "es_p_b1_3", language: .spanish, dialect: dialect, text: "Bebe todo el agua helada.", cefr: .b1, ipa: "/ˈbe.be ˈto.ðo el ˈa.ɣwa eˈla.ða/", lemmas: ["beber", "agua"], gloss: "Drink all the ice-cold water."),
                    B.sentence(id: "es_p_b1_4", language: .spanish, dialect: dialect, text: "Cada sábado caminaba por el prado.", cefr: .b1, ipa: "/ˈka.ða ˈsa.ba.ðo ka.miˈna.ba/", lemmas: ["caminar"], gloss: "Every Saturday I walked through the meadow.")
                ]
            ),
            PhonemeModule(
                id: "es_pho_b2_sinalefa", language: .spanish, tier: .b2,
                title: "Sinalefa & Vowel Linking",
                subtitle: "Glide adjacent word-boundary vowels smoothly without glottal breaks",
                targetIPABadge: "V‿V", contrastPair: "va‿a‿entrar · la‿hora",
                articulationFocus: "Merge identical or adjacent vowels smoothly across words for authentic Spanish rhythm.",
                icon: "link",
                sentences: [
                    B.sentence(id: "es_p_b2_1", language: .spanish, dialect: dialect, text: "Ella va a entrar a la oficina ahora.", cefr: .b2, ipa: "/ˈe.ʎa ba‿a‿enˈtɾaɾ a la‿o.fiˈθi.na aˈo.ɾa/", lemmas: ["ir", "entrar"], gloss: "She is going to enter the office now."),
                    B.sentence(id: "es_p_b2_2", language: .spanish, dialect: dialect, text: "Espero que el informe esté listo hoy.", cefr: .b2, ipa: "/esˈpe.ɾo ke‿el iɱˈfoɾ.me‿esˈte ˈlis.to oj/", lemmas: ["esperar", "informe"], gloss: "I hope the report is ready today.")
                ]
            ),
            PhonemeModule(
                id: "es_pho_b2_palatal_n_ll", language: .spanish, tier: .b2,
                title: "Palatal /ɲ/ (ñ) & Rapid Trill Clusters",
                subtitle: "Maintain crisp /ɲ/ and sustained /r/ at conversational speed",
                targetIPABadge: "/ɲ · r/", contrastPair: "mañana · España · ferrocarril",
                articulationFocus: "Distinguish palatal /ɲ/ from /n+j/ and keep syllable-timed cadence steady.",
                icon: "music.note",
                sentences: [
                    B.sentence(id: "es_p_b2_3", language: .spanish, dialect: dialect, text: "Mañana recorreremos las montañas de España.", cefr: .b2, ipa: "/maˈɲa.na re.ko.reˈɾe.mos las monˈta.ɲas/", lemmas: ["mañana", "recorrer"], gloss: "Tomorrow we will travel through the mountains of Spain."),
                    B.sentence(id: "es_p_b2_4", language: .spanish, dialect: dialect, text: "El ferrocarril regional llega puntual cada año.", cefr: .b2, ipa: "/el fe.ro.kaˈril re.xjoˈnal ˈʎe.ɣa/", lemmas: ["llegar", "año"], gloss: "The regional railway arrives on time every year.")
                ]
            )
        ]
    }

    static func roleplayModules(dialect: EFIGSDialect = .esES) -> [RoleplayModule] {
        let a1 = LearnerMasterySnapshot(language: .spanish, cefrLevel: .a1, knownLemmas: ["hola", "el", "un", "manzana", "agua", "café", "gracias", "perro"])
        let a2 = LearnerMasterySnapshot(language: .spanish, cefrLevel: .a2, knownLemmas: a1.knownLemmas.union(["taza", "mesa", "rojo", "blanco", "parque", "cuenta", "no", "estar"]))
        let b1 = LearnerMasterySnapshot(language: .spanish, cefrLevel: .b1, knownLemmas: a2.knownLemmas.union(["tren", "billete", "estación", "por", "para", "ayer"]))
        let b2 = LearnerMasterySnapshot(language: .spanish, cefrLevel: .b2, knownLemmas: b1.knownLemmas.union(["disculpar", "plato", "película", "reunión", "aunque"]))

        return [
            RoleplayModule(
                id: "es_rp_a1_park", language: .spanish, tier: .a1,
                title: "Merienda en el Parque", subtitle: "Greet a friend and share apples and cold water",
                personaName: "Diego", objective: "Greet Diego and choose two snacks",
                scenarioBrief: "Relaxing afternoon in Retiro Park with apples and cold water.",
                openingLine: "¡Hola! Tengo manzanas rojas y agua fría. ¿Quieres una manzana o agua?",
                validSceneIDs: ["scn_u1_man_eat_apple", "scn_u1_woman_drink_water", "scn_dog_runs"],
                starterPrompts: ["¡Hola! Quiero una manzana roja, gracias.", "Agua fría, por favor.", "¡El perro corre rápido!"],
                mastery: a1, icon: "tree.fill"
            ),
            RoleplayModule(
                id: "es_rp_a1_plaza", language: .spanish, tier: .a1,
                title: "Café en la Plaza", subtitle: "Order a coffee and ask for a table",
                personaName: "Lucía", objective: "Order a coffee and thank the server",
                scenarioBrief: "Morning coffee at a bright terrace in Madrid.",
                openingLine: "¡Buenos días! ¿Qué desea tomar hoy en la terraza?",
                validSceneIDs: ["scn_u4_cafe_enter_greet", "scn_u4_cafe_order_drink", "scn_u4_cafe_pay_bill"],
                starterPrompts: ["¡Buenos días! Un café con leche, por favor.", "Y una tostada, gracias.", "Muchas gracias, hasta luego."],
                mastery: a1, icon: "cup.and.saucer.fill"
            ),
            RoleplayModule(
                id: "es_rp_a2_market", language: .spanish, tier: .a2,
                title: "En el Mercado Central", subtitle: "Compare colors and decline with no",
                personaName: "Carlos", objective: "Decline red apples and pick green ones",
                scenarioBrief: "Buying fruit at a vibrant neighborhood mercado.",
                openingLine: "¡Hola! Hoy tengo manzanas rojas fresquísimas. ¿Le pongo un kilo?",
                validSceneIDs: ["scn_u2_apple_red", "scn_u2_apple_green", "scn_u2_man_no_drink"],
                starterPrompts: ["No, hoy no quiero manzanas rojas.", "Prefiero las manzanas verdes.", "¡Perfecto, muchas gracias!"],
                mastery: a2, icon: "basket.fill"
            ),
            RoleplayModule(
                id: "es_rp_a2_cafe_bill", language: .spanish, tier: .a2,
                title: "Desayuno y Cuenta", subtitle: "Order politely, comment on your coffee, and pay",
                personaName: "Marta", objective: "Use quisiera and request la cuenta",
                scenarioBrief: "Unit 4 Milestone at a cozy café in Valencia.",
                openingLine: "¡Hola! Siéntese en la mesa de la esquina. ¿Qué le apetece pedir?",
                validSceneIDs: ["scn_u4_cafe_enter_greet", "scn_u4_cafe_order_drink", "scn_u4_woman_present_coffee", "scn_u4_cafe_pay_bill"],
                starterPrompts: ["Quisiera un café solo, por favor.", "¡Está buenísimo, gracias!", "¿Me trae la cuenta, por favor?"],
                mastery: a2, icon: "storefront.fill"
            ),
            RoleplayModule(
                id: "es_rp_b1_renfe", language: .spanish, tier: .b1,
                title: "Cambio de Billete AVE", subtitle: "Use pretérito and por/para to rebook a missed train",
                personaName: "Taquilla Renfe", objective: "Explain why you missed the train and confirm the next one",
                scenarioBrief: "You missed your AVE train to Seville due to rain traffic and need to exchange tickets.",
                openingLine: "Buenos días. ¿En qué puedo ayudarle hoy en la estación?",
                validSceneIDs: ["scn_train_station", "scn_train_ticket", "scn_weather_rain"],
                starterPrompts: ["Perdí el tren para Sevilla por la lluvia.", "¿Podría cambiar mi billete para el siguiente?", "¿A qué hora sale el próximo AVE?"],
                mastery: b1, icon: "tram.fill"
            ),
            RoleplayModule(
                id: "es_rp_b1_directions", language: .spanish, tier: .b1,
                title: "Camino por el Parque", subtitle: "Ask directions using por, para, and estar",
                personaName: "Elena", objective: "Confirm the walking route through the park",
                scenarioBrief: "Navigating a new Spanish city on foot.",
                openingLine: "¡Hola! ¿Buscas la estación de tren o un buen café por aquí?",
                validSceneIDs: ["scn_u3_woman_walk_in_park", "scn_u3_woman_walk_into_park", "scn_train_station"],
                starterPrompts: ["Busco la estación para ir a Sevilla.", "¿Puedo caminar por el parque?", "¡Mil gracias por tu ayuda!"],
                mastery: b1, icon: "map.fill"
            ),
            RoleplayModule(
                id: "es_rp_b2_restaurant", language: .spanish, tier: .b2,
                title: "Cena Formal en Madrid", subtitle: "Handle a lukewarm dish and bill fix using usted & subjuntivo",
                personaName: "Camarero", objective: "Use aunque + subjunctive and polite conditional",
                scenarioBrief: "Resolve a kitchen slip-up and billing error smoothly at an upscale Madrid restaurant.",
                openingLine: "Buenas noches. ¿Está todo a su gusto esta noche?",
                validSceneIDs: ["scn_restaurant_formal", "scn_restaurant_complaint", "scn_u4_cafe_pay_bill"],
                starterPrompts: ["Aunque el plato esté rico, llegó un poco frío.", "¿Podría calentarlo un momento, por favor?", "Disculpe, creo que hay un error en la cuenta."],
                mastery: b2, icon: "fork.knife"
            ),
            RoleplayModule(
                id: "es_rp_b2_cinema", language: .spanish, tier: .b2,
                title: "Tertulia de Cine", subtitle: "Debate a film using no creo que + subjuntivo",
                personaName: "Javier", objective: "Offer a nuanced critique and suggest another movie",
                scenarioBrief: "Post-screening conversation at an independent cinema in Barcelona.",
                openingLine: "¿Y bien, qué te pareció la película? A mí el final me pareció demasiado rápido.",
                validSceneIDs: ["scn_film_debate", "scn_book_review", "scn_cafe_informal"],
                starterPrompts: ["No creo que la película sea demasiado larga.", "Espero que el director haga otra pronto.", "¿Me recomiendas otra película española?"],
                mastery: b2, icon: "film.fill"
            )
        ]
    }
}
