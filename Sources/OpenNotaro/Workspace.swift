import AppKit
import PDFKit
import SwiftUI
import UniformTypeIdentifiers

final class Workspace: ObservableObject {
    struct Contents: Codable {
        var documents: [ActDocument]
        var clauses: [Clause]
        var selected: UUID?
        var trashedDocuments: [ActDocument]?
        var removedDocumentIDs: Set<UUID>?
    }

    @Published private var contents: Contents
    @Published var errorMessage: String?
    @Published private(set) var hasPendingSave = false
    @Published private(set) var saveFailed = false

    let editor = EditorController()
    private let file: URL
    private var allowSave = true
    private var saveTask: DispatchWorkItem?
    private var terminationObserver: NSObjectProtocol?

    var drafts: [ActDocument] { documents(of: .draft) }
    var templates: [ActDocument] { documents(of: .template) }
    var trashedDocuments: [ActDocument] {
        (contents.trashedDocuments ?? []).sorted { $0.modified > $1.modified }
    }
    var clauses: [Clause] { contents.clauses.sorted { $0.title.localizedStandardCompare($1.title) == .orderedAscending } }
    var selectedID: UUID? { contents.selected }
    var selected: ActDocument? { contents.documents.first { $0.id == contents.selected } }

    func document(_ id: UUID) -> ActDocument? { contents.documents.first { $0.id == id } }

    init(file: URL = Workspace.defaultURL()) {
        self.file = file
        do {
            contents = try JSONDecoder().decode(Contents.self, from: Data(contentsOf: file))
        } catch let error as CocoaError where error.code == .fileReadNoSuchFile {
            contents = Self.starter()
        } catch {
            contents = Self.starter()
            allowSave = false
            saveFailed = true
            errorMessage = "L’archivio non è stato caricato. Il file originale è stato conservato. \(error.localizedDescription)"
        }

        var excluded = contents.removedDocumentIDs ?? []
        excluded.formUnion((contents.trashedDocuments ?? []).map(\.id))
        let addedSale = SaleTemplate.add(to: &contents.documents, excluding: excluded)
        let addedGuides = GuidedDeedTemplate.add(to: &contents.documents, excluding: excluded)
        let addedExample = NotarialSample.add(to: &contents.documents, excluding: excluded) != nil
        let addedCaprauna = CapraunaSample.add(to: &contents.documents, excluding: excluded) != nil
        let expandedCaprauna = CapraunaSample.expandOpening(in: &contents.documents)
        let addedFacsimiles = AdditionalSamples.add(to: &contents.documents, excluding: excluded)
        if let selected = selected ?? drafts.first ?? templates.first {
            contents.selected = selected.id
            editor.load(selected)
        }
        editor.didEdit = { [weak self] body, texts in
            self?.modify {
                $0.body = body
                $0.occurrenceText = texts.isEmpty ? nil : texts
            }
        }
        editor.clauseSuggestions = { [weak self] query in self?.matchingClauses(query) ?? [] }
        editor.chooseClause = { [weak self] clause, range in self?.insertClause(clause, replacing: range) }
        terminationObserver = NotificationCenter.default.addObserver(
            forName: NSApplication.willTerminateNotification, object: nil, queue: .main
        ) { [weak self] _ in self?.savePendingChanges() }
        if addedExample || addedCaprauna || expandedCaprauna || addedFacsimiles || addedSale || addedGuides { scheduleSave() }
    }

    deinit {
        saveTask?.cancel()
        if let terminationObserver { NotificationCenter.default.removeObserver(terminationObserver) }
    }

    func select(_ id: UUID) {
        guard id != selectedID, let document = contents.documents.first(where: { $0.id == id }) else { return }
        contents.selected = id
        editor.load(document)
        scheduleSave()
    }

