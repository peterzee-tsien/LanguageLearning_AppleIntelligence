import Foundation

// MARK: - Multi-Dimensional Knowledge Graph Nodes

/// Verba decomposes every utterance into three orthogonal memory dimensions
/// so a learner who knows a word's meaning (`.lexical`) can still receive targeted
/// repetition on its grammar pattern (`.morphosyntax`) or articulation (`.phoneme`).
public enum KnowledgeDimension: String, CaseIterable, Codable, Hashable, Sendable {
    case lexical
    case morphosyntax
    case phoneme
}

/// Globally unique identifier for a tracked spaced-repetition memory node.
public struct MemoryNodeID: Codable, Hashable, Sendable, CustomStringConvertible {
    public let dimension: KnowledgeDimension
    public let language: EFIGSLanguage
    /// Canonical key within the dimension, e.g. "pomme", "de:akk_dat_motion", "fr:y_vs_u".
    public let key: String

    public init(dimension: KnowledgeDimension, language: EFIGSLanguage, key: String) {
        self.dimension = dimension
        self.language = language
        self.key = key
    }

    public var description: String {
        "\(language.rawValue):\(dimension.rawValue):\(key)"
    }
}

/// FSRS review grade matching the standard 4-point scale.
public enum ReviewRating: Int, CaseIterable, Codable, Hashable, Sendable {
    case again = 1
    case hard = 2
    case good = 3
    case easy = 4
}

/// Lifecycle state of a tracked FSRS memory node.
public enum MemoryNodeState: String, Codable, Hashable, Sendable {
    case new
    case learning
    case review
    case relearning
}

/// Persistent stability/difficulty/retrievability state for a single memory node.
public struct FSRSCardState: Codable, Hashable, Sendable, Identifiable {
    public var id: MemoryNodeID { nodeID }

    public let nodeID: MemoryNodeID
    /// Stability `S` in days (interval at which retrievability drops to 90%).
    public var stability: Double
    /// Difficulty `D` bounded in `[1.0, 10.0]`.
    public var difficulty: Double
    /// Days elapsed since the previous review.
    public var elapsedDays: Double
    /// Scheduled interval in days until the next optimal review.
    public var scheduledDays: Double
    /// Total successful review repetitions.
    public var reps: Int
    /// Number of times the node lapsed (`ReviewRating.again` during review).
    public var lapses: Int
    public var state: MemoryNodeState
    public var lastReviewDate: Date?
    public var dueDate: Date

    public init(
        nodeID: MemoryNodeID,
        stability: Double = 0.0,
        difficulty: Double = 0.0,
        elapsedDays: Double = 0.0,
        scheduledDays: Double = 0.0,
        reps: Int = 0,
        lapses: Int = 0,
        state: MemoryNodeState = .new,
        lastReviewDate: Date? = nil,
        dueDate: Date = Date()
    ) {
        self.nodeID = nodeID
        self.stability = stability
        self.difficulty = difficulty
        self.elapsedDays = elapsedDays
        self.scheduledDays = scheduledDays
        self.reps = reps
        self.lapses = lapses
        self.state = state
        self.lastReviewDate = lastReviewDate
        self.dueDate = dueDate
    }
}

// MARK: - FSRS v4/v5 Parameters

/// Configurable FSRS-5 19-weight model parameters (`w[0]...w[18]`).
public struct FSRSParameters: Codable, Hashable, Sendable {
    /// 19 FSRS-5 weights. Weights 0..16 match FSRS-4.5; weights 17..18 govern same-day stability.
    public let weights: [Double]
    /// Target recall probability at scheduled review time (e.g. 0.90).
    public let requestRetention: Double
    /// Upper cap on scheduled interval (in days).
    public let maximumIntervalDays: Double

    /// Power-law forgetting curve decay exponent (FSRS-4.5 / FSRS-5 standard: -0.5).
    public static let decay: Double = -0.5
    /// Scaling factor calibrated so `R(t = S, S) == 0.9`: `0.9^(1/decay) - 1 = 19/81`.
    public static let factor: Double = 19.0 / 81.0

