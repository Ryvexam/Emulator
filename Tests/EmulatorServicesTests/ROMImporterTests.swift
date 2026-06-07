import XCTest
@testable import EmulatorServices
import EmulatorDomain

final class ROMImporterTests: XCTestCase {
    private var temp: TempDirectory!
    private var importer: ROMImporter!

    override func setUpWithError() throws {
        temp = TempDirectory()
        try temp.paths.bootstrap()
        importer = ROMImporter(paths: temp.paths)
    }

    override func tearDown() {
        temp = nil
        importer = nil
    }

    func testImportCopiesFileAndBuildsGame() throws {
        let source = try temp.writeFile(named: "Zelda (USA).gba", bytes: [0x01, 0x02, 0x03])

        let outcome = try importer.importFile(at: source)
        guard case let .imported(game) = outcome else {
            return XCTFail("expected import, got \(outcome)")
        }

        XCTAssertEqual(game.title, "Zelda")
        XCTAssertEqual(game.console, .gameBoyAdvance)
        XCTAssertEqual(game.fileSizeBytes, 3)
        XCTAssertNotNil(game.checksum)
        XCTAssertTrue(FileManager.default.fileExists(atPath: game.romPath))
        XCTAssertTrue(game.romPath.contains("gameBoyAdvance"))
    }

    func testDuplicateChecksumIsReported() throws {
        let source = try temp.writeFile(named: "dup.gba", bytes: [0x09])
        let first = try importer.importFile(at: source)
        guard case let .imported(game) = first else { return XCTFail() }

        let second = try importer.importFile(at: source, knownChecksums: [game.checksum!])
        XCTAssertEqual(second, .duplicate(existingChecksum: game.checksum!))
    }

    func testBatchImportCollectsFailuresAndDuplicates() throws {
        let good = try temp.writeFile(named: "good.nds", bytes: [0x01])
        let bad = try temp.writeFile(named: "bad.txt", bytes: [0x02])
        let dupSource = try temp.writeFile(named: "good-copy.nds", bytes: [0x01]) // same bytes => same checksum

        let result = importer.importFiles(at: [good, bad, dupSource])

        XCTAssertEqual(result.importedCount, 1)
        XCTAssertEqual(result.duplicateCount, 1)
        XCTAssertEqual(result.failures.count, 1)
        XCTAssertEqual(result.failures.first?.error, .unsupportedFileType(extension: "txt"))
    }

    func testImportInPlaceDoesNotCopy() throws {
        let source = try temp.writeFile(named: "big.iso", bytes: [0x05])
        let outcome = try importer.importFile(at: source, copyIntoLibrary: false)
        guard case let .imported(game) = outcome else { return XCTFail() }
        XCTAssertEqual(game.romPath, source.path)
    }
}
