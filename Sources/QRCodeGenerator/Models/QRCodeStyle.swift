import Foundation
import CoreGraphics

public struct QRCodeStyle: Sendable {
    public let scale: Int
    public let backgroundColor: CGColor
    public let foregroundColor: CGColor
    public let dotStyle: any QRCodeDotDrawing
    public let embeddedImage: CGImage?

    public init(scale: Int, backgroundColor: CGColor, foregroundColor: CGColor, dotStyle: any QRCodeDotDrawing, embeddedImage: CGImage?) {
        self.scale = scale
        self.backgroundColor = backgroundColor
        self.foregroundColor = foregroundColor
        self.dotStyle = dotStyle
        self.embeddedImage = embeddedImage
    }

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
