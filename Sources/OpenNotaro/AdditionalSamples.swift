import AppKit

enum AdditionalSamples {
    static let companyID = UUID(uuidString: "42447089-c1a7-45bc-8ab3-bf1693b9eb82")!
    static let proxyID = UUID(uuidString: "42447089-c1a7-45bc-8ab3-bf1693b9eb83")!

    static func add(to documents: inout [ActDocument], excluding deleted: Set<UUID> = []) -> Bool {
        let examples: [(UUID, () -> ActDocument)] = [
            (companyID, company), (proxyID, proxy),
            (InterVivosSample.deedID, InterVivosSample.deed),
            (InterVivosSample.notesID, InterVivosSample.notes),
            (MortisCausaSample.deedID, MortisCausaSample.deed),
            (MortisCausaSample.notesID, MortisCausaSample.notes),
            (CommercialSample.deedID, CommercialSample.deed),
            (CommercialSample.notesID, CommercialSample.notes),
            (DonazioneSample.id, DonazioneSample.make),
            (DivisioneSample.id, DivisioneSample.make),
            (MutuoSample.id, MutuoSample.make),
            (ServituSample.id, ServituSample.make),
            (PattoFamigliaSample.id, PattoFamigliaSample.make)
        ]
        let existing = Set(documents.map(\.id)).union(deleted)
        let missing = examples.filter { !existing.contains($0.0) }
        documents.append(contentsOf: missing.map { $0.1() })
        return !missing.isEmpty
    }

    private static func company() -> ActDocument {
        let act = opening("ATTO COSTITUTIVO DI SOCIETÀ A RESPONSABILITÀ LIMITATA")
        act.article(1, "Costituzione, sede e durata")
        act.write("Marta Leoni e Giulio Valli costituiscono una società a responsabilità limitata denominata «")
        act.link("Denominazione sociale", type: .text, section: "Società", value: "Officina delle Mappe Demo S.r.l.")
        act.write("», con sede nel Comune di Roma, all’indirizzo ")
        act.link("Sede legale", type: .text, section: "Società", value: "via della Cartografia n. 12")
        act.paragraph(". La società ha durata sino al 31 dicembre 2055, salvo proroga o scioglimento anticipato.")
        act.article(2, "Oggetto")
        act.paragraph("La società progetta, produce e commercializza prodotti cartografici, strumenti digitali per la catalogazione di archivi e materiali didattici. Può svolgere attività accessorie strumentali al raggiungimento dell’oggetto sociale, con esclusione delle attività riservate per legge e di qualsiasi raccolta del risparmio tra il pubblico.")
        act.article(3, "Capitale, sottoscrizioni e conferimenti")
        act.write("Il capitale sociale è stabilito in ")
        act.link("Capitale sociale", type: .amount, section: "Capitale", value: "20.000,00")
        act.paragraph(" ed è integralmente sottoscritto e versato in denaro.")
        act.paragraph("Marta Leoni sottoscrive una partecipazione di euro dodicimila, pari al sessanta per cento, e versa l’intero importo con bonifico dimostrativo SRL-01. Giulio Valli sottoscrive una partecipazione di euro ottomila, pari al quaranta per cento, e versa l’intero importo con bonifico dimostrativo SRL-02. L’amministratrice di seguito nominata dichiara di avere ricevuto gli importi ai fini della costituzione.")
        act.article(4, "Amministrazione e rappresentanza")
        act.paragraph("I soci nominano Marta Leoni amministratrice unica sino a revoca o dimissioni. La nominata, presente, accetta e dichiara che a suo carico non sussistono le cause di ineleggibilità applicabili né interdizioni dall’ufficio di amministratore adottate in uno Stato membro dell’Unione europea. La rappresentanza generale della società spetta all’amministratrice unica.")
        act.article(5, "Esercizi e deposito")
        act.paragraph("Gli esercizi sociali si chiudono al 31 dicembre. Il primo esercizio si chiude il 31 dicembre 2026. Le spese di costituzione, poste a carico della società per una stima complessiva di euro duemila, comprendono oneri, tributi e compensi preventivati nel caso dimostrativo.")
        act.paragraph("Il notaio cura il deposito dell’atto presso il competente Registro delle imprese. La società acquista personalità giuridica con l’iscrizione. Le parti approvano le norme di funzionamento di seguito riportate, che formano parte integrante dell’atto.")
        act.article(6, "Norme di funzionamento")
        act.paragraph("Le decisioni dei soci sono adottate nelle forme consentite dalla legge. La convocazione assembleare indica giorno, ora, luogo e materie da trattare ed è inviata agli indirizzi risultanti dagli atti sociali almeno otto giorni prima, con mezzo idoneo a provare la ricezione. Restano ferme le maggioranze e le competenze inderogabili previste dalla legge.")
        act.paragraph("Le partecipazioni sono trasferibili nel rispetto delle forme di legge. In caso di trasferimento a titolo oneroso a un estraneo, il socio comunica agli altri soci le condizioni della proposta. Questi possono esercitare la prelazione, alle stesse condizioni, entro trenta giorni dalla ricezione. Decorso il termine, il trasferimento può essere effettuato alle condizioni comunicate entro i successivi sessanta giorni.")
        act.paragraph("L’amministratrice predispone il bilancio e lo sottopone ai soci. Gli utili sono distribuiti soltanto previa decisione dei soci, dopo gli accantonamenti imposti dalla legge. Il diritto di recesso è esercitato nei casi e con le modalità previste dalla legge. L’organo di controllo o il revisore è nominato quando ricorrono i presupposti di legge.")
        act.article(7, "Lettura e chiusura")
        act.paragraph("Dell’atto e delle norme di funzionamento ho dato lettura ai comparenti, i quali li approvano. La sottoscrizione è soltanto rappresentata nel facsimile.")
        let founders = [
            person("Marta", "Leoni", .female, birth: "12/04/1982", street: "via delle Tavole",
                   civic: "20", status: "nubile", profession: "cartografa", role: .interveningParty,
                   detail: "socia fondatrice e amministratrice nominata"),
            person("Giulio", "Valli", .male, birth: "23/11/1985", street: "via dei Quaderni",
                   civic: "8", status: "celibe", profession: "programmatore", role: .interveningParty,
                   detail: "socio fondatore")
        ]
        return finish(act, id: companyID, title: "Costituzione di S.r.l. · Officina delle Mappe",
                      records: NotarialRecords(details: details("09/12/2026", repertoire: "DEMO-SRL-18"), participants: founders))
    }

