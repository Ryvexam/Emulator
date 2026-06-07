import SwiftUI
import UniformTypeIdentifiers
import EmulatorDomain

/// The main window: a three-column layout (sidebar · cover grid · detail inspector) with a
/// search field, sort control and drag-&-drop ROM import — the OpenEmu-inspired shell.
public struct RootView: View {
    @EnvironmentObject private var environment: AppEnvironment
    @ObservedObject private var library: LibraryViewModel
    @State private var isTargetedForDrop = false

    public init(library: LibraryViewModel) {
        _library = ObservedObject(wrappedValue: library)
    }

    public var body: some View {
        NavigationSplitView {
            SidebarView(viewModel: library)
                .frame(minWidth: 200)
        } content: {
            libraryColumn
        } detail: {
            detailColumn
        }
        .navigationTitle("Emulator Launcher")
        .toolbar { toolbarContent }
        .alert(item: $library.alert) { content in
            Alert(title: Text(content.title), message: Text(content.message), dismissButton: .default(Text("OK")))
        }
    }

    // MARK: - Columns

    @ViewBuilder
    private var libraryColumn: some View {
        ZStack {
            if library.isLibraryEmpty {
                EmptyLibraryView { addGames() }
            } else {
                LibraryGridView(viewModel: library, coverSize: environment.services.settings.settings.coverSize)
            }
            if isTargetedForDrop { dropOverlay }
            if library.isImporting { importingOverlay }
        }
        .frame(minWidth: 420)
        .onDrop(of: [.fileURL], isTargeted: $isTargetedForDrop, perform: handleDrop)
    }

    @ViewBuilder
    private var detailColumn: some View {
        if let game = library.selectedGame {
            GameDetailView(game: game, library: library, detail: environment.detail)
        } else {
            ContentUnavailableView(
                "No Game Selected",
                systemImage: "gamecontroller",
                description: Text("Select a game to see details and save states.")
            )
        }
    }

    // MARK: - Toolbar

    @ToolbarContentBuilder
    private var toolbarContent: some ToolbarContent {
        ToolbarItem(placement: .primaryAction) {
            Button(action: addGames) {
                Label("Add Games", systemImage: "plus")
            }
        }
        ToolbarItem(placement: .automatic) {
            sortMenu
        }
        ToolbarItem(placement: .automatic) {
            TextField("Search", text: $library.filter.searchText)
                .textFieldStyle(.roundedBorder)
                .frame(minWidth: 180)
        }
    }

    private var sortMenu: some View {
        Menu {
            Picker("Sort By", selection: $library.filter.sort) {
                ForEach(LibrarySort.allCases) { sort in
                    Text(sort.displayName).tag(sort)
                }
            }
            Toggle("Ascending", isOn: $library.filter.ascending)
        } label: {
            Label("Sort", systemImage: "arrow.up.arrow.down")
        }
    }

    // MARK: - Overlays

    private var dropOverlay: some View {
        RoundedRectangle(cornerRadius: 16)
            .strokeBorder(Color.accentColor, style: StrokeStyle(lineWidth: 3, dash: [10]))
            .background(Color.accentColor.opacity(0.08))
            .overlay {
                Label("Drop ROMs to Import", systemImage: "tray.and.arrow.down")
                    .font(.title2.bold())
                    .foregroundStyle(Color.accentColor)
            }
            .padding(24)
            .allowsHitTesting(false)
    }

    private var importingOverlay: some View {
        ProgressView("Importing…")
            .padding(24)
            .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 12))
    }

    // MARK: - Actions

    private func addGames() {
        #if canImport(AppKit)
        let urls = FilePicker.pickROMs()
        library.importFiles(at: urls)
        #endif
    }

    /// Resolves dropped file providers to URLs, then imports them.
    private func handleDrop(_ providers: [NSItemProvider]) -> Bool {
        let group = DispatchGroup()
        var urls: [URL] = []
        let lock = NSLock()

        for provider in providers where provider.hasItemConformingToTypeIdentifier(UTType.fileURL.identifier) {
            group.enter()
            _ = provider.loadObject(ofClass: URL.self) { url, _ in
                if let url {
                    lock.lock(); urls.append(url); lock.unlock()
                }
                group.leave()
            }
        }

        group.notify(queue: .main) {
            library.importFiles(at: urls)
        }
        return true
    }
}
