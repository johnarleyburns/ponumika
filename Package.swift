// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "PonumikaCore",
    defaultLocalization: "en",
    // .macOS exists only so `swift test` can run natively on a macOS CI host.
    platforms: [.iOS(.v18), .watchOS(.v11), .macOS(.v15)],
    products: [
        .library(name: "PonumikaCore", targets: ["PonumikaCore"])
    ],
    targets: [
        .target(
            name: "PonumikaCore",
            swiftSettings: [.swiftLanguageMode(.v6)]
        ),
        .testTarget(
            name: "PonumikaCoreTests",
            dependencies: ["PonumikaCore"],
            swiftSettings: [.swiftLanguageMode(.v6)]
        )
    ]
)