    func moveToTrash(_ id: UUID) {
        guard let index = contents.documents.firstIndex(where: { $0.id == id }) else { return }
        var updated = contents
        var item = updated.documents.remove(at: index)
        item.modified = Date()
        updated.trashedDocuments = (updated.trashedDocuments ?? []) + [item]
        if updated.selected == id {
            let recent = updated.documents.sorted { $0.modified > $1.modified }
            updated.selected = (recent.first { $0.kind == item.kind } ?? recent.first)?.id
            contents = updated
            editor.load(selected ?? ActDocument.blank(kind: .draft))
        } else {
            contents = updated
        }
        scheduleSave()
    }

    func restoreFromTrash(_ id: UUID) {
        guard var trash = contents.trashedDocuments,
              let index = trash.firstIndex(where: { $0.id == id }) else { return }
        var updated = contents
        var item = trash.remove(at: index)
        item.modified = Date()
        updated.trashedDocuments = trash.isEmpty ? nil : trash
        updated.documents.append(item)
        updated.selected = id
        contents = updated
        editor.load(item)
        scheduleSave()
    }

    func deleteFromTrash(_ id: UUID) {
        guard var trash = contents.trashedDocuments,
              let index = trash.firstIndex(where: { $0.id == id }) else { return }
        var updated = contents
        trash.remove(at: index)
        updated.trashedDocuments = trash.isEmpty ? nil : trash
        var removed = updated.removedDocumentIDs ?? []
        removed.insert(id)
        updated.removedDocumentIDs = removed
        contents = updated
        scheduleSave()
    }

    func newDocument(kind: ActDocument.Kind, named name: String, from templateID: UUID? = nil, wordFile: URL? = nil, paper: Paper? = nil) {
        var document: ActDocument
        if let templateID, let template = templates.first(where: { $0.id == templateID }) {
            document = template.makingDraft(title: name)
            document.kind = kind
        } else {
            document = ActDocument.blank(kind: kind, paper: paper ?? (wordFile == nil ? .protocolSheet : .standard))
            if let wordFile {
                do {
                    let text = try NSAttributedString(url: wordFile, options: [
                        .documentType: NSAttributedString.DocumentType.officeOpenXML
                    ], documentAttributes: nil)
                    document.body = RichDocument(text)
                } catch {
                    errorMessage = "Impossibile aprire il DOCX. \(error.localizedDescription)"
                    return
                }
            }
        }
        document.title = name
        contents.documents.append(document)
        select(document.id)
    }

    func createTemplate(fromDraft name: String) {
        guard var template = selected, !template.isTemplate else { return }
        template.id = UUID()
        template.title = name
        template.kind = .template
        template.values = [:]
        template.occurrenceText = nil
        template.records = nil
        if template.sale != nil { template.sale = SaleData() }
        if let guide = template.guide { template.guide = GuidedDeed(kind: guide.kind) }
        template.clearRecordBindings()
        template.modified = Date()

        let text = template.body.attributed()
        for span in template.body.spans.reversed() where NSMaxRange(span.range) <= text.length {
            guard let field = template.fields.first(where: { $0.id == span.link.field }), field.type != .articleNumber, field.type != .pageNumber else { continue }
            let attributes = text.fieldAttributes(in: span.range)
            text.replaceCharacters(in: span.range, with: NSAttributedString(string: field.placeholder, attributes: attributes))
        }
        template.body = RichDocument(text)
        contents.documents.append(template)
        select(template.id)
    }

    func rename(_ title: String) {
        let cleaned = title.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !cleaned.isEmpty else { return }
        modify { $0.title = cleaned }
    }

    func setPaper(_ paper: Paper) {
        guard let previous = selected?.paper, previous != paper else { return }
        editor.history.registerUndo(withTarget: self) { $0.setPaper(previous) }
        modify { $0.paper = paper }
        if let selected { editor.changePaper(selected) }
    }

    func setPageFooter(_ footer: PageFooter, in documentID: UUID) {
        guard let document = document(documentID), footer != document.footer else { return }
        if documentID == selectedID {
            editor.history.registerUndo(withTarget: self) { $0.setPageFooter(document.footer, in: documentID) }
        }
        modify(documentID: documentID) { $0.pageFooter = footer }
        if documentID == selectedID { editor.changeFooter(footer) }
    }

