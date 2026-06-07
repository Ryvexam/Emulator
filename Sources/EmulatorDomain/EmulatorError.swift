import Foundation

/// All recoverable errors surfaced by the launcher, with user-facing descriptions.
public enum EmulatorError: LocalizedError, Equatable, Sendable {
    case unsupportedFileType(extension: String)
    case fileNotFound(path: String)
    case fileReadFailed(path: String, underlying: String)
    case duplicateGame(title: String)
    case importFailed(reason: String)
    case persistenceFailed(reason: String)
    case coreNotInstalled(coreName: String)
    case launchFailed(reason: String)
    case saveStateNotFound(slot: Int)
    case invalidConfiguration(reason: String)

    public var errorDescription: String? {
        switch self {
        case .unsupportedFileType(let ext):
            return "“.\(ext)” files aren’t supported by any installed console."
        case .fileNotFound(let path):
            return "The file could not be found at \(path)."
        case .fileReadFailed(let path, let underlying):
            return "Couldn’t read \(path): \(underlying)"
        case .duplicateGame(let title):
            return "“\(title)” is already in your library."
        case .importFailed(let reason):
            return "Import failed: \(reason)"
        case .persistenceFailed(let reason):
            return "Couldn’t save your library: \(reason)"
        case .coreNotInstalled(let coreName):
            return "\(coreName) isn’t installed. Install it, then set its location in Settings."
        case .launchFailed(let reason):
            return "Couldn’t launch the game: \(reason)"
        case .saveStateNotFound(let slot):
            return "No save state exists in slot \(slot)."
        case .invalidConfiguration(let reason):
            return "Invalid configuration: \(reason)"
        }
    }
}
