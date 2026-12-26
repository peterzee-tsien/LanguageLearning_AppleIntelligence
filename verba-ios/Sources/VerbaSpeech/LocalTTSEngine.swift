import Foundation
import VerbaCore
#if canImport(AVFAudio)
import AVFAudio
#endif

// MARK: - TTS Models & Protocol

/// Local synthesis backends prioritized by quality and memory budget.
public enum TTSBackend: String, Codable, Hashable, Sendable {
    /// Unified ~99M CPU neural voice model covering all 5 EFIGS languages (~160 MB RAM).
    case supertonic3
    /// Per-language Piper VITS neural voices (3 speakers/lang, CPU ONNX/Core ML).
    case piperVITS
    /// Zero-app-RAM Apple Enhanced/Premium `AVSpeechSynthesizer` fallback under memory/thermal pressure.
    case avSpeechEnhanced
}

/// Playback speed presets including 0.75× slow articulation for Hint Ladder Step 1 & Phoneme Studio.
public enum SpeechRatePreset: Double, Codable, Hashable, Sendable {
    case slowArticulation = 0.75
    case natural = 1.00
    case conversational = 1.10

    /// Length-scale multiplier passed to VITS / Supertonic duration predictors (`> 1.0` slows down cleanly without pitch shift).
    public var neuralLengthScale: Float {
        Float(1.0 / rawValue)
    }
}

public struct VoiceProfile: Identifiable, Codable, Hashable, Sendable {
    public let id: String
    public let dialect: EFIGSDialect
    public let speakerName: String
    public let backend: TTSBackend
    public let modelAssetURL: URL?

    public init(
        id: String,
        dialect: EFIGSDialect,
        speakerName: String,
        backend: TTSBackend,
        modelAssetURL: URL? = nil
    ) {
        self.id = id
        self.dialect = dialect
        self.speakerName = speakerName
        self.backend = backend
        self.modelAssetURL = modelAssetURL
    }
}

/// Unified async speech synthesis interface consumed by `VerbaUI` and `TutorEngine`.
public protocol SpeechSynthesizing: Sendable {
    func speak(
        _ text: String,
        dialect: EFIGSDialect,
        rate: SpeechRatePreset,
        voiceID: String?
    ) async throws

    func stop() async

    func activeBackend(for dialect: EFIGSDialect) async -> TTSBackend
}

// MARK: - CPU Neural Voice Driver Protocol (Supertonic 3 / Piper VITS)

/// Abstraction over the on-device CPU neural TTS runtime (Supertonic 3 or Piper VITS via ONNX Runtime / Core ML).
public protocol LocalNeuralVoiceDriver: Sendable {
    var backend: TTSBackend { get }
    func supports(dialect: EFIGSDialect) async -> Bool
    func synthesizePCM(text: String, dialect: EFIGSDialect, lengthScale: Float, voiceID: String?) async throws -> (samples: [Float], sampleRate: Double)
    func unload() async
}

/// Lightweight scaffold driver representing bundled Supertonic 3 / Piper VITS voice packs on disk.
public actor FileBackedNeuralVoiceDriver: LocalNeuralVoiceDriver {
    public let backend: TTSBackend
    private let installedVoicePaths: [EFIGSDialect: URL]

    public init(backend: TTSBackend = .supertonic3, installedVoicePaths: [EFIGSDialect: URL] = [:]) {
        self.backend = backend
        self.installedVoicePaths = installedVoicePaths
    }

    public func supports(dialect: EFIGSDialect) async -> Bool {
        guard let url = installedVoicePaths[dialect] else { return false }
        return FileManager.default.fileExists(atPath: url.path)
    }

    public func synthesizePCM(
        text: String,
        dialect: EFIGSDialect,
        lengthScale: Float,
        voiceID: String?
    ) async throws -> (samples: [Float], sampleRate: Double) {
        // Production hook: run Supertonic 3 (~99M) or Piper VITS ONNX/Core ML CPU graph with `lengthScale`
        // (1.333 for 0.75× slow articulation) and return 22.05 kHz / 24 kHz mono Float32 PCM.
        throw LocalTTSError.neuralModelNotInstalled(dialect)
    }

    public func unload() async {
        // Release ONNX / Core ML session buffers immediately when ThermalAndMemoryGuard hits `.conservative`.
    }
}

