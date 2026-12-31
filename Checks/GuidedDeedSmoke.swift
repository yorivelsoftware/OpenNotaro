import AppKit

extension Smoke {
    @MainActor
    static func verifyGuideModels(in directory: URL) throws {
        let file = directory.appendingPathComponent("Archivio-modelli-guidati.json")
        let workspace = Workspace(file: file)
        let samples: [(GuidedDeedKind, () -> ActDocument, String)] = [
            (.donation, DonazioneSample.make, "riversibilità"),
            (.division, DivisioneSample.make, "2817"),
            (.mortgage, MutuoSample.make, "fideiussione"),
            (.easement, ServituSample.make, "servitù di passaggio pedonale e carrabile"),
            (.family, PattoFamigliaSample.make, "rinuncia a")
        ]
        for (kind, sample, clause) in samples {
            let template = try require(workspace.document(kind.templateID), kind.title)
            precondition(template.isTemplate && template.hasGuide && template.guide?.kind == kind)
            precondition(template.fields.compactMap(\.guideSection) == kind.sections.map(\.id))
            workspace.newDocument(kind: .draft, named: "Prova \(kind.title)", from: kind.templateID)
            let fresh = try require(workspace.selected, "Nuovo atto guidato")
            precondition(!fresh.isTemplate && fresh.facsimile != true && fresh.records == NotarialRecords())
            precondition(fresh.guide == GuidedDeed(kind: kind) && !fresh.issues().isEmpty)
            let records = try require(sample().records, "Schede del caso \(kind)")
            let guide = modelData(kind, records: records)
            workspace.updateRecords(records)
            workspace.setGuideData(guide, in: fresh.id)
            let document = try require(workspace.selected, "Atto guidato compilato")
            precondition(document.issues().isEmpty, "\(kind): \(document.issues().map(\.message))")
            let text = document.exportBody(markDraft: false).string
            precondition(!text.contains("⟦") && !text.contains("FACSIMILE") && !text.contains(SaleText.invisible), text)
            precondition(text.localizedStandardContains(clause), clause)
            precondition(workspace.editor.scroll.canvas.storage.string.localizedStandardContains(clause))
            let word = try Workspace.wordData(document, draft: false)
            let imported = try NSAttributedString(data: word, options: [
                .documentType: NSAttributedString.DocumentType.officeOpenXML
            ], documentAttributes: nil).string
            precondition(imported.localizedStandardContains(clause) && !imported.contains("⟦"))
            let pdf = try EditorController.makePDF(document, draft: false)
            precondition(pdf.pageCount >= 3 && pdf.string?.contains("Repertorio") == true)
            precondition(pdf.write(to: directory.appendingPathComponent("Modello-\(kind.rawValue).pdf")))

            try verifyGuideBranches(kind, guide: guide, records: records)

            let field = try require(document.fields.first { $0.guideSection == "closing" }, "Sezione di chiusura")
            let closing = try require(document.body.spans.first { $0.link.field == field.id }, "Collegamento alla chiusura")
            workspace.setOccurrenceText("Chiusura modificata localmente.", link: closing.link, in: fresh.id)
            var changed = guide
            changed.answers["closing"]?["costs"] = "La parte indicata assume integralmente le spese."
            workspace.setGuideData(changed, in: fresh.id)
            precondition(workspace.editor.scroll.canvas.storage.string.contains("Chiusura modificata localmente."))
            workspace.setOccurrenceText(nil, link: closing.link, in: fresh.id)
            precondition(workspace.editor.scroll.canvas.storage.string.contains("assume integralmente le spese"))

            var anotherRecords = records
            anotherRecords.details.notary = "Maria Prova"
            workspace.editRecords(in: fresh.id) { $0 = anotherRecords }
            precondition(workspace.editor.scroll.canvas.storage.string.contains("Maria Prova"))

            workspace.createTemplate(fromDraft: "Modello personale")
            let duplicate = try require(workspace.selected, "Modello personale da atto guidato")
            precondition(duplicate.guide == GuidedDeed(kind: kind) && duplicate.records == nil)
            precondition(!duplicate.body.attributed().string.contains("Maria Prova"))
            workspace.newDocument(kind: .draft, named: "Seconda bozza", from: duplicate.id)
            precondition(workspace.selected?.guide == GuidedDeed(kind: kind))
            precondition(workspace.selected?.records == NotarialRecords())
            changed.answers["closing"]?["costs"] = "Spese a carico della parte richiedente."
            workspace.setGuideData(changed, in: fresh.id)
            precondition(workspace.selected?.id != fresh.id)
            let background = try require(workspace.document(fresh.id), "Aggiornamento dell’atto non selezionato")
            precondition(background.body.attributed().string.contains("parte richiedente."))
            let secondText = workspace.editor.scroll.canvas.storage.string
            precondition(!secondText.contains("parte richiedente.") && !secondText.contains("Maria Prova"))
            workspace.savePendingChanges()
            let reopened = Workspace(file: file)
            precondition(reopened.document(fresh.id)?.guide == changed)
            precondition(reopened.document(fresh.id)?.records == anotherRecords)
            precondition(reopened.document(fresh.id)?.issues().isEmpty == true)
        }
        workspace.moveToTrash(GuidedDeedKind.donation.templateID)
        workspace.savePendingChanges()
        let reopened = Workspace(file: file)
        precondition(reopened.document(GuidedDeedKind.donation.templateID) == nil)
        precondition(reopened.templates.count == workspace.templates.count)
        precondition(reopened.templates.contains(where: { $0.id == SaleTemplate.id }))
        print("Verificati cinque nuovi modelli guidati, multipli percorsi, modifiche locali, bozze separate e formati di esportazione.")
    }

