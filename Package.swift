// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "PonumikaCore",
    defaultLocalization: "en",
    // .macOS exists only so `swift test` can run natively on a macOS CI host.
    platforms: [.iOS("27.0"), .watchOS("27.0"), .macOS(.v15)],
    products: [
        .library(name: "PonumikaCore", targets: ["PonumikaCore"]),
        .library(name: "PonumikaExercises", targets: ["PonumikaExercises"]),
        .library(name: "PonumikaYoga", targets: ["PonumikaYoga"]),
        // Phone-only yoga photographs (about 21 MB). Never linked into the Watch.
        .library(name: "PonumikaYogaPhotos", targets: ["PonumikaYogaPhotos"])
    ],
    dependencies: [
        // Exercise data and training engine (GPL-3.0, same owner). Pinned to the
        // release that Cadence uses.
        .package(url: "https://github.com/johnarleyburns/free-exercise-db-plusplus.git", exact: "1.22.0"),
        // Yoga database (CC BY-SA 4.0) and 340 attributed photos as separate
        // products. Pinned to the v0.2.0 content by revision until that tag is pushed.
        .package(url: "https://github.com/johnarleyburns/free-yoga-db-plusplus.git",
                 revision: "4d5385c1eed77deca85e61632bdbfb2382e8274d")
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
            dependencies: [
                .product(name: "FreeYogaDBPlusPlusData", package: "free-yoga-db-plusplus")
            ],
            swiftSettings: [.swiftLanguageMode(.v6)]
        ),
        .target(
            name: "PonumikaYogaPhotos",
            dependencies: [
                .product(name: "FreeYogaDBPlusPlusMedia", package: "free-yoga-db-plusplus")
            ],
            swiftSettings: [.swiftLanguageMode(.v6)]
        ),
        .testTarget(
            name: "PonumikaYogaPhotosTests",
            dependencies: ["PonumikaYogaPhotos", "PonumikaYoga"],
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
