import Foundation
import EmulatorDomain

/// Manages local cover-art files for games, stored under the Covers directory.
///
/// Covers are addressed by a relative path (`"<gameID>.<ext>"`) so the library JSON stays
/// portable. This type only moves bytes around; image decoding lives in the UI layer.
public struct CoverStore {
    private let coversDirectory: URL
    private let fileManager: FileManager

    public init(coversDirectory: URL, fileManager: FileManager = .default) {
        self.coversDirectory = coversDirectory
        self.fileManager = fileManager
    }

    public init(paths: AppPaths, fileManager: FileManager = .default) {
        self.init(coversDirectory: paths.coversDirectory, fileManager: fileManager)
    }

    /// Absolute URL for a stored cover's relative path.
    public func url(forRelativePath relativePath: String) -> URL {
        coversDirectory.appendingPathComponent(relativePath)
    }

    /// Copies an image file in as the cover for `gameID`, returning its relative path.
    public func importCover(from sourceURL: URL, for gameID: UUID) throws -> String {
        guard fileManager.fileExists(atPath: sourceURL.path) else {
            throw EmulatorError.fileNotFound(path: sourceURL.path)
        }
        try fileManager.createDirectory(at: coversDirectory, withIntermediateDirectories: true)

        let ext = sourceURL.pathExtension.isEmpty ? "png" : sourceURL.pathExtension.lowercased()
        let relativePath = "\(gameID.uuidString).\(ext)"
        let destination = coversDirectory.appendingPathComponent(relativePath)

        if fileManager.fileExists(atPath: destination.path) {
            try fileManager.removeItem(at: destination)
        }
        do {
            try fileManager.copyItem(at: sourceURL, to: destination)
        } catch {
            throw EmulatorError.importFailed(reason: "cover copy: \(error.localizedDescription)")
        }
        return relativePath
    }

    /// Writes raw image data (e.g. a download) as the cover for `gameID`.
    public func writeCover(data: Data, for gameID: UUID, fileExtension: String = "png") throws -> String {
        try fileManager.createDirectory(at: coversDirectory, withIntermediateDirectories: true)
        let relativePath = "\(gameID.uuidString).\(fileExtension)"
        let destination = coversDirectory.appendingPathComponent(relativePath)
        do {
            try data.write(to: destination, options: .atomic)
        } catch {
            throw EmulatorError.persistenceFailed(reason: "cover write: \(error.localizedDescription)")
        }
        return relativePath
    }

    /// Deletes a stored cover if present.
    public func removeCover(relativePath: String) {
        let url = coversDirectory.appendingPathComponent(relativePath)
        try? fileManager.removeItem(at: url)
    }
}
