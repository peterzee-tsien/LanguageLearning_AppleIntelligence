import Foundation
import Testing
@testable import VerbaCore
@testable import VerbaCurriculum
@testable import VerbaSpeech
@testable import VerbaAI
@testable import VerbaUI

// MARK: - Multi-Dimensional FSRS v4/v5 Tests

@Suite("FSRSEngine Multi-Dimensional Scheduler")
struct FSRSEngineTests {
    let engine = FSRSEngine()
    let baseDate = Date(timeIntervalSince1970: 1_760_000_000)

    @Test("Power-law forgetting curve satisfies R(t = S, S) ≈ 0.90")
    func powerLawCalibration() {
        let stability = 12.5
        let rAtStability = engine.retrievability(elapsedDays: stability, stability: stability)
        #expect(abs(rAtStability - 0.90) < 1e-6)

        let rAtZero = engine.retrievability(elapsedDays: 0.0, stability: stability)
        #expect(abs(rAtZero - 1.0) < 1e-9)
    }

    @Test("First review orders intervals monotonically: again < hard < good < easy")
    func initialReviewMonotonicOrdering() {
        let node = MemoryNodeID(dimension: .lexical, language: .french, key: "pomme")
        let freshCard = FSRSCardState(nodeID: node, dueDate: baseDate)

        let again = engine.review(card: freshCard, rating: .again, now: baseDate)
        let hard = engine.review(card: freshCard, rating: .hard, now: baseDate)
        let good = engine.review(card: freshCard, rating: .good, now: baseDate)
        let easy = engine.review(card: freshCard, rating: .easy, now: baseDate)

        #expect(again.nextIntervalDays < hard.nextIntervalDays)
        #expect(hard.nextIntervalDays < good.nextIntervalDays)
        #expect(good.nextIntervalDays < easy.nextIntervalDays)
        #expect(again.updatedCard.lapses == 1)
        #expect(good.updatedCard.lapses == 0)
    }

    @Test("Subsequent review grows stability on recall and reduces stability on lapse")
    func recallGrowthAndLapseDrop() {
        let node = MemoryNodeID(dimension: .morphosyntax, language: .german, key: "de:akk_dat_motion")
        let initial = engine.review(card: FSRSCardState(nodeID: node, dueDate: baseDate), rating: .good, now: baseDate)

        let threeDaysLater = baseDate.addingTimeInterval(3.0 * 86_400.0)
        let recallOutcome = engine.review(card: initial.updatedCard, rating: .good, now: threeDaysLater)
        let lapseOutcome = engine.review(card: initial.updatedCard, rating: .again, now: threeDaysLater)

        #expect(recallOutcome.updatedCard.stability > initial.updatedCard.stability)
        #expect(lapseOutcome.updatedCard.stability < initial.updatedCard.stability)
        #expect(lapseOutcome.updatedCard.lapses == 1)
        #expect(lapseOutcome.updatedCard.state == .relearning)
    }

    @Test("Same-day FSRS-5 review applies short-term stability equation")
    func sameDayShortTermReview() {
        let node = MemoryNodeID(dimension: .phoneme, language: .italian, key: "it:geminate_ll")
        let first = engine.review(card: FSRSCardState(nodeID: node, dueDate: baseDate), rating: .good, now: baseDate)
        let twoHoursLater = baseDate.addingTimeInterval(2.0 * 3_600.0)

        let second = engine.review(card: first.updatedCard, rating: .good, now: twoHoursLater)
        #expect(second.updatedCard.stability > first.updatedCard.stability)
        #expect(second.updatedCard.reps == 2)
    }

