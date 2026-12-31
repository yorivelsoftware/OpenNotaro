import AppKit

enum GuidedDeedTemplate {
    static func add(to documents: inout [ActDocument], excluding deleted: Set<UUID>) -> Bool {
        let existing = Set(documents.map(\.id)).union(deleted)
        let missing = GuidedDeedKind.allCases.filter { !existing.contains($0.templateID) }
        documents += missing.map(make)
        return !missing.isEmpty
    }

    private static func make(_ kind: GuidedDeedKind) -> ActDocument {
        let act = FacsimileText()
        act.heading("REPUBBLICA ITALIANA", centered: true)
        act.heading(kind.title.uppercased(with: Locale(identifier: "it_IT")), centered: true)
        act.write("\n")
        act.link("Repertorio e raccolta", type: .deedReference, section: "Dati dell’atto")
        act.write("\n\n")
        var articles = 0
        for section in kind.sections {
            if let heading = section.heading {
                articles += 1
                act.article(articles, heading)
            }
            act.register(FieldDefinition(name: section.title, section: section.title, type: .guidedSection,
                                         required: section.linkedFieldRequired, guideSection: section.id))
            act.write("\n")
        }
        var document = ActDocument(id: kind.templateID, kind: .template, title: "\(kind.title) · Guidata",
                                   paper: .protocolSheet, body: RichDocument(act.text), fields: act.fields,
                                   guide: GuidedDeed(kind: kind))
        if Articles.connectExisting(in: &document) { document.refreshLinkedBody() }
        return document
    }
}
