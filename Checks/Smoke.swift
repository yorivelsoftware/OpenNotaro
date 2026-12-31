import AppKit
import PDFKit

@main
struct Smoke {
    @MainActor
    static func main() throws {
        _ = NSApplication.shared

        let directory = FileManager.default.temporaryDirectory.appendingPathComponent("OpenNotaro-Smoke-\(UUID())")
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        let file = directory.appendingPathComponent("Archivio.json")
        let workspace = Workspace(file: file)

        try verifyRibbonCommands(in: directory)
        try verifyWritingTools(in: directory)
        try verifyPageNumbers(in: directory)
        try verifyAdditionalSamples(in: directory)
        try verifyAdvancedSamples(in: directory)
        try verifyGuideModels(in: directory)
        try verifyGuidedSale(in: directory)
        try verifyTrashAndTypography(in: directory)
        try verifyVariables(in: directory)
        try verifyRecordBindings(in: directory)
        try verifyCaprauna(workspace: workspace, directory: directory)
        try verifyNotarialRecords(workspace: workspace, directory: directory)
        let starter = try require(workspace.drafts.first { $0.fields.contains { $0.name == "Venditore" } }, "Bozza dimostrativa precedente")
        workspace.select(starter.id)
        let seller = try require(starter.fields.first { $0.name == "Venditore" }, "Campo venditore")
        let storage = workspace.editor.scroll.canvas.storage
        precondition(storage.string.components(separatedBy: "Giulia Rossi").count == 3)
        workspace.editor.go(to: NSRange(location: storage.length, length: 0), focus: false)
        workspace.editor.insertClause(Clause(title: "Promemoria",
            body: RichDocument(NSAttributedString(string: "Nota aggiunta manualmente."))))
        workspace.setValue("Maria D’Amico", field: seller)
        precondition(storage.string.components(separatedBy: "Maria D’Amico").count == 3)
        precondition(storage.string.contains("Nota aggiunta manualmente."))

        workspace.newDocument(kind: .template, named: "Procura di prova")
        let field = FieldDefinition(name: "Mandatario", section: "Soggetti")
        workspace.addField(field, insert: true)
        workspace.editor.insertClause(Clause(title: "Conferimento",
            body: RichDocument(NSAttributedString(string: " conferisce procura a "))))
        workspace.editor.insertField(field)
        let template = try require(workspace.selected, "Modello personalizzato")
        precondition(template.body.spans.count == 2)
        workspace.newDocument(kind: .draft, named: "Procura", from: template.id)
        workspace.setValue("Anna De Luca", field: field)
        let deed = try require(workspace.selected, "Atto dal modello")
        precondition(deed.issues().isEmpty)
        precondition(deed.exportBody(markDraft: false).string == "Anna De Luca conferisce procura a Anna De Luca")
        workspace.savePendingChanges()
        precondition(FileManager.default.fileExists(atPath: file.path))
        let reopened = Workspace(file: file)
        precondition(reopened.selected?.values[field.id] == "Anna De Luca")
        precondition(reopened.editor.scroll.canvas.storage.string == storage.string)
        precondition(reopened.templates.contains(where: { $0.id == template.id }))

        let word = try Workspace.wordData(deed, draft: false)
        let reimported = try NSAttributedString(data: word, options: [
            .documentType: NSAttributedString.DocumentType.officeOpenXML
        ], documentAttributes: nil)
        precondition(reimported.string.contains("Anna De Luca conferisce procura a Anna De Luca"))
        let wordPath = directory.appendingPathComponent("Procura.docx")
        try word.write(to: wordPath)
        workspace.newDocument(kind: .draft, named: "Procura importata", wordFile: wordPath)
        precondition(workspace.editor.scroll.canvas.storage.string.contains("Anna De Luca"))

        let lines = (1...65).map { "Riga di prova numero \($0)" }.joined(separator: "\n")
        var multipage = ActDocument.blank(kind: .draft)
        multipage.body = RichDocument(NSAttributedString(string: lines, attributes: Sample.attributes(.protocolSheet)))
        let pdf = try EditorController.makePDF(multipage, draft: true)
        precondition(pdf.pageCount == 3, "PDF atteso di tre pagine, ottenute \(pdf.pageCount)")
        precondition(pdf.page(at: 0)?.string?.contains("BOZZA") == true)
        precondition(pdf.page(at: 2)?.string?.contains("Riga di prova numero 65") == true, "Ultima riga nel PDF")
        let pdfPath = directory.appendingPathComponent("Protocollo.pdf")
        precondition(pdf.write(to: pdfPath))

        let amount = FieldDefinition(name: "Prezzo", section: "Corrispettivo", type: .amount)
        precondition(amount.formatted("145.000,25") == "€ 145.000,25")
        precondition(amount.formatted("145.000,250") == nil)
        let date = FieldDefinition(name: "Stipula", section: "Data", type: .date)
        precondition(date.formatted("29/02/2027") == nil)
        precondition(date.formatted("12/01/2027") == "12 gennaio 2027")
        print("Verificati Caprauna, rappresentanza, salvataggio per atto, migrazione, DOCX e PDF. \(directory.path)")
    }

    @MainActor
    private static func verifyRibbonCommands(in directory: URL) throws {
        let file = directory.appendingPathComponent("Archivio-barra.json")
        let workspace = Workspace(file: file)
        workspace.newDocument(kind: .draft, named: "Prova di scrittura", paper: .standard)
        precondition(workspace.selected?.paper == .standard)
        precondition(workspace.editor.scroll.canvas.storage.string.isEmpty)
        let editor = workspace.editor
        let paper = editor.scroll.canvas
        editor.insertText("Prima pagina")
        editor.insertPageBreak()
        precondition(paper.pages.count == 2, "Un’interruzione finale deve mostrare il nuovo foglio")
        editor.insertText("Seconda pagina")
        let expected = "Prima pagina\u{000C}Seconda pagina"
        precondition(paper.storage.string == expected, paper.storage.string.debugDescription)

        let first = try require(editor.matches("Prima pagina").first, "Testo da formattare")
        editor.go(to: first, focus: false)
        editor.toggleStrike()
        editor.setHighlight(.yellow)
        editor.setInk(.systemBlue)
        editor.changeIndent(18)
        editor.setAlignment(.center)
        let attributes = paper.storage.attributes(at: first.location, effectiveRange: nil)
        precondition(attributes[.strikethroughStyle] as? Int == NSUnderlineStyle.single.rawValue)
        precondition(attributes[.backgroundColor] as? NSColor == .yellow)
        precondition((attributes[.paragraphStyle] as? NSParagraphStyle)?.headIndent == 18)
        precondition((attributes[.paragraphStyle] as? NSParagraphStyle)?.alignment == .center)
        editor.clearCharacterStyle()
        precondition(paper.storage.attribute(.strikethroughStyle, at: first.location, effectiveRange: nil) == nil)
        precondition(paper.storage.attribute(.backgroundColor, at: first.location, effectiveRange: nil) == nil)
        precondition(paper.storage.attribute(.foregroundColor, at: first.location, effectiveRange: nil) as? NSColor == .black)
        editor.toggleFormattingMarks()
        precondition(paper.manager.showsInvisibleCharacters)

        workspace.savePendingChanges()
        let reopened = Workspace(file: file)
        let document = try require(reopened.selected, "Atto riaperto")
        precondition(document.body.attributed().string == expected)
        let pdf = try EditorController.makePDF(document, draft: false)
        precondition(pdf.pageCount == 2)
        precondition(pdf.page(at: 0)?.string?.contains("Prima pagina") == true)
        precondition(pdf.page(at: 1)?.string?.contains("Seconda pagina") == true)
    }

