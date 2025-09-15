import SwiftUI
import QRCodeGenerator

struct ContentView: View {
    @State private var urlString = "https://google.com"
    @State private var scale: Double = 18
    @State private var backgroundColor = Color.white
    @State private var foregroundColor = Color.black
    @State private var selectedDotStyle = DotStyleOption.rounded
    @State private var hasEmbeddedImage = true
    @State private var selectedEmbeddedImage = EmbeddedImageOption.twitter

    enum DotStyleOption: String, CaseIterable, Identifiable {
        case square = "Square"
        case rounded = "Rounded"
        case circle = "Circle"
        case diamond = "Diamond"
        case heart = "Heart"
        case star = "Star"

        var id: String { rawValue }

        var dotStyle: any QRCodeDotDrawing {
            switch self {
            case .square: return .square
            case .rounded: return .rounded
            case .circle: return .circle
            case .diamond: return .diamond
            case .heart: return .heart
            case .star: return .star
            }
        }
    }

    enum EmbeddedImageOption: String, CaseIterable, Identifiable {
        case twitter = "Twitter"
        case line = "LINE"
        case custom = "Custom"

        var id: String { rawValue }

        var image: CGImage? {
            switch self {
            case .twitter:
                return UIImage(resource: .logoOfTwitterSvg).cgImage
            case .line:
                return UIImage(resource: .lineBrandIcon).cgImage
            case .custom:
                return createCustomImage()
            }
        }
    }

    private var qrCodeStyle: QRCodeStyle {
        QRCodeStyle(
            scale: Int(scale),
            backgroundColor: backgroundColor.cgColor!,
            foregroundColor: foregroundColor.cgColor!,
            dotStyle: selectedDotStyle.dotStyle,
            embeddedImage: hasEmbeddedImage ? selectedEmbeddedImage.image : nil
        )
    }

    private var generatedQRCode: Image? {
        guard let url = URL(string: urlString) else { return nil }
        let generator = QRCodeGenerator(url: url)
        guard let cgImage = try? generator.image(with: qrCodeStyle) else { return nil }
        return Image(uiImage: UIImage(cgImage: cgImage))
    }

    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 24) {
                    // QRコードプレビュー
                    previewSection

                    // URL入力
                    urlInputSection

                    // スケール調整
                    scaleSection

                    // 色設定
                    colorSection

                    // ドットスタイル
                    dotStyleSection

                    // 埋め込み画像
                    embeddedImageSection
                }
                .padding()
            }
            .navigationTitle("QR Code Designer")
            .navigationBarTitleDisplayMode(.large)
        }
    }

    private var previewSection: some View {
        VStack(spacing: 12) {
            Text("Preview")
                .font(.headline)

            if let qrCodeImage = generatedQRCode {
                qrCodeImage
                    .interpolation(.none)
                    .resizable()
                    .scaledToFit()
                    .frame(maxWidth: 300, maxHeight: 300)
                    .background(Color.gray.opacity(0.1))
                    .cornerRadius(12)
            } else {
                RoundedRectangle(cornerRadius: 12)
                    .fill(Color.gray.opacity(0.2))
                    .frame(width: 300, height: 300)
                    .overlay(
                        Text("Invalid URL")
                            .foregroundColor(.secondary)
                    )
            }
        }
    }

    private var urlInputSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("URL")
                .font(.headline)

            TextField("Enter URL", text: $urlString)
                .textFieldStyle(.roundedBorder)
                .autocapitalization(.none)
                .disableAutocorrection(true)
        }
    }

    private var scaleSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text("Scale")
                    .font(.headline)
                Spacer()
                Text("\(Int(scale))")
                    .font(.headline)
                    .foregroundColor(.secondary)
            }

            Slider(value: $scale, in: 8...32, step: 2)
        }
    }

    private var colorSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Colors")
                .font(.headline)

            HStack(spacing: 20) {
                VStack(alignment: .leading, spacing: 8) {
                    Text("Background")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                    ColorPicker("Background", selection: $backgroundColor)
                        .labelsHidden()
                }

                VStack(alignment: .leading, spacing: 8) {
                    Text("Foreground")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                    ColorPicker("Foreground", selection: $foregroundColor)
                        .labelsHidden()
                }

                Spacer()
            }
        }
    }

    private var dotStyleSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Dot Style")
                .font(.headline)

            Picker("Dot Style", selection: $selectedDotStyle) {
                ForEach(DotStyleOption.allCases) { option in
                    Text(option.rawValue).tag(option)
                }
            }
            .pickerStyle(.segmented)
        }
    }

    private var embeddedImageSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Toggle("Embedded Image", isOn: $hasEmbeddedImage)
                .font(.headline)

            if hasEmbeddedImage {
                VStack(alignment: .leading, spacing: 8) {
                    Text("Image Type")
                        .font(.subheadline)
                        .foregroundColor(.secondary)

                    Picker("Image", selection: $selectedEmbeddedImage) {
                        ForEach(EmbeddedImageOption.allCases) { option in
                            Text(option.rawValue).tag(option)
                        }
                    }
                    .pickerStyle(.segmented)
                }
            }
        }
    }
}

func createCustomImage() -> CGImage? {
    guard let context = CGContext(
        data: nil,
        width: 100,
        height: 100,
        bitsPerComponent: 8,
        bytesPerRow: 0,
        space: CGColorSpaceCreateDeviceRGB(),
        bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue
    ) else { return nil }

    // カスタム図形（星型）
    context.setFillColor(CGColor(gray: 1, alpha: 1))
    let center = CGPoint(x: 50, y: 50)
    let outerRadius: CGFloat = 35
    let innerRadius: CGFloat = 18

    context.move(to: CGPoint(x: center.x, y: center.y - outerRadius))

    for i in 1..<10 {
        let angle = Double(i) * .pi / 5.0 - .pi / 2.0
        let radius = (i % 2 == 0) ? outerRadius : innerRadius
        let point = CGPoint(
            x: center.x + CGFloat(cos(angle)) * radius,
            y: center.y + CGFloat(sin(angle)) * radius
        )
        context.addLine(to: point)
    }

    context.fillPath()
    return context.makeImage()
}

#Preview {
    ContentView()
}
