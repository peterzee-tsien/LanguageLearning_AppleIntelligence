import SwiftUI
import VerbaCore
import VerbaCurriculum
import VerbaSpeech
import VerbaAI

// MARK: - TEF / TCF Exam Hub

struct TEFTCFHubView: View {
    let services: VerbaAppServices
    let progress: CurriculumProgressStore

    @State private var selectedSuite: FrenchExamSuite = .tef
    @State private var selectedLevel: DifficultyTier = .b1
    @State private var frenchDialect: EFIGSDialect = .frCA
    @State private var afmStatus: TutorAvailabilityStatus?

    private var tasksForSuite: [FrenchExamTaskType] {
        FrenchExamTaskType.allCases.filter { $0.suite == selectedSuite }
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                suiteAndDialectControls
                targetLevelSelector

                VStack(alignment: .leading, spacing: 8) {
                    ForEach(tasksForSuite) { task in
                        NavigationLink(
                            value: TEFTCFTaskRoute(
                                taskType: task,
                                targetLevel: selectedLevel,
                                dialect: frenchDialect
                            )
                        ) {
                            ExamTaskCard(
                                task: task,
                                targetLevel: selectedLevel,
                                isCompleted: progress.isCompleted("exam_\(task.rawValue)")
                            )
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
            .padding(14)
        }
        .navigationTitle("TEF / TCF")
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Menu {
                    Picker("Dialect", selection: $frenchDialect) {
                        Text("Français (Canada)").tag(EFIGSDialect.frCA)
                        Text("Français (France)").tag(EFIGSDialect.frFR)
                    }
                } label: {
                    Label(frenchDialect.rawValue, systemImage: "globe")
                        .font(.subheadline.weight(.semibold))
                }
            }
        }
        .navigationDestination(for: TEFTCFTaskRoute.self) { route in
            TEFTCFExamSessionView(
                taskType: route.taskType,
                targetLevel: route.targetLevel,
                dialect: route.dialect,
                services: services,
                progress: progress
            )
        }
        .task(id: frenchDialect) {
            afmStatus = await services.tutorEngine.availabilityStatus(for: frenchDialect)
        }
    }

    private var suiteAndDialectControls: some View {
        HStack(spacing: 10) {
            Picker("Exam", selection: $selectedSuite) {
                ForEach(FrenchExamSuite.allCases) { suite in
                    Text(suite.rawValue).tag(suite)
                }
            }
            .pickerStyle(.segmented)

            Text(afmStatus?.isUsable == true ? "AFM" : "Offline")
                .font(.caption2.weight(.bold))
                .padding(.horizontal, 8)
                .padding(.vertical, 5)
                .background((afmStatus?.isUsable == true ? Color.green : Color.orange).opacity(0.16), in: Capsule())
                .foregroundStyle(afmStatus?.isUsable == true ? .green : .orange)
        }
    }

    private var targetLevelSelector: some View {
        HStack(spacing: 6) {
            ForEach(DifficultyTier.allCases) { tier in
                let isSelected = selectedLevel == tier
                Button {
                    selectedLevel = tier
                } label: {
                    Text(tier.rawValue)
                        .font(.caption.weight(.bold))
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 8)
                        .background(isSelected ? tier.accentColor : tier.accentColor.opacity(0.12), in: RoundedRectangle(cornerRadius: 10, style: .continuous))
                        .foregroundStyle(isSelected ? .white : .primary)
                }
                .buttonStyle(.plain)
            }
        }
    }
}

struct TEFTCFTaskRoute: Hashable {
    let taskType: FrenchExamTaskType
    let targetLevel: DifficultyTier
    let dialect: EFIGSDialect
}

