import SwiftUI
import AppKit
import EmulatorDomain

/// The scrollable cover grid. Selection, double-click-to-launch and the per-game context
/// menu live here; data and actions come from `LibraryViewModel`.
struct LibraryGridView: View {
    @ObservedObject var viewModel: LibraryViewModel
    let coverSize: Double

    private var columns: [GridItem] {
        [GridItem(.adaptive(minimum: coverSize + 24), spacing: 16)]
    }

    var body: some View {
        ScrollView {
            LazyVGrid(columns: columns, spacing: 16) {
                ForEach(viewModel.visibleGames) { game in
                    card(for: game)
                }
            }
            .padding(20)
        }
    }

    private func card(for game: Game) -> some View {
        GameCardView(
            game: game,
            coverURL: viewModel.coverURL(for: game),
            size: coverSize,
            isSelected: viewModel.selectedGameID == game.id,
            canLaunch: viewModel.canLaunch(game)
        )
        .onTapGesture(count: 2) { viewModel.launch(game) }
        .onTapGesture { viewModel.selectedGameID = game.id }
        .contextMenu { contextMenu(for: game) }
    }

    @ViewBuilder
    private func contextMenu(for game: Game) -> some View {
        Button("Play") { viewModel.launch(game) }
            .disabled(!viewModel.canLaunch(game))
        Button(game.isFavorite ? "Remove from Favorites" : "Add to Favorites") {
            viewModel.toggleFavorite(game)
        }
        Divider()
        Button("Choose Cover…") { pickCover(for: game) }
        Button("Show in Finder") { revealInFinder(game) }
        Divider()
        Button("Remove from Library", role: .destructive) {
            viewModel.deleteGame(game)
        }
    }

    private func pickCover(for game: Game) {
        guard let url = FilePicker.pickImage() else { return }
        viewModel.setCover(from: url, for: game)
    }

    private func revealInFinder(_ game: Game) {
        #if canImport(AppKit)
        NSWorkspace.shared.activateFileViewerSelecting([game.romURL])
        #endif
    }
}
