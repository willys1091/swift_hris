import SwiftUI

struct ContactSupportScreen: View {
    @State private var name = ""
    @State private var email = ""
    @State private var message = ""
    @State private var nameError: String?
    @State private var emailError: String?
    @State private var messageError: String?
    @State private var showSnackbar = false

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                Text(L10n.AccountScreens.contactInformation)
                    .appFont(18, weight: .bold)
                    .foregroundStyle(AppColors.textTitle)
                AccountGlassCard {
                    contactInfo
                }
                .padding(.top, 16)
                Text(L10n.AccountScreens.sendUsMessage)
                    .appFont(18, weight: .bold)
                    .foregroundStyle(AppColors.textTitle)
                    .padding(.top, 24)
                AccountGlassCard {
                    messageForm
                }
                .padding(.top, 16)
            }
            .padding(16)
        }
        .background(AppColors.background)
        .navigationTitle(L10n.AccountScreens.contactSupportTitle)
        .navigationBarTitleDisplayMode(.inline)
        .plainBackButton()
        .customSnackbar(message: L10n.AccountScreens.messageSent, type: .success, isPresented: $showSnackbar)
    }

    private var contactInfo: some View {
        VStack(spacing: 0) {
            contactItem(icon: "location.fill", label: L10n.AccountScreens.address, value: "Jl. HRIS Street No. 123, Jakarta, Indonesia")
            contactItem(icon: "envelope.fill", label: L10n.AccountScreens.email, value: "support@hris.com")
            contactItem(icon: "phone.fill", label: L10n.AccountScreens.phone, value: "+62 21 1234 5678")
        }
    }

    private func contactItem(icon: String, label: String, value: String) -> some View {
        HStack(spacing: 16) {
            Image(systemName: icon)
                .appFont(20)
                .foregroundStyle(AppColors.primaryText)
                .frame(width: 36, height: 36)
                .background(AppColors.primary.opacity(0.1), in: RoundedRectangle(cornerRadius: 8))
            VStack(alignment: .leading, spacing: 2) {
                Text(label)
                    .appFont(12)
                    .foregroundStyle(AppColors.grey)
                Text(value)
                    .appFont(14, weight: .medium)
                    .foregroundStyle(AppColors.textTitle)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(.bottom, 16)
    }

    private var messageForm: some View {
        VStack(alignment: .leading, spacing: 0) {
            inputField(label: L10n.AccountScreens.name, hint: L10n.AccountScreens.nameHint, text: $name, error: nameError)
            inputField(label: L10n.AccountScreens.email, hint: L10n.AccountScreens.emailHint, text: $email, error: emailError)
                .padding(.top, 16)
            inputField(label: L10n.AccountScreens.message, hint: L10n.AccountScreens.messageHint, text: $message, error: messageError, lines: 5)
                .padding(.top, 16)
            CustomButton(label: L10n.AccountScreens.sendMessage, action: submitForm)
                .padding(.top, 24)
        }
    }

    private func inputField(
        label: String,
        hint: String,
        text: Binding<String>,
        error: String?,
        lines: Int = 1
    ) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            CustomLabel(label: label)
            TextField(hint, text: text, axis: lines > 1 ? .vertical : .horizontal)
                .appFont(14)
                .lineLimit(lines, reservesSpace: lines > 1)
                .padding(.horizontal, 16)
                .padding(.vertical, 14)
                .background(AppColors.surface, in: RoundedRectangle(cornerRadius: 12))
                .overlay(
                    RoundedRectangle(cornerRadius: 12)
                        .stroke(error == nil ? AppColors.grey.opacity(0.3) : AppColors.red)
                )
            if let error {
                Text(error)
                    .appFont(12)
                    .foregroundStyle(AppColors.red)
            }
        }
    }

    private func submitForm() {
        nameError = name.isEmpty ? L10n.AccountScreens.required : nil
        emailError = email.isEmpty ? L10n.AccountScreens.required : nil
        messageError = message.isEmpty ? L10n.AccountScreens.required : nil
        guard nameError == nil, emailError == nil, messageError == nil else { return }
        name = ""
        email = ""
        message = ""
        showSnackbar = true
    }
}
