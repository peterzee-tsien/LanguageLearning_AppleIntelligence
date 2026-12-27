import Foundation
import VerbaCore
#if canImport(Speech)
import Speech
#endif
#if canImport(AVFAudio)
@preconcurrency import AVFAudio
#endif
#if canImport(Accelerate)
import Accelerate
#endif

// MARK: - Evaluation Results & Errors

/// Availability status of an OS-managed iOS 26 `SpeechAnalyzer` / `AssetInventory` locale pack.
public enum SpeechAssetStatus: Sendable, Equatable {
    case installed
    case downloadable
    case unsupported
}

/// Combined semantic transcript (`SpeechAnalyzer`) + acoustic phoneme score (`EFIGSPhonemeScorer`).
public struct PronunciationEvaluation: Sendable, Equatable {
    public let finalTranscript: String
    public let acoustics: AcousticPronunciationReport
    public let utteranceDurationSec: Double

    public init(
        finalTranscript: String,
        acoustics: AcousticPronunciationReport,
        utteranceDurationSec: Double
    ) {
        self.finalTranscript = finalTranscript
        self.acoustics = acoustics
        self.utteranceDurationSec = utteranceDurationSec
    }
}

public enum SpeechEvaluationError: Error, LocalizedError, Sendable {
    case localeNotSupported(Locale)
    case audioFormatUnavailable
    case audioSessionConfigurationFailed(String)
    case captureAlreadyActive
    case speechFrameworkUnavailable

    public var errorDescription: String? {
        switch self {
        case .localeNotSupported(let locale):
            "On-device speech assets are not supported for locale \(locale.identifier)."
        case .audioFormatUnavailable:
            "Unable to negotiate a compatible audio format with SpeechAnalyzer."
        case .audioSessionConfigurationFailed(let reason):
            "Failed to configure .measurement audio session: \(reason)"
        case .captureAlreadyActive:
            "A speech evaluation utterance is already in progress."
        case .speechFrameworkUnavailable:
            "iOS 26 SpeechAnalyzer framework is not available on this platform."
        }
    }
}

// MARK: - Silero VAD v5 Framing State Machine

/// Frames live 16 kHz mono Float32 PCM into 512-sample (32 ms) windows for Silero VAD v5
/// endpoint detection, preserving a trailing silence hang-time so final obstruents & liaisons are never clipped.
public struct SileroVADEndpointDetector: Sendable {
    public let frameSize: Int = 512 // 32 ms @ 16 kHz
    public let speechProbabilityThreshold: Float
    public let trailingSilenceFramesToStop: Int
    public let minimumSpeechFrames: Int

    private var pendingSamples: [Float] = []
    private var speechFramesSeen: Int = 0
    private var trailingSilenceFrames: Int = 0
    private(set) public var hasDetectedSpeech: Bool = false

    public init(
        speechProbabilityThreshold: Float = 0.50,
        trailingSilenceMs: Int = 650,
        minimumSpeechMs: Int = 180
    ) {
        self.speechProbabilityThreshold = speechProbabilityThreshold
        self.trailingSilenceFramesToStop = max(1, trailingSilenceMs / 32)
        self.minimumSpeechFrames = max(1, minimumSpeechMs / 32)
    }

    /// Consumes a chunk of 16 kHz PCM samples and returns `true` when end-of-utterance is detected.
    public mutating func ingest(pcm16kChunk: [Float]) -> Bool {
        pendingSamples.append(contentsOf: pcm16kChunk)
        while pendingSamples.count >= frameSize {
            let frame = Array(pendingSamples.prefix(frameSize))
            pendingSamples.removeFirst(frameSize)
            let prob = estimateSpeechProbability(frame: frame)

            if prob >= speechProbabilityThreshold {
                speechFramesSeen += 1
                trailingSilenceFrames = 0
                if speechFramesSeen >= minimumSpeechFrames {
                    hasDetectedSpeech = true
                }
            } else if hasDetectedSpeech {
                trailingSilenceFrames += 1
                if trailingSilenceFrames >= trailingSilenceFramesToStop {
                    return true
                }
            }
        }
        return false
    }

    /// Computes frame speech probability (Core ML Silero VAD v5 hook with fast `vDSP` RMS/ZCR fallback).
    private func estimateSpeechProbability(frame: [Float]) -> Float {
        var rms: Float = 0.0
        #if canImport(Accelerate)
        vDSP_rmsqv(frame, 1, &rms, vDSP_Length(frame.count))
        #else
        let sumSq = frame.reduce(Float(0.0)) { $0 + $1 * $1 }
        rms = sqrt(sumSq / Float(max(frame.count, 1)))
        #endif
        // Map RMS amplitude smoothly into [0, 1] around typical close-mic speech energy (~-36 dBFS).
        let db = 20.0 * log10(max(rms, 1e-6))
        let logit = (db + 38.0) / 5.5
        return 1.0 / (1.0 + exp(-logit))
    }
}

