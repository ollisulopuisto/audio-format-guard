// swift-tools-version: 5.9
import PackageDescription

// The bare executable in a release has no bundle to hold a framework, so build-app.sh
// builds that one without Sparkle (AFG_STANDALONE=1). The app always has it.
let standalone = Context.environment["AFG_STANDALONE"] == "1"

let package = Package(
    name: "AudioFormatGuard",
    platforms: [.macOS(.v13)],
    products: [.executable(name: "AudioFormatGuard", targets: ["AudioFormatGuard"])],
    dependencies: standalone ? [] : [
        .package(url: "https://github.com/sparkle-project/Sparkle", exact: "2.11.0")
    ],
    targets: [
        .executableTarget(
            name: "AudioFormatGuard",
            dependencies: standalone ? [] : [.product(name: "Sparkle", package: "Sparkle")],
            swiftSettings: standalone ? [] : [.define("AFG_SPARKLE")],
            linkerSettings: standalone ? [] : [
                .unsafeFlags(["-Xlinker", "-rpath", "-Xlinker", "@executable_path/../Frameworks"])
            ]
        ),
        .testTarget(
            name: "AudioFormatGuardTests",
            dependencies: ["AudioFormatGuard"]
        )
    ]
)