    @Test("Multi-dimensional store isolates .lexical, .morphosyntax, and .phoneme states")
    func multiDimensionalIsolation() async {
        let store = MultiDimensionalFSRSStore(engine: engine)
        let observation = UtteranceObservation(
            lexicalRatings: ["pomme": .easy],
            morphosyntaxRatings: ["number": .good],
            phonemeRatings: ["fr:y_vs_u": .again]
        )

        await store.record(observation: observation, language: .french, now: baseDate)

        let lexCard = await store.card(for: MemoryNodeID(dimension: .lexical, language: .french, key: "pomme"))
        let morphCard = await store.card(for: MemoryNodeID(dimension: .morphosyntax, language: .french, key: "number"))
        let phoneCard = await store.card(for: MemoryNodeID(dimension: .phoneme, language: .french, key: "fr:y_vs_u"))

        #expect(lexCard.stability > morphCard.stability)
        #expect(morphCard.stability > phoneCard.stability)
        #expect(phoneCard.lapses == 1)

        // Mastered lexical lemma should register in i+1 known lemmas even while phoneme node lapsed.
        let mastered = await store.masteredLemmas(for: .french, at: baseDate)
        #expect(mastered.contains("pomme"))
    }
}

// MARK: - Deterministic Neuro-Symbolic LinguisticVerifier Tests

@Suite("LinguisticVerifier EFIGS Rules")
struct LinguisticVerifierTests {
    let repository = InMemorySceneGraphRepository()

    @Test("Valid French sentence passes i+1 gate and injects mandatory liaison /z/")
    func validFrenchSentenceWithLiaison() async throws {
        let verifier = LinguisticVerifier(repository: repository)
        let mastery = LearnerMasterySnapshot(
            language: .french,
            cefrLevel: .a1,
            knownLemmas: ["le", "ami", "manger", "pomme"]
        )

        let result = try await verifier.verifySentence(
            "Les amis mangent la pomme.",
            language: .french,
            dialect: .frFR,
            mastery: mastery
        )

        #expect(result.isValid)
        #expect(result.issues.isEmpty)
        #expect(result.knownLemmaRatio == 1.0)
        #expect(result.detectedLiaisonPairs.count == 1)
        #expect(result.detectedLiaisonPairs.first?.0 == "les")
        #expect(result.detectedLiaisonPairs.first?.1 == "amis")
        #expect(result.verifiedSentence?.ipaTokens.contains(where: { $0.isLiaisonSegment && $0.symbol == "z" }) == true)
    }

    @Test("Hallucinated or unverified conjugation is rejected deterministically")
    func rejectsHallucinatedVerbForm() async throws {
        let verifier = LinguisticVerifier(repository: repository)
        let mastery = LearnerMasterySnapshot(
            language: .french,
            cefrLevel: .a1,
            knownLemmas: ["le", "ami", "manger", "pomme"]
        )

        let result = try await verifier.verifySentence(
            "Les amis mangèrentent la pomme.",
            language: .french,
            dialect: .frFR,
            mastery: mastery
        )

        #expect(!result.isValid)
        #expect(result.issues.contains(.unknownSurfaceForm(token: "mangèrentent")))
        #expect(result.verifiedSentence == nil)
    }

    @Test("Sentence below 85% known lemma threshold fails i+1 check")
    func enforcesIPlusOneMasteryFloor() async throws {
        let verifier = LinguisticVerifier(repository: repository)
        let sparseMastery = LearnerMasterySnapshot(
            language: .german,
            cefrLevel: .a1,
            knownLemmas: ["sie", "in"] // Only 2 of 5 lemmas known = 40% < 85%
        )

        let result = try await verifier.verifySentence(
            "Sie geht in den Park.",
            language: .german,
            dialect: .deDE,
            mastery: sparseMastery
        )

        #expect(!result.isValid)
        #expect(result.knownLemmaRatio < 0.85)
        #expect(result.newLemmas.count > 1)
    }

    @Test("German final-obstruent devoicing metadata is preserved on verified IPA tokens")
    func preservesGermanFinalDevoicing() async throws {
        let verifier = LinguisticVerifier(repository: repository)
        let mastery = LearnerMasterySnapshot(
            language: .german,
            cefrLevel: .a1,
            knownLemmas: ["der", "rad"]
        )

        let result = try await verifier.verifySentence(
            "Das Rad.",
            language: .german,
            dialect: .deDE,
            mastery: mastery
        )

        #expect(result.isValid)
        #expect(result.verifiedSentence?.ipaTokens.contains(where: { $0.isFinalDevoiced && $0.symbol == "t" }) == true)
    }

