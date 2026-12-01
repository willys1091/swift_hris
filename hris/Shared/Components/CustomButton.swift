import SwiftUI

struct CustomButton: View {
    let label: String
    let action: (() -> Void)?
    var isLoading = false
    var color: Color? = nil
    var width: CGFloat? = nil
    var height: CGFloat = 50
    var icon: String? = nil

    private var isDisabled: Bool {
        isLoading || action == nil
    }

    var body: some View {
        Button {
            action?()
        } label: {
            buttonContent
                .frame(maxWidth: width == nil ? .infinity : nil)
                .frame(width: width)
                .frame(minHeight: height)
                .animation(.easeInOut(duration: 0.2), value: isLoading)
        }
        .buttonStyle(.borderedProminent)
        .buttonBorderShape(.roundedRectangle(radius: 10))
        .tint(color ?? AppColors.primary)
        .foregroundStyle(AppColors.white)
        .disabled(isDisabled)
    }

    @ViewBuilder
    private var buttonContent: some View {
        if isLoading {
            ProgressView()
                .tint(AppColors.white)
        } else if let icon {
            Image(systemName: icon)
                .appFont(22, weight: .medium)
        } else {
            Text(label)
                .font(AppTextStyles.button)
        }
    }
}
