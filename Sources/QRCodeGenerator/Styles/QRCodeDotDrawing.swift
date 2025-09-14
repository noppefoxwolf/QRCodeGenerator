import Foundation
import CoreGraphics

public protocol QRCodeDotDrawing: Sendable {
    func drawDot(at point: (x: Int, y: Int), in context: CGContext, rect: CGRect, color: CGColor, data: QRCodeData)
}