import SwiftUI

struct NewsCategoryBadge: View {
    let type: NewsType
    var label: String?

    var body: some View {
        Text(label ?? type.label)
            .appFont(11, weight: .bold)
            .foregroundStyle(type.ink)
            .padding(.horizontal, 10)
            .padding(.vertical, 4)
            .background(type.color.opacity(0.1), in: Capsule())
    }
}
