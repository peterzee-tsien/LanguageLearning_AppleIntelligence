# Verba — iOS 26 Native Local-AI Dynamic Immersion App

**Languages (v1):** **E**nglish · **F**rench · **I**talian · **G**erman · **S**panish (`5 × 4 = 20` bidirectional pairs)  
**AI Core:** Apple **iOS 26 `FoundationModels`** + **`SpeechAnalyzer`** + compact **Core ML EFIGS Phoneme CTC** + **Local CPU TTS**  
**Minimum Hardware Floor:** **iPhone 15 Pro Max** (A17 Pro, 8 GB RAM, iOS 26+)

> [!IMPORTANT]
> **Architectural Breakthrough:** Committing v1 to **EFIGS + iOS 26 `FoundationModels` + `SpeechAnalyzer`** eliminates the need to ship multi-gigabyte LLM/Whisper weights inside the app. Because Apple manages both the ~3B ANE language model and the EFIGS speech models at the OS level, Verba's own app RAM stays **≤ 1.1 GB** (zero jetsam risk, cool sustained thermals over 30-minute study sessions), and a user's first language installs in **~450 MB** instead of ~3.5 GB.

---

## 1. System Architecture (Apple-Native Stack)

```mermaid
flowchart TB
    subgraph UI["SwiftUI Layer"]
        Grid["2x2 Minimal-Pair Immersion Grid"]
        Studio["Phoneme & Stress Studio"]
        Roleplay["Visual Milestone Roleplay"]
        Camera["Live Camera Immersion (Apple Vision)"]
    end

    subgraph Audio["Single-Tap Dual-Feed Audio Engine (AVAudioEngine, .measurement)"]
        Mic["16 kHz / Best Format PCM Tap"]
        SA["iOS 26 SpeechAnalyzer<br/>(SpeechTranscriber + AssetInventory)"]
        CTC["Core ML EFIGS-Pruned CTC<br/>(~72 IPA Phonemes, int8 ANE)"]
        DSP["Accelerate / vDSP<br/>(Geminate Duration & Stress)"]
    end

    subgraph Brain["Neuro-Symbolic Pedagogy Engine (Swift Actors)"]
        FM["iOS 26 FoundationModels<br/>(SystemLanguageModel.default + @Generable)"]
        Tools["FoundationModels.Tool Bridge<br/>(SceneGraphTool, LexiconTool, FSRSTool)"]
        Verifier["Deterministic Morphology &<br/>i+1 Lexicon Verifier"]
        Compactor["4K Context Window Compactor"]
        DB["GRDB SQLite Kernel<br/>(Shared EFIGS Scene Graph + Conjugations + FSRS)"]
    end

    subgraph Voice["Local Speech Synthesis"]
        TTS["Supertonic 3 / Per-Lang Piper VITS (CPU)<br/>+ AVSpeechSynthesizer Fallback"]
    end

    UI --> Brain
    UI --> Audio
    Mic --> SA & CTC & DSP
    SA & CTC & DSP --> Brain
    FM <--> Tools
    Tools <--> DB
    FM --> Verifier --> UI
    Compactor --> FM
    Brain --> TTS --> UI
```

---

## 2. Resource & Memory Budget (iPhone 15 Pro Max)

Because `FoundationModels` and `SpeechAnalyzer` execute in OS-managed daemons on the Neural Engine, Verba does **not** need `increased-memory-limit` just to stay alive, and never has to perform heavy Metal buffer swaps.

