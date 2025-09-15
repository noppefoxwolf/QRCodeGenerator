import Foundation
import CoreGraphics

public struct StarQRCodeDotStyle: QRCodeDotDrawing {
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

        let cx = bounds.midX
        let cy = bounds.midY
        let outerR = 0.5 * min(bounds.width, bounds.height)
        // 視認性を優先して内半径は外半径の50%
        let innerR = outerR * 0.5

        // 上向きの五芒星（先端が上）
        // 角度は +90° から開始し、36°ずつ10頂点を生成（外→内→外...）
        let startAngle = Double.pi / 2
        let step = Double.pi / 5 // 36°

        context.setShouldAntialias(true)
        context.setAllowsAntialiasing(true)

        let path = CGMutablePath()
        for i in 0..<10 {
            let isOuter = i % 2 == 0
            let r = isOuter ? outerR : innerR
            let angle = startAngle + Double(i) * step
            let x = cx + CGFloat(cos(angle)) * r
            let y = cy + CGFloat(sin(angle)) * r
            if i == 0 {
                path.move(to: CGPoint(x: x, y: y))
            } else {
                path.addLine(to: CGPoint(x: x, y: y))
            }
        }
        path.closeSubpath()

        context.addPath(path)
        context.fillPath()
    }
}

extension QRCodeDotDrawing where Self == StarQRCodeDotStyle {
    public static var star: StarQRCodeDotStyle { .init() }
}
