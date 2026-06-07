import SwiftUI
import EmulatorDomain

/// Right-hand inspector shown when a game is selected: large cover, primary actions,
/// metadata and managed save states.
struct GameDetailView: View {
    @Environment(\.theme) private var theme
    let game: Game
    @ObservedObject var library: LibraryViewModel
    @ObservedObject var detail: GameDetailViewModel

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                header
                actionButtons
                metadataSection
                saveStatesSection
            }
            .padding(20)
        }
        .frame(minWidth: 300)
        .background(theme.background)
        .task(id: game.id) { detail.loadSaveStates(for: game) }
        .alert(item: $detail.alert) { content in
            Alert(title: Text(content.title), message: Text(content.message), dismissButton: .default(Text("OK")))
        }
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 12) {
            CoverImageView(coverURL: library.coverURL(for: game), game: game)
                .frame(height: 220)
            Text(game.title)
                .font(.title2.bold())
            Text(game.console.displayName)
                .foregroundStyle(.secondary)
        }
    }

    private var actionButtons: some View {
        HStack {
            Button {
                library.launch(game)
            } label: {
                Label("Play", systemImage: "play.fill")
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(.borderedProminent)
            .disabled(!library.canLaunch(game))

            Button {
                library.toggleFavorite(game)
            } label: {
                Image(systemName: game.isFavorite ? "star.fill" : "star")
            }
            .help(game.isFavorite ? "Remove from Favorites" : "Add to Favorites")
        }
    }

    private var metadataSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Details").font(.headline)
            detailRow("File", game.fileName)
            detailRow("Size", ByteCountFormatter.string(fromByteCount: game.fileSizeBytes, countStyle: .file))
            detailRow("Added", game.dateAdded.formatted(date: .abbreviated, time: .omitted))
            if let lastPlayed = game.lastPlayed {
                detailRow("Last Played", lastPlayed.formatted(date: .abbreviated, time: .shortened))
            }
            detailRow("Times Played", "\(game.playCount)")
            if let developer = game.metadata?.developer {
                detailRow("Developer", developer)
            }
            if let genre = game.metadata?.genre {
                detailRow("Genre", genre)
            }
        }
    }

    @ViewBuilder
    private var saveStatesSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Save States").font(.headline)
            if detail.saveStates.isEmpty {
                Text("No save states yet.")
                    .font(.callout)
                    .foregroundStyle(.secondary)
            } else {
                ForEach(detail.saveStates) { state in
                    saveStateRow(state)
                }
            }
        }
    }

    private func saveStateRow(_ state: SaveState) -> some View {
        HStack {
            Image(systemName: "clock.arrow.circlepath")
            VStack(alignment: .leading) {
                Text("Slot \(state.slot)").font(.callout.weight(.medium))
                Text(state.createdAt.formatted(date: .abbreviated, time: .shortened))
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            Spacer()
            Button(role: .destructive) {
                detail.deleteSaveState(state)
            } label: {
                Image(systemName: "trash")
            }
            .buttonStyle(.borderless)
        }
        .padding(8)
        .background(theme.accentSoft, in: RoundedRectangle(cornerRadius: 8))
    }

    private func detailRow(_ label: String, _ value: String) -> some View {
        HStack(alignment: .top) {
            Text(label)
                .foregroundStyle(.secondary)
                .frame(width: 100, alignment: .leading)
            Text(value)
                .textSelection(.enabled)
            Spacer()
        }
        .font(.callout)
    }
}
