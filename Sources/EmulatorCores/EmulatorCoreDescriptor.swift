import Foundation
import EmulatorDomain

/// How a core is integrated with the launcher.
public enum CoreIntegration: Codable, Hashable, Sendable {
    /// The core runs as a separate installed macOS application, launched with the ROM.
    /// `bundleIdentifier` is used to locate the app; `applicationName` is a fallback /
    /// display name.
    case externalApplication(bundleIdentifier: String, applicationName: String)
    /// The core is statically linked into the launcher (future work). The associated
    /// value is the symbol/module name of the bridge.
    case embedded(moduleName: String)
}

/// Static description of an emulator core the launcher knows how to drive.
public struct EmulatorCoreDescriptor: Identifiable, Codable, Hashable, Sendable {
    public let id: String
    public let name: String
    public let supportedConsoles: [Console]
    public let integration: CoreIntegration
    public let homepage: URL?

    public init(
        id: String,
        name: String,
        supportedConsoles: [Console],
        integration: CoreIntegration,
        homepage: URL? = nil
    ) {
        self.id = id
        self.name = name
        self.supportedConsoles = supportedConsoles
        self.integration = integration
        self.homepage = homepage
    }

    public func supports(_ console: Console) -> Bool {
        supportedConsoles.contains(console)
    }
}
