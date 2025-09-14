import Foundation
import CoreGraphics

/// A style structure for configuring QR code appearance
public struct QRCodeStyle: Sendable {
    /// QR code scale (multiplier per pixel)
    public let scale: Int
    /// Background color
    public let backgroundColor: CGColor
    /// Foreground color (QR code dot color)
    public let foregroundColor: CGColor
    /// Dot style
    public let dotStyle: any QRCodeDotDrawing
    /// Embedded image (optional)
    public let embeddedImage: CGImage?

    /// Initializes QRCodeStyle
    /// - Parameters:
    ///   - scale: QR code scale
    ///   - backgroundColor: Background color
    ///   - foregroundColor: Foreground color
    ///   - dotStyle: Dot style
    ///   - embeddedImage: Embedded image (optional)
    public init(scale: Int, backgroundColor: CGColor, foregroundColor: CGColor, dotStyle: any QRCodeDotDrawing, embeddedImage: CGImage?) {
        self.scale = scale
        self.backgroundColor = backgroundColor
        self.foregroundColor = foregroundColor
        self.dotStyle = dotStyle
        self.embeddedImage = embeddedImage
    }

    /// Default QRCodeStyle configuration
    public static var `default`: QRCodeStyle {
        QRCodeStyle(
            scale: 18,
            backgroundColor: CGColor(gray: 1, alpha: 1),
            foregroundColor: CGColor(gray: 0, alpha: 1),
            dotStyle: .rounded,
            embeddedImage: nil
        )
    }
}
