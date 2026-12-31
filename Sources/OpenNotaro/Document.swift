import AppKit

enum Paper: String, Codable, CaseIterable, Identifiable {
    case standard, protocolSheet

    var id: Self { self }

    var title: String {
        switch self {
        case .standard: "A4 bianco"
        case .protocolSheet: "Foglio protocollo"
        }
    }

    var margins: NSEdgeInsets {
        switch self {
        case .standard: NSEdgeInsets(top: 68, left: 72, bottom: 68, right: 72)
        case .protocolSheet: NSEdgeInsets(top: 94, left: 102, bottom: 97.4, right: 102)
        }
    }

    static let size = NSSize(width: 595.28, height: 841.89)
    static let lineHeight: CGFloat = 26
    static let protocolLines = 25

    var textSize: NSSize {
        let inset = margins
        return NSSize(width: Self.size.width - inset.left - inset.right,
                      height: self == .protocolSheet ? CGFloat(Self.protocolLines) * Self.lineHeight
                          : Self.size.height - inset.top - inset.bottom)
    }

    func paragraph(from old: NSParagraphStyle? = nil) -> NSParagraphStyle {
        let style = old?.mutableCopy() as? NSMutableParagraphStyle ?? NSMutableParagraphStyle()
        if self == .protocolSheet {
            style.minimumLineHeight = Self.lineHeight
            style.maximumLineHeight = Self.lineHeight
            style.lineSpacing = 0
            style.paragraphSpacing = 0
            style.paragraphSpacingBefore = 0
        } else if style.minimumLineHeight == Self.lineHeight && style.maximumLineHeight == Self.lineHeight {
            style.minimumLineHeight = 0
            style.maximumLineHeight = 0
        }
        return style
    }

    func apply(to text: NSMutableAttributedString) {
        let range = NSRange(location: 0, length: text.length)
        var styles: [(NSRange, NSParagraphStyle)] = []
        text.enumerateAttribute(.paragraphStyle, in: range) { value, range, _ in
            let current = value as? NSParagraphStyle
            let next = paragraph(from: current)
            if let current, !current.isEqual(next) {
                styles.append((range, next))
            } else if current == nil && self == .protocolSheet {
                styles.append((range, next))
            }
        }
        for (range, style) in styles { text.addAttribute(.paragraphStyle, value: style, range: range) }
    }
}

extension NSAttributedString.Key {
    static let linkedField = NSAttributedString.Key("it.opennotaro.linked-field")
}

extension NSAttributedString {
    func fieldAttributes(in range: NSRange) -> [Key: Any] {
        let start = range.location
        let character = (string as NSString).character(at: start)
        let isPlaceholder = character == 0x27E6 && range.length > 2
        return attributes(at: isPlaceholder ? start + 1 : start, effectiveRange: nil)
    }
}

struct FieldLink: Codable, Equatable {
    let field: UUID
    let occurrence: UUID

    init(field: UUID) {
        self.field = field
        occurrence = UUID()
    }

    init?(raw: Any?) {
        guard let value = raw as? String else { return nil }
        let parts = value.split(separator: "/")
        guard parts.count == 2, let field = UUID(uuidString: String(parts[0])),
              let occurrence = UUID(uuidString: String(parts[1])) else { return nil }
        self.field = field
        self.occurrence = occurrence
    }

    var raw: String { "\(field.uuidString)/\(occurrence.uuidString)" }
}

struct RichDocument: Codable, Equatable {
    struct Span: Codable, Equatable {
        let location: Int
        let length: Int
        let link: FieldLink

        var range: NSRange { NSRange(location: location, length: length) }
    }

    var rtf: Data
    var spans: [Span]

    init(_ text: NSAttributedString) {
        let text = PageNumberCell.canonical(text)
        let range = NSRange(location: 0, length: text.length)
        rtf = text.rtf(from: range, documentAttributes: [:]) ?? Data()
        spans = Self.spans(in: text)
    }