    public init(
        weights: [Double],
        requestRetention: Double = 0.90,
        maximumIntervalDays: Double = 3650.0
    ) {
        precondition(weights.count == 19, "FSRS-5 requires exactly 19 weights.")
        self.weights = weights
        self.requestRetention = min(max(requestRetention, 0.70), 0.99)
        self.maximumIntervalDays = max(maximumIntervalDays, 1.0)
    }

    /// Standard FSRS-5 default parameter vector.
    public static let standard = FSRSParameters(
        weights: [
            0.40255, 1.18385, 3.173, 15.69105, // w0..w3: initial stability S0(1..4)
            7.1949, 0.5345, 1.4604, 0.0046,    // w4..w7: difficulty initialization & mean reversion
            1.54575, 0.1192, 1.01925,          // w8..w10: recall stability growth
            1.9395, 0.11, 0.29605, 2.2698,     // w11..w14: post-lapse forget stability
            0.2315, 2.9898,                    // w15..w16: hard penalty & easy bonus
            0.51655, 0.6621                    // w17..w18: same-day short-term stability
        ],
        requestRetention: 0.90
    )

    /// Dimension-aware defaults: motor-memory phoneme nodes target slightly tighter retention (0.92),
    /// morphosyntactic grammar nodes target 0.90, and lexical nodes use standard 0.90.
    public static func defaultParameters(for dimension: KnowledgeDimension) -> FSRSParameters {
        switch dimension {
        case .lexical:
            return .standard
        case .morphosyntax:
            return FSRSParameters(
                weights: standard.weights,
                requestRetention: 0.90,
                maximumIntervalDays: 730.0
            )
        case .phoneme:
            return FSRSParameters(
                weights: standard.weights,
                requestRetention: 0.92,
                maximumIntervalDays: 365.0
            )
        }
    }
}

// MARK: - Review Outcome & Multi-Dimensional Batch

public struct FSRSReviewOutcome: Sendable, Equatable {
    public let updatedCard: FSRSCardState
    public let retrievabilityBeforeReview: Double
    public let nextIntervalDays: Double

    public init(
        updatedCard: FSRSCardState,
        retrievabilityBeforeReview: Double,
        nextIntervalDays: Double
    ) {
        self.updatedCard = updatedCard
        self.retrievabilityBeforeReview = retrievabilityBeforeReview
        self.nextIntervalDays = nextIntervalDays
    }
}

/// Multi-dimensional observation extracted from a single Verba exercise turn.
public struct UtteranceObservation: Sendable, Hashable {
    public let lexicalRatings: [String: ReviewRating]
    public let morphosyntaxRatings: [String: ReviewRating]
    public let phonemeRatings: [String: ReviewRating]

    public init(
        lexicalRatings: [String: ReviewRating] = [:],
        morphosyntaxRatings: [String: ReviewRating] = [:],
        phonemeRatings: [String: ReviewRating] = [:]
    ) {
        self.lexicalRatings = lexicalRatings
        self.morphosyntaxRatings = morphosyntaxRatings
        self.phonemeRatings = phonemeRatings
    }
}

// MARK: - Pure Swift 6 FSRS Engine

/// Deterministic, side-effect-free FSRS v4/v5 scheduler supporting separate parameter profiles
/// for `.lexical`, `.morphosyntax`, and `.phoneme` knowledge nodes.
public struct FSRSEngine: Sendable {
    private let parametersByDimension: [KnowledgeDimension: FSRSParameters]

    public init(
        lexical: FSRSParameters = .defaultParameters(for: .lexical),
        morphosyntax: FSRSParameters = .defaultParameters(for: .morphosyntax),
        phoneme: FSRSParameters = .defaultParameters(for: .phoneme)
    ) {
        self.parametersByDimension = [
            .lexical: lexical,
            .morphosyntax: morphosyntax,
            .phoneme: phoneme
        ]
    }

    public func parameters(for dimension: KnowledgeDimension) -> FSRSParameters {
        parametersByDimension[dimension] ?? .standard
    }

