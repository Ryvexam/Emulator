import Foundation
import EmulatorDomain

/// A tiny, typed JSON-on-disk store used for the library index, settings and profiles.
///
/// Writes are atomic. All failures are mapped to `EmulatorError.persistenceFailed`.
public struct JSONFileStore<Value: Codable> {
    private let url: URL
    private let fileManager: FileManager

    public init(url: URL, fileManager: FileManager = .default) {
        self.url = url
        self.fileManager = fileManager
    }

    private static var encoder: JSONEncoder {
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
        encoder.dateEncodingStrategy = .iso8601
        return encoder
    }

    private static var decoder: JSONDecoder {
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        return decoder
    }

    /// Loads the persisted value, or `defaultValue` when no file exists yet.
    public func load(default defaultValue: Value) throws -> Value {
        guard fileManager.fileExists(atPath: url.path) else { return defaultValue }
        do {
            let data = try Data(contentsOf: url)
            return try Self.decoder.decode(Value.self, from: data)
        } catch {
            throw EmulatorError.persistenceFailed(reason: "reading \(url.lastPathComponent): \(error.localizedDescription)")
        }
    }

    /// Atomically writes `value` to disk, creating the parent directory if needed.
    public func save(_ value: Value) throws {
        do {
            let directory = url.deletingLastPathComponent()
            try fileManager.createDirectory(at: directory, withIntermediateDirectories: true)
            let data = try Self.encoder.encode(value)
            try data.write(to: url, options: .atomic)
        } catch let error as EmulatorError {
            throw error
        } catch {
            throw EmulatorError.persistenceFailed(reason: "writing \(url.lastPathComponent): \(error.localizedDescription)")
        }
    }
}