    static func spans(in text: NSAttributedString) -> [Span] {
        var links: [Span] = []
        let range = NSRange(location: 0, length: text.length)
        text.enumerateAttribute(.linkedField, in: range) { value, range, _ in
            if let link = FieldLink(raw: value) {
                links.append(Span(location: range.location, length: range.length, link: link))
            }
        }
        return links
    }

    func attributed() -> NSMutableAttributedString {
        let text = NSMutableAttributedString(rtf: rtf, documentAttributes: nil) ?? NSMutableAttributedString()
        for span in spans where span.location >= 0 && span.length > 0
            && span.location <= text.length && span.length <= text.length - span.location {
            text.addAttribute(.linkedField, value: span.link.raw, range: span.range)
        }
        return text
    }
}

struct ActDocument: Codable, Identifiable, Equatable {
    enum Kind: String, Codable { case draft, template }

    var id = UUID()
    var kind: Kind
    var title: String
    var paper: Paper
    var body: RichDocument
    var fields: [FieldDefinition] = []
    var values: [UUID: String] = [:]
    var records: NotarialRecords?
    var occurrenceText: [UUID: String]?
    var facsimile: Bool?
    var pageFooter: PageFooter?
    var sale: SaleData?
    var guide: GuidedDeed?
    var modified = Date()

    var isTemplate: Bool { kind == .template }
    var hasGuide: Bool { sale != nil || guide != nil }
    var footer: PageFooter {
        pageFooter ?? PageFooter(text: facsimile == true ? "FACSIMILE · DATI FITTIZI  ·  {pagina}" : PageFooter.pageToken)
    }

    mutating func refreshLinkedBody() {
        let text = body.attributed()
        for field in fields {
            text.replaceLinkedValue(for: field, with: isTemplate && field.type != .articleNumber && field.type != .pageNumber
                                        ? field.placeholder : output(for: field) ?? field.placeholder,
                                    overrides: occurrenceText ?? [:])
        }
        body = RichDocument(text)
    }

    func output(for field: FieldDefinition) -> String? {
        if let section = field.guideSection, let guide {
            return guide.render(section, records: records ?? NotarialRecords())
        }
        if let section = field.saleSection, let sale {
            return SaleText(sale: sale, records: records ?? NotarialRecords()).render(section)
        }
        if field.type == .pageNumber { return PageNumberCell.canonicalText }
        if field.type == .articleNumber { return Articles.numbers(in: body.spans, fields: fields)[field.id] ?? Articles.missing }
        if let binding = field.recordBinding { return binding.value(in: records) }
        if field.type.isGenerated { return records?.text(for: field.type) }
        return field.formatted(values[field.id, default: ""])
    }

    func issues() -> [FieldIssue] {
        let spans = Dictionary(grouping: body.spans, by: \.link.field)
        return fields.compactMap { field in
            let occurrences = spans[field.id, default: []]
            if let section = field.guideSection, let guide, !isTemplate {
                var problems = guide.issues(in: section, records: records ?? NotarialRecords())
                if occurrences.isEmpty && (field.required || output(for: field) != SaleText.invisible) {
                    problems.append("Ricollega la sezione al testo dell’atto.")
                }
                return problems.isEmpty ? nil : FieldIssue(field: field, message: problems.joined(separator: "\n"))
            }
            if let section = field.saleSection, let sale, !isTemplate {
                var problems = sale.issues(in: section, records: records ?? NotarialRecords())
                if occurrences.isEmpty && (field.required || !sale.special.isEmpty) {
                    problems.append("Ricollega la sezione al testo dell’atto.")
                }
                return problems.isEmpty ? nil : FieldIssue(field: field, message: problems.joined(separator: "\n"))
            }
            if !occurrences.isEmpty, occurrences.allSatisfy({ occurrenceText?[$0.link.occurrence]?.filled != nil }) {
                return nil
            }
            if field.type == .pageNumber { return nil }
            if field.type == .articleNumber {
                guard !occurrences.isEmpty, !occurrences.contains(where: { $0.link.occurrence == field.articleAnchor }) else { return nil }
                return FieldIssue(field: field, message: "Il richiamo punta a un articolo rimosso")
            } else if let binding = field.recordBinding {
                if occurrences.isEmpty { return nil }
                if let problem = binding.problem(in: records, required: field.required) {
                    return FieldIssue(field: field, message: problem)
                }
            } else if field.type.isGenerated {
                let problems = records?.problems(for: field.type) ?? []
                if !problems.isEmpty {
                    return FieldIssue(field: field, message: problems.joined(separator: "\n"))
                }
                if field.required && output(for: field) == nil {
                    return FieldIssue(field: field, message: "Compila la scheda collegata")
                }
            } else if let message = field.issue(for: values[field.id, default: ""]) {
                return FieldIssue(field: field, message: message)
            }
            if field.required && occurrences.isEmpty {
                return FieldIssue(field: field, message: "Collega il campo al testo dell’atto")
            }
            return nil
        }
    }

