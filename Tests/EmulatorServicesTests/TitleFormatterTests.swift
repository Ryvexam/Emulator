import XCTest
@testable import EmulatorServices

final class TitleFormatterTests: XCTestCase {
    func testStripsExtension() {
        XCTAssertEqual(TitleFormatter.title(fromFileName: "Tetris.gb"), "Tetris")
    }

    func testStripsRegionAndDumpTags() {
        XCTAssertEqual(
            TitleFormatter.title(fromFileName: "Super Mario Advance (USA) [!].gba"),
            "Super Mario Advance"
        )
    }

    func testReplacesUnderscores() {
        XCTAssertEqual(TitleFormatter.title(fromFileName: "Metroid_Fusion.gba"), "Metroid Fusion")
    }

    func testFallsBackToStemWhenEmptyAfterStripping() {
        XCTAssertEqual(TitleFormatter.title(fromFileName: "(USA).gba"), "(USA)")
    }
}
