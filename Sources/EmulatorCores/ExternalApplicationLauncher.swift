import Foundation
import EmulatorDomain

/// Launches games by opening the ROM with the installed emulator application that backs
/// the requested core. This is the default, fully-working MVP launcher; embedded cores
/// can later implement `EmulatorLaunching` alongside it.
public struct ExternalApplicationLauncher: EmulatorLaunching, Sendable {
    private let locator: ApplicationLocating

    public init(locator: ApplicationLocating) {
        self.locator = locator
    }

    public func isAvailable(_ descriptor: EmulatorCoreDescriptor) -> Bool {
        guard case let .externalApplication(bundleID, _) = descriptor.integration else {
            return false
        }
        return locator.applicationURL(forBundleIdentifier: bundleID) != nil
    }

    public func launch(_ request: LaunchRequest) throws {
        guard case let .externalApplication(bundleID, appName) = request.descriptor.integration else {
            throw EmulatorError.launchFailed(reason: "\(request.descriptor.name) has no external application.")
        }

        guard FileManager.default.fileExists(atPath: request.romURL.path) else {
            throw EmulatorError.fileNotFound(path: request.romURL.path)
        }

        guard let appURL = locator.applicationURL(forBundleIdentifier: bundleID) else {
            throw EmulatorError.coreNotInstalled(coreName: appName)
        }

        do {
            try locator.open(fileURL: request.romURL, withApplicationAt: appURL)
        } catch {
            throw EmulatorError.launchFailed(reason: error.localizedDescription)
        }
    }
}