    private static func modelData(_ kind: GuidedDeedKind, records: NotarialRecords) -> GuidedDeed {
        var guide = GuidedDeed(kind: kind)
        let persons = records.participants.map { $0.id.uuidString }
        let assets = records.properties.map { $0.id.uuidString }
        func add(_ table: String, _ answers: SaleAnswers) {
            guide.rows[table, default: []].append(SaleRow(answers: answers))
        }
        guide.answers["parties"] = ["assistance": kind == .donation || kind == .family ? "Con testimoni" : "Senza assistenza"]
        guide.answers["closing"] = ["costs": "A carico delle parti secondo le quote indicate", "tax": "Regime ordinario per le singole attribuzioni",
                                    "registration": "Registrazione e formalità nei registri competenti"]
        add("annexes", ["letter": "A", "document": "Prospetto delle verifiche."])
        for asset in records.properties {
            add("propertyChecks", ["asset": asset.id.uuidString, "title": "titoli esaminati e trascritti come da allegato A",
                                   "search": "01/12/2026", "burdens": "Libero da formalità pregiudizievoli",
                                   "verification": asset.kind == .building ? "Fabbricato censito" : "Terreno",
                                   "buildingTitle": "Titoli comunali nel prospetto A", "plan": "Attestazione e planimetria nel prospetto A",
                                   "landUse": "Certificato e dichiarazione nel prospetto A"])
        }
        switch kind {
        case .donation:
            guide.answers["donation"] = ["value": "273.000,00", "basis": "stima dei diritti per cespite"]
            guide.answers["enjoyment"] = ["delivery": "Godimento trattenuto dall’usufruttuario"]
            for (asset, first, second) in [(assets[0], "168.000,00", "84.000,00"), (assets[1], "14.000,00", "7.000,00")] {
                add("gifts", ["from": persons[0], "to": persons[1], "asset": asset, "right": "nuda proprietà",
                              "share": "2/3", "value": first, "reserve": "Riserva vitalizia del donante"])
                add("gifts", ["from": persons[0], "to": persons[2], "asset": asset, "right": "nuda proprietà",
                              "share": "1/3", "value": second, "reserve": "Riserva vitalizia del donante"])
            }
            add("returnGift", ["scope": "quota di nuda proprietà del primo donatario", "event": "Premorienza del donatario"])
        case .division:
            guide.answers["estate"] = ["deceased": "Aldo Moretti", "date": "12/01/2025", "place": "Roma",
                                       "basis": "Successione legittima", "acceptance": "rogito e trascrizione nel prospetto A",
                                       "value": "600.000,00", "scope": "quattro cespiti al netto delle passività"]
            for person in persons { add("heirs", ["person": person, "share": "1/3"]) }
            guide.answers["lots"] = ["valuation": "perizia allegata approvata dalle parti"]
            let lots = [(0, "A", assets[0], "320.000,00"), (1, "B", assets[1], "135.000,00"),
                        (1, "B", assets[2], "50.000,00"), (2, "C", assets[3], "95.000,00")]
            for (person, lot, asset, value) in lots {
                add("assignments", ["recipient": persons[person], "lot": "Lotto \(lot)", "asset": asset,
                                    "right": "piena proprietà", "share": "1/1", "value": value])
            }
            guide.answers["equalization"] = ["mode": "Con conguaglio", "possession": "Consegna contestuale all’atto"]
            add("adjustments", ["debtor": persons[0], "creditor": persons[1], "amount": "15.000,00", "status": "Quietanzato",
                                "proof": "pagato per bonifico", "guarantee": "Rinuncia espressa", "terms": "rinuncia per voce saldata"])
            for (amount, day) in [("35.000,00", "04/06/2027"), ("70.000,00", "04/12/2027")] {
                add("adjustments", ["debtor": persons[0], "creditor": persons[2], "amount": amount, "status": "Differito", "due": day,
                                    "guarantee": "Iscrizione richiesta", "asset": assets[0], "terms": "iscrizione per la relativa frazione"])
            }
        case .mortgage:
            guide.answers["loan"] = ["lender": persons[0], "principal": "210.000,00", "regime": "Credito immobiliare ai consumatori",
                                     "purpose": "acquisto e lavori", "regimeDetails": "offerta e documenti precontrattuali agli atti"]
            add("borrowers", ["person": persons[1], "liability": "obbligazione personale per l’intero debito"])
            guide.answers["amortization"] = ["rateType": "Tasso fisso", "fixed": "3,60%", "periods": "240 rate mensili",
                                             "first": "10/01/2027", "last": "10/12/2046", "plan": "piano allegato all’offerta",
                                             "costs": "come da foglio economico sottoscritto", "default": "come da condizioni approvate"]
            add("tranches", ["amount": "195.000,00", "receiver": persons[1], "status": "Già resa disponibile", "instructions": "accredito su conto dichiarato"])
            add("tranches", ["amount": "15.000,00", "receiver": persons[1], "status": "Differita o condizionata", "instructions": "erogazione dopo la documentazione dei lavori"])
            guide.answers["security"] = ["release": "Adempimenti a cura del mutuante secondo legge"]
            for (index, capacity, cap) in [(0, "Mutuatario", "300.000,00"), (1, "Terzo datore d’ipoteca", "120.000,00")] {
                add("mortgages", ["grantor": persons[index + 1], "capacity": capacity, "asset": assets[index], "right": "piena proprietà per 1/1",
                                  "cap": cap, "grade": "primo grado", "scope": "credito e accessori entro la somma iscritta"])
            }
            add("surety", ["guarantor": persons[3], "cap": "45.000,00", "terms": "limite comprensivo di accessori"])
        case .easement:
            for (index, asset, share) in [(0, assets[0], "1/2"), (1, assets[0], "1/2"), (2, assets[1], "1/1")] {
                add("holders", ["owner": persons[index], "asset": asset, "share": share])
            }
            add("routes", ["dominant": assets[0], "servient": assets[1], "use": "pedonale e carrabile",
                           "benefit": "accesso del fondo alla strada", "layout": "42 m x 3,60 m sul lato est", "plan": "tavola B", "term": "Perpetua"])
            guide.answers["exercise"] = ["users": "Titolari e loro incaricati", "access": "Con cancello o dispositivo",
                                         "devices": "Chiavi consegnate e apertura di sicurezza", "maintenance": "Riparto convenzionale",
                                         "dominantShare": "65/100", "servientShare": "35/100"]
            guide.answers["consideration"] = ["mode": "Onerosa", "price": "18.000,00"]
            for person in persons.prefix(2) {
                add("easementPayments", ["payer": person, "recipient": persons[2], "amount": "9.000,00",
                                         "status": "Ricevuto e quietanzato", "proof": "bonifico indicato nel prospetto"])
            }
            add("relocation", ["terms": "Spese a chi richiede il mutamento."])
        case .family:
            guide.answers["enterprise"] = ["founder": persons[0], "object": "Partecipazioni sociali", "name": "Fornaci Capitolina S.r.l.",
                                           "details": "sede, iscrizione e titolarità come da visura", "company": "regole statutarie documentate",
                                           "value": "1.800.000,00", "report": "perizia condivisa nel fascicolo",
                                           "family": "coniuge e tre figli come da stato civile"]
            add("successionGrants", ["recipient": persons[2], "kinship": "figlia", "scope": "partecipazione del 70%",
                                    "value": "1.800.000,00", "effects": "formalità societarie a cura del notaio"])
            guide.answers["familySettlement"] = ["mode": "Presenti e da regolare", "basis": "un quarto al coniuge e un sesto per ciascun figlio"]
            add("entitlements", ["recipient": persons[1], "capacity": "coniuge", "share": "1/4", "gross": "450.000,00", "waiver": "Nessuna rinuncia"])
            add("entitlements", ["recipient": persons[3], "capacity": "figlio", "share": "1/6", "gross": "300.000,00", "waiver": "Nessuna rinuncia"])
            add("entitlements", ["recipient": persons[4], "capacity": "figlio", "share": "1/6", "gross": "300.000,00",
                                 "waiver": "Rinuncia parziale", "amountWaived": "60.000,00", "reason": "liberazione per la parte qui indicata"])
            add("settlements", ["debtor": persons[2], "recipient": persons[1], "amount": "210.000,00", "kind": "Attribuzione immobiliare",
                                "asset": assets[0], "right": "piena proprietà", "share": "1/1", "terms": "proprietà attribuita immediatamente"])
            add("settlements", ["debtor": persons[2], "recipient": persons[1], "amount": "240.000,00", "kind": "Denaro quietanzato", "terms": "quietanza del coniuge"])
            add("settlements", ["debtor": persons[2], "recipient": persons[3], "amount": "300.000,00", "kind": "Denaro differito",
                                "due": "09/12/2027", "terms": "versamento al termine pattuito"])
            add("settlements", ["debtor": persons[2], "recipient": persons[4], "amount": "240.000,00", "kind": "Denaro quietanzato", "terms": "bonifico tracciato"])
            guide.answers["familyEffects"] = ["withdrawal": "Senza facoltà convenzionale"]
            add("installmentSecurity", ["kind": "Garanzia bancaria", "cap": "300.000,00", "terms": "Garanzia collegata alla rata."])
        }
        return guide
    }

