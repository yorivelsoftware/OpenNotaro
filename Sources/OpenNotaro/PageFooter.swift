import AppKit
import CoreText

struct PageFooter: Codable, Equatable {
    enum Alignment: String, Codable, CaseIterable, Identifiable {
        case left, center, right

        var id: Self { self }

        var label: String {
            switch self {
            case .left: "Sinistra"
            case .center: "Centro"
            case .right: "Destra"
            }
        }

        var textAlignment: NSTextAlignment {
            switch self {
            case .left: .left
            case .center: .center
            case .right: .right
            }
        }
    }

    static let pageToken = "{pagina}"
    static let totalToken = "{totale}"
    static let startRange = 1...999_999
    static let height: CGFloat = 39

    var text = Self.pageToken
    var alignment = Alignment.center
    var firstPage = 1

    func number(at index: Int) -> Int {
        min(max(firstPage, Self.startRange.lowerBound), Self.startRange.upperBound) + index
    }

    func label(at index: Int, pageCount: Int) -> String {
        text.replacingOccurrences(of: Self.pageToken, with: String(number(at: index)))
            .replacingOccurrences(of: Self.totalToken, with: String(pageCount))
    }

    func attributedLabel(at index: Int, pageCount: Int) -> NSAttributedString {
        let style = NSMutableParagraphStyle()
        style.alignment = alignment.textAlignment
        return NSAttributedString(string: label(at: index, pageCount: pageCount), attributes: [
            .font: NSFont.systemFont(ofSize: 10, weight: .medium),
            .foregroundColor: NSColor(calibratedWhite: 0.41, alpha: 1),
            .paragraphStyle: style
        ])
    }

    func fits(paper: Paper, pageCount: Int) -> Bool {
        let last = max(0, pageCount - 1)
        let bounds = attributedLabel(at: last, pageCount: pageCount).boundingRect(
            with: NSSize(width: paper.textSize.width, height: .greatestFiniteMagnitude),
            options: [.usesLineFragmentOrigin, .usesFontLeading]
        )
        return bounds.height <= Self.height
    }
}

final class PageNumberCell: NSTextAttachmentCell {
    static let character = "\u{FFFC}"
    static let canonicalText = "0"
    static let exportMarker = NSAttributedString.Key("OpenNotaro.RenderPageNumber")

    private let reservedSize: NSSize

    init(size: NSSize) {
        reservedSize = size
        super.init(textCell: "")
    }

    @available(*, unavailable)
    required init(coder: NSCoder) { fatalError() }

    override nonisolated var cellSize: NSSize { reservedSize }


    override func draw(withFrame frame: NSRect, in view: NSView?, characterIndex index: Int,
                       layoutManager: NSLayoutManager) {}

    static func render(in text: NSMutableAttributedString, range: NSRange, settings: PageFooter) {
        var style = text.fieldAttributes(in: range)
        let font = (style[.font] as? NSFont) ?? NSFont.systemFont(ofSize: 12)
        let attachment = NSTextAttachment()
        attachment.allowsTextAttachmentView = false
        let digits = String(settings.number(at: 9)).count
        let reserved = NSAttributedString(string: String(repeating: "8", count: digits), attributes: [.font: font])
        let size = NSSize(width: ceil(reserved.size().width), height: ceil(font.ascender - font.descender))
        attachment.bounds = NSRect(origin: NSPoint(x: 0, y: font.descender), size: size)
        attachment.attachmentCell = PageNumberCell(size: size)
        style[.attachment] = attachment
        style.removeValue(forKey: exportMarker)
        text.replaceCharacters(in: range, with: NSAttributedString(string: character, attributes: style))
    }

    static func canonical(_ text: NSAttributedString) -> NSAttributedString {
        var ranges: [NSRange] = []
        text.enumerateAttribute(.attachment, in: NSRange(location: 0, length: text.length)) { value, range, _ in
            if (value as? NSTextAttachment)?.attachmentCell is PageNumberCell { ranges.append(range) }
        }
        guard !ranges.isEmpty else { return text }
        let copy = NSMutableAttributedString(attributedString: text)
        for range in ranges.reversed() {
            var style = copy.fieldAttributes(in: range)
            style.removeValue(forKey: .attachment)
            copy.replaceCharacters(in: range, with: NSAttributedString(string: String(repeating: canonicalText, count: range.length), attributes: style))
        }
        return copy
    }
}


final class PageNumberLayoutManager: NSLayoutManager {
    override func drawGlyphs(forGlyphRange glyphs: NSRange, at origin: NSPoint) {
        super.drawGlyphs(forGlyphRange: glyphs, at: origin)
        guard let storage = textStorage, glyphs.length > 0 else { return }
        let characters = characterRange(forGlyphRange: glyphs, actualGlyphRange: nil)
        storage.enumerateAttribute(.attachment, in: characters) { value, range, _ in
            guard (value as? NSTextAttachment)?.attachmentCell is PageNumberCell else { return }
            let glyph = glyphIndexForCharacter(at: range.location)
            guard NSLocationInRange(glyph, glyphs),
                  let container = textContainer(forGlyphAt: glyph, effectiveRange: nil),
                  let page = container.textView?.superview as? PaperPage else { return }

            let line = lineFragmentRect(forGlyphAt: glyph, effectiveRange: nil)
            let offset = location(forGlyphAt: glyph)
            let size = attachmentSize(forGlyphAt: glyph)
            let style = storage.attributes(at: range.location, effectiveRange: nil)
            let font = (style[.font] as? NSFont) ?? NSFont.systemFont(ofSize: 12)
            let color = (style[.foregroundColor] as? NSColor) ?? .black
            let value = String(page.number)
            let fontKey = NSAttributedString.Key(kCTFontAttributeName as String)
            let colorKey = NSAttributedString.Key(kCTForegroundColorAttributeName as String)
            var styleForNumber: [NSAttributedString.Key: Any] = [fontKey: font, colorKey: color.cgColor]
            var label = CTLineCreateWithAttributedString(NSAttributedString(string: value, attributes: styleForNumber))
            let width = CTLineGetTypographicBounds(label, nil, nil, nil)
            if size.width > 0 && width > size.width {
                styleForNumber[fontKey] = NSFontManager.shared.convert(font, toSize: font.pointSize * size.width / width)
                label = CTLineCreateWithAttributedString(NSAttributedString(string: value, attributes: styleForNumber))
            }
            guard let context = NSGraphicsContext.current?.cgContext else { return }
            context.saveGState()
            context.translateBy(x: origin.x + line.minX + offset.x, y: origin.y + line.minY + offset.y)
            context.scaleBy(x: 1, y: -1)
            context.textMatrix = .identity
            context.textPosition = .zero
            CTLineDraw(label, context)
            context.restoreGState()
        }
    }
}
