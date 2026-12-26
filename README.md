# Verba — Local-AI Dynamic Immersion Language Learning App

A Rosetta Stone–style **Dynamic Immersion** language learning app powered entirely by on-device AI on **iOS 26 (`FoundationModels` + `SpeechAnalyzer`)**, targeting **iPhone 15 Pro Max** (A17 Pro, 8 GB RAM) as the baseline hardware floor.

**Target Languages (v1 — EFIGS):** **E**nglish · **F**rench · **I**talian · **G**erman · **S**panish (`5 × 4 = 20` bidirectional pairs)

## Repository Layout

| Path | Description |
| :--- | :--- |
| [`docs/verba_design_spec.md`](docs/verba_design_spec.md) | Full product, pedagogy, and iOS 26 on-device systems architecture spec (RAM/thermal budget, dual-feed audio pipeline, `FoundationModels` guardrails, modular assets). |
| [`docs/verba_curriculum_db_blueprint.md`](docs/verba_curriculum_db_blueprint.md) | Database ER schema, deterministic EFIGS morphological verifier rules, Unit 1–4 CEFR A1–A2 curriculum map, and 72-phoneme + 20-pair L1→L2 confusion matrix. |
| [`prototype/verba_prototype.html`](prototype/verba_prototype.html) | Standalone interactive iPhone UI prototype (2×2 Minimal-Pair Grid, Local TruAccent Phoneme Studio, Apple Vision Camera Immersion, and Milestone Roleplay across FR/IT/ES/EN/DE). |
| [`verba-ios/`](verba-ios/) | Modular Swift 6 / SwiftUI iOS 26 Swift Package scaffold (`VerbaCore`, `VerbaCurriculum`, `VerbaSpeech`, `VerbaAI`, `VerbaUI`, and `VerbaCoreTests`). |
| [`verba-curriculum/`](verba-curriculum/) | Verified SQLite/GRDB schema (`schema.sql`), EFIGS sample seed data (`seed_efigs_sample.sql`), core parameterized queries (`queries.sql`), and pre-built `verba_sample.db`. |

## Quick Start

- **Try the UI Prototype:** Open `prototype/verba_prototype.html` in any modern browser.
- **Inspect / Open the iOS 26 Scaffold:** See [`verba-ios/README.md`](verba-ios/README.md) for Xcode 26/27 setup, `Info.plist` permissions, `BackgroundAssets` notes, and iPhone 15 Pro Max profiling checklist.
- **Explore the Database:** Open `verba-curriculum/verba_sample.db` with `sqlite3` or any SQLite viewer, or run `verba-curriculum/queries.sql` against it.

## License

This project is licensed under the **MIT Non-Commercial License (MIT-NC)** — see [`LICENSE`](LICENSE) for details.