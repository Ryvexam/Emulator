import Foundation
import EmulatorDomain

/// Stores and serves controller profiles, one default per console family plus any the
/// user creates.
public final class InputProfileStore {
    private let store: JSONFileStore<[ControllerProfile]>
    public private(set) var profiles: [ControllerProfile]

    public init(fileURL: URL, fileManager: FileManager = .default) throws {
        self.store = JSONFileStore(url: fileURL, fileManager: fileManager)
        let loaded = try store.load(default: [])
        self.profiles = loaded.isEmpty ? InputProfileStore.defaultProfiles : loaded
    }

    public convenience init(paths: AppPaths) throws {
        try self.init(fileURL: paths.inputProfilesFile)
    }

    public func profiles(for family: ConsoleFamily) -> [ControllerProfile] {
        profiles.filter { $0.family == family }
    }

    /// Inserts or replaces a profile by id, then persists.
    public func upsert(_ profile: ControllerProfile) throws {
        if let index = profiles.firstIndex(where: { $0.id == profile.id }) {
            profiles[index] = profile
        } else {
            profiles.append(profile)
        }
        try store.save(profiles)
    }

    public func remove(id: UUID) throws {
        profiles.removeAll { $0.id == id }
        try store.save(profiles)
    }
}

public extension InputProfileStore {
    /// Sensible keyboard defaults per family, modelled on common emulator layouts.
    static var defaultProfiles: [ControllerProfile] {
        ConsoleFamily.allCases.map { family in
            ControllerProfile(
                name: "Default Keyboard",
                family: family,
                bindings: defaultBindings(for: family)
            )
        }
    }

    private static func defaultBindings(for family: ConsoleFamily) -> [InputBinding] {
        var map: [InputAction: String] = [
            .up: "up", .down: "down", .left: "left", .right: "right",
            .a: "x", .b: "z", .start: "return", .select: "rightshift",
            .l: "a", .r: "s", .x: "d", .y: "c",
            .zl: "q", .zr: "w", .menu: "escape",
            .fastForward: "space", .saveState: "f1", .loadState: "f2"
        ]
        let actions = Set(InputAction.actions(for: family))
        map = map.filter { actions.contains($0.key) }
        return map.map { InputBinding(action: $0.key, source: .keyboard($0.value)) }
    }
}
