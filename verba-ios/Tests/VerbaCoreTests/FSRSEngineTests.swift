import Foundation
import Testing
@testable import VerbaCore
@testable import VerbaCurriculum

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
