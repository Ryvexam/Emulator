import Foundation
import EmulatorDomain

/// A request to launch a game with a specific core.
public struct LaunchRequest: Sendable, Equatable {
    public let romURL: URL
    public let console: Console
    public let descriptor: EmulatorCoreDescriptor
    public var fullscreen: Bool

    public init(romURL: URL, console: Console, descriptor: EmulatorCoreDescriptor, fullscreen: Bool = false) {
        self.romURL = romURL
        self.console = console
        self.descriptor = descriptor
        self.fullscreen = fullscreen
    }
}

/// Abstraction over "running a game". Implementations either spawn an external emulator
/// application or, in future, drive an embedded core. Protocol-based so the UI layer and
/// tests can substitute a mock.
public protocol EmulatorLaunching: Sendable {
    /// Launches `request`. Throws `EmulatorError` on failure (e.g. core not installed).
    func launch(_ request: LaunchRequest) throws
    /// Whether the core backing `descriptor` is currently available to launch.
    func isAvailable(_ descriptor: EmulatorCoreDescriptor) -> Bool
}