private struct ExamTaskCard: View {
    let task: FrenchExamTaskType
    let targetLevel: DifficultyTier
    let isCompleted: Bool

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: task.iconName)
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(targetLevel.accentColor)
                .frame(width: 36, height: 36)
                .background(targetLevel.accentColor.opacity(0.14), in: RoundedRectangle(cornerRadius: 10, style: .continuous))

            VStack(alignment: .leading, spacing: 3) {
                HStack(spacing: 6) {
                    Text("\(task.shortLabel) · \(task.frenchTitle)")
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(.primary)
                        .lineLimit(1)
                    if isCompleted {
                        Image(systemName: "checkmark.seal.fill")
                            .font(.caption2)
                            .foregroundStyle(.green)
                    }
                }

                HStack(spacing: 6) {
                    Label(formattedDuration, systemImage: "timer")
                    Text("·")
                    Text(task.requiredRegisterLabel.components(separatedBy: " ").first ?? "Vous")
                }
                .font(.caption2.weight(.semibold))
                .foregroundStyle(targetLevel.accentColor)
            }

            Spacer()

            Image(systemName: "chevron.right")
                .font(.caption2.weight(.semibold))
                .foregroundStyle(.tertiary)
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 10)
        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 12, style: .continuous)
                .stroke(isCompleted ? Color.green.opacity(0.32) : Color.secondary.opacity(0.14), lineWidth: 1)
        )
    }

    private var formattedDuration: String {
        let mins = task.speakingDurationSeconds / 60
        let secs = task.speakingDurationSeconds % 60
        let speakStr = secs == 0 ? "\(mins) min" : "\(mins)m\(secs)"
        if task.prepDurationSeconds > 0 {
            return "\(task.prepDurationSeconds / 60)m prep + \(speakStr)"
        }
        return speakStr
    }
}

// MARK: - Live TEF / TCF Exam Session Simulator

struct TEFTCFExamSessionView: View {
    let taskType: FrenchExamTaskType
    let targetLevel: DifficultyTier
    let dialect: EFIGSDialect
    let services: VerbaAppServices
    let progress: CurriculumProgressStore

    @State private var currentExam: ExamSubjectOutcome?
    @State private var recentTitles: [String] = []
    @State private var transcript: [ExamTranscriptEntry] = []
    @State private var checkedKeyPoints: Set<String> = []

    @State private var isGeneratingSubject: Bool = false
    @State private var isExaminerThinking: Bool = false
    @State private var isEvaluating: Bool = false
    @State private var isListening: Bool = false
    @State private var didCancelListening: Bool = false
    @State private var liveVolatileText: String = ""
    @State private var typedReply: String = ""

    @State private var isDocumentExpanded: Bool = true
    @State private var showStarters: Bool = false
    @State private var slowPlayback: Bool = false

    // Official Timer State
    @State private var inPrepPhase: Bool = false
    @State private var remainingSeconds: Int = 300
    @State private var timerPaused: Bool = false
    @State private var evaluationOutcome: ExamEvaluationOutcome?
    @State private var showEarlyEvalAlert: Bool = false

    private var elapsedSpeakingSeconds: Int {
        inPrepPhase ? 0 : max(0, taskType.speakingDurationSeconds - remainingSeconds)
    }

    private var liveMetrics: ExamObjectiveMetrics {
        ExamObjectiveMetrics.compute(
            transcript: transcript,
            taskType: taskType,
            elapsedSeconds: elapsedSpeakingSeconds
        )
    }

    private let timer = Timer.publish(every: 1, on: .main, in: .common).autoconnect()

    private var candidateTurnCount: Int {
        transcript.filter { $0.speaker == .candidate }.count
    }

    private var questionCount: Int {
        transcript.filter { $0.speaker == .candidate && ($0.text.contains("?") || $0.text.lowercased().hasPrefix("est-ce") || $0.text.lowercased().hasPrefix("quel") || $0.text.lowercased().hasPrefix("combien") || $0.text.lowercased().hasPrefix("où") || $0.text.lowercased().hasPrefix("quand") || $0.text.lowercased().hasPrefix("comment") || $0.text.lowercased().hasPrefix("pouvez")) }.count
    }

