import SwiftUI

final class AppState: ObservableObject {
    @Published var menuBarItems: [MenuBarItem] = []
    @Published var hasAccessibilityPermission = false
    @Published var hasScreenRecordingPermission = false
    @Published var showHiddenOnly = false

    /// Reflects the live `SMAppService` registration state. Toggling it
    /// registers/unregisters the login item and reverts on failure.
    @Published var launchAtLogin = false {
        didSet {
            guard launchAtLogin != oldValue else { return }
            let ok = LaunchAtLogin.setEnabled(launchAtLogin)
            if !ok {
                // Revert to the real OS state without retriggering didSet recursion.
                let actual = LaunchAtLogin.isEnabled
                if actual != launchAtLogin {
                    launchAtLogin = actual
                }
            }
        }
    }

    init() {
        // Seed from the actual OS registration so the UI matches reality.
        _launchAtLogin = Published(initialValue: LaunchAtLogin.isEnabled)
    }

    var filteredItems: [MenuBarItem] {
        if showHiddenOnly {
            return menuBarItems.filter { $0.isHiddenByNotch }
        }
        return menuBarItems
    }

    var hiddenCount: Int {
        menuBarItems.filter { $0.isHiddenByNotch }.count
    }

    var allPermissionsGranted: Bool {
        hasAccessibilityPermission && hasScreenRecordingPermission
    }
}
