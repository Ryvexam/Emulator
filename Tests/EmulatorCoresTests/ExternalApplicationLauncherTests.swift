import XCTest
@testable import EmulatorCores
import EmulatorDomain

/// In-memory stand-in for installed applications.
private final class MockLocator: ApplicationLocating, @unchecked Sendable {
    var installed: [String: URL]
    private(set) var opened: [(file: URL, app: URL)] = []

    init(installed: [String: URL]) { self.installed = installed }

    func applicationURL(forBundleIdentifier bundleIdentifier: String) -> URL? {
        installed[bundleIdentifier]
    }

    func open(fileURL: URL, withApplicationAt applicationURL: URL) throws {
        opened.append((fileURL, applicationURL))
    }
}

final class ExternalApplicationLauncherTests: XCTestCase {
    private let descriptor = EmulatorCoreDescriptor(
        id: "mgba",
        name: "mGBA",
        supportedConsoles: [.gameBoyAdvance],
        integration: .externalApplication(bundleIdentifier: "com.endrift.mGBA", applicationName: "mGBA")
    )

    private func makeROM() throws -> URL {
        let url = FileManager.default.temporaryDirectory.appendingPathComponent("\(UUID()).gba")
        try Data([0x00, 0x01]).write(to: url)
        return url
    }

    func testLaunchOpensROMWithInstalledApp() throws {
        let appURL = URL(fileURLWithPath: "/Applications/mGBA.app")
        let locator = MockLocator(installed: ["com.endrift.mGBA": appURL])
        let launcher = ExternalApplicationLauncher(locator: locator)
        let rom = try makeROM()
        defer { try? FileManager.default.removeItem(at: rom) }

        let request = LaunchRequest(romURL: rom, console: .gameBoyAdvance, descriptor: descriptor)
        try launcher.launch(request)

        XCTAssertEqual(locator.opened.count, 1)
        XCTAssertEqual(locator.opened.first?.app, appURL)
        XCTAssertEqual(locator.opened.first?.file, rom)
    }

    func testLaunchThrowsWhenCoreNotInstalled() throws {
        let locator = MockLocator(installed: [:])
        let launcher = ExternalApplicationLauncher(locator: locator)
        let rom = try makeROM()
        defer { try? FileManager.default.removeItem(at: rom) }

        let request = LaunchRequest(romURL: rom, console: .gameBoyAdvance, descriptor: descriptor)
        XCTAssertThrowsError(try launcher.launch(request)) { error in
            XCTAssertEqual(error as? EmulatorError, .coreNotInstalled(coreName: "mGBA"))
        }
    }

    func testLaunchThrowsWhenROMMissing() {
        let appURL = URL(fileURLWithPath: "/Applications/mGBA.app")
        let locator = MockLocator(installed: ["com.endrift.mGBA": appURL])
        let launcher = ExternalApplicationLauncher(locator: locator)
        let rom = URL(fileURLWithPath: "/does/not/exist.gba")

        let request = LaunchRequest(romURL: rom, console: .gameBoyAdvance, descriptor: descriptor)
        XCTAssertThrowsError(try launcher.launch(request)) { error in
            XCTAssertEqual(error as? EmulatorError, .fileNotFound(path: rom.path))
        }
    }

    func testIsAvailableReflectsInstallation() {
        let installed = MockLocator(installed: ["com.endrift.mGBA": URL(fileURLWithPath: "/Applications/mGBA.app")])
        XCTAssertTrue(ExternalApplicationLauncher(locator: installed).isAvailable(descriptor))
        XCTAssertFalse(ExternalApplicationLauncher(locator: MockLocator(installed: [:])).isAvailable(descriptor))
    }
}
