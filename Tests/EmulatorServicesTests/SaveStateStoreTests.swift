import XCTest
@testable import EmulatorServices
import EmulatorDomain

final class SaveStateStoreTests: XCTestCase {
    private var temp: TempDirectory!

    override func setUpWithError() throws {
        temp = TempDirectory()
        try temp.paths.bootstrap()
    }
    override func tearDown() { temp = nil }

    func testRegisterAndListStates() throws {
        let store = try SaveStateStore(paths: temp.paths)
        let gameID = UUID()
        let payload = try temp.writeFile(named: "payload.bin", bytes: [0x01])

        let state = try store.register(payload: payload, for: gameID, slot: 0, note: "boss")
        XCTAssertEqual(state.slot, 0)
        XCTAssertEqual(state.note, "boss")

        let states = store.states(for: gameID)
        XCTAssertEqual(states.count, 1)
        XCTAssertTrue(FileManager.default.fileExists(atPath: store.url(for: state).path))
    }

    func testRegisterSameSlotReplaces() throws {
        let store = try SaveStateStore(paths: temp.paths)
        let gameID = UUID()
        let payload = try temp.writeFile(named: "p.bin", bytes: [0x01])

        _ = try store.register(payload: payload, for: gameID, slot: 1)
        _ = try store.register(payload: payload, for: gameID, slot: 1)
        XCTAssertEqual(store.states(for: gameID).count, 1)
    }

    func testDeleteRemovesPayload() throws {
        let store = try SaveStateStore(paths: temp.paths)
        let gameID = UUID()
        let payload = try temp.writeFile(named: "p.bin", bytes: [0x01])
        let state = try store.register(payload: payload, for: gameID, slot: 0)

        try store.delete(state)
        XCTAssertTrue(store.states(for: gameID).isEmpty)
        XCTAssertFalse(FileManager.default.fileExists(atPath: store.url(for: state).path))
    }

    func testPersistsAcrossInstances() throws {
        let gameID = UUID()
        let payload = try temp.writeFile(named: "p.bin", bytes: [0x01])
        let store = try SaveStateStore(paths: temp.paths)
        _ = try store.register(payload: payload, for: gameID, slot: 2)

        let reopened = try SaveStateStore(paths: temp.paths)
        XCTAssertEqual(reopened.states(for: gameID).count, 1)
    }
}
