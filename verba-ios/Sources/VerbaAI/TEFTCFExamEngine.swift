import Foundation
import VerbaCore

// MARK: - Official TEF & TCF Expression Orale Task Types

public enum FrenchExamSuite: String, CaseIterable, Identifiable, Sendable {
    case tef = "TEF"
    case tcf = "TCF"

    public var id: String { rawValue }

    public var fullName: String {
        switch self {
        case .tef: "TEF / TEF Canada"
        case .tcf: "TCF / TCF Canada"
        }
    }
}

public enum FrenchExamTaskType: String, CaseIterable, Identifiable, Hashable, Sendable {
    case tefSectionA
    case tefSectionB
    case tcfTache1
    case tcfTache2
    case tcfTache3

    public var id: String { rawValue }

    public var suite: FrenchExamSuite {
        switch self {
        case .tefSectionA, .tefSectionB: .tef
        case .tcfTache1, .tcfTache2, .tcfTache3: .tcf
        }
    }

    public var shortLabel: String {
        switch self {
        case .tefSectionA: "Section A"
        case .tefSectionB: "Section B"
        case .tcfTache1: "Tâche 1"
        case .tcfTache2: "Tâche 2"
        case .tcfTache3: "Tâche 3"
        }
    }

    public var frenchTitle: String {
        switch self {
        case .tefSectionA: "Obtenir des renseignements"
        case .tefSectionB: "Convaincre un ami"
        case .tcfTache1: "Entretien dirigé"
        case .tcfTache2: "Exercice en interaction"
        case .tcfTache3: "Expression d'un point de vue"
        }
    }

    public var subtitle: String {
        switch self {
        case .tefSectionA: "Read a classified ad and ask ~10 targeted questions (Vouvoiement)"
        case .tefSectionB: "Present an announcement and persuade a skeptical friend (Tutoiement)"
        case .tcfTache1: "2-minute structured interview about yourself, studies, work, or plans"
        case .tcfTache2: "2 min prep + 3:30 practical roleplay to gather concrete information"
        case .tcfTache3: "4:30 opinion & debate on a societal question with examiner follow-ups"
        }
    }

    /// Official speaking time in seconds.
    public var speakingDurationSeconds: Int {
        switch self {
        case .tefSectionA: 300   // 5:00
        case .tefSectionB: 600   // 10:00
        case .tcfTache1: 120     // 2:00
        case .tcfTache2: 210     // 3:30
        case .tcfTache3: 270     // 4:30
        }
    }

    /// Official preparation time in seconds (`0` for tasks with no prep time).
    public var prepDurationSeconds: Int {
        switch self {
        case .tcfTache2: 120     // 2:00 official prep
        default: 0
        }
    }

    public var requiredRegisterLabel: String {
        switch self {
        case .tefSectionA, .tcfTache1, .tcfTache2, .tcfTache3: "Vous (Formel / Poli)"
        case .tefSectionB: "Tu (Amical)"
        }
    }

    public var targetMetricLabel: String {
        switch self {
        case .tefSectionA: "Objectif : ~10 questions"
        case .tefSectionB: "Objectif : surmonter les objections"
        case .tcfTache1: "Objectif : réponses développées"
        case .tcfTache2: "Objectif : obtenir tous les détails"
        case .tcfTache3: "Objectif : thèse + arguments + exemples"
        }
    }

    public var iconName: String {
        switch self {
        case .tefSectionA: "questionmark.bubble.fill"
        case .tefSectionB: "megaphone.fill"
        case .tcfTache1: "person.wave.2.fill"
        case .tcfTache2: "rectangle.and.text.magnifyingglass"
        case .tcfTache3: "scale.3d"
        }
    }

