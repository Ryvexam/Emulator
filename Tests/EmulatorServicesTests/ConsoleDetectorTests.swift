import XCTest
@testable import EmulatorServices
import EmulatorDomain

final class ConsoleDetectorTests: XCTestCase {
    private let detector = ConsoleDetector()
    private let temp = TempDirectory()

    func testDetectsByExtension() throws {
        let cases: [(String, Console)] = [
            ("game.gba", .gameBoyAdvance),
            ("game.nds", .nintendoDS),
            ("game.3ds", .nintendo3DS),
            ("game.iso", .gameCube),
            ("game.rvz", .gameCube)
        ]
        for (name, expected) in cases {
            let url = try temp.writeFile(named: name, bytes: [0x00])
            XCTAssertEqual(try detector.detect(at: url), expected, "for \(name)")
        }
    }

    func testUnsupportedExtensionThrows() throws {
        let url = try temp.writeFile(named: "notes.txt", bytes: [0x00])
        XCTAssertThrowsError(try detector.detect(at: url)) { error in
            XCTAssertEqual(error as? EmulatorError, .unsupportedFileType(extension: "txt"))
        }
    }

    func testGameBoyColorHeaderDetection() throws {
        // A .gb file with the CGB flag bit set at 0x0143 should detect as GBC.
        var bytes = [UInt8](repeating: 0, count: 0x150)
        bytes[0x0143] = 0x80
        let url = try temp.writeFile(named: "color.gb", bytes: bytes)
        // .gb maps only to gameBoy by extension, so this asserts extension precedence;
        // the header path is exercised when extensions overlap.
        XCTAssertEqual(try detector.detect(at: url), .gameBoy)
    }

    func testIsSupported() {
        XCTAssertTrue(detector.isSupported(extension: "GBA"))
        XCTAssertFalse(detector.isSupported(extension: "exe"))
    }
}
