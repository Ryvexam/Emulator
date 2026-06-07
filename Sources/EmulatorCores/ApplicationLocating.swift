import Foundation

/// Locates and launches installed macOS applications. Abstracted so the launcher logic
/// can be unit-tested without a real `NSWorkspace`.
public protocol ApplicationLocating: Sendable {
    /// Returns the on-disk URL of the app with `bundleIdentifier`, or `nil` if not installed.
    func applicationURL(forBundleIdentifier bundleIdentifier: String) -> URL?
    /// Opens `fileURL` with the application at `applicationURL`. Throws on failure.
    func open(fileURL: URL, withApplicationAt applicationURL: URL) throws
}

#if canImport(AppKit)
import AppKit

/// `NSWorkspace`-backed implementation used in the shipping app.
public struct WorkspaceApplicationLocator: ApplicationLocating, Sendable {
    public init() {}

    public func applicationURL(forBundleIdentifier bundleIdentifier: String) -> URL? {
        NSWorkspace.shared.urlForApplication(withBundleIdentifier: bundleIdentifier)
    }

    public func open(fileURL: URL, withApplicationAt applicationURL: URL) throws {
        let semaphore = DispatchSemaphore(value: 0)
        var launchError: Error?

        let configuration = NSWorkspace.OpenConfiguration()
        configuration.activates = true
        NSWorkspace.shared.open(
            [fileURL],
            withApplicationAt: applicationURL,
            configuration: configuration
        ) { _, error in
            launchError = error
            semaphore.signal()
        }
        semaphore.wait()

        if let launchError {
            throw launchError
        }
    }
}
#endif
