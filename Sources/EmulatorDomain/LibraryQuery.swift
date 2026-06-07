import Foundation

/// Ordering options for the library grid.
public enum LibrarySort: String, CaseIterable, Codable, Identifiable, Sendable {
    case title
    case dateAdded
    case lastPlayed
    case playCount

    public var id: String { rawValue }

    public var displayName: String {
        switch self {
        case .title: return "Title"
        case .dateAdded: return "Date Added"
        case .lastPlayed: return "Last Played"
        case .playCount: return "Most Played"
        }
    }
}

/// A filter over the library, combining a console scope, a text query and a favorites flag.
public struct LibraryFilter: Equatable, Sendable {
    public var console: Console?
    public var searchText: String
    public var favoritesOnly: Bool
    public var sort: LibrarySort
    public var ascending: Bool

    public init(
        console: Console? = nil,
        searchText: String = "",
        favoritesOnly: Bool = false,
        sort: LibrarySort = .title,
        ascending: Bool = true
    ) {
        self.console = console
        self.searchText = searchText
        self.favoritesOnly = favoritesOnly
        self.sort = sort
        self.ascending = ascending
    }
}

public extension Array where Element == Game {
    /// Applies a filter and sort to a games array. Pure and allocation-light so it can
    /// run on every keystroke for fast search.
    func applying(_ filter: LibraryFilter) -> [Game] {
        let query = filter.searchText
            .trimmingCharacters(in: .whitespacesAndNewlines)
            .lowercased()

        let filtered = self.filter { game in
            if let console = filter.console, game.console != console { return false }
            if filter.favoritesOnly && !game.isFavorite { return false }
            if !query.isEmpty && !game.title.lowercased().contains(query) { return false }
            return true
        }

        let sorted = filtered.sorted { lhs, rhs in
            Self.precedes(lhs, rhs, by: filter.sort)
        }
        return filter.ascending ? sorted : Array(sorted.reversed())
    }

    private static func precedes(_ lhs: Game, _ rhs: Game, by sort: LibrarySort) -> Bool {
        switch sort {
        case .title:
            return lhs.title.localizedCaseInsensitiveCompare(rhs.title) == .orderedAscending
        case .dateAdded:
            return lhs.dateAdded < rhs.dateAdded
        case .lastPlayed:
            return (lhs.lastPlayed ?? .distantPast) < (rhs.lastPlayed ?? .distantPast)
        case .playCount:
            return lhs.playCount < rhs.playCount
        }
    }
}
