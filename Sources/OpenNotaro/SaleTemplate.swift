import AppKit

enum SaleTemplate {
    static let id = UUID(uuidString: "4B247F4B-7981-4320-A596-B2156F242501")!
    static let title = "Compravendita immobiliare · Guidata avanzata"

    @discardableResult
    static func add(to documents: inout [ActDocument], excluding deleted: Set<UUID>) -> Bool {
        guard !deleted.contains(id), !documents.contains(where: { $0.id == id }) else { return false }
        documents.append(make())
        return true
    }

    static func make() -> ActDocument {
        let paper = Paper.protocolSheet
        let text = NSMutableAttributedString()
        let normal = Sample.attributes(paper, size: 11)
        var fields: [FieldDefinition] = []
        func write(_ value: String, style: [NSAttributedString.Key: Any] = [:]) {
            text.append(NSAttributedString(string: value, attributes: style.isEmpty ? normal : style))
        }
        func link(_ field: FieldDefinition) {
            var style = normal
            style[.linkedField] = FieldLink(field: field.id).raw
            write(field.placeholder, style: style)
            fields.append(field)
        }

        write("REPUBBLICA ITALIANA\nCOMPRAVENDITA IMMOBILIARE\n\n", style: Sample.attributes(paper, size: 14, bold: true, centered: true))
        link(FieldDefinition(name: "Repertorio e raccolta", section: "Dati dell’atto", type: .deedReference, required: false))
        write("\n\n")
        var article = 0
        for section in SaleSection.allCases {
            if let heading = section.heading {
                article += 1
                write("Articolo \(article) · \(heading)\n", style: Sample.attributes(paper, size: 12, bold: true))
            }
            link(FieldDefinition(name: section.title, section: section.title, type: .saleSection,
                                 required: section != .special, saleSection: section))
            if section != .closing { write("\n\n") }
        }
        var document = ActDocument(id: id, kind: .template, title: title, paper: paper, body: RichDocument(text),
                                   fields: fields, sale: SaleData())
        if Articles.connectExisting(in: &document) { document.refreshLinkedBody() }
        return document
    }
}
