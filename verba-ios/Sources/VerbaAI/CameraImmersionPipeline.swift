import Foundation
import VerbaCore
import VerbaCurriculum
#if canImport(Vision)
import Vision
#endif
#if canImport(CoreML)
import CoreML
#endif
#if canImport(CoreImage)
import CoreImage
#endif

// MARK: - Camera Scene Grounding Models

public struct NormalizedBox: Codable, Hashable, Sendable {
    public let x: Double
    public let y: Double
    public let width: Double
    public let height: Double

    public var midX: Double { x + width * 0.5 }
    public var midY: Double { y + height * 0.5 }
    public var maxY: Double { y + height }

    public init(x: Double, y: Double, width: Double, height: Double) {
        self.x = x
        self.y = y
        self.width = width
        self.height = height
    }
}

public struct DetectedObjectBox: Codable, Hashable, Sendable, Identifiable {
    public let id: String
    public let label: String
    public let confidence: Double
    public let box: NormalizedBox
    public let dominantColorName: String?

    public init(
        id: String = UUID().uuidString,
        label: String,
        confidence: Double,
        box: NormalizedBox,
        dominantColorName: String? = nil
    ) {
        self.id = id
        self.label = label
        self.confidence = confidence
        self.box = box
        self.dominantColorName = dominantColorName
    }
}

public enum SpatialPredicate: String, Codable, Hashable, Sendable {
    case leftOf = "left_of"
    case rightOf = "right_of"
    case onTopOf = "on_top_of"
    case under = "under"
    case nextTo = "next_to"
}

public struct SpatialRelation: Codable, Hashable, Sendable {
    public let subject: String
    public let predicate: SpatialPredicate
    public let object: String

    public init(subject: String, predicate: SpatialPredicate, object: String) {
        self.subject = subject
        self.predicate = predicate
        self.object = object
    }
}

/// Compact semantic scene representation extracted in < 80 ms on A17 Pro (~90 MB peak camera RAM).
public struct CameraSceneDescriptor: Codable, Hashable, Sendable {
    public let sceneTags: [String]
    public let recognizedText: [String]
    public let objects: [DetectedObjectBox]
    public let spatialRelations: [SpatialRelation]
    public let inferenceTimeMs: Double

    public init(
        sceneTags: [String],
        recognizedText: [String],
        objects: [DetectedObjectBox],
        spatialRelations: [SpatialRelation],
        inferenceTimeMs: Double
    ) {
        self.sceneTags = sceneTags
        self.recognizedText = recognizedText
        self.objects = objects
        self.spatialRelations = spatialRelations
        self.inferenceTimeMs = inferenceTimeMs
    }

    public var primaryConcept: String {
        objects.first?.label ?? sceneTags.first ?? "object"
    }

    /// Tiny JSON summary (< 150 tokens) fed into `TutorEngine.generateCameraDrill`.
    public var compactPromptJSON: String {
        struct Payload: Codable {
            let tags: [String]
            let objs: [String]
            let rels: [String]
            let text: [String]
        }
        let payload = Payload(
            tags: Array(sceneTags.prefix(4)),
            objs: objects.prefix(4).map { obj in
                if let color = obj.dominantColorName { return "\(color) \(obj.label)" }
                return obj.label
            },
            rels: spatialRelations.prefix(3).map { "\($0.subject) \($0.predicate.rawValue) \($0.object)" },
            text: Array(recognizedText.prefix(3))
        )
        return ToolPayloadBudget.encodeCompact(payload)
    }
}

/// Complete live 2×2 immersion drill combining the user's captured photo with 3 curated contrasting scenes.
public struct LiveCameraDrill: Sendable, Equatable {
    public let descriptor: CameraSceneDescriptor
    public let proposal: CameraDrillProposal
    public let grid: MinimalPairGrid

    public init(descriptor: CameraSceneDescriptor, proposal: CameraDrillProposal, grid: MinimalPairGrid) {
        self.descriptor = descriptor
        self.proposal = proposal
        self.grid = grid
    }
}

