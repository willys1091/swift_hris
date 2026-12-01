import SwiftUI

struct HrisBrandMark: View {
    @Environment(\.colorScheme) private var colorScheme

    var body: some View {
        HStack(spacing: 8) {
            Image("logo")
                .resizable()
                .scaledToFit()
                .frame(width: 20, height: 20)
                .padding(6)
                .background(Color.white, in: Circle())
                .overlay(Circle().stroke(AppColors.border, lineWidth: 1))
                .shadow(color: Color(hex: 0x00284F).opacity(colorScheme == .dark ? 0.4 : 0.1), radius: 6, x: 0, y: 2)
            (Text("AGLIFT ").foregroundStyle(Color(light: 0x00386B, dark: 0xDCE6F5))
                + Text("HRIS").foregroundStyle(AppColors.primaryText))
                .appFont(18, weight: .heavy)
        }
        .fixedSize()
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(L10n.Dashboard.brand)
        .accessibilityAddTraits(.isHeader)
    }
}

struct HrisBellButton: View {
    @Environment(NotificationViewModel.self) private var notificationViewModel
    @Environment(\.colorScheme) private var colorScheme

    var body: some View {
        NavigationLink {
            NotificationScreen()
        } label: {
            Image(systemName: "bell.fill")
                .appFont(16, weight: .semibold)
                .foregroundStyle(AppColors.primaryText)
                .frame(width: 36, height: 36)
                .background(AppColors.primary.opacity(colorScheme == .dark ? 0.2 : 0.1), in: Circle())
                .overlay(alignment: .topTrailing) {
                    if notificationViewModel.hasUnread {
                        Circle()
                            .fill(Color(hex: 0xE53935))
                            .frame(width: 11, height: 11)
                            .overlay(Circle().stroke(AppColors.background, lineWidth: 2))
                            .offset(x: 1, y: -1)
                    }
                }
        }
        .accessibilityLabel(
            notificationViewModel.hasUnread
                ? L10n.Core.a11yNotificationsUnread
                : L10n.Core.a11yNotifications
        )
    }
}

extension View {
    func hrisRootToolbar() -> some View {
        self
            .navigationTitle("")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    HrisBrandMark()
                }
                .hidingSharedBackground()
                ToolbarItem(placement: .topBarTrailing) {
                    HrisBellButton()
                }
                .hidingSharedBackground()
            }
    }
}
