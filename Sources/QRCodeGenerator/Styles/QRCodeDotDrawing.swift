import Foundation
import CoreGraphics

/// Protocol for drawing QR code dots
public protocol QRCodeDotDrawing: Sendable {
    /// Draws a dot at the specified position
    /// - Parameters:
    ///   - point: Dot coordinates (x, y)
    ///   - context: Drawing context
    ///   - rect: Drawing area
    ///   - color: Dot color
    ///   - data: QR code data
    func drawDot(at point: (x: Int, y: Int), in context: CGContext, rect: CGRect, color: CGColor, data: QRCodeData)
}