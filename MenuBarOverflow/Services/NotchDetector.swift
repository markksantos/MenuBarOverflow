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

        // auxiliaryTopRightArea is non-nil on notched MacBooks
        if let auxRight = screen.auxiliaryTopRightArea,
           let auxLeft = screen.auxiliaryTopLeftArea {
            // The notch sits between the left safe area's right edge and the right safe area's left edge
            // These rects are in screen coordinates (origin bottom-left), convert to CG (top-left)
            let notchLeft = auxLeft.maxX + frame.origin.x
            let notchRight = auxRight.origin.x + frame.origin.x
            let notchWidth = notchRight - notchLeft
            let menuBarHeight = frame.maxY - visibleFrame.maxY

            // CG coordinates: top-left origin
            let notchRect = CGRect(
                x: notchLeft,
                y: 0,
                width: notchWidth,
                height: menuBarHeight
            )
            return NotchInfo(hasNotch: true, notchRect: notchRect)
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
