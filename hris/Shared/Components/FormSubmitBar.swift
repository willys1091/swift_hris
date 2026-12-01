import SwiftUI

struct FormSubmitBar: View {
    let label: String
    var isLoading = false
    let action: () -> Void

    var body: some View {
        CustomButton(label: label, action: isLoading ? nil : action, isLoading: isLoading)
            .padding(EdgeInsets(top: 10, leading: 16, bottom: 8, trailing: 16))
            .background {
                AppColors.surface
                    .ignoresSafeArea(edges: [.bottom, .horizontal])
                    .shadow(color: .black.opacity(0.06), radius: 8, y: -2)
            }
    }
}

struct FieldErrorText: View {
    let message: String?

    var body: some View {
        if let message {
            Label(message, systemImage: "exclamationmark.circle.fill")
                .appFont(11, weight: .medium)
                .foregroundStyle(AppColors.red)
                .padding(.top, 6)
                .accessibilityLabel(message)
        }
    }
}

extension View {
    func errorOutline(_ error: Bool, cornerRadius: CGFloat = 12) -> some View {
        overlay {
            if error {
                RoundedRectangle(cornerRadius: cornerRadius)
                    .stroke(AppColors.red, lineWidth: 1.5)
            }
        }
    }

    func fieldOutline(error: Bool, cornerRadius: CGFloat = 12) -> some View {
        overlay(
            RoundedRectangle(cornerRadius: cornerRadius)
                .stroke(error ? AppColors.red : AppColors.grey.opacity(0.3), lineWidth: error ? 1.5 : 1)
        )
    }
}
