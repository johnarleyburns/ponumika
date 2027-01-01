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
        // Phone-only exercise photographs (about 30 MB). Never linked into the Watch.
        .library(name: "PonumikaExercisePhotos", targets: ["PonumikaExercisePhotos"]),
        // Phone-only yoga photographs (about 21 MB). Never linked into the Watch.
        .library(name: "PonumikaYogaPhotos", targets: ["PonumikaYogaPhotos"])
    ],
    dependencies: [
        // Exercise data, training engine and (v1.23.0+) attributed exercise photos
        // as a separate product (public domain data; each photo has its own credit).
        .package(url: "https://github.com/johnarleyburns/free-exercise-db-plusplus.git", from: "1.23.0"),
        // Yoga database (CC BY-SA 4.0) and 340 attributed photos as separate products.
        .package(url: "https://github.com/johnarleyburns/free-yoga-db-plusplus.git", from: "0.2.0")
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
            name: "PonumikaExercisePhotos",
            dependencies: [
                .product(name: "FreeExerciseDBPlusPlusImages", package: "free-exercise-db-plusplus")
            ],
            swiftSettings: [.swiftLanguageMode(.v6)]
        ),
        .testTarget(
            name: "PonumikaExercisePhotosTests",
            dependencies: ["PonumikaExercisePhotos", "PonumikaExercises"],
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
