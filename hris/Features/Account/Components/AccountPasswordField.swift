import SwiftUI

struct AccountPasswordField: View {
    let label: String
    @Binding var text: String
    var helperText: String?
    var errorMessage: String?

    @State private var obscured = true

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            CustomLabel(label: label)
            field
            if let errorMessage {
                Text(errorMessage)
                    .appFont(12)
                    .foregroundStyle(AppColors.red)
            } else if let helperText {
                Text(helperText)
                    .appFont(12)
                    .foregroundStyle(AppColors.grey)
            }
        }
    }

    private var field: some View {
        HStack(spacing: 12) {
            input
                .appFont(14)
                .textInputAutocapitalization(.never)
                .autocorrectionDisabled()
            Button {
                obscured.toggle()
            } label: {
                Image(systemName: obscured ? "eye.slash" : "eye")
                    .appFont(18)
                    .foregroundStyle(AppColors.grey)
            }
            .buttonStyle(.pressable)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 14)
        .background(AppColors.surface, in: RoundedRectangle(cornerRadius: 12))
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .stroke(errorMessage == nil ? AppColors.grey.opacity(0.3) : AppColors.red)
        )
    }

    @ViewBuilder
    private var input: some View {
        if obscured {
            SecureField("", text: $text)
        } else {
            TextField("", text: $text)
        }
    }
}
