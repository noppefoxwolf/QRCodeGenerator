import Foundation
import CoreGraphics

public struct RoundedQRCodeDotStyle: QRCodeDotDrawing {
    public init() {}

    public func drawDot(at point: (x: Int, y: Int), in context: CGContext, rect: CGRect, color: CGColor, data: QRCodeData) {
        context.setFillColor(color)

        let radius: CGFloat = min(rect.width, rect.height) * 0.5

        // 隣接するドットの状態をチェック（Y軸反転に対応）
        let hasTop = point.y < data.height - 1 && (try? data.shouldFill(at: (point.x, point.y + 1))) == true
        let hasBottom = point.y > 0 && (try? data.shouldFill(at: (point.x, point.y - 1))) == true
        let hasLeft = point.x > 0 && (try? data.shouldFill(at: (point.x - 1, point.y))) == true
        let hasRight = point.x < data.width - 1 && (try? data.shouldFill(at: (point.x + 1, point.y))) == true

        // 角の丸め判定
        let roundTopLeft = !hasTop && !hasLeft
        let roundTopRight = !hasTop && !hasRight
        let roundBottomLeft = !hasBottom && !hasLeft
        let roundBottomRight = !hasBottom && !hasRight

        if !roundTopLeft && !roundTopRight && !roundBottomLeft && !roundBottomRight {
            // 全ての角が直角の場合は四角形
            context.fill(rect)
        } else {
            // 角丸パスを手動で作成
            let path = CGMutablePath()

            let minX = rect.minX
            let minY = rect.minY
            let maxX = rect.maxX
            let maxY = rect.maxY

            path.move(to: CGPoint(x: minX + (roundTopLeft ? radius : 0), y: minY))

            // Top edge
            path.addLine(to: CGPoint(x: maxX - (roundTopRight ? radius : 0), y: minY))

            // Top right corner
            if roundTopRight {
                path.addArc(tangent1End: CGPoint(x: maxX, y: minY), tangent2End: CGPoint(x: maxX, y: minY + radius), radius: radius)
            } else {
                path.addLine(to: CGPoint(x: maxX, y: minY))
            }

            // Right edge
            path.addLine(to: CGPoint(x: maxX, y: maxY - (roundBottomRight ? radius : 0)))

            // Bottom right corner
            if roundBottomRight {
                path.addArc(tangent1End: CGPoint(x: maxX, y: maxY), tangent2End: CGPoint(x: maxX - radius, y: maxY), radius: radius)
            } else {
                path.addLine(to: CGPoint(x: maxX, y: maxY))
            }

            // Bottom edge
            path.addLine(to: CGPoint(x: minX + (roundBottomLeft ? radius : 0), y: maxY))

            // Bottom left corner
            if roundBottomLeft {
                path.addArc(tangent1End: CGPoint(x: minX, y: maxY), tangent2End: CGPoint(x: minX, y: maxY - radius), radius: radius)
            } else {
                path.addLine(to: CGPoint(x: minX, y: maxY))
            }

            // Left edge
            path.addLine(to: CGPoint(x: minX, y: minY + (roundTopLeft ? radius : 0)))

            // Top left corner
            if roundTopLeft {
                path.addArc(tangent1End: CGPoint(x: minX, y: minY), tangent2End: CGPoint(x: minX + radius, y: minY), radius: radius)
            } else {
                path.addLine(to: CGPoint(x: minX, y: minY))
            }

            path.closeSubpath()

            context.addPath(path)
            context.fillPath()
        }
    }
}

extension QRCodeDotDrawing where Self == RoundedQRCodeDotStyle {
    public static var rounded: RoundedQRCodeDotStyle { .init() }
}