    // MARK: Forgetting Curve & Intervals

    /// Computes instantaneous recall probability `R(t, S) = (1 + FACTOR * t / S)^DECAY`.
    public func retrievability(elapsedDays: Double, stability: Double) -> Double {
        guard stability > 0 else { return 0.0 }
        let t = max(0.0, elapsedDays)
        return pow(1.0 + FSRSParameters.factor * t / stability, FSRSParameters.decay)
    }

    /// Computes retrievability of a card at an arbitrary evaluation timestamp.
    public func retrievability(for card: FSRSCardState, at date: Date = Date()) -> Double {
        guard let lastReview = card.lastReviewDate, card.stability > 0 else {
            return card.state == .new ? 0.0 : 1.0
        }
        let elapsed = max(0.0, date.timeIntervalSince(lastReview) / 86_400.0)
        return retrievability(elapsedDays: elapsed, stability: card.stability)
    }

    /// Computes the optimal next interval (in days) where `R(I, S) == requestRetention`.
    public func nextInterval(stability: Double, dimension: KnowledgeDimension) -> Double {
        let params = parameters(for: dimension)
        let rawInterval = (stability / FSRSParameters.factor) * (pow(params.requestRetention, 1.0 / FSRSParameters.decay) - 1.0)
        return min(max(rawInterval, 1.0), params.maximumIntervalDays)
    }

    // MARK: Core FSRS-5 State Equations

    public func initialStability(rating: ReviewRating, dimension: KnowledgeDimension) -> Double {
        let w = parameters(for: dimension).weights
        return max(w[rating.rawValue - 1], 0.01)
    }

    /// FSRS-5 initial difficulty: `D0(G) = w4 - exp(w5 * (G - 1)) + 1`, clamped to `[1, 10]`.
    public func initialDifficulty(rating: ReviewRating, dimension: KnowledgeDimension) -> Double {
        let w = parameters(for: dimension).weights
        let d0 = w[4] - exp(w[5] * Double(rating.rawValue - 1)) + 1.0
        return clampDifficulty(d0)
    }

    /// FSRS-5 difficulty update with mean reversion toward `D0(Easy)`.
    public func nextDifficulty(current: Double, rating: ReviewRating, dimension: KnowledgeDimension) -> Double {
        let w = parameters(for: dimension).weights
        let delta = -w[6] * Double(rating.rawValue - 3)
        // Linear damping keeps extreme difficulty values stable across reviews.
        let linearDamped = current + delta * ((10.0 - current) / 9.0)
        let d0Easy = initialDifficulty(rating: .easy, dimension: dimension)
        let meanReverted = w[7] * d0Easy + (1.0 - w[7]) * linearDamped
        return clampDifficulty(meanReverted)
    }

    /// Stability growth after a successful recall (`hard`, `good`, or `easy`).
    public func nextRecallStability(
        difficulty: Double,
        stability: Double,
        retrievability: Double,
        rating: ReviewRating,
        dimension: KnowledgeDimension
    ) -> Double {
        let w = parameters(for: dimension).weights
        let hardPenalty = (rating == .hard) ? w[15] : 1.0
        let easyBonus = (rating == .easy) ? w[16] : 1.0
        let growth = exp(w[8])
            * (11.0 - difficulty)
            * pow(max(stability, 0.01), -w[9])
            * (exp(w[10] * (1.0 - retrievability)) - 1.0)
            * hardPenalty
            * easyBonus
        return max(stability * (1.0 + growth), 0.01)
    }

    /// Post-lapse stability after forgetting (`again`).
    public func nextForgetStability(
        difficulty: Double,
        stability: Double,
        retrievability: Double,
        dimension: KnowledgeDimension
    ) -> Double {
        let w = parameters(for: dimension).weights
        let sForget = w[11]
            * pow(difficulty, -w[12])
            * (pow(max(stability, 0.01) + 1.0, w[13]) - 1.0)
            * exp(w[14] * (1.0 - retrievability))
        return min(max(sForget, 0.01), max(stability, 0.01))
    }

