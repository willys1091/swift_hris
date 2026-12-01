import SwiftUI

struct AccountStatTile: View {
    let label: String
    let value: String
    let icon: String

    var body: some View {
        HStack(spacing: 8) {
            Image(systemName: icon)
                .appFont(18)
                .foregroundStyle(AppColors.textBody)
            VStack(alignment: .leading, spacing: 0) {
                Text(label)
                    .appFont(10)
                    .foregroundStyle(AppColors.grey)
                Text(value)
                    .appFont(12, weight: .bold)
                    .foregroundStyle(AppColors.textTitle)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 8)
        .background(AppColors.background, in: RoundedRectangle(cornerRadius: 12))
    }
}
