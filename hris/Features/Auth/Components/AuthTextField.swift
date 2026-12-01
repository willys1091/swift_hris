import SwiftUI

struct AuthTextField: View {
    let hint: String
    let icon: String
    @Binding var text: String
    var isSecure = false
    var keyboardType: UIKeyboardType = .default
    var submitLabel: SubmitLabel = .next
    var errorMessage: String?
    var onSubmit: (() -> Void)?

    @State private var obscureText = true
    @FocusState private var isFocused: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            field
            if let errorMessage {
                Text(errorMessage)
                    .appFont(12)
                    .foregroundStyle(AppColors.red)
                    .padding(.leading, 16)
            }
        }
    }

    private var field: some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .appFont(18)
                .foregroundStyle(AppColors.grey)
            input
                .appFont(14)
                .keyboardType(keyboardType)
                .textInputAutocapitalization(.never)
                .autocorrectionDisabled()
                .submitLabel(submitLabel)
                .focused($isFocused)
                .onSubmit { onSubmit?() }
            if isSecure {
                visibilityToggle
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 14)
        .background(AppColors.surface, in: RoundedRectangle(cornerRadius: 12))
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .stroke(borderColor, lineWidth: borderWidth)
        )
        .contentShape(Rectangle())
        .onTapGesture { isFocused = true }
    }

    @ViewBuilder
    private var input: some View {
        if isSecure && obscureText {
            SecureField(hint, text: $text)
        } else {
            TextField(hint, text: $text)
        }
    }

    private var visibilityToggle: some View {
        Button {
            obscureText.toggle()
        } label: {
            Image(systemName: obscureText ? "eye.slash" : "eye")
                .appFont(18)
                .foregroundStyle(AppColors.grey)
        }
        .buttonStyle(.pressable)
    }

    private var borderColor: Color {
        if errorMessage != nil { return AppColors.red }
        if isFocused { return AppColors.primary }
        return AppColors.grey.opacity(0.3)
    }

    private var borderWidth: CGFloat {
        isFocused ? 1.5 : 1
    }
}