    func insertPageNumber() {
        guard let act = selected else { return }
        if let field = act.fields.first(where: { $0.type == .pageNumber }) {
            editor.insertField(field, resolved: PageNumberCell.canonicalText)
        } else {
            let field = FieldDefinition(name: "Numero di pagina", section: "Pagina", type: .pageNumber, required: false)
            insertNewLinkedField(field)
        }
    }

    func setValue(_ raw: String, field: FieldDefinition, in documentID: UUID? = nil) {
        guard let target = documentID.flatMap(document) ?? selected, !target.isTemplate,
              target.fields.contains(where: { $0.id == field.id }) else { return }
        let previous = target.values[field.id, default: ""]
        guard previous != raw else { return }

        if target.id == selectedID {
            editor.history.registerUndo(withTarget: self) { $0.setValue(previous, field: field, in: target.id) }
            modify { $0.values[field.id] = raw }
            editor.updateField(field, raw: raw)
        } else {
            modify(documentID: target.id) {
                $0.values[field.id] = raw
                $0.refreshLinkedBody()
            }
        }
    }

    func setOccurrenceText(_ text: String?, link: FieldLink, in documentID: UUID) {
        guard text == nil || text?.filled != nil,
              let document = document(documentID), !document.isTemplate,
              document.fields.first(where: { $0.id == link.field })?.type != .articleNumber,
              document.body.spans.contains(where: { $0.link == link }) else { return }
        if documentID == selectedID {
            editor.setOccurrenceText(text, link: link)
        } else {
            modify(documentID: documentID) {
                var overrides = $0.occurrenceText ?? [:]
                overrides[link.occurrence] = text
                $0.occurrenceText = overrides.isEmpty ? nil : overrides
                $0.refreshLinkedBody()
            }
        }
    }

    @discardableResult
    func splitOpening(_ link: FieldLink, in documentID: UUID) -> Bool {
        guard var act = document(documentID), OpeningFormula.split(&act, occurrence: link.occurrence) else { return false }
        applyTextStructure(body: act.body, fields: act.fields, to: documentID)
        return true
    }

    private func applyTextStructure(body: RichDocument, fields: [FieldDefinition], to id: UUID) {
        guard let previous = document(id) else { return }
        if id == selectedID {
            editor.history.registerUndo(withTarget: self) { $0.applyTextStructure(body: previous.body, fields: previous.fields, to: id) }
        }
        modify(documentID: id) {
            $0.body = body
            $0.fields = fields
        }
        if id == selectedID, let selected { editor.load(selected, resetPosition: false) }
    }

    func connectArticles() {
        guard var act = selected, Articles.connectExisting(in: &act) else { return }
        act.refreshLinkedBody()
        applyTextStructure(body: act.body, fields: act.fields, to: act.id)
    }

    func insertArticle(_ title: String) {
        guard var act = selected, let title = title.filled else { return }
        let id = Articles.insert(title, at: editor.selectedRange.location, in: &act)
        applyTextStructure(body: act.body, fields: act.fields, to: act.id)
        let text = act.body.attributed().string as NSString
        if let location = Articles.entries(in: act).first(where: { $0.id == id })?.location {
            let paragraph = text.paragraphRange(for: NSRange(location: location, length: 0))
            editor.go(to: NSRange(location: NSMaxRange(paragraph), length: 0), focus: false)
        }
    }

    func insertArticleReference(_ id: UUID) {
        guard let act = selected, Articles.entries(in: act).contains(where: { $0.id == id }),
              let field = act.fields.first(where: { $0.id == id }) else { return }
        editor.history.beginUndoGrouping()
        editor.insertText("articolo ")
        editor.insertField(field, resolved: act.output(for: field))
        editor.history.endUndoGrouping()
    }

    func moveArticle(_ id: UUID, by offset: Int) {
        guard var act = selected, Articles.move(id, by: offset, in: &act) else { return }
        applyTextStructure(body: act.body, fields: act.fields, to: act.id)
        if let location = Articles.entries(in: act).first(where: { $0.id == id })?.location {
            editor.go(to: NSRange(location: location, length: 0), focus: false)
        }
    }