    @Test("Contrast repair verifier rejects invalid scene IDs or identical sentences")
    func contrastRepairGuardrails() async throws {
        let verifier = LinguisticVerifier(repository: repository)
        let mastery = LearnerMasterySnapshot(
            language: .german,
            cefrLevel: .a1,
            knownLemmas: ["sie", "gehen", "sein", "in", "der", "park"]
        )

        let valid = try await verifier.verifyContrastRepair(
            sentenceA: "Sie geht in den Park.",
            sceneAId: "scn_park_walk_into",
            sentenceB: "Sie ist in dem Park.",
            sceneBId: "scn_park_standing_in",
            microHint: "Bewegung: in den Park.",
            language: .german,
            dialect: .deDE,
            mastery: mastery,
            contrastAxis: .caseMotion
        )
        #expect(valid.isValid)

        let badScene = try await verifier.verifyContrastRepair(
            sentenceA: "Sie geht in den Park.",
            sceneAId: "scn_hallucinated_999",
            sentenceB: "Sie geht in den Park.",
            sceneBId: "scn_park_standing_in",
            microHint: "Bewegung: in den Park.",
            language: .german,
            dialect: .deDE,
            mastery: mastery,
            contrastAxis: .caseMotion
        )
        #expect(!badScene.isValid)
        #expect(badScene.issues.contains(.invalidSceneReference(sceneID: "scn_hallucinated_999")))
        #expect(badScene.issues.contains(.identicalContrastSentences))
    }
}

// MARK: - AFM Pronunciation Generator Criteria & IPA Parsing Tests

@Suite("AFM Pronunciation Difficulty Criteria & Parser")
struct PronunciationGeneratorTests {
    @Test("CEFR difficulty profiles scale word count and target sound density monotonically")
    func difficultyCriteriaMonotonicity() {
        let a1 = PronunciationDifficultyProfile.profile(for: .a1)
        let a2 = PronunciationDifficultyProfile.profile(for: .a2)
        let b1 = PronunciationDifficultyProfile.profile(for: .b1)
        let b2 = PronunciationDifficultyProfile.profile(for: .b2)

        #expect(a1.wordRange.upperBound <= a2.wordRange.upperBound)
        #expect(a2.wordRange.upperBound <= b1.wordRange.upperBound)
        #expect(b1.wordRange.upperBound <= b2.wordRange.upperBound)
        #expect(a1.targetSoundHits.upperBound <= b2.targetSoundHits.upperBound)
        #expect(a1.topicPool.count >= 10)
        #expect(b2.topicPool.count >= 10)
    }

    @Test("IPA parser preserves liaison, geminate duration, long vowels, and primary stress")
    func ipaParserPreservesPhoneticMetadata() {
        let frTokens = PronunciationIPAParser.tokenize(ipa: "/le.z‿a.mi mɑ̃ʒ/", language: .french)
        #expect(frTokens.contains(where: { $0.symbol == "ɑ̃" }))
        #expect(frTokens.contains(where: { $0.isLiaisonSegment }))

        let itTokens = PronunciationIPAParser.tokenize(ipa: "/la ˈpalːa/", language: .italian)
        #expect(itTokens.contains(where: { $0.symbol == "lː" && $0.durationClass == .geminateConsonant }))
        #expect(itTokens.contains(where: { $0.stress == .primary }))

        let deTokens = PronunciationIPAParser.tokenize(ipa: "/das ʁaːt/", language: .german)
        #expect(deTokens.contains(where: { $0.symbol == "aː" && $0.durationClass == .longVowel }))
        #expect(deTokens.contains(where: { $0.symbol == "t" && $0.isFinalDevoiced }))
    }

    @Test("Randomized pronunciation generator produces valid tokens and respects anti-repetition")
    func generatorAntiRepetition() async {
        let tutor = TutorEngine(repository: InMemorySceneGraphRepository())
        let first = await tutor.generateRandomizedPronunciationDrill(
            request: PronunciationGenerationRequest(
                language: .french,
                dialect: .frFR,
                cefrLevel: .a1,
                targetPhonemeFocus: "/y/ vs /u/",
                contrastPairHint: "tu /ty/ · tout /tu/"
            )
        )
        #expect(!first.sentence.text.isEmpty)
        #expect(!first.sentence.ipaTokens.isEmpty)

        let second = await tutor.generateRandomizedPronunciationDrill(
            request: PronunciationGenerationRequest(
                language: .french,
                dialect: .frFR,
                cefrLevel: .a1,
                targetPhonemeFocus: "/y/ vs /u/",
                recentSentences: [first.sentence.text]
            )
        )
        #expect(!second.sentence.text.isEmpty)
        #expect(second.sentence.text != first.sentence.text)
    }

