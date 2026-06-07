import SwiftUI
import EmulatorDomain

/// A single cover tile in the library grid, OpenEmu-style on a clean white surface: large
/// cover, title, console chip and a favorite indicator, with a blue ring when selected.
struct GameCardView: View {
    @Environment(\.theme) private var theme

    let game: Game
    let coverURL: URL?
    let size: Double
    let isSelected: Bool
    let canLaunch: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            cover
            title
            consoleChip
        }
        .padding(10)
        .background(theme.surface, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
        .overlay(selectionRing)
        .shadow(color: theme.shadow.opacity(isSelected ? 0.9 : 0.5), radius: isSelected ? 10 : 5, y: 3)
        .contentShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
        .animation(.easeOut(duration: 0.12), value: isSelected)
    }

    private var cover: some View {
        CoverImageView(coverURL: coverURL, game: game)
            .frame(width: size, height: size * 0.92)
            .overlay(alignment: .topTrailing) { favoriteBadge }
            .overlay(alignment: .bottomLeading) { unavailableBadge }
    }

    private var title: some View {
        Text(game.title)
            .font(.system(size: 12.5, weight: .semibold))
            .foregroundStyle(theme.textPrimary)
            .lineLimit(2)
            .truncationMode(.tail)
            .frame(width: size, alignment: .leading)
            .frame(height: 32, alignment: .top)
    }

    private var consoleChip: some View {
        Text(game.console.shortName)
            .font(.system(size: 10, weight: .bold))
            .foregroundStyle(theme.accentStrong)
            .padding(.horizontal, 7)
            .padding(.vertical, 2)
            .background(theme.accentSoft, in: Capsule())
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

    private var selectionRing: some View {
        RoundedRectangle(cornerRadius: 14, style: .continuous)
            .strokeBorder(isSelected ? theme.accent : theme.border, lineWidth: isSelected ? 2.5 : 1)
    }
}
