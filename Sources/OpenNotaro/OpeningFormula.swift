import AppKit

enum OpeningFormula {
    private enum Part {
        case text(String), field(FieldType)
    }

    private static let parts: [Part] = [
        .text("Il giorno "), .field(.deedDay), .text(" del mese di "), .field(.deedMonth),
        .text(" dell’anno "), .field(.deedYear), .text(", avanti a me "), .field(.notaryTitle), .text(" "),
        .field(.notaryName), .text(", "), .field(.notaryRole), .text(" in "), .field(.notarySeat),
        .text(", "), .field(.notaryRegistered), .text(" al Distretto Notarile di "), .field(.notarialDistrict),
        .text(", nel mio studio sito in "), .field(.officeStreet), .field(.officeCivic),
        .field(.officeTownPhrase), .field(.officeProvincePhrase), .text(", "), .field(.appearanceFormula), .text(":")
    ]

    static func split(_ act: inout ActDocument, occurrence: UUID, preserveWording: Bool = false) -> Bool {
        guard act.occurrenceText?[occurrence] == nil,
              let span = act.body.spans.first(where: { $0.link.occurrence == occurrence }),
              let oldField = act.fields.first(where: { $0.id == span.link.field && $0.type == .deedOpening }) else { return false }

        let body = act.body.attributed()
        guard span.range.length > 0, NSMaxRange(span.range) <= body.length else { return false }
        let source = act.records ?? NotarialRecords()
        var style = body.fieldAttributes(in: span.range)
        style.removeValue(forKey: .linkedField)
        var definitions = act.fields
        let formatted = NSMutableAttributedString()
        var rendered = ""

        for part in parts {
            switch part {
            case .text(let literal):
                formatted.append(NSAttributedString(string: literal, attributes: style))
                rendered += literal
            case .field(let type):
                let resolved = source.text(for: type)
                if !act.isTemplate && !type.normallyRequired && resolved == nil { continue }
                let field: FieldDefinition
                if let existing = definitions.first(where: { $0.type == type }) {
                    field = existing
                } else {
                    field = FieldDefinition(name: type.title, section: "Apertura notarile", type: type, required: type.normallyRequired)
                    definitions.append(field)
                }
                var attributes = style
                attributes[.linkedField] = FieldLink(field: field.id).raw
                let visible = act.isTemplate ? field.placeholder : resolved ?? field.placeholder
                formatted.append(NSAttributedString(string: visible, attributes: attributes))
                rendered += visible
            }
        }

        // A complete linked opening can be decomposed without changing its printed wording.
        // Leave customized or differently formatted source formulas available as single variables.
        let previous = (body.string as NSString).substring(with: span.range)
        let canonical = source.text(for: .deedOpening)
        guard previous == oldField.placeholder || (!act.isTemplate && canonical == previous) else { return false }
        if preserveWording && !act.isTemplate && rendered != canonical { return false }
        body.replaceCharacters(in: span.range, with: formatted)
        act.body = RichDocument(body)
        let surviving = Set(act.body.spans.map(\.link.field))
        act.fields = definitions.filter { $0.id != span.link.field || surviving.contains($0.id) }
        return true
    }
}
