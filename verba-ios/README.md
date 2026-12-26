# Verba (iOS 26) — Local-AI Dynamic Immersion App

**Languages (v1):** English · French · Italian · German · Spanish (`5 × 4 = 20` bidirectional pairs)  
**Platform Floor:** iOS 26.0+ · **iPhone 15 Pro Max** (A17 Pro, 8 GB RAM, Apple Intelligence enabled)  
**AI & Speech Stack:** Apple `FoundationModels` (`SystemLanguageModel.default`) + `SpeechAnalyzer` (`SpeechTranscriber` + `AssetInventory`) + Core ML EFIGS-Pruned 72-Phoneme CTC + `Accelerate`/`vDSP` + Local CPU Neural TTS (`Supertonic 3` / `Piper VITS`) + Apple `Vision` (`YOLOv11n`)

---

## Module Architecture

| Target | Responsibility | Key Apple / Local APIs |
| :--- | :--- | :--- |
| **`VerbaCore`** | EFIGS language/dialect models, multi-dimensional FSRS v4/v5 scheduler (`.lexical`, `.morphosyntax`, `.phoneme`), thermal & memory guard | Pure Swift 6, `ProcessInfo`, `os_proc_available_memory()` |
| **`VerbaCurriculum`** | Shared scene graph, minimal-pair grids, EFIGS lexicon & inflection tables, deterministic neuro-symbolic `i+1` verifier | `GRDB` SQLite (WAL mode) |
| **`VerbaSpeech`** | Single-tap dual-feed audio capture, OS-managed speech transcription, EFIGS 72-phoneme CTC forced alignment & GOP scoring, geminate/stress DSP, local TTS router | `SpeechAnalyzer`, `SpeechTranscriber`, `AssetInventory`, `AVAudioEngine` (`.measurement`), `CoreML`, `Accelerate`/`vDSP`, `AVSpeechSynthesizer` |
| **`VerbaAI`** | `@Generable` drill & roleplay schemas, low-token `FoundationModels.Tool` bridge, 4,096-token rolling Context Window Compactor, Camera Immersion pipeline | `FoundationModels`, `Vision`, `CoreML`, `CoreImage` |
| **`VerbaUI`** | SwiftUI 2×2 Minimal-Pair Immersion Grid (progressive hint ladder + German gender micro-cues), Phoneme & Stress Studio, Visual Milestone Roleplay | `SwiftUI`, `Observation` (`@Observable`) |
| **`VerbaCoreTests`** | Swift Testing unit tests for FSRS scheduling math and deterministic linguistic verification | `Testing` |

---

## Xcode 26 / 27 Setup Guide

### 1. Open or Integrate the Package
1. Install **Xcode 26** (or Xcode 27) with the **iOS 26 SDK** on macOS (Apple Silicon).
2. Create an iOS App project (`VerbaApp`) targeting **iOS 26.0** with Swift 6 strict concurrency enabled, then add this local Swift Package (`File → Add Package Dependencies… → Add Local…` → select `verba-ios/`).
3. Link `VerbaUI` (and transitively `VerbaCore`, `VerbaCurriculum`, `VerbaSpeech`, `VerbaAI`) to the `VerbaApp` target.
4. For unit tests (`VerbaCoreTests`), run `⌘U` against an iOS 26 Simulator or connected physical iPhone 15 Pro Max.

> **Physical Device Note:** `FoundationModels` (`SystemLanguageModel.default`) and `SpeechAnalyzer` OS speech assets require a physical Apple Intelligence–capable iPhone (iPhone 15 Pro / 15 Pro Max or newer) signed into an iCloud account with Apple Intelligence enabled in Settings. On Simulator, `TutorEngine` automatically exercises its deterministic SQLite fallback path.

### 2. Required `Info.plist` Permissions
Add the following privacy usage descriptions to the host iOS app target's `Info.plist`:

```xml
<key>NSMicrophoneUsageDescription</key>
<string>Verba listens to your pronunciation offline to score EFIGS phonemes, geminate consonants, vowel length, and conversational roleplay turns.</string>

<key>NSSpeechRecognitionUsageDescription</key>
<string>Verba uses on-device Apple SpeechAnalyzer models to stream live transcripts during pronunciation practice and visual roleplay without sending audio to the cloud.</string>

<key>NSCameraUsageDescription</key>
<string>Verba uses the camera with on-device Apple Vision to identify real-world objects around you and build instant minimal-pair immersion drills.</string>
```

Also enable **Audio, AirPlay, and Picture in Picture** only if background audio playback is desired; otherwise standard foreground `AVAudioSession` (`.playAndRecord`, `.measurement`) requires no background audio mode.

