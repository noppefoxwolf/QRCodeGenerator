import SwiftUI
import QRCodeGenerator

struct ContentView: View {
    @State private var urlString = "https://google.com"
    @State private var scale: Double = 18
    @State private var foregroundColor = Color.black
    @State private var selectedDotStyle = DotStyleOption.rounded
    @State private var hasEmbeddedImage = true
    @State private var selectedEmbeddedImage = EmbeddedImageOption.twitter
    @State private var backgroundOption = BackgroundOption.color
    @State private var bgColor = Color.white
    @State private var bgLinearStart = Color.white
    @State private var bgLinearEnd = Color(red: 0.9, green: 0.9, blue: 1)
    @State private var bgRadialInner = Color.white
    @State private var bgRadialOuter = Color(red: 0.9, green: 0.9, blue: 1)
    @State private var radialRadius: Double = 0.8
    @State private var backgroundImage = BackgroundImageOption.twitter
    @State private var hasCaption = false
    @State private var captionText = ""
    @State private var captionColor = Color.black
    @State private var captionFontSize: Double = 16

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

    enum BackgroundOption: String, CaseIterable, Identifiable {
        case color = "Color"
        case linear = "Linear Gradient"
        case radial = "Radial Gradient"
        case image = "Image"

        var id: String { rawValue }
    }

    enum BackgroundImageOption: String, CaseIterable, Identifiable {
        case twitter = "Twitter"
        case line = "LINE"

        var id: String { rawValue }

        var image: CGImage? {
            switch self {
            case .twitter:
                return UIImage(resource: .logoOfTwitterSvg).cgImage
            case .line:
                return UIImage(resource: .lineBrandIcon).cgImage
            }
        }
    }

    private var background: any QRCodeBackgroundDrawing {
        switch backgroundOption {
        case .color:
            return ColorQRCodeBackground(color: bgColor.cgColor!)
        case .linear:
            return LinearGradientQRCodeBackground(
                colors: [bgLinearStart.cgColor!, bgLinearEnd.cgColor!],
                start: CGPoint(x: 0, y: 0),
                end: CGPoint(x: 1, y: 1)
            )
        case .radial:
            return RadialGradientQRCodeBackground(
                colors: [bgRadialInner.cgColor!, bgRadialOuter.cgColor!],
                center: CGPoint(x: 0.5, y: 0.5),
                radius: CGFloat(radialRadius)
            )
        case .image:
            if let img = backgroundImage.image {
                return ImageQRCodeBackground(image: img, contentMode: .aspectFill)
            } else {
                return ColorQRCodeBackground(color: .init(gray: 1, alpha: 1))
            }
        }
    }

    private var qrCodeStyle: QRCodeStyle {
        QRCodeStyle(
            scale: Int(scale),
            background: background,
            foregroundColor: foregroundColor.cgColor!,
            dotStyle: selectedDotStyle.dotStyle,
            embeddedImage: hasEmbeddedImage ? selectedEmbeddedImage.image : nil,
            caption: hasCaption && !captionText.isEmpty ? QRCodeCaption(
                text: captionText,
                color: captionColor.cgColor!,
                fontName: nil,
                fontSize: CGFloat(captionFontSize),
                topMargin: 8,
                bottomMargin: 8
            ) : nil
        )
    }

    private var generatedCGImage: CGImage? {
        guard let url = URL(string: urlString) else { return nil }
        let generator = QRCodeGenerator(url: url)
        return try? generator.image(with: qrCodeStyle)
    }

    private var generatedQRCode: Image? {
        guard let cgImage = generatedCGImage else { return nil }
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

                    // 背景設定
                    backgroundSection

                    // 色設定（前景）
                    foregroundSection

                    // ドットスタイル
                    dotStyleSection

                    // 埋め込み画像
                    embeddedImageSection

                    // キャプション
                    captionSection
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
                if let url = shareURLForCurrentImage {
                    ShareLink(item: url) {
                        Label("Share / Save", systemImage: "square.and.arrow.up")
                    }
                    .buttonStyle(.borderedProminent)
                }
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

    private var backgroundSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Background")
                .font(.headline)

            Picker("Background", selection: $backgroundOption) {
                ForEach(BackgroundOption.allCases) { option in
                    Text(option.rawValue).tag(option)
                }
            }
            .pickerStyle(.segmented)

            Group {
                switch backgroundOption {
                case .color:
                    HStack {
                        Text("Color").font(.subheadline).foregroundColor(.secondary)
                        ColorPicker("Color", selection: $bgColor).labelsHidden()
                        Spacer()
                    }
                case .linear:
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Linear Gradient Colors").font(.subheadline).foregroundColor(.secondary)
                        HStack {
                            ColorPicker("Start", selection: $bgLinearStart).labelsHidden()
                            ColorPicker("End", selection: $bgLinearEnd).labelsHidden()
                            Spacer()
                        }
                    }
                case .radial:
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Radial Gradient Colors").font(.subheadline).foregroundColor(.secondary)
                        HStack {
                            ColorPicker("Inner", selection: $bgRadialInner).labelsHidden()
                            ColorPicker("Outer", selection: $bgRadialOuter).labelsHidden()
                            Spacer()
                        }
                        HStack {
                            Text("Radius").font(.subheadline).foregroundColor(.secondary)
                            Slider(value: $radialRadius, in: 0.1...1.2)
                        }
                    }
                case .image:
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Background Image").font(.subheadline).foregroundColor(.secondary)
                        Picker("Image", selection: $backgroundImage) {
                            ForEach(BackgroundImageOption.allCases) { option in
                                Text(option.rawValue).tag(option)
                            }
                        }
                        .pickerStyle(.segmented)
                    }
                }
            }
        }
    }

    private var foregroundSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Foreground")
                .font(.headline)
            HStack {
                Text("Color").font(.subheadline).foregroundColor(.secondary)
                ColorPicker("Foreground", selection: $foregroundColor).labelsHidden()
                Spacer()
            }
        }
    }

    private var captionSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Toggle("Caption", isOn: $hasCaption)
                .font(.headline)

            if hasCaption {
                VStack(alignment: .leading, spacing: 8) {
                    TextField("Enter caption", text: $captionText)
                        .textFieldStyle(.roundedBorder)
                        .autocapitalization(.none)
                        .disableAutocorrection(true)

                    HStack {
                        Text("Color").font(.subheadline).foregroundColor(.secondary)
                        ColorPicker("Caption Color", selection: $captionColor).labelsHidden()
                        Spacer()
                    }

                    HStack {
                        Text("Font Size")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                        Slider(value: $captionFontSize, in: 10...32, step: 1)
                        Text("\(Int(captionFontSize))")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                    }
                }
            }
        }
    }

    // Share handled by ShareLink with file URL
    private var shareURLForCurrentImage: URL? {
        guard let cg = generatedCGImage else { return nil }
        let uiImage = UIImage(cgImage: cg)
        guard let data = uiImage.pngData() else { return nil }
        let url = FileManager.default.temporaryDirectory
            .appendingPathComponent("qrcode-\(UUID().uuidString).png")
        do {
            try data.write(to: url, options: .atomic)
            return url
        } catch {
            return nil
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
