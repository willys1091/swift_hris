import SwiftUI
import UIKit

@Observable
final class QuickCreateFanState {
    private(set) var isPresented = false
    private(set) var isClosing = false
    private(set) var isSettled = false
    @ObservationIgnored private var openedAt = Date.distantPast
    @ObservationIgnored private var closedAt = Date.distantPast
    @ObservationIgnored private var closingFrom = 0.0
    @ObservationIgnored private var generation = 0

    private static let openDuration = 0.9
    private static let closeDuration = 0.22

    var isAnimating: Bool {
        isPresented && (isClosing || !isSettled)
    }

    func present() {
        guard !isPresented else { return }
        UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
        generation += 1
        let token = generation
        openedAt = Date()
        isClosing = false
        isSettled = false
        isPresented = true
        Task { [weak self] in
            try? await Task.sleep(for: .seconds(Self.openDuration))
            guard let self, self.generation == token else { return }
            self.isSettled = true
        }
    }

    func progress(at date: Date) -> Double {
        if isClosing {
            let x = HrisGauge.segment(date.timeIntervalSince(closedAt), 0, Self.closeDuration)
            return closingFrom * (1 - FanCurve.easeInCubic(x))
        }
        if isSettled { return 1 }
        return HrisGauge.segment(date.timeIntervalSince(openedAt), 0, Self.openDuration)
    }

    func dismiss(then completion: (() -> Void)? = nil) {
        guard isPresented, !isClosing else { return }
        let now = Date()
        closingFrom = progress(at: now)
        closedAt = now
        generation += 1
        let token = generation
        isClosing = true
        Task { [weak self] in
            try? await Task.sleep(for: .seconds(Self.closeDuration))
            guard let self, self.generation == token else { return }
            self.reset()
            completion?()
        }
    }

    func reset() {
        generation += 1
        isPresented = false
        isClosing = false
        isSettled = false
    }
}

struct QuickCreateFan: View {
    let state: QuickCreateFanState
    let routes: [QuickCreateRoute]
    let onSelect: (QuickCreateRoute) -> Void

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @AccessibilityFocusState private var focusedRoute: QuickCreateRoute?

    private static let circle: CGFloat = 46
    private static let itemWidth: CGFloat = 80
    private static let itemHeight: CGFloat = 96
    private static let screenMargin: CGFloat = 8
    private static let maxRadius: CGFloat = 184
    private static let barMiddle: CGFloat = 34
    private static let ringSegments = 9

    var body: some View {
        GeometryReader { outer in
            let insets = outer.safeAreaInsets
            GeometryReader { geo in
                let size = geo.size
                let width = size.width - insets.leading - insets.trailing
                let center = CGPoint(x: insets.leading + width / 2, y: size.height - insets.bottom - Self.barMiddle)
                let radius = min(Self.maxRadius, (width / 2 - Self.itemWidth / 2 - Self.screenMargin) / cos(25 * Double.pi / 180))
                TimelineView(.animation(minimumInterval: nil, paused: !state.isAnimating)) { context in
                    fan(t: state.progress(at: context.date), center: center, radius: radius)
                }
            }
            .ignoresSafeArea()
        }
        .ignoresSafeArea(.keyboard)
        .dynamicTypeSize(...DynamicTypeSize.xxLarge)
        .accessibilityElement(children: .contain)
        .accessibilityAddTraits(.isModal)
        .accessibilityAction(.escape) { state.dismiss() }
        .task {
            try? await Task.sleep(for: .milliseconds(200))
            focusedRoute = routes.first
        }
    }

    private func fan(t: Double, center: CGPoint, radius: CGFloat) -> some View {
        let fade = FanCurve.easeOut(HrisGauge.segment(t, 0, 0.3))
        let discScale = reduceMotion ? 1 : FanCurve.disc(HrisGauge.segment(t, 0, 0.45))
        let angles = Self.angles(routes.count)

        return ZStack(alignment: .topLeading) {
            Color.black
                .opacity(0.45 * fade)
                .contentShape(Rectangle())
                .onTapGesture { state.dismiss() }
                .accessibilityHidden(true)
            QuickCreateFanDisc(
                diameter: (radius + 46) * 2,
                ringRadius: radius + 30,
                separatorRadius: radius - 40,
                segments: (0..<Self.ringSegments).map { k in
                    reduceMotion ? 1 : HrisGauge.segment(t, 0.22 + Double(k) * 0.039, 0.42 + Double(k) * 0.039)
                }
            )
            .scaleEffect(max(discScale, 0.0001))
            .opacity(reduceMotion ? fade : 1)
            .position(center)
            .allowsHitTesting(false)
            .accessibilityHidden(true)
            ForEach(Array(routes.enumerated()), id: \.element) { index, route in
                item(route, index: index, angle: angles[index], t: t, fade: fade, center: center, radius: radius)
            }
            Button {
                state.dismiss()
            } label: {
                QuickCreateFanCloseButton()
            }
            .buttonStyle(QuickCreateFanPressStyle(anchor: .center))
            .opacity(reduceMotion ? fade : HrisGauge.segment(t, 0, 0.15))
            .position(center)
            .accessibilityLabel(L10n.Common.close)
            .accessibilitySortPriority(0)
        }
    }