    private static func proxy() -> ActDocument {
        let act = opening("PROCURA SPECIALE PER L’ACQUISTO DI UN IMMOBILE")
        act.article(1, "Nomina e oggetto")
        act.write("Irene Neri nomina procuratore speciale ")
        act.link("Procuratore designato", type: .text, section: "Mandato", value: "Paolo Donati")
        act.paragraph(", nato a Roma il 7 marzo 1983 e ivi domiciliato in via dei Quaderni n. 9, affinché acquisti in suo nome e per suo conto l’unità abitativa qui descritta.")
        act.link("Identificativi del bene", type: .properties, section: "Immobile")
        act.write("\n")
        act.article(2, "Limiti di prezzo e poteri")
        act.write("Il procuratore può stipulare unicamente entro il prezzo massimo di ")
        act.link("Prezzo massimo", type: .amount, section: "Mandato", value: "225.000,00")
        act.paragraph(", assolvere il prezzo con provvista della mandante mediante strumenti tracciabili, ottenere quietanza, richiedere il deposito del prezzo, ricevere le chiavi e rendere le dichiarazioni consentite sulla base dei documenti forniti dalla mandante.")
        act.paragraph("La procura esclude il potere di contrarre mutui, concedere ipoteche, concludere il contratto con sé stesso, agire in doppia rappresentanza o nominare sostituti. Eventuali modifiche di oggetto o superamenti del limite richiedono un distinto conferimento di poteri.")
        act.article(3, "Durata e chiusura")
        act.paragraph("La procura cessa con l’esecuzione dell’incarico e comunque il 31 marzo 2027, salva revoca anteriore e relativa opponibilità. Letto l’atto alla comparente, questa lo approva. La sottoscrizione è soltanto rappresentata nel facsimile.")
        let principal = person("Irene", "Neri", .female, birth: "22/10/1985", street: "via dei Quaderni",
                               civic: "3", status: "nubile", profession: "insegnante", role: .principal)
        let property = apartment("Appartamento dimostrativo", address: address("via delle Matite", "5"),
                                 sheet: "510", parcel: "991", unit: "12", subaltern: "19")
        return finish(act, id: proxyID, title: "Procura speciale per acquisto · Facsimile",
                      records: NotarialRecords(details: details("09/12/2026", repertoire: "DEMO-PROC-4"),
                                                participants: [principal], properties: [property]))
    }

