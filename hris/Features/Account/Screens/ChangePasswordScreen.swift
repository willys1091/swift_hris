import SwiftUI

struct ChangePasswordScreen: View {
    @Environment(AccountViewModel.self) private var viewModel
    @Environment(AuthViewModel.self) private var authViewModel

    @State private var currentPassword = ""
    @State private var newPassword = ""
    @State private var confirmPassword = ""
    @State private var currentError: String?
    @State private var newError: String?
    @State private var confirmError: String?
    @State private var snackbarMessage = ""
    @State private var snackbarType = SnackbarType.error
    @State private var showSnackbar = false

    var body: some View {
        ZStack {
            ScrollView {
                AccountGlassCard(padding: 24, cornerRadius: 20) {
                    formContent
                }
                .padding(20)
            }
            if viewModel.isLoading {
                ProgressView()
                    .controlSize(.large)
                    .tint(AppColors.primaryText)
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .background(.ultraThinMaterial)
            }
        }
        .background(AppColors.background)
        .navigationTitle(L10n.Account.changePassword)
        .navigationBarTitleDisplayMode(.inline)
        .plainBackButton()
        .customSnackbar(message: snackbarMessage, type: snackbarType, isPresented: $showSnackbar)
    }

    private var formContent: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(L10n.AccountScreens.passwordSecurityHint)
                .appFont(14)
                .foregroundStyle(AppColors.textBody)
            AccountPasswordField(
                label: L10n.AccountScreens.currentPasswordLabel,
                text: $currentPassword,
                errorMessage: currentError
            )
            .padding(.top, 24)
            AccountPasswordField(
                label: L10n.AccountScreens.newPasswordLabel,
                text: $newPassword,
                helperText: L10n.AccountScreens.passwordHelper,
                errorMessage: newError
            )
            .padding(.top, 16)
            AccountPasswordField(
                label: L10n.AccountScreens.confirmPasswordLabel,
                text: $confirmPassword,
                errorMessage: confirmError
            )
            .padding(.top, 16)
            CustomButton(
                label: L10n.AccountScreens.updatePassword,
                action: viewModel.isLoading ? nil : { handleUpdate() },
                isLoading: viewModel.isLoading
            )
            .padding(.top, 32)
        }
    }

    private func validate() -> Bool {
        currentError = currentPassword.isEmpty ? L10n.AccountScreens.required : nil
        if newPassword.isEmpty {
            newError = L10n.AccountScreens.required
        } else if newPassword.count < 8 {
            newError = L10n.AccountScreens.passwordMinLength
        } else {
            newError = nil
        }
        if confirmPassword.isEmpty {
            confirmError = L10n.AccountScreens.required
        } else if confirmPassword != newPassword {
            confirmError = L10n.AccountScreens.passwordsDoNotMatch
        } else {
            confirmError = nil
        }
        return currentError == nil && newError == nil && confirmError == nil
    }

    private func handleUpdate() {
        guard validate() else { return }
        Task {
            let success = await viewModel.changePassword(
                currentPassword: currentPassword,
                newPassword: newPassword,
                confirmPassword: confirmPassword
            )
            if success {
                currentPassword = ""
                newPassword = ""
                confirmPassword = ""
                snackbarMessage = L10n.AccountScreens.passwordUpdated
                snackbarType = .success
                showSnackbar = true
                try? await Task.sleep(for: .seconds(2))
                authViewModel.logout()
            } else {
                snackbarMessage = viewModel.errorMessage ?? L10n.AccountScreens.passwordUpdateFailed
                snackbarType = .error
                showSnackbar = true
            }
        }
    }
}
