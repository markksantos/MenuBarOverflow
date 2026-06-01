import XCTest
@testable import MenuBarOverflow

final class AppStateTests: XCTestCase {

    private func makeItem(id: CGWindowID, name: String, hidden: Bool) -> MenuBarItem {
        MenuBarItem(
            id: id,
            ownerName: name,
            bundleID: nil,
            bounds: .zero,
            image: nil,
            axElement: nil,
            isHiddenByNotch: hidden
        )
    }

    @MainActor
    func testFilteredItemsReturnsAllWhenNotShowingHiddenOnly() {
        let state = AppState()
        state.menuBarItems = [
            makeItem(id: 1, name: "A", hidden: false),
            makeItem(id: 2, name: "B", hidden: true),
            makeItem(id: 3, name: "C", hidden: false),
        ]
        state.showHiddenOnly = false
        XCTAssertEqual(state.filteredItems.count, 3)
    }

    @MainActor
    func testFilteredItemsReturnsOnlyHiddenWhenToggled() {
        let state = AppState()
        state.menuBarItems = [
            makeItem(id: 1, name: "A", hidden: false),
            makeItem(id: 2, name: "B", hidden: true),
            makeItem(id: 3, name: "C", hidden: true),
        ]
        state.showHiddenOnly = true
        let filtered = state.filteredItems
        XCTAssertEqual(filtered.count, 2)
        XCTAssertTrue(filtered.allSatisfy { $0.isHiddenByNotch })
    }

    @MainActor
    func testHiddenCountCountsOnlyNotchHiddenItems() {
        let state = AppState()
        state.menuBarItems = [
            makeItem(id: 1, name: "A", hidden: false),
            makeItem(id: 2, name: "B", hidden: true),
            makeItem(id: 3, name: "C", hidden: true),
            makeItem(id: 4, name: "D", hidden: false),
        ]
        XCTAssertEqual(state.hiddenCount, 2)
    }

    @MainActor
    func testAllPermissionsGranted() {
        let state = AppState()
        state.hasAccessibilityPermission = true
        state.hasScreenRecordingPermission = false
        XCTAssertFalse(state.allPermissionsGranted)

        state.hasScreenRecordingPermission = true
        XCTAssertTrue(state.allPermissionsGranted)
    }
}
