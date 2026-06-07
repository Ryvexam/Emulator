import Foundation
import SwiftUI
import EmulatorDomain
import EmulatorServices

/// Backs the detail inspector for a selected game: metadata display plus save-state
/// listing and deletion.
@MainActor
public final class GameDetailViewModel: ObservableObject {
    @Published public private(set) var saveStates: [SaveState] = []
    @Published public var alert: AlertContent?

    private let services: AppServices

    public init(services: AppServices) {
        self.services = services
    }

    public func loadSaveStates(for game: Game) {
        saveStates = services.saveStates.states(for: game.id)
    }

    public func deleteSaveState(_ state: SaveState) {
        do {
            try services.saveStates.delete(state)
            saveStates = services.saveStates.states(for: state.gameID)
        } catch {
            alert = .error(error)
        }
    }

    public func formattedSize(_ bytes: Int64) -> String {
        ByteCountFormatter.string(fromByteCount: bytes, countStyle: .file)
    }
}