    @Test("Randomized 2x2 immersion generator returns 4 distinct slots and valid target index")
    func immersionGeneratorValidity() async {
        let tutor = TutorEngine(repository: InMemorySceneGraphRepository())
        let outcome = await tutor.generateRandomizedImmersionDrill(
            request: ImmersionGenerationRequest(
                language: .german,
                dialect: .deDE,
                cefrLevel: .a2,
                contrastAxis: .caseMotion
            )
        )
        #expect(outcome.grid.slots.count == 4)
        #expect(outcome.grid.slots.indices.contains(outcome.grid.targetSlotIndex))
        #expect(outcome.grid.targetSlot != nil)
        #expect(!outcome.grid.targetLanguageHint.isEmpty)
    }

    @Test("Randomized roleplay generator returns opening line, objective, and 3 starter prompts")
    func roleplayGeneratorValidity() async {
        let tutor = TutorEngine(repository: InMemorySceneGraphRepository())
        let outcome = await tutor.generateRandomizedRoleplayScenario(
            request: RoleplayGenerationRequest(
                language: .italian,
                dialect: .itIT,
                cefrLevel: .b2,
                settingCategory: .workAndCulture
            )
        )
        #expect(!outcome.title.isEmpty)
        #expect(!outcome.openingLine.isEmpty)
        #expect(!outcome.objective.isEmpty)
        #expect(outcome.starterPrompts.count == 3)
        #expect(!outcome.validSceneIDs.isEmpty)
    }

    @Test("TEF/TCF exam simulator matches official durations and produces subject, examiner reply, and NCLC report")
    func tefTcfExamSimulatorEndToEnd() async {
        #expect(FrenchExamTaskType.tefSectionA.speakingDurationSeconds == 300)
        #expect(FrenchExamTaskType.tefSectionB.speakingDurationSeconds == 600)
        #expect(FrenchExamTaskType.tcfTache1.speakingDurationSeconds == 120)
        #expect(FrenchExamTaskType.tcfTache2.prepDurationSeconds == 120)
        #expect(FrenchExamTaskType.tcfTache2.speakingDurationSeconds == 210)
        #expect(FrenchExamTaskType.tcfTache3.speakingDurationSeconds == 270)

        let tutor = TutorEngine(repository: InMemorySceneGraphRepository())
        let subject = await tutor.generateExamSubject(
            taskType: .tefSectionB,
            targetLevel: .b2,
            dialect: .frCA
        )
        #expect(!subject.subject.documentBody.isEmpty)
        #expect(subject.subject.helpfulStarters.count == 3)

        var transcript: [ExamTranscriptEntry] = [
            ExamTranscriptEntry(speaker: .examiner, text: subject.subject.examinerOpening),
            ExamTranscriptEntry(speaker: .candidate, text: "Écoute, je comprends que tu sois occupé, mais cette semaine sans Wi-Fi nous ferait vraiment du bien.")
        ]
        let turn = await tutor.generateExamExaminerReply(
            candidateUtterance: transcript.last!.text,
            exam: subject,
            transcript: transcript
        )
        #expect(!turn.turn.examinerReply.isEmpty)
        transcript.append(ExamTranscriptEntry(speaker: .examiner, text: turn.turn.examinerReply))

        let eval = await tutor.evaluateExamPerformance(exam: subject, transcript: transcript, elapsedSeconds: 90)
        #expect(!eval.report.estimatedCEFR.isEmpty)
        #expect(eval.report.estimatedNCLC.contains("NCLC"))
        #expect((1...10).contains(eval.report.taskCompletionScore))
        #expect((1...10).contains(eval.report.grammarAccuracyScore))
        #expect(eval.metrics.isPartialEvaluation)
    }

