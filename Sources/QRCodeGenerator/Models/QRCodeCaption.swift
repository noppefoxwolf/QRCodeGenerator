import Foundation
import CoreGraphics
import CoreText

/// Caption text rendered below the QR code area
public struct QRCodeCaption: Sendable {
    public let text: String
    public let color: CGColor
    public let fontName: String?
    /// Font size is in canvas units (same as pixels in current context)
    public let fontSize: CGFloat
    /// Extra margin above and below the text block (canvas units)
    public let topMargin: Int
    public let bottomMargin: Int

    public init(
        text: String,
        color: CGColor = CGColor(gray: 0, alpha: 1),
        fontName: String? = nil,
        fontSize: CGFloat = 16,
        topMargin: Int = 8,
        bottomMargin: Int = 8
    ) {
        self.text = text
        self.color = color
        self.fontName = fontName
        self.fontSize = fontSize
        self.topMargin = topMargin
        self.bottomMargin = bottomMargin
    }

    // MARK: - Measurement

    public func measureHeight(forWidth width: Int) -> Int {
        guard !text.isEmpty, width > 0 else { return 0 }
        let attributed = makeAttributedString()
        let framesetter = CTFramesetterCreateWithAttributedString(attributed as CFAttributedString)
        var fitRange = CFRange()
        let suggested = CTFramesetterSuggestFrameSizeWithConstraints(
            framesetter,
            CFRange(location: 0, length: attributed.length),
            nil,
            CGSize(width: CGFloat(width), height: .greatestFiniteMagnitude),
            &fitRange
        )
        let h = Int(ceil(suggested.height)) + topMargin + bottomMargin
        return h
    }

    // MARK: - Drawing

    public func draw(in context: CGContext, rect: CGRect) {
        guard !text.isEmpty, rect.width > 0, rect.height > 0 else { return }

        let attributed = makeAttributedString()
        let framesetter = CTFramesetterCreateWithAttributedString(attributed as CFAttributedString)

        // Flip context for CoreText
        context.saveGState()
        context.setAllowsAntialiasing(true)
        context.setShouldAntialias(true)
        context.textMatrix = .identity
        context.translateBy(x: 0, y: rect.origin.y + rect.height)
        context.scaleBy(x: 1, y: -1)

        // Paragraph is centered; draw within rect inset by margins
        let insetRect = CGRect(
            x: rect.minX + 4,
            y: rect.minY + CGFloat(bottomMargin),
            width: rect.width - 8,
            height: rect.height - CGFloat(topMargin + bottomMargin)
        )
        let path = CGMutablePath()
        path.addRect(insetRect)
        let frame = CTFramesetterCreateFrame(framesetter, CFRange(location: 0, length: attributed.length), path, nil)
        CTFrameDraw(frame, context)
        context.restoreGState()
    }

    // MARK: - Helpers

    private func makeAttributedString() -> NSAttributedString {
        let font: CTFont
        if let name = fontName as CFString? {
            font = CTFontCreateWithName(name, fontSize, nil)
        } else {
            font = CTFontCreateUIFontForLanguage(CTFontUIFontType.system, fontSize, nil) ?? CTFontCreateWithName("Helvetica" as CFString, fontSize, nil)
        }

        // Paragraph: centered, word wrap
        var alignment = CTTextAlignment.center
        var lineBreak = CTLineBreakMode.byWordWrapping
        var settings: [CTParagraphStyleSetting] = [
            CTParagraphStyleSetting(spec: .alignment, valueSize: MemoryLayout.size(ofValue: alignment), value: &alignment),
            CTParagraphStyleSetting(spec: .lineBreakMode, valueSize: MemoryLayout.size(ofValue: lineBreak), value: &lineBreak)
        ]
        let paragraph = CTParagraphStyleCreate(&settings, settings.count)

        let attributes: [NSAttributedString.Key: Any] = [
            NSAttributedString.Key(rawValue: kCTFontAttributeName as String): font,
            NSAttributedString.Key(rawValue: kCTForegroundColorAttributeName as String): color,
            NSAttributedString.Key(rawValue: kCTParagraphStyleAttributeName as String): paragraph
        ]
        return NSAttributedString(string: text, attributes: attributes)
    }
}
