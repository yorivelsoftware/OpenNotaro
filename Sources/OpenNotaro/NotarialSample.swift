import AppKit

enum NotarialSample {
    private static let templateID = UUID(uuidString: "B5A241D8-3A60-49D7-9F93-794BB8330FB6")!

    static func add(to documents: inout [ActDocument], excluding deleted: Set<UUID> = []) -> UUID? {
        guard !deleted.contains(templateID), !documents.contains(where: { $0.id == templateID }) else { return nil }
        let template = makeTemplate()
        var draft = template.makingDraft(title: "Compravendita · Esempio guidato")
        draft.records = makeRecords()
        if let price = draft.fields.first(where: { $0.type == .amount }) { draft.values[price.id] = "185.000,00" }
        documents.append(contentsOf: [template, draft])
        return draft.id
    }

    private static func makeTemplate() -> ActDocument {
        let fields = [
            FieldDefinition(name: "Repertorio e raccolta", section: "Dati dell’atto", type: .deedReference, required: false),
            FieldDefinition(name: "Apertura notarile", section: "Dati dell’atto", type: .deedOpening),
            FieldDefinition(name: "Comparizioni", section: "Comparenti", type: .appearances),
            FieldDefinition(name: "Parte venditrice", section: "Comparenti", type: .sellerNames),
            FieldDefinition(name: "Parte acquirente", section: "Comparenti", type: .buyerNames),
            FieldDefinition(name: "Immobili", section: "Oggetto", type: .properties),
            FieldDefinition(name: "Prezzo pattuito", section: "Corrispettivo", type: .amount)
        ]
        let paper = Paper.protocolSheet
        let text = NSMutableAttributedString()
        func append(_ value: String, heading: Bool = false, centered: Bool = false) {
            text.append(NSAttributedString(string: value, attributes: Sample.attributes(paper, size: centered ? 12 : 11,
                                                                                       bold: heading, centered: centered)))
        }
        func field(_ index: Int) {
            let item = fields[index]
            var style = Sample.attributes(paper, size: 11)
            style[.linkedField] = FieldLink(field: item.id).raw
            text.append(NSAttributedString(string: item.placeholder, attributes: style))
        }

        field(0)
        append("\nREPUBBLICA ITALIANA\n", heading: true, centered: true)
        append("COMPRAVENDITA IMMOBILIARE\n", heading: true, centered: true)
        append("\n")
        field(1)
        append("\n\n")
        field(2)
        append("\n\nArticolo 1 · Oggetto\n", heading: true)
        field(3)
        append(" e ")
        field(4)
        append(" convengono la compravendita dei seguenti beni:\n")
        field(5)
        append("\n\nArticolo 2 · Corrispettivo\n", heading: true)
        append("Il prezzo pattuito è di ")
        field(6)
        append(".\n")

        return ActDocument(id: templateID, kind: .template, title: "Compravendita con schede", paper: paper,
                           body: RichDocument(text), fields: fields)
    }

    private static func makeRecords() -> NotarialRecords {
        var records = NotarialRecords()
        records.details = NotarialDetails(date: "09/12/2026", notary: "Andrea Verdi", seat: "Alassio", district: "Savona",
                                         office: CivicAddress(street: "via dell’Olmo", number: "14", town: "Alassio"),
                                         repertoire: "148", collection: "72")
        var seller = Participant(givenName: "Giulia", surname: "Rinaldi", birthDate: "14/12/1958",
                                 birthPlace: "Genova", birthProvince: "GE", birthPlaceCode: "D969", sex: .female,
                                 address: CivicAddress(street: "via della Quercia", number: "3", town: "Perinaldo"),
                                 civilStatus: "vedova", profession: "artigiana", role: .seller)
        var buyer = Participant(givenName: "Luca", surname: "Morelli", birthDate: "02/08/1995",
                                birthPlace: "Padova", birthProvince: "PD", birthPlaceCode: "G224", sex: .male,
                                address: CivicAddress(street: "via delle Ginestre", number: "51", town: "Diano Marina"),
                                civilStatus: "celibe", profession: "impiegato", role: .buyer)
        seller.fiscalCode = seller.candidate ?? ""
        buyer.fiscalCode = buyer.candidate ?? ""
        records.participants = [seller, buyer]
        records.properties = [
            RealProperty(description: "Appartamento", location: CivicAddress(street: "via delle Acacie", number: "8", town: "Alassio"),
                         floor: "2", sheet: "17", parcel: "351", subaltern: "6",
                         category: "A/2", grade: "3", consistency: "5 vani", surface: "94 m²",
                         cadastralIncome: "646,87", right: "piena proprietà", share: "1/1")
        ]
        return records
    }
}
