import SwiftUI

enum SnackbarType {
    case success
    case error
    case warning
    case info

    var color: Color {
        switch self {
        case .success: AppColors.quickRequest
        case .error: AppColors.red
        case .warning: AppColors.orange
        case .info: AppColors.quickLog
        }
    }

    var icon: String {
        switch self {
        case .success: "checkmark.circle.fill"
        case .error: "exclamationmark.circle.fill"
        case .warning: "exclamationmark.triangle.fill"
        case .info: "info.circle.fill"
        }
    }
}

struct CustomSnackbar: View {
    let message: String
    var type: SnackbarType = .info

    var body: some View {
        HStack(spacing: 10) {
            Image(systemName: type.icon)
                .appFont(20)
            Text(message)
                .appFont(14, weight: .medium)
                .multilineTextAlignment(.leading)
            Spacer(minLength: 0)
        }
        .foregroundStyle(AppColors.white)
        .padding(.horizontal, 16)
        .padding(.vertical, 14)
        .background(type.color, in: RoundedRectangle(cornerRadius: 12))
        .shadow(color: .black.opacity(0.15), radius: 8, x: 0, y: 3)
        .padding(16)
    }
}

private struct CustomSnackbarModifier: ViewModifier {
    let message: String
    let type: SnackbarType
    @Binding var isPresented: Bool

    func body(content: Content) -> some View {
        content
            .overlay(alignment: .bottom) {
                if isPresented {
                    CustomSnackbar(message: message, type: type)
                        .transition(.move(edge: .bottom).combined(with: .opacity))
                        .task {
                            try? await Task.sleep(for: .seconds(3))
                            guard !Task.isCancelled else { return }
                            isPresented = false
                        }
                }
            }
            .animation(.easeInOut(duration: 0.25), value: isPresented)
    }
}

extension View {
    func customSnackbar(
        message: String,
        type: SnackbarType = .info,
        isPresented: Binding<Bool>
    ) -> some View {
        modifier(CustomSnackbarModifier(message: message, type: type, isPresented: isPresented))
    }
}
