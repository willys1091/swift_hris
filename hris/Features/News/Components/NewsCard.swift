import SwiftUI

struct NewsCard: View {
    let item: NewsPayload
    let onTap: () -> Void

    var body: some View {
        Button(action: onTap) {
            CustomCard(padding: EdgeInsets(top: 16, leading: 16, bottom: 16, trailing: 16)) {
                cardContent
            }
        }
        .buttonStyle(.pressable)
    }

    private var cardContent: some View {
        VStack(alignment: .leading, spacing: 0) {
            topRow
            Text(item.title ?? L10n.News.noTitle)
                .appFont(16, weight: .bold)
                .foregroundStyle(AppColors.textTitle)
                .lineLimit(2)
                .multilineTextAlignment(.leading)
                .padding(.top, 10)
            Text(Self.stripHtml(item.description ?? ""))
                .appFont(13)
                .foregroundStyle(AppColors.textBody)
                .lineSpacing(5.2)
                .lineLimit(3)
                .multilineTextAlignment(.leading)
                .padding(.top, 8)
            readMore
                .padding(.top, 12)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var topRow: some View {
        HStack {
            Text(DateFormatters.simple(item.createdAt))
                .appFont(12)
                .foregroundStyle(AppColors.grey)
            Spacer()
            NewsCategoryBadge(type: item.newsType)
        }
    }

    private var readMore: some View {
        HStack(spacing: 4) {
            Text(L10n.News.readMore)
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

    static func stripHtml(_ text: String) -> String {
        text
            .replacingOccurrences(of: "<[^>]*>", with: " ", options: .regularExpression)
            .trimmingCharacters(in: .whitespacesAndNewlines)
    }
}
