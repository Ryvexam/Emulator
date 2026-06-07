import SwiftUI
import EmulatorDomain
import EmulatorCores
import EmulatorServices
import EmulatorUI

/// Application entry point. Builds the service composition root once and injects it into
/// the SwiftUI environment. If bootstrap fails (e.g. unwritable Application Support), a
/// recoverable error screen is shown instead of crashing.
@main
struct EmulatorLauncherApp: App {
    @StateObject private var bootstrap = AppBootstrap()

    var body: some Scene {
        WindowGroup {
            content
                .frame(minWidth: 960, minHeight: 600)
        }
        .windowToolbarStyle(.unified)
        .commands { AppCommands() }

        Settings {
            settingsContent
        }
    }

    @MainActor @ViewBuilder
    private var content: some View {
        switch bootstrap.state {
        case .loading:
            ProgressView("Starting…")
        case .ready(let environment):
            RootView(library: environment.library)
                .environmentObject(environment)
                .environment(\.theme, .light)
                .tint(Theme.light.accent)
                .preferredColorScheme(environment.colorScheme)
        case .failed(let message):
            BootstrapErrorView(message: message) { bootstrap.start() }
        }
    }

    @MainActor @ViewBuilder
    private var settingsContent: some View {
        if case .ready(let environment) = bootstrap.state {
            SettingsView(viewModel: environment.settings)
                .environment(\.theme, .light)
                .tint(Theme.light.accent)
        } else {
            Text("Settings unavailable until the app finishes loading.")
                .padding()
        }
    }
}
