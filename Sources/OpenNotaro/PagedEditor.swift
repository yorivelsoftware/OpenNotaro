import AppKit
import Combine
import PDFKit
import SwiftUI

struct VariableActivation {
    let link: FieldLink
    let offset: Int
    var forceVariable = false
}

final class ProtocolTextView: NSTextView {
    var finishVariableTyping: (() -> Void)?
    var openVariable: ((Int, Bool) -> Bool)?

    override func mouseDown(with event: NSEvent) {
        finishVariableTyping?()
        if event.clickCount == 2, let index = linkedCharacter(in: event), openVariable?(index, false) == true {
            return
        }
        super.mouseDown(with: event)
    }

    override func menu(for event: NSEvent) -> NSMenu? {
        let menu = super.menu(for: event)
        guard let index = linkedCharacter(in: event) else { return menu }
        let result = menu ?? NSMenu()
        let action = NSMenuItem(title: "Modifica variabile…", action: #selector(editVariable(_:)), keyEquivalent: "")
        action.target = self
        action.representedObject = index
        result.insertItem(action, at: 0)
        return result
    }

    @objc private func editVariable(_ sender: NSMenuItem) {
        if let index = sender.representedObject as? Int { _ = openVariable?(index, true) }
    }

    private func linkedCharacter(in event: NSEvent) -> Int? {
        guard let layoutManager, let textContainer, let textStorage else { return nil }
        let local = convert(event.locationInWindow, from: nil)
        let origin = textContainerOrigin
        let point = NSPoint(x: local.x - origin.x, y: local.y - origin.y)
        let glyph = layoutManager.glyphIndex(for: point, in: textContainer)
        let pageGlyphs = layoutManager.glyphRange(for: textContainer)
        guard NSLocationInRange(glyph, pageGlyphs),
              layoutManager.boundingRect(forGlyphRange: NSRange(location: glyph, length: 1), in: textContainer).contains(point)
        else { return nil }
        let index = layoutManager.characterIndexForGlyph(at: glyph)
        guard index < textStorage.length,
              textStorage.attribute(.linkedField, at: index, effectiveRange: nil) != nil else { return nil }
        return index
    }
}

final class PaperPage: NSView {
    let textView: NSTextView
    let container: NSTextContainer
    let paper: Paper
    let index: Int
    var footer: PageFooter {
        didSet { if oldValue != footer { needsDisplay = true; textView.needsDisplay = true } }
    }
    var pageCount = 1 {
        didSet { if oldValue != pageCount { needsDisplay = true } }
    }
    var editFooter: ((Int) -> Void)?
    var number: Int { footer.number(at: index) }

    override var isFlipped: Bool { true }
    override var isOpaque: Bool { true }

    init(paper: Paper, index: Int, manager: NSLayoutManager, editable: Bool, footer: PageFooter) {
        self.paper = paper
        self.index = index
        self.footer = footer
        let textSize = paper.textSize
        let margins = paper.margins
        container = NSTextContainer(size: textSize)
        container.lineFragmentPadding = 0
        container.widthTracksTextView = false
        container.heightTracksTextView = false
        manager.addTextContainer(container)
        let textFrame = NSRect(origin: NSPoint(x: margins.left, y: margins.top), size: textSize)
        textView = ProtocolTextView(frame: textFrame, textContainer: container)
        super.init(frame: NSRect(origin: .zero, size: Paper.size))
        textView.minSize = textSize
        textView.maxSize = textSize
        textView.isVerticallyResizable = false
        textView.isHorizontallyResizable = false
        textView.autoresizingMask = []
        textView.drawsBackground = false
        textView.isRichText = true
        textView.isEditable = editable
        textView.isSelectable = editable
        textView.allowsUndo = editable
        textView.importsGraphics = false
        textView.usesFontPanel = false
        textView.isAutomaticQuoteSubstitutionEnabled = false
        textView.isAutomaticDashSubstitutionEnabled = false
        textView.isAutomaticTextReplacementEnabled = false
        textView.insertionPointColor = NSColor(calibratedRed: 0.13, green: 0.25, blue: 0.47, alpha: 1)
        textView.typingAttributes = Sample.attributes(paper)
        textView.setAccessibilityLabel("Testo dell’atto, pagina \(index + 1)")
        addSubview(textView)
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) { fatalError() }

    override func mouseDown(with event: NSEvent) {
        let local = convert(event.locationInWindow, from: nil)
        if event.clickCount == 2 && local.y >= bounds.height - 61, let editFooter {
            editFooter(index)
        } else {
            super.mouseDown(with: event)
        }
    }

    override func draw(_ dirtyRect: NSRect) {
        NSColor.white.setFill()
        dirtyRect.fill()
        if textView.isEditable {
            NSColor(calibratedRed: 0.83, green: 0.86, blue: 0.88, alpha: 1).setStroke()
            NSBezierPath(rect: bounds.insetBy(dx: 0.5, dy: 0.5)).stroke()
        }

        if paper == .protocolSheet {
            let margins = paper.margins
            let right = bounds.width - margins.right
            let outerMargin: CGFloat = 28
            let bottom = margins.top + paper.textSize.height
            let rules = NSBezierPath()
            rules.lineWidth = 0.42
            for line in 1...Paper.protocolLines {
                let y = margins.top + CGFloat(line) * Paper.lineHeight - 3
                rules.move(to: NSPoint(x: outerMargin, y: y))
                rules.line(to: NSPoint(x: bounds.width - outerMargin, y: y))
            }
            NSColor(calibratedRed: 0.76, green: 0.80, blue: 0.86, alpha: 1).setStroke()
            rules.stroke()

            let edge = NSBezierPath()
            edge.lineWidth = 0.8
            for x in [margins.left - 5, right + 5] {
                edge.move(to: NSPoint(x: x, y: margins.top - 21))
                edge.line(to: NSPoint(x: x, y: bottom + 14))
            }
            NSColor(calibratedRed: 0.33, green: 0.40, blue: 0.50, alpha: 0.85).setStroke()
            edge.stroke()
        }

        footer.attributedLabel(at: index, pageCount: pageCount)
            .draw(with: NSRect(x: paper.margins.left, y: bounds.height - 44,
                               width: paper.textSize.width, height: PageFooter.height),
                  options: [.usesLineFragmentOrigin, .truncatesLastVisibleLine], context: nil)
    }
}

final class PageCanvas: NSView {
    let storage = NSTextStorage()
    let manager = PageNumberLayoutManager()
    var pages: [PaperPage] = []
    var paper: Paper
    var footer = PageFooter() {
        didSet { for page in pages { page.footer = footer } }
    }
    var editFooter: ((Int) -> Void)?
    let editable: Bool
    var appendPage: ((NSTextView) -> Void)?
    var removePage: ((NSTextView, NSTextView) -> Void)?
    var viewportWidth: CGFloat = 0
    private let gap: CGFloat = 22

