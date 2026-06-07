import SwiftUI

/// Shown when the library has no games: a friendly prompt to drag in ROMs or add them.
struct EmptyLibraryView: View {
    let onAdd: () -> Void

    var body: some View {
        VStack(spacing: 16) {
            Image(systemName: "tray.and.arrow.down")
                .font(.system(size: 56, weight: .light))
                .foregroundStyle(.secondary)
            Text("Your library is empty")
                .font(.title2.bold())
            Text("Drag ROMs anywhere in this window, or add them manually.\nSupported: GB · GBC · GBA · DS · 3DS · GameCube")
                .multilineTextAlignment(.center)
                .foregroundStyle(.secondary)
            Button(action: onAdd) {
                Label("Add Games…", systemImage: "plus")
            }
            .buttonStyle(.borderedProminent)
            .controlSize(.large)
        }
        .padding(40)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}