    var body: some View {
        VStack(spacing: 0) {
            examTimerBar
            if let exam = currentExam {
                collapsiblePromptCard(exam)
                Divider()
                if inPrepPhase {
                    prepPhaseBanner
                }
                transcriptScrollView
                if showStarters {
                    startersStrip(exam.subject.helpfulStarters)
                }
                liveListeningBanner
                inputFooter
            } else {
                loadingSubjectView
            }
        }
        .navigationTitle("\(taskType.suite.rawValue) \(taskType.shortLabel)")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button {
                    Task { await loadFreshSubject() }
                } label: {
                    Label("Nouveau Sujet", systemImage: "sparkles")
                        .font(.caption.weight(.semibold))
                }
                .disabled(isGeneratingSubject || isExaminerThinking)
            }
        }
        .sheet(item: Binding(
            get: { evaluationOutcome.map(IdentifiableExamEval.init) },
            set: { if $0 == nil { evaluationOutcome = nil } }
        )) { wrapped in
            ExamRubricSheet(
                outcome: wrapped.outcome,
                rubricTitle: "Grille d'évaluation (\(taskType.suite.rawValue) \(taskType.shortLabel))",
                showNCLCBadge: true,
                primaryActionTitle: "Nouveau Sujet \(taskType.suite.rawValue) \(taskType.shortLabel)",
                onPracticeAnother: {
                    evaluationOutcome = nil
                    Task { await loadFreshSubject() }
                },
                onDismiss: { evaluationOutcome = nil }
            )
            .presentationDetents([.large])
        }
        .alert("Épreuve incomplète", isPresented: $showEarlyEvalAlert) {
            Button("Continuer l'épreuve", role: .cancel) {}
            Button("Évaluer quand même") {
                Task { await evaluateCurrentExam() }
            }
        } message: {
            let pct = Int((liveMetrics.completionRatio * 100.0).rounded())
            Text("Vous avez complété environ \(pct)% de l'épreuve (\(liveMetrics.candidateWords) mots · \(liveMetrics.candidateTurns) interventions). La note de tâche sera plafonnée en conséquence.")
        }
        .onReceive(timer) { _ in
            guard currentExam != nil, !timerPaused, !isGeneratingSubject else { return }
            if remainingSeconds > 0 {
                remainingSeconds -= 1
            } else if inPrepPhase {
                inPrepPhase = false
                remainingSeconds = taskType.speakingDurationSeconds
                if let opening = currentExam?.subject.examinerOpening {
                    Task { await speak(opening) }
                }
            }
        }
        .task {
            if currentExam == nil {
                await loadFreshSubject()
            }
        }
    }

    // MARK: Timer & Progress Header

    private var examTimerBar: some View {
        HStack(spacing: 10) {
            HStack(spacing: 5) {
                Image(systemName: inPrepPhase ? "pencil.and.outline" : "timer")
                    .font(.caption.weight(.bold))
                Text(inPrepPhase ? "PRÉP \(formattedTime(remainingSeconds))" : formattedTime(remainingSeconds))
                    .font(.system(.subheadline, design: .monospaced).weight(.bold))
            }
            .padding(.horizontal, 10)
            .padding(.vertical, 5)
            .background(
                (remainingSeconds <= 30 && !inPrepPhase ? Color.red : (inPrepPhase ? Color.orange : Color.accentColor)).opacity(0.16),
                in: Capsule()
            )
            .foregroundStyle(remainingSeconds <= 30 && !inPrepPhase ? .red : (inPrepPhase ? .orange : Color.accentColor))

            Button {
                timerPaused.toggle()
            } label: {
                Image(systemName: timerPaused ? "play.fill" : "pause.fill")
                    .font(.caption)
            }
            .buttonStyle(.bordered)
            .controlSize(.mini)

            if taskType == .tefSectionA {
                Text("Q: \(questionCount)/10")
                    .font(.caption.monospacedDigit().weight(.semibold))
                    .foregroundStyle(questionCount >= 8 ? .green : .secondary)
            } else {
                Text("Tours: \(candidateTurnCount)")
                    .font(.caption.monospacedDigit().weight(.semibold))
                    .foregroundStyle(.secondary)
            }

            Spacer()

            Button {
                if liveMetrics.isPartialEvaluation {
                    showEarlyEvalAlert = true
                } else {
                    Task { await evaluateCurrentExam() }
                }
            } label: {
                HStack(spacing: 4) {
                    if isEvaluating {
                        ProgressView().controlSize(.mini)
                    } else {
                        Image(systemName: "checkmark.seal.fill")
                    }
                    Text(isEvaluating ? "Notation…" : "Évaluer")
                        .font(.caption.weight(.bold))
                }
            }
            .buttonStyle(.borderedProminent)
            .tint(.green)
            .controlSize(.small)
            .disabled(candidateTurnCount == 0 || isEvaluating || isExaminerThinking)
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 8)
        .background(.ultraThinMaterial)
    }

    // MARK: Collapsible Official Sujet / Annonce Card

    private func collapsiblePromptCard(_ exam: ExamSubjectOutcome) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Button {
                withAnimation(.easeInOut(duration: 0.2)) {
                    isDocumentExpanded.toggle()
                }
            } label: {
                HStack(spacing: 8) {
                    Image(systemName: "doc.text.fill")
                        .foregroundStyle(targetLevel.accentColor)
                    Text(exam.subject.documentTitle)
                        .font(.subheadline.weight(.bold))
                        .foregroundStyle(.primary)
                        .lineLimit(1)
                    Spacer()
                    Text(exam.taskType.requiredRegisterLabel.components(separatedBy: " ").first ?? "Vous")
                        .font(.caption2.weight(.bold))
                        .padding(.horizontal, 7)
                        .padding(.vertical, 2)
                        .background(targetLevel.accentColor.opacity(0.16), in: Capsule())
                        .foregroundStyle(targetLevel.accentColor)
                    Image(systemName: isDocumentExpanded ? "chevron.up" : "chevron.down")
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(.secondary)
                }
            }
            .buttonStyle(.plain)

            if isDocumentExpanded {
                Text(exam.subject.documentBody)
                    .font(.footnote)
                    .padding(10)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(Color.secondary.opacity(0.09), in: RoundedRectangle(cornerRadius: 10, style: .continuous))

                Text("Consigne : \(exam.subject.candidateInstructions)")
                    .font(.caption.weight(.medium))
                    .foregroundStyle(.secondary)

                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 6) {
                        ForEach(exam.subject.keyPoints, id: \.self) { point in
                            let checked = checkedKeyPoints.contains(point)
                            Button {
                                if checked { checkedKeyPoints.remove(point) } else { checkedKeyPoints.insert(point) }
                            } label: {
                                Label(point, systemImage: checked ? "checkmark.circle.fill" : "circle")
                                    .font(.caption2.weight(.medium))
                                    .padding(.horizontal, 8)
                                    .padding(.vertical, 4)
                                    .background(checked ? Color.green.opacity(0.16) : Color.secondary.opacity(0.10), in: Capsule())
                                    .foregroundStyle(checked ? .green : .primary)
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }
            }
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 9)
        .background(.background)
    }

    private var prepPhaseBanner: some View {
        HStack {
            Label("Temps de préparation officiel (TCF Tâche 2)", systemImage: "clock.fill")
                .font(.caption.weight(.semibold))
                .foregroundStyle(.orange)
            Spacer()
            Button("Commencer") {
                inPrepPhase = false
                remainingSeconds = taskType.speakingDurationSeconds
                if let opening = currentExam?.subject.examinerOpening {
                    Task { await speak(opening) }
                }
            }
            .font(.caption.weight(.bold))
            .buttonStyle(.borderedProminent)
            .tint(.orange)
            .controlSize(.mini)
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 8)
        .background(Color.orange.opacity(0.12))
    }

    // MARK: Live Transcript

    private var transcriptScrollView: some View {
        ScrollViewReader { proxy in
            ScrollView {
                LazyVStack(spacing: 12) {
                    ForEach(transcript) { entry in
                        bubbleView(entry)
                            .id(entry.id)
                    }
                    if isExaminerThinking {
                        HStack(spacing: 8) {
                            ProgressView().controlSize(.small)
                            Text("\(currentExam?.subject.examinerPersona ?? "Examinateur") réfléchit…")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                            Spacer()
                        }
                        .padding(.horizontal, 6)
                    }
                }
                .padding(14)
            }
            .onChange(of: transcript.count) { _, _ in
                if let lastID = transcript.last?.id {
                    withAnimation { proxy.scrollTo(lastID, anchor: .bottom) }
                }
            }
        }
    }

    private func bubbleView(_ entry: ExamTranscriptEntry) -> some View {
        VStack(alignment: entry.speaker == .candidate ? .trailing : .leading, spacing: 5) {
            if let recast = entry.grammarRecast, !recast.isEmpty {
                HStack(spacing: 5) {
                    Image(systemName: "wand.and.stars")
                        .font(.caption2)
                    Text(recast)
                        .font(.caption.weight(.semibold))
                }
                .padding(.horizontal, 10)
                .padding(.vertical, 4)
                .background(Color.teal.opacity(0.15), in: Capsule())
                .foregroundStyle(.teal)
            }

            if entry.speaker == .examiner && entry.raisedChallenge {
                Label(taskType == .tefSectionB ? "Objection" : "Relance examinateur", systemImage: "exclamationmark.bubble.fill")
                    .font(.caption2.weight(.bold))
                    .foregroundStyle(.orange)
            }

            HStack {
                if entry.speaker == .candidate { Spacer(minLength: 40) }
                HStack(alignment: .top, spacing: 8) {
                    Text(entry.text)
                        .font(.body)
                        .fixedSize(horizontal: false, vertical: true)
                    if entry.speaker == .examiner {
                        Button {
                            Task { await speak(entry.text) }
                        } label: {
                            Image(systemName: "speaker.wave.2.fill")
                                .font(.caption)
                        }
                        .buttonStyle(.plain)
                        .foregroundStyle(.tint)
                    }
                }
                .padding(.horizontal, 13)
                .padding(.vertical, 9)
                .background(
                    entry.speaker == .candidate ? Color.accentColor : Color.secondary.opacity(0.13),
                    in: RoundedRectangle(cornerRadius: 16, style: .continuous)
                )
                .foregroundStyle(entry.speaker == .candidate ? .white : .primary)

                if entry.speaker == .examiner { Spacer(minLength: 40) }
            }
        }
    }

    private func startersStrip(_ starters: [String]) -> some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                ForEach(starters, id: \.self) { phrase in
                    Button {
                        typedReply = phrase
                    } label: {
                        Text(phrase)
                            .font(.caption.weight(.medium))
                            .lineLimit(1)
                            .padding(.horizontal, 10)
                            .padding(.vertical, 6)
                            .background(Color.accentColor.opacity(0.12), in: Capsule())
                            .foregroundStyle(.primary)
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 6)
        }
    }

    @ViewBuilder
    private var liveListeningBanner: some View {
        if isListening || !liveVolatileText.isEmpty {
            HStack(alignment: .top, spacing: 8) {
                Circle().fill(Color.red).frame(width: 8, height: 8).padding(.top, 5)
                VStack(alignment: .leading, spacing: 2) {
                    Text(liveVolatileText.isEmpty ? "Micro actif — parlez à votre rythme, puis touchez Envoyer…" : liveVolatileText)
                        .font(.subheadline)
                        .lineLimit(4)
                    if isListening {
                        Text("Prenez le temps de réfléchir ; l'examinateur attend que vous touchiez Envoyer.")
                            .font(.caption2)
                            .foregroundStyle(.secondary)
                    }
                }
                Spacer()
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 8)
            .background(Color.red.opacity(0.08))
        }
    }

    private var inputFooter: some View {
        VStack(spacing: 8) {
            HStack(spacing: 8) {
                TextField("Répondez en français…", text: $typedReply)
                    .textFieldStyle(.roundedBorder)
                    .submitLabel(.send)
                    .onSubmit { submitTyped() }
                    .disabled(isExaminerThinking || isListening)

                Button {
                    submitTyped()
                } label: {
                    Image(systemName: "arrow.up.circle.fill")
                        .font(.title2)
                }
                .disabled(typedReply.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty || isExaminerThinking || isListening)
            }

            HStack(spacing: 10) {
                Toggle(isOn: $slowPlayback) {
                    Label("0.75×", systemImage: "tortoise.fill")
                        .font(.caption.weight(.semibold))
                }
                .toggleStyle(.button)
                .controlSize(.small)

                Toggle(isOn: $showStarters) {
                    Label("Indices", systemImage: "lightbulb.fill")
                        .font(.caption.weight(.semibold))
                }
                .toggleStyle(.button)
                .controlSize(.small)

                Spacer()

                if isListening {
                    Button(role: .destructive) {
                        didCancelListening = true
                        Task { await services.speechSession.stopListening() }
                    } label: {
                        Text("Annuler")
                            .font(.caption.weight(.semibold))
                    }
                    .buttonStyle(.bordered)
                    .controlSize(.small)
                }

                Button {
                    Task { await toggleVoiceTurn() }
                } label: {
                    Label(
                        isListening ? "Envoyer" : "Parler",
                        systemImage: isListening ? "paperplane.circle.fill" : "mic.circle.fill"
                    )
                    .font(.headline)
                    .padding(.horizontal, 20)
                    .padding(.vertical, 10)
                    .background(isListening ? Color.green : Color.accentColor, in: Capsule())
                    .foregroundStyle(.white)
                }
                .disabled(isExaminerThinking)
            }
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 10)
        .background(.bar)
    }

    private var loadingSubjectView: some View {
        VStack(spacing: 14) {
            Spacer()
            ProgressView("Génération d'un sujet \(taskType.suite.rawValue) \(taskType.shortLabel) avec AFM…")
                .font(.subheadline)
            Spacer()
        }
    }

    // MARK: Actions

    private func loadFreshSubject() async {
        isGeneratingSubject = true
        timerPaused = false
        checkedKeyPoints.removeAll()
        transcript.removeAll()
        isDocumentExpanded = true
        defer { isGeneratingSubject = false }

        let outcome = await services.tutorEngine.generateExamSubject(
            taskType: taskType,
            targetLevel: targetLevel.cefrLevel,
            dialect: dialect,
            recentTitles: recentTitles
        )
        currentExam = outcome
        recentTitles.append(outcome.subject.documentTitle)
        transcript = [
            ExamTranscriptEntry(speaker: .examiner, text: outcome.subject.examinerOpening)
        ]

        if taskType.prepDurationSeconds > 0 {
            inPrepPhase = true
            remainingSeconds = taskType.prepDurationSeconds
        } else {
            inPrepPhase = false
            remainingSeconds = taskType.speakingDurationSeconds
            await speak(outcome.subject.examinerOpening)
        }
    }

    private func submitTyped() {
        let trimmed = typedReply.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }
        typedReply = ""
        Task { await submitCandidateTurn(trimmed) }
    }

    private func toggleVoiceTurn() async {
        if isListening {
            await services.speechSession.stopListening()
            return
        }
        if inPrepPhase {
            inPrepPhase = false
            remainingSeconds = taskType.speakingDurationSeconds
        }
        liveVolatileText = ""
        didCancelListening = false
        isListening = true

        let sentinel = VerifiedSentence(
            id: "exam_turn",
            language: .french,
            dialect: dialect,
            text: "",
            cefrLevel: targetLevel.cefrLevel,
            lemmas: [],
            ipaTokens: [],
            ipaTranscription: ""
        )
        do {
            let eval = try await services.speechSession.evaluateUtterance(
                targetSentence: sentinel,
                dialect: dialect,
                maxDurationSeconds: 120.0,
                autoStopOnSilence: false,
                onReadyToSpeak: {},
                onVolatileText: { partial in
                    Task { @MainActor in
                        liveVolatileText = partial
                    }
                }
            )
            isListening = false
            let wasCancelled = didCancelListening
            didCancelListening = false
            let spoken = eval.finalTranscript.trimmingCharacters(in: .whitespacesAndNewlines)
            let final = spoken.isEmpty ? liveVolatileText.trimmingCharacters(in: .whitespacesAndNewlines) : spoken
            liveVolatileText = ""
            if !wasCancelled, !final.isEmpty {
                await submitCandidateTurn(final)
            }
        } catch {
            isListening = false
            didCancelListening = false
            liveVolatileText = ""
        }
    }

    private func submitCandidateTurn(_ text: String) async {
        guard let exam = currentExam else { return }
        if inPrepPhase {
            inPrepPhase = false
            remainingSeconds = taskType.speakingDurationSeconds
        }
        // Collapse document card slightly after 2 candidate turns so chat is comfortable.
        if candidateTurnCount == 1 {
            withAnimation { isDocumentExpanded = false }
        }

        transcript.append(ExamTranscriptEntry(speaker: .candidate, text: text))
        isExaminerThinking = true
        defer { isExaminerThinking = false }

        let outcome = await services.tutorEngine.generateExamExaminerReply(
            candidateUtterance: text,
            exam: exam,
            transcript: transcript
        )
        transcript.append(
            ExamTranscriptEntry(
                speaker: .examiner,
                text: outcome.turn.examinerReply,
                grammarRecast: outcome.turn.grammarRecast,
                raisedChallenge: outcome.turn.raisedChallenge
            )
        )
        await speak(outcome.turn.examinerReply)
    }

    private func evaluateCurrentExam() async {
        guard let exam = currentExam else { return }
        timerPaused = true
        isEvaluating = true
        defer { isEvaluating = false }

        let outcome = await services.tutorEngine.evaluateExamPerformance(
            exam: exam,
            transcript: transcript,
            elapsedSeconds: elapsedSpeakingSeconds
        )
        progress.markCompleted("exam_\(taskType.rawValue)")
        evaluationOutcome = outcome
    }

    private func speak(_ text: String) async {
        try? await services.ttsEngine.speak(
            text,
            dialect: dialect,
            rate: slowPlayback ? .slowArticulation : .natural,
            voiceID: nil
        )
    }

    private func formattedTime(_ seconds: Int) -> String {
        let m = max(seconds, 0) / 60
        let s = max(seconds, 0) % 60
        return String(format: "%02d:%02d", m, s)
    }
}