    override var isFlipped: Bool { true }
    init(paper: Paper = .protocolSheet, editable: Bool = true) {
        self.paper = paper
        self.editable = editable
        super.init(frame: .zero)
        manager.allowsNonContiguousLayout = false
        storage.addLayoutManager(manager)
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) { fatalError() }

    func reset(paper: Paper, text: NSAttributedString, footer: PageFooter = PageFooter()) {
        for (index, page) in pages.enumerated().reversed() {
            manager.removeTextContainer(at: index)
            page.removeFromSuperview()
        }
        pages.removeAll()
        self.paper = paper
        self.footer = footer
        storage.setAttributedString(text)
        repaginate()
    }

    func repaginate() {
        if pages.isEmpty { addPage() }
        let length = manager.numberOfGlyphs
        let endsWithBreak = storage.string.hasSuffix("\u{000C}")
        while let last = pages.last {
            let range = manager.glyphRange(for: last.container)
            guard range.length > 0 && (NSMaxRange(range) < length || endsWithBreak) else { break }
            addPage()
        }

        while pages.count > 1, let last = pages.last,
              manager.glyphRange(for: last.container).length == 0,
              manager.extraLineFragmentTextContainer !== last.container {
            if endsWithBreak,
               manager.glyphRange(for: pages[pages.count - 2].container).length > 0 { break }
            if let previous = pages.dropLast().last { removePage?(last.textView, previous.textView) }
            manager.removeTextContainer(at: pages.count - 1)
            pages.removeLast()
            last.removeFromSuperview()
        }
        arrange()
    }

    func arrange() {
        let width = max(viewportWidth, Paper.size.width + 2 * gap)
        let height = CGFloat(pages.count) * (Paper.size.height + gap) + gap
        let size = NSSize(width: width, height: height)
        if frame.size != size { setFrameSize(size) }
        let x = (width - Paper.size.width) / 2
        for (index, page) in pages.enumerated() {
            page.pageCount = pages.count
            page.setFrameOrigin(NSPoint(x: x, y: gap + CGFloat(index) * (Paper.size.height + gap)))
        }
    }

    private func addPage() {
        let page = PaperPage(paper: paper, index: pages.count, manager: manager, editable: editable, footer: footer)
        page.clipsToBounds = true
        if editable { page.editFooter = { [weak self] index in self?.editFooter?(index) } }
        pages.append(page)
        addSubview(page)
        appendPage?(page.textView)
    }
}

final class EditorScrollView: NSScrollView {
    let canvas = PageCanvas()

    init() {
        super.init(frame: .zero)
        documentView = canvas
        clipsToBounds = true
        contentView.clipsToBounds = true
        let backdrop = NSColor(calibratedRed: 0.90, green: 0.93, blue: 0.94, alpha: 1)
        drawsBackground = true
        backgroundColor = backdrop
        contentView.backgroundColor = backdrop
        hasVerticalScroller = true
        hasHorizontalScroller = true
        scrollerStyle = .overlay
        allowsMagnification = true
        minMagnification = 0.50
        maxMagnification = 1.60
        borderType = .noBorder
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) { fatalError() }

    override func layout() {
        super.layout()
        let width = contentView.bounds.width
        if width > 0 && abs(canvas.viewportWidth - width) > 0.75 {
            canvas.viewportWidth = width
            canvas.arrange()
        }
    }
}

final class EditorController: NSObject, ObservableObject, NSTextViewDelegate {
    struct Format: Equatable {
        var font = DocumentTypography.bodyFamily
        var size = 12
        var bold = false
        var italic = false
        var underline = false
        var strike = false
        var script = 0
        var alignment: NSTextAlignment = .left
    }

    struct Position: Equatable {
        var page = 1
        var pageCount = 1
        var words = 0
    }

    let scroll = EditorScrollView()
    let history = UndoManager()
    private var canvas: PageCanvas { scroll.canvas }
    private var storage: NSTextStorage { canvas.storage }
    private var activeTextView: NSTextView? {
        focusedTextView ?? canvas.pages.first?.textView
    }
    private weak var focusedTextView: NSTextView?
    private var loadingDocument = false
    private var publishTask: DispatchWorkItem?
    private var zoomObserver: NSObjectProtocol?
    private var isTemplate = false
    private var generatedFields: Set<UUID> = []
    private var clickableComponents: Set<UUID> = []
    private var fieldValues: [UUID: String] = [:]
    private var occurrenceText: [UUID: String] = [:]
    private var inlineOccurrence: UUID?
    private var articleFields: [FieldDefinition] = []
    private var pageNumberFields: Set<UUID> = []
    private var articleNumbers: [UUID: String] = [:]
    private var dismissedClause: ClauseCommand?
    let variableActivated = PassthroughSubject<VariableActivation, Never>()
    let footerActivated = PassthroughSubject<Int, Never>()

    @Published private(set) var position = Position()
    @Published private(set) var format = Format()
    @Published private(set) var selectedField: UUID?
    @Published private(set) var zoom = 0.91
    @Published private(set) var showsFormatting = false
    @Published private(set) var showsVariableMarks = true
    @Published private(set) var clausePicker: ClausePicker?
    var clauseSuggestions: ((String) -> [Clause])?
    var chooseClause: ((Clause, NSRange) -> Void)?

