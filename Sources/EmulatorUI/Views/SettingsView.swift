import SwiftUI
import EmulatorDomain
import EmulatorServices

/// The Settings window, split into General, Cores, Controls and About tabs.
public struct SettingsView: View {
    @ObservedObject var viewModel: SettingsViewModel

    public init(viewModel: SettingsViewModel) {
        _viewModel = ObservedObject(wrappedValue: viewModel)
    }

    public var body: some View {
        TabView {
            GeneralSettingsTab(viewModel: viewModel)
                .tabItem { Label("General", systemImage: "gear") }
            CoreSettingsTab(viewModel: viewModel)
                .tabItem { Label("Cores", systemImage: "cpu") }
            ControlsSettingsTab()
                .tabItem { Label("Controls", systemImage: "keyboard") }
            AboutTab()
                .tabItem { Label("About", systemImage: "info.circle") }
        }
        .frame(width: 520, height: 420)
        .alert(item: $viewModel.alert) { content in
            Alert(title: Text(content.title), message: Text(content.message), dismissButton: .default(Text("OK")))
        }
    }
}

// MARK: - General

private struct GeneralSettingsTab: View {
    @ObservedObject var viewModel: SettingsViewModel

    var body: some View {
        Form {
            Toggle("Launch games in fullscreen", isOn: binding(\.launchFullscreen))
            Toggle("Copy ROMs into library on import", isOn: binding(\.copyROMsOnImport))

            Picker("Appearance", selection: binding(\.appearance)) {
                ForEach(AppSettings.Appearance.allCases, id: \.self) { appearance in
                    Text(appearance.displayName).tag(appearance)
                }
            }

            Picker("Default sort", selection: binding(\.defaultSort)) {
                ForEach(LibrarySort.allCases) { sort in
                    Text(sort.displayName).tag(sort)
                }
            }

            VStack(alignment: .leading) {
                Text("Cover size: \(Int(viewModel.settings.coverSize)) pt")
                Slider(value: binding(\.coverSize), in: 100...260, step: 10)
            }
        }
        .padding(20)
    }

    private func binding<Value>(_ keyPath: WritableKeyPath<AppSettings, Value>) -> Binding<Value> {
        Binding(
            get: { viewModel.settings[keyPath: keyPath] },
            set: { newValue in viewModel.commit { $0[keyPath: keyPath] = newValue } }
        )
    }
}

// MARK: - Cores

private struct CoreSettingsTab: View {
    @ObservedObject var viewModel: SettingsViewModel

    var body: some View {
        Form {
            Section("Preferred core per console") {
                ForEach(Console.allCases) { console in
                    Picker(console.displayName, selection: coreBinding(for: console)) {
                        ForEach(viewModel.cores(for: console)) { core in
                            Text(core.name).tag(core.id)
                        }
                    }
                }
            }
            Section("Installed emulators") {
                ForEach(viewModel.coreAvailability) { row in
                    HStack {
                        Text(row.descriptor.name)
                        Spacer()
                        Label(
                            row.isInstalled ? "Installed" : "Not found",
                            systemImage: row.isInstalled ? "checkmark.circle.fill" : "xmark.circle"
                        )
                        .foregroundStyle(row.isInstalled ? .green : .secondary)
                        .labelStyle(.titleAndIcon)
                    }
                }
                Button("Re-check installed emulators") {
                    viewModel.refreshCoreAvailability()
                }
            }
        }
        .padding(20)
    }

    private func coreBinding(for console: Console) -> Binding<String> {
        Binding(
            get: { viewModel.preferredCoreID(for: console) },
            set: { viewModel.setPreferredCore($0, for: console) }
        )
    }
}

// MARK: - Controls

private struct ControlsSettingsTab: View {
    var body: some View {
        VStack(spacing: 12) {
            Image(systemName: "keyboard")
                .font(.system(size: 40))
                .foregroundStyle(.secondary)
            Text("Keyboard & Controller Mapping")
                .font(.headline)
            Text("""
            Default keyboard profiles are provided for each console family and stored \
            locally. Bindings are passed to the active emulator core; rebinding UI is \
            available per-profile in a future build.
            """)
            .multilineTextAlignment(.center)
            .foregroundStyle(.secondary)
            .padding(.horizontal)
        }
        .padding(20)
        .frame(maxHeight: .infinity)
    }
}

// MARK: - About

private struct AboutTab: View {
    var body: some View {
        VStack(spacing: 10) {
            Image(systemName: "gamecontroller.fill")
                .font(.system(size: 44))
                .foregroundStyle(Color.accentColor)
            Text("Emulator Launcher")
                .font(.title2.bold())
            Text("A native, modular macOS front-end for Nintendo handheld & console emulators.")
                .multilineTextAlignment(.center)
                .foregroundStyle(.secondary)
            Text("Cores: SameBoy · mGBA · melonDS · Lime3DS · Dolphin")
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .padding(24)
        .frame(maxHeight: .infinity)
    }
}
