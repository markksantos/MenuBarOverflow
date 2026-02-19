import SwiftUI

struct PermissionPromptView: View {
    @ObservedObject var appState: AppState
    private let permissionService = PermissionService()

    var body: some View {
        VStack(spacing: 16) {
            Image(systemName: "lock.shield")
                .font(.system(size: 40))
                .foregroundColor(.accentColor)

            Text("Permissions Required")
                .font(.headline)

            Text("MenuBarOverflow needs the following permissions to discover and interact with your menu bar items.")
                .font(.caption)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 20)

            VStack(spacing: 12) {
                permissionRow(
                    title: "Accessibility",
                    description: "Click menu bar items on your behalf",
                    granted: appState.hasAccessibilityPermission,
                    action: {
                        permissionService.requestAccessibility()
                        // Recheck after a short delay
                        DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
                            permissionService.checkAllPermissions(appState: appState)
                        }
                    },
                    openSettings: permissionService.openAccessibilitySettings
                )

                permissionRow(
                    title: "Screen Recording",
                    description: "Capture menu bar item icons",
                    granted: appState.hasScreenRecordingPermission,
                    action: {
                        permissionService.requestScreenRecording()
                        DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
                            permissionService.checkAllPermissions(appState: appState)
                        }
                    },
                    openSettings: permissionService.openScreenRecordingSettings
                )
            }

            Button("Refresh Permission Status") {
                permissionService.checkAllPermissions(appState: appState)
            }
            .controlSize(.small)
            .padding(.top, 4)
        }
        .padding(20)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    private func permissionRow(
        title: String,
        description: String,
        granted: Bool,
        action: @escaping () -> Void,
        openSettings: @escaping () -> Void
    ) -> some View {
        HStack {
            VStack(alignment: .leading, spacing: 2) {
                HStack(spacing: 4) {
                    Image(systemName: granted ? "checkmark.circle.fill" : "xmark.circle.fill")
                        .foregroundColor(granted ? .green : .red)
                        .font(.caption)
                    Text(title)
                        .font(.caption)
                        .fontWeight(.medium)
                }
                Text(description)
                    .font(.caption2)
                    .foregroundColor(.secondary)
            }
            Spacer()
            if !granted {
                Button("Grant") { action() }
                    .controlSize(.small)
                Button("Settings") { openSettings() }
                    .controlSize(.small)
            }
        }
        .padding(8)
        .background(RoundedRectangle(cornerRadius: 6).fill(Color.primary.opacity(0.03)))
    }
}
