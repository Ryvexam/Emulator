import Foundation
import EmulatorDomain

/// Imports ROM files into the managed library directory and builds `Game` records.
///
/// The importer is the single entry point used by drag-&-drop and the "Add Games…"
/// command. It copies the file into the per-console ROM directory, computes a checksum,
/// detects the console and derives a clean title. It is a `Sendable` value so it can run
/// off the main actor during batch imports.
public struct ROMImporter: Sendable {
    private let paths: AppPaths
    private let detector: ConsoleDetector
    private let checksum: ChecksumCalculator

    public init(
        paths: AppPaths,
        detector: ConsoleDetector = ConsoleDetector(),
        checksum: ChecksumCalculator = ChecksumCalculator()
    ) {
        self.paths = paths
        self.detector = detector
        self.checksum = checksum
    }

    private var fileManager: FileManager { .default }

    /// Result of importing one file, distinguishing fresh imports from skipped duplicates.
    public enum Outcome: Equatable {
        case imported(Game)
        case duplicate(existingChecksum: String)
    }

    /// Imports a single file. `knownChecksums` lets the caller skip files already present.
    ///
    /// - Parameter copyIntoLibrary: when `false`, the original path is referenced in place
    ///   (useful for large GameCube images the user wants to keep where they are).
    public func importFile(
        at sourceURL: URL,
        knownChecksums: Set<String> = [],
        copyIntoLibrary: Bool = true
    ) throws -> Outcome {
        guard fileManager.fileExists(atPath: sourceURL.path) else {
            throw EmulatorError.fileNotFound(path: sourceURL.path)
        }

        let console = try detector.detect(at: sourceURL)
        let digest = try checksum.sha256(of: sourceURL)
        if knownChecksums.contains(digest) {
            return .duplicate(existingChecksum: digest)
        }

        let fileName = sourceURL.lastPathComponent
        let destinationURL = copyIntoLibrary
            ? try copyFile(from: sourceURL, fileName: fileName, console: console)
            : sourceURL

        let game = Game(
            title: TitleFormatter.title(fromFileName: fileName),
            console: console,
            romPath: destinationURL.path,
            fileName: fileName,
            fileSizeBytes: fileSize(of: destinationURL),
            checksum: digest
        )
        return .imported(game)
    }

    /// Imports many files, collecting per-file errors instead of aborting the whole batch.
    public func importFiles(
        at urls: [URL],
        knownChecksums: Set<String> = [],
        copyIntoLibrary: Bool = true
    ) -> ImportBatchResult {
        var imported: [Game] = []
        var failures: [ImportFailure] = []
        var duplicates = 0
        var seen = knownChecksums

        for url in urls {
            do {
                switch try importFile(at: url, knownChecksums: seen, copyIntoLibrary: copyIntoLibrary) {
                case .imported(let game):
                    imported.append(game)
                    if let checksum = game.checksum { seen.insert(checksum) }
                case .duplicate:
                    duplicates += 1
                }
            } catch let error as EmulatorError {
                failures.append(ImportFailure(url: url, error: error))
            } catch {
                failures.append(ImportFailure(url: url, error: .importFailed(reason: error.localizedDescription)))
            }
        }

        return ImportBatchResult(imported: imported, duplicateCount: duplicates, failures: failures)
    }

    // MARK: - Helpers

    private func copyFile(from sourceURL: URL, fileName: String, console: Console) throws -> URL {
        let directory = paths.romsDirectory(for: console)
        try fileManager.createDirectory(at: directory, withIntermediateDirectories: true)
        let destinationURL = uniqueDestination(in: directory, fileName: fileName)
        do {
            try fileManager.copyItem(at: sourceURL, to: destinationURL)
        } catch {
            throw EmulatorError.importFailed(reason: error.localizedDescription)
        }
        return destinationURL
    }

    /// Avoids clobbering an existing file with the same name by appending a counter.
    private func uniqueDestination(in directory: URL, fileName: String) -> URL {
        let candidate = directory.appendingPathComponent(fileName)
        guard fileManager.fileExists(atPath: candidate.path) else { return candidate }

        let stem = (fileName as NSString).deletingPathExtension
        let ext = (fileName as NSString).pathExtension
        var index = 2
        while true {
            let name = ext.isEmpty ? "\(stem) \(index)" : "\(stem) \(index).\(ext)"
            let url = directory.appendingPathComponent(name)
            if !fileManager.fileExists(atPath: url.path) { return url }
            index += 1
        }
    }

    private func fileSize(of url: URL) -> Int64 {
        let attributes = try? fileManager.attributesOfItem(atPath: url.path)
        return (attributes?[.size] as? NSNumber)?.int64Value ?? 0
    }
}

/// A single file's import failure.
public struct ImportFailure: Equatable, Sendable {
    public let url: URL
    public let error: EmulatorError
}

/// Aggregate outcome of importing a batch of files.
public struct ImportBatchResult: Equatable, Sendable {
    public let imported: [Game]
    public let duplicateCount: Int
    public let failures: [ImportFailure]

    public var importedCount: Int { imported.count }
    public var hasFailures: Bool { !failures.isEmpty }
}