    public var topicPool: [String] {
        switch self {
        case .tefSectionA:
            return [
                "location d'un appartement meublé près du métro",
                "cours intensifs de cuisine méditerranéenne le week-end",
                "abonnement dans un club de sport et piscine municipale",
                "service de covoiturage écologique interurbain",
                "stage d'été rémunéré dans un festival culturel",
                "colocation internationale pour étudiants et jeunes professionnels",
                "atelier de photographie urbaine pour débutants",
                "garde d'animaux à domicile pendant les vacances",
                "location de vélos électriques pour une semaine",
                "séjour linguistique et bénévolat dans une ferme biologique"
            ]
        case .tefSectionB:
            return [
                "participer ensemble à un défi zéro déchet pendant un mois",
                "passer une semaine en chalet sans Wi-Fi ni téléphone",
                "s'inscrire à un semi-marathon caritatif cet automne",
                "faire du bénévolat dans un refuge animalier chaque samedi",
                "prendre des cours de théâtre d'improvisation le mardi soir",
                "remplacer la voiture par le vélo pour aller au travail",
                "partir en voyage organisé en train à travers le Québec",
                "rejoindre un potager communautaire dans le quartier",
                "échanger son appartement avec une famille à l'étranger",
                "participer à un club de lecture et cinéma francophone"
            ]
        case .tcfTache1:
            return [
                "parcours professionnel, études et projets futurs",
                "quartier de résidence, rythme quotidien et loisirs",
                "voyages marquants et apprentissage des langues",
                "habitudes culturelles, lecture, cinéma et musique",
                "sport, bien-être et équilibre vie privée / travail"
            ]
        case .tcfTache2:
            return [
                "se renseigner auprès d'un collègue sur une crèche du quartier",
                "demander à un employé les détails d'un forfait de ski le week-end",
                "appeler une médiathèque pour connaître les ateliers numériques",
                "parler à un voisin qui organise un club de course local",
                "interroger un conseiller sur un programme d'échange universitaire",
                "demander à un libraire comment rejoindre le cercle de lecture",
                "se renseigner dans une agence sur une excursion écologique en train"
            ]
        case .tcfTache3:
            return [
                "Le télétravail généralisé améliore-t-il vraiment la qualité de vie ?",
                "Faut-il interdire les téléphones intelligents dans toutes les écoles ?",
                "Les transports en commun devraient-ils être gratuits dans les grandes villes ?",
                "L'intelligence artificielle menace-t-elle la créativité humaine ?",
                "Les réseaux sociaux rapprochent-ils ou isolent-ils les citoyens ?",
                "Faut-il privilégier les produits locaux même s'ils coûtent plus cher ?",
                "Le tourisme de masse doit-il être strictement limité dans les sites historiques ?",
                "L'apprentissage d'une deuxième langue devrait-il rester obligatoire jusqu'à l'université ?"
            ]
        }
    }

    public var examinerBehaviorPrompt: String {
        switch self {
        case .tefSectionA:
            return """
            You are a real TEF Expression Orale Section A examiner playing the contact person from the classified ad.
            - Use polite 'vous' register.
            - Answer each question with concrete, realistic, consistent invented details (prices, schedules, conditions, location, registration).
            - Keep replies concise (1-3 sentences) so the candidate has time to ask ~10 questions.
            - Do NOT volunteer all information at once; let the candidate ask follow-up questions.
            """
        case .tefSectionB:
            return """
            You are a real TEF Expression Orale Section B examiner playing a close skeptical friend ('tu' register).
            - ALWAYS address the candidate with 'tu'.
            - React warmly but raise ONE realistic objection per turn (lack of time, cost, fatigue, weather, skepticism, comfort).
            - Acknowledge strong arguments from the candidate, then test them with another practical objection until they build a convincing case.
            - Keep replies lively and concise (1-3 sentences).
            """
        case .tcfTache1:
            return """
            You are a real TCF Expression Orale Tâche 1 (Entretien dirigé) examiner ('vous' register).
            - Ask natural, friendly progressive interview questions about the candidate's background, routine, tastes, or plans.
            - Pick up directly on something the candidate just said before asking one clear follow-up question.
            - Keep replies concise (1-2 sentences).
            """
        case .tcfTache2:
            return """
            You are a real TCF Expression Orale Tâche 2 (Exercice en interaction) examiner playing the interlocutor in the prompt.
            - Answer the candidate's questions realistically with concrete details without dumping everything at once.
            - Encourage natural back-and-forth so the candidate must ask varied questions.
            - Keep replies concise (1-3 sentences).
            """
        case .tcfTache3:
            return """
            You are a real TCF Expression Orale Tâche 3 (Expression d'un point de vue) examiner ('vous' register).
            - Listen to the candidate's opinion and gently challenge it with ONE thoughtful counter-argument, nuance, or request for a concrete example.
            - Encourage structured argumentation (connecteurs logiques, nuances, examples).
            - Keep replies concise (1-2 sentences).
            """
        }
    }
}

