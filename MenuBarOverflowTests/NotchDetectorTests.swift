import XCTest
@testable import MenuBarOverflow

final class NotchDetectorTests: XCTestCase {

    func testNotchInfoComputesRectBetweenAuxAreas() {
        let info = NotchDetector.notchInfo(
            auxLeftMaxX: 800,
            auxRightMinX: 1000,
            menuBarHeight: 24
        )
        XCTAssertTrue(info.hasNotch)
        XCTAssertEqual(info.notchRect, CGRect(x: 800, y: 0, width: 200, height: 24))
    }

    func testNotchInfoNoNotchWhenAuxAreasTouch() {
        let info = NotchDetector.notchInfo(
            auxLeftMaxX: 900,
            auxRightMinX: 900,
            menuBarHeight: 24
        )
        XCTAssertFalse(info.hasNotch)
        XCTAssertEqual(info.notchRect, .zero)
    }

    func testNotchInfoNoNotchWhenAuxAreasOverlap() {
        // Defensive: right area starts left of the left area's end → no notch.
        let info = NotchDetector.notchInfo(
            auxLeftMaxX: 1000,
            auxRightMinX: 800,
            menuBarHeight: 24
        )
        XCTAssertFalse(info.hasNotch)
    }

    func testItemIntersectingNotchRectIsHidden() {
        let info = NotchDetector.notchInfo(
            auxLeftMaxX: 800,
            auxRightMinX: 1000,
            menuBarHeight: 24
        )
        // A status item drawn at x=850 across the notch overlaps the notch rect.
        let item = CGRect(x: 850, y: 0, width: 30, height: 22)
        XCTAssertTrue(item.intersects(info.notchRect))

        // An item far to the left of the notch does not.
        let leftItem = CGRect(x: 100, y: 0, width: 30, height: 22)
        XCTAssertFalse(leftItem.intersects(info.notchRect))
    }
}