    var selectedRange: NSRange { activeTextView?.selectedRange() ?? NSRange(location: 0, length: 0) }

    var didEdit: ((RichDocument, [UUID: String]) -> Void)?

    override init() {
        super.init()
        canvas.editFooter = { [weak self] index in self?.footerActivated.send(index) }
        canvas.appendPage = { [weak self] view in
            view.delegate = self
            (view as? ProtocolTextView)?.finishVariableTyping = { [weak self] in self?.inlineOccurrence = nil }
            (view as? ProtocolTextView)?.openVariable = { [weak self, weak view] index, force in
                guard let self, let view else { return false }
                return self.activateVariable(at: index, in: view, force: force)
            }
        }
        canvas.removePage = { [weak self] removed, previous in
            guard let self, self.focusedTextView === removed else { return }
            self.focusedTextView = previous
            if removed.window?.firstResponder === removed { previous.window?.makeFirstResponder(previous) }
        }
        scroll.magnification = zoom
        zoomObserver = NotificationCenter.default.addObserver(
            forName: NSScrollView.didEndLiveMagnifyNotification, object: scroll, queue: .main
        ) { [weak self] _ in
            guard let self else { return }
            self.zoom = self.scroll.magnification
            self.scroll.needsLayout = true
        }
    }

    deinit {
        if let zoomObserver { NotificationCenter.default.removeObserver(zoomObserver) }
    }

    func load(_ document: ActDocument, resetPosition: Bool = true) {
        loadingDocument = true
        isTemplate = document.isTemplate
        pageNumberFields = Set(document.fields.lazy.filter { $0.type == .pageNumber }.map(\.id))
        articleFields = document.fields.filter { $0.type == .articleNumber }
        articleNumbers = Articles.numbers(in: document.body.spans, fields: articleFields)
        generatedFields = Set(document.fields.filter { $0.type.isGenerated }.map(\.id))
        clickableComponents = Set(document.fields.filter { $0.recordBinding != nil || FieldType.openingComponents.contains($0.type) }.map(\.id))
        fieldValues.removeAll()
        occurrenceText = document.occurrenceText ?? [:]
        inlineOccurrence = nil
        clausePicker = nil
        dismissedClause = nil
        if resetPosition {
            history.removeAllActions()
            selectedField = nil
        }
        let original = document.body.attributed()
        document.paper.apply(to: original)
        if resetPosition || canvas.paper != document.paper || canvas.pages.isEmpty {
            focusedTextView = nil
            canvas.reset(paper: document.paper, text: original, footer: document.footer)
        } else {
            canvas.footer = document.footer
            storage.setAttributedString(original)
        }
        for field in document.fields where field.type != .pageNumber {
            replaceLinkedText(field, with: isTemplate && field.type != .articleNumber ? field.placeholder : document.output(for: field) ?? field.placeholder)
        }
        renderPageNumbers()
        canvas.repaginate()
        refreshHighlights()
        if resetPosition {
            scroll.contentView.scroll(to: .zero)
            scroll.reflectScrolledClipView(scroll.contentView)
        }
        loadingDocument = false
        publishStatus()
    }

    func setZoom(_ amount: Double) {
        zoom = min(max(amount, scroll.minMagnification), scroll.maxMagnification)
        let visible = scroll.documentVisibleRect
        scroll.setMagnification(zoom, centeredAt: NSPoint(x: visible.midX, y: visible.midY))
        scroll.needsLayout = true
        scroll.layoutSubtreeIfNeeded()
    }

    func changePaper(_ document: ActDocument) {
        let range = activeTextView?.selectedRange() ?? NSRange(location: 0, length: 0)
        load(document, resetPosition: false)
        go(to: range, focus: false)
        reportEdits()
    }

    func updateField(_ field: FieldDefinition, raw: String) {
        replaceLinkedText(field, with: displayValue(field, raw: raw))
        edited()
    }

    func synchronizeFieldValues(in document: ActDocument) {
        pageNumberFields = Set(document.fields.lazy.filter { $0.type == .pageNumber }.map(\.id))
        generatedFields = Set(document.fields.filter(\.type.isGenerated).map(\.id))
        clickableComponents = Set(document.fields.filter { $0.recordBinding != nil || FieldType.openingComponents.contains($0.type) }.map(\.id))
        for field in document.fields where field.type != .articleNumber {
            fieldValues[field.id] = isTemplate ? field.placeholder : document.output(for: field) ?? field.placeholder
        }
    }

    func updateGeneratedFields(in document: ActDocument) {
        synchronizeFieldValues(in: document)
        for field in document.fields where field.type.isGenerated && field.type != .articleNumber && field.type != .pageNumber {
            replaceLinkedText(field, with: document.output(for: field) ?? field.placeholder)
        }
        edited()
    }

    func renameField(_ field: FieldDefinition) {
        replaceLinkedText(field, with: field.placeholder)
        edited()
    }

    func deleteDefinition(_ field: FieldDefinition) {
        storage.beginEditing()
        for (link, range) in links() where link.field == field.id {
            storage.removeAttribute(.linkedField, range: range)
        }
        storage.endEditing()
        edited()
    }

    func insertField(_ field: FieldDefinition, raw: String = "", resolved: String? = nil) {
        guard let view = activeTextView else { return }
        if field.type.isGenerated { generatedFields.insert(field.id) }
        if field.recordBinding != nil || FieldType.openingComponents.contains(field.type) { clickableComponents.insert(field.id) }
        var range = editableSelection(in: view)
        if field.recordBinding != nil && links().contains(where: { NSIntersectionRange($0.1, range).length > 0 }) {
            range = NSRange(location: NSMaxRange(range), length: 0)
        }
        var style = view.typingAttributes
        style.removeValue(forKey: .attachment)
        style[.linkedField] = FieldLink(field: field.id).raw
        let value = isTemplate && field.type != .articleNumber && field.type != .pageNumber
            ? field.placeholder : resolved ?? displayValue(field, raw: raw)
        if field.type == .pageNumber { pageNumberFields.insert(field.id) }
        fieldValues[field.id] = value
        replace(range, with: NSAttributedString(string: value, attributes: style), in: view)
    }