| Subsystem | Engine / Asset | Compute Target | App Disk | App Resident RAM |
| :--- | :--- | :--- | :--- | :--- |
| **Tutor, Drill & Roleplay LLM** | iOS 26 `FoundationModels` (`SystemLanguageModel.default`, ~3B) | OS-managed ANE | **0 MB** | **0 MB** (OS daemon) |
| **Live Speech Recognition** | iOS 26 `SpeechAnalyzer` (`SpeechTranscriber`) | OS-managed ANE | **0 MB** (managed via `AssetInventory`) | **0 MB** (OS daemon) |
| **EFIGS Phoneme Scorer** | EFIGS-Pruned `Wav2Vec2-XLSR` CTC (~72 IPA phonemes, int8) | Core ML (ANE) | ~105 MB | ~180 MB |
| **Duration & Stress DSP** | `Accelerate` / `vDSP` + Silero VAD v5 | CPU / ANE | ~2 MB | ~20 MB |
| **Neural TTS (Multi-Speaker)** | **Supertonic 3** (~99M, all 5 EFIGS) or **Piper VITS** (3 voices/lang) | CPU (`ONNX Runtime` / Core ML) | ~100–140 MB | ~160 MB |
| **Camera Object/Scene Grounding** | Apple `Vision` (`VNClassifyImageRequest`, `VNRecognizeTextRequest`, `VNDetectRectanglesRequest`) + `FoundationModels` | OS-managed ANE | **0 MB** | ~90 MB (camera active) |
| **Shared EFIGS Scene Bank** | ~4,000 curated minimal-pair AVIF photos + SQLite scene graph | Local NVMe + `GRDB` | ~150 MB | ~120 MB (image cache) |
| **Per-Language Kernel** | CEFR A1–B2 lexicon, conjugation/declension tables, IPA/liaison rules, ~150 cultural photos | Local `GRDB` SQLite | ~60–90 MB / lang | ~40 MB |
| **SwiftUI + Audio Buffers** | UI, `AVAudioEngine`, FSRS state | CPU / GPU | ~65 MB binary | ~300 MB |
| **TOTAL ACTIVE PEAK** | **Everything active simultaneously** | **ANE-first, cool thermals** | **~480 MB (1 lang)** | **~0.9–1.1 GB** |

> [!TIP]
> **Zero Mode-Swap Latency:** Unlike a 4B MLX architecture that must evict the LLM before loading ASR or camera vision, this Apple-native stack fits **every single active subsystem comfortably under 1.1 GB** at the same time—making transitions between listening, speaking, camera scanning, and roleplay instantaneous.

---

## 3. Core iOS 26 Implementation Blueprints

### 3.1 `FoundationModels` Guided Generation & Tool Calling

Apple's ~3B on-device model has two defining constraints that shape how Verba uses it:
1. **Strict ~4,096-token context window** (read dynamically at runtime via `model.contextSize` on iOS 26.4+ / iOS 27). Instructions, tool schemas, `@Generable` type definitions, prompt, and output all count toward this limit.
2. **Small-model linguistic discipline:** Never ask the 3B model to invent arbitrary conjugations or translate from scratch. Bind it tightly to our verified SQLite EFIGS lexicon using **`@Generable`**, **`@Guide`**, and **`Tool`**.

```swift
import FoundationModels

// 1. Strongly-typed output for on-the-fly Rosetta-style contrast repair drills
@Generable(description: "A 2-card minimal-pair repair drill targeting one grammar mistake.")
struct ContrastRepairDrill {
    @Guide(description: "Target language sentence matching sceneA, using only allowed vocabulary.")
    let sentenceA: String

    @Guide(description: "ID of the first scene returned by SceneGraphTool.")
    let sceneAId: String

    @Guide(description: "Contrasting target language sentence differing by exactly one grammar feature.")
    let sentenceB: String

    @Guide(description: "ID of the second contrasting scene returned by SceneGraphTool.")
    let sceneBId: String

    @Guide(description: "One short, friendly coaching hint in the target language (max 14 words).")
    let microHint: String
}

// 2. Strongly-typed Milestone Roleplay turn (i+1 bounded)
@Generable(description: "One conversational turn by an in-character tutor in a visual scenario.")
struct MilestoneReply {
    @Guide(description: "Natural reply in the target language, 1-2 short sentences, using known words + at most 1 new word.")
    let spokenReply: String

    @Guide(description: "If the learner made a clear grammar error, provide the gently corrected phrase; otherwise nil.")
    let recastCorrection: String?

    @Guide(description: "Next scene frame ID from the scenario deck to visually advance the story.")
    let nextSceneId: String

    @Guide(description: "Whether the learner completed the scenario objective.")
    let objectiveMet: Bool
}

// 3. Tool bridging FoundationModels directly to GRDB SQLite Scene Graph
struct SceneGraphTool: Tool {
    let name = "fetchMinimalPairScenes"
    let description = "Finds curated visual scene IDs contrasting one grammar feature (gender, number, case_motion, verb_tense)."

    @Generable
    struct Arguments {
        @Guide(description: "Grammar contrast axis: gender, number, case_motion, tense, or preposition.")
        let contrastAxis: String
        @Guide(description: "Core concept keyword in English, e.g., 'eat', 'park', 'apple'.")
        let concept: String
    }

    let database: SceneGraphRepository

    func call(arguments: Arguments) async throws -> String {
        let pairs = try await database.findMinimalPairs(
            axis: arguments.contrastAxis,
            concept: arguments.concept,
            limit: 4
        )
        return pairs.compactJSON // Keep tool payloads tiny (<180 tokens) to preserve 4K budget
    }
}
```

