import SwiftUI

enum SplashOutcome {
    case completed
    case updateRequired(AppVersionPayload, String)
}

private struct SplashTimeline {
    let reduceMotion: Bool
    let workDoneAt: Double?

    private var firstArc: Double { reduceMotion ? 0.1 : 0.35 }
    private var arcStep: Double { reduceMotion ? 0.04 : 0.09 }
    var arcLit: Double { reduceMotion ? 0.04 : 0.07 }
    private var hold: Double { reduceMotion ? 0.1 : 0.18 }

    func arcStart(_ index: Int) -> Double? {
        if index < 10 { return firstArc + Double(index) * arcStep }
        guard let done = workDoneAt else { return nil }
        let eleventh = max(firstArc + 10 * arcStep, done)
        if index == 10 { return eleventh }
        return max(firstArc + 11 * arcStep, eleventh + arcStep)
    }

    var finishAt: Double? {
        arcStart(11).map { $0 + arcLit + hold }
    }

    var pulseFrom: Double { firstArc + 9 * arcStep + arcLit }
}

struct SplashScreen: View {
    let onFinished: (SplashOutcome) -> Void

    @Environment(AppVersionViewModel.self) private var appVersionViewModel
    @Environment(ConfigViewModel.self) private var configViewModel
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    @State private var start = Date()
    @State private var workDoneAt: Double?

    private static let titleSize: CGFloat = 22

    private var appVersion: String {
        guard let version = Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String,
              !version.isEmpty else { return "" }
        return "v\(version)"
    }

    private var timeline: SplashTimeline {
        SplashTimeline(reduceMotion: reduceMotion, workDoneAt: workDoneAt)
    }

    var body: some View {
        GeometryReader { geo in
            let size = geo.size
            let center = CGPoint(x: size.width / 2, y: size.height / 2)
            TimelineView(.animation) { context in
                let t = max(0, context.date.timeIntervalSince(start))
                let fade = reduceMotion ? HrisGauge.segment(t, 0, 0.2) : 1
                let ring = reduceMotion ? fade : HrisGauge.easeOut(HrisGauge.segment(t, 0.15, 0.45))
                let disc = reduceMotion ? fade : HrisGauge.easeOut(HrisGauge.segment(t, 0, 0.35))
                let title = reduceMotion ? fade : HrisGauge.easeOut(HrisGauge.segment(t, 0.55, 0.95))
                let rule = reduceMotion ? fade : HrisGauge.easeOut(HrisGauge.segment(t, 0.75, 1.05))
                let label = reduceMotion ? fade : HrisGauge.easeOut(HrisGauge.segment(t, 0.8, 1.1))
                let version = reduceMotion ? fade : HrisGauge.segment(t, 0.9, 1.3)
                let grid = reduceMotion ? fade : HrisGauge.easeOut(HrisGauge.segment(t, 0.1, 0.9))

                ZStack(alignment: .topLeading) {
                    HrisGaugeBackdrop(opacity: reduceMotion ? fade : HrisGauge.segment(t, 0, 0.5))
                    Canvas { ctx, canvasSize in
                        paintGrid(&ctx, canvasSize, center, grid, radius: reduceMotion ? 560 : 31 + (560 - 31) * grid)
                    }
                    HrisGaugeRing(
                        arcs: arcs(at: t),
                        pulseIndex: workDoneAt == nil ? 9 : nil,
                        pulse: pulse(at: t),
                        opacity: ring,
                        scale: reduceMotion ? 1 : 0.94 + 0.06 * ring,
                        center: center
                    )
                    HrisGaugeDisc(scale: reduceMotion ? 1 : 0.85 + 0.15 * disc)
                        .opacity(disc)
                        .position(center)
                    Text("AGLIFT HRIS")
                        .appFont(Self.titleSize, weight: .bold)
                        .tracking((reduceMotion ? 0.36 : 0.62 - 0.26 * title) * Self.titleSize)
                        .foregroundStyle(.white)
                        .frame(width: size.width)
                        .opacity(title)
                        .position(x: center.x, y: center.y + 123)
                    Rectangle()
                        .fill(AppColors.heroGlow)
                        .frame(width: 24, height: 1.3)
                        .scaleEffect(x: rule, y: 1)
                        .opacity(rule)
                        .position(x: center.x, y: center.y + 149)
                    Text(L10n.Core.splashTagline.uppercased())
                        .appFont(11, weight: .semibold)
                        .tracking(2.6)
                        .foregroundStyle(AppColors.heroSoft.opacity(0.8))
                        .frame(width: size.width)
                        .opacity(label)
                        .position(x: center.x, y: center.y + 167 + (reduceMotion ? 0 : 5 * (1 - label)))
                    Text(appVersion)
                        .appFont(11, weight: .medium)
                        .tracking(0.9)
                        .foregroundStyle(.white.opacity(0.38))
                        .frame(width: size.width)
                        .opacity(version)
                        .position(x: center.x, y: size.height - geo.safeAreaInsets.bottom - 18)
                }
                .frame(width: size.width, height: size.height)
            }
        }
        .ignoresSafeArea()
        .background(HrisGauge.base.ignoresSafeArea())
        .statusBarHidden()
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("AGLIFT HRIS")
        .task { await checkVersionAndNavigate() }
    }