    @MainActor
    private static func verifyWritingTools(in directory: URL) throws {
        let file = directory.appendingPathComponent("Archivio-scrittura.json")
        let workspace = Workspace(file: file)
        let editor = workspace.editor
        let paper = editor.scroll.canvas
        workspace.newDocument(kind: .draft, named: "Prova articoli")
        editor.insertText("Articolo 4 · Oggetto\nCorpo dell’oggetto.\nArticolo 8 · Prezzo\nCorpo del prezzo.\n")
        workspace.connectArticles()
        var act = try require(workspace.selected, "Articoli collegati")
        var articles = Articles.entries(in: act)
        precondition(articles.map(\.number) == [1, 2])
        let price = articles[1].id
        editor.go(to: NSRange(location: articles[1].location, length: 0), focus: false)
        workspace.insertArticle("Consegna")
        act = try require(workspace.selected, "Articolo inserito")
        articles = Articles.entries(in: act)
        precondition(articles.map(\.title) == ["Oggetto", "Consegna", "Prezzo"])
        editor.go(to: NSRange(location: paper.storage.length, length: 0), focus: false)
        editor.insertText("Si veda ")
        workspace.insertArticleReference(price)
        precondition(paper.storage.string.hasSuffix("Si veda articolo 3"))
        workspace.moveArticle(price, by: -1)
        act = try require(workspace.selected, "Articolo spostato")
        let newOrder = Articles.entries(in: act)
        precondition(newOrder.map(\.title) == ["Oggetto", "Prezzo", "Consegna"])
        precondition(act.exportBody(markDraft: false).string.contains("Corpo del prezzo."))
        precondition(act.exportBody(markDraft: false).string.contains("Si veda articolo 2"))
        precondition(Articles.entries(in: act)[1].id == price)
        workspace.savePendingChanges()
        let reopened = Workspace(file: file)
        precondition(reopened.selected.map { Articles.entries(in: $0).map(\.title) } == ["Oggetto", "Prezzo", "Consegna"])
        precondition(reopened.editor.scroll.canvas.storage.string.contains("Si veda articolo 2"))

        let priceField = try require(act.fields.first { $0.id == price }, "ID articolo prezzo")
        let anchor = try require(act.body.spans.first { $0.link.occurrence == priceField.articleAnchor }, "Ancora del titolo")
        let deletion = (paper.storage.string as NSString).paragraphRange(for: anchor.range)
        let textView = try require(paper.pages.first?.textView, "Pagina editor")
        editor.history.removeAllActions()
        editor.history.beginUndoGrouping()
        precondition(!editor.textView(textView, shouldChangeTextIn: deletion, replacementString: ""))
        editor.history.endUndoGrouping()
        precondition(workspace.selected?.issues().contains { $0.field.id == price } == true)
        precondition(paper.storage.string.contains("Si veda articolo " + Articles.missing))
        editor.undo()
        precondition(workspace.selected?.issues().contains { $0.field.id == price } == false)
        precondition(paper.storage.string.contains("Si veda articolo 2"))

        workspace.newDocument(kind: .draft, named: "Sorgente della clausola")
        let sourceID = try require(workspace.selectedID, "Atto sorgente")
        workspace.editRecords(in: sourceID) { $0.details.notary = "Nome origine" }
        editor.insertText("Recepisce la nota di ")
        workspace.insertGenerated(.notaryName)
        editor.go(to: NSRange(location: 0, length: paper.storage.length), focus: false)
        workspace.addClause(title: "Verbale di consegna", text: try require(editor.selectedText(), "Testo con variabile"))
        let clause = try require(workspace.matchingClauses("verbale").first, "Clausola trovata")
        precondition(clause.fields?.count == 1)
        precondition(!clause.body.attributed().string.contains("Nome origine"))
        precondition(ClauseCommand.find(in: "https://esempio", caret: NSRange(location: 15, length: 0)) == nil)
        precondition(ClauseCommand.find(in: "Primo\n  /verbale", caret: NSRange(location: 16, length: 0))?.query == "verbale")
        workspace.newDocument(kind: .draft, named: "Destinazione della clausola")
        let targetID = try require(workspace.selectedID, "Atto destinatario")
        workspace.editRecords(in: targetID) { $0.details.notary = "Nome destinazione" }
        editor.insertText("/verbale")
        let command = try require(ClauseCommand.find(in: paper.storage.string, caret: editor.selectedRange), "Comando slash")
        workspace.insertClause(clause, replacing: command.range)
        precondition(paper.storage.string == "Recepisce la nota di Nome destinazione")
        workspace.editRecords(in: targetID) { $0.details.notary = "Nuovo nome" }
        precondition(paper.storage.string == "Recepisce la nota di Nuovo nome")

        let inserted = try require(workspace.selected?.body.spans.first, "Variabile nella clausola")
        func lineStyle() -> Int? {
            paper.manager.temporaryAttribute(.underlineStyle, atCharacterIndex: inserted.location,
                                             effectiveRange: nil) as? Int
        }
        precondition(lineStyle() == NSUnderlineStyle.single.rawValue)
        workspace.setOccurrenceText("Nome locale", link: inserted.link, in: targetID)
        precondition(lineStyle() == NSUnderlineStyle.double.rawValue)
        editor.toggleVariableMarks()
        precondition(lineStyle() == nil)
        editor.toggleVariableMarks()
        precondition(lineStyle() == NSUnderlineStyle.double.rawValue)
        let exported = try require(workspace.selected, "Atto con correzione locale").exportBody(markDraft: false)
        precondition(exported.string.hasSuffix("Nome locale"))
        precondition(exported.attribute(.underlineStyle, at: inserted.location, effectiveRange: nil) == nil)
    }