    private static func verifyGuideBranches(_ kind: GuidedDeedKind, guide: GuidedDeed, records: NotarialRecords) throws {
        var modified = guide
        switch kind {
        case .donation:
            modified.rows["gifts"]?[0].answers["right"] = "piena proprietà"
            let text = try require(modified.render("donation", records: records), "Donazione con scelta cambiata")
            precondition(text.components(separatedBy: "usufrutto vitalizio").count == 4)
            modified.rows["gifts"]?[0].answers["share"] = "1/1"
            precondition(modified.issues(in: "donation", records: records).contains(where: { $0.contains("eccede") }))
            var incomplete = records
            incomplete.participants.removeAll { $0.role == .witness }
            precondition(guide.issues(in: "parties", records: incomplete).contains(where: { $0.contains("testimoni") }))
        case .division:
            modified.answers["equalization"]?["mode"] = "Senza conguaglio"
            precondition(modified.render("equalization", records: records)?.contains("2817") == false)
            precondition(modified.issues(in: "equalization", records: records).contains(where: { $0.contains("non riconciliano") }))
            modified.answers["equalization"]?["mode"] = "Con conguaglio"
            modified.rows["adjustments"]?[1].answers["asset"] = records.properties[1].id.uuidString
            precondition(modified.issues(in: "equalization", records: records).contains(where: { $0.contains("assegnato al debitore") }))
        case .mortgage:
            modified.answers["amortization"]?["rateType"] = "Tasso variabile"
            modified.answers["amortization"]?["indexed"] = "Euribor maggiorato dello spread pattuito"
            precondition(modified.render("amortization", records: records)?.contains("3,60%") == false)
            modified.rows["mortgages"]?[1].answers["capacity"] = "Mutuatario"
            precondition(modified.issues(in: "security", records: records).contains(where: { $0.contains("elenco dei debitori") }))
            modified.rows["tranches"]?[0].answers["amount"] = "194.000,00"
            precondition(!modified.issues(in: "disbursement", records: records).isEmpty)
            modified.subjects[records.participants[3].id] = SaleSubject(presence: .fileOnly)
            precondition(modified.render("parties", records: records)?.contains(records.participants[3].name) == false)
            precondition(!modified.issues(in: "clauses", records: records).isEmpty)
        case .easement:
            modified.answers["consideration"]?["mode"] = "Gratuita con causa da indicare"
            modified.answers["consideration"]?["cause"] = "causa descritta nel fascicolo"
            precondition(modified.render("consideration", records: records)?.contains("18.000,00") == false)
            modified.rows["routes"]?[0].answers["servient"] = records.properties[0].id.uuidString
            precondition(modified.issues(in: "route", records: records).contains(where: { $0.contains("distinti") }))
            modified.answers["exercise"]?["dominantShare"] = "70/100"
            precondition(modified.issues(in: "exercise", records: records).contains(where: { $0.contains("sommar") }))
        case .family:
            modified.answers["familySettlement"]?["mode"] = "Nessun altro legittimario attuale"
            precondition(modified.render("familySettlement", records: records)?.contains("210.000,00") == false)
            precondition(modified.issues(in: "clauses", records: records).contains(where: { $0.contains("differite") }))
            modified.answers["familySettlement"]?["mode"] = "Presenti e da regolare"
            modified.rows["entitlements"]?[2].answers["amountWaived"] = "299.999,00"
            precondition(modified.issues(in: "familySettlement", records: records).contains(where: { $0.contains("dopo le rinunce") }))
        }
    }
}
