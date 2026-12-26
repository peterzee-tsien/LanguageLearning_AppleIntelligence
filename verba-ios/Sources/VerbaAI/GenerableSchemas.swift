import Foundation
#if canImport(FoundationModels)
import FoundationModels
#endif

// MARK: - iOS 26 FoundationModels @Generable Schemas

#if canImport(FoundationModels)

/// 1. Strongly-typed output for on-the-fly Rosetta-style 2-card minimal-pair contrast repair drills.
@Generable(description: "A 2-card minimal-pair repair drill targeting one grammar mistake.")
public struct ContrastRepairDrill: Sendable, Equatable {
    @Guide(description: "Target language sentence matching sceneA, using only allowed vocabulary.")
    public let sentenceA: String

    @Guide(description: "ID of the first scene returned by SceneGraphTool.")
    public let sceneAId: String

    @Guide(description: "Contrasting target language sentence differing by exactly one grammar feature.")
    public let sentenceB: String

    @Guide(description: "ID of the second contrasting scene returned by SceneGraphTool.")
    public let sceneBId: String

    @Guide(description: "One short, friendly coaching hint in the target language (max 14 words).")
    public let microHint: String

    public init(
        sentenceA: String,
        sceneAId: String,
        sentenceB: String,
        sceneBId: String,
        microHint: String
    ) {
        self.sentenceA = sentenceA
        self.sceneAId = sceneAId
        self.sentenceB = sentenceB
        self.sceneBId = sceneBId
        self.microHint = microHint
    }
}

/// 2. Strongly-typed Milestone Roleplay turn (i+1 bounded, zero L1 translation).
@Generable(description: "One conversational turn by an in-character tutor in a visual scenario.")
public struct MilestoneReply: Sendable, Equatable {
    @Guide(description: "Natural reply in the target language, 1-2 short sentences, using known words + at most 1 new word.")
    public let spokenReply: String

    @Guide(description: "If the learner made a clear grammar error, provide the gently corrected phrase; otherwise nil.")
    public let recastCorrection: String?

    @Guide(description: "Next scene frame ID from the scenario deck to visually advance the story.")
    public let nextSceneId: String

    @Guide(description: "Whether the learner completed the scenario objective.")
    public let objectiveMet: Bool

    public init(
        spokenReply: String,
        recastCorrection: String?,
        nextSceneId: String,
        objectiveMet: Bool
    ) {
        self.spokenReply = spokenReply
        self.recastCorrection = recastCorrection
        self.nextSceneId = nextSceneId
        self.objectiveMet = objectiveMet
    }
}

/// 3. Concise phonetic articulation cue paired with a real minimal pair for Phoneme Studio.
@Generable(description: "Short articulatory tip and minimal-pair contrast for a mispronounced EFIGS phoneme.")
public struct ArticulationCoachingTip: Sendable, Equatable {
    @Guide(description: "Canonical IPA symbol being practiced, e.g. /y/ or /θ/.")
    public let targetPhoneme: String

    @Guide(description: "Concise tongue, lip, or airflow cue in max 16 words.")
    public let mouthPositionCue: String

    @Guide(description: "First word of a target-language minimal pair showcasing the target sound.")
    public let minimalPairWordA: String

    @Guide(description: "Second contrasting word showcasing the substituted sound.")
    public let minimalPairWordB: String

    @Guide(description: "Encouraging 4-8 word target-language micro-prompt.")
    public let encouragement: String

    public init(
        targetPhoneme: String,
        mouthPositionCue: String,
        minimalPairWordA: String,
        minimalPairWordB: String,
        encouragement: String
    ) {
        self.targetPhoneme = targetPhoneme
        self.mouthPositionCue = mouthPositionCue
        self.minimalPairWordA = minimalPairWordA
        self.minimalPairWordB = minimalPairWordB
        self.encouragement = encouragement
    }
}

/// 4. Live Camera Immersion drill binding the user's real photo with 3 curated contrasting scenes.
@Generable(description: "A live 2x2 immersion drill grounded in objects detected by Apple Vision.")
public struct CameraDrillProposal: Sendable, Equatable {
    @Guide(description: "Short verified target-language sentence describing the user's captured photo.")
    public let targetSentence: String