    func setSaleData(_ sale: SaleData, in documentID: UUID) {
        setGuide(sale, at: \.sale, in: documentID)
    }

    func setGuideData(_ guide: GuidedDeed, in documentID: UUID) {
        guard document(documentID)?.guide?.kind == guide.kind else { return }
        setGuide(guide, at: \.guide, in: documentID)
    }

    private func setGuide<Data: Equatable>(_ value: Data, at key: WritableKeyPath<ActDocument, Data?>, in documentID: UUID) {
        guard let target = document(documentID), !target.isTemplate,
              let previous = target[keyPath: key], value != previous else { return }
        if target.id == selectedID {
            editor.history.registerUndo(withTarget: self) { $0.setGuide(previous, at: key, in: documentID) }
        }
        modify(documentID: documentID) { act in
            act[keyPath: key] = value
            if target.id != selectedID { act.refreshLinkedBody() }
        }
        if target.id == selectedID, let selected { editor.updateGeneratedFields(in: selected) }
    }

    func insertSaleSection(_ section: SaleSection) {
        guard let document = selected, document.sale != nil,
              let field = document.fields.first(where: { $0.saleSection == section }) else { return }
        editor.insertField(field, resolved: document.output(for: field))
    }

    func insertGuideSection(_ section: String, in documentID: UUID) {
        guard let document = selected, document.id == documentID, document.guide != nil,
              let field = document.fields.first(where: { $0.guideSection == section }) else { return }
        editor.insertField(field, resolved: document.output(for: field))
    }

    func updateRecords(_ records: NotarialRecords) {
        guard let document = selected, !document.isTemplate else { return }
        let previous = document.records ?? NotarialRecords()
        guard records != previous else { return }
        editor.history.registerUndo(withTarget: self) { $0.updateRecords(previous) }
        modify { $0.records = records }
        if let selected { editor.updateGeneratedFields(in: selected) }
    }

    func editRecords(in documentID: UUID, _ change: (inout NotarialRecords) -> Void) {
        guard let document = contents.documents.first(where: { $0.id == documentID }), !document.isTemplate else { return }
        let previous = document.records ?? NotarialRecords()
        var records = previous
        change(&records)
        guard previous != records else { return }

        if document.id == selectedID {
            updateRecords(records)
        } else {
            modify(documentID: documentID) {
                $0.records = records
                $0.refreshLinkedBody()
            }
        }
    }

    func insertGenerated(_ type: FieldType) {
        guard let document = selected, !document.isTemplate, type.isGenerated,
              type != .recordValue, type != .articleNumber, type != .pageNumber, !type.isGuidedSection else { return }
        if let existing = document.fields.first(where: { $0.type == type }) {
            editor.insertField(existing, resolved: document.output(for: existing))
            return
        }
        let field = FieldDefinition(name: type.title, section: "Schede dell’atto", type: type, required: type.normallyRequired)
        insertNewLinkedField(field)
    }

    func insertRecordField(_ attribute: RecordAttribute, recordID: UUID?) {
        guard let document = selected else { return }
        if let recordID {
            guard !document.isTemplate, attribute.contains(recordID, in: document.records) else { return }
        } else if !document.isTemplate { return }

        let binding = RecordBinding(attribute: attribute, recordID: recordID)
        if recordID != nil, let existing = document.fields.first(where: { $0.recordBinding == binding }) {
            editor.insertField(existing, resolved: document.output(for: existing))
            return
        }
        let field = FieldDefinition(name: attribute.title, section: attribute.section,
                                    type: .recordValue, recordBinding: binding)
        insertNewLinkedField(field)
    }

    func assignRecord(_ recordID: UUID?, fieldID: UUID, in documentID: UUID) {
        guard let target = document(documentID), !target.isTemplate,
              let binding = target.fields.first(where: { $0.id == fieldID })?.recordBinding else { return }
        if let recordID, !binding.attribute.contains(recordID, in: target.records) { return }
        applyRecordAssignment(recordID, fieldID: fieldID, in: documentID)
    }

