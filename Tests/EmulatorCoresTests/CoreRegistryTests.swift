import XCTest
@testable import EmulatorCores
import EmulatorDomain

final class CoreRegistryTests: XCTestCase {
    private let registry = CoreRegistry()

    func testEveryConsoleHasACore() {
        for console in Console.allCases {
            XCTAssertFalse(registry.cores(for: console).isEmpty, "no core for \(console)")
        }
    }

    func testResolvePrefersValidPreference() {
        let resolved = registry.resolvedCore(for: .gameBoyAdvance, preferredID: "mgba")
        XCTAssertEqual(resolved?.id, "mgba")
    }

    func testResolveIgnoresInvalidPreferenceForConsole() {
        // Dolphin can't run GBA; resolver should fall back to a GBA-capable core.
        let resolved = registry.resolvedCore(for: .gameBoyAdvance, preferredID: "dolphin")
        XCTAssertNotNil(resolved)
        XCTAssertNotEqual(resolved?.id, "dolphin")
        XCTAssertTrue(resolved!.supports(.gameBoyAdvance))
    }

    func testResolveFallsBackToFirstWhenNoPreference() {
        let resolved = registry.resolvedCore(for: .gameCube, preferredID: nil)
        XCTAssertEqual(resolved?.id, "dolphin")
    }
}
