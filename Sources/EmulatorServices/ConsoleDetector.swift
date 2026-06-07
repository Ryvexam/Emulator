import Foundation
import EmulatorDomain

/// Detects which console a ROM/disc image belongs to.
///
/// Detection is primarily by file extension, with header "magic" used to disambiguate
/// the cases extensions alone can't resolve (chiefly the GB/GBC overlap and `.app`).
public struct ConsoleDetector: Sendable {
    public init() {}

    /// Detects the console for the file at `url`.
    ///
    /// - Throws: `EmulatorError.unsupportedFileType` if the extension matches no console.
    public func detect(at url: URL) throws -> Console {
        let ext = url.pathExtension.lowercased()
        guard !ext.isEmpty else {
            throw EmulatorError.unsupportedFileType(extension: "")
        }

        let candidates = Console.allCases.filter { $0.fileExtensions.contains(ext) }
        switch candidates.count {
        case 0:
            throw EmulatorError.unsupportedFileType(extension: ext)
        case 1:
            return candidates[0]
        default:
            return disambiguate(candidates: candidates, url: url)
        }
    }

    /// Resolves an ambiguous extension using the file header when possible.
    private func disambiguate(candidates: [Console], url: URL) -> Console {
        if let header = readHeader(of: url, length: 0x150),
           let detected = consoleFromHeader(header, candidates: candidates) {
            return detected
        }
        return candidates[0]
    }

    /// Inspects known header bytes. Game Boy Color cartridges set bit 7 of byte 0x0143.
    private func consoleFromHeader(_ header: Data, candidates: [Console]) -> Console? {
        guard candidates.contains(.gameBoy) || candidates.contains(.gameBoyColor) else {
            return nil
        }
        guard header.count > 0x0143 else { return nil }
        let cgbFlag = header[0x0143]
        let isColor = (cgbFlag & 0x80) != 0
        return isColor ? .gameBoyColor : .gameBoy
    }

    private func readHeader(of url: URL, length: Int) -> Data? {
        guard let handle = try? FileHandle(forReadingFrom: url) else { return nil }
        defer { try? handle.close() }
        return try? handle.read(upToCount: length)
    }

    /// Whether the file extension is recognized at all, without reading the file.
    public func isSupported(extension ext: String) -> Bool {
        let lowered = ext.lowercased()
        return Console.allCases.contains { $0.fileExtensions.contains(lowered) }
    }
}
