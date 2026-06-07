// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "EmulatorLauncher",
    platforms: [
        .macOS(.v14)
    ],
    products: [
        .executable(name: "EmulatorLauncher", targets: ["EmulatorLauncherApp"]),
        .library(name: "EmulatorDomain", targets: ["EmulatorDomain"]),
        .library(name: "EmulatorCores", targets: ["EmulatorCores"]),
        .library(name: "EmulatorServices", targets: ["EmulatorServices"]),
        .library(name: "EmulatorUI", targets: ["EmulatorUI"])
    ],
    targets: [
        // MARK: Domain
        .target(
            name: "EmulatorDomain"
        ),
        // MARK: Cores
        .target(
            name: "EmulatorCores",
            dependencies: ["EmulatorDomain"]
        ),
        // MARK: Services
        .target(
            name: "EmulatorServices",
            dependencies: ["EmulatorDomain", "EmulatorCores"]
        ),
        // MARK: UI
        .target(
            name: "EmulatorUI",
            dependencies: ["EmulatorDomain", "EmulatorCores", "EmulatorServices"]
        ),
        // MARK: App
        .executableTarget(
            name: "EmulatorLauncherApp",
            dependencies: ["EmulatorUI", "EmulatorServices", "EmulatorCores", "EmulatorDomain"]
        ),
        // MARK: Tests
        .testTarget(
            name: "EmulatorDomainTests",
            dependencies: ["EmulatorDomain"]
        ),
        .testTarget(
            name: "EmulatorCoresTests",
            dependencies: ["EmulatorCores", "EmulatorDomain"]
        ),
        .testTarget(
            name: "EmulatorServicesTests",
            dependencies: ["EmulatorServices", "EmulatorDomain", "EmulatorCores"]
        )
    ]
)
