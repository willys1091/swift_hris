import SwiftUI

struct AccountLegalContent: View {
    let lastUpdated: String
    let sections: [AccountLegalSection]

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                updatedChip
                ForEach(sections.indices, id: \.self) { index in
                    sectionView(sections[index])
                        .padding(.top, index == 0 ? 20 : 24)
                }
                Spacer().frame(height: 16)
            }
            .padding(16)
        }
        .background(AppColors.background)
    }

    private var updatedChip: some View {
        HStack(spacing: 10) {
            Image(systemName: "clock.arrow.circlepath")
                .appFont(18)
                .foregroundStyle(AppColors.primary.opacity(0.7))
            Text(L10n.AccountScreens.lastUpdated(lastUpdated))
                .appFont(13, weight: .semibold)
                .foregroundStyle(AppColors.primaryText)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
        .background(AppColors.primary.opacity(0.08), in: RoundedRectangle(cornerRadius: 12))
    }

    private func sectionView(_ section: AccountLegalSection) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(section.title)
                .appFont(16, weight: .bold)
                .foregroundStyle(AppColors.textTitle)
            Text(section.body)
                .appFont(14)
                .foregroundStyle(AppColors.textBody)
                .lineSpacing(6)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}