    /// FSRS-5 short-term (same-day) stability adjustment: `S' = S * exp(w17 * (G - 3 + w18))`.
    public func sameDayStability(
        stability: Double,
        rating: ReviewRating,
        dimension: KnowledgeDimension
    ) -> Double {
        let w = parameters(for: dimension).weights
        return max(stability * exp(w[17] * (Double(rating.rawValue - 3) + w[18])), 0.01)
    }

    // MARK: Scheduling Transition

    /// Applies one review event to a card and returns the updated state and scheduled interval.
    public func review(
        card: FSRSCardState,
        rating: ReviewRating,
        now: Date = Date()
    ) -> FSRSReviewOutcome {
        let dimension = card.nodeID.dimension
        var updated = card

        let elapsedDays: Double
        if let lastReview = card.lastReviewDate {
            elapsedDays = max(0.0, now.timeIntervalSince(lastReview) / 86_400.0)
        } else {
            elapsedDays = 0.0
        }
        updated.elapsedDays = elapsedDays
        updated.lastReviewDate = now
        updated.reps += 1

        let retrievabilityBefore: Double
        let scheduledIntervalDays: Double

        if card.state == .new || card.stability <= 0.0 {
            retrievabilityBefore = 0.0
            let s0 = initialStability(rating: rating, dimension: dimension)
            let d0 = initialDifficulty(rating: rating, dimension: dimension)
            updated.stability = s0
            updated.difficulty = d0

            switch rating {
            case .again:
                updated.state = .learning
                updated.lapses += 1
                scheduledIntervalDays = 1.0 / 144.0 // 10 minutes
            case .hard:
                updated.state = .learning
                scheduledIntervalDays = 0.5 // 12 hours
            case .good:
                updated.state = .review
                scheduledIntervalDays = nextInterval(stability: s0, dimension: dimension)
            case .easy:
                updated.state = .review
                scheduledIntervalDays = nextInterval(stability: s0, dimension: dimension)
            }
        } else {
            retrievabilityBefore = retrievability(elapsedDays: elapsedDays, stability: card.stability)
            let isSameDay = elapsedDays < 1.0
            let nextD = nextDifficulty(current: card.difficulty, rating: rating, dimension: dimension)
            updated.difficulty = nextD

            if isSameDay {
                let sShort = sameDayStability(stability: card.stability, rating: rating, dimension: dimension)
                updated.stability = sShort
                if rating == .again {
                    updated.lapses += 1
                    updated.state = .relearning
                    scheduledIntervalDays = 1.0 / 144.0
                } else {
                    updated.state = .review
                    scheduledIntervalDays = nextInterval(stability: sShort, dimension: dimension)
                }
            } else {
                switch rating {
                case .again:
                    updated.lapses += 1
                    updated.state = .relearning
                    let sForget = nextForgetStability(
                        difficulty: card.difficulty,
                        stability: card.stability,
                        retrievability: retrievabilityBefore,
                        dimension: dimension
                    )
                    updated.stability = sForget
                    scheduledIntervalDays = 1.0 / 96.0 // 15 minutes
                case .hard, .good, .easy:
                    updated.state = .review
                    let sRecall = nextRecallStability(
                        difficulty: card.difficulty,
                        stability: card.stability,
                        retrievability: retrievabilityBefore,
                        rating: rating,
                        dimension: dimension
                    )
                    updated.stability = sRecall
                    let baseInterval = nextInterval(stability: sRecall, dimension: dimension)
                    // Guarantee monotonic ordering: hard <= good <= easy for identical input states.
                    switch rating {
                    case .hard:
                        scheduledIntervalDays = max(1.0, min(baseInterval, card.scheduledDays > 1.0 ? card.scheduledDays * 1.2 : baseInterval))
                    case .good:
                        scheduledIntervalDays = baseInterval
                    case .easy:
                        scheduledIntervalDays = min(parameters(for: dimension).maximumIntervalDays, max(baseInterval, card.scheduledDays + 1.0))
                    case .again:
                        scheduledIntervalDays = 1.0 / 96.0
                    }
                }
            }
        }

        updated.scheduledDays = scheduledIntervalDays
        updated.dueDate = now.addingTimeInterval(scheduledIntervalDays * 86_400.0)

        return FSRSReviewOutcome(
            updatedCard: updated,
            retrievabilityBeforeReview: retrievabilityBefore,
            nextIntervalDays: scheduledIntervalDays
        )
    }

