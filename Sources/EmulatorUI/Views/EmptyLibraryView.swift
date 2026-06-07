import SwiftUI

/// Shown when the library has no games: a friendly, on-brand prompt to drag in ROMs.
struct EmptyLibraryView: View {
    @Environment(\.theme) private var theme
    let onAdd: () -> Void

    var body: some View {
        VStack(spacing: 18) {
            iconBadge
            VStack(spacing: 6) {
                Text("All your games, in one place")
                    .font(.title.bold())
                    .foregroundStyle(theme.textPrimary)
                Text("Drag ROMs anywhere in this window, or add them manually.")
                    .foregroundStyle(theme.textSecondary)
            }
            consoleChips
            Button(action: onAdd) {
                Label("Add Games…", systemImage: "plus")
                    .font(.headline)
                    .padding(.horizontal, 8)
            }
            .buttonStyle(.borderedProminent)
            .controlSize(.large)
        }
        .padding(48)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    private var iconBadge: some View {
        Image(systemName: "square.stack.3d.up.fill")
            .font(.system(size: 44, weight: .semibold))
            .foregroundStyle(.white)
            .frame(width: 96, height: 96)
            .background(theme.accentGradient, in: RoundedRectangle(cornerRadius: 24, style: .continuous))
            .shadow(color: theme.shadow, radius: 16, y: 8)
    }

    private var consoleChips: some View {
        HStack(spacing: 8) {
            ForEach(["GB", "GBC", "GBA", "DS", "3DS", "GameCube"], id: \.self) { label in
                Text(label)
                    .font(.system(size: 11, weight: .bold))
                    .foregroundStyle(theme.accentStrong)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 4)
                    .background(theme.accentSoft, in: Capsule())
                    .overlay(Capsule().strokeBorder(theme.border, lineWidth: 1))
            }
        }
    }
}
