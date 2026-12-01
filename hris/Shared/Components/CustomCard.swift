import SwiftUI

struct CustomCard<Content: View>: View {
    private let padding: EdgeInsets?
    private let borderRadius: CGFloat
    private let content: Content

    init(
        padding: EdgeInsets? = nil,
        borderRadius: CGFloat = 16,
        @ViewBuilder content: () -> Content
    ) {
        self.padding = padding
        self.borderRadius = borderRadius
        self.content = content()
    }

    var body: some View {
        content
            .padding(padding ?? EdgeInsets())
            .background(AppColors.surface)
            .clipShape(RoundedRectangle(cornerRadius: borderRadius))
            .overlay(
                RoundedRectangle(cornerRadius: borderRadius)
                    .stroke(AppColors.border, lineWidth: 1)
            )
            .shadow(color: .black.opacity(0.03), radius: 10, x: 0, y: 3)
    }
}