    func selectField(_ id: UUID) {
        selectedField = id
        guard let (_, range) = links().first(where: { $0.0.field == id }) else { return }
        go(to: range, focus: false)
        refreshHighlights()
    }

    func unlinkSelection() {
        guard let view = activeTextView,
              let (link, range) = link(around: view.selectedRange()),
              !articleFields.contains(where: { $0.id == link.field }) else { return }
        let text = NSMutableAttributedString(attributedString: storage.attributedSubstring(from: range))
        if pageNumberFields.contains(link.field), occurrenceText[link.occurrence] == nil {
            var style = text.fieldAttributes(in: NSRange(location: 0, length: text.length))
            style.removeValue(forKey: .attachment)
            text.setAttributedString(NSAttributedString(string: pageNumber(for: link) ?? "", attributes: style))
        }
        text.removeAttribute(.linkedField, range: NSRange(location: 0, length: text.length))
        replace(range, with: text, in: view)
    }

    func selectedText() -> NSAttributedString? {
        guard let view = activeTextView, view.selectedRange().length > 0 else { return nil }
        let range = view.selectedRange()
        let selection = NSMutableAttributedString(attributedString: storage.attributedSubstring(from: range))
        for (_, linked) in links() {
            let overlap = NSIntersectionRange(linked, range)
            if overlap.length > 0 && overlap != linked {
                selection.removeAttribute(.linkedField, range: NSRange(location: overlap.location - range.location,
                                                                       length: overlap.length))
            }
        }
        return selection
    }

    func insertClause(_ clause: Clause) {
        insertClauseText(clause.body.attributed())
    }

    func insertClauseText(_ text: NSMutableAttributedString, replacing range: NSRange? = nil) {
        guard let view = activeTextView else { return }
        dismissClausePicker()
        canvas.paper.apply(to: text)
        replace(range ?? editableSelection(in: view), with: text, in: view)
    }

    func confirmClause(_ clause: Clause) {
        guard let picker = clausePicker, picker.items.contains(where: { $0.id == clause.id }),
              ClauseCommand.find(in: storage.string, caret: selectedRange) == picker.command else { return }
        chooseClause?(clause, picker.command.range)
    }

    func dismissClausePicker() {
        dismissedClause = clausePicker?.command
        clausePicker = nil
    }

    func toggleVariableMarks() {
        showsVariableMarks.toggle()
        refreshHighlights()
    }

    func matches(_ text: String) -> [NSRange] {
        guard !text.isEmpty else { return [] }
        let source = storage.string as NSString
        var matches: [NSRange] = []
        var start = 0
        while start < source.length {
            let range = source.range(of: text, options: [.caseInsensitive, .diacriticInsensitive],
                                     range: NSRange(location: start, length: source.length - start))
            guard range.location != NSNotFound else { break }
            matches.append(range)
            start = NSMaxRange(range)
        }
        return matches
    }

    func go(to range: NSRange, focus: Bool = true) {
        guard range.location >= 0, range.location <= storage.length else { return }
        canvas.repaginate()
        let glyph = range.location < storage.length ? canvas.manager.glyphIndexForCharacter(at: range.location)
            : max(0, canvas.manager.numberOfGlyphs - 1)
        let page = range.location == storage.length && storage.string.hasSuffix("\u{000C}")
            ? canvas.pages.last
            : canvas.pages.first { NSLocationInRange(glyph, canvas.manager.glyphRange(for: $0.container)) }
                ?? canvas.pages.last
        guard let page else { return }
        if focus { page.window?.makeFirstResponder(page.textView) }
        focusedTextView = page.textView
        let bounded = NSRange(location: range.location, length: min(range.length, storage.length - range.location))
        page.textView.setSelectedRange(bounded)
        page.textView.scrollRangeToVisible(bounded)
        publishStatus()
    }

    func replaceAll(_ search: String, with replacement: String) {
        guard let view = activeTextView else { return }
        let linked = links()
        let replaceable = matches(search).filter { candidate in
            !linked.contains { NSIntersectionRange(candidate, $0.1).length > 0 }
        }
        for range in replaceable.reversed() {
            let style = storage.attributes(at: range.location, effectiveRange: nil)
            replace(range, with: NSAttributedString(string: replacement, attributes: style), in: view, refresh: false)
        }
        if !replaceable.isEmpty { edited() }
    }

    func setFamily(_ family: String) {
        alterFont { font in
            let manager = NSFontManager.shared
            return manager.convert(font, toFamily: family)
        }
    }

    func setSize(_ size: Double) {
        let maximum: Double = canvas.paper == .protocolSheet ? 21 : 72
        alterFont { NSFontManager.shared.convert($0, toSize: min(max(size, 8), maximum)) }
    }

    func toggleBold() { toggleFontTrait(.boldFontMask, enabled: !format.bold) }
    func toggleItalic() { toggleFontTrait(.italicFontMask, enabled: !format.italic) }

    func toggleUnderline() {
        updateFormatting(keys: [.underlineStyle]) { attributes in
            attributes[.underlineStyle] = self.format.underline ? 0 : NSUnderlineStyle.single.rawValue
        }
    }

    func toggleStrike() {
        updateFormatting(keys: [.strikethroughStyle]) { attributes in
            attributes[.strikethroughStyle] = self.format.strike ? 0 : NSUnderlineStyle.single.rawValue
        }
    }

    func toggleScript(_ level: Int) {
        updateFormatting(keys: [.superscript]) { attributes in
            attributes[.superscript] = self.format.script == level ? 0 : level
        }
    }

    func setInk(_ color: NSColor) {
        updateFormatting(keys: [.foregroundColor]) { $0[.foregroundColor] = color }
    }

    func setHighlight(_ color: NSColor?) {
        updateFormatting(keys: [.backgroundColor]) { $0[.backgroundColor] = color }
    }

