import AppKit

struct MenuBarItem: Identifiable {
    let id: CGWindowID
    let ownerName: String
    let bundleID: String?
    let bounds: CGRect
    let image: NSImage?
    let axElement: AXUIElement?
    let isHiddenByNotch: Bool
}
