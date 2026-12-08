// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "Tessera",
    platforms: [
        .macOS(.v14)
    ],
    products: [
        .executable(name: "Tessera", targets: ["Tessera"])
    ],
    targets: [
        .executableTarget(
            name: "Tessera",
            path: "Sources/Tessera",
            swiftSettings: [
                .unsafeFlags(["-parse-as-library"])
            ]
        )
    ]
)