public enum LocalTTSError: Error, LocalizedError, Sendable {
    case neuralModelNotInstalled(EFIGSDialect)
    case playbackEngineUnavailable

    public var errorDescription: String? {
        switch self {
        case .neuralModelNotInstalled(let dialect):
            "Local neural voice pack for \(dialect.rawValue) is not installed; falling back to AVSpeechSynthesizer."
        case .playbackEngineUnavailable:
            "Audio playback engine is unavailable on this platform."
        }
    }
}

// MARK: - Zero-RAM AVSpeechSynthesizer Enhanced Fallback

#if canImport(AVFAudio)
/// Zero-app-RAM fallback using Apple's Enhanced / Premium offline system voices.
@MainActor
private final class AVSpeechFallbackDriver: NSObject, AVSpeechSynthesizerDelegate {
    private let synthesizer = AVSpeechSynthesizer()
    private var completion: CheckedContinuation<Void, Never>?

    override init() {
        super.init()
        synthesizer.delegate = self
    }

    func speak(_ text: String, dialect: EFIGSDialect, rate: SpeechRatePreset) async {
        stop()
        let utterance = AVSpeechUtterance(string: text)
        utterance.voice = bestOfflineVoice(for: dialect)
        // Map Verba rate presets onto AVSpeechUtterance rate scale.
        switch rate {
        case .slowArticulation:
            utterance.rate = AVSpeechUtteranceDefaultSpeechRate * 0.75
        case .natural:
            utterance.rate = AVSpeechUtteranceDefaultSpeechRate * 0.96
        case .conversational:
            utterance.rate = AVSpeechUtteranceDefaultSpeechRate * 1.05
        }
        utterance.prefersAssistiveTechnologySettings = false

        await withCheckedContinuation { continuation in
            self.completion = continuation
            synthesizer.speak(utterance)
        }
    }

    func stop() {
        if synthesizer.isSpeaking {
            synthesizer.stopSpeaking(at: .immediate)
        }
        completion?.resume()
        completion = nil
    }

    private func bestOfflineVoice(for dialect: EFIGSDialect) -> AVSpeechSynthesisVoice? {
        let voices = AVSpeechSynthesisVoice.speechVoices().filter {
            $0.language.lowercased() == dialect.rawValue.lowercased()
        }
        if let premium = voices.first(where: { $0.quality == .premium }) {
            return premium
        }
        if let enhanced = voices.first(where: { $0.quality == .enhanced }) {
            return enhanced
        }
        return AVSpeechSynthesisVoice(language: dialect.rawValue)
    }

    nonisolated func speechSynthesizer(_ synthesizer: AVSpeechSynthesizer, didFinish utterance: AVSpeechUtterance) {
        Task { @MainActor in
            self.completion?.resume()
            self.completion = nil
        }
    }

    nonisolated func speechSynthesizer(_ synthesizer: AVSpeechSynthesizer, didCancel utterance: AVSpeechUtterance) {
        Task { @MainActor in
            self.completion?.resume()
            self.completion = nil
        }
    }
}
#endif

// MARK: - LocalTTSEngine Router Actor

