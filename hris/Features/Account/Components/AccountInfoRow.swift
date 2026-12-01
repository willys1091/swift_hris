import SwiftUI

struct AccountInfoRow: View {
    let icon: String
    let label: String
    let value: String
    var maxLines = 1

    var body: some View {
        HStack(alignment: .top, spacing: 16) {
            Image(systemName: icon)
                .appFont(18)
                .foregroundStyle(AppColors.primaryText)
                .frame(width: 36, height: 36)
                .background(AppColors.primary.opacity(0.08), in: RoundedRectangle(cornerRadius: 10))
            VStack(alignment: .leading, spacing: 4) {
                Text(label)
                    .appFont(11, weight: .semibold)
                    .tracking(0.5)
                    .foregroundStyle(AppColors.grey)
                Text(value)
                    .appFont(14, weight: .semibold)
                    .foregroundStyle(AppColors.textTitle)
                    .lineLimit(maxLines)
                    .truncationMode(.tail)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
        .overlay(alignment: .bottom) {
            Rectangle()
                .fill(AppColors.grey.opacity(0.1))
                .frame(height: 0.5)
        }
    }
}