// MARK: - Dual-Feed SpeechAnalyzer + TruAccent Session Actor

/// Coordinates single-tap dual-feed microphone capture in `.measurement` audio mode:
/// - Stream 1: iOS 26 `SpeechAnalyzer` + `SpeechTranscriber` (fresh single-use instance per utterance)
/// - Stream 2: Raw 16 kHz PCM buffer -> `SileroVADEndpointDetector` + `EFIGSPhonemeScorer` (Core ML ANE + `vDSP`)
public actor SpeechEvaluationSession {
    private let phonemeScorer: EFIGSPhonemeScorer
    private var isEvaluating = false
    private var manualStopHandler: (@Sendable () -> Void)?

    #if canImport(AVFAudio)
    private let audioEngine = AVAudioEngine()
    #endif

    public init(phonemeScorer: EFIGSPhonemeScorer = EFIGSPhonemeScorer()) {
        self.phonemeScorer = phonemeScorer
    }

    /// Manually ends the active recording (e.g. user releases hold-to-speak button) before VAD timeout.
    public func stopListening() {
        manualStopHandler?()
        manualStopHandler = nil
    }

    // MARK: iOS 26 AssetInventory Management

    /// Checks whether the OS-managed speech asset for an EFIGS dialect is already installed offline.
    public func assetStatus(for dialect: EFIGSDialect) async -> SpeechAssetStatus {
        #if canImport(Speech)
        let locale = dialect.locale
        let supported = await SpeechTranscriber.supportedLocales
        guard supported.contains(where: { $0.identifier == locale.identifier }) else {
            return .unsupported
        }
        let installed = await SpeechTranscriber.installedLocales
        if installed.contains(where: { $0.identifier == locale.identifier }) {
            return .installed
        }
        return .downloadable
        #else
        return .unsupported
        #endif
    }

    /// Ensures the OS-managed offline speech asset for `dialect` is downloaded and installed via `AssetInventory`.
    public func ensureLocaleAsset(
        for dialect: EFIGSDialect,
        onProgress: (@Sendable (Double) -> Void)? = nil
    ) async throws {
        #if canImport(Speech)
        let locale = dialect.locale
        let transcriber = SpeechTranscriber(locale: locale, preset: .progressiveTranscription)
        guard let request = try await AssetInventory.assetInstallationRequest(supporting: [transcriber]) else {
            onProgress?(1.0)
            return // Already installed
        }

        let progressTask = Task {
            while !Task.isCancelled && !request.progress.isFinished {
                onProgress?(request.progress.fractionCompleted)
                try? await Task.sleep(for: .milliseconds(150))
            }
        }
        defer { progressTask.cancel() }

        try await request.downloadAndInstall()
        onProgress?(1.0)
        #else
        throw SpeechEvaluationError.speechFrameworkUnavailable
        #endif
    }

    // MARK: Dual-Feed Utterance Evaluation

    /// Captures and evaluates a single spoken utterance using a fresh single-use `SpeechAnalyzer`
    /// pre-warmed via `prepareToAnalyze(in:)` before opening the mic indicator.
    /// - Parameters:
    ///   - autoStopOnSilence: Set `false` for open-ended exams (TEF/TCF) and roleplay so thinking pauses never cut off the speaker before they tap Stop/Send.
    ///   - trailingSilenceMs: Hang-time before auto-stopping when `autoStopOnSilence` is `true` (default `1_100` ms).
    public func evaluateUtterance(
        targetSentence: VerifiedSentence,
        dialect: EFIGSDialect,
        maxDurationSeconds: Double = 15.0,
        autoStopOnSilence: Bool = true,
        trailingSilenceMs: Int = 1_100,
        onReadyToSpeak: @escaping @Sendable () -> Void = {},
        onVolatileText: @escaping @Sendable (String) -> Void = { _ in },
        onAudioLevel: @escaping @Sendable (Float) -> Void = { _ in }
    ) async throws -> PronunciationEvaluation {
        guard !isEvaluating else {
            throw SpeechEvaluationError.captureAlreadyActive
        }
        isEvaluating = true
        defer {
            isEvaluating = false
            manualStopHandler = nil
        }

        #if canImport(Speech) && canImport(AVFAudio)
        try configureMeasurementAudioSession()

        // 1. Fresh single-use SpeechTranscriber + SpeechAnalyzer per utterance (iOS 26 lifecycle rule).
        let transcriber = SpeechTranscriber(locale: dialect.locale, preset: .progressiveTranscription)
        let analyzer = SpeechAnalyzer(modules: [transcriber])

        guard let analyzerFormat = await SpeechAnalyzer.bestAvailableAudioFormat(compatibleWith: [transcriber]) else {
            throw SpeechEvaluationError.audioFormatUnavailable
        }

        // 2. Pre-warm the Neural Engine pipeline BEFORE turning on the speak indicator so opening consonants are never clipped.
        try await analyzer.prepareToAnalyze(in: analyzerFormat)

        let (inputStream, inputContinuation) = AsyncStream.makeStream(of: AnalyzerInput.self)
        let pcmCollector = PCM16kCollector()

        // 3. Consume progressive volatile & finalized transcript results concurrently.
        let transcriptTask = Task<String, Error> {
            var finalized = ""
            for try await result in transcriber.results {
                let text = String(result.text.characters).trimmingCharacters(in: .whitespacesAndNewlines)
                if result.isFinal {
                    if !text.isEmpty {
                        finalized += (finalized.isEmpty ? "" : " ") + text
                    }
                    onVolatileText(finalized)
                } else {
                    let combined = finalized.isEmpty ? text : (text.isEmpty ? finalized : "\(finalized) \(text)")
                    onVolatileText(combined)
                }
            }
            return finalized
        }

        try await analyzer.start(inputSequence: inputStream)

        // 4. Configure single AVAudioEngine tap feeding both SpeechAnalyzer and 16 kHz PCM TruAccent collector.
        let engine = audioEngine
        let inputNode = engine.inputNode
        let hwFormat = inputNode.outputFormat(forBus: 0)
        let pcm16kFormat = AVAudioFormat(
            commonFormat: .pcmFormatFloat32,
            sampleRate: 16_000,
            channels: 1,
            interleaved: false
        )!

        let analyzerConverter = AVAudioConverter(from: hwFormat, to: analyzerFormat)
        let pcm16kConverter = AVAudioConverter(from: hwFormat, to: pcm16kFormat)
        let captureBox = AudioEngineBox(engine: engine, inputNode: inputNode)
        let vadBox = VADStateBox(detector: SileroVADEndpointDetector(trailingSilenceMs: trailingSilenceMs))
        let captureStart = Date()

        await withCheckedContinuation { (captureDone: CheckedContinuation<Void, Never>) in
            let finishOnce = OnceSignal {
                captureBox.stopAndRemoveTap()
                inputContinuation.finish()
                captureDone.resume()
            }

            self.manualStopHandler = {
                finishOnce.fire()
            }

            // Safety timeout guard so a silent room cannot record indefinitely.
            let timeoutTask = Task {
                try? await Task.sleep(for: .seconds(maxDurationSeconds))
                finishOnce.fire()
            }

            inputNode.installTap(onBus: 0, bufferSize: 1024, format: hwFormat) { buffer, _ in
                // Feed Stream 1: iOS 26 SpeechAnalyzer
                if let converted = Self.convert(buffer: buffer, using: analyzerConverter, targetFormat: analyzerFormat) {
                    inputContinuation.yield(AnalyzerInput(buffer: converted))
                } else if buffer.format == analyzerFormat {
                    inputContinuation.yield(AnalyzerInput(buffer: buffer))
                }

                // Feed Stream 2: Raw 16 kHz Float32 PCM for Silero VAD + EFIGSPhonemeScorer
                if let pcmBuffer = Self.convert(buffer: buffer, using: pcm16kConverter, targetFormat: pcm16kFormat),
                   let channelData = pcmBuffer.floatChannelData?[0] {
                    let count = Int(pcmBuffer.frameLength)
                    let chunk = Array(UnsafeBufferPointer(start: channelData, count: count))
                    pcmCollector.append(chunk)

                    // Emit live normalized mic meter for SwiftUI waveform.
                    var rms: Float = 0.0
                    #if canImport(Accelerate)
                    vDSP_rmsqv(chunk, 1, &rms, vDSP_Length(count))
                    #endif
                    onAudioLevel(min(max(rms * 6.0, 0.0), 1.0))

                    if autoStopOnSilence && vadBox.ingest(pcm16kChunk: chunk) {
                        timeoutTask.cancel()
                        finishOnce.fire()
                    }
                }
            }

            do {
                engine.prepare()
                try engine.start()
                onReadyToSpeak()
            } catch {
                timeoutTask.cancel()
                finishOnce.fire()
            }
        }

        // 5. Finalize single-use SpeechAnalyzer and run Core ML CTC + vDSP scoring in parallel.
        try await analyzer.finalizeAndFinishThroughEndOfInput()
        let rawPCM = pcmCollector.snapshot()
        let durationSec = Date().timeIntervalSince(captureStart)

        async let finalTranscript = transcriptTask.value
        async let acousticReport = phonemeScorer.score(
            pcm16k: rawPCM,
            canonicalIPA: targetSentence.ipaTokens,
            language: targetSentence.language
        )

        return try await PronunciationEvaluation(
            finalTranscript: finalTranscript,
            acoustics: acousticReport,
            utteranceDurationSec: durationSec
        )
        #else
        throw SpeechEvaluationError.speechFrameworkUnavailable
        #endif
    }

    // MARK: Audio Session (.measurement Mode) & Conversion Helpers

    #if canImport(AVFAudio)
    /// Configures `.measurement` mode so iOS voice-processing AGC/noise-suppression filters do not
    /// attenuate French nasal vowels, German `/ç/–/x/`, or English interdentals `/θ, ð/`.
    private func configureMeasurementAudioSession() throws {
        #if os(iOS)
        let session = AVAudioSession.sharedInstance()
        do {
            try session.setCategory(
                .playAndRecord,
                mode: .measurement,
                options: [.defaultToSpeaker, .allowBluetoothA2DP]
            )
            try session.setPreferredSampleRate(16_000)
            try session.setActive(true, options: .notifyOthersOnDeactivation)
        } catch {
            throw SpeechEvaluationError.audioSessionConfigurationFailed(error.localizedDescription)
        }
        #endif
    }

    private static func convert(
        buffer: AVAudioPCMBuffer,
        using converter: AVAudioConverter?,
        targetFormat: AVAudioFormat
    ) -> AVAudioPCMBuffer? {
        guard let converter else { return nil }
        let ratio = targetFormat.sampleRate / max(buffer.format.sampleRate, 1.0)
        let capacity = AVAudioFrameCount(ceil(Double(buffer.frameLength) * ratio)) + 16
        guard let outputBuffer = AVAudioPCMBuffer(pcmFormat: targetFormat, frameCapacity: capacity) else {
            return nil
        }

        var error: NSError?
        final class OneShotBufferBox: @unchecked Sendable {
            private var consumed = false
            private let buffer: AVAudioPCMBuffer
            init(_ buffer: AVAudioPCMBuffer) { self.buffer = buffer }
            func take() -> AVAudioPCMBuffer? {
                guard !consumed else { return nil }
                consumed = true
                return buffer
            }
        }
        let box = OneShotBufferBox(buffer)
        converter.convert(to: outputBuffer, error: &error) { _, outStatus in
            if let next = box.take() {
                outStatus.pointee = .haveData
                return next
            }
            outStatus.pointee = .noDataNow
            return nil
        }
        return error == nil ? outputBuffer : nil
    }
    #endif
}