    private func arcs(at t: Double) -> [Double] {
        (0..<HrisGauge.segments).map { index in
            guard let begin = timeline.arcStart(index) else { return 0 }
            return HrisGauge.segment(t, begin, begin + timeline.arcLit)
        }
    }

    private func pulse(at t: Double) -> Double {
        guard workDoneAt == nil, !reduceMotion, t > timeline.pulseFrom else { return 1 }
        return 0.725 + 0.275 * cos(2 * Double.pi * (t - timeline.pulseFrom) / 1.2)
    }

    private func paintGrid(_ ctx: inout GraphicsContext, _ size: CGSize, _ center: CGPoint, _ amount: Double, radius: CGFloat) {
        guard amount > 0 else { return }
        let circle = CGRect(x: center.x - radius, y: center.y - radius, width: radius * 2, height: radius * 2)
        let bounds = circle.intersection(CGRect(origin: .zero, size: size))
        ctx.drawLayer { clipped in
            clipped.clip(to: Path(ellipseIn: circle))
            clipped.drawLayer { inner in
                paintLines(&inner, size, center, 24, Color.white.opacity(0.045))
                paintLines(&inner, size, center, 96, Color(hex: 0xC8BEFF, opacity: 0.11))
                inner.blendMode = .destinationIn
                inner.fill(Path(bounds), with: .radialGradient(
                    Gradient(stops: [
                        .init(color: .black.opacity(amount), location: 0),
                        .init(color: .black.opacity(amount), location: 103.0 / 319.0),
                        .init(color: .black.opacity(0), location: 1)
                    ]),
                    center: center,
                    startRadius: 0,
                    endRadius: 319
                ))
            }
        }
    }

    private func paintLines(_ ctx: inout GraphicsContext, _ size: CGSize, _ center: CGPoint, _ step: CGFloat, _ color: Color) {
        var path = Path()
        var n = Int(((-1 - center.x) / step).rounded(.down)) + 1
        while center.x + CGFloat(n) * step < size.width {
            path.addRect(CGRect(x: center.x + CGFloat(n) * step, y: 0, width: 1, height: size.height))
            n += 1
        }
        n = Int(((-1 - center.y) / step).rounded(.down)) + 1
        while center.y + CGFloat(n) * step < size.height {
            path.addRect(CGRect(x: 0, y: center.y + CGFloat(n) * step, width: size.width, height: 1))
            n += 1
        }
        ctx.fill(path, with: .color(color))
    }

    private func checkVersionAndNavigate() async {
        Task {
            await configViewModel.fetchConfig("selfie")
        }
        let decision = await appVersionViewModel.check()
        workDoneAt = max(0, Date().timeIntervalSince(start))
        if let finishAt = timeline.finishAt {
            let wait = finishAt - Date().timeIntervalSince(start)
            if wait > 0 { try? await Task.sleep(for: .seconds(wait)) }
        }
        if decision.forceUpdate, let payload = decision.payload {
            onFinished(.updateRequired(payload, decision.currentVersion))
            return
        }
        onFinished(.completed)
    }
}