    func clearCharacterStyle() {
        let keys: [NSAttributedString.Key] = [.font, .foregroundColor, .backgroundColor,
                                               .underlineStyle, .strikethroughStyle, .superscript]
        updateFormatting(keys: keys) { attributes in
            for key in keys { attributes.removeValue(forKey: key) }
            attributes[.font] = Sample.attributes(self.canvas.paper)[.font]
            attributes[.foregroundColor] = NSColor.black
        }
    }

    func changeIndent(_ delta: CGFloat) {
        updateFormatting(keys: [.paragraphStyle], wholeParagraph: true) { attributes in
            let paragraph = self.canvas.paper.paragraph(from: attributes[.paragraphStyle] as? NSParagraphStyle)
                .mutableCopy() as! NSMutableParagraphStyle
            let upper = self.canvas.paper.textSize.width / 2
            paragraph.headIndent = min(upper, max(0, paragraph.headIndent + delta))
            paragraph.firstLineHeadIndent = min(upper, max(0, paragraph.firstLineHeadIndent + delta))
            attributes[.paragraphStyle] = paragraph
        }
    }

    func cut() { activeTextView?.cut(nil) }
    func copy() { activeTextView?.copy(nil) }
    func paste() { activeTextView?.paste(nil) }
    func pastePlain() { activeTextView?.pasteAsPlainText(nil) }

    func openListPanel() { usePlatformPanel { $0.orderFrontListPanel(nil) } }
    func openLinkPanel() { usePlatformPanel { $0.orderFrontLinkPanel(nil) } }
    func openTablePanel() { usePlatformPanel { $0.orderFrontTablePanel(nil) } }
    func openSpacingPanel() { usePlatformPanel { $0.orderFrontSpacingPanel(nil) } }

    private func usePlatformPanel(_ perform: (NSTextView) -> Void) {
        guard let view = activeTextView else { return }
        view.window?.makeFirstResponder(view)
        perform(view)
    }

    func toggleFormattingMarks() {
        showsFormatting.toggle()
        canvas.manager.showsInvisibleCharacters = showsFormatting
    }

    func insertText(_ value: String) {
        guard let view = activeTextView, !value.isEmpty else { return }
        var range = editableSelection(in: view)
        if links().contains(where: { NSIntersectionRange($0.1, range).length > 0 }) {
            range = NSRange(location: NSMaxRange(range), length: 0)
        }
        var style = view.typingAttributes
        style.removeValue(forKey: .linkedField)
        style.removeValue(forKey: .attachment)
        replace(range, with: NSAttributedString(string: value, attributes: style), in: view)
    }

    func insertPageBreak() { insertText("\u{000C}") }
    func selectAll() { activeTextView?.selectAll(nil) }

    func fitPageWidth() {
        let width = scroll.contentView.frame.width
        if width > 0 { setZoom((width - 44) / Paper.size.width) }
    }

    func setAlignment(_ alignment: NSTextAlignment) {
        updateFormatting(keys: [.paragraphStyle], wholeParagraph: true) { attributes in
            let paragraph = self.canvas.paper.paragraph(from: attributes[.paragraphStyle] as? NSParagraphStyle)
                .mutableCopy() as! NSMutableParagraphStyle
            paragraph.alignment = alignment
            attributes[.paragraphStyle] = paragraph
        }
    }

    func applyHeading(_ level: Int) {
        let sizes: [CGFloat] = [12, 18, 14]
        guard sizes.indices.contains(level) else { return }
        updateFormatting(keys: [.font, .paragraphStyle], wholeParagraph: true) { attributes in
            let paragraph = self.canvas.paper.paragraph(from: attributes[.paragraphStyle] as? NSParagraphStyle)
                .mutableCopy() as! NSMutableParagraphStyle
            paragraph.headerLevel = level
            attributes[.paragraphStyle] = paragraph
            attributes[.font] = level == 0 ? DocumentTypography.bodyFont(sizes[level])
                : DocumentTypography.titleFont(sizes[level])
        }
    }

    private func startBodyAfterHeading(in view: NSTextView) -> Bool {
        let selection = view.selectedRange()
        let source = storage.string as NSString
        guard selection.length == 0, selection.location > 0, selection.location <= source.length,
              let style = view.typingAttributes[.paragraphStyle] as? NSParagraphStyle,
              style.headerLevel > 0 else { return false }
        if selection.location < source.length {
            guard let next = UnicodeScalar(source.character(at: selection.location)),
                  CharacterSet.newlines.contains(next) else { return false }
        }
        let previous = UnicodeScalar(source.character(at: selection.location - 1))
        guard previous.map({ !CharacterSet.newlines.contains($0) }) ?? true else { return false }
        insertText("\n")
        applyHeading(0)
        return true
    }

    func undo() { history.undo() }
    func redo() { history.redo() }

    func undoManager(for view: NSTextView) -> UndoManager? { history }

    func textDidBeginEditing(_ notification: Notification) {
        focusedTextView = notification.object as? NSTextView
        publishStatus()
    }

    func textDidChange(_ notification: Notification) {
        guard !loadingDocument, let view = notification.object as? NSTextView else { return }
        focusedTextView = view
        edited()
    }

    func textViewDidChangeSelection(_ notification: Notification) {
        guard !loadingDocument, let view = notification.object as? NSTextView else { return }
        if view.window?.firstResponder === view { focusedTextView = view }
        if let id = inlineOccurrence {
            let caret = view.selectedRange()
            let inVariable = links().contains { link, range in
                link.occurrence == id && caret.location >= range.location && NSMaxRange(caret) <= NSMaxRange(range)
            }
            if !inVariable { inlineOccurrence = nil }
        }
        publishStatus()
    }