    private func item(_ route: QuickCreateRoute, index: Int, angle: Double, t: Double, fade: Double, center: CGPoint, radius: CGFloat) -> some View {
        let delay = 0.11 + Double(index) * 0.05
        let p = reduceMotion ? 1 : FanCurve.fly(HrisGauge.segment(t, delay, delay + 0.55))
        let opacity = reduceMotion ? fade : FanCurve.easeOut(HrisGauge.segment(t, delay, delay + 0.2))
        let radians = angle * Double.pi / 180
        let anchor = UnitPoint(x: 0.5, y: Self.circle / 2 / Self.itemHeight)

        return Button {
            state.dismiss { onSelect(route) }
        } label: {
            QuickCreateFanAction(route: route, circle: Self.circle, width: Self.itemWidth, height: Self.itemHeight)
        }
        .buttonStyle(QuickCreateFanPressStyle(anchor: anchor))
        .scaleEffect(max(0.2 + 0.8 * p, 0.0001), anchor: anchor)
        .opacity(opacity)
        .position(
            x: center.x + radius * cos(radians) * p,
            y: center.y - radius * sin(radians) * p - Self.circle / 2 + Self.itemHeight / 2
        )
        .accessibilityLabel(route.title)
        .accessibilityFocused($focusedRoute, equals: route)
        .accessibilitySortPriority(Double(routes.count - index))
    }

    static func angles(_ count: Int) -> [Double] {
        if count == 4 { return [155, 110, 70, 25] }
        if count == 1 { return [90] }
        return (0..<count).map { 155 - Double($0) * 130 / Double(count - 1) }
    }
}

private extension QuickCreateRoute {
    var fanGradient: [Color] {
        switch self {
        case .attendanceRequest: [Color(hex: 0x4CD69A), Color(hex: 0x1E8A5A)]
        case .leave: [Color(hex: 0xFFA65C), Color(hex: 0xE0601A)]
        case .visit: [Color(hex: 0xF06A9A), Color(hex: 0xB8285F)]
        case .claim: [Color(hex: 0x33CFEA), Color(hex: 0x0786A3)]
        }
    }
}

private struct QuickCreateFanDisc: View {
    let diameter: CGFloat
    let ringRadius: CGFloat
    let separatorRadius: CGFloat
    let segments: [Double]

    @Environment(\.colorScheme) private var colorScheme

    private static let lit: [Color] = [
        Color(hex: 0x6A5ACD), Color(hex: 0x9387DE), Color(hex: 0xBDB3EE), Color(hex: 0xE6E0FF)
    ]