#### Managing the 4,096-Token Context Window & Availability

```mermaid
flowchart LR
    Start["Request AI Turn"] --> Check{"SystemLanguageModel.default<br/>.availability == .available<br/>&& supportsLocale(target)?"}
    Check -- "No / .modelNotReady" --> Fallback["Deterministic SQLite<br/>Template Drill / Scripted Branch"]
    Check -- "Yes" --> Budget{"Estimated Session Tokens<br/>> 68% of contextSize?"}
    Budget -- "Yes" --> Compact["Summarize Prior Turns<br/>(<= 60 tokens) + Keep Last 3 Turns<br/>in Fresh LanguageModelSession"]
    Budget -- "No" --> Run["session.respond(to:generating:)"]
    Compact --> Run
    Run --> Verify{"Deterministic Morphology<br/>& i+1 Lexicon Check"}
    Verify -- "Pass" --> Emit["Render Card + Speak TTS"]
    Verify -- "Fail (1 retry max)" --> Fallback
```

- **Latency Masking (`prewarm`):** Call `session.prewarm()` while TTS finishes playing the prompt audio so the Neural Engine has KV prefixes hot before the learner finishes speaking.
- **Guardrail & Error Resilience:** Catch `GenerationError.exceededContextWindowSize` (triggers instant compaction), `.guardrailViolation`, and `.unsupportedLanguageOrLocale`, falling back cleanly to curated SQLite drill templates so a lesson *never* crashes or stalls.

---

### 3.2 Dual-Feed `SpeechAnalyzer` + Core ML TruAccent Pipeline

Because `SpeechAnalyzer` instances are **single-use** after `finalizeAndFinishThroughEndOfInput()` and cannot expose raw phoneme posteriors, Verba splits live microphone audio into two parallel consumers from a single `AVAudioEngine` tap:

1. **Stream 1 — iOS 26 `SpeechAnalyzer` (`SpeechTranscriber`):**
   - Managed assets checked/installed once per selected EFIGS dialect (`fr-FR`, `fr-CA`, `it-IT`, `de-DE`, `es-ES`, `es-MX`, `en-US`, `en-GB`) via `AssetInventory.assetInstallationRequest(supporting:)`.
   - Configured with `SpeechTranscriber(locale: locale, preset: .progressiveTranscription)` (or custom options enabling volatile partial results + audio time ranges).
   - Call `try await analyzer.prepareToAnalyze(in: audioFormat)` **before** turning on the speak indicator so the opening consonant is never dropped.
   - Provides instant live word-highlighting while the learner speaks and semantic transcript text for Milestone Roleplay.
2. **Stream 2 — EFIGS-Pruned Acoustic Phoneme Scorer (Core ML ANE + `vDSP`):**
   - Receives raw 16 kHz PCM from the **exact same `AVAudioEngine` tap** (configured with `AVAudioSession` `.measurement` mode so iOS voice-processing filters do not attenuate French nasals, German `/ç/–/x/`, or English `/θ/–/ð/`).
   - On VAD end-of-utterance, runs CTC forced alignment against the target sentence's canonical IPA (including French liaison & German final-obstruent devoicing rules) and computes:
     - **Per-phoneme GOP score** (detecting exact L1→L2 substitutions, e.g., `/u/` instead of French `/y/`),
     - **Consonant/vowel duration ratios** (critical for Italian geminates *pala* vs. *palla* and German vowel length *Staat* vs. *Stadt*),
     - **Syllable energy/pitch stress envelope** (critical for English & Spanish lexical stress).

