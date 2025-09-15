import Foundation
import CoreGraphics

public struct ImageQRCodeBackground: QRCodeBackgroundDrawing {
    public enum ContentMode: Sendable { case aspectFill, aspectFit, fill, tile }

    public let image: CGImage
    public let contentMode: ContentMode

    public init(image: CGImage, contentMode: ContentMode) {
        self.image = image
        self.contentMode = contentMode
    }

    public func drawBackground(in context: CGContext, rect: CGRect) {
        switch contentMode {
        case .fill:
            context.draw(image, in: rect)
        case .aspectFit:
            context.draw(image, in: aspectFitRect(for: image, in: rect))
        case .aspectFill:
            context.draw(image, in: aspectFillRect(for: image, in: rect))
        case .tile:
            context.saveGState()
            context.clip(to: rect)
            let size = CGSize(width: image.width, height: image.height)
            var y: CGFloat = rect.minY
            while y < rect.maxY {
                var x: CGFloat = rect.minX
                while x < rect.maxX {
                    context.draw(image, in: CGRect(origin: CGPoint(x: x, y: y), size: size))
                    x += size.width
                }
                y += size.height
            }
            context.restoreGState()
        }
    }

    private func aspectFitRect(for image: CGImage, in rect: CGRect) -> CGRect {
        let iw = CGFloat(image.width)
        let ih = CGFloat(image.height)
        let scale = min(rect.width / iw, rect.height / ih)
        let w = iw * scale
        let h = ih * scale
        let x = rect.minX + (rect.width - w) / 2
        let y = rect.minY + (rect.height - h) / 2
        return CGRect(x: x, y: y, width: w, height: h)
    }

    private func aspectFillRect(for image: CGImage, in rect: CGRect) -> CGRect {
        let iw = CGFloat(image.width)
        let ih = CGFloat(image.height)
        let scale = max(rect.width / iw, rect.height / ih)
        let w = iw * scale
        let h = ih * scale
        let x = rect.minX + (rect.width - w) / 2
        let y = rect.minY + (rect.height - h) / 2
        return CGRect(x: x, y: y, width: w, height: h)
    }
}

