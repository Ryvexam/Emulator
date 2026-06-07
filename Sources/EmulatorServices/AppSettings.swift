import Foundation
import EmulatorDomain

/// User-configurable settings, persisted as JSON.
public struct AppSettings: Codable, Equatable, Sendable {
    /// Preferred core id per console (overrides registry default when set & valid).
    public var preferredCoreByConsole: [String: String]
    /// Launch games in fullscreen when the core supports it.
    public var launchFullscreen: Bool
    /// Copy imported ROMs into the managed library instead of referencing in place.
    public var copyROMsOnImport: Bool
    /// Grid thumbnail size in points.
    public var coverSize: Double
    /// Default library sort.
    public var defaultSort: LibrarySort
    /// Appearance preference.
    public var appearance: Appearance

    public enum Appearance: String, Codable, CaseIterable, Sendable {
        case system, light, dark

        public var displayName: String {
            switch self {
            case .system: return "System"
            case .light: return "Light"
            case .dark: return "Dark"
            }
        }
    }

    public init(
        preferredCoreByConsole: [String: String] = [:],
        launchFullscreen: Bool = true,
        copyROMsOnImport: Bool = true,
        coverSize: Double = 160,
        defaultSort: LibrarySort = .title,
        appearance: Appearance = .system
    ) {
        self.preferredCoreByConsole = preferredCoreByConsole
        self.launchFullscreen = launchFullscreen
        self.copyROMsOnImport = copyROMsOnImport
        self.coverSize = coverSize
        self.defaultSort = defaultSort
        self.appearance = appearance
    }

    public static let `default` = AppSettings()

    public func preferredCoreID(for console: Console) -> String? {
        preferredCoreByConsole[console.rawValue]
    }

    public mutating func setPreferredCore(_ coreID: String?, for console: Console) {
        if let coreID {
            preferredCoreByConsole[console.rawValue] = coreID
        } else {
            preferredCoreByConsole.removeValue(forKey: console.rawValue)
        }
    }
}

/// Loads and persists `AppSettings`.
public final class SettingsStore {
    private let store: JSONFileStore<AppSettings>
    public private(set) var settings: AppSettings

    public init(fileURL: URL, fileManager: FileManager = .default) throws {
        self.store = JSONFileStore(url: fileURL, fileManager: fileManager)
        self.settings = try store.load(default: .default)
    }

    public convenience init(paths: AppPaths) throws {
        try self.init(fileURL: paths.settingsFile)
    }

    /// Mutates settings via `transform` and persists the result.
    public func update(_ transform: (inout AppSettings) -> Void) throws {
        var copy = settings
        transform(&copy)
        settings = copy
        try store.save(copy)
    }
}