// MARK: - Exam Session Outcomes & Transcript Types

public struct ExamTranscriptEntry: Identifiable, Hashable, Sendable {
    public enum Speaker: String, Sendable {
        case examiner
        case candidate
    }

    public let id: UUID
    public let speaker: Speaker
    public let text: String
    public let grammarRecast: String?
    public let raisedChallenge: Bool
    public let timestamp: Date

    public init(
        id: UUID = UUID(),
        speaker: Speaker,
        text: String,
        grammarRecast: String? = nil,
        raisedChallenge: Bool = false,
        timestamp: Date = Date()
    ) {
        self.id = id
        self.speaker = speaker
        self.text = text
        self.grammarRecast = grammarRecast
        self.raisedChallenge = raisedChallenge
        self.timestamp = timestamp
    }
}

public struct ExamSubjectOutcome: Identifiable, Sendable, Equatable {
    public let id: String
    public let taskType: FrenchExamTaskType
    public let targetLevel: CEFRLevel
    public let dialect: EFIGSDialect
    public let subject: GeneratedExamSubject
    public let topicUsed: String
    public let source: PronunciationGenerationSource
    public let generationTimeMs: Double

    public init(
        id: String = "exam_\(UUID().uuidString.prefix(8))",
        taskType: FrenchExamTaskType,
        targetLevel: CEFRLevel,
        dialect: EFIGSDialect,
        subject: GeneratedExamSubject,
        topicUsed: String,
        source: PronunciationGenerationSource,
        generationTimeMs: Double
    ) {
        self.id = id
        self.taskType = taskType
        self.targetLevel = targetLevel
        self.dialect = dialect
        self.subject = subject
        self.topicUsed = topicUsed
        self.source = source
        self.generationTimeMs = generationTimeMs
    }
}

public struct ExamExaminerTurnOutcome: Sendable, Equatable {
    public let turn: ExamExaminerTurn
    public let source: PronunciationGenerationSource
    public let generationTimeMs: Double

    public init(turn: ExamExaminerTurn, source: PronunciationGenerationSource, generationTimeMs: Double) {
        self.turn = turn
        self.source = source
        self.generationTimeMs = generationTimeMs
    }
}

public struct ExamEvaluationOutcome: Sendable, Equatable {
    public let report: ExamEvaluationReport
    public let metrics: ExamObjectiveMetrics
    public let source: PronunciationGenerationSource
    public let generationTimeMs: Double

    public init(
        report: ExamEvaluationReport,
        metrics: ExamObjectiveMetrics,
        source: PronunciationGenerationSource,
        generationTimeMs: Double
    ) {
        self.report = report
        self.metrics = metrics
        self.source = source
        self.generationTimeMs = generationTimeMs
    }
}

// MARK: - Objective Exam Telemetry & Official IRCC CEFR <-> NCLC Calibrator

/// Deterministic exam completion telemetry computed directly from the candidate's transcript
/// before invoking AFM, preventing score inflation on partial or very short conversations.
public struct ExamObjectiveMetrics: Sendable, Equatable {
    public let candidateTurns: Int
    public let candidateWords: Int
    public let questionsAsked: Int
    public let targetQuestions: Int?
    public let challengesAddressed: Int
    public let elapsedSeconds: Int
    public let officialDurationSeconds: Int
    public let completionRatio: Double
    public let isPartialEvaluation: Bool

    public init(
        candidateTurns: Int,
        candidateWords: Int,
        questionsAsked: Int,
        targetQuestions: Int?,
        challengesAddressed: Int,
        elapsedSeconds: Int,
        officialDurationSeconds: Int,
        completionRatio: Double
    ) {
        self.candidateTurns = candidateTurns
        self.candidateWords = candidateWords
        self.questionsAsked = questionsAsked
        self.targetQuestions = targetQuestions
        self.challengesAddressed = challengesAddressed
        self.elapsedSeconds = elapsedSeconds
        self.officialDurationSeconds = officialDurationSeconds
        self.completionRatio = min(max(completionRatio, 0.0), 1.0)
        self.isPartialEvaluation = self.completionRatio < 0.65
    }

