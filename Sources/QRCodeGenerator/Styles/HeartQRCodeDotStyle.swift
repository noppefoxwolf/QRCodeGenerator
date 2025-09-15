import Foundation
import CoreGraphics

public struct HeartQRCodeDotStyle: QRCodeDotDrawing {
    public init() {}

    public func drawDot(
        at point: (x: Int, y: Int),
        in context: CGContext,
        rect: CGRect,
        color: CGColor,
        data: QRCodeData
    ) {
        context.setFillColor(color)

        // 小さなスケールでも綺麗に描画するため、わずかに内側へオフセット
        let baseInset: CGFloat = max(0.05, min(rect.width, rect.height) * 0.02)

        // 隣接ピクセルの有無（Y軸反転に対応）
        let hasTop = point.y < data.height - 1 && (try? data.shouldFill(at: (point.x, point.y + 1))) == true
        let hasBottom = point.y > 0 && (try? data.shouldFill(at: (point.x, point.y - 1))) == true
        let hasLeft = point.x > 0 && (try? data.shouldFill(at: (point.x - 1, point.y))) == true
        let hasRight = point.x < data.width - 1 && (try? data.shouldFill(at: (point.x + 1, point.y))) == true

        // 接する辺は隙間ゼロにして、にじみや細い線の出現を防止
        let topInset = hasTop ? 0 : baseInset
        let bottomInset = hasBottom ? 0 : baseInset
        let leftInset = hasLeft ? 0 : baseInset
        let rightInset = hasRight ? 0 : baseInset

        let bounds = CGRect(
            x: rect.minX + leftInset,
            y: rect.minY + topInset,
            width: rect.width - (leftInset + rightInset),
            height: rect.height - (topInset + bottomInset)
        )

        let w = bounds.width
        let h = bounds.height

        // 4本のベジェ曲線でハート形を構成（下向きの先端）
        let bottom = CGPoint(x: bounds.midX, y: bounds.minY) // 先端を下側へ
        let right = CGPoint(x: bounds.maxX, y: bounds.maxY - h * 0.40)
        let rightTop = CGPoint(x: bounds.midX, y: bounds.maxY - h * 0.25)
        let left = CGPoint(x: bounds.minX, y: bounds.maxY - h * 0.40)

        let c1_toRight = CGPoint(x: bounds.midX + w * 0.25, y: bounds.minY + h * 0.05)
        let c2_toRight = CGPoint(x: bounds.maxX, y: bounds.maxY - h * 0.70)

        let c1_toRightTop = CGPoint(x: bounds.maxX, y: bounds.maxY - h * 0.15)
        let c2_toRightTop = CGPoint(x: bounds.midX + w * 0.25, y: bounds.maxY)

        let c1_toLeft = CGPoint(x: bounds.midX - w * 0.25, y: bounds.maxY)
        let c2_toLeft = CGPoint(x: bounds.minX, y: bounds.maxY - h * 0.15)

        let c1_toBottom = CGPoint(x: bounds.minX, y: bounds.maxY - h * 0.70)
        let c2_toBottom = CGPoint(x: bounds.midX - w * 0.25, y: bounds.minY + h * 0.05)

        context.setShouldAntialias(true)
        context.setAllowsAntialiasing(true)

        let path = CGMutablePath()
        path.move(to: bottom)
        path.addCurve(to: right, control1: c1_toRight, control2: c2_toRight)
        path.addCurve(to: rightTop, control1: c1_toRightTop, control2: c2_toRightTop)
        path.addCurve(to: left, control1: c1_toLeft, control2: c2_toLeft)
        path.addCurve(to: bottom, control1: c1_toBottom, control2: c2_toBottom)
        path.closeSubpath()

        context.addPath(path)
        context.fillPath()
    }
}

extension QRCodeDotDrawing where Self == HeartQRCodeDotStyle {
    public static var heart: HeartQRCodeDotStyle { .init() }
}
