# QRCodeGenerator

A Swift library for generating customized QR codes with various styles and designs.

## Features

- **Multiple Dot Styles**: Support for square, rounded, circular, diamond, heart, and star dot styles
- **Flexible Backgrounds**: Background can be a color, gradient, or image
- **Caption Text**: Optionally render text under the QR code
- **Embedded Image Support**: Embed logos or images in the center of QR codes
- **High Resolution Support**: Scalable design for high-quality image generation
- **Swift Concurrency Support**: Conforms to Sendable protocol for asynchronous processing

## Requirements

- iOS 17.0+
- Swift 6.1+

## Installation

### Swift Package Manager

Add to your Package.swift dependencies:

```swift
dependencies: [
    .package(url: "https://github.com/noppefoxwolf/QRCodeGenerator", from: "1.0.0")
]
```

## Basic Usage

```swift
import QRCodeGenerator

// Initialize QR code generator
let url = URL(string: "https://example.com")!
let generator = QRCodeGenerator(url: url)

// Generate QR code with default style
do {
    let image = try generator.image(with: .default)
    // Use the image
} catch {
    print("QR code generation error: \(error)")
}
```

## Custom Styles

### Changing Dot Styles

```swift
// Circle dots with solid background color
let circleStyle = QRCodeStyle(
    scale: 20,
    background: ColorQRCodeBackground(color: CGColor(red: 1, green: 1, blue: 1, alpha: 1)),
    foregroundColor: CGColor(red: 0, green: 0, blue: 0, alpha: 1),
    dotStyle: .circle,
    embeddedImage: nil,
    caption: QRCodeCaption(text: "Scan me", color: CGColor(gray: 0, alpha: 1), fontSize: 16)
)

// Rounded dots with diagonal linear gradient background
let roundedStyle = QRCodeStyle(
    scale: 20,
    background: LinearGradientQRCodeBackground(
        colors: [
            CGColor(red: 1, green: 1, blue: 1, alpha: 1),
            CGColor(red: 0.9, green: 0.95, blue: 1, alpha: 1)
        ],
        start: CGPoint(x: 0, y: 0),
        end: CGPoint(x: 1, y: 1)
    ),
    foregroundColor: CGColor(red: 0, green: 0, blue: 1, alpha: 1),
    dotStyle: .rounded,
    embeddedImage: nil,
    caption: nil
)

let image = try generator.image(with: roundedStyle)
```

### QR Code with Embedded Image

```swift
// Prepare embedded image
let embeddedImage: CGImage = // Your image

let styleWithImage = QRCodeStyle(
    scale: 18,
    background: RadialGradientQRCodeBackground(
        colors: [CGColor(gray: 1, alpha: 1), CGColor(gray: 0.95, alpha: 1)],
        center: CGPoint(x: 0.5, y: 0.5),
        radius: 0.85
    ),
    foregroundColor: CGColor(gray: 0, alpha: 1),
    dotStyle: .rounded,
    embeddedImage: embeddedImage,
    caption: QRCodeCaption(text: "example.com", color: CGColor(gray: 0.2, alpha: 1), fontSize: 14)
)

// Or use an image background (aspect fill)
// let styleWithImageBg = QRCodeStyle(
//     scale: 18,
//     background: ImageQRCodeBackground(image: yourCGImage, contentMode: .aspectFill),
//     foregroundColor: CGColor(gray: 0, alpha: 1),
//     dotStyle: .rounded,
//     embeddedImage: embeddedImage
// )

let image = try generator.image(with: styleWithImage)
```

## Available Dot Styles

- `.square`: Square dots
- `.rounded`: Rounded corner dots
- `.circle`: Circular dots
- `.diamond`: Diamond-shaped dots (rotated squares)
- `.heart`: Heart-shaped dots
- `.star`: Five-pointed star dots

## Error Handling

```swift
do {
    let image = try generator.image(with: style)
    // Handle success
} catch QRCodeError.qrCodeGenerationFailed {
    print("QR code generation failed")
} catch QRCodeError.cgImageCreationFailed {
    print("Image creation failed")
} catch {
    print("Unexpected error: \(error)")
}
```

## Creating Custom Dot Styles

To create your own dot style, implement the `QRCodeDotDrawing` protocol:

```swift
struct CustomDotStyle: QRCodeDotDrawing {
    func drawDot(at point: (x: Int, y: Int), in context: CGContext, rect: CGRect, color: CGColor, data: QRCodeData) {
        // Custom drawing logic
        context.setFillColor(color)
        // Draw your custom shape
    }
}
```

## License

MIT License - See the [LICENSE](LICENSE) file for details.

## Contributing

Pull requests and issues are welcome. Please follow the existing code style before contributing.
