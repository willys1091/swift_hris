import SwiftUI

/// Ukuran huruf yang ikut membesar mengikuti setelan Ukuran Teks di iOS.
///
/// Seluruh app sebelumnya memakai `.font(.system(size:))` yang nilainya mati,
/// sehingga Dynamic Type tidak berpengaruh sama sekali. `@ScaledMetric` di dalam
/// modifier ini membuat skalanya dibaca dari environment, jadi perubahan setelan
/// langsung memicu render ulang — bukan cuma dihitung sekali saat app dibuka.
private struct AppFontModifier: ViewModifier {
    @ScaledMetric(relativeTo: .body) private var scale: CGFloat = 1

    let size: CGFloat
    let weight: Font.Weight
    let design: Font.Design

    func body(content: Content) -> some View {
        content.font(.system(size: size * scale, weight: weight, design: design))
    }
}

extension View {
    func appFont(_ size: CGFloat, weight: Font.Weight = .regular, design: Font.Design = .default) -> some View {
        modifier(AppFontModifier(size: size, weight: weight, design: design))
    }
}