    private func applyRecordAssignment(_ recordID: UUID?, fieldID: UUID, in documentID: UUID) {
        guard let target = document(documentID),
              let index = target.fields.firstIndex(where: { $0.id == fieldID }),
              let previous = target.fields[index].recordBinding, previous.recordID != recordID else { return }
        if target.id == selectedID {
            editor.history.registerUndo(withTarget: self) {
                $0.applyRecordAssignment(previous.recordID, fieldID: fieldID, in: documentID)
            }
        }
        modify(documentID: documentID) {
            $0.fields[index].recordBinding?.recordID = recordID
            if target.id != selectedID { $0.refreshLinkedBody() }
        }
        if target.id == selectedID, let selected { editor.updateGeneratedFields(in: selected) }
    }

    private func insertNewLinkedField(_ field: FieldDefinition) {
        editor.history.beginUndoGrouping()
        setGeneratedDefinition(field, present: true)
        editor.insertField(field, resolved: selected?.output(for: field))
        editor.history.endUndoGrouping()
    }

    private func setGeneratedDefinition(_ field: FieldDefinition, present: Bool) {
        editor.history.registerUndo(withTarget: self) { $0.setGeneratedDefinition(field, present: !present) }
        modify { document in
            if present { document.fields.append(field) }
            else { document.fields.removeAll { $0.id == field.id } }
        }
    }

    func addField(_ field: FieldDefinition, insert: Bool) {
        guard selected?.isTemplate == true else { return }
        modify { $0.fields.append(field) }
        if insert { editor.insertField(field) }
    }

    func editField(_ field: FieldDefinition, in documentID: UUID? = nil) {
        guard let target = documentID.flatMap(document) ?? selected, target.isTemplate,
              let previous = target.fields.first(where: { $0.id == field.id }), previous != field else { return }
        if target.id == selectedID {
            editor.history.registerUndo(withTarget: self) { $0.editField(previous, in: target.id) }
        }
        modify(documentID: target.id) { document in
            guard let index = document.fields.firstIndex(where: { $0.id == field.id }) else { return }
            document.fields[index] = field
            if target.id != selectedID { document.refreshLinkedBody() }
        }
        if target.id == selectedID { editor.renameField(field) }
    }

    func removeField(_ field: FieldDefinition) {
        guard selected?.isTemplate == true else { return }
        editor.history.removeAllActions()
        modify { $0.fields.removeAll { $0.id == field.id } }
        editor.deleteDefinition(field)
    }

    func matchingClauses(_ query: String) -> [Clause] {
        Array(clauses.lazy.filter { query.isEmpty || $0.title.localizedStandardContains(query) }.prefix(7))
    }

    func addClause(title: String, text: NSAttributedString) {
        let saved = NSMutableAttributedString(attributedString: text)
        let fields = selected?.fields ?? []
        var definitions: [FieldDefinition] = []
        for span in RichDocument.spans(in: saved).reversed() {
            guard var field = fields.first(where: { $0.id == span.link.field }), field.type != .articleNumber else {
                saved.removeAttribute(.linkedField, range: span.range)
                continue
            }
            if field.type.isGuidedSection {
                if (saved.string as NSString).substring(with: span.range) == SaleText.invisible {
                    saved.deleteCharacters(in: span.range)
                } else {
                    saved.removeAttribute(.linkedField, range: span.range)
                }
                continue
            }
            field.recordBinding?.recordID = nil
            if !definitions.contains(where: { $0.id == field.id }) { definitions.append(field) }
            var style = saved.fieldAttributes(in: span.range)
            if field.type == .pageNumber { style.removeValue(forKey: .attachment) }
            saved.replaceCharacters(in: span.range, with: NSAttributedString(string: field.placeholder, attributes: style))
        }
        contents.clauses.append(Clause(title: title, body: RichDocument(saved), fields: definitions.isEmpty ? nil : definitions))
        scheduleSave()
    }