    static func opening(_ title: String) -> FacsimileText {
        let act = FacsimileText()
        act.heading("FACSIMILE DIDATTICO", centered: true)
        act.heading("REPUBBLICA ITALIANA", centered: true)
        act.heading(title, centered: true)
        act.write("\n")
        act.link("Repertorio e raccolta", type: .deedReference, section: "Stipula")
        act.write("\n\n")
        act.link("Apertura notarile", type: .deedOpening, section: "Stipula")
        act.write("\n\n")
        act.link("Comparizioni e poteri", type: .appearances, section: "Comparenti")
        act.write("\n")
        act.paragraph("Delle identità personali dei comparenti io notaio sono certo.")
        return act
    }

    static func finish(_ act: FacsimileText, id: UUID, title: String, records: NotarialRecords?) -> ActDocument {
        var document = ActDocument(id: id, kind: .draft, title: title, paper: .protocolSheet,
                                   body: RichDocument(act.text), fields: act.fields, values: act.values,
                                   records: records, facsimile: true)
        document.refreshLinkedBody()
        if let field = document.fields.first(where: { $0.type == .deedOpening }),
           let opening = document.body.spans.first(where: { $0.link.field == field.id }) {
            _ = OpeningFormula.split(&document, occurrence: opening.link.occurrence, preserveWording: true)
        }
        if Articles.connectExisting(in: &document) { document.refreshLinkedBody() }
        return document
    }

    static func details(_ date: String, repertoire: String) -> NotarialDetails {
        NotarialDetails(date: date, notary: "Romolo Romani", seat: "Roma", district: "Roma, Velletri e Civitavecchia",
                        office: address("via Arenula", "1"), repertoire: repertoire, collection: repertoire + "-R")
    }

    static func address(_ street: String, _ civic: String) -> CivicAddress {
        CivicAddress(street: street, number: civic, town: "Roma", province: "RM")
    }

    static func person(_ name: String, _ surname: String, _ sex: RegistrySex, birth: String, street: String,
                       civic: String, status: String, profession: String, role: ParticipantRole,
                       detail: String = "") -> Participant {
        var person = Participant(givenName: name, surname: surname, birthDate: birth, birthPlace: "Roma",
                                 birthProvince: "RM", birthPlaceCode: "H501", sex: sex, address: address(street, civic),
                                 isDomicile: false, civilStatus: status, profession: profession,
                                 nationality: "italiana", role: role, roleDetail: detail)
        person.fiscalCode = person.candidate ?? ""
        return person
    }

    static func apartment(_ name: String, address: CivicAddress, sheet: String, parcel: String,
                          unit: String, subaltern: String) -> RealProperty {
        RealProperty(description: name, location: address, floor: "terzo", unit: unit, cadastralTown: "Roma",
                     cadastralCode: "H501", sheet: sheet, parcel: parcel, subaltern: subaltern, category: "A/2",
                     grade: "3", consistency: "6 vani", surface: "118 m²", cadastralIncome: "1.262,74",
                     right: "piena proprietà", share: "1/1", boundaries: "vano scala, cortile interno e appartamento confinante")
    }

    static func propertyList(in act: FacsimileText) {
        act.link("Descrizione catastale e confini", type: .properties, section: "Immobili")
        act.write("\n")
    }

    static func land(_ name: String, address: CivicAddress, sheet: String, parcel: String,
                     surface: String, category: String, boundaries: String) -> RealProperty {
        RealProperty(kind: .land, description: name, location: address, cadastralTown: address.town,
                     cadastralCode: "H501", sheet: sheet, parcel: parcel, category: category, grade: "2",
                     surface: surface, dominicalIncome: "51,36", agriculturalIncome: "33,12",
                     right: "piena proprietà", share: "1/1", boundaries: boundaries)
    }

    static func witnesses() -> [Participant] {
        [
            person("Clara", "Sarti", .female, birth: "24/07/1984", street: "via della Bufalotta", civic: "42",
                   status: "nubile", profession: "traduttrice", role: .witness),
            person("Bruno", "Ferretti", .male, birth: "19/09/1976", street: "via Nomentana", civic: "310",
                   status: "celibe", profession: "archivista", role: .witness)
        ]
    }
}
