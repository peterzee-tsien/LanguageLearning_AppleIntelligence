import Foundation
import VerbaCore
#if canImport(CoreML)
import CoreML
#endif
#if canImport(Accelerate)
import Accelerate
#endif

// MARK: - EFIGS 72-Phoneme Vocabulary

/// Pruned EFIGS IPA inventory (~72 phonemes + CTC blank at index 0) shared between
/// the int8 ANE-quantized `Wav2Vec2-XLSR` Core ML model and `EFIGSPhonemeScorer`.
public enum EFIGSPhonemeInventory {
    /// Index 0 is reserved for CTC `<blank>`. Indices 1...72 cover EN, FR, IT, DE, ES contrasts.
    public static let tokens: [String] = [
        "<blank>",
        // Vowels & diphthongs (including French nasals, German front rounded, English tense/lax)
        "i", "iː", "ɪ", "y", "yː", "ʏ", "e", "eː", "ɛ", "ɛː", "ɛ̃",
        "ø", "øː", "œ", "œ̃", "æ", "a", "aː", "ɑ", "ɑ̃", "ɒ",
        "ɔ", "ɔ̃", "o", "oː", "ʊ", "u", "uː", "ə", "ɐ", "ʌ", "ɜː",
        // Plosives
        "p", "b", "t", "d", "k", "ɡ", "ʔ",
        // Nasals
        "m", "n", "ɲ", "ŋ",
        // Fricatives (including EN /θ, ð/, DE /ç, x/, FR/DE /ʁ/, ES /x/)
        "f", "v", "θ", "ð", "s", "z", "ʃ", "ʒ", "ç", "x", "ʁ", "h",
        // Affricates
        "tʃ", "dʒ", "ts", "dz", "pf",
        // Liquids, taps, trills, approximants (IT /ʎ/, ES /ɾ/ vs /r/, EN /ɹ/)
        "l", "ʎ", "r", "ɾ", "ɹ", "j", "w", "ɥ",
        // Geminate markers / secondary length helpers
        "lː", "tː", "pː", "kː", "sː"
    ]

    public static let indexBySymbol: [String: Int] = {
        Dictionary(tokens.enumerated().map { ($0.element, $0.offset) }, uniquingKeysWith: { first, _ in first })
    }()

    public static let blankIndex: Int = 0
}

// MARK: - Acoustic Report Types

/// Traffic-light grading rendered in `PhonemeStudioView`.
public enum PhonemeTrafficLight: String, Codable, Hashable, Sendable {
    case green
    case amber
    case red

    public static func from(score: Double) -> PhonemeTrafficLight {
        if score >= 0.80 { return .green }
        if score >= 0.55 { return .amber }
        return .red
    }
}

/// Per-phoneme Goodness-of-Pronunciation (GOP) alignment result.
public struct PhonemeScore: Identifiable, Codable, Hashable, Sendable {
    public let id: String
    public let targetIPA: String
    /// Highest-posterior phoneme actually observed in the aligned frame window.
    public let observedIPA: String
    /// Raw GOP log-posterior margin: `mean(log P(target) - max_{q != target} log P(q))`.
    public let gopMargin: Double
    /// Sigmoid-calibrated `[0.0, 1.0]` score for UI pills and FSRS grading.
    public let normalizedScore: Double
    public let trafficLight: PhonemeTrafficLight
    public let startTimeSec: Double
    public let endTimeSec: Double
    public let durationMs: Double
    public let expectedDurationClass: PhonemeDurationClass
    public let isLiaison: Bool
    /// Targeted L1→L2 coaching cue when a known substitution is detected (e.g. /u/ for French /y/).
    public let substitutionDiagnostic: String?

    public init(
        id: String = UUID().uuidString,
        targetIPA: String,
        observedIPA: String,
        gopMargin: Double,
        normalizedScore: Double,
        startTimeSec: Double,
        endTimeSec: Double,
        expectedDurationClass: PhonemeDurationClass = .normal,
        isLiaison: Bool = false,
        substitutionDiagnostic: String? = nil
    ) {
        self.id = id
        self.targetIPA = targetIPA
        self.observedIPA = observedIPA
        self.gopMargin = gopMargin
        self.normalizedScore = min(max(normalizedScore, 0.0), 1.0)
        self.trafficLight = PhonemeTrafficLight.from(score: normalizedScore)
        self.startTimeSec = startTimeSec
        self.endTimeSec = endTimeSec
        self.durationMs = max(0.0, (endTimeSec - startTimeSec) * 1000.0)
        self.expectedDurationClass = expectedDurationClass
        self.isLiaison = isLiaison
        self.substitutionDiagnostic = substitutionDiagnostic
    }
}