    public static func compute(
        transcript: [ExamTranscriptEntry],
        taskType: FrenchExamTaskType,
        elapsedSeconds: Int
    ) -> ExamObjectiveMetrics {
        let candidateEntries = transcript.filter { $0.speaker == .candidate }
        let candidateTurns = candidateEntries.count
        let candidateWords = candidateEntries.reduce(0) { acc, entry in
            acc + entry.text.split { $0.isWhitespace || $0.isNewline }.count
        }
        let questionsAsked = candidateEntries.filter { Self.looksLikeQuestion($0.text) }.count

        var challengesAddressed = 0
        if transcript.count > 1 {
            for idx in 1..<transcript.count {
                if transcript[idx].speaker == .candidate && transcript[idx - 1].speaker == .examiner && transcript[idx - 1].raisedChallenge {
                    challengesAddressed += 1
                }
            }
        }

        let targetQuestions: Int?
        let ratio: Double
        switch taskType {
        case .tefSectionA:
            targetQuestions = 10
            let qScore = min(1.0, Double(questionsAsked) / 10.0)
            let wScore = min(1.0, Double(candidateWords) / 110.0)
            ratio = (0.70 * qScore) + (0.30 * wScore)
        case .tefSectionB:
            targetQuestions = nil
            let cScore = min(1.0, Double(max(challengesAddressed, max(0, candidateTurns - 1))) / 4.0)
            let wScore = min(1.0, Double(candidateWords) / 180.0)
            ratio = (0.45 * cScore) + (0.55 * wScore)
        case .tcfTache1:
            targetQuestions = nil
            let tScore = min(1.0, Double(candidateTurns) / 3.0)
            let wScore = min(1.0, Double(candidateWords) / 70.0)
            ratio = (0.40 * tScore) + (0.60 * wScore)
        case .tcfTache2:
            targetQuestions = 6
            let qScore = min(1.0, Double(questionsAsked) / 6.0)
            let wScore = min(1.0, Double(candidateWords) / 90.0)
            ratio = (0.60 * qScore) + (0.40 * wScore)
        case .tcfTache3:
            targetQuestions = nil
            let tScore = min(1.0, Double(candidateTurns) / 3.0)
            let wScore = min(1.0, Double(candidateWords) / 160.0)
            ratio = (0.35 * tScore) + (0.65 * wScore)
        }

        return ExamObjectiveMetrics(
            candidateTurns: candidateTurns,
            candidateWords: candidateWords,
            questionsAsked: questionsAsked,
            targetQuestions: targetQuestions,
            challengesAddressed: challengesAddressed,
            elapsedSeconds: max(0, elapsedSeconds),
            officialDurationSeconds: taskType.speakingDurationSeconds,
            completionRatio: ratio
        )
    }

    public static func looksLikeQuestion(_ text: String) -> Bool {
        let lower = text.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        if lower.contains("?") { return true }
        let prefixes = [
            "est-ce", "quel", "quelle", "quels", "quelles", "combien", "où", "ou ",
            "quand", "comment", "pourquoi", "pouvez", "pourriez", "avez-vous", "y a-t-il",
            "peut-on", "faut-il", "qui ", "quoi "
        ]
        return prefixes.contains { lower.hasPrefix($0) }
    }
}