// MARK: - Apple Vision + YOLOv11n Camera Immersion Pipeline Actor

/// Runs Apple `Vision` (`VNClassifyImageRequest` + `VNRecognizeTextRequest`) alongside a lightweight
/// Core ML `YOLOv11n` (~6 MB) spatial object detector at ~90 MB peak RAM, then invokes `TutorEngine`
/// and `SceneGraphRepository` to assemble an instant zero-translation 2×2 drill.
public actor CameraImmersionPipeline {
    private let tutorEngine: TutorEngine
    private let repository: any SceneGraphRepository
    private let thermalGuard: ThermalAndMemoryGuard
    private let yoloModelURL: URL?

    #if canImport(Vision) && canImport(CoreML)
    private var cachedYOLOModel: VNCoreMLModel?
    #endif

    public init(
        tutorEngine: TutorEngine,
        repository: any SceneGraphRepository,
        thermalGuard: ThermalAndMemoryGuard = .shared,
        yoloModelURL: URL? = nil
    ) {
        self.tutorEngine = tutorEngine
        self.repository = repository
        self.thermalGuard = thermalGuard
        self.yoloModelURL = yoloModelURL
    }

    /// Evicts the Core ML YOLOv11n detector when camera mode closes or thermal pressure rises.
    public func unloadDetector() {
        #if canImport(Vision) && canImport(CoreML)
        cachedYOLOModel = nil
        #endif
    }

    #if canImport(Vision) && canImport(CoreImage)
    /// Extracts scene tags, OCR text, YOLOv11n bounding boxes, and spatial relations from a live camera frame.
    public func analyzeFrame(
        _ ciImage: CIImage,
        targetLanguage: EFIGSLanguage
    ) async throws -> CameraSceneDescriptor {
        let start = Date()
        let policy = await thermalGuard.currentPolicy()

        var requests: [VNRequest] = []

        // 1. OS-managed Apple Vision scene classification (0 MB app disk).
        let classifyRequest = VNClassifyImageRequest()
        requests.append(classifyRequest)

        // 2. OS-managed Apple Vision OCR tuned for the active EFIGS target language.
        let ocrRequest = VNRecognizeTextRequest()
        ocrRequest.recognitionLevel = .fast
        ocrRequest.usesLanguageCorrection = true
        ocrRequest.recognitionLanguages = [targetLanguage.defaultDialect.rawValue, "en-US"]
        requests.append(ocrRequest)

        // 3. Lightweight Core ML YOLOv11n (~6 MB) bounding-box detector for spatial relations.
        var yoloRequest: VNCoreMLRequest?
        if policy.allowCameraYOLODetector, let yolo = loadYOLOModelIfNeeded() {
            let req = VNCoreMLRequest(model: yolo)
            req.imageCropAndScaleOption = .scaleFill
            yoloRequest = req
            requests.append(req)
        }

        let handler = VNImageRequestHandler(ciImage: ciImage, options: [:])
        try handler.perform(requests)

        let sceneTags: [String] = (classifyRequest.results ?? [])
            .filter { $0.confidence >= 0.35 }
            .prefix(5)
            .map(\.identifier)

        let recognizedText: [String] = (ocrRequest.results ?? [])
            .compactMap { $0.topCandidates(1).first?.string }
            .filter { $0.count >= 2 && $0.count <= 40 }
            .prefix(4)
            .map { $0 }

        let detectedObjects: [DetectedObjectBox] = (yoloRequest?.results as? [VNRecognizedObjectObservation] ?? [])
            .compactMap { obs in
                guard let top = obs.labels.first, top.confidence >= 0.40 else { return nil }
                let rect = obs.boundingBox
                let normBox = NormalizedBox(
                    x: Double(rect.origin.x),
                    y: Double(rect.origin.y),
                    width: Double(rect.size.width),
                    height: Double(rect.size.height)
                )
                return DetectedObjectBox(
                    label: top.identifier,
                    confidence: Double(top.confidence),
                    box: normBox,
                    dominantColorName: estimateDominantColorName(in: ciImage, normalizedBox: normBox)
                )
            }
            .prefix(6)
            .map { $0 }

        let relations = Self.inferSpatialRelations(from: detectedObjects)
        let elapsedMs = Date().timeIntervalSince(start) * 1000.0

        return CameraSceneDescriptor(
            sceneTags: sceneTags,
            recognizedText: recognizedText,
            objects: detectedObjects,
            spatialRelations: relations,
            inferenceTimeMs: elapsedMs
        )
    }

    private func loadYOLOModelIfNeeded() -> VNCoreMLModel? {
        if let cachedYOLOModel { return cachedYOLOModel }
        guard let url = yoloModelURL else { return nil }
        let config = MLModelConfiguration()
        config.computeUnits = .all
        if let mlModel = try? MLModel(contentsOf: url, configuration: config),
           let vnModel = try? VNCoreMLModel(for: mlModel) {
            cachedYOLOModel = vnModel
            return vnModel
        }
        return nil
    }

    private func estimateDominantColorName(in image: CIImage, normalizedBox: NormalizedBox) -> String? {
        let extent = image.extent
        let cropRect = CGRect(
            x: extent.origin.x + normalizedBox.x * extent.width,
            y: extent.origin.y + normalizedBox.y * extent.height,
            width: max(1, normalizedBox.width * extent.width),
            height: max(1, normalizedBox.height * extent.height)
        )
        guard let filter = CIFilter(name: "CIAreaAverage", parameters: [
            kCIInputImageKey: image,
            kCIInputExtentKey: CIVector(cgRect: cropRect)
        ]),
              let output = filter.outputImage else {
            return nil
        }

        var pixel = [UInt8](repeating: 0, count: 4)
        let context = CIContext(options: [.workingColorSpace: NSNull()])
        context.render(
            output,
            toBitmap: &pixel,
            rowBytes: 4,
            bounds: CGRect(x: 0, y: 0, width: 1, height: 1),
            format: .RGBA8,
            colorSpace: nil
        )
        return Self.classifyRGBColorName(r: Double(pixel[0]) / 255.0, g: Double(pixel[1]) / 255.0, b: Double(pixel[2]) / 255.0)
    }
    #endif

    /// Builds a live 2×2 `MinimalPairGrid` starring the user's captured photo alongside 3 curated contrasting scenes.
    public func buildLiveDrill(
        from descriptor: CameraSceneDescriptor,
        capturedPhotoResourcePath: String,
        language: EFIGSLanguage,
        dialect: EFIGSDialect,
        mastery: LearnerMasterySnapshot
    ) async throws -> LiveCameraDrill {
        let proposal = await tutorEngine.generateCameraDrill(
            compactSceneJSON: descriptor.compactPromptJSON,
            primaryConcept: descriptor.primaryConcept,
            language: language,
            dialect: dialect,
            mastery: mastery
        )

        let axis = ContrastAxis(rawValue: proposal.contrastAxis) ?? .preposition
        let userScene = SceneAsset(
            id: "cam_\(UUID().uuidString.prefix(8))",
            conceptKey: proposal.detectedConcept,
            avifResourcePath: capturedPhotoResourcePath,
            captionsByLanguage: [language: proposal.targetSentence],
            contrastTags: [axis: "captured_live"],
            spatialTags: descriptor.spatialRelations.map(\.predicate.rawValue)
        )
        let targetSentence = VerifiedSentence(
            id: "cam_sent_\(UUID().uuidString.prefix(8))",
            language: language,
            dialect: dialect,
            text: proposal.targetSentence,
            cefrLevel: mastery.cefrLevel,
            lemmas: proposal.targetSentence.lowercased().split(separator: " ").map(String.init),
            ipaTokens: [],
            ipaTranscription: "",
            contrastAxes: [axis]
        )

        var slots: [MinimalPairSlot] = [
            MinimalPairSlot(scene: userScene, sentence: targetSentence, contrastValue: "live_capture")
        ]

        // Pull up to 3 curated contrasting scenes to complete the 2×2 immersion grid.
        var contrastingAssets: [SceneAsset] = []
        for id in proposal.contrastingSceneIds {
            if let asset = try await repository.scene(id: id) {
                contrastingAssets.append(asset)
            }
        }
        if contrastingAssets.count < 3 {
            let extras = try await repository.scenes(
                matchingConcepts: [proposal.detectedConcept] + descriptor.sceneTags,
                limit: 3 - contrastingAssets.count
            )
            contrastingAssets.append(contentsOf: extras)
        }

        for asset in contrastingAssets.prefix(3) {
            let caption = asset.captionsByLanguage[language] ?? asset.conceptKey
            let sentence = VerifiedSentence(
                id: "curated_\(asset.id)",
                language: language,
                dialect: dialect,
                text: caption,
                cefrLevel: mastery.cefrLevel,
                lemmas: caption.lowercased().split(separator: " ").map(String.init),
                ipaTokens: [],
                ipaTranscription: "",
                contrastAxes: [axis]
            )
            slots.append(
                MinimalPairSlot(
                    scene: asset,
                    sentence: sentence,
                    contrastValue: asset.contrastTags[axis] ?? "contrast"
                )
            )
        }

        let grid = MinimalPairGrid(
            id: "cam_grid_\(UUID().uuidString.prefix(8))",
            language: language,
            dialect: dialect,
            contrastAxis: axis,
            cefrLevel: mastery.cefrLevel,
            slots: slots,
            targetSlotIndex: 0,
            targetLanguageHint: proposal.microHint
        )

        return LiveCameraDrill(descriptor: descriptor, proposal: proposal, grid: grid)
    }

    // MARK: Pure Geometric Spatial Relation & Color Helpers

    /// Infers spatial relations (*on_top_of*, *left_of*, *next_to*) from Vision normalized bounding boxes.
    public static func inferSpatialRelations(from objects: [DetectedObjectBox]) -> [SpatialRelation] {
        guard objects.count >= 2 else { return [] }
        var relations: [SpatialRelation] = []

        for i in 0..<objects.count {
            for j in (i + 1)..<objects.count {
                let a = objects[i]
                let b = objects[j]
                let dx = a.box.midX - b.box.midX
                let dy = a.box.midY - b.box.midY
                let horizontalOverlap = abs(dx) < (a.box.width + b.box.width) * 0.45

                if horizontalOverlap && dy > 0.08 {
                    relations.append(SpatialRelation(subject: a.label, predicate: .onTopOf, object: b.label))
                } else if horizontalOverlap && dy < -0.08 {
                    relations.append(SpatialRelation(subject: b.label, predicate: .onTopOf, object: a.label))
                } else if abs(dy) < 0.20 {
                    if dx < -0.10 {
                        relations.append(SpatialRelation(subject: a.label, predicate: .leftOf, object: b.label))
                    } else if dx > 0.10 {
                        relations.append(SpatialRelation(subject: a.label, predicate: .rightOf, object: b.label))
                    } else {
                        relations.append(SpatialRelation(subject: a.label, predicate: .nextTo, object: b.label))
                    }
                }
            }
        }
        return Array(relations.prefix(4))
    }

    public static func classifyRGBColorName(r: Double, g: Double, b: Double) -> String {
        let maxC = max(r, g, b)
        let minC = min(r, g, b)
        let saturation = maxC == 0 ? 0 : (maxC - minC) / maxC

        if maxC < 0.18 { return "black" }
        if saturation < 0.16 {
            return maxC > 0.78 ? "white" : "gray"
        }
        if r > 0.6 && g < 0.35 && b < 0.35 { return "red" }
        if r > 0.65 && g > 0.60 && b < 0.35 { return "yellow" }
        if g > r && g > b { return "green" }
        if b > r && b > g { return "blue" }
        if r > 0.45 && g > 0.25 && b < 0.25 { return "brown" }
        return "colorful"
    }
}
