import Foundation
import CoreGraphics

public struct CircleQRCodeDotStyle: QRCodeDotDrawing {
    public init() {}

    public func drawDot(at point: (x: Int, y: Int), in context: CGContext, rect: CGRect, color: CGColor, data: QRCodeData) {
        context.setFillColor(color)

        // 小さなスケールでも綺麗に描画するため、rectを少し縮小して余白を持たせる
        let inset: CGFloat = max(0.05, min(rect.width, rect.height) * 0.02)
        let adjustedRect = rect.insetBy(dx: inset, dy: inset)

        // アンチエイリアシングを有効にして滑らかな円を描画
        context.setShouldAntialias(true)
        context.setAllowsAntialiasing(true)
        context.fillEllipse(in: adjustedRect)
    }
}

extension QRCodeDotDrawing where Self == CircleQRCodeDotStyle {
    public static var circle: CircleQRCodeDotStyle { .init() }
}
