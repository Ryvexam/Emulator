import Foundation

/// Locally stored, human-curated or imported metadata about a game.
///
/// All fields are optional so the launcher works fully offline with partial data.
public struct GameMetadata: Codable, Hashable, Sendable {
    public var developer: String?
    public var publisher: String?
    public var releaseDate: Date?
    public var genre: String?
    public var region: String?
    public var summary: String?
    /// Remote cover art URL, if the user supplied one to download later.
    public var coverArtURLString: String?
    public var rating: Double?

    public init(
        developer: String? = nil,
        publisher: String? = nil,
        releaseDate: Date? = nil,
        genre: String? = nil,
        region: String? = nil,
        summary: String? = nil,
        coverArtURLString: String? = nil,
        rating: Double? = nil
    ) {
        self.developer = developer
        self.publisher = publisher
        self.releaseDate = releaseDate
        self.genre = genre
        self.region = region
        self.summary = summary
        self.coverArtURLString = coverArtURLString
        self.rating = rating
    }

    public var coverArtURL: URL? {
        coverArtURLString.flatMap(URL.init(string:))
    }
}
