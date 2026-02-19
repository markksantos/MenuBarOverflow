import SwiftUI

final class AppState: ObservableObject {
    @Published var menuBarItems: [MenuBarItem] = []
    @Published var hasAccessibilityPermission = false
    @Published var hasScreenRecordingPermission = false
    @Published var showHiddenOnly = false

    var filteredItems: [MenuBarItem] {
        if showHiddenOnly {
            return menuBarItems.filter { $0.isHiddenByNotch }
        }
        return menuBarItems
    }

    var hiddenCount: Int {
        menuBarItems.filter { $0.isHiddenByNotch }.count
    }
}