// MARK: - Official TEF / TCF CEFR + NCLC Evaluation Sheet

struct IdentifiableExamEval: Identifiable {
    let id = UUID()
    let outcome: ExamEvaluationOutcome
}

struct ExamRubricSheet: View {
    let outcome: ExamEvaluationOutcome
    let rubricTitle: String
    let showNCLCBadge: Bool
    let primaryActionTitle: String?
    let onPracticeAnother: (() -> Void)?
    let onDismiss: () -> Void

    private var report: ExamEvaluationReport { outcome.report }
    private var metrics: ExamObjectiveMetrics { outcome.metrics }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    if metrics.isPartialEvaluation {
                        HStack(spacing: 8) {
                            Image(systemName: "exclamationmark.triangle.fill")
                                .foregroundStyle(.orange)
                            Text("Évaluation partielle (\(Int((metrics.completionRatio * 100.0).rounded()))% complété) — score plafonné selon l'avancement réel.")
                                .font(.caption.weight(.semibold))
                                .foregroundStyle(.primary)
                        }
                        .padding(11)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .background(Color.orange.opacity(0.14), in: RoundedRectangle(cornerRadius: 12, style: .continuous))
                    }

                    // CEFR + NCLC Hero Badges
                    HStack(spacing: 12) {
                        scoreBadge(title: "CEFR", value: report.estimatedCEFR, color: .indigo)
                        if showNCLCBadge {
                            scoreBadge(title: "NCLC / CLB", value: report.estimatedNCLC, color: .purple)
                        }
                    }

