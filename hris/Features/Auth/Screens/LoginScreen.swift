import SwiftUI

struct LoginScreen: View {
    @Environment(AuthViewModel.self) private var authViewModel
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    @State private var email = ""
    @State private var password = ""
    @State private var emailError: String?
    @State private var passwordError: String?
    @State private var loginError: String?
    @State private var appeared = false

    private static let heroScale: CGFloat = 0.72

    private var appVersion: String? {
        guard let version = Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String,
              !version.isEmpty else { return nil }
        return "v\(version)"
    }

    var body: some View {
        GeometryReader { geo in
            let heroHeight = min(max(geo.size.height * 0.3, 190), 270)
            ZStack(alignment: .top) {
                VStack(spacing: 0) {
                    HrisGaugeBackdrop(
                        glow: CGPoint(x: geo.size.width / 2, y: geo.safeAreaInsets.top + heroHeight / 2 - 10),
                        glowScale: Self.heroScale
                    )
                    .frame(height: geo.safeAreaInsets.top + heroHeight + 40)
                    AppColors.background
                }
                .ignoresSafeArea()

                ScrollView {
                    VStack(spacing: 0) {
                        hero
                            .frame(height: heroHeight)
                        sheet
                            .frame(minHeight: max(0, geo.size.height - heroHeight), alignment: .top)
                            .overlay(alignment: .bottom) { versionLabel }
                            .background(
                                UnevenRoundedRectangle(topLeadingRadius: 30, topTrailingRadius: 30)
                                    .fill(AppColors.background)
                                    .shadow(color: Color(hex: 0x0A0626, opacity: 0.3), radius: 18, y: -8)
                                    .padding(.bottom, -120)
                            )
                            .offset(y: appeared || reduceMotion ? 0 : 60)
                            .opacity(appeared || reduceMotion ? 1 : 0)
                    }
                }
                .scrollBounceBehavior(.basedOnSize)
                .scrollIndicators(.hidden)
            }
        }
        .ignoresSafeArea(.container, edges: .horizontal)
        .navigationBarTitleDisplayMode(.inline)
        .toolbarBackground(.hidden, for: .navigationBar)
        .toolbarColorScheme(.dark, for: .navigationBar)
        .onChange(of: email) {
            emailError = nil
            loginError = nil
        }
        .onChange(of: password) {
            passwordError = nil
            loginError = nil
        }
        .onAppear {
            withAnimation(.easeOut(duration: 0.55)) { appeared = true }
        }
    }

    private var hero: some View {
        VStack(spacing: 12) {
            ZStack {
                HrisGaugeRing(scale: Self.heroScale)
                    .frame(width: 160, height: 160)
                HrisGaugeDisc(scale: Self.heroScale)
            }
            .frame(width: 120, height: 120)
            .scaleEffect(appeared || reduceMotion ? 1 : 0.92)
            Text("AGLIFT HRIS")
                .appFont(13, weight: .bold)
                .tracking(3.2)
                .foregroundStyle(AppColors.heroSoft)
                .opacity(appeared || reduceMotion ? 1 : 0)
        }
        .frame(maxWidth: .infinity)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("AGLIFT HRIS")
    }

    private var sheet: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(L10n.Auth.welcomeTitle)
                .appFont(24, weight: .bold)
                .foregroundStyle(AppColors.textTitle)
                .accessibilityAddTraits(.isHeader)
            Text(L10n.Auth.signInSubtitle)
                .font(AppTextStyles.body)
                .foregroundStyle(AppTextStyles.bodyColor)
                .padding(.top, 6)
            emailField
                .padding(.top, 28)
            passwordField
                .padding(.top, 16)
            forgotButton
                .padding(.top, 8)
            if let loginError {
                errorBanner(loginError)
                    .padding(.top, 12)
                    .transition(.opacity)
            }
            loginButton
                .padding(.top, 20)
        }
        .animation(.easeOut(duration: 0.2), value: loginError)
        .padding(EdgeInsets(top: 28, leading: 24, bottom: 48, trailing: 24))
        .frame(maxWidth: 480)
        .frame(maxWidth: .infinity)
    }

    @ViewBuilder
    private var versionLabel: some View {
        if let appVersion {
            Text(appVersion)
                .appFont(11)
                .tracking(0.2)
                .foregroundStyle(AppColors.grey)
                .padding(.bottom, 12)
        }
    }

    private var emailField: some View {
        AuthTextField(
            hint: L10n.Auth.emailHint,
            icon: "envelope",
            text: $email,
            keyboardType: .emailAddress,
            submitLabel: .next,
            errorMessage: emailError
        )
    }

    private var passwordField: some View {
        AuthTextField(
            hint: L10n.Auth.passwordHint,
            icon: "lock",
            text: $password,
            isSecure: true,
            submitLabel: .done,
            errorMessage: passwordError,
            onSubmit: handleLogin
        )
    }

    private var forgotButton: some View {
        NavigationLink {
            ForgotPasswordScreen()
        } label: {
            Text(L10n.Auth.forgotPassword)
                .appFont(14, weight: .semibold)
                .foregroundStyle(AppColors.primaryText)
        }
        .buttonStyle(.pressable)
        .frame(maxWidth: .infinity, alignment: .trailing)
    }

    private var loginButton: some View {
        CustomButton(
            label: L10n.Auth.login,
            action: handleLogin,
            isLoading: authViewModel.isLoading,
            height: 52
        )
        .shadow(color: AppColors.primary.opacity(0.28), radius: 10, y: 6)
    }

    private func errorBanner(_ message: String) -> some View {
        HStack(spacing: 10) {
            Image(systemName: "exclamationmark.circle")
                .appFont(17)
                .foregroundStyle(AppColors.red)
            Text(message)
                .appFont(13, weight: .medium)
                .foregroundStyle(AppColors.red)
                .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(12)
        .background(AppColors.red.opacity(0.08), in: RoundedRectangle(cornerRadius: 12))
        .overlay(RoundedRectangle(cornerRadius: 12).stroke(AppColors.red.opacity(0.24), lineWidth: 1))
        .accessibilityElement(children: .combine)
    }

    private func handleLogin() {
        let emailValidation = email.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? L10n.Auth.emailRequired : nil
        let passwordValidation = password.isEmpty ? L10n.Auth.passwordRequired : nil
        emailError = emailValidation
        passwordError = passwordValidation
        guard emailValidation == nil, passwordValidation == nil else { return }
        guard !authViewModel.isLoading else { return }
        loginError = nil
        Task {
            let success = await authViewModel.login(
                email: email.trimmingCharacters(in: .whitespacesAndNewlines),
                password: password
            )
            if !success {
                loginError = authViewModel.errorMessage ?? L10n.Auth.errorUnexpected
                UINotificationFeedbackGenerator().notificationOccurred(.error)
                AccessibilityNotification.Announcement(loginError ?? "").post()
            }
        }
    }
}
