// swift-tools-version: 6.2
// Verba — iOS 26 Native Local-AI Dynamic Immersion App (EFIGS)

import PackageDescription

let package = Package(
    name: "Verba",
    defaultLocalization: "en",
    platforms: [
        .iOS(.v26)
    ],
    products: [
        .library(name: "VerbaCore", targets: ["VerbaCore"]),
        .library(name: "VerbaCurriculum", targets: ["VerbaCurriculum"]),
        .library(name: "VerbaSpeech", targets: ["VerbaSpeech"]),
        .library(name: "VerbaAI", targets: ["VerbaAI"]),
        .library(name: "VerbaUI", targets: ["VerbaUI"]),
    ],
    dependencies: [
        // Local SQLite / WAL database for shared EFIGS scene graph, lexicons, inflections, and FSRS state.
        .package(url: "https://github.com/groue/GRDB.swift.git", from: "7.0.0")
    ],
    targets: [
        // Pure Swift 6 domain models, multi-dimensional FSRS v4/v5 scheduler, and thermal/memory guard.
        .target(
            name: "VerbaCore",
            dependencies: [],
            swiftSettings: [
                .swiftLanguageMode(.v6)
            ]
        ),

        // Scene graph schema, GRDB SQLite repository, and deterministic neuro-symbolic linguistic verifier.
        .target(
            name: "VerbaCurriculum",
            dependencies: [
                "VerbaCore",
                .product(name: "GRDB", package: "GRDB.swift")
            ],
            swiftSettings: [
                .swiftLanguageMode(.v6)
            ]
        ),

        // Dual-feed SpeechAnalyzer + Core ML EFIGS CTC phoneme scorer + Accelerate/vDSP + Local CPU TTS.
        .target(
            name: "VerbaSpeech",
            dependencies: [
                "VerbaCore"
            ],
            swiftSettings: [
                .swiftLanguageMode(.v6)
            ]
        ),

        // iOS 26 FoundationModels (@Generable, Tool calling, 4K context compactor) + Apple Vision camera pipeline.
        .target(
            name: "VerbaAI",
            dependencies: [
                "VerbaCore",
                "VerbaCurriculum"
            ],
            swiftSettings: [
                .swiftLanguageMode(.v6)
            ]
        ),

        // SwiftUI views: 2x2 Minimal-Pair Immersion Grid, Phoneme Studio, and Visual Milestone Roleplay.
        .target(
            name: "VerbaUI",
            dependencies: [
                "VerbaCore",
                "VerbaCurriculum",
                "VerbaSpeech",
                "VerbaAI"
            ],
            swiftSettings: [
                .swiftLanguageMode(.v6)
            ]
        ),

        // Unit tests for pure FSRS math, EFIGS linguistic verification, and AFM pronunciation criteria.
        .testTarget(
            name: "VerbaCoreTests",
            dependencies: [
                "VerbaCore",
                "VerbaCurriculum",
                "VerbaSpeech",
                "VerbaAI",
                "VerbaUI"
            ],
            swiftSettings: [
                .swiftLanguageMode(.v6)
            ]
        )
    ]
)
