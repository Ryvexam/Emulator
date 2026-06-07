import Foundation

/// A point-in-time save state captured for a game (distinct from in-game battery saves).
public struct SaveState: Identifiable, Codable, Hashable, Sendable {
    public let id: UUID
    public let gameID: UUID
    /// Numbered slot (0...n). Slot 0 is conventionally the "quick" slot.
    public var slot: Int
    public var createdAt: Date
    /// Relative path of the state payload within the save-states directory.
    public var fileRelativePath: String
    /// Optional relative path to a thumbnail PNG captured at save time.
    public var thumbnailRelativePath: String?
    public var note: String?

    public init(
        id: UUID = UUID(),
        gameID: UUID,
        slot: Int,
        createdAt: Date = Date(),
        fileRelativePath: String,
        thumbnailRelativePath: String? = nil,
        note: String? = nil
    ) {
        self.id = id
        self.gameID = gameID
        self.slot = slot
        self.createdAt = createdAt
        self.fileRelativePath = fileRelativePath
        self.thumbnailRelativePath = thumbnailRelativePath
        self.note = note
    }
}

/// An in-game battery / SRAM save file tracked for backup & sync.
public struct BatterySave: Identifiable, Codable, Hashable, Sendable {
    public let id: UUID
    public let gameID: UUID
    public var fileRelativePath: String
    public var modifiedAt: Date
    public var fileSizeBytes: Int64

    public init(
        id: UUID = UUID(),
        gameID: UUID,
        fileRelativePath: String,
        modifiedAt: Date = Date(),
        fileSizeBytes: Int64
    ) {
        self.id = id
        self.gameID = gameID
        self.fileRelativePath = fileRelativePath
        self.modifiedAt = modifiedAt
        self.fileSizeBytes = fileSizeBytes
    }
}
