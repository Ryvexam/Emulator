import Foundation
import SwiftUI
import EmulatorServices

/// Top-level UI environment and composition root for the view layer.
///
/// Owns the service layer and the long-lived view models, constructed once on the main
/// actor at startup. Views receive these as `@ObservedObject`s rather than building
/// `@MainActor` view models inside their own inits (which would cross actor isolation).
@MainActor
public final class AppEnvironment: ObservableObject {
    public let services: AppServices
    public let library: LibraryViewModel
    public let detail: GameDetailViewModel
    public let settings: SettingsViewModel

    public init(services: AppServices) {
        self.services = services
        self.library = LibraryViewModel(services: services)
        self.detail = GameDetailViewModel(services: services)
        self.settings = SettingsViewModel(services: services)
    }

    /// Preferred color scheme derived from settings (`nil` follows the system).
    public var colorScheme: ColorScheme? {
        switch services.settings.settings.appearance {
        case .system: return nil
        case .light: return .light
        case .dark: return .dark
        }
    }
}
