import Foundation
import SwiftUI
import EmulatorDomain
import EmulatorCores
import EmulatorServices

/// Backs the Settings window: exposes editable settings, core availability and input
/// profiles, persisting each change immediately.
@MainActor
public final class SettingsViewModel: ObservableObject {
    @Published public var settings: AppSettings
    @Published public private(set) var coreAvailability: [CoreAvailabilityRow]
    @Published public var alert: AlertContent?

    private let services: AppServices

    public struct CoreAvailabilityRow: Identifiable {
        public let descriptor: EmulatorCoreDescriptor
        public let isInstalled: Bool
        public var id: String { descriptor.id }
    }

    public init(services: AppServices) {
        self.services = services
        self.settings = services.settings.settings
        self.coreAvailability = services.coreAvailability().map {
            CoreAvailabilityRow(descriptor: $0.descriptor, isInstalled: $0.isAvailable)
        }
    }

    /// Cores capable of running `console`, for the per-console picker.
    public func cores(for console: Console) -> [EmulatorCoreDescriptor] {
        services.registry.cores(for: console)
    }

    public func preferredCoreID(for console: Console) -> String {
        settings.preferredCoreID(for: console)
            ?? services.registry.cores(for: console).first?.id
            ?? ""
    }

    public func setPreferredCore(_ coreID: String, for console: Console) {
        commit { $0.setPreferredCore(coreID, for: console) }
    }

    public func commit(_ transform: (inout AppSettings) -> Void) {
        transform(&settings)
        do {
            try services.settings.update { $0 = settings }
        } catch {
            alert = .error(error)
        }
    }

    public func refreshCoreAvailability() {
        coreAvailability = services.coreAvailability().map {
            CoreAvailabilityRow(descriptor: $0.descriptor, isInstalled: $0.isAvailable)
        }
    }
}
