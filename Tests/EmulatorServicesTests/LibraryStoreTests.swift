import XCTest
@testable import EmulatorServices
import EmulatorDomain

final class LibraryStoreTests: XCTestCase {
    private var temp: TempDirectory!

    override func setUp() { temp = TempDirectory() }
    override func tearDown() { temp = nil }

    private func makeGame(title: String = "Test", checksum: String? = "abc") -> Game {
        Game(title: title, console: .gameBoy, romPath: "/tmp/x.gb", fileName: "x.gb", fileSizeBytes: 1, checksum: checksum)
    }

    func testAddAndPersistAcrossInstances() throws {
        let store = try LibraryStore(paths: temp.paths)
        try store.add(makeGame())
        XCTAssertEqual(store.allGames.count, 1)

        let reopened = try LibraryStore(paths: temp.paths)
        XCTAssertEqual(reopened.allGames.count, 1)
        XCTAssertEqual(reopened.allGames.first?.title, "Test")
    }

    func testDuplicateChecksumRejected() throws {
        let store = try LibraryStore(paths: temp.paths)
        try store.add(makeGame(checksum: "same"))
        XCTAssertThrowsError(try store.add(makeGame(title: "Other", checksum: "same"))) { error in
            XCTAssertEqual(error as? EmulatorError, .duplicateGame(title: "Other"))
        }
    }

    func testToggleFavorite() throws {
        let store = try LibraryStore(paths: temp.paths)
        let game = try store.add(makeGame())
        let updated = try store.toggleFavorite(id: game.id)
        XCTAssertEqual(updated?.isFavorite, true)
    }

    func testRecordPlayIncrementsCount() throws {
        let store = try LibraryStore(paths: temp.paths)
        let game = try store.add(makeGame())
        try store.recordPlay(id: game.id)
        try store.recordPlay(id: game.id)
        XCTAssertEqual(store.game(id: game.id)?.playCount, 2)
        XCTAssertNotNil(store.game(id: game.id)?.lastPlayed)
    }

    func testRemove() throws {
        let store = try LibraryStore(paths: temp.paths)
        let game = try store.add(makeGame())
        try store.remove(id: game.id)
        XCTAssertTrue(store.allGames.isEmpty)
    }

    func testCountsByConsole() throws {
        let store = try LibraryStore(paths: temp.paths)
        try store.add(Game(title: "A", console: .gameBoy, romPath: "/a", fileName: "a.gb", fileSizeBytes: 1, checksum: "1"))
        try store.add(Game(title: "B", console: .gameBoy, romPath: "/b", fileName: "b.gb", fileSizeBytes: 1, checksum: "2"))
        try store.add(Game(title: "C", console: .gameCube, romPath: "/c", fileName: "c.iso", fileSizeBytes: 1, checksum: "3"))
        let counts = store.counts()
        XCTAssertEqual(counts[.gameBoy], 2)
        XCTAssertEqual(counts[.gameCube], 1)
    }
}
