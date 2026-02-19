import AppKit
import ApplicationServices

struct ClickForwarder {

    /// Forward a click to the real menu bar item.
    /// Tries AXPress first (cleaner), falls back to CGEvent synthetic click.
    func click(item: MenuBarItem) {
        if let ax = item.axElement, axPress(ax) {
            return
        }
        syntheticClick(at: item.bounds)
    }

    // MARK: - AXPress

    private func axPress(_ element: AXUIElement) -> Bool {
        let result = AXUIElementPerformAction(element, kAXPressAction as CFString)
        return result == .success
    }

    // MARK: - CGEvent Synthetic Click

    private func syntheticClick(at bounds: CGRect) {
        let clickPoint = CGPoint(
            x: bounds.midX,
            y: bounds.midY
        )

        guard let mouseDown = CGEvent(
            mouseEventSource: nil,
            mouseType: .leftMouseDown,
            mouseCursorPosition: clickPoint,
            mouseButton: .left
        ),
        let mouseUp = CGEvent(
            mouseEventSource: nil,
            mouseType: .leftMouseUp,
            mouseCursorPosition: clickPoint,
            mouseButton: .left
        ) else { return }

        mouseDown.post(tap: .cghidEventTap)
        usleep(50_000)  // 50ms between down and up
        mouseUp.post(tap: .cghidEventTap)
    }
}
