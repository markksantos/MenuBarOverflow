import AppKit

struct NotchDetector {

    struct NotchInfo {
        let hasNotch: Bool
        let notchRect: CGRect  // In screen coordinates (top-left origin, CoreGraphics style)
    }

    /// Detect the notch region on the main screen.
    /// Uses `auxiliaryTopRightArea` (macOS 12+) to infer notch boundaries.
    static func detect() -> NotchInfo {
        guard let screen = NSScreen.main else {
            return NotchInfo(hasNotch: false, notchRect: .zero)
        }

        let frame = screen.frame
        let visibleFrame = screen.visibleFrame

        // `auxiliaryTopLeftArea` / `auxiliaryTopRightArea` are non-nil only on
        // notched displays. They are already expressed in global screen
        // coordinates (they include the screen's frame origin), so we must NOT
        // add `frame.origin.x` again — doing so would double-count the offset on
        // a non-primary display.
        if let auxRight = screen.auxiliaryTopRightArea,
           let auxLeft = screen.auxiliaryTopLeftArea {
            // The notch sits between the right edge of the left safe area and the
            // left edge of the right safe area.
            let notchLeft = auxLeft.maxX
            let notchRight = auxRight.minX
            let notchWidth = max(0, notchRight - notchLeft)

            // The menu bar occupies the strip between the full frame top and the
            // visible-frame top. CGWindowList bounds use a top-left origin, and
            // the menu bar is at the very top, so the notch rect spans y 0…height.
            let menuBarHeight = frame.maxY - visibleFrame.maxY

            let notchRect = CGRect(
                x: notchLeft,
                y: 0,
                width: notchWidth,
                height: menuBarHeight
            )
            return NotchInfo(hasNotch: notchWidth > 0, notchRect: notchRect)
        }

        return NotchInfo(hasNotch: false, notchRect: .zero)
    }

    /// Check if a menu bar item's bounds overlap the notch region.
    static func isHiddenByNotch(itemBounds: CGRect) -> Bool {
        let info = detect()
        guard info.hasNotch else { return false }
        return itemBounds.intersects(info.notchRect)
    }
}