    /// Evaluates whether a node currently counts as "known" for `i+1` linguistic gating.
    public func isMastered(
        card: FSRSCardState,
        at date: Date = Date(),
        minimumRetrievability: Double = 0.80,
        minimumStabilityDays: Double = 2.0
    ) -> Bool {
        guard card.state == .review, card.stability >= minimumStabilityDays else {
            return false
        }
        return retrievability(for: card, at: date) >= minimumRetrievability
    }

    private func clampDifficulty(_ value: Double) -> Double {
        min(max(value, 1.0), 10.0)
    }
}

// MARK: - Actor-Backed Multi-Dimensional Store

/// Thread-safe actor managing the learner's active `.lexical`, `.morphosyntax`, and `.phoneme` FSRS nodes.
public actor MultiDimensionalFSRSStore {
    private let engine: FSRSEngine
    private var cards: [MemoryNodeID: FSRSCardState]

    public init(engine: FSRSEngine = FSRSEngine(), initialCards: [FSRSCardState] = []) {
        self.engine = engine
        self.cards = Dictionary(initialCards.map { ($0.nodeID, $0) }, uniquingKeysWith: { _, latest in latest })
    }

    public func card(for nodeID: MemoryNodeID) -> FSRSCardState {
        cards[nodeID] ?? FSRSCardState(nodeID: nodeID)
    }

    /// Records ratings across lexical, morphosyntax, and phoneme nodes independently from a single utterance.
    @discardableResult
    public func record(
        observation: UtteranceObservation,
        language: EFIGSLanguage,
        now: Date = Date()
    ) -> [FSRSReviewOutcome] {
        var outcomes: [FSRSReviewOutcome] = []

        for (lemma, rating) in observation.lexicalRatings {
            let id = MemoryNodeID(dimension: .lexical, language: language, key: lemma)
            outcomes.append(apply(rating: rating, to: id, now: now))
        }
        for (ruleKey, rating) in observation.morphosyntaxRatings {
            let id = MemoryNodeID(dimension: .morphosyntax, language: language, key: ruleKey)
            outcomes.append(apply(rating: rating, to: id, now: now))
        }
        for (phonemeKey, rating) in observation.phonemeRatings {
            let id = MemoryNodeID(dimension: .phoneme, language: language, key: phonemeKey)
            outcomes.append(apply(rating: rating, to: id, now: now))
        }

        return outcomes
    }

    /// Returns all currently mastered lemmas for `i+1` verification.
    public func masteredLemmas(for language: EFIGSLanguage, at date: Date = Date()) -> Set<String> {
        var known = Set<String>()
        for (id, card) in cards where id.language == language && id.dimension == .lexical {
            if engine.isMastered(card: card, at: date) {
                known.insert(id.key)
            }
        }
        return known
    }

    /// Returns the weakest/most overdue nodes in a given dimension for targeted drill generation.
    public func weakestNodes(
        language: EFIGSLanguage,
        dimension: KnowledgeDimension,
        limit: Int = 5,
        at date: Date = Date()
    ) -> [FSRSCardState] {
        cards.values
            .filter { $0.nodeID.language == language && $0.nodeID.dimension == dimension }
            .sorted { lhs, rhs in
                engine.retrievability(for: lhs, at: date) < engine.retrievability(for: rhs, at: date)
            }
            .prefix(limit)
            .map { $0 }
    }

    private func apply(rating: ReviewRating, to nodeID: MemoryNodeID, now: Date) -> FSRSReviewOutcome {
        let current = cards[nodeID] ?? FSRSCardState(nodeID: nodeID, dueDate: now)
        let outcome = engine.review(card: current, rating: rating, now: now)
        cards[nodeID] = outcome.updatedCard
        return outcome
    }
}