    func insertClause(_ clause: Clause, replacing range: NSRange? = nil) {
        guard let act = selected else { return }
        let text = clause.body.attributed()
        let definitions = clause.fields ?? []
        var additions: [FieldDefinition] = []
        var mapped: [UUID: FieldDefinition] = [:]
        for field in definitions {
            let matches = act.fields.filter {
                guard $0.type == field.type else { return false }
                if field.recordBinding != nil { return false }
                return field.type.isGenerated || ($0.name == field.name && $0.options == field.options)
            }
            if let existing = act.fields.first(where: { $0.id == field.id && $0.type == field.type })
                ?? (matches.count == 1 ? matches.first : nil) {
                mapped[field.id] = existing
            } else {
                var newField = field
                newField.id = UUID()
                additions.append(newField)
                mapped[field.id] = newField
            }
        }
        for span in RichDocument.spans(in: text).reversed() {
            guard let field = mapped[span.link.field] else {
                text.removeAttribute(.linkedField, range: span.range)
                continue
            }
            var style = text.fieldAttributes(in: span.range)
            style[.linkedField] = FieldLink(field: field.id).raw
            let visible = field.type == .pageNumber ? PageNumberCell.canonicalText
                : act.isTemplate ? field.placeholder : act.output(for: field) ?? field.placeholder
            text.replaceCharacters(in: span.range, with: NSAttributedString(string: visible, attributes: style))
        }

        editor.history.beginUndoGrouping()
        for field in additions { setGeneratedDefinition(field, present: true) }
        if let current = selected { editor.synchronizeFieldValues(in: current) }
        editor.insertClauseText(text, replacing: range)
        editor.history.endUndoGrouping()
    }

    func removeClause(_ clause: Clause) {
        contents.clauses.removeAll { $0.id == clause.id }
        scheduleSave()
    }

    func savePendingChanges() {
        saveTask?.cancel()
        guard allowSave else { return }
        do {
            try FileManager.default.createDirectory(at: file.deletingLastPathComponent(), withIntermediateDirectories: true)
            try JSONEncoder().encode(contents).write(to: file, options: .atomic)
            saveFailed = false
            hasPendingSave = false
        } catch {
            saveFailed = true
            errorMessage = "Salvataggio non riuscito. \(error.localizedDescription)"
        }
    }

    func chooseWordFile() -> URL? {
        let panel = NSOpenPanel()
        panel.allowedContentTypes = [Self.wordType]
        panel.canChooseDirectories = false
        panel.allowsMultipleSelection = false
        panel.prompt = "Apri"
        return panel.runModal() == .OK ? panel.url : nil
    }

    func showExport(_ type: ExportType, draft: Bool) {
        if type == .printDocument {
            printDocument(draft: draft)
            return
        }
        guard let document = selected, !document.isTemplate else { return }
        let panel = NSSavePanel()
        panel.allowedContentTypes = [type == .docx ? Self.wordType : .pdf]
        panel.nameFieldStringValue = document.title + (draft ? " - Bozza" : "")
        panel.prompt = "Esporta"
        panel.canCreateDirectories = true
        guard panel.runModal() == .OK, let url = panel.url else { return }
        do {
            switch type {
            case .docx:
                try Self.wordData(document, draft: draft).write(to: url, options: .atomic)
            case .pdf, .printDocument:
                guard let data = try EditorController.makePDF(document, draft: draft).dataRepresentation() else {
                    throw CocoaError(.fileWriteUnknown)
                }
                try data.write(to: url, options: .atomic)
            }
        } catch {
            errorMessage = "Impossibile esportare il file. \(error.localizedDescription)"
        }
    }

    private func printDocument(draft: Bool) {
        guard let document = selected, !document.isTemplate else { return }
        do {
            let pdf = try EditorController.makePDF(document, draft: draft)
            let info = NSPrintInfo()
            info.paperSize = Paper.size
            info.topMargin = 0
            info.bottomMargin = 0
            info.leftMargin = 0
            info.rightMargin = 0
            pdf.printOperation(for: info, scalingMode: .pageScaleDownToFit, autoRotate: false)?.run()
        } catch {
            errorMessage = "Impossibile preparare la stampa. \(error.localizedDescription)"
        }
    }