    @MainActor
    private static func verifyPageNumbers(in directory: URL) throws {
        let file = directory.appendingPathComponent("Archivio-pagine.json")
        let workspace = Workspace(file: file)
        workspace.newDocument(kind: .draft, named: "Impaginazione pagine")
        let id = try require(workspace.selectedID, "Atto di prova")
        let editor = workspace.editor
        let canvas = editor.scroll.canvas
        let footer = PageFooter(text: "Minuta · pagina {pagina} su {totale}", alignment: .right, firstPage: 17)
        workspace.setPageFooter(footer, in: id)
        editor.insertText("Folio corrente: ")
        workspace.insertPageNumber()
        editor.insertText(" della minuta")
        editor.insertPageBreak()
        editor.insertText("Secondo folio: ")
        workspace.insertPageNumber()
        let first = try require(workspace.selected, "Atto numerato")
        let links = first.body.spans.map(\.link)
        precondition(links.count == 2 && canvas.pages.count == 2)
        precondition(links.compactMap(editor.pageNumber(for:)) == ["17", "18"])
        precondition(canvas.pages.map(\.number) == [17, 18])
        let glyph = canvas.manager.glyphIndexForCharacter(at: first.body.spans[0].location)
        precondition(canvas.manager.attachmentSize(forGlyphAt: glyph).width > 0)
        let firstLink = links[0]
        workspace.setOccurrenceText("17-bis", link: firstLink, in: id)
        precondition(canvas.storage.string.hasPrefix("Folio corrente: 17-bis"))
        workspace.setOccurrenceText(nil, link: firstLink, in: id)
        precondition(links.compactMap(editor.pageNumber(for:)) == ["17", "18"])
        workspace.savePendingChanges()

        let reopened = Workspace(file: file)
        let act = try require(reopened.selected, "Atto riaperto")
        precondition(act.footer == footer)
        precondition(links.compactMap(reopened.editor.pageNumber(for:)) == ["17", "18"])
        let pdf = try EditorController.makePDF(act, draft: false)
        precondition(pdf.pageCount == 2)
        precondition(pdf.write(to: directory.appendingPathComponent("Numerazione-Nativa.pdf")))
        let page1 = try require(pdf.page(at: 0)?.string, "Testo PDF prima pagina")
        let page2 = try require(pdf.page(at: 1)?.string, "Testo PDF seconda pagina")
        precondition(page1.contains("Minuta · pagina 17 su 2") && page2.contains("Minuta · pagina 18 su 2"),
                     "Piè di pagina PDF: \(page1) | \(page2)")
        precondition(page1.contains("Folio corrente:") && page1.contains("della minuta")
                     && page1.components(separatedBy: "17").count == 3
                     && page2.contains("Secondo folio:") && page2.components(separatedBy: "18").count == 3,
                     "Numero nel testo PDF: \(page1) | \(page2)")

        let url = directory.appendingPathComponent("Numerazione.docx")
        try Workspace.wordData(act, draft: false).write(to: url)
        func wordPart(_ path: String) throws -> String {
            let process = Process()
            process.executableURL = URL(fileURLWithPath: "/usr/bin/unzip")
            process.arguments = ["-p", url.path, path]
            let output = Pipe()
            process.standardOutput = output
            try process.run()
            let data = output.fileHandleForReading.readDataToEndOfFile()
            process.waitUntilExit()
            precondition(process.terminationStatus == 0)
            return String(decoding: data, as: UTF8.self)
        }
        let main = try wordPart("word/document.xml")
        let footerXML = try wordPart("word/openNotaroFooter.xml")
        precondition(main.components(separatedBy: "w:instr=\"PAGE\"").count == 3)
        precondition(main.contains("w:start=\"17\"") && main.contains("<w:br w:type=\"page\""))
        precondition(footerXML.contains("w:instr=\"PAGE\"") && footerXML.contains("w:instr=\"NUMPAGES\""))
        precondition(footerXML.contains("Minuta · pagina"))
    }

    @MainActor
    private static func verifyAdditionalSamples(in directory: URL) throws {
        let file = directory.appendingPathComponent("Archivio-esempi.json")
        let workspace = Workspace(file: file)
        let company = try require(workspace.document(AdditionalSamples.companyID), "Esempio società")
        let proxy = try require(workspace.document(AdditionalSamples.proxyID), "Esempio procura")
        let deed = try require(workspace.document(InterVivosSample.deedID), "Atto Inter Vivos")
        let notes = try require(workspace.document(InterVivosSample.notesID), "Motivazione Inter Vivos")
        precondition([company, proxy, deed, notes].allSatisfy { $0.facsimile == true && $0.issues().isEmpty })
        precondition(company.records?.participants.count == 2 && proxy.records?.properties.count == 1)
        precondition(company.exportBody(markDraft: false).string.contains("Officina delle Mappe Demo S.r.l."))
        precondition(deed.records?.participants.count == 4 && deed.records?.properties.count == 2)
        precondition(Articles.entries(in: deed).count == 12 && Articles.entries(in: notes).count == 8)
        let text = deed.exportBody(markDraft: false).string
        precondition(text.contains("100.000,00") && text.contains("400.000,00") && text.contains("900.000,00"))
        precondition(!text.contains("⟦"))
        let rationale = notes.exportBody(markDraft: false)
        var links = 0
        rationale.enumerateAttribute(.link, in: NSRange(location: 0, length: rationale.length)) { link, _, _ in
            if link != nil { links += 1 }
        }
        precondition(links >= 12 && rationale.string.contains("art. 1411 c.c."))
        let will = try require(workspace.document(MortisCausaSample.deedID), "Testamento pubblico")
        let rationaleWill = try require(workspace.document(MortisCausaSample.notesID), "Motivazione del testamento")
        precondition(will.issues().isEmpty && rationaleWill.issues().isEmpty)
        precondition(will.records?.participants.filter { $0.role == .witness }.count == 2)
        precondition(will.records?.properties.count == 8)
        let willText = will.exportBody(markDraft: false).string
        precondition(!willText.contains("⟦") && willText.contains("300.000,00") && willText.contains("50.000,00"))
        precondition(willText.contains("Filano Sereni") && willText.contains("Prima della lettura"))
        precondition(Articles.entries(in: will).count == 12 && Articles.entries(in: rationaleWill).count == 9)
        let commercial = try require(workspace.document(CommercialSample.deedID), "Verbale Alfa")
        let commercialNotes = try require(workspace.document(CommercialSample.notesID), "Motivazione Alfa")
        precondition(commercial.issues().isEmpty && commercialNotes.issues().isEmpty)
        precondition(commercial.records?.participants.count == 4 && commercial.records?.properties.count == 1)
        precondition(Articles.entries(in: commercial).count == 12 && Articles.entries(in: commercialNotes).count == 9)
        let minutes = commercial.exportBody(markDraft: false).string
        precondition(!minutes.contains("⟦"))
        for phrase in ["Corso Italia", "Viale Francia n. 4", "373.333,33", "343.333,33", "sessanta giorni", "20 novembre 2027"] {
            precondition(minutes.contains(phrase), phrase)
        }
        let explanation = commercialNotes.exportBody(markDraft: false)
        var references = 0
        explanation.enumerateAttribute(.link, in: NSRange(location: 0, length: explanation.length)) { link, _, _ in
            if link != nil { references += 1 }
        }
        precondition(references >= 12)
        let pdfExamples = [(company, "Costituzione-Srl"), (deed, "Inter-Vivos-Atto"), (notes, "Inter-Vivos-Motivazione"),
                           (will, "Mortis-Causa-Testamento"), (rationaleWill, "Mortis-Causa-Motivazione"),
                           (commercial, "Alfa-Verbale"), (commercialNotes, "Alfa-Motivazione")]
        for (document, filename) in pdfExamples {
            let pdf = try EditorController.makePDF(document, draft: false)
            precondition(pdf.pageCount >= 2)
            precondition(pdf.page(at: 0)?.string?.contains("FACSIMILE · DATI FITTIZI") == true)
            precondition(pdf.write(to: directory.appendingPathComponent(filename + ".pdf")))
        }
        workspace.select(company.id)
        workspace.setPageFooter(PageFooter(text: "Esempio modificato"), in: company.id)
        workspace.savePendingChanges()
        let reopened = Workspace(file: file)
        precondition(reopened.document(company.id)?.footer.text == "Esempio modificato")
        precondition(reopened.drafts.count == workspace.drafts.count)
    }

