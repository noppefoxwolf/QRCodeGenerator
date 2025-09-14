import Foundation

/// Errors that occur during QR code generation
public enum QRCodeError: Error, Sendable {
    /// QR code generation failed
    case qrCodeGenerationFailed
    /// Image context creation failed
    case imageContextCreationFailed
    /// CGImage creation failed
    case cgImageCreationFailed
    /// Embedded image processing failed
    case embeddedImageProcessingFailed
    /// Invalid image data
    case invalidImageData
    /// Invalid configuration
    case invalidConfiguration
}

/// Errors that occur during embedded image processing
public enum QRCodeEmbeddedImageError: Error, Sendable {
    /// Context creation failed
    case contextCreationFailed
    /// Image border creation failed
    case imageBorderCreationFailed
    /// Invalid target size
    case invalidTargetSize
    /// Image processing failed
    case imageProcessingFailed
    /// Invalid configuration
    case invalidConfiguration
}