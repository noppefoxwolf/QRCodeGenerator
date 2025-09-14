import Foundation
import CoreImage.CIFilterBuiltins
import CoreGraphics

public final class QRCodeGenerator: Sendable {
    public let url: URL
    private let embeddedImageProcessor: QRCodeEmbeddedImageProcessor

    public init(url: URL, embeddedImageProcessor: QRCodeEmbeddedImageProcessor = QRCodeEmbeddedImageProcessor()) {
        self.url = url
        self.embeddedImageProcessor = embeddedImageProcessor
    }

    public func qrCodeData() throws -> QRCodeData {
        let filter = CIFilter.qrCodeGenerator()
        filter.message = Data(url.absoluteString.utf8)
        filter.correctionLevel = "H"  // High

        guard let ciImage = filter.outputImage else {
            throw QRCodeError.qrCodeGenerationFailed
        }

        let context = CIContext()
        guard let cgImage = context.createCGImage(ciImage, from: ciImage.extent) else {
            throw QRCodeError.cgImageCreationFailed
        }

        return try QRCodeData(cgImage)
    }

    public func image(with style: QRCodeStyle) throws -> CGImage {
        let qrCodeData = try qrCodeData()
        let cgContext = try createContext(for: qrCodeData, with: style)

        let size = contextSize(for: qrCodeData, with: style)
        drawBackground(in: cgContext, with: style, size: size)
        drawDots(qrCodeData: qrCodeData, in: cgContext, with: style)
        try drawEmbeddedImage(in: cgContext, with: style, size: size)

        guard let result = cgContext.makeImage() else {
            throw QRCodeError.cgImageCreationFailed
        }

        return result
    }

    private func contextSize(for qrCodeData: QRCodeData, with style: QRCodeStyle) -> (width: Int, height: Int) {
        let imageWidth = qrCodeData.width * style.scale
        let imageHeight = qrCodeData.height * style.scale
        return (width: imageWidth, height: imageHeight)
    }

    private func createContext(for qrCodeData: QRCodeData, with style: QRCodeStyle) throws -> CGContext {
        let size = contextSize(for: qrCodeData, with: style)

        // メモリ効率化のために明示的なbytesPerRowを設定
        let bytesPerRow = size.width * 4
        guard let context = CGContext(
            data: nil,
            width: size.width,
            height: size.height,
            bitsPerComponent: 8,
            bytesPerRow: bytesPerRow,
            space: CGColorSpaceCreateDeviceRGB(),
            bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue
        ) else {
            throw QRCodeError.imageContextCreationFailed
        }

        // QRコード生成に最適化された設定
        context.interpolationQuality = .none
        context.setShouldAntialias(false)
        context.setAllowsAntialiasing(false)

        return context
    }

    private func drawBackground(in context: CGContext, with style: QRCodeStyle, size: (width: Int, height: Int)) {
        // 背景色が白の場合は描画をスキップ（デフォルトで白いため）
        let whiteColor = CGColor(gray: 1, alpha: 1)
        if style.backgroundColor == whiteColor {
            return
        }

        context.setFillColor(style.backgroundColor)
        context.fill(CGRect(x: 0, y: 0, width: size.width, height: size.height))
    }

    private func drawDots(qrCodeData: QRCodeData, in context: CGContext, with style: QRCodeStyle) {
        for x in (0..<qrCodeData.width) {
            for y in (0..<qrCodeData.height) {
                let point = (x, y)
                do {
                    let shouldFill = try qrCodeData.shouldFill(at: point)
                    if shouldFill {
                        let dotX = CGFloat(x * style.scale)
                        let dotY = CGFloat((qrCodeData.height - 1 - y) * style.scale)
                        let rect = CGRect(x: dotX, y: dotY, width: CGFloat(style.scale), height: CGFloat(style.scale))
                        style.dotStyle.drawDot(at: point, in: context, rect: rect, color: style.foregroundColor, data: qrCodeData)
                    }
                } catch {
                    // エラーが発生した場合はそのピクセルをスキップ
                    continue
                }
            }
        }
    }

    private func drawEmbeddedImage(in context: CGContext, with style: QRCodeStyle, size: (width: Int, height: Int)) throws {
        guard let embeddedImage = style.embeddedImage else { return }

        do {
            let processedImage = try embeddedImageProcessor.processEmbeddedImage(
                embeddedImage,
                for: (width: size.width, height: size.height),
                scale: style.scale
            )

            let position = embeddedImageProcessor.calculatePosition(
                for: processedImage,
                in: (width: size.width, height: size.height)
            )

            let drawRect = CGRect(origin: position, size: processedImage.size)
            context.draw(processedImage.image, in: drawRect)
        } catch {
            // フォールバック: 基本的な描画
            drawFallbackEmbeddedImage(embeddedImage, in: context, with: style, size: size)
        }
    }

    private func drawFallbackEmbeddedImage(_ image: CGImage, in context: CGContext, with style: QRCodeStyle, size: (width: Int, height: Int)) {
        let totalSize = min(size.width, size.height)
        let embeddedSize = Int(Double(totalSize) * 0.3)
        let adjustedSize = (embeddedSize / style.scale) * style.scale
        let borderWidth = style.scale

        let embeddedX = (size.width - adjustedSize) / 2
        let embeddedY = (size.height - adjustedSize) / 2

        // 四角い枠
        let borderRect = CGRect(
            x: embeddedX - borderWidth,
            y: embeddedY - borderWidth,
            width: adjustedSize + (borderWidth * 2),
            height: adjustedSize + (borderWidth * 2)
        )
        context.setFillColor(CGColor(gray: 1, alpha: 1))
        context.fill(borderRect)

        let embeddedRect = CGRect(x: embeddedX, y: embeddedY, width: adjustedSize, height: adjustedSize)
        context.draw(image, in: embeddedRect)
    }
}

