import SwiftUI

struct ForgotPasswordScreen: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(AuthViewModel.self) private var authViewModel

    @State private var email = ""
    @State private var emailError: String?
    @State private var isLoading = false
    @State private var showToast = false
    @State private var toastMessage = ""
    @State private var toastType: SnackbarType = .success
    @State private var appeared = false

    var body: some View {
        ZStack {
            AppColors.background.ignoresSafeArea()
            ScrollView {
                card
                    .opacity(appeared ? 1 : 0)
                    .offset(y: appeared ? 0 : 32)
                    .padding(24)
            }
            .defaultScrollAnchor(.center)
            .scrollBounceBehavior(.basedOnSize)
        }
        .toolbar(.hidden, for: .navigationBar)
        .customSnackbar(message: toastMessage, type: toastType, isPresented: $showToast)
        .onAppear {
            withAnimation(.easeOut(duration: 0.8)) { appeared = true }
        }
    }

    private var card: some View {
        VStack(spacing: 0) {
            Image("logo")
                .resizable()
                .scaledToFit()
                .frame(width: 80, height: 80)
            Text(L10n.Auth.resetPassword)
                .appFont(22, weight: .bold)
                .foregroundStyle(AppColors.textTitle)
                .padding(.top, 20)
            Text(L10n.Auth.resetPasswordSubtitle)
                .font(AppTextStyles.body)
                .foregroundStyle(AppTextStyles.bodyColor)
                .multilineTextAlignment(.center)
                .padding(.top, 8)
            emailField
                .padding(.top, 28)
            resetButton
                .padding(.top, 20)
            backButton
                .padding(.top, 8)
        }
        .padding(30)
        .frame(maxWidth: .infinity)
        .background(glassBackground)
    }

    private var emailField: some View {
        AuthTextField(
            hint: L10n.Auth.emailHint,
            icon: "envelope",
            text: $email,
            keyboardType: .emailAddress,
            submitLabel: .done,
            errorMessage: emailError,
            onSubmit: handleReset
        )
        .onChange(of: email) { emailError = nil }
    }

    private var resetButton: some View {
        CustomButton(
            label: L10n.Auth.resetPassword,
            action: handleReset,
            isLoading: isLoading
        )
    }

    private var backButton: some View {
        Button {
            dismiss()
        } label: {
            Text(L10n.Auth.backToLogin)
                .appFont(14, weight: .semibold)
                .foregroundStyle(AppColors.primaryText)
        }
        .buttonStyle(.pressable)
    }

    private var glassBackground: some View {
        RoundedRectangle(cornerRadius: 24)
            .fill(.ultraThinMaterial)
            .overlay(
                RoundedRectangle(cornerRadius: 24)
                    .fill(
                        LinearGradient(
                            colors: [AppColors.glass(0.92), AppColors.glass(0.72)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
            )
            .overlay(
                RoundedRectangle(cornerRadius: 24)
                    .stroke(AppColors.glass(0.6), lineWidth: 1)
            )
            .shadow(color: .black.opacity(0.06), radius: 12, x: 0, y: 12)
    }

    private func handleReset() {
        let validation = email.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? L10n.Auth.emailRequired : nil
        emailError = validation
        guard validation == nil else { return }
        guard !isLoading else { return }
        Task {
            isLoading = true
            let message = await authViewModel.forgotPassword(
                email: email.trimmingCharacters(in: .whitespacesAndNewlines)
            )
            isLoading = false

            guard let message else {
                toastMessage = authViewModel.errorMessage ?? L10n.Auth.errorUnexpected
                toastType = .error
                showToast = true
                return
            }

            toastMessage = message
            toastType = .success
            showToast = true
            try? await Task.sleep(for: .seconds(1.2))
            dismiss()
        }
    }
}