/// Duration contrast kind evaluated with CTC frame boundaries + `Accelerate`/`vDSP`.
public enum DurationContrastKind: String, Codable, Hashable, Sendable {
    case italianGeminate
    case germanVowelLength
    case spanishTapVsTrill
}

/// Consonant-to-vowel or long-to-short vowel ratio metric for Italian geminates & German vowel length.
public struct DurationRatioMetric: Identifiable, Codable, Hashable, Sendable {
    public let id: String
    public let kind: DurationContrastKind
    public let label: String
    public let measuredRatio: Double
    public let targetMinRatio: Double
    public let targetMaxRatio: Double
    public let passed: Bool

    public init(
        id: String = UUID().uuidString,
        kind: DurationContrastKind,
        label: String,
        measuredRatio: Double,
        targetMinRatio: Double,
        targetMaxRatio: Double
    ) {
        self.id = id
        self.kind = kind
        self.label = label
        self.measuredRatio = measuredRatio
        self.targetMinRatio = targetMinRatio
        self.targetMaxRatio = targetMaxRatio
        self.passed = measuredRatio >= targetMinRatio && measuredRatio <= targetMaxRatio
    }
}

/// Syllable energy envelope report computed via `vDSP` for English & Spanish lexical stress.
public struct StressContourReport: Codable, Hashable, Sendable {
    public let syllableEnergiesDB: [Double]
    public let detectedPrimaryStressIndex: Int?
    public let expectedPrimaryStressIndex: Int?
    public let stressAccuracyScore: Double

    public init(
        syllableEnergiesDB: [Double],
        detectedPrimaryStressIndex: Int?,
        expectedPrimaryStressIndex: Int?,
        stressAccuracyScore: Double
    ) {
        self.syllableEnergiesDB = syllableEnergiesDB
        self.detectedPrimaryStressIndex = detectedPrimaryStressIndex
        self.expectedPrimaryStressIndex = expectedPrimaryStressIndex
        self.stressAccuracyScore = min(max(stressAccuracyScore, 0.0), 1.0)
    }
}

/// Complete local TruAccent acoustic report for a spoken utterance.
public struct AcousticPronunciationReport: Codable, Hashable, Sendable {
    public let language: EFIGSLanguage
    public let overallScore: Double
    public let phonemeScores: [PhonemeScore]
    public let durationMetrics: [DurationRatioMetric]
    public let stressReport: StressContourReport
    public let processingTimeMs: Double
    /// True when thermal/memory guard forced a DSP-only fallback without Core ML CTC.
    public let usedLightweightFallback: Bool

    public init(
        language: EFIGSLanguage,
        overallScore: Double,
        phonemeScores: [PhonemeScore],
        durationMetrics: [DurationRatioMetric],
        stressReport: StressContourReport,
        processingTimeMs: Double,
        usedLightweightFallback: Bool = false
    ) {
        self.language = language
        self.overallScore = min(max(overallScore, 0.0), 1.0)
        self.phonemeScores = phonemeScores
        self.durationMetrics = durationMetrics
        self.stressReport = stressReport
        self.processingTimeMs = processingTimeMs
        self.usedLightweightFallback = usedLightweightFallback
    }

    /// Worst-scoring phoneme (if any fell into `.amber` or `.red`) for targeted coaching.
    public var weakestPhoneme: PhonemeScore? {
        phonemeScores
            .filter { $0.trafficLight != .green }
            .min(by: { $0.normalizedScore < $1.normalizedScore })
    }
}

// MARK: - Core ML CTC + vDSP Phoneme Scorer Actor

