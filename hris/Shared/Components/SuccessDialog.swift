import SwiftUI

struct SuccessDialog: View {
    var title = L10n.Core.successTitle
    var message = L10n.Core.successMessage
    var buttonText = L10n.Common.ok
    var onPressed: (() -> Void)? = nil
    let onDismiss: () -> Void

    @State private var iconScale = 0.5
    @State private var cardScale = 0.8
    @State private var contentOpacity = 0.0

    var body: some View {
        ZStack {
            Color.black.opacity(0.3)
                .ignoresSafeArea()
                // Ketuk di luar = sama dengan OK. Dulu hanya menutup dialog, sehingga
                // form yang sudah terkirim tetap terbuka dan bisa dikirim ulang.
                .onTapGesture(perform: acknowledge)
            card
                .padding(.horizontal, 24)
                .scaleEffect(cardScale)
                .opacity(contentOpacity)
        }
        .onAppear(perform: animateIn)
    }

    private func acknowledge() {
        onDismiss()
        onPressed?()
    }

    private func animateIn() {
        Haptics.success()
        withAnimation(.easeOut(duration: 0.3)) {
            cardScale = 1
            contentOpacity = 1
        }
        withAnimation(.spring(response: 0.55, dampingFraction: 0.5)) {
            iconScale = 1
        }
    }

    private var card: some View {
        VStack(spacing: 0) {
            checkIcon
            Text(title)
                .appFont(22, weight: .bold)
                .foregroundStyle(AppColors.textTitle)
                .padding(.top, 24)
            Text(message)
                .appFont(14)
                .foregroundStyle(AppColors.textBody)
                .multilineTextAlignment(.center)
                .lineSpacing(4)
                .padding(.top, 12)
            okButton
                .padding(.top, 28)
        }
        .padding(28)
        .background(glassBackground)
    }

    private var checkIcon: some View {
        ZStack {
            Circle()
                .fill(AppColors.quickRequest.opacity(0.1))
                .frame(width: 80, height: 80)
            Image(systemName: "checkmark.circle.fill")
                .appFont(50)
                .foregroundStyle(AppColors.quickRequest)
        }
        .scaleEffect(iconScale)
    }

    private var okButton: some View {
        Button(action: acknowledge) {
            Text(buttonText)
                .appFont(16, weight: .semibold)
                .foregroundStyle(AppColors.white)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 14)
                .background(AppColors.primary, in: RoundedRectangle(cornerRadius: 12))
        }
        .buttonStyle(.pressable)
    }

    private var glassBackground: some View {
        RoundedRectangle(cornerRadius: 24)
            .fill(AppColors.surface)
            .overlay(
                RoundedRectangle(cornerRadius: 24)
                    .stroke(AppColors.border, lineWidth: 1)
            )
    }
}

private struct SuccessDialogModifier: ViewModifier {
    @Binding var isPresented: Bool
    let title: String
    let message: String
    let buttonText: String
    let onPressed: (() -> Void)?

    func body(content: Content) -> some View {
        content
            .overlay {
                if isPresented {
                    SuccessDialog(
                        title: title,
                        message: message,
                        buttonText: buttonText,
                        onPressed: onPressed,
                        onDismiss: { isPresented = false }
                    )
                    .transition(.opacity)
                }
            }
            .animation(.easeOut(duration: 0.25), value: isPresented)
    }
}

extension View {
    func successDialog(
        isPresented: Binding<Bool>,
        title: String = L10n.Core.successTitle,
        message: String = L10n.Core.successMessage,
        buttonText: String = L10n.Common.ok,
        onPressed: (() -> Void)? = nil
    ) -> some View {
        modifier(
            SuccessDialogModifier(
                isPresented: isPresented,
                title: title,
                message: message,
                buttonText: buttonText,
                onPressed: onPressed
            )
        )
    }
}
