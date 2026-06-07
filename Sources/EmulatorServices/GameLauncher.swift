import Foundation
import EmulatorDomain
import EmulatorCores

/// Coordinates launching a game: resolves the core from settings + registry, builds a
/// `LaunchRequest`, runs it, and records play statistics.
public final class GameLauncher {
    private let registry: CoreRegistry
    private let launching: EmulatorLaunching
    private let settings: SettingsStore
    private let library: LibraryStore

    public init(
        registry: CoreRegistry,
        launching: EmulatorLaunching,
        settings: SettingsStore,
        library: LibraryStore
    ) {
        self.registry = registry
        self.launching = launching
        self.settings = settings
        self.library = library
    }

    /// The core that would be used to launch `game`, if any is registered.
    public func resolvedCore(for game: Game) -> EmulatorCoreDescriptor? {
        registry.resolvedCore(
            for: game.console,
            preferredID: settings.settings.preferredCoreID(for: game.console)
        )
    }

    /// Whether `game` can be launched right now (a supporting core is installed).
    public func canLaunch(_ game: Game) -> Bool {
        guard let descriptor = resolvedCore(for: game) else { return false }
        return launching.isAvailable(descriptor)
    }

    /// Whether the backing application for `descriptor` is installed (used by Settings).
    public func isAvailable(_ descriptor: EmulatorCoreDescriptor) -> Bool {
        launching.isAvailable(descriptor)
    }

    /// Launches `game`, recording the play on success.
    ///
    /// - Throws: `EmulatorError` describing why the launch could not proceed.
    public func launch(_ game: Game) throws {
        guard let descriptor = resolvedCore(for: game) else {
            throw EmulatorError.coreNotInstalled(coreName: game.console.displayName)
        }

        let request = LaunchRequest(
            romURL: game.romURL,
            console: game.console,
            descriptor: descriptor,
            fullscreen: settings.settings.launchFullscreen
        )

        try launching.launch(request)
        try library.recordPlay(id: game.id)
    }
}
