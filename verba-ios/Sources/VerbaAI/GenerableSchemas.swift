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

/// 6. Randomized pronunciation practice phrase generated on-device by Apple Foundation Models
/// calibrated to CEFR difficulty criteria and target EFIGS phonemes.
@Generable(description: "One randomized target-language pronunciation practice phrase calibrated to CEFR difficulty and target phonemes.")
public struct GeneratedPronunciationDrill: Sendable, Equatable {
    @Guide(description: "One natural target-language sentence strictly matching the requested CEFR level, word-count range, topic, and target phoneme.")
    public let sentence: String

    @Guide(description: "Broad IPA transcription enclosed in slashes, e.g. /ty bwa tu lə ʒy/, using ˈ for primary stress and ː for long vowels or geminates.")
    public let ipaTranscription: String

    @Guide(description: "Concise English gloss (max 14 words) for optional emergency peek.")
    public let englishGloss: String

    @Guide(description: "Short articulatory coaching cue (max 18 words) explaining how to nail the target sound in this sentence.")
    public let focusCue: String

    @Guide(description: "2 to 4 words from the generated sentence that contain the target phoneme or contrast.", .count(2...4))
    public let targetWords: [String]

    public init(
        sentence: String,
        ipaTranscription: String,
        englishGloss: String,
        focusCue: String,
        targetWords: [String]
    ) {
        self.sentence = sentence
        self.ipaTranscription = ipaTranscription
        self.englishGloss = englishGloss
        self.focusCue = focusCue
        self.targetWords = targetWords
    }
}

/// 7. Single card inside an on-demand 2x2 minimal-pair immersion grid generated by AFM.
@Generable(description: "One visual card inside a 2x2 minimal-pair immersion drill.")
public struct GeneratedImmersionCard: Sendable, Equatable {
    @Guide(description: "Natural target-language sentence for this card matching the requested CEFR level.")
    public let sentence: String

    @Guide(description: "Short English snake_case scene keyword such as man_eat_apple, woman_walk_into_park, cup_on_table, cat_under_table, train_station, cafe_order, book_white, office_meeting, weather_rain, restaurant_formal, market_shop, film_debate.")
    public let sceneConceptKey: String

    @Guide(description: "Concise grammar contrast label (1-3 words), e.g. 'accusative_motion', 'feminine_plural', 'negated', 'past_tense', 'formal'.")
    public let contrastLabel: String

    @Guide(description: "Short English gloss (max 12 words) shown only on emergency peek.")
    public let englishGloss: String

    public init(
        sentence: String,
        sceneConceptKey: String,
        contrastLabel: String,
        englishGloss: String
    ) {
        self.sentence = sentence
        self.sceneConceptKey = sceneConceptKey
        self.contrastLabel = contrastLabel
        self.englishGloss = englishGloss
    }
}

/// 8. Complete 4-card (2x2) Rosetta-style minimal-pair immersion drill generated by AFM.
@Generable(description: "A 4-card (2x2) minimal-pair immersion drill contrasting one grammar feature at the target CEFR level.")
public struct GeneratedImmersionQuad: Sendable, Equatable {
    @Guide(description: "Exactly 4 distinct contrasting cards. Card 0 is the target prompt; Cards 1-3 are contrasting distractors along the grammar axis.", .count(4))
    public let cards: [GeneratedImmersionCard]

    @Guide(description: "Short coaching hint strictly in the target language (max 14 words, NO English) helping the learner spot the grammar cue on Card 0.")
    public let targetLanguageHint: String

    public init(cards: [GeneratedImmersionCard], targetLanguageHint: String) {
        self.cards = cards
        self.targetLanguageHint = targetLanguageHint
    }
}

/// 9. Fresh interactive roleplay scenario generated on-device by AFM for a given CEFR difficulty.
@Generable(description: "A fresh interactive language-learning roleplay scenario calibrated to CEFR difficulty.")
public struct GeneratedRoleplayScenario: Sendable, Equatable {
    @Guide(description: "Catchy scenario title in the target language (2-5 words).")
    public let title: String

    @Guide(description: "First name or role of the in-character partner (1-2 words), e.g. Camille, Barista, Agent.")
    public let personaName: String

    @Guide(description: "Concise learner mission objective in English (max 14 words).")
    public let objective: String

    @Guide(description: "Short 1-2 sentence scenario setting brief in English.")
    public let scenarioBrief: String

    @Guide(description: "Natural in-character opening line in the target language (1-2 sentences at the requested CEFR level).")
    public let openingLine: String

    @Guide(description: "Exactly 3 natural target-language starter replies the learner can tap or adapt.", .count(3))
    public let starterPrompts: [String]

    @Guide(description: "Short snake_case scene keyword for backdrop artwork, e.g. cafe_order, park_walk, train_station, market_shop, restaurant_formal, office_meeting, bookstore_read, hotel_room, doctor_pharmacy, film_debate.")
    public let sceneConceptKey: String