    @MainActor
    private static func verifyAdvancedSamples(in directory: URL) throws {
        let file = directory.appendingPathComponent("Archivio-facsimili-avanzati.json")
        let workspace = Workspace(file: file)
        let examples: [(UUID, String, Int, Int, [String])] = [
            (DonazioneSample.id, "Donazione", 5, 2, ["riversibilità", "273.000,00", "due terzi (2/3)"]),
            (DivisioneSample.id, "Divisione", 3, 4, ["2817", "70.000,00", "600.000,00"]),
            (MutuoSample.id, "Mutuo", 4, 2, ["Banca Capitolina Demo S.p.A.", "228,73", "45.000,00"]),
            (ServituSample.id, "Servitù", 3, 2, ["151,20", "65%", "18.000,00"]),
            (PattoFamigliaSample.id, "Patto-di-famiglia", 7, 1, ["1.800.000,00", "60.000,00", "410.000,00"])
        ]
        for (id, name, participants, properties, markers) in examples {
            let document = try require(workspace.document(id), name)
            precondition(document.facsimile == true && document.paper == .protocolSheet)
            precondition(document.records?.participants.count == participants)
            precondition(document.records?.properties.count == properties)
            precondition(Articles.entries(in: document).count >= 7)
            precondition(document.fields.filter { !$0.type.isGenerated }.count >= 8, name)
            precondition(document.fields.contains { $0.recordBinding != nil })
            precondition(document.issues().isEmpty, "\(name): \(document.issues().map(\.message))")
            let exported = document.exportBody(markDraft: false).string
            precondition(!exported.contains("⟦"))
            for marker in markers { precondition(exported.contains(marker), "\(name): \(marker)") }
            let pdf = try EditorController.makePDF(document, draft: false)
            precondition(pdf.pageCount >= 3)
            precondition(pdf.page(at: 0)?.string?.contains("FACSIMILE · DATI FITTIZI") == true)
            precondition(pdf.write(to: directory.appendingPathComponent(name + ".pdf")))
            let word = try Workspace.wordData(document, draft: false)
            let wordText = try NSAttributedString(data: word, options: [
                .documentType: NSAttributedString.DocumentType.officeOpenXML
            ], documentAttributes: nil).string
            precondition(!wordText.contains("⟦") && markers.allSatisfy(wordText.contains))
        }

        workspace.select(PattoFamigliaSample.id)
        let patto = try require(workspace.selected, "Patto per verifica dei collegamenti")
        let balance = try require(patto.fields.first { $0.name == "Residuo totale oggetto di garanzia" }, "Residuo collegato")
        precondition(patto.body.spans.filter { $0.link.field == balance.id }.count == 2)
        workspace.setValue("415.000,00", field: balance)
        var records = try require(patto.records, "Schede del patto")
        records.participants[0].givenName = "Giuliano"
        records.participants[0].fiscalCode = records.participants[0].candidate ?? ""
        workspace.updateRecords(records)
        let updated = workspace.editor.scroll.canvas.storage.string
        precondition(updated.components(separatedBy: "415.000,00").count == 3)
        precondition(updated.components(separatedBy: "RINALDI Giuliano").count == 4)
        workspace.moveToTrash(ServituSample.id)
        workspace.savePendingChanges()
        let reopened = Workspace(file: file)
        precondition(reopened.selected?.id == PattoFamigliaSample.id)
        precondition(reopened.editor.scroll.canvas.storage.string == updated)
        precondition(reopened.drafts.count == workspace.drafts.count)
        precondition(!reopened.drafts.contains { $0.id == ServituSample.id })
        print("Verificati cinque facsimili avanzati con schede, campi, PDF e DOCX.")
    }

