import SwiftUI

struct MenuBarItemView: View {
    let item: MenuBarItem
    let onClick: () -> Void

    var body: some View {
        Button(action: onClick) {
            VStack(spacing: 2) {
                iconView
                    .frame(width: 32, height: 22)
                Text(item.ownerName)
                    .font(.system(size: 9))
                    .lineLimit(1)
                    .truncationMode(.tail)
                    .foregroundColor(.primary)
            }
            .frame(width: 48, height: 44)
            .padding(4)
            .background(
                RoundedRectangle(cornerRadius: 6)
                    .fill(Color.primary.opacity(0.05))
            )
            .overlay(
                RoundedRectangle(cornerRadius: 6)
                    .stroke(item.isHiddenByNotch ? Color.orange : Color.clear, lineWidth: 1.5)
            )
        }
        .buttonStyle(.plain)
        .help(item.ownerName)
    }

    @ViewBuilder
    private var iconView: some View {
        if let nsImage = item.image {
            Image(nsImage: nsImage)
                .resizable()
                .aspectRatio(contentMode: .fit)
        } else {
            Image(systemName: "questionmark.square")
                .foregroundColor(.secondary)
        }
    }
}
