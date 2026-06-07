import Foundation
import CryptoKit
import EmulatorDomain

/// Computes SHA-256 checksums of ROM files for de-duplication and metadata matching.
public struct ChecksumCalculator: Sendable {
    /// Read buffer size: 1 MiB keeps memory flat for multi-GB disc images.
    private let chunkSize: Int

    public init(chunkSize: Int = 1 << 20) {
        self.chunkSize = chunkSize
    }

    /// Streams the file at `url` through SHA-256 and returns the lowercase hex digest.
    public func sha256(of url: URL) throws -> String {
        guard let handle = try? FileHandle(forReadingFrom: url) else {
            throw EmulatorError.fileNotFound(path: url.path)
        }
        defer { try? handle.close() }

        var hasher = SHA256()
        do {
            while let chunk = try handle.read(upToCount: chunkSize), !chunk.isEmpty {
                hasher.update(data: chunk)
            }
        } catch {
            throw EmulatorError.fileReadFailed(path: url.path, underlying: error.localizedDescription)
        }

        return hasher.finalize().map { String(format: "%02x", $0) }.joined()
    }
}
