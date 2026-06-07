import Foundation

/// A supported game console / handheld system.
///
/// The raw value is stable and used for persistence; never rename existing cases'
/// raw values without a migration.
public enum Console: String, CaseIterable, Codable, Identifiable, Hashable, Sendable {
    case gameBoy
    case gameBoyColor
    case gameBoyAdvance
    case nintendoDS
    case nintendo3DS
    case gameCube

    public var id: String { rawValue }

    /// Human readable, full name shown in detail views.
    public var displayName: String {
        switch self {
        case .gameBoy: return "Game Boy"
        case .gameBoyColor: return "Game Boy Color"
        case .gameBoyAdvance: return "Game Boy Advance"
        case .nintendoDS: return "Nintendo DS"
        case .nintendo3DS: return "Nintendo 3DS"
        case .gameCube: return "Nintendo GameCube"
        }
    }

    /// Compact label used in the sidebar and chips.
    public var shortName: String {
        switch self {
        case .gameBoy: return "GB"
        case .gameBoyColor: return "GBC"
        case .gameBoyAdvance: return "GBA"
        case .nintendoDS: return "DS"
        case .nintendo3DS: return "3DS"
        case .gameCube: return "GC"
        }
    }

    /// SF Symbol used to represent the console in the UI.
    public var symbolName: String {
        switch self {
        case .gameBoy, .gameBoyColor, .gameBoyAdvance: return "gamecontroller"
        case .nintendoDS, .nintendo3DS: return "ipad.landscape"
        case .gameCube: return "opticaldisc"
        }
    }

    /// Lowercased file extensions (without the dot) that identify this console.
    ///
    /// Note: some extensions (e.g. `iso`) are ambiguous across systems; disc images
    /// are attributed to GameCube here because that is the only disc-based console we
    /// support.
    public var fileExtensions: [String] {
        switch self {
        case .gameBoy: return ["gb"]
        case .gameBoyColor: return ["gbc"]
        case .gameBoyAdvance: return ["gba"]
        case .nintendoDS: return ["nds", "dsi"]
        case .nintendo3DS: return ["3ds", "cci", "cxi", "cia", "3dsx", "app"]
        case .gameCube: return ["iso", "gcm", "gcz", "rvz", "ciso"]
        }
    }

    /// The console family this system belongs to (used for grouping & shared cores).
    public var family: ConsoleFamily {
        switch self {
        case .gameBoy, .gameBoyColor, .gameBoyAdvance: return .gameBoy
        case .nintendoDS: return .nintendoDS
        case .nintendo3DS: return .nintendo3DS
        case .gameCube: return .gameCube
        }
    }
}

/// Coarse grouping of consoles that share emulator cores.
public enum ConsoleFamily: String, CaseIterable, Codable, Hashable, Sendable {
    case gameBoy
    case nintendoDS
    case nintendo3DS
    case gameCube

    public var displayName: String {
        switch self {
        case .gameBoy: return "Game Boy Family"
        case .nintendoDS: return "Nintendo DS"
        case .nintendo3DS: return "Nintendo 3DS"
        case .gameCube: return "GameCube"
        }
    }
}
