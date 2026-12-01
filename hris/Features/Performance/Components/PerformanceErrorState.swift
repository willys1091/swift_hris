import SwiftUI

struct PerformanceErrorState: View {
    let message: String
    let retry: () async -> Void

    var body: some View {
        VStack(spacing: 0) {
            Image(systemName: "exclamationmark.circle")
                .appFont(48)
                .foregroundStyle(AppColors.red)
            Text(message)
                .appFont(14)
                .foregroundStyle(AppColors.textBody)
                .multilineTextAlignment(.center)
                .padding(.top, 12)
            Button {
                Task { await retry() }
            } label: {
                Label(L10n.Common.retry, systemImage: "arrow.clockwise")
                    .appFont(14, weight: .medium)
            }
            .buttonStyle(.borderedProminent)
            .tint(AppColors.primary)
            .padding(.top, 16)
        }
        .padding(24)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}

struct PerformanceSection<Content: View>: View {
    let title: String
    let icon: String
    var hint: String?
    private let content: Content

    init(_ title: String, icon: String, hint: String? = nil, @ViewBuilder content: () -> Content) {
        self.title = title
        self.icon = icon
        self.hint = hint
        self.content = content()
    }

    var body: some View {
        CustomCard(borderRadius: 16) {
            VStack(alignment: .leading, spacing: 14) {
                HStack(spacing: 2) {
                    Label {
                        Text(title)
                            .appFont(15, weight: .bold)
                            .foregroundStyle(AppColors.textTitle)
                    } icon: {
                        Image(systemName: icon)
                            .appFont(15, weight: .semibold)
                            .foregroundStyle(AppColors.primaryText)
                    }
                    .accessibilityAddTraits(.isHeader)
                    if let hint, !hint.isEmpty {
                        InfoHint(title: title, message: hint)
                    }
                }
                content
            }
            .padding(16)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
    }
}
