import SwiftUI
import EmulatorDomain

/// Source-list sidebar: "All Games", "Favorites", then one row per console with a count
/// badge. Selection drives the library filter.
struct SidebarView: View {
    @ObservedObject var viewModel: LibraryViewModel

    var body: some View {
        List(selection: selectionBinding) {
            Section("Library") {
                row(.all, title: "All Games", symbol: "square.grid.2x2", count: viewModel.games.count)
                row(.favorites, title: "Favorites", symbol: "star", count: favoritesCount)
            }
            Section("Consoles") {
                ForEach(Console.allCases) { console in
                    row(
                        .console(console),
                        title: console.displayName,
                        symbol: console.symbolName,
                        count: viewModel.count(for: console)
                    )
                }
            }
        }
        .listStyle(.sidebar)
    }

    private var favoritesCount: Int {
        viewModel.games.lazy.filter(\.isFavorite).count
    }

    private func row(_ item: SidebarItem, title: String, symbol: String, count: Int) -> some View {
        Label {
            HStack {
                Text(title)
                Spacer()
                Text("\(count)")
                    .font(.caption.monospacedDigit())
                    .foregroundStyle(.secondary)
            }
        } icon: {
            Image(systemName: symbol)
        }
        .tag(item)
    }

    /// Maps the sidebar selection to the view model's filter (console + favorites flag).
    private var selectionBinding: Binding<SidebarItem?> {
        Binding(
            get: {
                if viewModel.filter.favoritesOnly { return .favorites }
                if let console = viewModel.filter.console { return .console(console) }
                return .all
            },
            set: { item in
                guard let item else { return }
                switch item {
                case .all:
                    viewModel.filter.favoritesOnly = false
                    viewModel.selectConsole(nil)
                case .favorites:
                    viewModel.filter.favoritesOnly = true
                    viewModel.selectConsole(nil)
                case .console(let console):
                    viewModel.filter.favoritesOnly = false
                    viewModel.selectConsole(console)
                }
            }
        )
    }
}

/// Selectable items in the sidebar.
enum SidebarItem: Hashable {
    case all
    case favorites
    case console(Console)
}
