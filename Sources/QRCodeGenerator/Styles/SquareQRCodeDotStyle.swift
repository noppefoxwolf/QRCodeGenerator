import Foundation
import CoreGraphics

public struct SquareQRCodeDotStyle: QRCodeDotDrawing {
    public init() {}

    public func drawDot(at point: (x: Int, y: Int), in context: CGContext, rect: CGRect, color: CGColor, data: QRCodeData) {
        context.setFillColor(color)
        context.fill(rect)
    }
}

extension QRCodeDotDrawing where Self == SquareQRCodeDotStyle {
    public static var square: SquareQRCodeDotStyle { .init() }
}
