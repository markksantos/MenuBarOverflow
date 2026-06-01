import AppKit
import ApplicationServices

final class MenuBarScanner {

    /// CoreGraphics window layer used for menu bar status items
    /// (`kCGStatusWindowLevel`). Status item windows live on this layer.
    private static let statusItemWindowLayer = 25

    /// Scan all menu bar status items using CGWindowList.
    func scan() -> [MenuBarItem] {
        guard let windowList = CGWindowListCopyWindowInfo(
            [.optionOnScreenOnly, .excludeDesktopElements],
            kCGNullWindowID
        ) as? [[String: Any]] else {
            return []
        }

        let notchInfo = NotchDetector.detect()
        let menuBarHeight: CGFloat = NSStatusBar.system.thickness
        var items: [MenuBarItem] = []

        for entry in windowList {
            guard let layer = entry[kCGWindowLayer as String] as? Int,
                  layer == Self.statusItemWindowLayer else { continue }

            guard let boundsDict = entry[kCGWindowBounds as String] as? [String: CGFloat],
                  let x = boundsDict["X"],
                  let y = boundsDict["Y"],
                  let w = boundsDict["Width"],
                  let h = boundsDict["Height"] else { continue }

            let bounds = CGRect(x: x, y: y, width: w, height: h)

            // Filter: must sit in the menu bar strip and be sized like a status item.
            // Status items are short, anchored near the top, and a few-to-tens of
            // points wide. The width ceiling also rejects the full-width menu bar
            // background window that the window server draws at the same layer.
            guard bounds.height <= menuBarHeight + 4,
                  bounds.origin.y < menuBarHeight + 4,
                  bounds.width >= 8, bounds.width <= 150 else { continue }

            let windowID = entry[kCGWindowNumber as String] as? CGWindowID ?? 0
            let ownerName = entry[kCGWindowOwnerName as String] as? String ?? "Unknown"
            let ownerPID = entry[kCGWindowOwnerPID as String] as? pid_t

            // Skip our own status item
            if ownerPID == ProcessInfo.processInfo.processIdentifier { continue }

            // Belt-and-suspenders: also skip anything owned by the window server,
            // which draws the menu bar background and other chrome at this layer.
            if ownerName == "Window Server" || ownerName == "WindowServer" { continue }

            let bundleID = bundleIdentifier(for: ownerPID)
            let image = captureWindow(windowID: windowID)

            let isHidden: Bool
            if notchInfo.hasNotch {
                isHidden = bounds.intersects(notchInfo.notchRect)
            } else {
                isHidden = false
            }

            let axElement = findAXElement(pid: ownerPID, bounds: bounds)

            let item = MenuBarItem(
                id: windowID,
                ownerName: ownerName,
                bundleID: bundleID,
                bounds: bounds,
                image: image,
                axElement: axElement,
                isHiddenByNotch: isHidden
            )
            items.append(item)
        }

        // Sort by x position (left to right)
        items.sort { $0.bounds.origin.x < $1.bounds.origin.x }
        return items
    }

    // MARK: - Private

    private func captureWindow(windowID: CGWindowID) -> NSImage? {
        guard let cgImage = CGWindowListCreateImage(
            .null,
            .optionIncludingWindow,
            windowID,
            [.boundsIgnoreFraming, .bestResolution]
        ) else { return nil }

        let size = NSSize(
            width: CGFloat(cgImage.width) / 2.0,  // Retina → points
            height: CGFloat(cgImage.height) / 2.0
        )
        return NSImage(cgImage: cgImage, size: size)
    }

    private func bundleIdentifier(for pid: pid_t?) -> String? {
        guard let pid = pid else { return nil }
        return NSRunningApplication(processIdentifier: pid)?.bundleIdentifier
    }

    private func findAXElement(pid: pid_t?, bounds: CGRect) -> AXUIElement? {
        guard let pid = pid else { return nil }
        let app = AXUIElementCreateApplication(pid)

        // Try to find the menu bar extras
        var menuBar: CFTypeRef?
        let result = AXUIElementCopyAttributeValue(app, kAXExtrasMenuBarAttribute as CFString, &menuBar)
        guard result == .success, let bar = menuBar else { return nil }

        var children: CFTypeRef?
        let childResult = AXUIElementCopyAttributeValue(bar as! AXUIElement, kAXChildrenAttribute as CFString, &children)
        guard childResult == .success, let items = children as? [AXUIElement] else { return nil }

        // Match by position — find the AX element closest to the window bounds
        for item in items {
            var posValue: CFTypeRef?
            AXUIElementCopyAttributeValue(item, kAXPositionAttribute as CFString, &posValue)
            var sizeValue: CFTypeRef?
            AXUIElementCopyAttributeValue(item, kAXSizeAttribute as CFString, &sizeValue)

            if let posValue = posValue, let sizeValue = sizeValue {
                var point = CGPoint.zero
                var size = CGSize.zero
                AXValueGetValue(posValue as! AXValue, .cgPoint, &point)
                AXValueGetValue(sizeValue as! AXValue, .cgSize, &size)

                let axRect = CGRect(origin: point, size: size)
                // Close enough match (within 5 points)
                if abs(axRect.origin.x - bounds.origin.x) < 5 &&
                   abs(axRect.origin.y - bounds.origin.y) < 5 {
                    return item
                }
            }
        }

        return nil
    }
}
