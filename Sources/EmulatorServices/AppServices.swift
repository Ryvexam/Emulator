import Foundation
import EmulatorDomain
import EmulatorCores

/// Composition root: builds and wires every service the app needs from a single set of
/// paths and a launcher. Constructed once at startup and injected into the UI layer.
public final class AppServices {
    public let paths: AppPaths
    public let registry: CoreRegistry
    public let detector: ConsoleDetector
    public let importer: ROMImporter
    public let library: LibraryStore
    public let covers: CoverStore
    public let saveStates: SaveStateStore
    public let settings: SettingsStore
    public let inputProfiles: InputProfileStore
    public let launcher: GameLauncher

    public init(paths: AppPaths, launching: EmulatorLaunching, registry: CoreRegistry = CoreRegistry()) throws {
        try paths.bootstrap()
        self.paths = paths
        self.registry = registry
        self.detector = ConsoleDetector()
        self.importer = ROMImporter(paths: paths, detector: detector)
        self.library = try LibraryStore(paths: paths)
        self.covers = CoverStore(paths: paths)
        self.saveStates = try SaveStateStore(paths: paths)
        self.settings = try SettingsStore(paths: paths)
        self.inputProfiles = try InputProfileStore(paths: paths)
        self.launcher = GameLauncher(
            registry: registry,
            launching: launching,
            settings: settings,
            library: library
        )
    }

    /// Availability of each registered core's backing application, for Settings UI.
    public func coreAvailability() -> [(descriptor: EmulatorCoreDescriptor, isAvailable: Bool)] {
        registry.descriptors.map { ($0, launcher.isAvailable($0)) }
    }
}
