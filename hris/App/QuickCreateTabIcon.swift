import UIKit

enum QuickCreateTabIcon {
    static let light = render(dark: false)
    static let dark = render(dark: true)

    private static let diameter: CGFloat = 44

    private static func color(_ hex: UInt32, alpha: CGFloat = 1) -> UIColor {
        UIColor(
            red: CGFloat((hex >> 16) & 0xFF) / 255,
            green: CGFloat((hex >> 8) & 0xFF) / 255,
            blue: CGFloat(hex & 0xFF) / 255,
            alpha: alpha
        )
    }

    private static func render(dark: Bool) -> UIImage {
        let size = CGSize(width: diameter, height: diameter)
        let format = UIGraphicsImageRendererFormat()
        format.scale = 3
        let image = UIGraphicsImageRenderer(size: size, format: format).image { context in
            let rect = CGRect(origin: .zero, size: size)
            let cg = context.cgContext
            let colors = dark
                ? [color(0x3F3290).cgColor, color(0x2E236C).cgColor, color(0x1D1548).cgColor]
                : [color(0x4A3AA6).cgColor, color(0x36287F).cgColor, color(0x221858).cgColor]
            cg.addEllipse(in: rect)
            cg.clip()
            if let gradient = CGGradient(colorsSpace: CGColorSpaceCreateDeviceRGB(), colors: colors as CFArray, locations: [0, 0.5, 1]) {
                cg.drawLinearGradient(gradient, start: .zero, end: CGPoint(x: size.width, y: size.height), options: [])
            }
            cg.resetClip()
            color(0xFFFFFF, alpha: dark ? 0.14 : 0.22).setStroke()
            let ring = UIBezierPath(ovalIn: rect.insetBy(dx: 0.5, dy: 0.5))
            ring.lineWidth = 1
            ring.stroke()
            let config = UIImage.SymbolConfiguration(pointSize: 20, weight: .bold)
            if let plus = UIImage(systemName: "plus", withConfiguration: config)?.withTintColor(.white, renderingMode: .alwaysOriginal) {
                let glyph = plus.size
                plus.draw(in: CGRect(x: (size.width - glyph.width) / 2, y: (size.height - glyph.height) / 2, width: glyph.width, height: glyph.height))
            }
        }
        guard let cgImage = image.cgImage else { return image.withRenderingMode(.alwaysOriginal) }
        return UIImage(cgImage: cgImage, scale: format.scale, orientation: .up).withRenderingMode(.alwaysOriginal)
    }
}
