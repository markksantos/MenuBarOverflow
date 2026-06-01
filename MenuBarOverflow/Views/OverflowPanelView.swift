import SwiftUI

struct OverflowPanelView: View {
    @ObservedObject var appState: AppState
    let onItemClick: (MenuBarItem) -> Void
    let onRefresh: () -> Void

    private let columns = [GridItem(.adaptive(minimum: 52), spacing: 8)]

    var body: some View {
        VStack(spacing: 0) {
            if !appState.hasAccessibilityPermission || !appState.hasScreenRecordingPermission {
                PermissionPromptView(appState: appState)
            } else {
                headerView
                Divider()
                gridView
                Divider()
                footerView
            }
        }
        .frame(width: 340, height: 380)
    }

    // MARK: - Header

    private var headerView: some View {
        HStack {
            Text("Menu Bar Items")
                .font(.headline)
            Spacer()
            if appState.hiddenCount > 0 {
                Toggle("Hidden Only", isOn: $appState.showHiddenOnly)
                    .toggleStyle(.switch)
                    .controlSize(.small)
            }
            Button(action: onRefresh) {
                Image(systemName: "arrow.clockwise")
            }
            .buttonStyle(.borderless)
            .help("Refresh")
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 8)
    }

    // MARK: - Grid

    private var gridView: some View {
        ScrollView {
            if appState.filteredItems.isEmpty {
                VStack(spacing: 8) {
                    Image(systemName: "menubar.rectangle")
                        .font(.system(size: 32))
                        .foregroundColor(.secondary)
                    Text("No menu bar items found")
                        .foregroundColor(.secondary)
                        .font(.caption)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .padding(.top, 60)
            } else {
                LazyVGrid(columns: columns, spacing: 8) {
                    ForEach(appState.filteredItems) { item in
                        MenuBarItemView(item: item) {
                            onItemClick(item)
                        }
                    }
                }
                .padding(12)
            }
        }
    }

    // MARK: - Footer

    private var footerView: some View {
        HStack {
            let total = appState.menuBarItems.count
            let hidden = appState.hiddenCount
            if hidden > 0 {
                Text("\(total) items (\(hidden) hidden by notch)")
                    .font(.caption2)
                    .foregroundColor(.secondary)
            } else {
                Text("\(total) items")
                    .font(.caption2)
                    .foregroundColor(.secondary)
            }
            Spacer()
            optionsMenu
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 6)
    }

    private var optionsMenu: some View {
        Menu {
            Toggle("Launch at Login", isOn: $appState.launchAtLogin)
            Divider()
            Button("Quit MenuBarOverflow") {
                NSApplication.shared.terminate(nil)
            }
            .keyboardShortcut("q")
        } label: {
            Image(systemName: "ellipsis.circle")
        }
        .menuStyle(.borderlessButton)
        .menuIndicator(.hidden)
        .fixedSize()
        .help("Options")
    }
}