    @Guide(description: "Primary grammar contrast axis: gender, number, case_motion, preposition, or phoneme.")
    public let contrastAxis: String

    @Guide(description: "Main English concept keyword matched from the camera frame.")
    public let detectedConcept: String

    @Guide(description: "Up to 3 contrasting scene IDs returned by SceneGraphTool to complete the 2x2 grid.", .count(1...3))
    public let contrastingSceneIds: [String]

    @Guide(description: "Short target-language hint (max 12 words) highlighting the visual contrast.")
    public let microHint: String

    public init(
        targetSentence: String,
        contrastAxis: String,
        detectedConcept: String,
        contrastingSceneIds: [String],
        microHint: String
    ) {
        self.targetSentence = targetSentence
        self.contrastAxis = contrastAxis
        self.detectedConcept = detectedConcept
        self.contrastingSceneIds = contrastingSceneIds
        self.microHint = microHint
    }
}

/// 5. Ultra-compact rolling summary generated when the 4,096-token session crosses 68% capacity.
@Generable(description: "Compact state summary of prior roleplay turns in 60 tokens or fewer.")
public struct SessionCompactionSummary: Sendable, Equatable {
    @Guide(description: "Compressed summary of story progress, learner facts, and pending objective (max 45 words).")
    public let compactNarrative: String

    @Guide(description: "Up to 3 grammar or vocabulary mistakes still needing gentle reinforcement.", .count(0...3))
    public let activeFocusPoints: [String]

    public init(compactNarrative: String, activeFocusPoints: [String]) {
        self.compactNarrative = compactNarrative
        self.activeFocusPoints = activeFocusPoints
    }
}

#else

// Cross-platform Sendable mirrors when building outside the iOS 26 SDK.
public struct ContrastRepairDrill: Codable, Sendable, Equatable {
    public let sentenceA: String
    public let sceneAId: String
    public let sentenceB: String
    public let sceneBId: String
    public let microHint: String

    public init(sentenceA: String, sceneAId: String, sentenceB: String, sceneBId: String, microHint: String) {
        self.sentenceA = sentenceA
        self.sceneAId = sceneAId
        self.sentenceB = sentenceB
        self.sceneBId = sceneBId
        self.microHint = microHint
    }
}

public struct MilestoneReply: Codable, Sendable, Equatable {
    public let spokenReply: String
    public let recastCorrection: String?
    public let nextSceneId: String
    public let objectiveMet: Bool

    public init(spokenReply: String, recastCorrection: String?, nextSceneId: String, objectiveMet: Bool) {
        self.spokenReply = spokenReply
        self.recastCorrection = recastCorrection
        self.nextSceneId = nextSceneId
        self.objectiveMet = objectiveMet
    }
}

public struct ArticulationCoachingTip: Codable, Sendable, Equatable {
    public let targetPhoneme: String
    public let mouthPositionCue: String
    public let minimalPairWordA: String
    public let minimalPairWordB: String
    public let encouragement: String

    public init(targetPhoneme: String, mouthPositionCue: String, minimalPairWordA: String, minimalPairWordB: String, encouragement: String) {
        self.targetPhoneme = targetPhoneme
        self.mouthPositionCue = mouthPositionCue
        self.minimalPairWordA = minimalPairWordA
        self.minimalPairWordB = minimalPairWordB
        self.encouragement = encouragement
    }
}

public struct CameraDrillProposal: Codable, Sendable, Equatable {
    public let targetSentence: String
    public let contrastAxis: String
    public let detectedConcept: String
    public let contrastingSceneIds: [String]
    public let microHint: String

    public init(targetSentence: String, contrastAxis: String, detectedConcept: String, contrastingSceneIds: [String], microHint: String) {
        self.targetSentence = targetSentence
        self.contrastAxis = contrastAxis
        self.detectedConcept = detectedConcept
        self.contrastingSceneIds = contrastingSceneIds
        self.microHint = microHint
    }
}

public struct SessionCompactionSummary: Codable, Sendable, Equatable {
    public let compactNarrative: String
    public let activeFocusPoints: [String]

    public init(compactNarrative: String, activeFocusPoints: [String]) {
        self.compactNarrative = compactNarrative
        self.activeFocusPoints = activeFocusPoints
    }
}

#endif