### 3. `BackgroundAssets` & Modular Asset Delivery Notes
Verba keeps the initial App Store binary compact (**~65 MB**) and delivers heavy assets asynchronously so the user's first language installs in **~450 MB** and runs 100% offline:

1. **App Store Binary (~65 MB):** SwiftUI app, `GRDB`, `FSRSEngine`, `Accelerate`/`vDSP` DSP kernels, `SileroVADv5.mlmodelc` (~2 MB), and `YOLOv11n.mlmodelc` (~6 MB).
2. **Shared EFIGS Core Pack (~260 MB) via `BackgroundAssets`:**
   - Add a **Background Assets Extension** target (`VerbaAssetDownloader`) conforming to `BADownloaderExtension`.
   - Configure `Info.plist` keys:
     - `BAInitialDownloadRestrictions` → `BADownloadAllowance` (`314572800` bytes / 300 MB) and `BADownloadDomainAllowList` pointing to your static CDN.
     - `BAManifestURL` pointing to the signed pack manifest containing:
       - ~4,000 curated minimal-pair AVIF scene images (`~150 MB`)
       - `EFIGSPhonemeCTC.mlmodelc` (int8 ANE-quantized Wav2Vec2-XLSR pruned to 72 EFIGS IPA tokens, `~105 MB`).
3. **Per-Language Pack (~120–180 MB / language) via On-Demand Download:**
   - CEFR A1–B2 SQLite kernel (`verba_<lang>.sqlite`), conjugation/declension tables, dialect IPA/liaison rules, ~150 cultural AVIF scenes, and local CPU neural TTS weights (`Supertonic 3` shared ~99M pack or per-language `Piper VITS` voices).
4. **Apple OS-Managed Assets (0 MB inside app bundle):**
   - Speech assets per dialect (`fr-FR`, `fr-CA`, `it-IT`, `es-ES`, `es-MX`, `de-DE`, `de-AT`, `en-US`, `en-GB`) are checked and downloaded via `AssetInventory.assetInstallationRequest(supporting:)` in `SpeechEvaluationSession.ensureLocaleAsset(_:)`.
   - `FoundationModels` weights are managed automatically by iOS 26 when Apple Intelligence is active.

---

## iPhone 15 Pro Max Profiling Checklist

Before shipping a TestFlight build, verify every item on a physical **iPhone 15 Pro Max** (A17 Pro, 8 GB RAM, iOS 26+):

- [ ] **Resident Memory Ceiling (≤ 1.1 GB Peak):** Run Instruments → *Allocations* & *VM Tracker* with Immersion Grid + `SpeechAnalyzer` + `EFIGSPhonemeCTC` + Local TTS + Camera `YOLOv11n` active simultaneously. Confirm app dirty footprint stays **≤ 1.1 GB** without requiring `com.apple.developer.kernel.increased-memory-limit`.
- [ ] **Thermal Stability (30-Minute Session):** Run a continuous 30-minute mixed drill/speaking/roleplay loop. Confirm `ProcessInfo.processInfo.thermalState` remains `.nominal` or `.fair`, and verify `ThermalAndMemoryGuard` gracefully downgrades CPU TTS → `AVSpeechSynthesizer` Enhanced if `.serious` is simulated via Xcode Device Conditions.
- [ ] **Audio Measurement Fidelity:** Confirm `AVAudioSession` stays in `.measurement` mode during recording so iOS AGC/noise-suppression does not attenuate French nasals (`/ɑ̃, ɛ̃, ɔ̃/`), German `/ç/–/x/`, or English `/θ/–/ð/`.
- [ ] **Zero Dropped Opening Consonants:** Verify `analyzer.prepareToAnalyze(in: format)` completes *before* the UI recording indicator illuminates, and confirm fresh single-use `SpeechAnalyzer` + `SpeechTranscriber` instances are created per utterance.
- [ ] **4,096-Token Context Window Compaction:** Run a 15-turn Milestone Roleplay and verify `ContextWindowCompactor` compacts at **68% of `contextSize`** into a ≤ 60-token summary + last 3 turns, and gracefully recovers from synthetic `GenerationError.exceededContextWindowSize` and `.guardrailViolation`.
- [ ] **Camera Latency (< 80 ms):** Measure `CameraImmersionPipeline.analyzeFrame(_:)` end-to-end (`VNClassifyImageRequest` + `VNRecognizeTextRequest` + `YOLOv11n` + spatial relation extraction) on A17 Pro ANE; verify total vision extraction stays under 80 ms.
- [ ] **100% Airplane-Mode Offline Guarantee:** Enable Airplane Mode (Wi-Fi + Cellular off) after installing one EFIGS language pack + Apple Speech asset; verify 2×2 Immersion Grids, Phoneme Studio CTC scoring, Camera Immersion, and Milestone Roleplay all complete with zero network errors.
