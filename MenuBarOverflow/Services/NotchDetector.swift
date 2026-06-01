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
            // left edge of the right safe area. The menu bar occupies the strip
            // between the full frame top and the visible-frame top.
            return notchInfo(
                auxLeftMaxX: auxLeft.maxX,
                auxRightMinX: auxRight.minX,
                menuBarHeight: frame.maxY - visibleFrame.maxY
            )
        }

        return NotchInfo(hasNotch: false, notchRect: .zero)
    }

    /// Check if a menu bar item's bounds overlap the notch region.
    static func isHiddenByNotch(itemBounds: CGRect) -> Bool {
        let info = detect()
        guard info.hasNotch else { return false }
        return itemBounds.intersects(info.notchRect)
    }

    // MARK: - Pure geometry (testable without a real screen)

    /// Compute the notch rectangle from raw screen geometry. Pulled out of
    /// `detect()` so it can be unit-tested without an attached display.
    ///
    /// - Parameters:
    ///   - auxLeftMaxX: right edge of the unobscured top-left area (global X).
    ///   - auxRightMinX: left edge of the unobscured top-right area (global X).
    ///   - menuBarHeight: height of the menu bar strip in points.
    /// - Returns: a `NotchInfo`; `hasNotch` is false when the width is non-positive.
    static func notchInfo(auxLeftMaxX: CGFloat,
                          auxRightMinX: CGFloat,
                          menuBarHeight: CGFloat) -> NotchInfo {
        let width = max(0, auxRightMinX - auxLeftMaxX)
        guard width > 0 else { return NotchInfo(hasNotch: false, notchRect: .zero) }
        let rect = CGRect(x: auxLeftMaxX, y: 0, width: width, height: menuBarHeight)
        return NotchInfo(hasNotch: true, notchRect: rect)
    }
}