                    // Objective Telemetry Strip
                    HStack(spacing: 8) {
                        metricPill(label: "Tours", value: "\(metrics.candidateTurns)")
                        metricPill(label: "Mots", value: "\(metrics.candidateWords)")
                        if let targetQ = metrics.targetQuestions {
                            metricPill(label: "Questions", value: "\(metrics.questionsAsked)/\(targetQ)")
                        } else if metrics.challengesAddressed > 0 {
                            metricPill(label: "Objections", value: "\(metrics.challengesAddressed)")
                        }
                        metricPill(label: "Complétion", value: "\(Int((metrics.completionRatio * 100.0).rounded()))%")
                    }

                    HStack(spacing: 6) {
                        Label(
                            outcome.source.isOnDeviceAI ? "Graded On-Device (AFM + IRCC Calibration)" : "Local Calibrated Estimate",
                            systemImage: outcome.source.isOnDeviceAI ? "sparkles" : "bolt.fill"
                        )
                        .font(.caption2.weight(.bold))
                        .foregroundStyle(outcome.source.isOnDeviceAI ? .purple : .orange)
                        Spacer()
                        Text(String(format: "%.0f ms", outcome.generationTimeMs))
                            .font(.caption2.monospacedDigit())
                            .foregroundStyle(.secondary)
                    }

