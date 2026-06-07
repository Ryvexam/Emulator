import Foundation
import EmulatorDomain
import EmulatorServices

/// A user-facing alert payload produced by view models.
public struct AlertContent: Identifiable {
    public let id = UUID()
    public let title: String
    public let message: String

    public init(title: String, message: String) {
        self.title = title
        self.message = message
    }

    public static func error(_ error: Error) -> AlertContent {
        let message = (error as? LocalizedError)?.errorDescription ?? error.localizedDescription
        return AlertContent(title: "Something went wrong", message: message)
    }

    /// Summarizes a batch import for the user.
    public static func importSummary(_ result: ImportBatchResult) -> AlertContent {
        var lines: [String] = []
        lines.append("Imported \(result.importedCount) game\(result.importedCount == 1 ? "" : "s").")
        if result.duplicateCount > 0 {
            lines.append("Skipped \(result.duplicateCount) duplicate\(result.duplicateCount == 1 ? "" : "s").")
        }
        if result.hasFailures {
            lines.append("Couldn’t import \(result.failures.count) file\(result.failures.count == 1 ? "" : "s"):")
            lines.append(contentsOf: result.failures.prefix(5).map { failure in
                "• \(failure.url.lastPathComponent): \(failure.error.errorDescription ?? "unknown error")"
            })
        }
        return AlertContent(title: "Import Complete", message: lines.joined(separator: "\n"))
    }
}
