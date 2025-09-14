import Foundation
import CoreGraphics

/// A structure that holds raw QR code data
public struct QRCodeData: Sendable {
    /// Image data
    let data: Data
    /// Image width
    let width: Int
    /// Image height
    let height: Int

    /// Initializes QRCodeData from a CGImage
    /// - Parameter cgImage: The source CGImage
    /// - Throws: QRCodeError
    public init(_ cgImage: CGImage) throws {
        guard let dataProvider = cgImage.dataProvider,
              let imageData = dataProvider.data else {
            throw QRCodeError.invalidImageData
        }

        data = imageData as Data
        width = cgImage.width
        height = cgImage.height

        // データサイズの検証
        let expectedSize = width * height * 4 // RGBA
        guard data.count >= expectedSize else {
            throw QRCodeError.invalidImageData
        }
    }

    /// Determines whether the pixel at the specified coordinate should be filled
    /// - Parameter point: The coordinate to check (x, y)
    /// - Returns: true if the pixel should be filled, false otherwise
    /// - Throws: QRCodeError
    public func shouldFill(at point: (x: Int, y: Int)) throws -> Bool {
        guard point.x >= 0 && point.x < width && point.y >= 0 && point.y < height else {
            throw QRCodeError.invalidImageData
        }

        let offset = (point.y * width + point.x) * 4
        guard offset + 4 <= data.count else {
            throw QRCodeError.invalidImageData
        }

        let rgba = data.withUnsafeBytes { pointer in
            pointer.load(fromByteOffset: offset, as: RGBA.self)
        }
        return rgba.r == 0 && rgba.g == 0 && rgba.b == 0
    }
}

/// A structure representing RGBA values
struct RGBA: Sendable {
    /// Red component
    let r: UInt8
    /// Green component
    let g: UInt8
    /// Blue component
    let b: UInt8
    /// Alpha value
    let a: UInt8
}