                    Text(report.overallSummary)
                        .font(.subheadline)
                        .padding(12)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 12, style: .continuous))

                    // 4 Official Rubric Bars
                    VStack(alignment: .leading, spacing: 12) {
                        Text(rubricTitle)
                            .font(.headline)

                        criterionBar(label: "Réalisation de la tâche", score: report.taskCompletionScore, color: .blue)
                        criterionBar(label: "Aisance & Cohérence", score: report.fluencyCoherenceScore, color: .teal)
                        criterionBar(label: "Lexique & Registre", score: report.lexicalRangeScore, color: .orange)
                        criterionBar(label: "Grammaire & Syntaxe", score: report.grammarAccuracyScore, color: .purple)
                    }

                    VStack(alignment: .leading, spacing: 8) {
                        Label("Points forts", systemImage: "checkmark.circle.fill")
                            .font(.subheadline.weight(.bold))
                            .foregroundStyle(.green)
                        ForEach(report.strengths, id: \.self) { item in
                            Text("• \(item)")
                                .font(.footnote)
                        }
                    }

                    VStack(alignment: .leading, spacing: 8) {
                        Label("Axes d'amélioration", systemImage: "lightbulb.fill")
                            .font(.subheadline.weight(.bold))
                            .foregroundStyle(.orange)
                        ForEach(report.improvements, id: \.self) { item in
                            Text("• \(item)")
                                .font(.footnote)
                        }
                    }

                    if let actionTitle = primaryActionTitle, let onPracticeAnother {
                        Button {
                            onPracticeAnother()
                        } label: {
                            Label(actionTitle, systemImage: "sparkles")
                                .font(.headline)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 6)
                        }
                        .buttonStyle(.borderedProminent)
                    }
                }
                .padding(18)
            }
            .navigationTitle("Bilan Expression Orale")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Fermer", action: onDismiss)
                }
            }
        }
    }

    private func metricPill(label: String, value: String) -> some View {
        VStack(spacing: 2) {
            Text(value)
                .font(.caption.monospacedDigit().weight(.bold))
            Text(label)
                .font(.system(size: 10))
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 6)
        .background(Color.secondary.opacity(0.09), in: RoundedRectangle(cornerRadius: 10, style: .continuous))
    }

    private func scoreBadge(title: String, value: String, color: Color) -> some View {
        VStack(spacing: 4) {
            Text(title)
                .font(.caption.weight(.semibold))
                .foregroundStyle(.secondary)
            Text(value)
                .font(.title2.bold())
                .foregroundStyle(color)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 14)
        .background(color.opacity(0.12), in: RoundedRectangle(cornerRadius: 16, style: .continuous))
    }

    private func criterionBar(label: String, score: Int, color: Color) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack {
                Text(label)
                    .font(.caption.weight(.semibold))
                Spacer()
                Text("\(score)/10")
                    .font(.caption.monospacedDigit().weight(.bold))
                    .foregroundStyle(color)
            }
            ProgressView(value: Double(score), total: 10.0)
                .tint(color)
        }
    }
}
