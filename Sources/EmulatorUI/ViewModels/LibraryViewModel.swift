import Foundation
import SwiftUI
import EmulatorDomain
import EmulatorCores
import EmulatorServices

/// Drives the main library screen: holds the games snapshot, the active filter, and the
/// import / launch / mutation commands. All state changes happen on the main actor.
@MainActor
public final class LibraryViewModel: ObservableObject {
    @Published public private(set) var games: [Game] = []
    @Published public private(set) var counts: [Console: Int] = [:]
    @Published public var filter: LibraryFilter
    @Published public var selectedGameID: Game.ID?
    @Published public var isImporting = false
    @Published public var alert: AlertContent?

    private let services: AppServices

    public init(services: AppServices) {
        self.services = services
        self.filter = LibraryFilter(sort: services.settings.settings.defaultSort)
        reload()
    }

    // MARK: - Derived state

    /// Games after the current filter & sort — recomputed cheaply for fast search.
    public var visibleGames: [Game] {
        games.applying(filter)
    }

    public var selectedGame: Game? {
        guard let id = selectedGameID else { return nil }
        return games.first { $0.id == id }
    }

    public var isLibraryEmpty: Bool { games.isEmpty }

    public func count(for console: Console) -> Int {
        counts[console] ?? 0
    }

    // MARK: - Loading

    public func reload() {
        games = services.library.allGames
        counts = services.library.counts()
    }

    // MARK: - Filtering helpers

    public func selectConsole(_ console: Console?) {
        filter.console = console
    }

    // MARK: - Import

    /// Imports dropped or picked files on a background queue, then refreshes.
    public func importFiles(at urls: [URL]) {
        guard !urls.isEmpty else { return }
        isImporting = true
        let importer = services.importer
        let known = services.library.knownChecksums
        let copy = services.settings.settings.copyROMsOnImport

        Task.detached(priority: .userInitiated) {
            let result = importer.importFiles(at: urls, knownChecksums: known, copyIntoLibrary: copy)
            await self.finishImport(result)
        }
    }

    private func finishImport(_ result: ImportBatchResult) {
        defer { isImporting = false }
        do {
            try services.library.add(contentsOf: result.imported)
            reload()
        } catch {
            alert = .error(error)
            return
        }
        alert = .importSummary(result)
    }

    // MARK: - Mutations

    public func toggleFavorite(_ game: Game) {
        perform { try services.library.toggleFavorite(id: game.id) }
    }

    public func deleteGame(_ game: Game) {
        perform {
            try services.saveStates.deleteAll(for: game.id)
            if let cover = game.coverRelativePath {
                services.covers.removeCover(relativePath: cover)
            }
            try services.library.remove(id: game.id)
            if selectedGameID == game.id { selectedGameID = nil }
        }
    }

    public func setCover(from url: URL, for game: Game) {
        perform {
            let relativePath = try services.covers.importCover(from: url, for: game.id)
            var updated = game
            updated.coverRelativePath = relativePath
            try services.library.update(updated)
        }
    }

    // MARK: - Launch

    public func canLaunch(_ game: Game) -> Bool {
        services.launcher.canLaunch(game)
    }

    public func launch(_ game: Game) {
        do {
            try services.launcher.launch(game)
            reload()
        } catch {
            alert = .error(error)
        }
    }

    // MARK: - Cover access

    public func coverURL(for game: Game) -> URL? {
        game.coverRelativePath.map { services.covers.url(forRelativePath: $0) }
    }

    // MARK: - Private

    /// Runs a throwing mutation, reloading on success and surfacing errors as alerts.
    private func perform(_ work: () throws -> Void) {
        do {
            try work()
            reload()
        } catch {
            alert = .error(error)
        }
    }
}
