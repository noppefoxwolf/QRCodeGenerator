import Foundation
import CoreGraphics

public struct LinearGradientQRCodeBackground: QRCodeBackgroundDrawing {
    public let colors: [CGColor]
    public let start: CGPoint // unit coords (0...1)
    public let end: CGPoint   // unit coords (0...1)

    public init(colors: [CGColor], start: CGPoint, end: CGPoint) {
        self.colors = colors
        self.start = start
        self.end = end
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
        let startPt = CGPoint(x: rect.minX + rect.width * start.x, y: rect.minY + rect.height * start.y)
        let endPt = CGPoint(x: rect.minX + rect.width * end.x, y: rect.minY + rect.height * end.y)
        context.drawLinearGradient(gradient, start: startPt, end: endPt, options: [.drawsBeforeStartLocation, .drawsAfterEndLocation])
    }
}

