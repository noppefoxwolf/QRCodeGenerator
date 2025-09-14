import Foundation
import CoreGraphics

public struct QRCodeEmbeddedImageProcessor: Sendable {
    public struct Configuration: Sendable {
        public let sizeRatio: Double
        public let borderWidthScale: Int

        public init(sizeRatio: Double = 0.3, borderWidthScale: Int = 1) throws {
            guard sizeRatio > 0 && sizeRatio <= 1.0 else {
                throw QRCodeEmbeddedImageError.invalidConfiguration
            }
            guard borderWidthScale > 0 else {
                throw QRCodeEmbeddedImageError.invalidConfiguration
            }
            self.sizeRatio = sizeRatio
            self.borderWidthScale = borderWidthScale
        }

        public static var `default`: Configuration {
            try! Configuration()
        }
    }

    private let configuration: Configuration

    public init(configuration: Configuration = .default) {
        self.configuration = configuration
    }

    public func processEmbeddedImage(
        _ image: CGImage,
        for qrCodeSize: (width: Int, height: Int),
        scale: Int
    ) throws -> ProcessedImage {
        guard scale > 0 else {
            throw QRCodeEmbeddedImageError.invalidConfiguration
        }

        let totalSize = min(qrCodeSize.width, qrCodeSize.height)
        let maxEmbeddedSize = Int(Double(totalSize) * configuration.sizeRatio)
        let adjustedMaxSize = (maxEmbeddedSize / scale) * scale

        guard adjustedMaxSize > 0 else {
            throw QRCodeEmbeddedImageError.invalidTargetSize
        }

        // アスペクト比を維持してサイズを計算
        let imageAspectRatio = Double(image.width) / Double(image.height)
        let targetSize: CGSize

        if imageAspectRatio > 1.0 {
            // 横長の画像: widthを基準にheightを計算
            let adjustedWidth = adjustedMaxSize
            let calculatedHeight = Double(adjustedWidth) / imageAspectRatio
            let adjustedHeight = max(scale, (Int(calculatedHeight) / scale) * scale)

            // 高さ調整により幅も再調整してアスペクト比を保持
            let finalWidth = Int(Double(adjustedHeight) * imageAspectRatio)
            let finalAdjustedWidth = (finalWidth / scale) * scale

            targetSize = CGSize(width: finalAdjustedWidth, height: adjustedHeight)
        } else {
            // 縦長または正方形の画像: heightを基準にwidthを計算
            let adjustedHeight = adjustedMaxSize
            let calculatedWidth = Double(adjustedHeight) * imageAspectRatio
            let adjustedWidth = max(scale, (Int(calculatedWidth) / scale) * scale)

            // 幅調整により高さも再調整してアスペクト比を保持
            let finalHeight = Int(Double(adjustedWidth) / imageAspectRatio)
            let finalAdjustedHeight = (finalHeight / scale) * scale

            targetSize = CGSize(width: adjustedWidth, height: finalAdjustedHeight)
        }

        let borderWidth = scale * configuration.borderWidthScale

        // 最初に画像をリサイズしてからボーダーを追加（パフォーマンス向上）
        let resizedImage = try createResizedImage(image: image, targetSize: targetSize)
        let imageWithBorder = try createImageWithShapedBorder(
            image: resizedImage,
            borderWidth: borderWidth,
            targetSize: targetSize
        )

        return ProcessedImage(
            image: imageWithBorder,
            size: CGSize(
                width: targetSize.width + CGFloat(borderWidth * 2),
                height: targetSize.height + CGFloat(borderWidth * 2)
            ),
            borderWidth: borderWidth
        )
    }

    private func createResizedImage(image: CGImage, targetSize: CGSize) throws -> CGImage {
        // すでに適切なサイズの場合はそのまま返す
        if CGFloat(image.width) == targetSize.width && CGFloat(image.height) == targetSize.height {
            return image
        }

        // より効率的なコンテキスト作成（メモリ使用量を最小化）
        let bytesPerRow = Int(targetSize.width) * 4
        guard let context = CGContext(
            data: nil,
            width: Int(targetSize.width),
            height: Int(targetSize.height),
            bitsPerComponent: 8,
            bytesPerRow: bytesPerRow,
            space: CGColorSpaceCreateDeviceRGB(),
            bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue
        ) else {
            throw QRCodeEmbeddedImageError.contextCreationFailed
        }

        // 高速リサイズのための最適化設定
        context.interpolationQuality = .medium // highからmediumに変更してパフォーマンス向上
        context.setShouldAntialias(false) // アンチエイリアス無効化
        context.setAllowsAntialiasing(false)

        context.draw(image, in: CGRect(origin: .zero, size: targetSize))

        guard let resizedImage = context.makeImage() else {
            throw QRCodeEmbeddedImageError.imageProcessingFailed
        }

        return resizedImage
    }