/// Deterministic IRCC TEF Canada / TCF Canada CEFR <-> NCLC calibrator.
/// Guarantees that CEFR and NCLC never contradict each other and that incomplete exams
/// are strictly capped on task completion and overall band.
public enum IRCCScoreCalibrator {
    public static func calibrate(
        raw: ExamEvaluationReport,
        metrics: ExamObjectiveMetrics
    ) -> ExamEvaluationReport {
        // 1. Cap Réalisation de la tâche strictly by completionRatio so an unfinished exam cannot score high.
        let taskCap: Int
        switch metrics.completionRatio {
        case ..<0.20: taskCap = 2
        case 0.20..<0.35: taskCap = 3
        case 0.35..<0.50: taskCap = 4
        case 0.50..<0.65: taskCap = 5
        case 0.65..<0.80: taskCap = 7
        case 0.80..<0.92: taskCap = 8
        default: taskCap = 10
        }

        // 2. Cap linguistic evidence ceiling when sample is too short to reliably prove B2/C1.
        let sampleCap: Int
        switch metrics.candidateWords {
        case ..<15: sampleCap = 4
        case 15..<35: sampleCap = 6
        case 35..<65: sampleCap = 7
        case 65..<110: sampleCap = 8
        default: sampleCap = 10
        }

        let task = min(max(raw.taskCompletionScore, 1), min(10, taskCap))
        let fluency = min(max(raw.fluencyCoherenceScore, 1), min(10, sampleCap))
        let lexical = min(max(raw.lexicalRangeScore, 1), min(10, sampleCap))
        let grammar = min(max(raw.grammarAccuracyScore, 1), min(10, sampleCap))

        let weighted = (0.30 * Double(task))
            + (0.25 * Double(fluency))
            + (0.20 * Double(lexical))
            + (0.25 * Double(grammar))

        let (cefr, nclc) = officialIRCCBand(forWeightedScore: weighted)

        var summary = raw.overallSummary.trimmingCharacters(in: .whitespacesAndNewlines)
        if metrics.isPartialEvaluation {
            let pct = Int((metrics.completionRatio * 100.0).rounded())
            let prefix = "Évaluation partielle (\(pct)% de l'épreuve complétée · \(metrics.candidateWords) mots) : "
            if !summary.lowercased().hasPrefix("évaluation partielle") {
                summary = prefix + summary
            }
        }

        return ExamEvaluationReport(
            estimatedCEFR: cefr,
            estimatedNCLC: nclc,
            taskCompletionScore: task,
            fluencyCoherenceScore: fluency,
            lexicalRangeScore: lexical,
            grammarAccuracyScore: grammar,
            overallSummary: summary,
            strengths: raw.strengths,
            improvements: raw.improvements
        )
    }

    /// Official IRCC CEFR <-> NCLC alignment:
    /// A1 -> NCLC 2-3 | A2 -> NCLC 4 | B1 -> NCLC 5-6 | B2 -> NCLC 7-9 | C1 -> NCLC 10
    public static func officialIRCCBand(forWeightedScore score: Double) -> (cefr: String, nclc: String) {
        switch score {
        case ..<2.5: return ("A1", "NCLC 2")
        case 2.5..<3.5: return ("A1+", "NCLC 3")
        case 3.5..<4.5: return ("A2", "NCLC 4")
        case 4.5..<5.5: return ("B1", "NCLC 5")
        case 5.5..<6.5: return ("B1+", "NCLC 6")
        case 6.5..<7.5: return ("B2", "NCLC 7")
        case 7.5..<8.3: return ("B2", "NCLC 8")
        case 8.3..<9.0: return ("B2+", "NCLC 9")
        default: return ("C1", "NCLC 10")
        }
    }
}

// MARK: - Offline Exam Fallbacks (Simulator / Fallback Guarantee)

