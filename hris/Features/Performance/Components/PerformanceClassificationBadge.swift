import SwiftUI

struct PerformanceClassificationBadge: View {
    let classification: Int?
    let label: String?
    let colorHex: String?
    var fontSize: CGFloat = 11

    var body: some View {
        let color = PerformanceStyle.classificationColor(classification, hex: colorHex)
        Text(L10n.Performance.classification(classification, fallback: label))
            .appFont(fontSize, weight: .bold)
            .foregroundStyle(AppColors.white)
            .lineLimit(1)
            .minimumScaleFactor(0.8)
            .padding(.horizontal, 10)
            .padding(.vertical, 5)
            .background(color, in: Capsule())
    }
}