    public init(
        title: String,
        personaName: String,
        objective: String,
        scenarioBrief: String,
        openingLine: String,
        starterPrompts: [String],
        sceneConceptKey: String
    ) {
        self.title = title
        self.personaName = personaName
        self.objective = objective
        self.scenarioBrief = scenarioBrief
        self.openingLine = openingLine
        self.starterPrompts = starterPrompts
        self.sceneConceptKey = sceneConceptKey
    }
}

/// 10. Official-style TEF / TCF Expression Orale prompt document (annonce / sujet) generated by AFM.
@Generable(description: "An authentic TEF or TCF Expression Orale prompt document in French.")
public struct GeneratedExamSubject: Sendable, Equatable {
    @Guide(description: "Concise French title of the classified ad, announcement, or debate prompt (3-7 words).")
    public let documentTitle: String

    @Guide(description: "Authentic French source document: for TEF A/B write a realistic 3-4 sentence classified ad or flyer with location/contact cues; for TCF write the official examiner prompt.")
    public let documentBody: String

    @Guide(description: "Clear 1-2 sentence French candidate instructions (consigne) matching the official TEF/TCF task rules.")
    public let candidateInstructions: String

    @Guide(description: "Short examiner role name in French (e.g. 'Agent immobilier', 'Ami(e) sceptique', 'Examinateur TCF').")
    public let examinerPersona: String

    @Guide(description: "Natural in-character French opening line spoken by the examiner to start the task (1-2 sentences).")
    public let examinerOpening: String

    @Guide(description: "3 to 4 concise French points the candidate should ask about or argue.", .count(3...4))
    public let keyPoints: [String]

    @Guide(description: "3 short French starter phrases or logical connectors (max 8 words each) the candidate can tap if stuck.", .count(3))
    public let helpfulStarters: [String]

    public init(
        documentTitle: String,
        documentBody: String,
        candidateInstructions: String,
        examinerPersona: String,
        examinerOpening: String,
        keyPoints: [String],
        helpfulStarters: [String]
    ) {
        self.documentTitle = documentTitle
        self.documentBody = documentBody
        self.candidateInstructions = candidateInstructions
        self.examinerPersona = examinerPersona
        self.examinerOpening = examinerOpening
        self.keyPoints = keyPoints
        self.helpfulStarters = helpfulStarters
    }
}

/// 11. Live examiner conversational turn during a TEF or TCF Expression Orale simulation.
@Generable(description: "One in-character French examiner reply during a TEF or TCF speaking exam.")
public struct ExamExaminerTurn: Sendable, Equatable {
    @Guide(description: "Natural French reply in character (1-3 sentences): answer questions concretely for TEF A/TCF 2, raise a realistic objection for TEF B, or probe deeper for TCF 1/3.")
    public let examinerReply: String

    @Guide(description: "Optional brief French correction of one notable grammar or register error in the candidate's last turn, or nil if accurate.")
    public let grammarRecast: String?

    @Guide(description: "True if this turn introduces a new objection or follow-up challenge for the candidate.")
    public let raisedChallenge: Bool

    public init(examinerReply: String, grammarRecast: String?, raisedChallenge: Bool) {
        self.examinerReply = examinerReply
        self.grammarRecast = grammarRecast
        self.raisedChallenge = raisedChallenge
    }
}

/// 12. Official TEF / TCF Expression Orale rubric evaluation with CEFR and NCLC (CLB) estimates.
@Generable(description: "Official-style TEF/TCF speaking evaluation report with CEFR, NCLC score, criterion scores out of 10, strengths, and concrete French improvements.")
public struct ExamEvaluationReport: Sendable, Equatable {
    @Guide(description: "Estimated CEFR level: A1, A2, B1, B2, or C1.")
    public let estimatedCEFR: String

    @Guide(description: "Estimated Canadian NCLC / CLB level from NCLC 4 to NCLC 10 (e.g. 'NCLC 7').")
    public let estimatedNCLC: String

    @Guide(description: "Score from 1 to 10 for task completion (Réalisation de la tâche).")
    public let taskCompletionScore: Int

    @Guide(description: "Score from 1 to 10 for fluency, coherence, and logical connectors (Aisance & Cohérence).")
    public let fluencyCoherenceScore: Int

    @Guide(description: "Score from 1 to 10 for vocabulary range and register accuracy tu/vous (Lexique & Registre).")
    public let lexicalRangeScore: Int

    @Guide(description: "Score from 1 to 10 for grammar, verb tenses, and syntax (Grammaire & Syntaxe).")
    public let grammarAccuracyScore: Int

    @Guide(description: "Concise 2-sentence overall examiner feedback explaining the level.")
    public let overallSummary: String

    @Guide(description: "2 specific strengths observed in the candidate's transcript.", .count(2))
    public let strengths: [String]

    @Guide(description: "2 to 3 concrete, actionable improvements with better French phrasing examples.", .count(2...3))
    public let improvements: [String]

