import Foundation
import CoreGraphics

/// Protocol for drawing QR code backgrounds
public protocol QRCodeBackgroundDrawing: Sendable {
    /// Draw the background into the given context and rect
    func drawBackground(in context: CGContext, rect: CGRect)
}

// MARK: - Factory helpers to mirror `.circle` style API

extension QRCodeBackgroundDrawing where Self == ColorQRCodeBackground {
    public static func color(_ color: CGColor) -> ColorQRCodeBackground { .init(color: color) }
}

extension QRCodeBackgroundDrawing where Self == LinearGradientQRCodeBackground {
    public static func linearGradient(colors: [CGColor], start: CGPoint, end: CGPoint) -> LinearGradientQRCodeBackground {
        .init(colors: colors, start: start, end: end)
    }
}

extension QRCodeBackgroundDrawing where Self == RadialGradientQRCodeBackground {
    public static func radialGradient(colors: [CGColor], center: CGPoint, radius: CGFloat) -> RadialGradientQRCodeBackground {
        .init(colors: colors, center: center, radius: radius)
    }
}

extension QRCodeBackgroundDrawing where Self == ImageQRCodeBackground {
    public static func image(_ image: CGImage, contentMode: ImageQRCodeBackground.ContentMode) -> ImageQRCodeBackground {
        .init(image: image, contentMode: contentMode)
    }
}