    var body: some View {
        Circle()
            .fill(LinearGradient(
                stops: [
                    .init(color: AppColors.heroTop, location: 0),
                    .init(color: AppColors.heroMid, location: 0.55),
                    .init(color: AppColors.heroBottom, location: 1)
                ],
                startPoint: UnitPoint(x: 0.325, y: 0),
                endPoint: UnitPoint(x: 0.675, y: 1)
            ))
            .shadow(color: Color(hex: 0x0E0830, opacity: 0.8), radius: 23, y: -12)
            .overlay {
                Circle().fill(RadialGradient(
                    colors: [
                        AppColors.heroGlow.opacity(colorScheme == .dark ? 0.3 : 0.45),
                        AppColors.heroGlow.opacity(0)
                    ],
                    center: UnitPoint(x: 0.7, y: 0.18),
                    startRadius: 0,
                    endRadius: 0.35 * diameter
                ))
            }
            .overlay {
                Canvas { ctx, size in
                    let center = CGPoint(x: size.width / 2, y: size.height / 2)
                    var separator = Path()
                    separator.addArc(center: center, radius: separatorRadius, startAngle: .degrees(-176), endAngle: .degrees(-4), clockwise: false)
                    ctx.stroke(separator, with: .color(Color(hex: 0xC8BEFF, opacity: 0.28 * segments[4])), style: StrokeStyle(lineWidth: 1, lineCap: .butt))
                    for k in segments.indices {
                        var arc = Path()
                        arc.addArc(center: center, radius: ringRadius, startAngle: .degrees(-178 + Double(k) * 20), endAngle: .degrees(-162 + Double(k) * 20), clockwise: false)
                        let color = k < Self.lit.count
                            ? Self.lit[k].opacity(segments[k])
                            : Color.white.opacity(0.18 * segments[k])
                        ctx.stroke(arc, with: .color(color), style: StrokeStyle(lineWidth: 6, lineCap: .butt))
                    }
                }
            }
            .frame(width: diameter, height: diameter)
    }
}

private struct QuickCreateFanAction: View {
    let route: QuickCreateRoute
    let circle: CGFloat
    let width: CGFloat
    let height: CGFloat

    var body: some View {
        let gradient = route.fanGradient
        VStack(spacing: 6) {
            Image(systemName: route.icon)
                .appFont(22, weight: .semibold)
                .foregroundStyle(.white)
                .frame(width: circle, height: circle)
                .background {
                    Circle()
                        .fill(LinearGradient(colors: gradient, startPoint: .topLeading, endPoint: .bottomTrailing))
                        .shadow(color: (gradient.last ?? .black).opacity(0.5), radius: 8, y: 5)
                        .shadow(color: .black.opacity(0.2), radius: 5, y: 3)
                }
                .overlay(Circle().strokeBorder(.white.opacity(0.16), lineWidth: 2))
            Text(route.title)
                .appFont(12, weight: .semibold)
                .foregroundStyle(.white)
                .multilineTextAlignment(.center)
                .lineLimit(2)
                .minimumScaleFactor(0.8)
                .shadow(color: .black.opacity(0.45), radius: 4, y: 1)
                .frame(width: width)
        }
        .frame(width: width, height: height, alignment: .top)
        .contentShape(Rectangle())
    }
}

private struct QuickCreateFanCloseButton: View {
    var body: some View {
        Image(systemName: "plus")
            .appFont(28, weight: .semibold)
            .foregroundStyle(.white)
            .rotationEffect(.degrees(45))
            .frame(width: 50, height: 50)
            .background {
                Circle()
                    .fill(LinearGradient(colors: [Color(hex: 0xFF6B6B), Color(hex: 0xD32F2F)], startPoint: .topLeading, endPoint: .bottomTrailing))
                    .shadow(color: Color(hex: 0xD32F2F, opacity: 0.55), radius: 10, y: 7)
            }
            .contentShape(Circle())
    }
}

private struct QuickCreateFanPressStyle: ButtonStyle {
    let anchor: UnitPoint

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.86 : 1, anchor: anchor)
            .animation(.easeOut(duration: 0.1), value: configuration.isPressed)
    }
}

private enum FanCurve {
    static func cubic(_ a: Double, _ b: Double, _ c: Double, _ d: Double, _ t: Double) -> Double {
        if t <= 0 { return 0 }
        if t >= 1 { return 1 }
        func evaluate(_ p1: Double, _ p2: Double, _ m: Double) -> Double {
            3 * p1 * (1 - m) * (1 - m) * m + 3 * p2 * (1 - m) * m * m + m * m * m
        }
        var start = 0.0
        var end = 1.0
        var midpoint = 0.5
        for _ in 0..<40 {
            midpoint = (start + end) / 2
            let estimate = evaluate(a, c, midpoint)
            if abs(t - estimate) < 0.001 { break }
            if estimate < t { start = midpoint } else { end = midpoint }
        }
        return evaluate(b, d, midpoint)
    }

    static func easeOut(_ t: Double) -> Double { cubic(0, 0, 0.58, 1, t) }
    static func easeInCubic(_ t: Double) -> Double { cubic(0.55, 0.055, 0.675, 0.19, t) }
    static func disc(_ t: Double) -> Double { cubic(0.2, 0.85, 0.25, 1, t) }
    static func fly(_ t: Double) -> Double { cubic(0.34, 1.45, 0.6, 1, t) }
}
