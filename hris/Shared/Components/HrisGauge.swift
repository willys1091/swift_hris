import SwiftUI

enum HrisGauge {
    static let segments = 12
    static let radius: CGFloat = 71.5
    static let lineWidth: CGFloat = 6
    static let discRadius: CGFloat = 60
    static let logoSize: CGFloat = 76
    static let base = Color(hex: 0x1A1046)

    private static let idle = (r: 1.0, g: 1.0, b: 1.0, a: 0.13)
    private static let from = (r: 106.0, g: 90.0, b: 205.0)
    private static let to = (r: 230.0, g: 224.0, b: 255.0)

    static func color(_ index: Int, lit: Double, alpha: Double = 1) -> Color {
        let t = Double(index) / Double(segments - 1)
        let r = (from.r + (to.r - from.r) * t) / 255
        let g = (from.g + (to.g - from.g) * t) / 255
        let b = (from.b + (to.b - from.b) * t) / 255
        let k = min(max(lit, 0), 1)
        return Color(
            .sRGB,
            red: idle.r + (r - idle.r) * k,
            green: idle.g + (g - idle.g) * k,
            blue: idle.b + (b - idle.b) * k,
            opacity: (idle.a + (1 - idle.a) * k) * alpha
        )
    }

    static func easeOut(_ x: Double) -> Double {
        let c = min(max(x, 0), 1)
        return 1 - pow(1 - c, 3)
    }

    static func segment(_ t: Double, _ a: Double, _ b: Double) -> Double {
        min(max((t - a) / (b - a), 0), 1)
    }
}

struct HrisGaugeBackdrop: View {
    var glow: CGPoint?
    var glowScale: CGFloat = 1
    var opacity: Double = 1

    var body: some View {
        Canvas { ctx, size in
            let rect = Path(CGRect(origin: .zero, size: size))
            ctx.fill(rect, with: .color(HrisGauge.base))
            var layer = ctx
            layer.opacity = opacity
            layer.fill(rect, with: .linearGradient(
                Gradient(stops: [
                    .init(color: Color(hex: 0x4A3AA6, opacity: 0.95), location: 0),
                    .init(color: Color(hex: 0x2A1E6E, opacity: 0), location: 0.46),
                    .init(color: Color(hex: 0x0E0830, opacity: 0.9), location: 1)
                ]),
                startPoint: CGPoint(x: size.width / 2, y: 0),
                endPoint: CGPoint(x: size.width / 2, y: size.height)
            ))
            let center = glow ?? CGPoint(x: size.width / 2, y: size.height / 2)
            layer.fill(rect, with: .radialGradient(
                Gradient(stops: [
                    .init(color: Color(hex: 0x9D8FFF, opacity: 0.32), location: 0),
                    .init(color: Color(hex: 0x9D8FFF, opacity: 0.10), location: 0.565),
                    .init(color: Color(hex: 0x9D8FFF, opacity: 0), location: 1)
                ]),
                center: center,
                startRadius: 0,
                endRadius: 216 * glowScale
            ))
        }
    }
}

struct HrisGaugeRing: View {
    var arcs: [Double] = Array(repeating: 1, count: HrisGauge.segments)
    var pulseIndex: Int?
    var pulse: Double = 1
    var opacity: Double = 1
    var scale: CGFloat = 1
    var center: CGPoint?

    var body: some View {
        Canvas { ctx, size in
            guard opacity > 0 else { return }
            let point = center ?? CGPoint(x: size.width / 2, y: size.height / 2)
            var ring = ctx
            ring.translateBy(x: point.x, y: point.y)
            ring.scaleBy(x: scale, y: scale)
            for k in 0..<HrisGauge.segments {
                var arc = Path()
                arc.addArc(
                    center: .zero,
                    radius: HrisGauge.radius,
                    startAngle: .degrees(-87 + Double(k) * 30),
                    endAngle: .degrees(-63 + Double(k) * 30),
                    clockwise: false
                )
                let alpha = (k == pulseIndex ? pulse : 1) * opacity
                ring.stroke(
                    arc,
                    with: .color(HrisGauge.color(k, lit: arcs[k], alpha: alpha)),
                    style: StrokeStyle(lineWidth: HrisGauge.lineWidth, lineCap: .butt)
                )
            }
        }
        .allowsHitTesting(false)
    }
}

struct HrisGaugeDisc: View {
    var scale: CGFloat = 1
    var logoOpacity: Double = 1

    var body: some View {
        Circle()
            .fill(Color.white)
            .frame(width: HrisGauge.discRadius * 2 * scale, height: HrisGauge.discRadius * 2 * scale)
            .shadow(color: Color(hex: 0x0A0626, opacity: 0.42), radius: 14 * scale, y: 10 * scale)
            .overlay(Circle().stroke(Color.white.opacity(0.18), lineWidth: 1).padding(-1))
            .overlay {
                Image("logo")
                    .resizable()
                    .scaledToFit()
                    .frame(width: HrisGauge.logoSize * scale, height: HrisGauge.logoSize * scale)
                    .opacity(logoOpacity)
            }
            .accessibilityHidden(true)
    }
}
