import Foundation
import EmulatorServices

/// Creates and tears down an isolated temporary directory for a test.
final class TempDirectory {
    let url: URL

    init() {
        url = FileManager.default.temporaryDirectory
            .appendingPathComponent("EmulatorLauncherTests-\(UUID().uuidString)", isDirectory: true)
        try? FileManager.default.createDirectory(at: url, withIntermediateDirectories: true)
    }

    deinit {
        try? FileManager.default.removeItem(at: url)
    }

    var paths: AppPaths { AppPaths(baseDirectory: url) }

    /// Writes a file with `bytes` under the temp directory and returns its URL.
    func writeFile(named name: String, bytes: [UInt8]) throws -> URL {
        let fileURL = url.appendingPathComponent(name)
        try Data(bytes).write(to: fileURL)
        return fileURL
    }
}