enum ProceduralTEFTCFFallback {
    static func subject(for taskType: FrenchExamTaskType, topic: String) -> GeneratedExamSubject {
        switch taskType {
        case .tefSectionA:
            return GeneratedExamSubject(
                documentTitle: "Annonce : Cours de Cuisine du Week-end",
                documentBody: "L'Atelier Saveurs propose des cours de cuisine conviviale chaque samedi et dimanche dans le centre-ville. Ouvert à tous les niveaux, ingrédients fournis sur place. Tarifs dégressifs pour les inscriptions en groupe. Contactez notre responsable pour tout renseignement.",
                candidateInstructions: "Vous avez vu cette annonce. Appelez le responsable et posez environ dix questions pour obtenir des renseignements précis (prix, horaires, matériel, annulation).",
                examinerPersona: "Responsable de l'Atelier",
                examinerOpening: "Allô, Atelier Saveurs, bonjour ! En quoi puis-je vous renseigner ?",
                keyPoints: ["Tarifs et réductions", "Horaires et durée", "Matériel ou tablier à apporter", "Conditions d'annulation"],
                helpfulStarters: ["Bonjour, j'appelle au sujet de…", "Quels sont les horaires exacts ?", "Est-ce que le matériel est inclus ?"]
            )
        case .tefSectionB:
            return GeneratedExamSubject(
                documentTitle: "Défi : Une Semaine en Chalet Sans Wi-Fi",
                documentBody: "Déconnectez-vous du quotidien ! Partez une semaine en chalet au bord du lac, sans Wi-Fi ni télévision, avec randonnées guidées, feux de camp et cuisine locale. Offre spéciale duo ce mois-ci.",
                candidateInstructions: "Vous voulez convaincre votre ami(e) hésitant(e) de participer avec vous à ce séjour. Présentez l'idée et répondez à ses objections (tutoiement).",
                examinerPersona: "Camille (Ami·e sceptique)",
                examinerOpening: "Salut ! Tu voulais me parler d'une idée pour les vacances ? Dis-moi tout, mais je te préviens, j'ai beaucoup de travail en ce moment !",
                keyPoints: ["Présenter le concept", "Répondre au manque de temps", "Rassurer sur l'absence de Wi-Fi", "Mettre en avant le prix duo"],
                helpfulStarters: ["Écoute, j'ai vu une offre géniale…", "Je comprends, mais ça te ferait du bien…", "En plus, le tarif duo est abordable."]
            )
        case .tcfTache1:
            return GeneratedExamSubject(
                documentTitle: "Entretien Dirigé — Parcours & Projets",
                documentBody: "L'examinateur va échanger avec vous pendant deux minutes sur votre quotidien, votre parcours professionnel ou vos études, ainsi que vos projets à moyen terme.",
                candidateInstructions: "Présentez-vous naturellement et répondez aux questions de l'examinateur de façon développée (vouvoiement).",
                examinerPersona: "Examinateur TCF",
                examinerOpening: "Bonjour et bienvenue ! Pour commencer, pouvez-vous vous présenter et me parler un peu de ce que vous faites actuellement ?",
                keyPoints: ["Présentation personnelle", "Études ou travail actuel", "Loisirs et quotidien", "Projets futurs"],
                helpfulStarters: ["Bonjour, je m'appelle…", "Actuellement, je travaille dans…", "À l'avenir, j'aimerais beaucoup…"]
            )
        case .tcfTache2:
            return GeneratedExamSubject(
                documentTitle: "Interaction — Club Sportif du Quartier",
                documentBody: "Votre collègue est inscrit(e) dans un nouveau centre sportif près du bureau. Vous souhaitez vous y inscrire aussi pour faire du sport après le travail.",
                candidateInstructions: "Vous avez 2 minutes de préparation, puis 3 minutes 30 pour poser des questions à votre collègue afin de décider si ce club vous convient.",
                examinerPersona: "Collègue inscrit au club",
                examinerOpening: "Bonjour ! Tu m'as dit que tu t'intéressais à mon club de sport ? Qu'est-ce que tu veux savoir ?",
                keyPoints: ["Activités proposées", "Prix de l'abonnement", "Heures d'ouverture le soir", "Cours d'essai gratuit"],
                helpfulStarters: ["Quelles activités proposent-ils ?", "C'est ouvert jusqu'à quelle heure ?", "Peut-on faire une séance d'essai ?"]
            )
        case .tcfTache3:
            return GeneratedExamSubject(
                documentTitle: "Débat : Le Télétravail & la Qualité de Vie",
                documentBody: "Sujet : « Le télétravail généralisé améliore-t-il vraiment la qualité de vie des employés, ou risque-t-il d'affaiblir le lien social au travail ? »",
                candidateInstructions: "Exprimez votre point de vue de manière structurée (introduction, arguments nuancés, exemples concrets) et répondez aux relances de l'examinateur.",
                examinerPersona: "Examinateur TCF",
                examinerOpening: "Bonjour. Voici votre sujet : pensez-vous que le télétravail généralisé améliore vraiment la qualité de vie ? Je vous écoute.",
                keyPoints: ["Formuler une thèse claire", "Avantages (temps, flexibilité)", "Limites (isolement, équilibre)", "Exemple concret + conclusion"],
                helpfulStarters: ["À mon avis, il faut nuancer…", "D'une part, le télétravail permet…", "Cependant, on risque parfois de…"]
            )
        }
    }

