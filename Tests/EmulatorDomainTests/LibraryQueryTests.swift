import XCTest
@testable import EmulatorDomain

final class LibraryQueryTests: XCTestCase {
    private func game(_ title: String, console: Console = .gameBoyAdvance, favorite: Bool = false, plays: Int = 0) -> Game {
        Game(
            title: title,
            console: console,
            romPath: "/tmp/\(title).gba",
            fileName: "\(title).gba",
            fileSizeBytes: 1,
            isFavorite: favorite,
            metadata: nil
        ).with(playCount: plays)
    }

    func testSearchIsCaseInsensitiveSubstring() {
        let games = [game("Metroid Fusion"), game("Mario Kart")]
        let result = games.applying(LibraryFilter(searchText: "mario"))
        XCTAssertEqual(result.map(\.title), ["Mario Kart"])
    }

    func testConsoleFilter() {
        let games = [game("A", console: .gameBoy), game("B", console: .nintendoDS)]
        let result = games.applying(LibraryFilter(console: .nintendoDS))
        XCTAssertEqual(result.map(\.title), ["B"])
    }

    func testFavoritesOnly() {
        let games = [game("A", favorite: true), game("B")]
        let result = games.applying(LibraryFilter(favoritesOnly: true))
        XCTAssertEqual(result.map(\.title), ["A"])
    }

    func testSortByTitleAscendingAndDescending() {
        let games = [game("Charlie"), game("alpha"), game("Bravo")]
        let asc = games.applying(LibraryFilter(sort: .title, ascending: true))
        XCTAssertEqual(asc.map(\.title), ["alpha", "Bravo", "Charlie"])
        let desc = games.applying(LibraryFilter(sort: .title, ascending: false))
        XCTAssertEqual(desc.map(\.title), ["Charlie", "Bravo", "alpha"])
    }

    func testSortByPlayCount() {
        let games = [game("A", plays: 1), game("B", plays: 9), game("C", plays: 4)]
        let result = games.applying(LibraryFilter(sort: .playCount, ascending: false))
        XCTAssertEqual(result.map(\.title), ["B", "C", "A"])
    }
}

private extension Game {
    func with(playCount: Int) -> Game {
        var copy = self
        copy.playCount = playCount
        return copy
    }
}