    func makingDraft(title: String) -> ActDocument {
        var draft = self
        draft.id = UUID()
        draft.kind = .draft
        draft.title = title
        draft.values = [:]
        draft.occurrenceText = nil
        if sale != nil { draft.sale = SaleData() }
        if let guide { draft.guide = GuidedDeed(kind: guide.kind) }
        draft.clearRecordBindings()
        draft.records = fields.contains(where: { $0.type.isGenerated }) ? NotarialRecords() : nil
        draft.modified = Date()
        return draft
    }

    mutating func clearRecordBindings() {
        for index in fields.indices { fields[index].recordBinding?.recordID = nil }
    }

    func exportBody(markDraft: Bool, pageMarker: String? = nil) -> NSAttributedString {
        let text = body.attributed()
        for span in body.spans.reversed() where NSMaxRange(span.range) <= text.length {
            guard let field = fields.first(where: { $0.id == span.link.field }) else { continue }
            let local = occurrenceText?[span.link.occurrence]
            let pageValue = field.type == .pageNumber ? pageMarker ?? String(footer.number(at: 0)) : nil
            let rendered = local ?? pageValue ?? output(for: field)
                ?? (field.required || field.issue(for: values[field.id, default: ""]) != nil ? field.empty : "")
            let value = field.type.isGuidedSection && rendered == SaleText.invisible ? "" : rendered
            var style = text.fieldAttributes(in: span.range)
            style.removeValue(forKey: .linkedField)
            if field.type == .pageNumber && local == nil && pageMarker == PageNumberCell.character {
                style[PageNumberCell.exportMarker] = true
            }
            text.replaceCharacters(in: span.range, with: NSAttributedString(string: value, attributes: style))
        }
        if markDraft {
            let style = NSMutableParagraphStyle()
            style.alignment = .center
            let stamp = NSAttributedString(string: "BOZZA\n", attributes: [
                .font: NSFont.boldSystemFont(ofSize: 12),
                .foregroundColor: NSColor(calibratedRed: 0.62, green: 0.16, blue: 0.10, alpha: 1),
                .paragraphStyle: style
            ])
            text.insert(stamp, at: 0)
        }
        paper.apply(to: text)
        return text
    }

    static func blank(kind: Kind, paper: Paper = .protocolSheet) -> ActDocument {
        ActDocument(kind: kind, title: kind == .template ? "Nuovo modello" : "Atto senza titolo",
                    paper: paper, body: RichDocument(NSAttributedString(string: "")))
    }
}

extension NSMutableAttributedString {
    func replaceLinkedValue(for field: FieldDefinition, with value: String, overrides: [UUID: String] = [:]) {
        let full = NSRange(location: 0, length: length)
        var occurrences: [(NSRange, UUID)] = []
        enumerateAttribute(.linkedField, in: full) { raw, range, _ in
            if let link = FieldLink(raw: raw), link.field == field.id { occurrences.append((range, link.occurrence)) }
        }
        beginEditing()
        for (range, id) in occurrences.reversed() {
            let visible = overrides[id] ?? value
            guard (string as NSString).substring(with: range) != visible else { continue }
            let style = fieldAttributes(in: range)
            replaceCharacters(in: range, with: NSAttributedString(string: visible, attributes: style))
        }
        endEditing()
    }
}