    @Test("IRCC calibrator strictly caps incomplete TEF Section A and enforces CEFR-NCLC alignment")
    func irccCalibrationStrictness() {
        // Empty transcript must never crash (regression test for 1..<0 range trap).
        let emptyMetrics = ExamObjectiveMetrics.compute(transcript: [], taskType: .tefSectionA, elapsedSeconds: 0)
        #expect(emptyMetrics.candidateTurns == 0)
        #expect(emptyMetrics.isPartialEvaluation)

        let partialTranscript = [
            ExamTranscriptEntry(speaker: .examiner, text: "Bonjour, quel poste vous intéresse ?"),
            ExamTranscriptEntry(speaker: .candidate, text: "Bonjour, quels sont les horaires ?"),
            ExamTranscriptEntry(speaker: .examiner, text: "Du lundi au vendredi de 9h à 17h."),
            ExamTranscriptEntry(speaker: .candidate, text: "Quel est le salaire ?")
        ]
        let metrics = ExamObjectiveMetrics.compute(
            transcript: partialTranscript,
            taskType: .tefSectionA,
            elapsedSeconds: 45
        )
        #expect(metrics.questionsAsked == 2)
        #expect(metrics.isPartialEvaluation)
        #expect(metrics.completionRatio < 0.35)

        // Even if AFM returns inflated raw scores + mismatched B1/NCLC 7, calibrator strictly caps & aligns!
        let inflatedRaw = ExamEvaluationReport(
            estimatedCEFR: "B1",
            estimatedNCLC: "NCLC 7",
            taskCompletionScore: 8,
            fluencyCoherenceScore: 8,
            lexicalRangeScore: 8,
            grammarAccuracyScore: 8,
            overallSummary: "Bon début.",
            strengths: ["Clair", "Poli"],
            improvements: ["Poser plus de questions", "Développer"]
        )
        let calibrated = IRCCScoreCalibrator.calibrate(raw: inflatedRaw, metrics: metrics)
        #expect(calibrated.taskCompletionScore <= 3)
        #expect(calibrated.estimatedNCLC != "NCLC 7")
        #expect(calibrated.overallSummary.contains("Évaluation partielle"))

        // Verify official IRCC mapping consistency across the scale.
        #expect(IRCCScoreCalibrator.officialIRCCBand(forWeightedScore: 5.0) == ("B1", "NCLC 5"))
        #expect(IRCCScoreCalibrator.officialIRCCBand(forWeightedScore: 6.0) == ("B1+", "NCLC 6"))
        #expect(IRCCScoreCalibrator.officialIRCCBand(forWeightedScore: 7.0) == ("B2", "NCLC 7"))
        #expect(IRCCScoreCalibrator.officialIRCCBand(forWeightedScore: 8.0) == ("B2", "NCLC 8"))
        #expect(IRCCScoreCalibrator.officialIRCCBand(forWeightedScore: 9.2) == ("C1", "NCLC 10"))
    }

