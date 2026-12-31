import AppKit

struct ArticleEntry: Identifiable {
    let id: UUID
    let number: Int
    let location: Int
    let title: String

    var label: String { title.isEmpty ? "Articolo \(number)" : "Articolo \(number) · \(title)" }
}

enum Articles {
    private static let manualHeading = try! NSRegularExpression(
        pattern: #"(?im)^Articolo[\t ]+([0-9]+)(?=[\t .·:–—-]|$)"#
    )
    static let missing = "⟦articolo rimosso⟧"

    static func anchors(in spans: [RichDocument.Span], fields: [FieldDefinition]) -> [RichDocument.Span] {
        let ids = Set(fields.compactMap(\.articleAnchor))
        var seen = Set<UUID>()
        return spans.sorted { $0.location < $1.location }.filter {
            ids.contains($0.link.occurrence) && seen.insert($0.link.field).inserted
        }
    }

    static func numbers(in spans: [RichDocument.Span], fields: [FieldDefinition]) -> [UUID: String] {
        Dictionary(uniqueKeysWithValues: anchors(in: spans, fields: fields).enumerated().map {
            ($0.element.link.field, String($0.offset + 1))
        })
    }

    static func entries(in document: ActDocument) -> [ArticleEntry] {
        let text = document.body.attributed().string as NSString
        return anchors(in: document.body.spans, fields: document.fields).enumerated().compactMap { index, span in
            guard NSMaxRange(span.range) <= text.length else { return nil }
            let paragraph = text.paragraphRange(for: span.range)
            let tail = NSRange(location: NSMaxRange(span.range), length: NSMaxRange(paragraph) - NSMaxRange(span.range))
            let title = text.substring(with: tail).trimmingCharacters(in: .whitespacesAndNewlines.union(
                CharacterSet(charactersIn: "·:–—-")
            ))
            return ArticleEntry(id: span.link.field, number: index + 1, location: paragraph.location, title: title)
        }
    }

    @discardableResult
    static func connectExisting(in document: inout ActDocument) -> Bool {
        let text = document.body.attributed()
        let matches = manualHeading.matches(in: text.string, range: NSRange(location: 0, length: text.length))
        var changed = false
        for match in matches {
            let digits = match.range(at: 1)
            var linked = false
            text.enumerateAttribute(.linkedField, in: digits) { raw, _, _ in
                if raw != nil { linked = true }
            }
            guard !linked else { continue }
            let id = UUID()
            let link = FieldLink(field: id)
            document.fields.append(definition(id: id, anchor: link.occurrence))
            text.addAttribute(.linkedField, value: link.raw, range: digits)
            changed = true
        }
        if changed { document.body = RichDocument(text) }
        return changed
    }

    static func insert(_ title: String, at caret: Int, in document: inout ActDocument) -> UUID {
        connectExisting(in: &document)
        let text = document.body.attributed()
        let source = text.string as NSString
        let cursor = min(max(0, caret), source.length)
        let start = cursor == source.length
            ? cursor : source.paragraphRange(for: NSRange(location: cursor, length: 0)).location
        let heading = NSMutableAttributedString()
        let style = Sample.attributes(document.paper, size: 12, bold: true)
        if start > 0 && !CharacterSet.newlines.contains(UnicodeScalar(source.character(at: start - 1)) ?? " ") {
            heading.append(NSAttributedString(string: "\n", attributes: style))
        }
        heading.append(NSAttributedString(string: "Articolo ", attributes: style))
        let id = UUID()
        let link = FieldLink(field: id)
        var numberStyle = style
        numberStyle[.linkedField] = link.raw
        heading.append(NSAttributedString(string: "1", attributes: numberStyle))
        heading.append(NSAttributedString(string: " · " + title + "\n", attributes: style))
        text.insert(heading, at: start)
        document.fields.append(definition(id: id, anchor: link.occurrence))
        document.body = RichDocument(text)
        document.refreshLinkedBody()
        return id
    }

    static func move(_ id: UUID, by offset: Int, in document: inout ActDocument) -> Bool {
        connectExisting(in: &document)
        let entries = entries(in: document)
        guard let index = entries.firstIndex(where: { $0.id == id }), abs(offset) == 1,
              entries.indices.contains(index + offset) else { return false }
        let first = min(index, index + offset)
        let firstStart = entries[first].location
        let secondStart = entries[first + 1].location
        let text = document.body.attributed()
        let end = first + 2 < entries.count ? entries[first + 2].location : text.length
        let one = text.attributedSubstring(from: NSRange(location: firstStart, length: secondStart - firstStart))
        let two = text.attributedSubstring(from: NSRange(location: secondStart, length: end - secondStart))
        let swapped = NSMutableAttributedString(attributedString: two)
        if let last = two.string.last, !last.isNewline {
            swapped.append(NSAttributedString(string: "\n", attributes: Sample.attributes(document.paper)))
        }
        swapped.append(one)
        if end == text.length && two.string.last?.isNewline == false && swapped.string.last?.isNewline == true {
            swapped.deleteCharacters(in: NSRange(location: swapped.length - 1, length: 1))
        }
        text.replaceCharacters(in: NSRange(location: firstStart, length: end - firstStart), with: swapped)
        document.body = RichDocument(text)
        document.refreshLinkedBody()
        return true
    }

    private static func definition(id: UUID, anchor: UUID) -> FieldDefinition {
        FieldDefinition(id: id, name: "Numero articolo", section: "Articoli", type: .articleNumber,
                        required: false, articleAnchor: anchor)
    }
}
