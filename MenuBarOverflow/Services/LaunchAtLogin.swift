import Foundation
import ServiceManagement
import os.log

/// Manages launch-at-login registration using `SMAppService` (macOS 13+).
///
/// `SMAppService.mainApp` registers the running app bundle as a login item.
/// The registration only persists for a *signed* bundle that lives in a
/// stable location (e.g. /Applications). For ad-hoc / unsigned debug builds
/// the call still succeeds but macOS may not honor it across reboots — that is
/// expected and documented in the README.
enum LaunchAtLogin {

    private static let log = Logger(subsystem: "com.menubaroverflow.app", category: "LaunchAtLogin")

    /// Whether the app is currently registered to launch at login.
    static var isEnabled: Bool {
        SMAppService.mainApp.status == .enabled
    }

    /// Register or unregister the app as a login item.
    /// - Returns: `true` if the operation succeeded.
    @discardableResult
    static func setEnabled(_ enabled: Bool) -> Bool {
        do {
            if enabled {
                // `register()` is a no-op (and does not throw) if already enabled.
                if SMAppService.mainApp.status != .enabled {
                    try SMAppService.mainApp.register()
                }
            } else {
                if SMAppService.mainApp.status == .enabled {
                    try SMAppService.mainApp.unregister()
                }
            }
            return true
        } catch {
            log.error("Failed to set launch-at-login=\(enabled, privacy: .public): \(error.localizedDescription, privacy: .public)")
            return false
        }
    }
}
