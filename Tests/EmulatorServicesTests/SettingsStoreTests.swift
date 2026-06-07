import XCTest
@testable import EmulatorServices
import EmulatorDomain

final class SettingsStoreTests: XCTestCase {
    private var temp: TempDirectory!

    override func setUp() { temp = TempDirectory() }
    override func tearDown() { temp = nil }

    func testDefaultsWhenNoFile() throws {
        let store = try SettingsStore(paths: temp.paths)
        XCTAssertEqual(store.settings, .default)
    }

    func testUpdatePersists() throws {
        let store = try SettingsStore(paths: temp.paths)
        try store.update { $0.launchFullscreen = false }
        XCTAssertFalse(store.settings.launchFullscreen)

        let reopened = try SettingsStore(paths: temp.paths)
        XCTAssertFalse(reopened.settings.launchFullscreen)
    }

    func testPreferredCorePerConsole() {
        var settings = AppSettings()
        settings.setPreferredCore("mgba", for: .gameBoyAdvance)
        XCTAssertEqual(settings.preferredCoreID(for: .gameBoyAdvance), "mgba")
        settings.setPreferredCore(nil, for: .gameBoyAdvance)
        XCTAssertNil(settings.preferredCoreID(for: .gameBoyAdvance))
    }
}
