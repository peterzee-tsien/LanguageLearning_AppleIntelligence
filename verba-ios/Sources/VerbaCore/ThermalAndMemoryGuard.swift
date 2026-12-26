import Foundation
#if canImport(Darwin)
import Darwin
#endif

// MARK: - Degradation Tiers & Subsystem Budget Policy

/// Graceful degradation levels derived from iOS thermal state and available app memory.
public enum DegradationTier: Int, Comparable, Codable, Hashable, Sendable {
    /// Cool thermals (`.nominal`) and ample memory headroom (> 900 MB available).
    case optimal = 0
    /// Warm thermals (`.fair`) or moderate headroom (500–900 MB available).
    case balanced = 1
    /// Elevated thermals (`.serious`) or tight headroom (250–500 MB available).
    case conservative = 2
    /// Critical thermals (`.critical`) or imminent jetsam risk (< 250 MB available).
    case emergency = 3

    public static func < (lhs: DegradationTier, rhs: DegradationTier) -> Bool {
        lhs.rawValue < rhs.rawValue
    }
}

/// Concrete runtime switches consumed by `TutorEngine`, `EFIGSPhonemeScorer`, `LocalTTSEngine`,
/// and `CameraImmersionPipeline` to keep resident RAM ≤ 1.1 GB on iPhone 15 Pro Max.
public struct SubsystemBudgetPolicy: Equatable, Codable, Hashable, Sendable {
    public let allowFoundationModels: Bool
    public let allowCoreMLPhonemeCTC: Bool
    public let allowLocalNeuralTTS: Bool
    public let allowCameraYOLODetector: Bool
    public let maxSceneImageCacheMB: Int

    public init(
        allowFoundationModels: Bool,
        allowCoreMLPhonemeCTC: Bool,
        allowLocalNeuralTTS: Bool,
        allowCameraYOLODetector: Bool,
        maxSceneImageCacheMB: Int
    ) {
        self.allowFoundationModels = allowFoundationModels
        self.allowCoreMLPhonemeCTC = allowCoreMLPhonemeCTC
        self.allowLocalNeuralTTS = allowLocalNeuralTTS
        self.allowCameraYOLODetector = allowCameraYOLODetector
        self.maxSceneImageCacheMB = maxSceneImageCacheMB
    }

    public static func policy(for tier: DegradationTier) -> SubsystemBudgetPolicy {
        switch tier {
        case .optimal:
            return SubsystemBudgetPolicy(
                allowFoundationModels: true,
                allowCoreMLPhonemeCTC: true,
                allowLocalNeuralTTS: true,
                allowCameraYOLODetector: true,
                maxSceneImageCacheMB: 120
            )
        case .balanced:
            return SubsystemBudgetPolicy(
                allowFoundationModels: true,
                allowCoreMLPhonemeCTC: true,
                allowLocalNeuralTTS: true,
                allowCameraYOLODetector: true,
                maxSceneImageCacheMB: 80
            )
        case .conservative:
            // Drop local CPU neural TTS to zero-RAM AVSpeechSynthesizer Enhanced & trim image cache.
            return SubsystemBudgetPolicy(
                allowFoundationModels: true,
                allowCoreMLPhonemeCTC: true,
                allowLocalNeuralTTS: false,
                allowCameraYOLODetector: false,
                maxSceneImageCacheMB: 40
            )
        case .emergency:
            // Evict Core ML CTC & neural TTS; fall back to deterministic SQLite drills + OS Speech.
            return SubsystemBudgetPolicy(
                allowFoundationModels: false,
                allowCoreMLPhonemeCTC: false,
                allowLocalNeuralTTS: false,
                allowCameraYOLODetector: false,
                maxSceneImageCacheMB: 16
            )
        }
    }
}

/// Cross-platform mirror of `ProcessInfo.ThermalState`.
public enum VerbaThermalState: String, Codable, Hashable, Sendable {
    case nominal
    case fair
    case serious
    case critical

    #if canImport(Darwin)
    public init(systemState: ProcessInfo.ThermalState) {
        switch systemState {
        case .nominal: self = .nominal
        case .fair: self = .fair
        case .serious: self = .serious
        case .critical: self = .critical
        @unknown default: self = .fair
        }
    }
    #endif
}

/// Point-in-time telemetry snapshot produced by `ThermalAndMemoryGuard`.
public struct ResourceSnapshot: Equatable, Codable, Hashable, Sendable {
    public let thermalState: VerbaThermalState
    /// Bytes remaining before iOS jetsam termination, from `os_proc_available_memory()`.
    public let availableMemoryMB: Int
    /// Current app physical footprint in MB.
    public let residentMemoryMB: Int
    public let tier: DegradationTier
    public let policy: SubsystemBudgetPolicy
    public let timestamp: Date

    public init(
        thermalState: VerbaThermalState,
        availableMemoryMB: Int,
        residentMemoryMB: Int,
        tier: DegradationTier,
        timestamp: Date = Date()
    ) {
        self.thermalState = thermalState
        self.availableMemoryMB = availableMemoryMB
        self.residentMemoryMB = residentMemoryMB
        self.tier = tier
        self.policy = SubsystemBudgetPolicy.policy(for: tier)
        self.timestamp = timestamp
    }
}

