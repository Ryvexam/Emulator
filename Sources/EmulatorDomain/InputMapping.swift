import Foundation

/// Logical input actions common across the supported consoles.
public enum InputAction: String, CaseIterable, Codable, Hashable, Sendable {
    case up, down, left, right
    case a, b, x, y
    case l, r, zl, zr
    case start, select
    case menu
    case fastForward
    case saveState
    case loadState

    public var displayName: String {
        switch self {
        case .up: return "D-Pad Up"
        case .down: return "D-Pad Down"
        case .left: return "D-Pad Left"
        case .right: return "D-Pad Right"
        case .a: return "A"
        case .b: return "B"
        case .x: return "X"
        case .y: return "Y"
        case .l: return "L"
        case .r: return "R"
        case .zl: return "ZL"
        case .zr: return "ZR"
        case .start: return "Start"
        case .select: return "Select"
        case .menu: return "Menu"
        case .fastForward: return "Fast Forward"
        case .saveState: return "Save State"
        case .loadState: return "Load State"
        }
    }

    /// Actions relevant to a given console family. Newer systems expose more buttons.
    public static func actions(for family: ConsoleFamily) -> [InputAction] {
        let base: [InputAction] = [.up, .down, .left, .right, .a, .b, .start, .select]
        switch family {
        case .gameBoy:
            return base + [.fastForward, .saveState, .loadState]
        case .nintendoDS:
            return base + [.x, .y, .l, .r, .menu, .fastForward, .saveState, .loadState]
        case .nintendo3DS, .gameCube:
            return base + [.x, .y, .l, .r, .zl, .zr, .menu, .fastForward, .saveState, .loadState]
        }
    }
}

/// Physical source a binding maps from.
public enum InputSource: Codable, Hashable, Sendable {
    /// A keyboard key, identified by its character (e.g. "z") or named key ("space").
    case keyboard(String)
    /// A game controller element identified by a stable string id.
    case controller(String)
}

/// One action-to-source binding.
public struct InputBinding: Identifiable, Codable, Hashable, Sendable {
    public var id: UUID
    public var action: InputAction
    public var source: InputSource

    public init(id: UUID = UUID(), action: InputAction, source: InputSource) {
        self.id = id
        self.action = action
        self.source = source
    }
}

/// A named, per-console-family collection of bindings.
public struct ControllerProfile: Identifiable, Codable, Hashable, Sendable {
    public let id: UUID
    public var name: String
    public var family: ConsoleFamily
    public var bindings: [InputBinding]

    public init(id: UUID = UUID(), name: String, family: ConsoleFamily, bindings: [InputBinding]) {
        self.id = id
        self.name = name
        self.family = family
        self.bindings = bindings
    }

    /// Returns the source currently bound to `action`, if any.
    public func source(for action: InputAction) -> InputSource? {
        bindings.first { $0.action == action }?.source
    }
}