    public func calculatePosition(
        for processedImage: ProcessedImage,
        in canvasSize: (width: Int, height: Int)
    ) -> CGPoint {
        let x = (canvasSize.width - Int(processedImage.size.width)) / 2
        let y = (canvasSize.height - Int(processedImage.size.height)) / 2
        return CGPoint(x: x, y: y)
    }

    private func createImageWithShapedBorder(image: CGImage, borderWidth: Int, targetSize: CGSize) throws -> CGImage {
        let borderSize = CGSize(
            width: targetSize.width + CGFloat(borderWidth * 2),
            height: targetSize.height + CGFloat(borderWidth * 2)
        )

        let borderContext = try createContext(size: borderSize)

        // 透明な背景
        borderContext.clear(CGRect(origin: .zero, size: borderSize))

        let imageRect = CGRect(
            x: CGFloat(borderWidth),
            y: CGFloat(borderWidth),
            width: targetSize.width,
            height: targetSize.height
        )

        // 高度に最適化されたボーダー描画アルゴリズム
        borderContext.interpolationQuality = .none
        borderContext.setShouldAntialias(false)

        // 直接のピクセル操作での高速ボーダー生成
        try drawOptimizedBorder(context: borderContext, image: image, imageRect: imageRect, borderWidth: borderWidth)

        // 元の画像を上に描画
        borderContext.setBlendMode(.normal)
        borderContext.draw(image, in: imageRect)

        guard let resultImage = borderContext.makeImage() else {
            throw QRCodeEmbeddedImageError.imageBorderCreationFailed
        }

        return resultImage
    }

    private func drawOptimizedBorder(context: CGContext, image: CGImage, imageRect: CGRect, borderWidth: Int) throws {
        // 最適化されたボーダー描画 - より効率的なアルゴリズム
        let radius = borderWidth
        let radiusSquared = radius * radius

        // 白い色で塗りつぶすための準備
        context.setFillColor(CGColor(gray: 1, alpha: 1))

        // より効率的な円形パターンの描画
        // 4分円のみ計算して4方向に複製（対称性を利用）
        var offsets: [(Int, Int)] = []

        // 第1象限のオフセットのみ計算
        for dx in 0...radius {
            for dy in 0...radius {
                if dx * dx + dy * dy <= radiusSquared {
                    // 4方向の対称性を利用
                    if dx == 0 && dy == 0 {
                        offsets.append((0, 0))
                    } else if dx == 0 {
                        offsets.append((0, dy))
                        offsets.append((0, -dy))
                    } else if dy == 0 {
                        offsets.append((dx, 0))
                        offsets.append((-dx, 0))
                    } else {
                        offsets.append((dx, dy))
                        offsets.append((-dx, dy))
                        offsets.append((dx, -dy))
                        offsets.append((-dx, -dy))
                    }
                }
            }
        }

        // オフセットを使用して効率的に描画
        for (dx, dy) in offsets {
            let offsetRect = CGRect(
                x: imageRect.origin.x + CGFloat(dx),
                y: imageRect.origin.y + CGFloat(dy),
                width: imageRect.width,
                height: imageRect.height
            )
            context.draw(image, in: offsetRect, byTiling: false)
        }

        // 白いマスクを適用
        context.setBlendMode(.sourceIn)
        context.fill(CGRect(origin: .zero, size: CGSize(width: imageRect.width + CGFloat(borderWidth * 2), height: imageRect.height + CGFloat(borderWidth * 2))))
        context.setBlendMode(.normal)
    }

    private func createContext(size: CGSize) throws -> CGContext {
        // メモリ効率を向上させるために明示的なbytesPerRowを指定
        let bytesPerRow = Int(size.width) * 4
        guard let context = CGContext(
            data: nil,
            width: Int(size.width),
            height: Int(size.height),
            bitsPerComponent: 8,
            bytesPerRow: bytesPerRow,
            space: CGColorSpaceCreateDeviceRGB(),
            bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue
        ) else {
            throw QRCodeEmbeddedImageError.contextCreationFailed
        }

        // パフォーマンス最適化のためのデフォルト設定
        context.interpolationQuality = .none
        context.setShouldAntialias(false)
        context.setAllowsAntialiasing(false)

        return context
    }
}

public struct ProcessedImage: Sendable {
    public let image: CGImage
    public let size: CGSize
    public let borderWidth: Int

    public init(image: CGImage, size: CGSize, borderWidth: Int) {
        self.image = image
        self.size = size
        self.borderWidth = borderWidth
    }
}