    @MainActor
    private static func verifyGuidedSale(in directory: URL) throws {
        let file = directory.appendingPathComponent("Archivio-compravendita.json")
        let workspace = Workspace(file: file)
        let template = try require(workspace.document(SaleTemplate.id), "Modello di compravendita avanzata")
        precondition(template.isTemplate && template.fields.compactMap(\.saleSection).count == SaleSection.allCases.count)
        workspace.newDocument(kind: .draft, named: "Prova compravendita semplice", from: template.id)
        let id = try require(workspace.selectedID, "Bozza di compravendita")
        let initial = try require(workspace.selected, "Bozza iniziale")
        precondition(initial.issues().count >= 8)
        precondition(!initial.exportBody(markDraft: true).string.contains("sui beni non gravano"))

        let seller = AdditionalSamples.person("Luca", "Rocchi", .male, birth: "08/02/1978", street: "via della Minuta",
                                              civic: "5", status: "celibe", profession: "artigiano", role: .seller)
        let buyer = AdditionalSamples.person("Irene", "Colle", .female, birth: "03/07/1984", street: "via delle Pagine",
                                              civic: "9", status: "nubile", profession: "insegnante", role: .buyer)
        let omitted = AdditionalSamples.person("Ada", "Menzionata", .female, birth: "07/05/1963", street: "via dei Compassi",
                                               civic: "8", status: "nubile", profession: "tecnica", role: .other)
        let hidden = AdditionalSamples.person("Nico", "Riservato", .male, birth: "10/09/1972", street: "via dei Compassi",
                                              civic: "12", status: "celibe", profession: "tecnico", role: .other)
        let house = AdditionalSamples.apartment("Abitazione dimostrativa", address: AdditionalSamples.address("via delle Pagine", "11"),
                                                 sheet: "608", parcel: "417", unit: "2", subaltern: "22")
        var records = NotarialRecords(details: AdditionalSamples.details("10/12/2026", repertoire: "GUIDA-01"),
                                     participants: [seller, buyer, omitted, hidden], properties: [house])
        workspace.updateRecords(records)
        var simple = SaleData()
        simple.subjects[omitted.id] = SaleSubject(presence: .mentioned, note: "precedente dante causa")
        simple.subjects[hidden.id] = SaleSubject(presence: .fileOnly)
        simple.answers[.parties] = ["assistance": "Senza assistenza"]
        simple.answers[.transfer] = ["effects": "Immediata"]
        simple.assets[house.id] = ["use": "Abitazione"]
        simple.rows[.rights] = [SaleRow(answers: ["asset": house.id.uuidString, "seller": seller.id.uuidString,
                                                  "buyer": buyer.id.uuidString, "right": "Piena proprietà", "share": "1/1"])]
        simple.answers[.origins] = ["continuity": "Continuità verificata", "searchDate": "09/12/2026"]
        simple.rows[.origins] = [SaleRow(answers: ["kind": "Compravendita", "date": "16/05/2016",
                                                   "title": "Atto dimostrativo rep. 239", "registration": "Roma, formalità 277/194"])]
        simple.answers[.burdens] = ["state": SaleSchema.clear]
        simple.technical[house.id] = [
            "urban": "Titoli edilizi indicati", "titles": "Titolo fittizio ROM-2002/28",
            "deviations": "Nessuna dichiarata", "cadastre": "Dichiarazione degli intestatari",
            "plan": "Protocollo dimostrativo PLAN-01", "cadastreOwners": "Corrispondenza verificata",
            "energy": SaleSchema.attached, "energyDetails": "APE fittizio APE-7 consegnato all’acquirente",
            "occupancy": "Attestata", "occupancyDetail": "Attestazione fittizia AG-9"
        ]
        simple.answers[.payments] = ["total": "180.000,00", "prior": "Non richiamato", "deposit": "Non richiesto",
                                     "agency": "Senza mediazione", "receipt": "Per le somme già incassate",
                                     "legalMortgage": "Rinuncia espressa"]
        simple.rows[.payments] = [SaleRow(answers: ["kind": "Bonifico", "amount": "180.000,00",
                                                     "status": "Alla stipula", "detail": "Riferimento dimostrativo BON-010"])]
        simple.answers[.possession] = ["delivery": "Alla stipula", "occupation": "Libero", "condominium": "Non pertinente"]
        simple.answers[.tax] = ["regime": "Imposta di registro", "firstHome": "Nessuna",
                                "value": "Non richiesto", "expenses": "A carico dell’acquirente"]
        simple.answers[.closing] = ["reading": "Lettura eseguita"]
        simple.rows[.attachments] = [SaleRow(answers: ["label": "A", "title": "Attestato energetico dimostrativo"])]
        workspace.setSaleData(simple, in: id)
        let basic = try require(workspace.selected, "Atto ordinario")
        precondition(basic.issues().isEmpty, "\(basic.issues().map(\.message))")
        let basicText = basic.exportBody(markDraft: false).string
        precondition(basicText.contains("MENZIONATA Ada, precedente dante causa")
                     && !basicText.contains("RISERVATO") && !basicText.contains("⟦")
                     && !basicText.contains(SaleText.invisible) && basicText.contains("180.000,00"))

        let proxy = AdditionalSamples.person("Paolo", "Sereni", .male, birth: "08/09/1976", street: "via delle Tavole",
                                             civic: "14", status: "celibe", profession: "procuratore", role: .attorney)
        let land = RealProperty(kind: .land, description: "Terreno dimostrativo", location: AdditionalSamples.address("via dei Campi", "2"),
                                cadastralTown: "Roma", cadastralCode: "H501", sheet: "5", parcel: "77", category: "Prato")
        records.participants.append(proxy)
        records.properties.append(land)
        workspace.updateRecords(records)
        var advanced = simple
        advanced.subjects[seller.id] = SaleSubject(presence: .represented, representative: proxy.id, authority: "procura speciale dimostrativa 12/2026")
        advanced.assets[land.id] = ["use": "Terreno agricolo"]
        advanced.rows[.rights, default: []].append(SaleRow(answers: ["asset": land.id.uuidString, "seller": seller.id.uuidString,
                                                                    "buyer": buyer.id.uuidString, "right": "Piena proprietà", "share": "1/1"]))
        advanced.technical[land.id] = ["zoning": "Zona agricola dimostrativa", "cdu": SaleSchema.attached,
                                       "cduReference": "CDU simulato 18", "cduDate": "03/12/2026", "cduChanges": "La parte dichiara che non sono intervenute modifiche."]
        advanced.answers[.burdens] = ["state": SaleSchema.burdensPresent]
        advanced.rows[.burdens] = [
            SaleRow(answers: ["asset": house.id.uuidString, "kind": "Ipoteca volontaria", "subject": "Banca Civile Demo",
                              "reference": "Ipoteca dimostrativa 28/3", "action": SaleSchema.assumeMortgage,
                              "residual": "60.000,00", "detail": "Titolo di frazionamento simulato FRA-09",
                              "bank": "Accollo interno, come da pattuizione"]),
            SaleRow(answers: ["asset": land.id.uuidString, "kind": "Servitù", "subject": "Fondo limitrofo",
                              "reference": "Atto dimostrativo del 2016", "action": "Permane", "detail": "Servitù di passaggio a nord"])
        ]
        advanced.answers[.payments]?["deposit"] = "Con incarico di deposito"
        advanced.answers[.payments]?["release"] = "Svincolo dopo le formalità pattuite."
        advanced.rows[.payments] = [
            SaleRow(answers: ["kind": SaleSchema.assumption, "status": "Alla stipula", "amount": "60.000,00", "detail": "Quota da conteggio simulato"]),
            SaleRow(answers: ["kind": SaleSchema.escrow, "status": "Alla stipula", "amount": "120.000,00", "detail": "Deposito simulato sul conto dedicato"])
        ]
        advanced.special = [SaleSpecialEntry(kind: "rural", answers: ["asset": land.id.uuidString,
             "detail1": "Confini e coltivatori esaminati.", "detail2": "Rinunce documentate nel fascicolo dimostrativo."])]
        advanced.rows[.attachments, default: []].append(SaleRow(answers: ["label": "B", "title": "CDU simulato 18"]))
        workspace.setSaleData(advanced, in: id)
        let complex = try require(workspace.selected, "Atto complesso")
        precondition(complex.issues().isEmpty, "\(complex.issues().map(\.message))")
        let full = complex.exportBody(markDraft: false).string
        precondition(!full.contains("⟦") && !full.contains("sui beni non gravano"))
        for phrase in ["Banca Civile Demo", "Servitù di passaggio", "Rinunce documentate", "procura speciale dimostrativa",
                       "Frazionamento e accollo", "CDU simulato", "Deposito sul conto dedicato", "Articolo 9"] {
            precondition(full.contains(phrase), phrase)
        }
        let doc = try Workspace.wordData(complex, draft: false)
        let word = try NSAttributedString(data: doc, options: [.documentType: NSAttributedString.DocumentType.officeOpenXML],
                                          documentAttributes: nil).string
        precondition(word.contains("Banca Civile Demo") && word.contains("Rinunce documentate"))
        let pdf = try EditorController.makePDF(complex, draft: false)
        let pdfText = (0..<pdf.pageCount).compactMap { pdf.page(at: $0)?.string }.joined(separator: "\n")
        precondition(pdfText.contains("COMPRAVENDITA IMMOBILIARE") && pdfText.contains("CDU simulato"))
        precondition(pdf.write(to: directory.appendingPathComponent("Compravendita-guidata-complessa.pdf")))

        var unresolved = advanced
        unresolved.answers[.burdens]?["state"] = SaleSchema.review
        unresolved.rows[.payments]?[1].answers["amount"] = "119.000,00"
        unresolved.special = []
        unresolved.subjects[proxy.id] = SaleSubject(presence: .mentioned, note: "Soggetto assente")
        workspace.setSaleData(unresolved, in: id)
        let pending = try require(workspace.selected, "Atto con verifiche aperte")
        precondition(pending.issues().contains { $0.field.saleSection == .burdens })
        precondition(pending.issues().contains { $0.message.contains("non coincide") })
        precondition(pending.issues().contains { $0.message.contains("rappresentante") })
        let draftText = pending.exportBody(markDraft: true).string
        precondition(draftText.hasPrefix("BOZZA") && !draftText.contains("Banca Civile Demo") && !draftText.contains("Rinunce documentate"))
        let draftPDF = try EditorController.makePDF(pending, draft: true)
        let draftPDFText = (0..<draftPDF.pageCount).compactMap { draftPDF.page(at: $0)?.string }.joined(separator: "\n")
        precondition(draftPDFText.contains("BOZZA") && !draftPDFText.contains("Banca Civile Demo") && !draftPDFText.contains("Rinunce documentate"))
        let draftWordData = try Workspace.wordData(pending, draft: true)
        let draftWord = try NSAttributedString(data: draftWordData, options: [.documentType: NSAttributedString.DocumentType.officeOpenXML],
                                               documentAttributes: nil).string
        precondition(draftWord.contains("BOZZA") && !draftWord.contains("Banca Civile Demo") && !draftWord.contains("Rinunce documentate"))

        workspace.setSaleData(advanced, in: id)
        workspace.savePendingChanges()
        let reopened = Workspace(file: file)
        precondition(reopened.selected?.sale == advanced && reopened.selected?.issues().isEmpty == true)
        precondition(reopened.templates.filter { $0.id == SaleTemplate.id }.count == 1)
        reopened.createTemplate(fromDraft: "Modello personale")
        let copied = try require(reopened.selected, "Modello personale da compravendita")
        precondition(copied.sale == SaleData() && !copied.body.attributed().string.contains("Banca Civile Demo"))
    }