```swift
// Conceptual Dual-Feed Audio Coordinator (iOS 26 Speech + Core ML TruAccent)
actor SpeechEvaluationSession {
    private let audioEngine = AVAudioEngine()
    private let phonemeScorer: EFIGSPhonemeScorer // Core ML int8 ANE + vDSP

    func ensureLocaleAsset(_ locale: Locale) async throws {
        let transcriber = SpeechTranscriber(locale: locale, preset: .offlineTranscription)
        if let request = try await AssetInventory.assetInstallationRequest(supporting: [transcriber]) {
            try await request.downloadAndInstall()
        }
    }

    func evaluateUtterance(
        targetSentence: VerifiedSentence,
        locale: Locale,
        onVolatileText: @escaping @Sendable (AttributedString) -> Void
    ) async throws -> PronunciationEvaluation {
        // Fresh single-use transcriber + analyzer per utterance (iOS 26 requirement)
        let transcriber = SpeechTranscriber(locale: locale, preset: .progressiveTranscription)
        let analyzer = SpeechAnalyzer(modules: [transcriber])
        let format = await SpeechAnalyzer.bestAvailableAudioFormat(compatibleWith: [transcriber])!
        try await analyzer.prepareToAnalyze(in: format) // Pre-warm before mic opens

        let (inputStream, continuation) = AsyncStream.makeStream(of: AnalyzerInput.self)
        var rawPCM16k: [Float] = []

        let transcriptTask = Task { () -> AttributedString in
            var finalText = AttributedString()
            for try await result in transcriber.results {
                if result.isFinal { finalText.append(result.text) }
                else { onVolatileText(result.text) }
            }
            return finalText
        }

        try await analyzer.start(inputSequence: inputStream)
        // Install single AVAudioEngine tap -> feed both AnalyzerInput & rawPCM16k buffer
        // On Silero VAD end-of-speech -> remove tap, continuation.finish(),
        // try await analyzer.finalizeAndFinishThroughEndOfInput()

        async let transcript = transcriptTask.value
        async let acousticReport = phonemeScorer.score(
            pcm16k: rawPCM16k,
            canonicalIPA: targetSentence.ipaTokens,
            language: targetSentence.language
        )
        return try await PronunciationEvaluation(transcript: transcript, acoustics: acousticReport)
    }
}
```

---

## 4. EFIGS Pedagogy & Acoustic Coverage

### Targeted EFIGS Pronunciation Detectors

| Language | Key Contrasts Graded by Local TruAccent | Primary Signal |
| :--- | :--- | :--- |
| **French** (`fr-FR`, `fr-CA`) | Nasal vowels (`/ɑ̃, ɛ̃, ɔ̃/`), `/y/` vs. `/u/` (*tu/tout*), uvular `/ʁ/`, mandatory **liaison** (*les amis*) | Context-aware G2P liaison + phoneme GOP |
| **Italian** (`it-IT`) | **Geminate double consonants** (*pala* vs. *palla*), pure vowels, `/ʎ/` (*gli*), `/ɲ/` (*gn*), trilled `/r/` | CTC consonant-to-vowel duration ratio + GOP |
| **Spanish** (`es-ES`, `es-MX`) | Tap `/ɾ/` vs. trill `/r/` (*pero/perro*), crisp 5 vowels, `ñ` (`/ɲ/`), `j` (`/x/`), dialectal *distinción/seseo* | Dialect IPA profile + trill modulation + GOP |
| **German** (`de-DE`, `de-AT`) | `ü/ö` front rounded vowels, *ich* `/ç/` vs. *ach* `/x/`, **vowel length** (*Staat/Stadt*), **final devoicing** (*Rad* → `/t/`) | Vowel duration ratio + fricative GOP |
| **English** (`en-US`, `en-GB`) | Interdentals `/θ, ð/`, tense/lax vowels (*sheep/ship*), retroflex `/ɹ/`, **lexical stress & schwa reduction** | `vDSP` syllable stress contour + vowel GOP |

