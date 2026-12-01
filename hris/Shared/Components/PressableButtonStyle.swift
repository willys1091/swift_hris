import SwiftUI
import UIKit

/// Efek tekan universal untuk kartu/tile/baris yang bisa disentuh:
/// mengecil + meredup dengan pegas, disertai haptic ringan saat ditekan.
/// Pengganti langsung `.buttonStyle(.plain)` agar UI terasa responsif.
struct PressableButtonStyle: ButtonStyle {
    var scale: CGFloat = 0.96
    var haptic: Bool = true

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? scale : 1)
            .opacity(configuration.isPressed ? 0.85 : 1)
            .animation(.spring(response: 0.28, dampingFraction: 0.7), value: configuration.isPressed)
            .onChange(of: configuration.isPressed) { _, pressed in
                if pressed && haptic {
                    UIImpactFeedbackGenerator(style: .light).impactOccurred(intensity: 0.7)
                }
            }
    }
}

extension ButtonStyle where Self == PressableButtonStyle {
    /// Gaya tekan standar aplikasi (skala 0.96 + haptic ringan).
    static var pressable: PressableButtonStyle { PressableButtonStyle() }

    static func pressable(scale: CGFloat, haptic: Bool = true) -> PressableButtonStyle {
        PressableButtonStyle(scale: scale, haptic: haptic)
    }
}

enum Haptics {
    /// Getar sukses — dipakai saat aksi selesai (submit, approve, dsb.).
    static func success() {
        UINotificationFeedbackGenerator().notificationOccurred(.success)
    }

    /// Getar gagal.
    static func error() {
        UINotificationFeedbackGenerator().notificationOccurred(.error)
    }

    /// Getar peringatan — untuk penolakan validasi di sisi klien, yang bukan
    /// kegagalan server tapi tetap perlu terasa beda dari sukses.
    static func warning() {
        UINotificationFeedbackGenerator().notificationOccurred(.warning)
    }
}
