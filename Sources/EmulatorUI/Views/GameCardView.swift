import SwiftUI
import EmulatorDomain

/// A single cover tile in the library grid, OpenEmu-style: large cover, title underneath,
/// console chip and a favorite indicator.
struct GameCardView: View {
    let game: Game
    let coverURL: URL?
    let size: Double
    let isSelected: Bool
    let canLaunch: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            cover
            title
            subtitle
        }
        .padding(8)
        .background(selectionBackground)
        .contentShape(Rectangle())
    }

    private var cover: some View {
        CoverImageView(coverURL: coverURL, game: game)
            .frame(width: size, height: size * 0.92)
            .overlay(alignment: .topTrailing) { favoriteBadge }
            .overlay(alignment: .bottomLeading) { unavailableBadge }
            .shadow(color: .black.opacity(0.25), radius: 6, y: 3)
    }

    private var title: some View {
        Text(game.title)
            .font(.system(size: 12, weight: .semibold))
            .lineLimit(2)
            .truncationMode(.tail)
            .frame(width: size, alignment: .leading)
            .frame(height: 30, alignment: .top)
    }

    private var subtitle: some View {
        Text(game.console.shortName)
            .font(.system(size: 10, weight: .medium))
            .foregroundStyle(.secondary)
    }

    @ViewBuilder
    private var favoriteBadge: some View {
        if game.isFavorite {
            Image(systemName: "star.fill")
                .font(.system(size: 11, weight: .bold))
                .foregroundStyle(.yellow)
                .padding(5)
                .background(.black.opacity(0.4), in: Circle())
                .padding(6)
        }
    }

    @ViewBuilder
    private var unavailableBadge: some View {
        if !canLaunch {
            Image(systemName: "exclamationmark.triangle.fill")
                .font(.system(size: 10, weight: .bold))
                .foregroundStyle(.orange)
                .padding(5)
                .background(.black.opacity(0.4), in: Circle())
                .padding(6)
                .help("No emulator installed for \(game.console.displayName)")
        }
    }

    private var selectionBackground: some View {
        RoundedRectangle(cornerRadius: 12, style: .continuous)
            .fill(isSelected ? Color.accentColor.opacity(0.20) : Color.clear)
    }
}