### Zero-Translation Camera Immersion (Using Apple `Vision` + `FoundationModels`)

Instead of loading a 1.6 GB VLM just for Camera Mode, v1 achieves real-world Rosetta immersion at **~90 MB RAM**:
1. User snaps a photo of their desk, kitchen, or street (`AVFoundation`).
2. Apple `Vision` (`VNClassifyImageRequest` + `VNRecognizeTextRequest` + Core ML lightweight `YOLOv11n` ~6 MB for bounding-box spatial relations like *left of / on top of / next to* + dominant color extraction) produces a crisp semantic JSON scene description in **< 80 ms**.
3. `FoundationModels` maps the detected scene tags to verified target-language sentences via `LexiconTool`, and `SceneGraphTool` pulls 3 contrasting photos from the curated bank to build an instant 2×2 drill featuring the user's real photo.

---

## 5. Modular Asset Strategy & Offline Guarantees

| Package | Size | Delivery Mechanism |
| :--- | :--- | :--- |
| **App Store Binary** (SwiftUI, GRDB, FSRS, DSP, Silero VAD, YOLOv11n) | ~65 MB | Initial download |
| **Shared EFIGS Core Pack** (4,000 minimal-pair AVIF scenes + EFIGS 72-phoneme CTC Core ML model) | ~260 MB | `BackgroundAssets` on first launch |
| **Per-Language Pack** (CEFR A1–B2 SQLite lexicon, conjugations/declensions, dialect IPA rules, Piper/Supertonic TTS voices, ~150 local cultural scenes) | ~120–180 MB / lang | On-demand Wi-Fi / cellular download |
| **Apple Speech Assets** (`fr`, `it`, `es`, `en`, `de`) | OS-managed | Downloaded automatically via `AssetInventory` |
| **Apple Foundation Model** | OS-managed | Already present when Apple Intelligence is enabled |

- **100% Airplane-Mode Capable:** Once a language pack and `AssetInventory` speech asset are downloaded, every feature—2×2 grids, TruAccent phoneme scoring, Camera Immersion, and Milestone Roleplays—runs completely offline with **\$0 cloud inference cost**.
- **Optional Future Upgrade Path:** If B2/C1 power users later want deeper free-form debates beyond `FoundationModels`'s 4K context window, an optional downloadable `MLX Swift` pack (`Qwen3.5-4B`) can plug straight behind the same `TutorEngine` Swift protocol without changing any UI or pedagogy code.

---

## 6. MVP Build Sequence (12 Weeks — Accelerated by Apple-Native Stack)

Dropping custom MLX/VLM weight orchestration from v1 shaves ~4 weeks off the build timeline:

1. **Weeks 1–4 — Core Immersion Engine & EFIGS Kernel**
   - Build SwiftUI 2×2 minimal-pair grid, `GRDB` shared scene-graph schema, FSRS scheduler (lemma + grammar + phoneme nodes), and verified A1–A2 lexicons/conjugation tables for FR, IT, ES, EN, DE.
2. **Weeks 5–8 — Dual-Feed `SpeechAnalyzer` + EFIGS TruAccent & TTS**
   - Implement `SpeechEvaluationSession` (`AVAudioEngine` `.measurement` tap → `SpeechAnalyzer` + Core ML 72-phoneme CTC + `vDSP` duration/stress scoring) and integrate `Supertonic 3` / `Piper` multi-speaker TTS.
3. **Weeks 9–12 — `FoundationModels` Tutor, Roleplay & Camera Immersion**
   - Wire `@Generable` structs (`ContrastRepairDrill`, `MilestoneReply`), `SceneGraphTool`, 4K context compactor, deterministic morphology verifier, and Apple `Vision` + `YOLOv11n` Camera Immersion.
   - Profile sustained thermals, `AssetInventory` flows, and offline airplane-mode reliability on a physical **iPhone 15 Pro Max**.
