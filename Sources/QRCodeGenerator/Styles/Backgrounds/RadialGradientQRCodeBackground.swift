import Foundation
import CoreGraphics

public struct RadialGradientQRCodeBackground: QRCodeBackgroundDrawing {
    public let colors: [CGColor]
    public let center: CGPoint // unit coords (0...1)
    public let radius: CGFloat // fraction of min(rect.width, rect.height)

    public init(colors: [CGColor], center: CGPoint, radius: CGFloat) {
        self.colors = colors
        self.center = center
        self.radius = radius
    }

    public func drawBackground(in context: CGContext, rect: CGRect) {
        guard !colors.isEmpty else { return }
        if colors.count == 1 {
            context.setFillColor(colors[0])
            context.fill(rect)
            return
        }
        guard let gradient = CGGradient(colorsSpace: CGColorSpaceCreateDeviceRGB(), colors: colors as CFArray, locations: nil) else {
            context.setFillColor(colors[0])
            context.fill(rect)
            return
        }
        let r = min(rect.width, rect.height) * radius
        let c = CGPoint(x: rect.minX + rect.width * center.x, y: rect.minY + rect.height * center.y)
        context.drawRadialGradient(gradient, startCenter: c, startRadius: 0, endCenter: c, endRadius: r, options: [.drawsBeforeStartLocation, .drawsAfterEndLocation])
    }
}

