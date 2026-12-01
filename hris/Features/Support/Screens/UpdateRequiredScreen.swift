import SwiftUI

struct UpdateRequiredScreen: View {
    let payload: AppVersionPayload
    let currentVersion: String

    @Environment(\.openURL) private var openURL
    @State private var showSnackbar = false

    private var storeUrl: String { payload.iosUrl }

    private var notesText: String {
        payload.notes.isEmpty
            ? L10n.Support.updateOutdatedNotes
            : payload.notes
    }

    var body: some View {
        ZStack {
            background
            content
        }
        .navigationBarBackButtonHidden(true)
        .interactiveDismissDisabled()
        .customSnackbar(
            message: L10n.Support.cannotOpenUpdatePage,
            type: .error,
            isPresented: $showSnackbar
        )
    }

    private var background: some View {
        LinearGradient(
            stops: [
                .init(color: Color(hex: 0x7B68EE), location: 0),
                .init(color: Color(hex: 0x6A5ACD), location: 0.3),
                .init(color: Color(hex: 0x483D8B), location: 0.7),
                .init(color: Color(hex: 0x2E1A5C), location: 1)
            ],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
        .ignoresSafeArea()
    }

    private var content: some View {
        VStack(spacing: 0) {
            iconBadge
            Text(L10n.Support.updateRequiredTitle)
                .appFont(24, weight: .bold)
                .foregroundStyle(.white)
                .multilineTextAlignment(.center)
                .padding(.top, 28)
            Text(notesText)
                .appFont(15)
                .foregroundStyle(.white.opacity(0.85))
                .multilineTextAlignment(.center)
                .lineSpacing(6)
                .padding(.top, 12)
            Text(L10n.Support.versionInfo(currentVersion, payload.latestVersion))
                .appFont(12)
                .foregroundStyle(.white.opacity(0.6))
                .multilineTextAlignment(.center)
                .padding(.top, 8)
            updateButton
                .padding(.top, 36)
            exitButton
                .padding(.top, 14)
        }
        .padding(.horizontal, 28)
    }

    private var iconBadge: some View {
        ZStack {
            Circle()
                .fill(.white.opacity(0.12))
                .frame(width: 110, height: 110)
            Image(systemName: "arrow.down.app.fill")
                .appFont(56)
                .foregroundStyle(.white)
        }
    }

    private var updateButton: some View {
        Button(action: openStore) {
            HStack(spacing: 8) {
                Image(systemName: "arrow.down.circle.fill")
                    .appFont(18, weight: .bold)
                Text(L10n.Support.updateNow)
            }
            .appFont(16, weight: .bold)
            .foregroundStyle(Color(hex: 0x6A5ACD))
            .frame(maxWidth: .infinity)
            .padding(.vertical, 16)
            .background(.white, in: RoundedRectangle(cornerRadius: 14))
        }
        .buttonStyle(.pressable)
    }

    private var exitButton: some View {
        Button {
            exit(0)
        } label: {
            Text(L10n.Support.exitApp)
                .appFont(14)
                .foregroundStyle(.white.opacity(0.75))
        }
        .buttonStyle(.pressable)
    }

    private func openStore() {
        guard !storeUrl.isEmpty, let url = URL(string: storeUrl) else { return }
        openURL(url) { accepted in
            if !accepted { showSnackbar = true }
        }
    }
}