/// Actor running the EFIGS-pruned (~72 IPA) int8 ANE Core ML CTC forced aligner,
/// GOP log-posterior margin scorer, and `Accelerate`/`vDSP` duration & stress analyzers.
public actor EFIGSPhonemeScorer {
    private let sampleRate: Double = 16_000.0
    /// Wav2Vec2-XLSR stride: 320 samples = 20 ms per CTC frame at 16 kHz.
    private let frameStrideSeconds: Double = 0.020
    private let modelURL: URL?
    private let thermalGuard: ThermalAndMemoryGuard

    #if canImport(CoreML)
    private var loadedModel: MLModel?
    #endif

    public init(
        modelURL: URL? = nil,
        thermalGuard: ThermalAndMemoryGuard = .shared
    ) {
        self.modelURL = modelURL
        self.thermalGuard = thermalGuard
    }

    /// Evicts the Core ML model from RAM when `ThermalAndMemoryGuard` enters `.emergency`.
    public func unloadModel() {
        #if canImport(CoreML)
        loadedModel = nil
        #endif
    }

    /// Scores raw 16 kHz mono Float32 PCM against canonical IPA tokens using CTC forced alignment,
    /// GOP log-posterior margin scoring, geminate/vowel duration ratios, and `vDSP` syllable stress.
    public func score(
        pcm16k: [Float],
        canonicalIPA: [IPAPhonemeToken],
        language: EFIGSLanguage
    ) async -> AcousticPronunciationReport {
        let startClock = Date()
        let policy = await thermalGuard.currentPolicy()

        guard !pcm16k.isEmpty, !canonicalIPA.isEmpty else {
            return AcousticPronunciationReport(
                language: language,
                overallScore: 0.0,
                phonemeScores: [],
                durationMetrics: [],
                stressReport: StressContourReport(
                    syllableEnergiesDB: [],
                    detectedPrimaryStressIndex: nil,
                    expectedPrimaryStressIndex: nil,
                    stressAccuracyScore: 0.0
                ),
                processingTimeMs: 0.0,
                usedLightweightFallback: true
            )
        }

        // 1. Obtain [T × V] frame log-posteriors from Core ML ANE model (or deterministic energy proxy if unavailable).
        let (logPosteriors, usedFallback) = await inferLogPosteriors(
            pcm16k: pcm16k,
            canonicalIPA: canonicalIPA,
            allowCoreML: policy.allowCoreMLPhonemeCTC
        )

        // 2. Run monotonic CTC forced alignment to recover [startFrame, endFrame] per canonical IPA token.
        let alignedSegments = ctcForcedAlign(
            logPosteriors: logPosteriors,
            canonicalIPA: canonicalIPA
        )

        // 3. Compute GOP log-posterior margin scores & L1->L2 substitution diagnostics.
        let phonemeScores = computeGOPScores(
            logPosteriors: logPosteriors,
            alignedSegments: alignedSegments,
            language: language
        )

        // 4. Compute Italian geminate C:V and German long:short vowel duration ratios.
        let durationMetrics = computeDurationRatios(
            phonemeScores: phonemeScores,
            language: language
        )

        // 5. Compute `Accelerate`/`vDSP` syllable stress RMS energy contour.
        let stressReport = computeStressContour(
            pcm16k: pcm16k,
            phonemeScores: phonemeScores,
            canonicalIPA: canonicalIPA
        )

        // 6. Combine phoneme GOP, duration ratio pass rate, and lexical stress into overall score.
        let meanGOP = phonemeScores.isEmpty
            ? 0.0
            : phonemeScores.map(\.normalizedScore).reduce(0.0, +) / Double(phonemeScores.count)
        let durationScore = durationMetrics.isEmpty
            ? 1.0
            : Double(durationMetrics.filter(\.passed).count) / Double(durationMetrics.count)
        let overall = (0.70 * meanGOP) + (0.15 * durationScore) + (0.15 * stressReport.stressAccuracyScore)
        let elapsedMs = Date().timeIntervalSince(startClock) * 1000.0

        return AcousticPronunciationReport(
            language: language,
            overallScore: overall,
            phonemeScores: phonemeScores,
            durationMetrics: durationMetrics,
            stressReport: stressReport,
            processingTimeMs: elapsedMs,
            usedLightweightFallback: usedFallback
        )
    }

    // MARK: Core ML Inference (int8 ANE)

    private func inferLogPosteriors(
        pcm16k: [Float],
        canonicalIPA: [IPAPhonemeToken],
        allowCoreML: Bool
    ) async -> ([[Float]], Bool) {
        let vocabSize = EFIGSPhonemeInventory.tokens.count
        let frameCount = max(canonicalIPA.count * 2, Int(Double(pcm16k.count) / (sampleRate * frameStrideSeconds)))

        #if canImport(CoreML)
        if allowCoreML, let model = loadModelIfNeeded() {
            if let mlMatrix = runCoreMLInference(model: model, pcm16k: pcm16k, vocabSize: vocabSize) {
                return (mlMatrix, false)
            }
        }
        #endif

        // Deterministic acoustic proxy when running in Simulator or under `.emergency` thermal eviction.
        let proxy = buildEnergyProxyLogPosteriors(
            pcm16k: pcm16k,
            canonicalIPA: canonicalIPA,
            frameCount: frameCount,
            vocabSize: vocabSize
        )
        return (proxy, true)
    }

    #if canImport(CoreML)
    private func loadModelIfNeeded() -> MLModel? {
        if let loadedModel { return loadedModel }
        guard let url = modelURL else { return nil }
        let config = MLModelConfiguration()
        config.computeUnits = .all // Prefer Apple Neural Engine for int8 Wav2Vec2-XLSR CTC
        if let model = try? MLModel(contentsOf: url, configuration: config) {
            loadedModel = model
            return model
        }
        return nil
    }

    private func runCoreMLInference(model: MLModel, pcm16k: [Float], vocabSize: Int) -> [[Float]]? {
        guard let inputArray = try? MLMultiArray(shape: [1, NSNumber(value: pcm16k.count)], dataType: .float32) else {
            return nil
        }
        let ptr = inputArray.dataPointer.bindMemory(to: Float.self, capacity: pcm16k.count)
        pcm16k.withUnsafeBufferPointer { buffer in
            if let base = buffer.baseAddress {
                ptr.update(from: base, count: pcm16k.count)
            }
        }
        guard let provider = try? MLDictionaryFeatureProvider(dictionary: ["audio_pcm": MLFeatureValue(multiArray: inputArray)]),
              let output = try? model.prediction(from: provider),
              let logits = output.featureValue(for: "log_posteriors")?.multiArrayValue,
              logits.shape.count >= 2 else {
            return nil
        }
        let frames = logits.shape[logits.shape.count - 2].intValue
        let classes = min(logits.shape[logits.shape.count - 1].intValue, vocabSize)
        var result = Array(repeating: Array(repeating: Float(-10.0), count: vocabSize), count: frames)
        let outPtr = logits.dataPointer.bindMemory(to: Float.self, capacity: frames * classes)
        for t in 0..<frames {
            for v in 0..<classes {
                result[t][v] = outPtr[t * classes + v]
            }
        }
        return result
    }
    #endif

    // MARK: Monotonic CTC Viterbi Forced Alignment

    private struct AlignedTokenSegment {
        let token: IPAPhonemeToken
        let vocabIndex: Int
        let startFrame: Int
        let endFrame: Int
    }

    private func ctcForcedAlign(
        logPosteriors: [[Float]],
        canonicalIPA: [IPAPhonemeToken]
    ) -> [AlignedTokenSegment] {
        let frameCount = logPosteriors.count
        guard frameCount > 0, !canonicalIPA.isEmpty else { return [] }

        // Expanded CTC state sequence: [blank, p0, blank, p1, ..., p_{N-1}, blank]
        let targetIndices = canonicalIPA.map { EFIGSPhonemeInventory.indexBySymbol[$0.symbol] ?? EFIGSPhonemeInventory.blankIndex }
        var expandedStates: [Int] = [EFIGSPhonemeInventory.blankIndex]
        for idx in targetIndices {
            expandedStates.append(idx)
            expandedStates.append(EFIGSPhonemeInventory.blankIndex)
        }
        let stateCount = expandedStates.count
        let negInf: Float = -1e9

        var dp = Array(repeating: Array(repeating: negInf, count: stateCount), count: frameCount)
        var backptr = Array(repeating: Array(repeating: 0, count: stateCount), count: frameCount)

        dp[0][0] = logPosteriors[0][expandedStates[0]]
        if stateCount > 1 {
            dp[0][1] = logPosteriors[0][expandedStates[1]]
        }

        for t in 1..<frameCount {
            for s in 0..<stateCount {
                let emission = logPosteriors[t][expandedStates[s]]
                var bestPrev = dp[t - 1][s]
                var bestState = s

                if s > 0 && dp[t - 1][s - 1] > bestPrev {
                    bestPrev = dp[t - 1][s - 1]
                    bestState = s - 1
                }
                // Allow skipping blank between two distinct phoneme labels.
                if s > 1
                    && expandedStates[s] != EFIGSPhonemeInventory.blankIndex
                    && expandedStates[s] != expandedStates[s - 2]
                    && dp[t - 1][s - 2] > bestPrev {
                    bestPrev = dp[t - 1][s - 2]
                    bestState = s - 2
                }

                dp[t][s] = bestPrev + emission
                backptr[t][s] = bestState
            }
        }

        // Backtrack optimal path from final phoneme or trailing blank.
        var currState = stateCount - 1
        if stateCount > 1 && dp[frameCount - 1][stateCount - 2] > dp[frameCount - 1][stateCount - 1] {
            currState = stateCount - 2
        }
        var path = Array(repeating: 0, count: frameCount)
        for t in stride(from: frameCount - 1, through: 0, by: -1) {
            path[t] = currState
            currState = backptr[t][currState]
        }

        // Extract [startFrame, endFrame] span for each phoneme state (odd indices 1, 3, 5...).
        var segments: [AlignedTokenSegment] = []
        let avgSpan = max(1, frameCount / max(canonicalIPA.count, 1))
        for (i, token) in canonicalIPA.enumerated() {
            let stateIdx = 2 * i + 1
            let matchedFrames = path.enumerated().compactMap { $0.element == stateIdx ? $0.offset : nil }
            let startF = matchedFrames.first ?? min(frameCount - 1, i * avgSpan)
            let endF = matchedFrames.last ?? min(frameCount - 1, startF + max(1, avgSpan - 1))
            segments.append(
                AlignedTokenSegment(
                    token: token,
                    vocabIndex: targetIndices[i],
                    startFrame: startF,
                    endFrame: max(startF, endF)
                )
            )
        }
        return segments
    }

    // MARK: GOP Log-Posterior Margin & Substitution Detection

    private func computeGOPScores(
        logPosteriors: [[Float]],
        alignedSegments: [AlignedTokenSegment],
        language: EFIGSLanguage
    ) -> [PhonemeScore] {
        alignedSegments.map { segment in
            var marginSum: Double = 0.0
            var frameSamples = 0
            var competitorVotes: [Int: Double] = [:]

            if !logPosteriors.isEmpty {
                let clampedStart = max(0, min(segment.startFrame, logPosteriors.count - 1))
                let clampedEnd = max(clampedStart, min(segment.endFrame, logPosteriors.count - 1))

                for t in clampedStart...clampedEnd {
                    let row = logPosteriors[t]
                    guard segment.vocabIndex < row.count else { continue }
                    let targetLP = Double(row[segment.vocabIndex])
                    var bestOtherIdx = segment.vocabIndex
                    var bestOtherLP = -Double.greatestFiniteMagnitude

                    if row.count > 1 {
                        for v in 1..<row.count where v != segment.vocabIndex {
                            let lp = Double(row[v])
                            if lp > bestOtherLP {
                                bestOtherLP = lp
                                bestOtherIdx = v
                            }
                        }
                    }
                    marginSum += (targetLP - bestOtherLP)
                    competitorVotes[bestOtherIdx, default: 0.0] += exp(bestOtherLP)
                    frameSamples += 1
                }
            }

            let gopMargin = frameSamples > 0 ? marginSum / Double(frameSamples) : -3.0
            // Calibrate GOP margin onto [0, 1] using a smooth logistic centered at -0.5.
            let normalized = 1.0 / (1.0 + exp(-(gopMargin + 0.5) * 1.15))

            let observedIPA: String
            if normalized >= 0.72 {
                observedIPA = segment.token.symbol
            } else if let topComp = competitorVotes.max(by: { $0.value < $1.value })?.key,
                      EFIGSPhonemeInventory.tokens.indices.contains(topComp) {
                observedIPA = EFIGSPhonemeInventory.tokens[topComp]
            } else {
                observedIPA = segment.token.symbol
            }

            let diagnostic = diagnoseSubstitution(
                target: segment.token.symbol,
                observed: observedIPA,
                language: language,
                isLiaison: segment.token.isLiaisonSegment
            )

            return PhonemeScore(
                id: segment.token.id,
                targetIPA: segment.token.symbol,
                observedIPA: observedIPA,
                gopMargin: gopMargin,
                normalizedScore: normalized,
                startTimeSec: Double(segment.startFrame) * frameStrideSeconds,
                endTimeSec: Double(segment.endFrame + 1) * frameStrideSeconds,
                expectedDurationClass: segment.token.durationClass,
                isLiaison: segment.token.isLiaisonSegment,
                substitutionDiagnostic: diagnostic
            )
        }
    }

    private func diagnoseSubstitution(
        target: String,
        observed: String,
        language: EFIGSLanguage,
        isLiaison: Bool
    ) -> String? {
        if isLiaison && target != observed {
            return "Link the mandatory French liaison /\(target)/ smoothly into the following vowel."
        }
        guard target != observed else { return nil }
        switch (language, target, observed) {
        case (.french, "y", "u"):
            return "Heard /u/ instead of French /y/: keep tongue forward like /i/ while rounding lips."
        case (.german, "ç", "ʃ"), (.german, "ç", "k"):
            return "Soften the German ich-laut /ç/: raise the middle tongue toward the hard palate."
        case (.english, "θ", "s"), (.english, "θ", "t"):
            return "Place the tongue tip gently between the teeth for /θ/."
        case (.spanish, "r", "ɾ"):
            return "Hold airflow longer to sustain the trilled /r/ instead of a single tap /ɾ/."
        default:
            return "Target /\(target)/ drifted toward /\(observed)/."
        }
    }

    // MARK: Consonant/Vowel Duration Ratios (Italian Geminates & German Vowel Length)

    private func computeDurationRatios(
        phonemeScores: [PhonemeScore],
        language: EFIGSLanguage
    ) -> [DurationRatioMetric] {
        var metrics: [DurationRatioMetric] = []

        if language == .italian, phonemeScores.count > 1 {
            for idx in 1..<phonemeScores.count where phonemeScores[idx].expectedDurationClass == .geminateConsonant {
                let geminateMs = max(phonemeScores[idx].durationMs, 1.0)
                let precedingMs = max(phonemeScores[idx - 1].durationMs, 1.0)
                let ratio = geminateMs / precedingMs
                metrics.append(
                    DurationRatioMetric(
                        kind: .italianGeminate,
                        label: "Geminate /\(phonemeScores[idx].targetIPA)/ : vowel",
                        measuredRatio: ratio,
                        targetMinRatio: 1.50,
                        targetMaxRatio: 3.20
                    )
                )
            }
        }

        if language == .german {
            let shortVowels = phonemeScores.filter { $0.expectedDurationClass == .shortVowel || isShortVowel($0.targetIPA) }
            let longVowels = phonemeScores.filter { $0.expectedDurationClass == .longVowel || $0.targetIPA.hasSuffix("ː") }
            if !longVowels.isEmpty {
                let baselineShort = shortVowels.isEmpty
                    ? 80.0
                    : shortVowels.map(\.durationMs).reduce(0.0, +) / Double(shortVowels.count)
                for lv in longVowels {
                    let ratio = lv.durationMs / max(baselineShort, 20.0)
                    metrics.append(
                        DurationRatioMetric(
                            kind: .germanVowelLength,
                            label: "Long vowel /\(lv.targetIPA)/ length",
                            measuredRatio: ratio,
                            targetMinRatio: 1.45,
                            targetMaxRatio: 3.50
                        )
                    )
                }
            }
        }

        return metrics
    }

    // MARK: Accelerate / vDSP Lexical Stress Comparator

    private func computeStressContour(
        pcm16k: [Float],
        phonemeScores: [PhonemeScore],
        canonicalIPA: [IPAPhonemeToken]
    ) -> StressContourReport {
        let groupedBySyllable = Dictionary(grouping: Array(zip(canonicalIPA, phonemeScores)), by: { $0.0.syllableIndex })
        let sortedSyllables = groupedBySyllable.keys.sorted()
        guard !sortedSyllables.isEmpty else {
            return StressContourReport(
                syllableEnergiesDB: [],
                detectedPrimaryStressIndex: nil,
                expectedPrimaryStressIndex: nil,
                stressAccuracyScore: 1.0
            )
        }

        var energiesDB: [Double] = []
        var expectedStressIdx: Int?

        for (displayIdx, syllableID) in sortedSyllables.enumerated() {
            let pairs = groupedBySyllable[syllableID] ?? []
            if pairs.contains(where: { $0.0.stress == .primary }) {
                expectedStressIdx = displayIdx
            }
            let minStart = pairs.map(\.1.startTimeSec).min() ?? 0.0
            let maxEnd = pairs.map(\.1.endTimeSec).max() ?? 0.0
            let startSample = max(0, min(pcm16k.count - 1, Int(minStart * sampleRate)))
            let endSample = max(startSample + 1, min(pcm16k.count, Int(maxEnd * sampleRate)))
            let slice = Array(pcm16k[startSample..<endSample])
            energiesDB.append(rmsDecibels(samples: slice))
        }

        let detectedPrimary = energiesDB.enumerated().max(by: { $0.element < $1.element })?.offset
        let accuracy: Double
        if let expected = expectedStressIdx, let detected = detectedPrimary {
            if expected == detected {
                accuracy = 1.0
            } else if energiesDB.indices.contains(expected), energiesDB.indices.contains(detected) {
                let dbGap = abs(energiesDB[detected] - energiesDB[expected])
                accuracy = max(0.25, 1.0 - (dbGap / 18.0))
            } else {
                accuracy = 0.5
            }
        } else {
            accuracy = 1.0
        }

        return StressContourReport(
            syllableEnergiesDB: energiesDB,
            detectedPrimaryStressIndex: detectedPrimary,
            expectedPrimaryStressIndex: expectedStressIdx,
            stressAccuracyScore: accuracy
        )
    }

    /// Computes RMS energy in dBFS using `Accelerate` (`vDSP_rmsqv`) when available.
    private func rmsDecibels(samples: [Float]) -> Double {
        guard !samples.isEmpty else { return -80.0 }
        var rms: Float = 0.0
        #if canImport(Accelerate)
        vDSP_rmsqv(samples, 1, &rms, vDSP_Length(samples.count))
        #else
        let sumSq = samples.reduce(Float(0.0)) { $0 + $1 * $1 }
        rms = sqrt(sumSq / Float(samples.count))
        #endif
        return 20.0 * log10(Double(max(rms, 1e-6)))
    }

    private func isShortVowel(_ symbol: String) -> Bool {
        ["ɪ", "ʏ", "ɛ", "ɔ", "ʊ", "a", "ə"].contains(symbol)
    }

    private func buildEnergyProxyLogPosteriors(
        pcm16k: [Float],
        canonicalIPA: [IPAPhonemeToken],
        frameCount: Int,
        vocabSize: Int
    ) -> [[Float]] {
        var matrix = Array(repeating: Array(repeating: Float(-6.0), count: vocabSize), count: frameCount)
        let samplesPerFrame = max(1, pcm16k.count / max(frameCount, 1))
        let framesPerToken = max(1, frameCount / max(canonicalIPA.count, 1))

        for t in 0..<frameCount {
            let tokenIdx = min(canonicalIPA.count - 1, t / framesPerToken)
            let vocabIdx = EFIGSPhonemeInventory.indexBySymbol[canonicalIPA[tokenIdx].symbol] ?? 1
            let start = min(pcm16k.count - 1, t * samplesPerFrame)
            let end = min(pcm16k.count, start + samplesPerFrame)
            let db = rmsDecibels(samples: Array(pcm16k[start..<end]))
            let activeBoost: Float = db > -48.0 ? -0.15 : -2.5
            matrix[t][vocabIdx] = activeBoost
            matrix[t][EFIGSPhonemeInventory.blankIndex] = db > -48.0 ? -2.2 : -0.3
        }
        return matrix
    }
}
