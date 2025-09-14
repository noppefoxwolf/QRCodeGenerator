import Foundation
import CoreGraphics

public struct QRCodeData: Sendable {
    let data: Data
    let width: Int
    let height: Int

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

struct RGBA: Sendable {
    let r: UInt8
    let g: UInt8
    let b: UInt8
    let a: UInt8
}
