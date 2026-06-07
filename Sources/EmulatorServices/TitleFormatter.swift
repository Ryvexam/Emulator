import Foundation

/// Derives a clean display title from a ROM file name.
///
/// Strips the extension and the parenthetical / bracketed tags common in ROM naming
/// conventions (regions, dump flags, revisions), e.g.
/// `"Super Mario Advance (USA) [!].gba"` → `"Super Mario Advance"`.
public enum TitleFormatter {
    public static func title(fromFileName fileName: String) -> String {
        let stem = (fileName as NSString).deletingPathExtension
        let withoutTags = stripTags(from: stem)
        let normalized = withoutTags
            .replacingOccurrences(of: "_", with: " ")
            .replacingOccurrences(of: "  ", with: " ")
            .trimmingCharacters(in: .whitespacesAndNewlines)
        return normalized.isEmpty ? stem : normalized
    }

    /// Removes balanced `(...)` and `[...]` groups.
    private static func stripTags(from input: String) -> String {
        var result = ""
        var depth = 0
        for character in input {
            switch character {
            case "(", "[":
                depth += 1
            case ")", "]":
                depth = max(0, depth - 1)
            default:
                if depth == 0 { result.append(character) }
            }
        }
        return result
    }
}
