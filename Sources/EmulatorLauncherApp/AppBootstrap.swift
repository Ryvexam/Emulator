import SwiftUI
import EmulatorCores
import EmulatorServices
import EmulatorUI

/// Builds the service layer asynchronously at startup and publishes the result, keeping
/// failure handling out of the SwiftUI `App` value type.
@MainActor
final class AppBootstrap: ObservableObject {
    enum State {
        case loading
        case ready(AppEnvironment)
        case failed(String)
    }

    @Published private(set) var state: State = .loading

    init() {
        start()
    }

    func start() {
        state = .loading
        do {
            let paths = try AppPaths.standard()
            let launching = ExternalApplicationLauncher(locator: WorkspaceApplicationLocator())
            let services = try AppServices(paths: paths, launching: launching)
            state = .ready(AppEnvironment(services: services))
        } catch {
            let message = (error as? LocalizedError)?.errorDescription ?? error.localizedDescription
            state = .failed(message)
        }
    }
}

/// Shown when bootstrap fails; offers a retry.
struct BootstrapErrorView: View {
    let message: String
    let onRetry: () -> Void

    var body: some View {
        VStack(spacing: 14) {
            Image(systemName: "exclamationmark.triangle.fill")
                .font(.system(size: 44))
                .foregroundStyle(.orange)
            Text("Couldn’t start Emulator Launcher")
                .font(.title3.bold())
            Text(message)
                .multilineTextAlignment(.center)
                .foregroundStyle(.secondary)
            Button("Try Again", action: onRetry)
                .buttonStyle(.borderedProminent)
        }
        .padding(40)
    }
}
