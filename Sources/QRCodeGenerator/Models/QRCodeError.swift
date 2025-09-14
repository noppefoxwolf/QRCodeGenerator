import Foundation

public enum QRCodeError: Error, Sendable {
    case qrCodeGenerationFailed
    case imageContextCreationFailed
    case cgImageCreationFailed
    case embeddedImageProcessingFailed
    case invalidImageData
    case invalidConfiguration
}

public enum QRCodeEmbeddedImageError: Error, Sendable {
    case contextCreationFailed
    case imageBorderCreationFailed
    case invalidTargetSize
    case imageProcessingFailed
    case invalidConfiguration
}