import Foundation

/// A single ROM/disc image tracked by the library.
///
/// `Game` is an immutable-friendly value type: services return new copies rather than
/// mutating in place, which keeps the SwiftUI data flow predictable.
public struct Game: Identifiable, Codable, Hashable, Sendable {
    public let id: UUID
    /// Display title. Defaults to a cleaned-up file name, may be overridden by metadata.
    public var title: String
    public var console: Console
    /// Absolute path to the imported ROM on disk.
    public var romPath: String
    /// Original file name including extension.
    public var fileName: String
    /// Size of the ROM file in bytes.
    public var fileSizeBytes: Int64
    /// SHA-256 checksum used for de-duplication and metadata matching.
    public var checksum: String?
    public var dateAdded: Date
    public var lastPlayed: Date?
    public var playCount: Int
    public var isFavorite: Bool
    /// Relative path (within the covers directory) of the cover image, if any.
    public var coverRelativePath: String?
    /// Attached, locally-stored metadata.
    public var metadata: GameMetadata?

    public init(
        id: UUID = UUID(),
        title: String,
        console: Console,
        romPath: String,
        fileName: String,
        fileSizeBytes: Int64,
        checksum: String? = nil,
        dateAdded: Date = Date(),
        lastPlayed: Date? = nil,
        playCount: Int = 0,
        isFavorite: Bool = false,
        coverRelativePath: String? = nil,
        metadata: GameMetadata? = nil
    ) {
        self.id = id
        self.title = title
        self.console = console
        self.romPath = romPath
        self.fileName = fileName
        self.fileSizeBytes = fileSizeBytes
        self.checksum = checksum
        self.dateAdded = dateAdded
        self.lastPlayed = lastPlayed
        self.playCount = playCount
        self.isFavorite = isFavorite
        self.coverRelativePath = coverRelativePath
        self.metadata = metadata
    }

    public var romURL: URL {
        URL(fileURLWithPath: romPath)
    }

    /// Returns a copy with play statistics updated to reflect a launch at `date`.
    public func markingPlayed(at date: Date = Date()) -> Game {
        var copy = self
        copy.lastPlayed = date
        copy.playCount += 1
        return copy
    }
}