struct FieldIssue: Identifiable {
    var id: UUID { field.id }
    let field: FieldDefinition
    let message: String
}

struct Clause: Codable, Identifiable, Equatable {
    var id = UUID()
    var title: String
    var body: RichDocument
    var fields: [FieldDefinition]?
}

enum DocumentTypography {
    static let bodyFamily = bodyFont(12).familyName ?? "Courier"

    static func bodyFont(_ size: CGFloat) -> NSFont {
        NSFont(name: "Courier", size: size)
            ?? NSFont(name: "CourierNewPSMT", size: size)
            ?? NSFont.monospacedSystemFont(ofSize: size, weight: .regular)
    }

    static func titleFont(_ size: CGFloat) -> NSFont {
        NSFont(name: "TimesNewRomanPS-BoldMT", size: size)
            ?? NSFont(name: "Times-Bold", size: size)
            ?? NSFont.boldSystemFont(ofSize: size)
    }
}

enum Sample {
    static func attributes(
        _ paper: Paper, size: CGFloat = 12, bold: Bool = false, centered: Bool = false
    ) -> [NSAttributedString.Key: Any] {
        let style = paper.paragraph().mutableCopy() as! NSMutableParagraphStyle
        style.alignment = centered ? .center : .left
        if bold { style.headerLevel = centered ? 1 : 2 }
        let font = bold ? DocumentTypography.titleFont(size) : DocumentTypography.bodyFont(size)
        return [.font: font, .paragraphStyle: style, .foregroundColor: NSColor.black]
    }

    static func template() -> ActDocument {
        let fields = [
            FieldDefinition(name: "Comune", section: "Dati dell’atto"),
            FieldDefinition(name: "Data dell’atto", section: "Dati dell’atto", type: .date),
            FieldDefinition(name: "Venditore", section: "Parti"),
            FieldDefinition(name: "Acquirente", section: "Parti"),
            FieldDefinition(name: "Immobile", section: "Bene", type: .longText),
            FieldDefinition(name: "Prezzo", section: "Corrispettivo", type: .amount),
            FieldDefinition(name: "Modalità di pagamento", section: "Corrispettivo", type: .choice,
                            options: ["Bonifico", "Assegno"])
        ]
        let text = NSMutableAttributedString()
        func append(_ value: String, heading: Bool = false, centered: Bool = false) {
            text.append(NSAttributedString(string: value, attributes: attributes(.protocolSheet, size: centered ? 15 : 12,
                                                                               bold: heading, centered: centered)))
        }
        func field(_ index: Int) {
            let definition = fields[index]
            var style = attributes(.protocolSheet)
            style[.linkedField] = FieldLink(field: definition.id).raw
            text.append(NSAttributedString(string: definition.placeholder, attributes: style))
        }

        append("COMPRAVENDITA IMMOBILIARE\n", heading: true, centered: true)
        append("\nIn ")
        field(0)
        append(", il giorno ")
        field(1)
        append(", sono presenti ")
        field(2)
        append(", parte venditrice, e ")
        field(3)
        append(", parte acquirente.\n\n")
        append("Articolo 1 · Oggetto\n", heading: true)
        field(2)
        append(" vende a ")
        field(3)
        append(" il seguente immobile: ")
        field(4)
        append(".\n\n")
        append("Articolo 2 · Prezzo\n", heading: true)
        append("Il prezzo è di ")
        field(5)
        append(". Modalità di pagamento: ")
        field(6)
        append(".\n\n")
        append("Articolo 3 · Ulteriori pattuizioni\n", heading: true)
        append("")

        return ActDocument(kind: .template, title: "Compravendita dimostrativa", paper: .protocolSheet,
                           body: RichDocument(text), fields: fields)
    }
}
