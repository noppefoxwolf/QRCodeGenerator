import Foundation
import CoreGraphics

/// A style structure for configuring QR code appearance
public struct QRCodeStyle: Sendable {
    /// QR code scale (multiplier per pixel)
    public let scale: Int
    /// Background fill
    public let background: any QRCodeBackgroundDrawing
    /// Foreground color (QR code dot color)
    public let foregroundColor: CGColor
    /// Dot style
    public let dotStyle: any QRCodeDotDrawing
    /// Embedded image (optional)
    public let embeddedImage: CGImage?
    /// Caption text rendered below the QR code (optional)
    public let caption: QRCodeCaption?

    /// Initializes QRCodeStyle
    /// - Parameters:
    ///   - scale: QR code scale
    ///   - background: Background fill
    ///   - foregroundColor: Foreground color
    ///   - dotStyle: Dot style
    ///   - embeddedImage: Embedded image (optional)
    public init(scale: Int, background: any QRCodeBackgroundDrawing, foregroundColor: CGColor, dotStyle: any QRCodeDotDrawing, embeddedImage: CGImage?, caption: QRCodeCaption? = nil) {
        self.scale = scale
        self.background = background
        self.foregroundColor = foregroundColor
        self.dotStyle = dotStyle
        self.embeddedImage = embeddedImage
        self.caption = caption
    }

    /// Convenience initializer for solid color background (backward compatible)
    public init(scale: Int, backgroundColor: CGColor, foregroundColor: CGColor, dotStyle: any QRCodeDotDrawing, embeddedImage: CGImage?) {
        self.init(scale: scale, background: ColorQRCodeBackground(color: backgroundColor), foregroundColor: foregroundColor, dotStyle: dotStyle, embeddedImage: embeddedImage, caption: nil)
    }

    /// Default QRCodeStyle configuration
    public static var `default`: QRCodeStyle {
        QRCodeStyle(
            scale: 18,
            background: ColorQRCodeBackground(color: CGColor(gray: 1, alpha: 1)),
            foregroundColor: CGColor(gray: 0, alpha: 1),
            dotStyle: .rounded,
            embeddedImage: nil,
            caption: nil
        )
    }
}