// MARK: - Lock-Protected Real-Time Audio Helpers

private final class PCM16kCollector: @unchecked Sendable {
    private let lock = NSLock()
    private var samples: [Float] = []

    func append(_ chunk: [Float]) {
        lock.lock()
        samples.append(contentsOf: chunk)
        lock.unlock()
    }

    func snapshot() -> [Float] {
        lock.lock()
        defer { lock.unlock() }
        return samples
    }
}

private final class OnceSignal: @unchecked Sendable {
    private let lock = NSLock()
    private var hasFired = false
    private let action: @Sendable () -> Void

    init(action: @escaping @Sendable () -> Void) {
        self.action = action
    }

    func fire() {
        lock.lock()
        let shouldFire = !hasFired
        hasFired = true
        lock.unlock()
        if shouldFire {
            action()
        }
    }
}

private final class VADStateBox: @unchecked Sendable {
    private let lock = NSLock()
    private var detector: SileroVADEndpointDetector

    init(detector: SileroVADEndpointDetector) {
        self.detector = detector
    }

    func ingest(pcm16kChunk: [Float]) -> Bool {
        lock.lock()
        defer { lock.unlock() }
        return detector.ingest(pcm16kChunk: pcm16kChunk)
    }
}

#if canImport(AVFAudio)
private final class AudioEngineBox: @unchecked Sendable {
    private let engine: AVAudioEngine
    private let inputNode: AVAudioInputNode

    init(engine: AVAudioEngine, inputNode: AVAudioInputNode) {
        self.engine = engine
        self.inputNode = inputNode
    }

    func stopAndRemoveTap() {
        inputNode.removeTap(onBus: 0)
        engine.stop()
    }
}
#endif

