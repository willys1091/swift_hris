import SwiftUI

struct EmptyStateRow: View {
    let icon: String
    let color: Color
    let title: String
    let hint: String

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .appFont(17, weight: .semibold)
                .foregroundStyle(color)
                .frame(width: 38, height: 38)
                .background(color.opacity(0.12), in: RoundedRectangle(cornerRadius: 11))
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .appFont(14, weight: .semibold)
                    .foregroundStyle(AppColors.textTitle)
                Text(hint)
                    .appFont(12)
                    .foregroundStyle(AppColors.textBody)
                    .fixedSize(horizontal: false, vertical: true)
            }
            Spacer(minLength: 0)
        }
        .padding(14)
        .accessibilityElement(children: .combine)
    }
}

struct EmptyStateView: View {
    let icon: String
    let color: Color
    let title: String
    let message: String

    @Environment(\.colorScheme) private var colorScheme

    var body: some View {
        VStack(spacing: 0) {
            Image(systemName: icon)
                .appFont(26, weight: .semibold)
                .foregroundStyle(color)
                .frame(width: 64, height: 64)
                .background(color.opacity(colorScheme == .dark ? 0.2 : 0.12), in: RoundedRectangle(cornerRadius: 18))
            Text(title)
                .appFont(16, weight: .bold)
                .foregroundStyle(AppColors.textTitle)
                .multilineTextAlignment(.center)
                .padding(.top, 16)
            Text(message)
                .appFont(13)
                .foregroundStyle(AppColors.textBody)
                .multilineTextAlignment(.center)
                .padding(.top, 6)
        }
        .padding(.horizontal, 40)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .accessibilityElement(children: .combine)
    }
}

struct HrisCardBackground: ViewModifier {
    var cornerRadius: CGFloat = 16

    func body(content: Content) -> some View {
        content
            .background(AppColors.surface, in: RoundedRectangle(cornerRadius: cornerRadius))
            .overlay(RoundedRectangle(cornerRadius: cornerRadius).stroke(AppColors.border, lineWidth: 1))
            .shadow(color: .black.opacity(0.03), radius: 10, x: 0, y: 3)
    }
}

extension View {
    func hrisCard(cornerRadius: CGFloat = 16) -> some View {
        modifier(HrisCardBackground(cornerRadius: cornerRadius))
    }
}
