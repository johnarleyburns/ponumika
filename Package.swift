// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "PonumikaCore",
    defaultLocalization: "en",
    // .macOS exists only so `swift test` can run natively on a macOS CI host.
    platforms: [.iOS("27.0"), .watchOS(.v11), .macOS(.v15)],
    products: [
        .library(name: "PonumikaCore", targets: ["PonumikaCore"]),
        .library(name: "PonumikaExercises", targets: ["PonumikaExercises"]),
        .library(name: "PonumikaYoga", targets: ["PonumikaYoga"])
    ],
    dependencies: [
        // Exercise data and training engine (GPL-3.0, same owner). Pinned to the
        // release that Cadence uses.
        .package(url: "https://github.com/johnarleyburns/free-exercise-db-plusplus.git", exact: "1.22.0")
    ],
    targets: [
        .target(
            name: "PonumikaCore",
            swiftSettings: [.swiftLanguageMode(.v6)]
        ),
        .target(
            name: "PonumikaExercises",
            dependencies: [
                .product(name: "FreeExerciseDBPlusPlus", package: "free-exercise-db-plusplus")
            ],
            swiftSettings: [.swiftLanguageMode(.v6)]
        ),
        .target(
            name: "PonumikaYoga",
            resources: [.process("Resources")],
            swiftSettings: [.swiftLanguageMode(.v6)]
        ),
        .testTarget(
            name: "PonumikaYogaTests",
            dependencies: ["PonumikaYoga"],
            swiftSettings: [.swiftLanguageMode(.v6)]
        ),
        .testTarget(
            name: "PonumikaExercisesTests",
            dependencies: ["PonumikaExercises"],
            swiftSettings: [.swiftLanguageMode(.v6)]
        ),
        .testTarget(
            name: "PonumikaCoreTests",
            dependencies: ["PonumikaCore"],
            swiftSettings: [.swiftLanguageMode(.v6)]
        )
    ]
)
