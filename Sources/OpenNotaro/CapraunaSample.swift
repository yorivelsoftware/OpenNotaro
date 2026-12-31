import AppKit

enum CapraunaSample {
    static let id = UUID(uuidString: "ca940de8-f8b9-4598-8ee8-e4f27d9e0407")!
    static let title = "Compravendita a Caprauna · Facsimile"

    static func add(to documents: inout [ActDocument], excluding deleted: Set<UUID> = []) -> UUID? {
        guard !deleted.contains(id), !documents.contains(where: { $0.id == id }) else { return nil }
        documents.append(make())
        return id
    }

    static func expandOpening(in documents: inout [ActDocument]) -> Bool {
        guard let index = documents.firstIndex(where: { $0.id == id }),
              let field = documents[index].fields.first(where: { $0.type == .deedOpening }),
              let opening = documents[index].body.spans.first(where: { $0.link.field == field.id })
        else { return false }
        return OpeningFormula.split(&documents[index], occurrence: opening.link.occurrence, preserveWording: true)
    }

    static func make() -> ActDocument {
        let act = FacsimileText()
        act.heading("FACSIMILE DIDATTICO", centered: true)
        act.heading("REPUBBLICA ITALIANA", centered: true)
        act.heading("COMPRAVENDITA IMMOBILIARE IN CAPRAUNA", centered: true)
        act.write("\n")
        act.link("Repertorio e raccolta", type: .deedReference, section: "Stipula")
        act.write("\n\n")
        act.link("Apertura notarile", type: .deedOpening, section: "Stipula")
        act.write("\n\n")
        act.link("Comparizioni e poteri", type: .appearances, section: "Comparenti")
        act.write("\n\n")
        act.paragraph("I dati personali, gli indirizzi puntuali, le identificazioni immobiliari, gli estremi documentali e i pagamenti di questo facsimile sono inventati per provare le funzioni di redazione. Il Comune di Caprauna e il suo codice catastale sono usati come ambientazione.")

        act.article(1, "Consenso e parti della vendita")
        act.link("Venditori", type: .sellerNames, section: "Comparenti")
        act.write(" vendono, ciascuno per la quota di un mezzo, a ")
        act.link("Acquirente", type: .buyerNames, section: "Comparenti")
        act.paragraph(", che acquista la piena proprietà per l’intero. La signora Serra interviene in proprio. Il signor Varo interviene unicamente per la venditrice rappresentata. La signora Olivieri interviene per la società acquirente e a titolo rappresentativo.")
        act.paragraph("I due testimoni indicati in comparizione assistono alla lettura di questo esempio. Ai fini della minuta, i richiami alla parte venditrice riguardano entrambi i titolari e i richiami alla parte acquirente riguardano la società, come individuata nella comparizione.")

        act.article(2, "Descrizione e identificazione dei beni")
        act.paragraph("I beni si trovano nel Comune di Caprauna, provincia di Cuneo. La vendita comprende un’abitazione, il deposito accessorio e un terreno contiguo. Gli identificativi catastali riportati qui di seguito sono di fantasia.")
        act.link("Immobili e dati catastali", type: .properties, section: "Immobili")
        act.write("\n")
        act.paragraph("L’abitazione comprende ingresso, cucina e soggiorno al piano rialzato, due camere, bagno e disimpegno al primo piano. Il deposito occupa il vano al piano seminterrato, raggiungibile dal cortile. Il terreno è disposto su tre fasce a valle. I confini citati nelle singole schede seguono lo schema grafico allegato al facsimile.")

        act.article(3, "Titolo di provenienza")
        act.paragraph("Nel caso simulato le venditrici hanno acquistato i beni in quote uguali con un precedente trasferimento. L’acquisto anteriore comprendeva già il deposito, identificato separatamente nella simulazione per rendere possibile la verifica delle consistenze.")
        act.link("Estremi della provenienza", type: .longText, section: "Titoli",
                 value: "Atto dimostrativo del 21 maggio 2018, repertorio DIM-804, raccolta DIM-392, trascrizione simulata PR-2018-0419 del 29 maggio 2018.")
        act.write("\n")
        act.paragraph("Le parti hanno concordato di riportare nel fascicolo dimostrativo una copia del titolo e una tabella di corrispondenza tra le quote di provenienza e quelle qui trasferite. Alla signora Serra e alla signora D’Oria compete un mezzo ciascuna prima del trasferimento.")

        act.article(4, "Prezzo e imputazione ai beni")
        act.write("Il prezzo complessivo della compravendita è stabilito in ")
        act.link("Prezzo complessivo", type: .amount, section: "Prezzo e pagamenti", value: "184.500,00")
        act.write(" (euro centoottantaquattromilacinquecento e zero centesimi). D’intesa tra le parti, il corrispettivo è imputato per ")
        act.link("Prezzo abitazione", type: .amount, section: "Prezzo e pagamenti", value: "158.000,00")
        act.write(" all’abitazione, per ")
        act.link("Prezzo deposito", type: .amount, section: "Prezzo e pagamenti", value: "12.000,00")
        act.write(" al deposito e per ")
        act.link("Prezzo terreno", type: .amount, section: "Prezzo e pagamenti", value: "14.500,00")
        act.paragraph(" al terreno. Si tratta di una ripartizione concordata per questo esempio, riportata a fini di leggibilità del fascicolo.")
        act.paragraph("Ciascuna venditrice ha diritto a euro 92.250,00. L’acquirente conferma che l’imputazione ai tre beni corrisponde al riepilogo economico condiviso prima della stipula.")

        act.article(5, "Acconto, saldo e quietanza")
        act.write("Nel caso dimostrativo la società ha versato un acconto complessivo di ")
        act.link("Acconto", type: .amount, section: "Prezzo e pagamenti", value: "18.450,00")
        act.write(" in data ")
        act.link("Data acconto", type: .date, section: "Prezzo e pagamenti", value: "20/11/2026")
        act.write(", con due disposizioni di euro 9.225,00 ciascuna. Alla stipula versa il saldo di ")
        act.link("Saldo", type: .amount, section: "Prezzo e pagamenti", value: "166.050,00")
        act.paragraph(", ripartito in due disposizioni di euro 83.025,00 ciascuna. Le parti identificano le operazioni mediante riferimenti dimostrativi, senza coordinate bancarie utilizzabili.")
        act.link("Riferimenti di pagamento", type: .longText, section: "Prezzo e pagamenti",
                 value: "Acconto SERRA: DEMO-CAP-AC-01. Acconto D’ORIA: DEMO-CAP-AC-02. Saldo SERRA: DEMO-CAP-SAL-01. Saldo D’ORIA: DEMO-CAP-SAL-02.")
        act.write("\n")
        act.paragraph("La signora Serra dà quietanza per quanto di sua spettanza. Il procuratore dà quietanza per conto della signora D’Oria nei limiti del potere riportato nella scheda della rappresentanza. La quietanza figura unicamente come parte della simulazione.")

        act.write("\n")
        act.article(6, "Consegna, possesso e accessi")
        act.write("La consegna dei beni è prevista il ")
        act.link("Data consegna", type: .date, section: "Consegna", value: "09/12/2026")
        act.paragraph(", con consegna delle chiavi dell’abitazione, del deposito e del cancello di ingresso. Le parti redigono un verbale separato che elenca le chiavi e riporta le letture di acqua ed energia alla consegna.")
        act.paragraph("La parte venditrice si impegna a liberare il deposito dagli utensili individuati nel verbale e a consegnare l’abitazione priva di beni personali. Restano nei locali soltanto il mobilio fisso e le dotazioni elencate nell’inventario dimostrativo. La parte acquirente conferma di aver ispezionato gli accessi veicolari e pedonali indicati nello schema.")

        act.article(7, "Confini, pertinenze e obblighi d’uso")
        act.paragraph("Il deposito è compreso in vendita insieme all’abitazione. Il terreno è descritto separatamente perché ha identificazione e consistenza proprie. Le parti fanno riferimento al rilievo dimostrativo per distinguere il cortile, il sedime del fabbricato e le fasce a valle.")
        act.paragraph("Nell’esempio il percorso di accesso non è incluso nella superficie del terreno. La società acquirente prende atto dell’impegno convenzionale, concordato tra i personaggi del facsimile, di mantenere sgombra la zona antistante il cancello. Gli eventuali lavori futuri sui muretti sono trattati separatamente nell’accordo di consegna.")

        act.article(8, "Dichiarazioni catastali")
        act.paragraph("Le venditrici indicano gli identificativi delle unità e richiamano le planimetrie simulate allegate. La parte acquirente dichiara di aver ricevuto la descrizione di consistenza, piano e accesso delle due unità urbane. Le parti distinguono la superficie catastale dell’abitazione da quella del terreno.")
        act.link("Riferimento planimetrie", type: .longText, section: "Catasto e urbanistica",
                 value: "Planimetria abitazione DIM-CAP-P1, planimetria deposito DIM-CAP-P2 ed estratto di mappa terreno DIM-CAP-M1, tutti datati 28 novembre 2026.")
        act.write("\n")
        act.paragraph("Per la verifica dimostrativa, il subalterno 2 individua l’abitazione e il subalterno 3 individua il deposito. Il terreno conserva il riferimento alla propria particella. Le planimetrie citate servono a rendere riconoscibili le tre schede nell’esempio.")

        act.article(9, "Situazione edilizia e destinazione del terreno")
        act.paragraph("Le parti illustrano il fascicolo tecnico simulato e richiamano i principali passaggi edilizi. La parte acquirente prende visione della relazione e distingue i dati descrittivi del fabbricato dagli estremi di destinazione del terreno.")
        act.link("Estremi edilizi", type: .longText, section: "Catasto e urbanistica",
                 value: "Pratica simulata DEMO-ED-2005-17 per il recupero del fabbricato, integrazione DEMO-ED-2012-04 relativa agli impianti e relazione di riscontro DEMO-RT-2026-09 del 26 novembre 2026.")
        act.write("\n")
        act.link("Destinazione terreno", type: .longText, section: "Catasto e urbanistica",
                 value: "Certificato dimostrativo DEMO-CDU-2026-31 del 24 novembre 2026. Destinazione descritta nel caso simulato: area agricola terrazzata.")
        act.write("\n")
        act.paragraph("Gli estremi sono riportati come campi compilati del facsimile. Ogni richiamo identifica una scheda descrittiva predisposta per la dimostrazione.")

        act.article(10, "Attestato energetico e documentazione tecnica")
        act.paragraph("Per l’abitazione viene descritto un attestato energetico dimostrativo. Il deposito è richiamato come unità accessoria priva di impianto di climatizzazione nel caso simulato. La parte acquirente prende visione delle tavole e degli schemi tecnici elencati nell’indice del fascicolo.")
        act.link("Attestato energetico", type: .longText, section: "Documentazione tecnica",
                 value: "APE dimostrativo DEMO-APE-CAP-026, data 25 novembre 2026, classe energetica E. Libretto impianto dimostrativo DEMO-LIB-14 consegnato con l’inventario.")
        act.write("\n")
        act.paragraph("La documentazione richiamata descrive gli impianti presenti nella simulazione. La consegna materiale dei fascicoli segue il verbale previsto per la consegna delle chiavi.")

        act.article(11, "Garanzie dichiarate e disponibilità del bene")
        act.paragraph("Nel caso fittizio la parte venditrice dichiara di avere la disponibilità dei beni e di trasferirli liberi da occupanti. Dichiara inoltre, ai fini della simulazione, che non sono stati sottoscritti contratti di locazione o comodato ancora in corso alla data prevista per la consegna.")
        act.paragraph("Le parti richiamano un riepilogo dimostrativo delle verifiche documentali. La parte acquirente ha ricevuto l’elenco delle pratiche note e il verbale di sopralluogo. Eventuali comunicazioni che riguardino periodi precedenti la consegna sono inoltrate al recapito indicato dalla parte venditrice.")

        act.article(12, "Mediazione e spese del fascicolo")
        act.paragraph("I personaggi del facsimile dichiarano di aver condotto direttamente la trattativa. Nel prospetto dimostrativo non figurano esborsi a mediatori. La parte acquirente assume le spese di scritturazione e le spese di gestione del fascicolo previste nel riepilogo condiviso.")
        act.paragraph("Per le utenze si assume come riferimento la data del verbale di consegna. I consumi anteriori a quella data sono imputati alla parte venditrice nel prospetto di esempio. I conguagli figurano in un prospetto a parte.")

        act.article(13, "Recapiti per le comunicazioni")
        act.paragraph("Le persone fisiche eleggono, per le comunicazioni del caso dimostrativo, i recapiti riportati nelle rispettive schede. La società acquirente indica la propria sede simulata e incarica la rappresentante di ricevere il verbale di consegna.")
        act.paragraph("L’invio del riepilogo e dell’indice dimostrativo avviene mediante le caselle riservate agli esempi. Per eventuali correzioni delle schede, le parti indicano il nominativo interessato e l’articolo pertinente.")
        act.link("Recapito di esempio", type: .text, section: "Comunicazioni", value: "fascicolo-caprauna@example.invalid")
        act.write("\n")

        act.article(14, "Indice del fascicolo dimostrativo")
        act.paragraph("A — Schede dei comparenti e fonti dei poteri.\nB — Descrizioni delle tre unità ed estratto di mappa.\nC — Riepilogo del prezzo e delle quattro disposizioni simulate.\nD — Indice delle pratiche edilizie e della documentazione energetica.\nE — Schema per consegna, inventario e letture delle utenze.")
        act.paragraph("I riferimenti A–E sono voci dell’indice narrativo dell’esercizio. Gli identificativi degli elaborati si trovano nei rispettivi articoli della minuta.")
        act.paragraph("Il riepilogo del fascicolo riporta, per ciascuna voce, il soggetto che l’ha consegnata, la data della consegna e il riferimento all’articolo in cui è richiamata. I comparenti verificano che le schede corrispondano ai tre beni contraddistinti nel testo. In sede di lettura viene confermata la distinzione tra planimetria del fabbricato, estratto relativo al terreno e prospetto di pagamento. L’indice associa inoltre il nome di ciascun rappresentante alla fonte dei poteri indicata nella relativa comparizione.")

        act.article(15, "Lettura e chiusura")
        act.write("Il facsimile è chiuso alle ")
        act.link("Ora di chiusura", type: .text, section: "Stipula", value: "11:40")
        act.paragraph(" del giorno indicato in apertura. Nella scena simulata la notaia dà lettura dell’atto ai comparenti in presenza dei due testimoni. La sequenza di chiusura identifica i soggetti, le loro qualità e il fascicolo richiamato sopra.")
        act.heading("NOMINATIVI DI CHIUSURA — SIMULAZIONE")
        act.paragraph("Edda Serra — parte venditrice.\nNereo Varo — procuratore di Ada D’Oria.\nViola Olivieri — rappresentante della società acquirente.\nAlma Borea e Dario Merlo — testimoni.\nElisa Valnera — notaia nel facsimile.")

        var document = ActDocument(id: id, kind: .draft, title: title, paper: .protocolSheet,
                                   body: RichDocument(act.text), fields: act.fields, values: act.values,
                                   records: records(), facsimile: true)
        document.refreshLinkedBody()
        if let field = document.fields.first(where: { $0.type == .deedOpening }),
           let opening = document.body.spans.first(where: { $0.link.field == field.id }) {
            _ = OpeningFormula.split(&document, occurrence: opening.link.occurrence, preserveWording: true)
        }
        return document
    }

