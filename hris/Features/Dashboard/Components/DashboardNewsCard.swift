import SwiftUI

struct DashboardNewsCard: View {
    private let item: NewsPayload?
    private let isPlaceholder: Bool

    init(item: NewsPayload) {
        self.item = item
        isPlaceholder = false
    }

    private init() {
        item = nil
        isPlaceholder = true
    }

    static var placeholder: DashboardNewsCard { DashboardNewsCard() }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            topRow
            Text(title)
                .appFont(16, weight: .bold)
                .foregroundStyle(AppColors.textTitle)
                .lineLimit(2)
                .multilineTextAlignment(.leading)
                .padding(.top, 12)
            Text(desc)
                .appFont(13)
                .foregroundStyle(AppColors.textBody.opacity(0.85))
                .lineSpacing(6.5)
                .lineLimit(3)
                .multilineTextAlignment(.leading)
                .padding(.top, 8)
            readMore
                .padding(.top, 14)
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(cardBackground)
        .contentShape(RoundedRectangle(cornerRadius: 16))
    }

    private var title: String {
        isPlaceholder ? L10n.Common.loading : (item?.title ?? L10n.Dashboard.noTitle)
    }

    private var date: String {
        guard !isPlaceholder, let item else { return "..." }
        return Self.formattedDate(item.createdAt)
    }

    private var desc: String {
        guard !isPlaceholder, let item else { return L10n.Common.loading }
        return Self.cleanDescription(item.description)
    }

    private var topRow: some View {
        HStack {
            Text(date)
                .appFont(12)
                .foregroundStyle(AppColors.textBody.opacity(0.7))
            Spacer()
            NewsCategoryBadge(type: item?.newsType ?? .news)
        }
    }

    private var readMore: some View {
        HStack(spacing: 4) {
            Text(L10n.Dashboard.readMore)
                .appFont(12, weight: .semibold)
                .foregroundStyle(AppColors.primaryText)
            Image(systemName: "chevron.right")
                .appFont(10)
                .foregroundStyle(AppColors.primaryText)
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 6)
        .background(AppColors.primary.opacity(0.08), in: Capsule())
        .frame(maxWidth: .infinity, alignment: .trailing)
    }

    private var cardBackground: some View {
        RoundedRectangle(cornerRadius: 16)
            .fill(AppColors.surface)
            .overlay(
                RoundedRectangle(cornerRadius: 16)
                    .stroke(AppColors.border, lineWidth: 1)
            )
            .shadow(color: .black.opacity(0.03), radius: 10, x: 0, y: 3)
    }

    static func formattedDate(_ dateStr: String?) -> String {
        guard let dateStr, !dateStr.isEmpty else { return "" }
        guard let date = DateFormatters.parse(dateStr) else { return dateStr }
        dateFormatter.locale = Locale(identifier: L10n.localeIdentifier)
        return dateFormatter.string(from: date)
    }

    static func cleanDescription(_ description: String?) -> String {
        (description ?? "")
            .replacingOccurrences(of: "<[^>]*>", with: " ", options: .regularExpression)
            .trimmingCharacters(in: .whitespacesAndNewlines)
    }

    private static let dateFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: L10n.localeIdentifier)
        formatter.dateFormat = "dd MMM yyyy"
        return formatter
    }()
}
