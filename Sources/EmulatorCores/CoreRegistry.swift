import Foundation
import EmulatorDomain

/// Catalogue of the emulator cores the launcher integrates, and resolution of the
/// preferred core for a given console.
public struct CoreRegistry: Sendable {
    public private(set) var descriptors: [EmulatorCoreDescriptor]

    public init(descriptors: [EmulatorCoreDescriptor] = CoreRegistry.bundledDescriptors) {
        self.descriptors = descriptors
    }

    /// All cores capable of running `console`, in registry order (preferred first).
    public func cores(for console: Console) -> [EmulatorCoreDescriptor] {
        descriptors.filter { $0.supports(console) }
    }

    public func descriptor(id: String) -> EmulatorCoreDescriptor? {
        descriptors.first { $0.id == id }
    }

    /// Resolves the core to use for `console`, honoring a user preference when valid.
    ///
    /// - Parameter preferredID: A user-selected core id (e.g. from settings).
    /// - Returns: The preferred core if it exists and supports the console, else the
    ///   first registered core for that console, else `nil`.
    public func resolvedCore(for console: Console, preferredID: String?) -> EmulatorCoreDescriptor? {
        if let preferredID, let match = descriptor(id: preferredID), match.supports(console) {
            return match
        }
        return cores(for: console).first
    }
}

public extension CoreRegistry {
    /// The default cores shipped with the launcher. Bundle identifiers match the public
    /// macOS builds of each emulator.
    static let bundledDescriptors: [EmulatorCoreDescriptor] = [
        EmulatorCoreDescriptor(
            id: "sameboy",
            name: "SameBoy",
            supportedConsoles: [.gameBoy, .gameBoyColor],
            integration: .externalApplication(
                bundleIdentifier: "com.github.liji32.sameboy",
                applicationName: "SameBoy"
            ),
            homepage: URL(string: "https://sameboy.github.io")
        ),
        EmulatorCoreDescriptor(
            id: "mgba",
            name: "mGBA",
            supportedConsoles: [.gameBoy, .gameBoyColor, .gameBoyAdvance],
            integration: .externalApplication(
                bundleIdentifier: "com.endrift.mGBA",
                applicationName: "mGBA"
            ),
            homepage: URL(string: "https://mgba.io")
        ),
        EmulatorCoreDescriptor(
            id: "melonds",
            name: "melonDS",
            supportedConsoles: [.nintendoDS],
            integration: .externalApplication(
                bundleIdentifier: "net.kuribo64.melonDS",
                applicationName: "melonDS"
            ),
            homepage: URL(string: "https://melonds.kuribo64.net")
        ),
        EmulatorCoreDescriptor(
            id: "lime3ds",
            name: "Lime3DS",
            supportedConsoles: [.nintendo3DS],
            integration: .externalApplication(
                bundleIdentifier: "io.github.lime3ds.Lime3DS",
                applicationName: "Lime3DS"
            ),
            homepage: URL(string: "https://lime3ds.github.io")
        ),
        EmulatorCoreDescriptor(
            id: "dolphin",
            name: "Dolphin",
            supportedConsoles: [.gameCube],
            integration: .externalApplication(
                bundleIdentifier: "org.dolphin-emu.dolphin",
                applicationName: "Dolphin"
            ),
            homepage: URL(string: "https://dolphin-emu.org")
        )
    ]
}