/// Routes synthesis between `Supertonic 3` / `Piper VITS` (CPU neural voices supporting clean 0.75×
/// slow articulation) and zero-RAM `AVSpeechSynthesizer` Enhanced fallback according to installed packs
/// and `ThermalAndMemoryGuard` budget policy.
public actor LocalTTSEngine: SpeechSynthesizing {
    private let neuralDriver: (any LocalNeuralVoiceDriver)?
    private let thermalGuard: ThermalAndMemoryGuard
    #if canImport(AVFAudio)
    private var playbackEngine: AVAudioEngine?
    private var playerNode: AVAudioPlayerNode?
    private var avFallback: AVSpeechFallbackDriver?
    #endif

    public init(
        neuralDriver: (any LocalNeuralVoiceDriver)? = FileBackedNeuralVoiceDriver(),
        thermalGuard: ThermalAndMemoryGuard = .shared
    ) {
        self.neuralDriver = neuralDriver
        self.thermalGuard = thermalGuard
    }

    public func activeBackend(for dialect: EFIGSDialect) async -> TTSBackend {
        let policy = await thermalGuard.currentPolicy()
        if policy.allowLocalNeuralTTS,
           let neuralDriver,
           await neuralDriver.supports(dialect: dialect) {
            return neuralDriver.backend
        }
        return .avSpeechEnhanced
    }

    public func speak(
        _ text: String,
        dialect: EFIGSDialect,
        rate: SpeechRatePreset = .natural,
        voiceID: String? = nil
    ) async throws {
        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }

        let policy = await thermalGuard.currentPolicy()
        if !policy.allowLocalNeuralTTS {
            await neuralDriver?.unload()
        }

        // 1. Prefer Supertonic 3 / Piper VITS CPU neural voice when policy allows and pack is installed.
        if policy.allowLocalNeuralTTS,
           let neuralDriver,
           await neuralDriver.supports(dialect: dialect) {
            do {
                let (pcm, sampleRate) = try await neuralDriver.synthesizePCM(
                    text: trimmed,
                    dialect: dialect,
                    lengthScale: rate.neuralLengthScale,
                    voiceID: voiceID
                )
                try await playPCM(samples: pcm, sampleRate: sampleRate)
                return
            } catch {
                // Gracefully degrade to zero-RAM AVSpeechSynthesizer Enhanced without interrupting the lesson.
            }
        }

        // 2. Zero-RAM AVSpeechSynthesizer Enhanced fallback.
        #if canImport(AVFAudio)
        let driver = await getOrCreateAVFallback()
        await driver.speak(trimmed, dialect: dialect, rate: rate)
        #endif
    }

    public func stop() async {
        #if canImport(AVFAudio)
        playerNode?.stop()
        if let avFallback {
            await avFallback.stop()
        }
        #endif
    }

    #if canImport(AVFAudio)
    private func getOrCreateAVFallback() async -> AVSpeechFallbackDriver {
        if let avFallback { return avFallback }
        let created = await MainActor.run { AVSpeechFallbackDriver() }
        avFallback = created
        return created
    }

    private func playPCM(samples: [Float], sampleRate: Double) async throws {
        guard !samples.isEmpty,
              let format = AVAudioFormat(commonFormat: .pcmFormatFloat32, sampleRate: sampleRate, channels: 1, interleaved: false),
              let buffer = AVAudioPCMBuffer(pcmFormat: format, frameCapacity: AVAudioFrameCount(samples.count)) else {
            return
        }
        buffer.frameLength = AVAudioFrameCount(samples.count)
        if let dst = buffer.floatChannelData?[0] {
            samples.withUnsafeBufferPointer { src in
                if let base = src.baseAddress {
                    dst.update(from: base, count: samples.count)
                }
            }
        }

        let engine = playbackEngine ?? AVAudioEngine()
        let node = playerNode ?? AVAudioPlayerNode()
        if playbackEngine == nil {
            engine.attach(node)
            engine.connect(node, to: engine.mainMixerNode, format: format)
            playbackEngine = engine
            playerNode = node
        }
        if !engine.isRunning {
            try engine.start()
        }

        await withCheckedContinuation { (done: CheckedContinuation<Void, Never>) in
            node.scheduleBuffer(buffer) {
                done.resume()
            }
            node.play()
        }
    }
    #endif
}
