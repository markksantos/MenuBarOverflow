import SwiftUI

final class AppDelegate: NSObject, NSApplicationDelegate {
    private var statusItem: NSStatusItem!
    private var popover: NSPopover!
    private var eventMonitor: EventMonitor?

    let appState = AppState()
    lazy var permissionService = PermissionService()
    lazy var menuBarScanner = MenuBarScanner()
    lazy var clickForwarder = ClickForwarder()

    func applicationDidFinishLaunching(_ notification: Notification) {
        setupStatusItem()
        setupPopover()
        setupEventMonitor()
        permissionService.checkAllPermissions(appState: appState)
    }

    private func setupStatusItem() {
        statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)
        if let button = statusItem.button {
            button.image = NSImage(systemSymbolName: "rectangle.grid.2x2", accessibilityDescription: "MenuBarOverflow")
            button.action = #selector(togglePopover)
            button.target = self
        }
    }

    private func setupPopover() {
        popover = NSPopover()
        popover.contentSize = NSSize(width: 340, height: 380)
        popover.behavior = .transient
        popover.contentViewController = NSHostingController(
            rootView: OverflowPanelView(
                appState: appState,
                onItemClick: { [weak self] item in
                    self?.handleItemClick(item)
                },
                onRefresh: { [weak self] in
                    self?.performScan()
                }
            )
        )
    }

    private func setupEventMonitor() {
        eventMonitor = EventMonitor(mask: [.leftMouseDown, .rightMouseDown]) { [weak self] _ in
            if let popover = self?.popover, popover.isShown {
                self?.closePopover()
            }
        }
    }

    @objc private func togglePopover() {
        if let popover = popover {
            if popover.isShown {
                closePopover()
            } else {
                showPopover()
            }
        }
    }

    private func showPopover() {
        if let button = statusItem.button {
            performScan()
            popover.show(relativeTo: button.bounds, of: button, preferredEdge: .minY)
            eventMonitor?.start()
        }
    }

    private func closePopover() {
        popover.performClose(nil)
        eventMonitor?.stop()
    }

    private func performScan() {
        guard appState.hasScreenRecordingPermission else { return }
        let items = menuBarScanner.scan()
        DispatchQueue.main.async {
            self.appState.menuBarItems = items
        }
    }

    private func handleItemClick(_ item: MenuBarItem) {
        closePopover()
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.15) {
            self.clickForwarder.click(item: item)
        }
    }
}