    private static func records() -> NotarialRecords {
        var seller = person("Edda", "Serra", sex: .female, birth: "17/06/1971", place: "Ceva", province: "CN",
                            code: "C589", address: address("via della Ripa", "6", "Caprauna", "12070"),
                            status: "coniugata", regime: "separazione dei beni", profession: "vivaista", role: .seller)
        seller.roleDetail = "parte venditrice in proprio"
        let principal = person("Ada", "D’Oria", sex: .female, birth: "21/03/1975", place: "Mondovì", province: "CN",
                               code: "F351", address: address("via delle Felci", "9", "Ceva", "12073"),
                               status: "coniugata", regime: "separazione dei beni", profession: "illustratrice", role: .seller)
        var proxy = person("Nereo", "Varo", sex: .male, birth: "04/10/1980", place: "Ormea", province: "CN",
                           code: "G114", address: address("via della Fonte", "18", "Ormea", "12078"),
                           status: "coniugato", regime: "separazione dei beni", profession: "tecnico forestale", role: .seller)
        proxy.roleDetail = "procuratore della parte venditrice"
        proxy.representation = Representation(kind: .attorney, subjectKind: .individual, subjectName: "Ada D’Oria",
                                                subjectAddress: principal.address, subjectTaxCode: principal.fiscalCode,
                                                authority: "procura speciale dimostrativa a vendere e riscuotere",
                                                authorityDate: "27/11/2026", authorityReference: "DIM-PROC-42, allegato A")
        var administrator = person("Viola", "Olivieri", sex: .female, birth: "02/02/1987", place: "Cuneo", province: "CN",
                                   code: "D205", address: address("via delle Betulle", "4", "Mondovì", "12084"),
                                   status: "coniugata", regime: "separazione dei beni", profession: "amministratrice", role: .buyer)
        administrator.roleDetail = "amministratrice unica della parte acquirente"
        administrator.representation = Representation(kind: .legal, subjectKind: .organization,
            subjectName: "Sentieri del Poggio Demo S.r.l.", subjectAddress: address("via dei Faggi", "12", "Mondovì", "12084"),
            subjectTaxCode: "99000000002", vatNumber: "99000000002", registerReference: "iscrizione dimostrativa REA CN-DEMO-103",
            authority: "verbale dimostrativo di nomina e decisione di acquisto", authorityDate: "30/11/2026",
            authorityReference: "DIM-SOC-7, allegato A")
        let witnessOne = person("Alma", "Borea", sex: .female, birth: "08/01/1983", place: "Garessio", province: "CN",
                                code: "D920", address: address("via del Ginepro", "3", "Garessio", "12075"),
                                status: "coniugata", regime: "separazione dei beni", profession: "bibliotecaria", role: .witness)
        let witnessTwo = person("Dario", "Merlo", sex: .male, birth: "16/09/1979", place: "Ceva", province: "CN",
                                code: "C589", address: address("via del Cedro", "11", "Ceva", "12073"),
                                status: "coniugato", regime: "separazione dei beni", profession: "cartografo", role: .witness)
        let location = address("via dei Campi Alti", "7", "Caprauna", "12070")
        let building = RealProperty(description: "Abitazione con cortile di servizio", location: location,
            floor: "rialzato e primo", unit: "1", cadastralTown: "Caprauna", cadastralCode: "B692", section: "A", sheet: "9",
            parcel: "284", subaltern: "2", category: "A/3", grade: "2", consistency: "6,5 vani", surface: "123 m²",
            cadastralIncome: "438,61", right: "piena proprietà", share: "1/1", boundaries: "cortile a nord, deposito a est, fascia terrazzata a sud")
        let storage = RealProperty(description: "Deposito accessorio con ingresso dal cortile", location: location,
            floor: "seminterrato", unit: "2", cadastralTown: "Caprauna", cadastralCode: "B692", section: "A", sheet: "9",
            parcel: "284", subaltern: "3", category: "C/2", grade: "1", consistency: "31 m²", surface: "35 m²",
            cadastralIncome: "58,17", right: "piena proprietà", share: "1/1", boundaries: "vano scala, cortile e muro di contenimento")
        let field = RealProperty(kind: .land, description: "Terreno terrazzato in località Campi Alti",
            location: address("località Campi Alti", "snc", "Caprauna", "12070"), cadastralTown: "Caprauna",
            cadastralCode: "B692", section: "A", sheet: "9", parcel: "371", category: "prato", grade: "2", surface: "1.580 m²",
            dominicalIncome: "6,21", agriculturalIncome: "5,47", right: "piena proprietà", share: "1/1",
            boundaries: "sentiero a ovest, muro in pietra a nord e impluvio a sud")
        let details = NotarialDetails(date: "09/12/2026", notary: "Elisa Valnera", notarySex: .female, seat: "Caprauna",
            district: "Mondovì", office: address("via dei Larici", "20", "Caprauna", "12070"),
            repertoire: "DIM-1208", collection: "DIM-417")
        return NotarialRecords(details: details, participants: [seller, proxy, administrator, witnessOne, witnessTwo],
                               properties: [building, storage, field])
    }

