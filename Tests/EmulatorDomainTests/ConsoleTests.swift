import XCTest
@testable import EmulatorDomain

final class ConsoleTests: XCTestCase {
    func testEveryConsoleHasExtensions() {
        for console in Console.allCases {
            XCTAssertFalse(console.fileExtensions.isEmpty, "\(console) has no extensions")
        }
    }

    func testExtensionsAreLowercaseAndDotless() {
        for ext in Console.allCases.flatMap(\.fileExtensions) {
            XCTAssertEqual(ext, ext.lowercased())
            XCTAssertFalse(ext.hasPrefix("."))
        }
    }

    func testRawValuesAreStableForPersistence() {
        XCTAssertEqual(Console.gameBoyAdvance.rawValue, "gameBoyAdvance")
        XCTAssertEqual(Console(rawValue: "gameCube"), .gameCube)
    }

    func testFamilyGrouping() {
        XCTAssertEqual(Console.gameBoy.family, .gameBoy)
        XCTAssertEqual(Console.gameBoyAdvance.family, .gameBoy)
        XCTAssertEqual(Console.nintendoDS.family, .nintendoDS)
        XCTAssertEqual(Console.gameCube.family, .gameCube)
    }
}
