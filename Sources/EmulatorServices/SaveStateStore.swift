import Foundation
import EmulatorDomain

/// Tracks save states and exposes their on-disk locations.
///
/// The launcher owns a save-states directory and a JSON index. Save-state *payloads* are
/// produced by the emulator core; this store catalogs them, enforces slot semantics and
/// handles deletion.
public final class SaveStateStore {
    private let index: JSONFileStore<[SaveState]>
    private let directory: URL
    private let fileManager: FileManager
    private var states: [SaveState]

    public init(indexURL: URL, directory: URL, fileManager: FileManager = .default) throws {
        self.index = JSONFileStore(url: indexURL, fileManager: fileManager)
        self.directory = directory
        self.fileManager = fileManager
        self.states = try index.load(default: [])
    }

    public convenience init(paths: AppPaths) throws {
        try self.init(indexURL: paths.saveStatesIndexFile, directory: paths.saveStatesDirectory)
    }

    /// All states for a game, most recent first.
    public func states(for gameID: UUID) -> [SaveState] {
        states
            .filter { $0.gameID == gameID }
            .sorted { $0.createdAt > $1.createdAt }
    }

    /// Absolute URL where a state's payload lives.
    public func url(for state: SaveState) -> URL {
        directory.appendingPathComponent(state.fileRelativePath)
    }

    /// Registers a payload that already exists on disk (copied in by the caller) as a
    /// state for `gameID` in `slot`, replacing any existing state in that slot.
    @discardableResult
    public func register(payload sourceURL: URL, for gameID: UUID, slot: Int, note: String? = nil) throws -> SaveState {
        guard fileManager.fileExists(atPath: sourceURL.path) else {
            throw EmulatorError.fileNotFound(path: sourceURL.path)
        }
        try fileManager.createDirectory(at: directory, withIntermediateDirectories: true)

        let relativePath = "\(gameID.uuidString)-slot\(slot).state"
        let destination = directory.appendingPathComponent(relativePath)
        if fileManager.fileExists(atPath: destination.path) {
            try fileManager.removeItem(at: destination)
        }
        do {
            try fileManager.copyItem(at: sourceURL, to: destination)
        } catch {
            throw EmulatorError.persistenceFailed(reason: "save state copy: \(error.localizedDescription)")
        }

        states.removeAll { $0.gameID == gameID && $0.slot == slot }
        let state = SaveState(gameID: gameID, slot: slot, fileRelativePath: relativePath, note: note)
        states.append(state)
        try persist()
        return state
    }

    /// Deletes a state and its payload.
    public func delete(_ state: SaveState) throws {
        try? fileManager.removeItem(at: url(for: state))
        if let thumb = state.thumbnailRelativePath {
            try? fileManager.removeItem(at: directory.appendingPathComponent(thumb))
        }
        states.removeAll { $0.id == state.id }
        try persist()
    }

    /// Removes every state for a game (used when deleting the game).
    public func deleteAll(for gameID: UUID) throws {
        for state in states(for: gameID) {
            try? fileManager.removeItem(at: url(for: state))
        }
        states.removeAll { $0.gameID == gameID }
        try persist()
    }

    private func persist() throws {
        try index.save(states)
    }
}