    func textView(_ textView: NSTextView, doCommandBy commandSelector: Selector) -> Bool {
        updateClausePicker()
        if let picker = clausePicker {
            if commandSelector == #selector(NSResponder.cancelOperation(_:)) {
                dismissClausePicker()
                return true
            }
            if commandSelector == #selector(NSResponder.insertNewline(_:)), let clause = picker.selection {
                confirmClause(clause)
                return true
            }
            if !picker.items.isEmpty && (commandSelector == #selector(NSResponder.moveDown(_:))
                                         || commandSelector == #selector(NSResponder.moveUp(_:))) {
                let step = commandSelector == #selector(NSResponder.moveDown(_:)) ? 1 : -1
                clausePicker?.selectedIndex = (picker.selectedIndex + step + picker.items.count) % picker.items.count
                return true
            }
        }
        if commandSelector == #selector(NSResponder.insertNewline(_:)), startBodyAfterHeading(in: textView) { return true }
        guard commandSelector == #selector(NSResponder.cancelOperation(_:)), inlineOccurrence != nil else { return false }
        inlineOccurrence = nil
        return true
    }

    func textView(_ textView: NSTextView, shouldChangeTextIn affected: NSRange,
                  replacementString: String?) -> Bool {
        guard let replacementString else { return true }
        let touched = links().filter { link, range in
            if affected.length == 0 {
                if inlineOccurrence == link.occurrence && [range.location, NSMaxRange(range)].contains(affected.location) {
                    return true
                }
                return affected.location > range.location && affected.location < NSMaxRange(range)
            }
            return NSIntersectionRange(range, affected).length > 0
        }
        if let (link, range) = touched.first {
            let articleTouched = touched.contains { item in articleFields.contains { $0.id == item.0.field } }
            if articleTouched {
                guard replacementString.isEmpty,
                      touched.allSatisfy({ NSIntersectionRange(affected, $0.1) == $0.1 }) else { return false }
                applyArticleDeletion(affected, in: textView)
                return false
            }
            if pageNumberFields.contains(link.field), occurrenceText[link.occurrence] == nil,
               !replacementString.isEmpty { return false }
            let contained = affected.location >= range.location && NSMaxRange(affected) <= NSMaxRange(range)
            if !isTemplate && touched.count == 1 && contained && !(affected == range && replacementString.isEmpty) {
                let whole = (storage.string as NSString).substring(with: range) as NSString
                let relative = NSRange(location: affected.location - range.location, length: affected.length)
                let newText = whole.replacingCharacters(in: relative, with: replacementString)
                if newText.filled != nil {
                    setOccurrenceText(newText == fieldValues[link.field] ? nil : newText, link: link)
                    inlineOccurrence = link.occurrence
                    let caret = affected.location + replacementString.utf16.count
                    go(to: NSRange(location: caret, length: 0), focus: true)
                    return false
                }
            }
            let deletingWholeFields = replacementString.isEmpty && touched.allSatisfy {
                NSIntersectionRange(affected, $0.1) == $0.1
            }
            if !deletingWholeFields {
                selectedField = link.field
                refreshHighlights()
                return false
            }
        }
        inlineOccurrence = nil
        var style = textView.typingAttributes
        style.removeValue(forKey: .linkedField)
        style.removeValue(forKey: .attachment)
        textView.typingAttributes = style
        return true
    }

    func setOccurrenceText(_ value: String?, link: FieldLink) {
        guard !articleFields.contains(where: { $0.id == link.field }),
              let (_, range) = links().first(where: { $0.0 == link }),
              let visible = value ?? (pageNumberFields.contains(link.field) ? PageNumberCell.canonicalText : fieldValues[link.field])
        else { return }
        let previous = occurrenceText[link.occurrence]
        guard value != previous else { return }
        history.registerUndo(withTarget: self) { $0.setOccurrenceText(previous, link: link) }
        occurrenceText[link.occurrence] = value
        var style = storage.fieldAttributes(in: range)
        style.removeValue(forKey: .attachment)
        storage.replaceCharacters(in: range, with: NSAttributedString(string: visible, attributes: style))
        edited()
    }

    private func activateVariable(at index: Int, in view: NSTextView, force: Bool) -> Bool {
        guard let (link, range) = links().first(where: { NSLocationInRange(index, $0.1) }) else { return false }
        focusedTextView = view
        view.window?.makeFirstResponder(view)
        view.setSelectedRange(NSRange(location: index, length: 0))
        selectedField = link.field
        refreshHighlights()
        variableActivated.send(VariableActivation(link: link, offset: index - range.location, forceVariable: force))
        return true
    }

    private func displayValue(_ field: FieldDefinition, raw: String) -> String {
        field.formatted(raw) ?? field.placeholder
    }

    private func replaceLinkedText(_ field: FieldDefinition, with value: String) {
        fieldValues[field.id] = value
        storage.replaceLinkedValue(for: field, with: value, overrides: occurrenceText)
    }

    private func links() -> [(FieldLink, NSRange)] {
        var spans: [(FieldLink, NSRange)] = []
        storage.enumerateAttribute(.linkedField, in: NSRange(location: 0, length: storage.length)) { value, range, _ in
            if let link = FieldLink(raw: value) { spans.append((link, range)) }
        }
        return spans
    }

    private func link(around selection: NSRange) -> (FieldLink, NSRange)? {
        links().first { _, range in
            selection.length == 0 ? NSLocationInRange(selection.location, range)
                : NSIntersectionRange(selection, range).length > 0
        }
    }

    private func editableSelection(in view: NSTextView) -> NSRange {
        var selection = view.selectedRange()
        for (_, linkRange) in links() {
            if selection.length == 0 && selection.location > linkRange.location
                && selection.location < NSMaxRange(linkRange) {
                selection.location = NSMaxRange(linkRange)
            } else if NSIntersectionRange(selection, linkRange).length > 0 {
                selection = NSUnionRange(selection, linkRange)
            }
        }
        return selection
    }

    private func replace(_ range: NSRange, with text: NSAttributedString, in view: NSTextView, refresh: Bool = true) {
        guard range.location <= storage.length, range.length <= storage.length - range.location else { return }
        let original = storage.attributedSubstring(from: range)
        history.registerUndo(withTarget: self) { controller in
            controller.replace(NSRange(location: range.location, length: text.length), with: original, in: view)
        }
        storage.replaceCharacters(in: range, with: text)
        focusedTextView = view
        if refresh {
            edited()
            go(to: NSRange(location: range.location + text.length, length: 0), focus: false)
        }
    }

    private func toggleFontTrait(_ trait: NSFontTraitMask, enabled: Bool) {
        alterFont { enabled ? NSFontManager.shared.convert($0, toHaveTrait: trait)
            : NSFontManager.shared.convert($0, toNotHaveTrait: trait) }
    }

    private func alterFont(_ change: (NSFont) -> NSFont) {
        updateFormatting(keys: [.font]) { attributes in
            let current = attributes[.font] as? NSFont ?? NSFont.systemFont(ofSize: 12)
            attributes[.font] = change(current)
        }
    }

    private func updateFormatting(keys: [NSAttributedString.Key], wholeParagraph: Bool = false,
                                  _ update: (inout [NSAttributedString.Key: Any]) -> Void) {
        guard let view = activeTextView else { return }
        var style = view.typingAttributes
        update(&style)
        style.removeValue(forKey: .linkedField)
        view.typingAttributes = style
        var range = view.selectedRange()
        if wholeParagraph && storage.length > 0 {
            range = (storage.string as NSString).paragraphRange(for: range)
        }
        if range.length > 0 {
            let original = storage.attributedSubstring(from: range)
            let formatted = NSMutableAttributedString(attributedString: original)
            original.enumerateAttributes(in: NSRange(location: 0, length: original.length)) { attributes, run, _ in
                var changed = attributes
                update(&changed)
                for key in keys {
                    if let value = changed[key] { formatted.addAttribute(key, value: value, range: run) }
                    else { formatted.removeAttribute(key, range: run) }
                }
            }
            applyFormatting(formatted, over: range, in: view)
        }
        publishStatus()
    }

    private func applyFormatting(_ text: NSAttributedString, over range: NSRange, in view: NSTextView) {
        guard NSMaxRange(range) <= storage.length else { return }
        let original = storage.attributedSubstring(from: range)
        history.registerUndo(withTarget: self) { editor in
            editor.applyFormatting(original, over: range, in: view)
        }
        storage.beginEditing()
        text.enumerateAttributes(in: NSRange(location: 0, length: text.length)) { attributes, run, _ in
            let applied = NSRange(location: range.location + run.location, length: run.length)
            storage.setAttributes(attributes, range: applied)
        }
        storage.endEditing()
        edited()
    }

    private func applyArticleDeletion(_ range: NSRange, in view: NSTextView) {
        let previous = NSAttributedString(attributedString: storage)
        let selection = view.selectedRange()
        history.registerUndo(withTarget: self) { $0.restoreArticleText(previous, selection: selection) }
        storage.deleteCharacters(in: range)
        focusedTextView = view
        view.setSelectedRange(NSRange(location: range.location, length: 0))
        edited()
    }

    private func restoreArticleText(_ text: NSAttributedString, selection: NSRange) {
        let previous = NSAttributedString(attributedString: storage)
        let current = selectedRange
        history.registerUndo(withTarget: self) { $0.restoreArticleText(previous, selection: current) }
        storage.setAttributedString(text)
        go(to: selection, focus: false)
        edited()
    }

    private func reconcileArticleNumbers() {
        guard !articleFields.isEmpty else { return }
        let spans = RichDocument.spans(in: storage)
        let numbers = Articles.numbers(in: spans, fields: articleFields)
        guard articleNumbers != numbers else { return }
        let fieldIDs = Set(articleFields.map(\.id))
        let selection = selectedRange
        var startDelta = 0
        var endDelta = 0
        storage.beginEditing()
        let touchable = spans.filter { fieldIDs.contains($0.link.field) }
        for span in touchable.reversed() {
            let number = numbers[span.link.field] ?? Articles.missing
            let current = (storage.string as NSString).substring(with: span.range)
            guard current != number else { continue }
            let delta = number.utf16.count - span.length
            if NSMaxRange(span.range) <= selection.location { startDelta += delta }
            if NSMaxRange(span.range) <= NSMaxRange(selection) { endDelta += delta }
            let style = storage.fieldAttributes(in: span.range)
            storage.replaceCharacters(in: span.range, with: NSAttributedString(string: number, attributes: style))
            fieldValues[span.link.field] = number
        }
        storage.endEditing()
        articleNumbers = numbers
        if startDelta != 0 || endDelta != 0 {
            let start = min(storage.length, selection.location + startDelta)
            let end = min(storage.length, NSMaxRange(selection) + endDelta)
            activeTextView?.setSelectedRange(NSRange(location: start, length: max(0, end - start)))
        }
    }

    private func updateClausePicker() {
        let command = ClauseCommand.find(in: storage.string, caret: selectedRange)
        if command != dismissedClause { dismissedClause = nil }
        guard activeTextView?.window?.firstResponder === activeTextView, let command,
              command != dismissedClause, !links().contains(where: { NSIntersectionRange($0.1, command.range).length > 0 }) else {
            if clausePicker != nil { clausePicker = nil }
            return
        }
        let options = clauseSuggestions?(command.query) ?? []
        let index = clausePicker?.command == command ? (clausePicker?.selectedIndex ?? 0) : 0
        let changed = ClausePicker(command: command, items: options, selectedIndex: min(index, max(0, options.count - 1)))
        if clausePicker != changed { clausePicker = changed }
    }

    func changeFooter(_ footer: PageFooter) {
        canvas.footer = footer
        renderPageNumbers(rebuild: true)
        canvas.repaginate()
        refreshHighlights()
    }

    func pageNumber(for link: FieldLink) -> String? {
        guard let range = links().first(where: { $0.0 == link })?.1 else { return nil }
        let glyph = canvas.manager.glyphIndexForCharacter(at: range.location)
        let container = canvas.manager.textContainer(forGlyphAt: glyph, effectiveRange: nil)
        let page = canvas.pages.first { $0.container === container }
        return page.map { String($0.number) }
    }

    private func renderPageNumbers(rebuild: Bool = false) {
        guard !pageNumberFields.isEmpty else { return }
        let fields = links().filter { link, range in
            guard pageNumberFields.contains(link.field), occurrenceText[link.occurrence] == nil else { return false }
            return rebuild || storage.attribute(.attachment, at: range.location, effectiveRange: nil) == nil
        }
        guard !fields.isEmpty else { return }
        storage.beginEditing()
        for (_, range) in fields.reversed() { PageNumberCell.render(in: storage, range: range, settings: canvas.footer) }
        storage.endEditing()
    }

    private func edited() {
        loadingDocument = true
        reconcileArticleNumbers()
        renderPageNumbers()
        canvas.paper.apply(to: storage)
        canvas.repaginate()
        refreshHighlights()
        loadingDocument = false
        reportEdits()
        publishStatus()
    }

    private func reportEdits() {
        let document = RichDocument(storage)
        let surviving = Set(document.spans.map(\.link.occurrence))
        didEdit?(document, occurrenceText.filter { surviving.contains($0.key) })
    }

    private func refreshHighlights() {
        let range = NSRange(location: 0, length: storage.length)
        canvas.manager.removeTemporaryAttribute(.backgroundColor, forCharacterRange: range)
        canvas.manager.removeTemporaryAttribute(.underlineStyle, forCharacterRange: range)
        canvas.manager.removeTemporaryAttribute(.underlineColor, forCharacterRange: range)
        guard showsVariableMarks else { return }
        for (link, range) in links() {
            let selected = selectedField == link.field
            let local = occurrenceText[link.occurrence] != nil
            let missing = !isTemplate && !local && fieldValues[link.field]?.hasPrefix("⟦") == true
            let rule: NSUnderlineStyle
            let color: NSColor
            if local {
                rule = .double
                color = NSColor(calibratedRed: 0.39, green: 0.27, blue: 0.60, alpha: 0.85)
            } else if missing {
                rule = [.single, .patternDot]
                color = NSColor(calibratedRed: 0.65, green: 0.31, blue: 0.07, alpha: 1)
            } else {
                rule = .single
                color = NSColor(calibratedRed: 0.24, green: 0.47, blue: 0.52, alpha: 0.7)
            }
            let generatedBlock = generatedFields.contains(link.field) && !clickableComponents.contains(link.field)
            let indicator = generatedBlock && !local && !missing && !selected
                ? NSRange(location: range.location, length: min(18, range.length)) : range
            canvas.manager.addTemporaryAttribute(.underlineStyle, value: rule.rawValue, forCharacterRange: indicator)
            canvas.manager.addTemporaryAttribute(.underlineColor, value: color, forCharacterRange: indicator)
            if selected || missing {
                canvas.manager.addTemporaryAttribute(.backgroundColor,
                    value: color.withAlphaComponent(selected ? 0.14 : 0.09), forCharacterRange: range)
            }
        }
    }

    private func publishStatus() {
        publishTask?.cancel()
        let task = DispatchWorkItem { [weak self] in self?.updateStatus() }
        publishTask = task
        DispatchQueue.main.async(execute: task)
    }

    private func updateStatus() {
        guard let view = activeTextView else { return }
        updateClausePicker()
        let page = canvas.pages.firstIndex(where: { $0.textView === view }) ?? 0
        let newPosition = Position(page: page + 1, pageCount: canvas.pages.count,
                                   words: storage.string.split(whereSeparator: \.isWhitespace).count)
        if position != newPosition { position = newPosition }

        let selection = view.selectedRange()
        let attributes = selection.length > 0 && selection.location < storage.length
            ? storage.attributes(at: selection.location, effectiveRange: nil) : view.typingAttributes
        let font = attributes[.font] as? NSFont ?? NSFont.systemFont(ofSize: 12)
        let traits = NSFontManager.shared.traits(of: font)
        let newFormat = Format(font: font.familyName ?? DocumentTypography.bodyFamily, size: Int(font.pointSize.rounded()),
                               bold: traits.contains(.boldFontMask), italic: traits.contains(.italicFontMask),
                               underline: (attributes[.underlineStyle] as? Int ?? 0) > 0,
                               strike: (attributes[.strikethroughStyle] as? Int ?? 0) > 0,
                               script: attributes[.superscript] as? Int ?? 0,
                               alignment: (attributes[.paragraphStyle] as? NSParagraphStyle)?.alignment ?? .left)
        if format != newFormat { format = newFormat }

        let field = link(around: selection)?.0.field
        if selectedField != field {
            selectedField = field
            refreshHighlights()
        }
    }

    static func makePDF(_ document: ActDocument, draft: Bool) throws -> PDFDocument {
        let paper = PageCanvas(paper: document.paper, editable: false)
        let text = NSMutableAttributedString(attributedString:
            document.exportBody(markDraft: draft, pageMarker: PageNumberCell.character))
        var ranges: [NSRange] = []
        text.enumerateAttribute(PageNumberCell.exportMarker, in: NSRange(location: 0, length: text.length)) { value, range, _ in
            if value != nil { ranges.append(range) }
        }
        for range in ranges.reversed() {
            for index in (range.location..<NSMaxRange(range)).reversed() {
                PageNumberCell.render(in: text, range: NSRange(location: index, length: 1), settings: document.footer)
            }
        }
        paper.reset(paper: document.paper, text: text, footer: document.footer)
        let pdf = PDFDocument()
        for (index, page) in paper.pages.enumerated() {
            let data = page.dataWithPDF(inside: page.bounds)
            guard let rendered = PDFDocument(data: data)?.page(at: 0) else {
                throw CocoaError(.fileWriteUnknown)
            }
            pdf.insert(rendered, at: index)
        }
        return pdf
    }
}

struct EditorSurface: NSViewRepresentable {
    let editor: EditorController

    func makeNSView(context: Context) -> NSScrollView { editor.scroll }
    func updateNSView(_ nsView: NSScrollView, context: Context) {}
}