    public init(
        estimatedCEFR: String,
        estimatedNCLC: String,
        taskCompletionScore: Int,
        fluencyCoherenceScore: Int,
        lexicalRangeScore: Int,
        grammarAccuracyScore: Int,
        overallSummary: String,
        strengths: [String],
        improvements: [String]
    ) {
        self.estimatedCEFR = estimatedCEFR
        self.estimatedNCLC = estimatedNCLC
        self.taskCompletionScore = taskCompletionScore
        self.fluencyCoherenceScore = fluencyCoherenceScore
        self.lexicalRangeScore = lexicalRangeScore
        self.grammarAccuracyScore = grammarAccuracyScore
        self.overallSummary = overallSummary
        self.strengths = strengths
        self.improvements = improvements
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

public struct GeneratedPronunciationDrill: Codable, Sendable, Equatable {
    public let sentence: String
    public let ipaTranscription: String
    public let englishGloss: String
    public let focusCue: String
    public let targetWords: [String]

    public init(
        sentence: String,
        ipaTranscription: String,
        englishGloss: String,
        focusCue: String,
        targetWords: [String]
    ) {
        self.sentence = sentence
        self.ipaTranscription = ipaTranscription
        self.englishGloss = englishGloss
        self.focusCue = focusCue
        self.targetWords = targetWords
    }
}

public struct GeneratedImmersionCard: Codable, Sendable, Equatable {
    public let sentence: String
    public let sceneConceptKey: String
    public let contrastLabel: String
    public let englishGloss: String

    public init(sentence: String, sceneConceptKey: String, contrastLabel: String, englishGloss: String) {
        self.sentence = sentence
        self.sceneConceptKey = sceneConceptKey
        self.contrastLabel = contrastLabel
        self.englishGloss = englishGloss
    }
}

public struct GeneratedImmersionQuad: Codable, Sendable, Equatable {
    public let cards: [GeneratedImmersionCard]
    public let targetLanguageHint: String

    public init(cards: [GeneratedImmersionCard], targetLanguageHint: String) {
        self.cards = cards
        self.targetLanguageHint = targetLanguageHint
    }
}

public struct GeneratedRoleplayScenario: Codable, Sendable, Equatable {
    public let title: String
    public let personaName: String
    public let objective: String
    public let scenarioBrief: String
    public let openingLine: String
    public let starterPrompts: [String]
    public let sceneConceptKey: String

    public init(
        title: String,
        personaName: String,
        objective: String,
        scenarioBrief: String,
        openingLine: String,
        starterPrompts: [String],
        sceneConceptKey: String
    ) {
        self.title = title
        self.personaName = personaName
        self.objective = objective
        self.scenarioBrief = scenarioBrief
        self.openingLine = openingLine
        self.starterPrompts = starterPrompts
        self.sceneConceptKey = sceneConceptKey
    }
}

public struct GeneratedExamSubject: Codable, Sendable, Equatable {
    public let documentTitle: String
    public let documentBody: String
    public let candidateInstructions: String
    public let examinerPersona: String
    public let examinerOpening: String
    public let keyPoints: [String]
    public let helpfulStarters: [String]

    public init(documentTitle: String, documentBody: String, candidateInstructions: String, examinerPersona: String, examinerOpening: String, keyPoints: [String], helpfulStarters: [String]) {
        self.documentTitle = documentTitle
        self.documentBody = documentBody
        self.candidateInstructions = candidateInstructions
        self.examinerPersona = examinerPersona
        self.examinerOpening = examinerOpening
        self.keyPoints = keyPoints
        self.helpfulStarters = helpfulStarters
    }
}

public struct ExamExaminerTurn: Codable, Sendable, Equatable {
    public let examinerReply: String
    public let grammarRecast: String?
    public let raisedChallenge: Bool

    public init(examinerReply: String, grammarRecast: String?, raisedChallenge: Bool) {
        self.examinerReply = examinerReply
        self.grammarRecast = grammarRecast
        self.raisedChallenge = raisedChallenge
    }
}

public struct ExamEvaluationReport: Codable, Sendable, Equatable {
    public let estimatedCEFR: String
    public let estimatedNCLC: String
    public let taskCompletionScore: Int
    public let fluencyCoherenceScore: Int
    public let lexicalRangeScore: Int
    public let grammarAccuracyScore: Int
    public let overallSummary: String
    public let strengths: [String]
    public let improvements: [String]

    public init(estimatedCEFR: String, estimatedNCLC: String, taskCompletionScore: Int, fluencyCoherenceScore: Int, lexicalRangeScore: Int, grammarAccuracyScore: Int, overallSummary: String, strengths: [String], improvements: [String]) {
        self.estimatedCEFR = estimatedCEFR
        self.estimatedNCLC = estimatedNCLC
        self.taskCompletionScore = taskCompletionScore
        self.fluencyCoherenceScore = fluencyCoherenceScore
        self.lexicalRangeScore = lexicalRangeScore
        self.grammarAccuracyScore = grammarAccuracyScore
        self.overallSummary = overallSummary
        self.strengths = strengths
        self.improvements = improvements
    }
}

#endif
