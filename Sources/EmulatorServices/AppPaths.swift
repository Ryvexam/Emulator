import Foundation
import EmulatorDomain

/// Computes and creates the on-disk directory layout used by the launcher.
///
/// The `baseDirectory` is injectable so tests can run against a temporary location and
/// the app can run against `~/Library/Application Support/EmulatorLauncher`. File access
/// goes through `FileManager.default` (thread-safe), which keeps this value `Sendable`.
public struct AppPaths: Sendable {
    public let baseDirectory: URL

    public init(baseDirectory: URL) {
        self.baseDirectory = baseDirectory
    }

    /// Production layout rooted at the user's Application Support directory.
    public static func standard() throws -> AppPaths {
        let support = try FileManager.default.url(
            for: .applicationSupportDirectory,
            in: .userDomainMask,
            appropriateFor: nil,
            create: true
        )
        let base = support.appendingPathComponent("EmulatorLauncher", isDirectory: true)
        return AppPaths(baseDirectory: base)
    }

    public var libraryFile: URL { baseDirectory.appendingPathComponent("library.json") }
    public var settingsFile: URL { baseDirectory.appendingPathComponent("settings.json") }
    public var inputProfilesFile: URL { baseDirectory.appendingPathComponent("input-profiles.json") }
    public var saveStatesIndexFile: URL { baseDirectory.appendingPathComponent("save-states.json") }

    public var romsDirectory: URL { baseDirectory.appendingPathComponent("ROMs", isDirectory: true) }
    public var coversDirectory: URL { baseDirectory.appendingPathComponent("Covers", isDirectory: true) }
    public var saveStatesDirectory: URL { baseDirectory.appendingPathComponent("SaveStates", isDirectory: true) }
    public var batterySavesDirectory: URL { baseDirectory.appendingPathComponent("Saves", isDirectory: true) }

    /// The per-console ROM subdirectory.
    public func romsDirectory(for console: Console) -> URL {
        romsDirectory.appendingPathComponent(console.rawValue, isDirectory: true)
    }

    /// Creates every directory required by the launcher, idempotently.
    public func bootstrap() throws {
        let directories = [
            baseDirectory, romsDirectory, coversDirectory,
            saveStatesDirectory, batterySavesDirectory
        ] + Console.allCases.map(romsDirectory(for:))

        for directory in directories {
            try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        }
    }
}