    private static func address(_ street: String, _ number: String, _ town: String, _ postcode: String) -> CivicAddress {
        CivicAddress(street: street, number: number, town: town, province: "CN", postcode: postcode)
    }

    private static func person(_ name: String, _ surname: String, sex: RegistrySex, birth: String, place: String,
                               province: String, code: String, address: CivicAddress, status: String,
                               regime: String, profession: String, role: ParticipantRole) -> Participant {
        var person = Participant(givenName: name, surname: surname, birthDate: birth, birthPlace: place,
                                 birthProvince: province, birthPlaceCode: code, sex: sex, address: address,
                                 isDomicile: false, civilStatus: status, maritalRegime: regime, profession: profession,
                                 nationality: "italiana", role: role)
        person.fiscalCode = person.candidate ?? ""
        return person
    }
}

final class FacsimileText {
    let text = NSMutableAttributedString()
    private(set) var fields: [FieldDefinition] = []
    private(set) var values: [UUID: String] = [:]
    private let style = Sample.attributes(.protocolSheet, size: 11)

    func write(_ value: String) {
        text.append(NSAttributedString(string: value, attributes: style))
    }

    func paragraph(_ value: String) {
        write(value + "\n")
    }

    func heading(_ value: String, centered: Bool = false) {
        let attributes = Sample.attributes(.protocolSheet, size: centered ? 12 : 11, bold: true, centered: centered)
        text.append(NSAttributedString(string: value + "\n", attributes: attributes))
    }

    func article(_ number: Int, _ title: String) {
        write("\n")
        heading("Articolo \(number) · \(title)")
    }

    @discardableResult
    func link(_ name: String, type: FieldType, section: String, value: String? = nil) -> FieldDefinition {
        let field = FieldDefinition(name: name, section: section, type: type)
        register(field, value: value)
        return field
    }

    func register(_ field: FieldDefinition, value: String? = nil) {
        fields.append(field)
        if let value { values[field.id] = value }
        link(field)
    }

    @discardableResult
    func bind(_ name: String, to attribute: RecordAttribute, of recordID: UUID) -> FieldDefinition {
        let binding = RecordBinding(attribute: attribute, recordID: recordID)
        let field = FieldDefinition(name: name, section: attribute.section, type: .recordValue,
                                    recordBinding: binding)
        register(field)
        return field
    }

    func link(_ field: FieldDefinition) {
        var attributes = style
        attributes[.linkedField] = FieldLink(field: field.id).raw
        let display = values[field.id].flatMap(field.formatted) ?? field.placeholder
        text.append(NSAttributedString(string: display, attributes: attributes))
    }
}