// MARK: - Thermal & Memory Guard Actor

/// Actor monitoring `ProcessInfo.thermalState` and `os_proc_available_memory()` to orchestrate
/// graceful subsystem degradation before thermal throttling or jetsam termination occurs.
public actor ThermalAndMemoryGuard {
    public static let shared = ThermalAndMemoryGuard()

    private var latestSnapshot: ResourceSnapshot
    private var monitorTask: Task<Void, Never>?
    private var continuations: [UUID: AsyncStream<ResourceSnapshot>.Continuation] = [:]

    public init() {
        self.latestSnapshot = Self.sampleSystemResources()
    }

    /// Samples current thermal state and memory headroom immediately.
    @discardableResult
    public func refresh() -> ResourceSnapshot {
        let snapshot = Self.sampleSystemResources()
        let changed = snapshot.tier != latestSnapshot.tier
            || snapshot.thermalState != latestSnapshot.thermalState
            || abs(snapshot.availableMemoryMB - latestSnapshot.availableMemoryMB) >= 32
        latestSnapshot = snapshot
        if changed {
            broadcast(snapshot)
        }
        return snapshot
    }

    public func currentSnapshot() -> ResourceSnapshot {
        latestSnapshot
    }

    public func currentPolicy() -> SubsystemBudgetPolicy {
        latestSnapshot.policy
    }

    /// Subscribes to live resource tier updates.
    public func updates() -> AsyncStream<ResourceSnapshot> {
        let id = UUID()
        return AsyncStream { continuation in
            continuation.yield(latestSnapshot)
            continuations[id] = continuation
            continuation.onTermination = { [weak self] _ in
                Task { await self?.removeContinuation(id: id) }
            }
        }
    }

    /// Starts periodic polling and OS thermal-change observation.
    public func startMonitoring(pollIntervalSeconds: Double = 5.0) {
        guard monitorTask == nil else { return }
        let clampedInterval = max(1.0, pollIntervalSeconds)

        monitorTask = Task { [weak self] in
            #if canImport(Darwin)
            let thermalNotifications = NotificationCenter.default.notifications(
                named: ProcessInfo.thermalStateDidChangeNotification
            )
            let notificationTask = Task {
                for await _ in thermalNotifications {
                    _ = await self?.refresh()
                }
            }
            defer { notificationTask.cancel() }
            #endif

            while !Task.isCancelled {
                _ = await self?.refresh()
                try? await Task.sleep(for: .seconds(clampedInterval))
            }
        }
    }

    public func stopMonitoring() {
        monitorTask?.cancel()
        monitorTask = nil
    }

    /// Pure classifier exposed for deterministic unit testing and telemetry inspection.
    public static func classifyTier(
        thermalState: VerbaThermalState,
        availableMemoryMB: Int
    ) -> DegradationTier {
        let thermalTier: DegradationTier
        switch thermalState {
        case .nominal: thermalTier = .optimal
        case .fair: thermalTier = .balanced
        case .serious: thermalTier = .conservative
        case .critical: thermalTier = .emergency
        }

        let memoryTier: DegradationTier
        switch availableMemoryMB {
        case ..<250: memoryTier = .emergency
        case 250..<500: memoryTier = .conservative
        case 500..<900: memoryTier = .balanced
        default: memoryTier = .optimal
        }

        return max(thermalTier, memoryTier)
    }

    private func removeContinuation(id: UUID) {
        continuations.removeValue(forKey: id)
    }

    private func broadcast(_ snapshot: ResourceSnapshot) {
        for continuation in continuations.values {
            continuation.yield(snapshot)
        }
    }

    private static func sampleSystemResources() -> ResourceSnapshot {
        #if canImport(Darwin)
        let thermal = VerbaThermalState(systemState: ProcessInfo.processInfo.thermalState)
        let availableBytes = os_proc_available_memory()
        let availableMB = Int(availableBytes / (1024 * 1024))
        let residentMB = currentPhysicalFootprintMB()
        let tier = classifyTier(thermalState: thermal, availableMemoryMB: availableMB)
        return ResourceSnapshot(
            thermalState: thermal,
            availableMemoryMB: availableMB,
            residentMemoryMB: residentMB,
            tier: tier
        )
        #else
        return ResourceSnapshot(
            thermalState: .nominal,
            availableMemoryMB: 2048,
            residentMemoryMB: 256,
            tier: .optimal
        )
        #endif
    }

    #if canImport(Darwin)
    private static func currentPhysicalFootprintMB() -> Int {
        var info = task_vm_info_data_t()
        var count = mach_msg_type_number_t(MemoryLayout<task_vm_info_data_t>.size / MemoryLayout<natural_t>.size)
        let result: kern_return_t = withUnsafeMutablePointer(to: &info) { infoPtr in
            infoPtr.withMemoryRebound(to: integer_t.self, capacity: Int(count)) { intPtr in
                task_info(mach_task_self_, task_flavor_t(TASK_VM_INFO), intPtr, &count)
            }
        }
        guard result == KERN_SUCCESS else { return 0 }
        return Int(info.phys_footprint / (1024 * 1024))
    }
    #endif
}