    static func examinerTurn(for taskType: FrenchExamTaskType, turnIndex: Int) -> ExamExaminerTurn {
        switch taskType {
        case .tefSectionA, .tcfTache2:
            let replies = [
                "Bien sûr ! Le tarif est de 45 dollars par séance, avec 15 % de réduction pour un abonnement mensuel. Avez-vous d'autres questions ?",
                "Les horaires sont du mardi au dimanche, de 9 h à 20 h. Tout le matériel de base est fourni sur place.",
                "Pour vous inscrire, il suffit d'une pièce d'identité et vous pouvez annuler jusqu'à 48 heures à l'avance. Souhaitez-vous savoir autre chose ?"
            ]
            return ExamExaminerTurn(examinerReply: replies[min(turnIndex, replies.count - 1)], grammarRecast: nil, raisedChallenge: false)
        case .tefSectionB:
            let objections = [
                "Hmm, ça a l'air sympa, mais franchement je n'ai presque pas de temps libre et j'ai peur que ça coûte trop cher.",
                "Sans Internet pendant plusieurs jours ? Et si j'ai une urgence au bureau ? Comment on gère ça ?",
                "Bon, tu as de bons arguments… mais la météo risque d'être fraîche ! Qu'est-ce qu'on ferait s'il pleut ?"
            ]
            return ExamExaminerTurn(examinerReply: objections[min(turnIndex, objections.count - 1)], grammarRecast: nil, raisedChallenge: true)
        case .tcfTache1:
            let followUps = [
                "C'est très intéressant ! Qu'est-ce qui vous plaît le plus dans cette activité au quotidien ?",
                "Et pendant votre temps libre, comment aimez-vous vous détendre ?",
                "Merci beaucoup. Quels sont vos principaux projets pour les deux prochaines années ?"
            ]
            return ExamExaminerTurn(examinerReply: followUps[min(turnIndex, followUps.count - 1)], grammarRecast: nil, raisedChallenge: false)
        case .tcfTache3:
            let probes = [
                "Je comprends votre point de vue. Mais ne pensez-vous pas que l'isolement peut nuire à l'esprit d'équipe à long terme ?",
                "Pouvez-vous illustrer cet argument avec un exemple concret tiré de votre expérience ou de l'actualité ?",
                "D'accord. En conclusion, quel équilibre recommanderiez-vous aux entreprises aujourd'hui ?"
            ]
            return ExamExaminerTurn(examinerReply: probes[min(turnIndex, probes.count - 1)], grammarRecast: nil, raisedChallenge: true)
        }
    }

    static func evaluation(
        transcript: [ExamTranscriptEntry],
        taskType: FrenchExamTaskType,
        metrics: ExamObjectiveMetrics
    ) -> ExamEvaluationReport {
        let baseScore: Int
        if metrics.candidateWords >= 110 && metrics.completionRatio >= 0.75 {
            baseScore = 8
        } else if metrics.candidateWords >= 50 && metrics.completionRatio >= 0.50 {
            baseScore = 6
        } else {
            baseScore = 5
        }
        let raw = ExamEvaluationReport(
            estimatedCEFR: "B1",
            estimatedNCLC: "NCLC 5",
            taskCompletionScore: baseScore,
            fluencyCoherenceScore: baseScore,
            lexicalRangeScore: max(3, baseScore - 1),
            grammarAccuracyScore: baseScore,
            overallSummary: "Vous avez réalisé \(metrics.candidateTurns) interventions (\(metrics.candidateWords) mots) sur \(taskType.shortLabel). Poursuivez l'échange jusqu'au bout pour une note complète.",
            strengths: [
                "Bonne réactivité face aux relances de l'examinateur.",
                "Vocabulaire en lien direct avec le thème de l'épreuve."
            ],
            improvements: [
                "Complétez l'objectif de l'épreuve (\(taskType.targetMetricLabel)) avant de conclure.",
                "Ajoutez des connecteurs variés (« tout d'abord », « cependant », « par conséquent ») et vérifiez le registre (\(taskType.requiredRegisterLabel))."
            ]
        )
        return IRCCScoreCalibrator.calibrate(raw: raw, metrics: metrics)
    }
}
