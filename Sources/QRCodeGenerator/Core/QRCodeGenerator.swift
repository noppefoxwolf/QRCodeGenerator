import Foundation
import CoreImage.CIFilterBuiltins
import CoreGraphics

/// A class for generating QR codes and rendering them with various styles
public final class QRCodeGenerator: Sendable {
    /// The URL to embed in the QR code
    public let message: String
    /// Processor for handling embedded images
    private let embeddedImageProcessor: QRCodeEmbeddedImageProcessor

    /// Initializes a QRCodeGenerator
    /// - Parameters:
    ///   - url: The URL to embed in the QR code
    ///   - embeddedImageProcessor: Processor for embedded images (has default value)
    public convenience init(url: URL, embeddedImageProcessor: QRCodeEmbeddedImageProcessor = QRCodeEmbeddedImageProcessor()) {
        self.init(
            message: url.absoluteString,
            embeddedImageProcessor: embeddedImageProcessor
        )
    }
    
    public init(
        message: String,
        embeddedImageProcessor: QRCodeEmbeddedImageProcessor = QRCodeEmbeddedImageProcessor()
    ) {
        self.message = message
        self.embeddedImageProcessor = embeddedImageProcessor
    }

    /// Generates raw QR code data
    /// - Returns: QR code data
    /// - Throws: QRCodeError
    public func qrCodeData() throws -> QRCodeData {
        let filter = CIFilter.qrCodeGenerator()
        filter.message = Data(message.utf8)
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

    /// Generates a QR code image with the specified style
    /// - Parameter style: Style configuration for the QR code
    /// - Returns: CGImage of the QR code
    /// - Throws: QRCodeError
    public func image(with style: QRCodeStyle) throws -> CGImage {
        let qrCodeData = try qrCodeData()
        let total = contextSize(for: qrCodeData, with: style)
        let cgContext = try createContext(for: qrCodeData, with: style)

        drawBackground(in: cgContext, with: style, size: (width: total.width, height: total.height))
        drawDots(qrCodeData: qrCodeData, in: cgContext, with: style, yOffset: total.captionHeight)
        try drawEmbeddedImage(in: cgContext, with: style, size: (width: total.width, height: total.height), captionHeight: total.captionHeight)
        drawCaption(in: cgContext, with: style, size: (width: total.width, height: total.height), captionHeight: total.captionHeight)

        guard let result = cgContext.makeImage() else {
            throw QRCodeError.cgImageCreationFailed
        }

        return result
    }

    private func contextSize(for qrCodeData: QRCodeData, with style: QRCodeStyle) -> (width: Int, height: Int, captionHeight: Int) {
        let imageWidth = qrCodeData.width * style.scale
        let qrHeight = qrCodeData.height * style.scale
        let captionH = style.caption?.measureHeight(forWidth: imageWidth) ?? 0
        return (width: imageWidth, height: qrHeight + captionH, captionHeight: captionH)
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
        let rect = CGRect(x: 0, y: 0, width: size.width, height: size.height)
        style.background.drawBackground(in: context, rect: rect)
    }

    private func drawDots(qrCodeData: QRCodeData, in context: CGContext, with style: QRCodeStyle, yOffset: Int) {
        for x in (0..<qrCodeData.width) {
            for y in (0..<qrCodeData.height) {
                let point = (x, y)
                do {
                    let shouldFill = try qrCodeData.shouldFill(at: point)
                    if shouldFill {
                        let dotX = CGFloat(x * style.scale)
                        let dotY = CGFloat((qrCodeData.height - 1 - y) * style.scale + yOffset)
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

    private func drawCaption(in context: CGContext, with style: QRCodeStyle, size: (width: Int, height: Int), captionHeight: Int) {
        guard captionHeight > 0, let caption = style.caption else { return }
        let rect = CGRect(x: 0, y: 0, width: size.width, height: captionHeight)
        caption.draw(in: context, rect: rect)
    }

    private func drawEmbeddedImage(in context: CGContext, with style: QRCodeStyle, size: (width: Int, height: Int), captionHeight: Int) throws {
        guard let embeddedImage = style.embeddedImage else { return }

        do {
            let processedImage = try embeddedImageProcessor.processEmbeddedImage(
                embeddedImage,
                for: (width: size.width, height: size.height - captionHeight),
                scale: style.scale
            )

            let position = embeddedImageProcessor.calculatePosition(
                for: processedImage,
                in: (width: size.width, height: size.height - captionHeight)
            )

            let drawRect = CGRect(origin: CGPoint(x: position.x, y: position.y + CGFloat(captionHeight)), size: processedImage.size)
            context.draw(processedImage.image, in: drawRect)
        } catch {
            // フォールバック: 基本的な描画
            drawFallbackEmbeddedImage(embeddedImage, in: context, with: style, size: size, captionHeight: captionHeight)
        }
    }

    private func drawFallbackEmbeddedImage(_ image: CGImage, in context: CGContext, with style: QRCodeStyle, size: (width: Int, height: Int), captionHeight: Int) {
        let totalSize = min(size.width, size.height - captionHeight)
        let embeddedSize = Int(Double(totalSize) * 0.3)
        let adjustedSize = (embeddedSize / style.scale) * style.scale
        let borderWidth = style.scale

        let embeddedX = (size.width - adjustedSize) / 2
        let embeddedY = captionHeight + (size.height - captionHeight - adjustedSize) / 2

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
