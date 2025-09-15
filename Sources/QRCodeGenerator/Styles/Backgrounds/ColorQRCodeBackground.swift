import Foundation
import CoreGraphics

public struct ColorQRCodeBackground: QRCodeBackgroundDrawing {
    public let color: CGColor
    public init(color: CGColor) { self.color = color }

    public func drawBackground(in context: CGContext, rect: CGRect) {
        // Skip if white to avoid unnecessary fills
        let white = CGColor(gray: 1, alpha: 1)
        if color == white { return }
        context.setFillColor(color)
        context.fill(rect)
    }
}

