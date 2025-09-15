import Foundation
import CoreGraphics

public struct DiamondQRCodeDotStyle: QRCodeDotDrawing {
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

        // 隣接ピクセルの有無で各辺のオフセットを調整（接している辺は隙間をゼロに）
        let hasTop = point.y < data.height - 1 && (try? data.shouldFill(at: (point.x, point.y + 1))) == true
        let hasBottom = point.y > 0 && (try? data.shouldFill(at: (point.x, point.y - 1))) == true
        let hasLeft = point.x > 0 && (try? data.shouldFill(at: (point.x - 1, point.y))) == true
        let hasRight = point.x < data.width - 1 && (try? data.shouldFill(at: (point.x + 1, point.y))) == true

        let topInset = hasTop ? 0 : baseInset
        let bottomInset = hasBottom ? 0 : baseInset
        let leftInset = hasLeft ? 0 : baseInset
        let rightInset = hasRight ? 0 : baseInset

        let minX = rect.minX
        let minY = rect.minY
        let maxX = rect.maxX
        let maxY = rect.maxY

        // ダイヤ形（45度回転した正方形）
        let top = CGPoint(x: rect.midX, y: minY + topInset)
        let right = CGPoint(x: maxX - rightInset, y: rect.midY)
        let bottom = CGPoint(x: rect.midX, y: maxY - bottomInset)
        let left = CGPoint(x: minX + leftInset, y: rect.midY)

        context.setShouldAntialias(true)
        context.setAllowsAntialiasing(true)

        let path = CGMutablePath()
        path.move(to: top)
        path.addLine(to: right)
        path.addLine(to: bottom)
        path.addLine(to: left)
        path.closeSubpath()

        context.addPath(path)
        context.fillPath()
    }
}

extension QRCodeDotDrawing where Self == DiamondQRCodeDotStyle {
    public static var diamond: DiamondQRCodeDotStyle { .init() }
}