    @MainActor
    private static func verifyTrashAndTypography(in directory: URL) throws {
        let file = directory.appendingPathComponent("Archivio-cestino.json")
        let workspace = Workspace(file: file)
        workspace.newDocument(kind: .draft, named: "Bozza da conservare nel Cestino")
        let draftID = try require(workspace.selectedID, "Bozza selezionata")
        let editor = workspace.editor
        editor.insertText("Titolo di prova\nTesto normale")
        let text = editor.scroll.canvas.storage
        let body = try require(text.attribute(.font, at: text.length - 1, effectiveRange: nil) as? NSFont, "Font del corpo")
        precondition(body.familyName == DocumentTypography.bodyFamily)
        editor.go(to: NSRange(location: 0, length: 0), focus: false)
        editor.applyHeading(1)
        let title = try require(text.attribute(.font, at: 0, effectiveRange: nil) as? NSFont, "Font del titolo")
        precondition(title.familyName == DocumentTypography.titleFont(18).familyName)
        precondition(title.familyName != body.familyName)
        editor.go(to: NSRange(location: text.length - 5, length: 5), focus: false)
        editor.setFamily("Helvetica")
        let chosen = try require(text.attribute(.font, at: text.length - 1, effectiveRange: nil) as? NSFont, "Font applicato")
        precondition(chosen.familyName == "Helvetica")

        workspace.newDocument(kind: .draft, named: "Prova stili")
        editor.applyHeading(1)
        editor.insertText("Titolo")
        let view = try require(editor.scroll.canvas.pages.first?.textView, "Pagina per il test degli stili")
        precondition(editor.textView(view, doCommandBy: #selector(NSResponder.insertNewline(_:))))
        editor.insertText("Corpo")
        let styled = editor.scroll.canvas.storage
        precondition(styled.string == "Titolo\nCorpo")
        precondition((styled.attribute(.font, at: styled.length - 1, effectiveRange: nil) as? NSFont)?.familyName == body.familyName)
        workspace.moveToTrash(draftID)
        precondition(workspace.selectedID != draftID && workspace.document(draftID) == nil)
        precondition(workspace.trashedDocuments.contains { $0.id == draftID })
        let templateID = try require(workspace.templates.first?.id, "Modello")
        workspace.moveToTrash(templateID)
        workspace.moveToTrash(MortisCausaSample.deedID)
        workspace.savePendingChanges()

        let reopened = Workspace(file: file)
        precondition(reopened.document(templateID) == nil && reopened.document(MortisCausaSample.deedID) == nil)
        precondition(Set(reopened.trashedDocuments.map(\.id)) == [draftID, templateID, MortisCausaSample.deedID])
        reopened.restoreFromTrash(draftID)
        precondition(reopened.selectedID == draftID)
        precondition(reopened.selected?.body.attributed().string == "Titolo di prova\nTesto normale")
        reopened.restoreFromTrash(templateID)
        precondition(reopened.templates.contains { $0.id == templateID })
        reopened.deleteFromTrash(MortisCausaSample.deedID)
        reopened.savePendingChanges()
        let afterDeletion = Workspace(file: file)
        precondition(afterDeletion.trashedDocuments.isEmpty)
        precondition(afterDeletion.document(MortisCausaSample.deedID) == nil)
        precondition(afterDeletion.document(MortisCausaSample.notesID) != nil)
        for document in afterDeletion.drafts + afterDeletion.templates { afterDeletion.moveToTrash(document.id) }
        precondition(afterDeletion.selectedID == nil && afterDeletion.editor.scroll.canvas.storage.length == 0)
        afterDeletion.savePendingChanges()
        let empty = Workspace(file: file)
        precondition(empty.drafts.isEmpty && empty.templates.isEmpty && empty.selectedID == nil)
    }

    @MainActor
    private static func verifyVariables(in directory: URL) throws {
        let file = directory.appendingPathComponent("Archivio-variabili.json")
        let workspace = Workspace(file: file)
        let editor = workspace.editor
        let paper = editor.scroll.canvas
        let deed = try require(workspace.selected, "Facsimile con apertura separata")
        let field = try require(deed.fields.first { $0.type == .notaryName }, "Nome del notaio separato")
        for type in [FieldType.deedDay, .deedMonth, .deedYear, .notaryTitle, .notarySeat, .notarialDistrict,
                     .officeStreet, .officeCivic, .officeTownPhrase, .officeProvincePhrase] {
            precondition(deed.fields.contains { $0.type == type }, "Elemento separato: \(type)")
        }
        let first = try require(deed.body.spans.first { $0.link.field == field.id }, "Occorrenza originale")
        editor.go(to: NSRange(location: paper.storage.length, length: 0), focus: false)
        workspace.insertGenerated(.notaryName)
        let last = try require(workspace.selected?.body.spans.last { $0.link.field == field.id }, "Seconda occorrenza")
        precondition(first.link.occurrence != last.link.occurrence)

        let nameView = try require(paper.pages.first?.textView, "Prima pagina")
        let surname = NSRange(location: first.location + "Elisa ".utf16.count, length: "Valnera".utf16.count)
        precondition(!editor.textView(nameView, shouldChangeTextIn: surname, replacementString: "Valnera Rossi"))
        precondition(workspace.selected?.occurrenceText?[first.link.occurrence] == "Elisa Valnera Rossi")
        let end = NSRange(location: first.location + "Elisa Valnera Rossi".utf16.count, length: 0)
        precondition(!editor.textView(nameView, shouldChangeTextIn: end, replacementString: " Jr"))
        precondition(workspace.selected?.occurrenceText?[first.link.occurrence] == "Elisa Valnera Rossi Jr")
        workspace.setOccurrenceText("Elisa Valnera Rossi", link: first.link, in: deed.id)
        precondition(workspace.selected?.records?.details.notary == "Elisa Valnera")
        workspace.editRecords(in: deed.id) { $0.details.notary = "Elisa Brina" }
        let edited = try require(workspace.selected, "Atto aggiornato")
        precondition(edited.exportBody(markDraft: false).string.contains("notaia dott.ssa Elisa Valnera Rossi,"))
        precondition(edited.exportBody(markDraft: false).string.hasSuffix("Elisa Brina"))
        precondition(edited.body.spans.filter { $0.link.field == field.id }.count == 2)

        workspace.savePendingChanges()
        let reopened = Workspace(file: file)
        precondition(reopened.selected?.occurrenceText?[first.link.occurrence] == "Elisa Valnera Rossi")
        precondition(reopened.editor.scroll.canvas.storage.string.contains("notaia dott.ssa Elisa Valnera Rossi,"))
        reopened.setOccurrenceText(nil, link: first.link, in: deed.id)
        precondition(reopened.selected?.occurrenceText == nil)
        precondition(reopened.selected?.exportBody(markDraft: false).string.contains("notaia dott.ssa Elisa Brina,") == true)

        let template = try require(workspace.templates.first { $0.fields.contains { $0.type == .deedOpening } }, "Modello con formula intera")
        let oldOpening = try require(template.fields.first { $0.type == .deedOpening }, "Formula originaria")
        let oldLink = try require(template.body.spans.first { $0.link.field == oldOpening.id }?.link, "Collegamento della formula")
        workspace.select(template.id)
        precondition(workspace.splitOpening(oldLink, in: template.id))
        precondition(workspace.selected?.fields.contains { $0.type == .notaryName } == true)
        precondition(workspace.selected?.body.attributed().string.contains("⟦Nome e cognome del notaio⟧") == true)

        workspace.setOccurrenceText("Elisa in edizione", link: first.link, in: deed.id)
        precondition(workspace.selectedID == template.id)
        precondition(workspace.document(deed.id)?.exportBody(markDraft: false).string.contains("notaia dott.ssa Elisa in edizione,") == true)
    }

    @MainActor
    private static func verifyRecordBindings(in directory: URL) throws {
        let file = directory.appendingPathComponent("Archivio-collegamenti.json")
        let workspace = Workspace(file: file)
        let fixture = try require(workspace.selected?.records, "Schede del facsimile")
        let person = fixture.participants[0]
        let otherPerson = fixture.participants[1]
        let property = fixture.properties[1]
        let otherProperty = fixture.properties[0]
        let editor = workspace.editor
        let paper = editor.scroll.canvas
        workspace.newDocument(kind: .draft, named: "Prova campi da scheda")
        let actID = try require(workspace.selectedID, "Atto di prova")
        workspace.updateRecords(fixture)

        editor.insertText("CF ")
        workspace.insertRecordField(.person(.fiscalCode), recordID: person.id)
        editor.insertText(", subalterno ")
        workspace.insertRecordField(.property(.subaltern), recordID: property.id)
        editor.insertText(", conferma subalterno ")
        workspace.insertRecordField(.property(.subaltern), recordID: property.id)
        let first = try require(workspace.selected, "Atto con campi")
        let fiscal = try require(first.fields.first { $0.recordBinding?.attribute == .person(.fiscalCode) }, "Codice collegato")
        let subaltern = try require(first.fields.first { $0.recordBinding?.attribute == .property(.subaltern) }, "Subalterno collegato")
        let spans = first.body.spans.filter { $0.link.field == subaltern.id }
        precondition(first.fields.count == 2 && spans.count == 2)
        precondition(first.issues().isEmpty)
        let original = "CF \(person.fiscalCode), subalterno \(property.subaltern), conferma subalterno \(property.subaltern)"
        precondition(first.exportBody(markDraft: false).string == original)
        precondition(paper.storage.string == original)

        var reordered = fixture
        reordered.participants.swapAt(0, 1)
        reordered.properties.swapAt(0, 1)
        workspace.updateRecords(reordered)
        precondition(paper.storage.string == original)
        workspace.editRecords(in: actID) { records in
            let index = records.properties.firstIndex { $0.id == property.id }!
            records.properties[index].subaltern = "43"
        }
        precondition(paper.storage.string.hasSuffix("subalterno 43, conferma subalterno 43"))
        workspace.setOccurrenceText("43 (deposito)", link: spans[0].link, in: actID)
        workspace.editRecords(in: actID) { $0.participants.removeAll { $0.id == person.id } }
        let missing = try require(workspace.selected, "Atto con scheda rimossa")
        precondition(missing.output(for: fiscal) == nil)
        precondition(missing.issues().contains { $0.field.id == fiscal.id && $0.message.contains("rimossa") })
        precondition(!paper.storage.string.contains(otherPerson.fiscalCode))
        workspace.assignRecord(otherPerson.id, fieldID: fiscal.id, in: actID)
        precondition(paper.storage.string.hasPrefix("CF \(otherPerson.fiscalCode)"))

        workspace.savePendingChanges()
        let reopened = Workspace(file: file)
        let saved = try require(reopened.selected, "Atto riaperto")
        precondition(saved.exportBody(markDraft: false).string ==
                     "CF \(otherPerson.fiscalCode), subalterno 43 (deposito), conferma subalterno 43")
        precondition(saved.issues().isEmpty)
        let pdf = try EditorController.makePDF(saved, draft: false)
        precondition(pdf.string?.contains("43 (deposito)") == true)
        let word = try Workspace.wordData(saved, draft: false)
        let readWord = try NSAttributedString(data: word, options: [
            .documentType: NSAttributedString.DocumentType.officeOpenXML
        ], documentAttributes: nil)
        precondition(readWord.string.contains("43 (deposito)"))

        workspace.createTemplate(fromDraft: "Modello con schede da associare")
        let template = try require(workspace.selected, "Modello con riferimenti")
        precondition(template.records == nil && template.occurrenceText == nil)
        precondition(template.fields.allSatisfy { $0.recordBinding != nil && $0.recordBinding?.recordID == nil })
        workspace.insertRecordField(.person(.birthDate), recordID: nil)
        workspace.newDocument(kind: .draft, named: "Nuovo da modello", from: template.id)
        let fromTemplate = try require(workspace.selected, "Atto da modello")
        precondition(fromTemplate.issues().contains { $0.message.contains("Associa") })
        precondition(fromTemplate.records?.participants.isEmpty == true)
        workspace.updateRecords(fixture)
        workspace.assignRecord(person.id, fieldID: fiscal.id, in: fromTemplate.id)
        workspace.assignRecord(otherProperty.id, fieldID: subaltern.id, in: fromTemplate.id)
        let reassigned = try require(workspace.selected, "Riferimenti riassociati")
        precondition(reassigned.exportBody(markDraft: false).string.contains("subalterno \(otherProperty.subaltern)"))

        workspace.assignRecord(otherProperty.id, fieldID: fiscal.id, in: actID)
        let afterInvalid = try require(workspace.document(actID), "Atto dopo collegamento non compatibile")
        let currentFiscal = try require(afterInvalid.fields.first { $0.id == fiscal.id }, "Riferimento attuale")
        precondition(afterInvalid.output(for: currentFiscal) == otherPerson.fiscalCode)
        workspace.assignRecord(otherProperty.id, fieldID: subaltern.id, in: actID)
        let detached = try require(workspace.document(actID), "Atto aggiornato in secondo piano")
        precondition(detached.exportBody(markDraft: false).string.hasSuffix("43 (deposito), conferma subalterno \(otherProperty.subaltern)"))
        precondition(workspace.selectedID == fromTemplate.id)

        editor.go(to: NSRange(location: paper.storage.length, length: 0), focus: false)
        workspace.insertRecordField(.person(.fiscalCode), recordID: otherPerson.id)
        let twoPeople = try require(workspace.selected, "Due riferimenti a persone diverse")
        let fiscalFields = twoPeople.fields.filter { $0.recordBinding?.attribute == .person(.fiscalCode) }
        precondition(Set(fiscalFields.map(\.id)).count == 2)
        precondition(Set(fiscalFields.compactMap(twoPeople.output(for:))) == Set([person.fiscalCode, otherPerson.fiscalCode]))
    }

    @MainActor
    private static func verifyCaprauna(workspace: Workspace, directory: URL) throws {
        let act = try require(workspace.selected, "Facsimile iniziale")
        precondition(act.id == CapraunaSample.id)
        precondition(act.facsimile == true && act.issues().isEmpty)
        precondition(act.fields.allSatisfy { act.output(for: $0)?.filled != nil })
        let records = try require(act.records, "Schede del facsimile")
        precondition(records.participants.count == 5 && records.properties.count == 3)
        precondition(records.participants.filter { $0.role == .witness }.count == 2)
        precondition(records.properties.allSatisfy { $0.cadastralCode == "B692" })
        let exported = act.exportBody(markDraft: false).string
        precondition(exported.contains("SERRA Edda e Ada D’Oria vendono"))
        precondition(exported.contains("Sentieri del Poggio Demo S.r.l., che acquista"))
        precondition(exported.contains("Articolo 15"))
        precondition(!exported.contains("⟦"))
        workspace.connectArticles()
        let connected = try require(workspace.selected, "Articoli del facsimile")
        precondition(Articles.entries(in: connected).map(\.number) == Array(1...15))
        precondition(connected.exportBody(markDraft: false).string == exported)

        let pdf = try EditorController.makePDF(act, draft: false)
        precondition(pdf.pageCount >= 6)
        for index in 0..<pdf.pageCount {
            let page = try require(pdf.page(at: index), "Pagina del facsimile")
            precondition(page.string?.contains("FACSIMILE · DATI FITTIZI") == true)
        }
        let output = CommandLine.arguments.dropFirst().first.map { URL(fileURLWithPath: $0) }
            ?? directory.appendingPathComponent("Compravendita-Caprauna.pdf")
        try FileManager.default.createDirectory(at: output.deletingLastPathComponent(), withIntermediateDirectories: true)
        let data = try require(pdf.dataRepresentation(), "Dati PDF")
        try data.write(to: output, options: .atomic)
        print("Facsimile di \(pdf.pageCount) pagine, \(act.fields.count) campi compilati. \(output.path)")

        let other = try require(workspace.drafts.first { $0.id != act.id }, "Un altro atto")
        workspace.select(other.id)
        workspace.editRecords(in: act.id) {
            $0.participants[0].profession = "agronoma"
        }
        precondition(workspace.selected?.id == other.id)
        precondition(workspace.selected?.records == other.records)
        let changed = try require(workspace.drafts.first { $0.id == act.id }, "Atto modificato in finestra separata")
        precondition(changed.body.attributed().string.contains("di professione agronoma"))
        precondition(changed.records?.participants[0].profession == "agronoma")
        precondition(!workspace.editor.scroll.canvas.storage.string.contains("agronoma"))
    }

    @MainActor
    private static func verifyNotarialRecords(workspace: Workspace, directory: URL) throws {
        let example = try require(workspace.drafts.first { $0.facsimile != true && $0.records != nil }, "Esempio con schede")
        workspace.select(example.id)
        let records = try require(example.records, "Dati strutturati")
        let text = workspace.editor.scroll.canvas.storage.string
        precondition(records.participants.count == 2 && records.properties.count == 1)
        precondition(text.contains("nove del mese di dicembre dell’anno duemilaventisei"), text.debugDescription)
        precondition(text.contains("RINALDI Giulia, nata a Genova (GE) il 14 dicembre 1958"), text.debugDescription)
        precondition(text.contains("particella 351"), text)
        precondition(example.issues().isEmpty)

        let rome = try require(Municipality.search("Roma").first { $0.name == "Roma" }, "Comune di Roma in archivio")
        precondition(rome.code == "H501")
        precondition(Municipality.search("Perinaldo").contains { $0.code == "G454" })
        let birth = try require(ItalianDate.parse("01/01/2000"), "Data valida")
        precondition(ItalianDate.parse("29/02/2023") == nil)
        precondition(ItalianDate.parse("29/02/2024") != nil)
        let code = try require(FiscalCode.calculate(surname: "Marano", name: "Lucio", birth: birth, sex: .male, place: rome.code),
                               "Codice di prova")
        precondition(code == "MRNLCU00A01H501J", code)
        precondition(FiscalCode.isValid(code))
        precondition(!FiscalCode.isValid("MRNLCU00A01H501X"))
        precondition(!FiscalCode.isValid("5712375612385"))

        var editedRecords = records
        editedRecords.participants.swapAt(0, 1)
        editedRecords.participants[0].profession = "bibliotecario"
        editedRecords.properties.append(RealProperty(kind: .land, description: "Terreno di prova",
            location: CivicAddress(town: "Alassio"), floor: "2", sheet: "17", parcel: "100", cadastralIncome: "5,00",
            dominicalIncome: "52,30", agriculturalIncome: "26,20"))
        workspace.editor.go(to: NSRange(location: text.utf16.count, length: 0), focus: false)
        workspace.editor.insertClause(Clause(title: "Annotazione",
            body: RichDocument(NSAttributedString(string: "Annotazione libera da conservare."))))
        workspace.updateRecords(editedRecords)

        let updated = workspace.editor.scroll.canvas.storage.string
        let first = try require(updated.range(of: "MORELLI Luca"), "Prima comparizione")
        let second = try require(updated.range(of: "RINALDI Giulia"), "Seconda comparizione")
        precondition(first.lowerBound < second.lowerBound)
        precondition(updated.contains("bibliotecario"))
        precondition(updated.contains("Catasto Terreni") && updated.contains("reddito dominicale € 52,30"))
        precondition(!updated.contains("rendita catastale € 5,00"))
        precondition(updated.contains("Annotazione libera da conservare."))
        let draft = try require(workspace.selected, "Atto aggiornato")
        let exported = draft.exportBody(markDraft: false).string
        precondition(exported == updated)
        let word = try Workspace.wordData(draft, draft: false)
        let wordText = try NSAttributedString(data: word, options: [
            .documentType: NSAttributedString.DocumentType.officeOpenXML
        ], documentAttributes: nil).string
        precondition(wordText.contains("bibliotecario") && wordText.contains("reddito agrario € 26,20"))
        let ruledPDF = try EditorController.makePDF(draft, draft: false)
        precondition(ruledPDF.pageCount >= 2)
        precondition(ruledPDF.string?.contains("Repertorio") == true)
        precondition(ruledPDF.write(to: directory.appendingPathComponent("Atto-guidato.pdf")))

        workspace.savePendingChanges()
        let reopened = Workspace(file: directory.appendingPathComponent("Archivio.json"))
        precondition(reopened.selected?.records == editedRecords)
        precondition(reopened.editor.scroll.canvas.storage.string == updated)
        precondition(reopened.templates.count == workspace.templates.count)

        let count = workspace.drafts.count
        workspace.createTemplate(fromDraft: "Modello notarile riusabile")
        let template = try require(workspace.selected, "Template da atto con schede")
        precondition(template.records == nil)
        precondition(!template.body.attributed().string.contains("MORELLI Luca"))
        workspace.newDocument(kind: .draft, named: "Secondo atto", from: template.id)
        precondition(workspace.selected?.records == NotarialRecords())
        precondition(workspace.drafts.count == count + 1)
        let old = ActDocument.blank(kind: .draft)
        let previousFile = directory.appendingPathComponent("Archivio-precedente.json")
        let previousData = try JSONEncoder().encode(Workspace.Contents(documents: [old], clauses: [], selected: old.id))
        try previousData.write(to: previousFile)
        let migrated = Workspace(file: previousFile)
        precondition(migrated.selected?.id == old.id)
        precondition(migrated.drafts.count == 16 && migrated.templates.count == 7)
        migrated.savePendingChanges()
        let migratedAgain = Workspace(file: previousFile)
        precondition(migratedAgain.drafts.count == 16)

    }

    static func require<T>(_ value: T?, _ description: String) throws -> T {
        guard let value else {
            throw NSError(domain: "OpenNotaroSmoke", code: 1, userInfo: [NSLocalizedDescriptionKey: description])
        }
        return value
    }
}