    static func wordData(_ document: ActDocument, draft: Bool) throws -> Data {
        let markerID = UUID().uuidString.replacingOccurrences(of: "-", with: "")
        let pageMarker = "OPENNOTAROPAGE" + markerID
        let breakMarker = "OPENNOTAROBREAK" + markerID
        let text = NSMutableAttributedString(attributedString: document.exportBody(markDraft: draft, pageMarker: pageMarker))
        let source = text.string as NSString
        var searchRange = NSRange(location: 0, length: source.length)
        var breaks: [NSRange] = []
        while searchRange.length > 0 {
            let found = source.range(of: "\u{000C}", range: searchRange)
            guard found.location != NSNotFound else { break }
            breaks.append(found)
            searchRange = NSRange(location: NSMaxRange(found), length: source.length - NSMaxRange(found))
        }
        for range in breaks.reversed() { text.replaceCharacters(in: range, with: breakMarker) }
        let margins = document.paper.margins
        let data = try text.data(from: NSRange(location: 0, length: text.length), documentAttributes: [
            .documentType: NSAttributedString.DocumentType.officeOpenXML,
            .paperSize: NSValue(size: Paper.size),
            .topMargin: margins.top,
            .leftMargin: margins.left,
            .rightMargin: margins.right,
            .bottomMargin: margins.bottom
        ])
        return try WordPagination.apply(to: data, pageMarker: pageMarker, breakMarker: breakMarker, footer: document.footer)
    }

    private func modify(documentID: UUID? = nil, _ change: (inout ActDocument) -> Void) {
        let target = documentID ?? selectedID
        guard let index = contents.documents.firstIndex(where: { $0.id == target }) else { return }
        var document = contents.documents[index]
        change(&document)
        guard document != contents.documents[index] else { return }
        document.modified = Date()
        contents.documents[index] = document
        scheduleSave()
    }

    private func scheduleSave() {
        guard allowSave else { return }
        saveTask?.cancel()
        hasPendingSave = true
        let task = DispatchWorkItem { [weak self] in self?.savePendingChanges() }
        saveTask = task
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.45, execute: task)
    }

    private func documents(of kind: ActDocument.Kind) -> [ActDocument] {
        contents.documents.filter { $0.kind == kind }.sorted { $0.modified > $1.modified }
    }

    private static let wordType = UTType(filenameExtension: "docx") ?? .data

    static func defaultURL() -> URL {
        let arguments = ProcessInfo.processInfo.arguments
        if let flag = arguments.firstIndex(of: "--workspace"), arguments.indices.contains(flag + 1) {
            return URL(fileURLWithPath: arguments[flag + 1])
        }
        let directory = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0]
        return directory.appendingPathComponent("OpenNotaro/Archivio.json")
    }

    private static func starter() -> Contents {
        let template = Sample.template()
        var draft = template.makingDraft(title: "Bozza di compravendita")
        let example = ["Bologna", "12/01/2027", "Giulia Rossi", "Luca Bianchi"]
        for (field, value) in zip(draft.fields, example) { draft.values[field.id] = value }
        var documents = [template, draft]
        let exampleID = NotarialSample.add(to: &documents)
        let capraunaID = CapraunaSample.add(to: &documents)
        let examples = [
            Clause(title: "Consegna delle chiavi", body: RichDocument(NSAttributedString(string:
                "La parte acquirente riceve le chiavi e verifica con la parte venditrice gli accessi descritti nel verbale di consegna.",
                attributes: Sample.attributes(.standard)))),
            Clause(title: "Riepilogo dei pagamenti", body: RichDocument(NSAttributedString(string:
                "Le parti danno atto di avere verificato gli importi e i riferimenti delle operazioni riportati nel riepilogo allegato.",
                attributes: Sample.attributes(.standard))))
        ]
        return Contents(documents: documents, clauses: examples, selected: capraunaID ?? exampleID ?? draft.id)
    }
}

enum ExportType { case docx, pdf, printDocument }