    @Test("Immersion slot templates and validator guarantee 4 visually and textually distinct options")
    func immersionSlotDistinctnessAndValidation() {
        for axis in ContrastAxis.allCases {
            for level in CEFRLevel.allCases {
                let templates = ImmersionSlotTemplateLibrary.templates(for: axis, level: level)
                #expect(!templates.isEmpty)
                for template in templates {
                    #expect(template.count == 4)
                    #expect(Set(template.map(\.sceneConceptKey)).count == 4)
                    #expect(Set(template.map(\.contrastLabel)).count == 4)
                    let visualSigs = template.map {
                        SceneArtworkView.visualSignature(conceptKey: $0.sceneConceptKey, contrastValue: $0.contrastLabel)
                    }
                    #expect(Set(visualSigs).count == 4, "Visual collision for \(axis.rawValue) \(level.rawValue): \(visualSigs)")
                }
            }
        }

        // Duplicate sentences from AFM must be rejected even when assigned distinct slots.
        let assigned = ImmersionSlotTemplateLibrary.pickRotatedTemplate(for: .verbTense, level: .a1)
        let dupQuad = GeneratedImmersionQuad(
            cards: [
                GeneratedImmersionCard(sentence: "L'homme mange une pomme.", sceneConceptKey: "man_eat_apple", contrastLabel: "present tense", englishGloss: "The man eats an apple."),
                GeneratedImmersionCard(sentence: "L'homme mange une pomme.", sceneConceptKey: "man_eat_apple", contrastLabel: "present tense", englishGloss: "The man eats an apple."),
                GeneratedImmersionCard(sentence: "L'homme mange une pomme.", sceneConceptKey: "man_eat_apple", contrastLabel: "present tense", englishGloss: "The man eats an apple."),
                GeneratedImmersionCard(sentence: "L'homme mange une pomme.", sceneConceptKey: "man_eat_apple", contrastLabel: "present tense", englishGloss: "The man eats an apple.")
            ],
            targetLanguageHint: "Regarde l'action."
        )
        #expect(ImmersionQuadValidator.bindAndValidate(raw: dupQuad, assignedSlots: assigned) == nil)

        // Distinct sentences with collapsed AFM keys/labels get bound to the 4 guaranteed-distinct slots!
        let collapsedKeysQuad = GeneratedImmersionQuad(
            cards: [
                GeneratedImmersionCard(sentence: "L'homme mange une pomme.", sceneConceptKey: "man_eat_apple", contrastLabel: "present tense", englishGloss: "The man eats an apple."),
                GeneratedImmersionCard(sentence: "La femme boit de l'eau.", sceneConceptKey: "man_eat_apple", contrastLabel: "present tense", englishGloss: "The woman drinks water."),
                GeneratedImmersionCard(sentence: "L'enfant mange du pain.", sceneConceptKey: "man_eat_apple", contrastLabel: "present tense", englishGloss: "The child eats bread."),
                GeneratedImmersionCard(sentence: "La femme boit un café.", sceneConceptKey: "man_eat_apple", contrastLabel: "present tense", englishGloss: "The woman drinks coffee.")
            ],
            targetLanguageHint: "Regarde l'action."
        )
        let bound = ImmersionQuadValidator.bindAndValidate(raw: collapsedKeysQuad, assignedSlots: assigned)
        #expect(bound != nil)
        #expect(Set(bound!.cards.map(\.sceneConceptKey)).count == 4)
        #expect(Set(bound!.cards.map(\.contrastLabel)).count == 4)
    }

    @Test("ImmersionGridViewModel handles sentences with duplicate lemmas without crashing")
    @MainActor
    func immersionDuplicateLemmasNoCrash() async {
        // Regression test for SIGTRAP in Dictionary(uniqueKeysWithValues:) on "L'homme boit de l'eau."
        // where token "l" appears twice!
        let repeatedLemmaSentence = VerifiedSentence(
            id: "dup_lemma_test",
            language: .french,
            dialect: .frFR,
            text: "L'homme boit de l'eau.",
            cefrLevel: .a1,
            lemmas: ["l", "homme", "boit", "de", "l", "eau"],
            ipaTokens: [],
            ipaTranscription: ""
        )
        let slot = MinimalPairSlot(
            scene: SceneAsset(id: "s0", conceptKey: "man_drink_water", avifResourcePath: "s0.avif"),
            sentence: repeatedLemmaSentence,
            contrastValue: "drink_water"
        )
        let grid = MinimalPairGrid(
            id: "grid_dup_test",
            language: .french,
            dialect: .frFR,
            contrastAxis: .verbTense,
            cefrLevel: .a1,
            slots: [slot],
            targetSlotIndex: 0,
            targetLanguageHint: "Observe l'eau."
        )
        let vm = ImmersionGridViewModel(
            grid: grid,
            ttsEngine: LocalTTSEngine(),
            tutorEngine: TutorEngine(repository: InMemorySceneGraphRepository()),
            fsrsStore: MultiDimensionalFSRSStore(),
            masterySnapshot: LearnerMasterySnapshot(language: .french, cefrLevel: .a1, knownLemmas: [])
        )
        await vm.selectSlot(at: 0)
        #expect(vm.isCorrectAnswer)
    }
}
