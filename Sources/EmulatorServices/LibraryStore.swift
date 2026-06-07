import Foundation
import EmulatorDomain

/// Persistent store of the user's game library.
///
/// This is plain, observable-free logic (no Combine/SwiftUI dependency) so it can be unit
/// tested on any platform. The UI layer wraps it in a `@MainActor` view model.
public final class LibraryStore {
    private let store: JSONFileStore<[Game]>
    private var games: [Game]

    public init(fileURL: URL, fileManager: FileManager = .default) throws {
        self.store = JSONFileStore(url: fileURL, fileManager: fileManager)
        self.games = try store.load(default: [])
    }

    /// Convenience initializer using the app's standard layout.
    public convenience init(paths: AppPaths) throws {
        try self.init(fileURL: paths.libraryFile)
    }

    /// A snapshot of every game, in insertion order.
    public var allGames: [Game] { games }

    /// Checksums currently present, used by the importer to skip duplicates.
    public var knownChecksums: Set<String> {
        Set(games.compactMap(\.checksum))
    }

    public func game(id: UUID) -> Game? {
        games.first { $0.id == id }
    }

    /// Adds a game, rejecting checksum duplicates.
    @discardableResult
    public func add(_ game: Game) throws -> Game {
        if let checksum = game.checksum, knownChecksums.contains(checksum) {
            throw EmulatorError.duplicateGame(title: game.title)
        }
        games.append(game)
        try persist()
        return game
    }

    /// Adds many games already known to be unique (e.g. from a batch import).
    public func add(contentsOf newGames: [Game]) throws {
        guard !newGames.isEmpty else { return }
        games.append(contentsOf: newGames)
        try persist()
    }

    /// Replaces an existing game with the same id. No-op if it isn't present.
    public func update(_ game: Game) throws {
        guard let index = games.firstIndex(where: { $0.id == game.id }) else { return }
        games[index] = game
        try persist()
    }

    /// Removes a game from the index. Does not delete the ROM file on disk.
    public func remove(id: UUID) throws {
        games.removeAll { $0.id == id }
        try persist()
    }

    /// Toggles the favorite flag and returns the updated game.
    @discardableResult
    public func toggleFavorite(id: UUID) throws -> Game? {
        guard let index = games.firstIndex(where: { $0.id == id }) else { return nil }
        games[index].isFavorite.toggle()
        try persist()
        return games[index]
    }

    /// Records that a game was launched.
    public func recordPlay(id: UUID, at date: Date = Date()) throws {
        guard let index = games.firstIndex(where: { $0.id == id }) else { return }
        games[index] = games[index].markingPlayed(at: date)
        try persist()
    }

    /// Per-console counts for the sidebar badges.
    public func counts() -> [Console: Int] {
        games.reduce(into: [:]) { partial, game in
            partial[game.console, default: 0] += 1
        }
    }

    private func persist() throws {
        try store.save(games)
    }
}
