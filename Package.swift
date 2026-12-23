// swift-tools-version: 6.2
import PackageDescription

let strict: [SwiftSetting] = [
    .enableUpcomingFeature("NonisolatedNonsendingByDefault"),
    .enableUpcomingFeature("InferIsolatedConformances"),
    .enableUpcomingFeature("ExistentialAny"),
    .enableUpcomingFeature("MemberImportVisibility"),
    .treatAllWarnings(as: .error),
]
let app = strict + [.defaultIsolation(MainActor.self)]

let package = Package(
    name: "Sinea",
    platforms: [.macOS(.v26)],
    products: [.executable(name: "Sinea", targets: ["Sinea"])],
    dependencies: [.package(url: "https://github.com/sparkle-project/Sparkle", exact: "2.11.1")],
    targets: [
        .target(name: "SineaCore", swiftSettings: strict),
        .target(name: "SineaSimulation", dependencies: ["SineaCore"], swiftSettings: strict),
        .target(name: "SineaFlow", dependencies: ["SineaCore"], swiftSettings: strict),
        .target(name: "SineaAssist", dependencies: ["SineaCore"], swiftSettings: strict),
        .executableTarget(
            name: "Sinea", dependencies: ["SineaCore", "SineaFlow", "SineaAssist", .product(name: "Sparkle", package: "Sparkle")],
            swiftSettings: app),
        .executableTarget(
            name: "SineaBench",
            dependencies: ["SineaCore", "SineaSimulation", "SineaFlow", "SineaAssist"],
            swiftSettings: strict
        ),
        .testTarget(name: "SineaCoreTests", dependencies: ["SineaCore", "SineaSimulation"], swiftSettings: strict),
        .testTarget(name: "SineaFlowTests", dependencies: ["SineaFlow", "SineaCore"], swiftSettings: strict),
        .testTarget(name: "SineaWidgetTests", dependencies: ["Sinea", "SineaCore"], swiftSettings: app),
    ]
)
