import Foundation

enum SaleSection: String, Codable, CaseIterable, Identifiable {
    case parties, transfer, assets, origins, burdens, technical, payments, possession, tax, special, closing

    var id: Self { self }

    var title: String {
        switch self {
        case .parties: "Soggetti e presenza"
        case .transfer: "Diritti e quote"
        case .assets: "Beni e pertinenze"
        case .origins: "Provenienza"
        case .burdens: "Ipoteche e vincoli"
        case .technical: "Urbanistica e catasto"
        case .payments: "Prezzo e pagamenti"
        case .possession: "Consegna e garanzie"
        case .tax: "Regime fiscale"
        case .special: "Casi particolari"
        case .closing: "Allegati e chiusura"
        }
    }

    var heading: String? {
        switch self {
        case .parties, .special: nil
        case .transfer: "Consenso e diritti trasferiti"
        case .assets: "Identificazione dei beni"
        case .origins: "Provenienza"
        case .burdens: "Garanzie reali e formalità"
        case .technical: "Dichiarazioni urbanistiche, catastali ed energetiche"
        case .payments: "Prezzo, pagamento e mediazione"
        case .possession: "Consegna, godimento e garanzie"
        case .tax: "Regime tributario"
        case .closing: "Allegati e chiusura"
        }
    }

    var icon: String {
        switch self {
        case .parties: "person.2"
        case .transfer: "arrow.left.arrow.right"
        case .assets: "house"
        case .origins: "clock.arrow.circlepath"
        case .burdens: "lock.shield"
        case .technical: "ruler"
        case .payments: "eurosign.circle"
        case .possession: "key"
        case .tax: "percent"
        case .special: "square.stack"
        case .closing: "paperclip"
        }
    }
}

typealias SaleAnswers = [String: String]

struct SaleInput: Identifiable {
    enum Kind {
        case text, prose, date, amount, fraction, choice([String])
        case property, seller, buyer, party
    }

    let id: String
    let label: String
    let kind: Kind
    let required: Bool
    let hint: String?
    let gate: Gate?

    struct Gate {
        let key: String
        let values: [String]
        init(_ key: String, _ values: String...) {
            self.key = key
            self.values = values
        }
    }

    init(_ id: String, _ label: String, _ kind: Kind = .text, required: Bool = false,
         when gate: Gate? = nil, hint: String? = nil) {
        self.id = id
        self.label = label
        self.kind = kind
        self.required = required
        self.gate = gate
        self.hint = hint
    }

    func visible(in answers: SaleAnswers) -> Bool {
        guard let gate else { return true }
        return gate.values.contains(answers[gate.key, default: ""])
    }

    static func visible(_ inputs: [Self], in answers: SaleAnswers) -> [Self] {
        func enabled(_ input: Self, visited: Set<String>) -> Bool {
            guard input.visible(in: answers), !visited.contains(input.id) else { return false }
            guard let gate = input.gate, let parent = inputs.first(where: { $0.id == gate.key }) else { return true }
            return enabled(parent, visited: visited.union([input.id]))
        }
        return inputs.filter { enabled($0, visited: []) }
    }
}

enum SaleTable: String, Codable, CaseIterable, Identifiable {
    case rights, origins, burdens, payments, agency, attachments
    var id: Self { self }

    var title: String {
        switch self {
        case .rights: "Trasferimenti"
        case .origins: "Titoli di provenienza"
        case .burdens: "Formalità e vincoli"
        case .payments: "Voci del prezzo"
        case .agency: "Mediatori"
        case .attachments: "Allegati"
        }
    }

    var singular: String {
        switch self {
        case .rights: "Trasferimento"
        case .origins: "Provenienza"
        case .burdens: "Formalità"
        case .payments: "Pagamento"
        case .agency: "Mediatore"
        case .attachments: "Allegato"
        }
    }

    var addLabel: String {
        switch self {
        case .rights: "Aggiungi trasferimento"
        case .origins: "Aggiungi provenienza"
        case .burdens: "Aggiungi formalità"
        case .payments: "Aggiungi voce di prezzo"
        case .agency: "Aggiungi mediatore"
        case .attachments: "Aggiungi allegato"
        }
    }
}

enum SaleSchema {
    static let clear = "Nessuna formalità da dichiarare"
    static let burdensPresent = "Formalità o vincoli presenti"
    static let yes = "Sì"
    static let no = "No"
    static let review = "Da verificare"
    static let attached = "Allegato"
    static let legalException = "Esclusione motivata"
    static let assumeMortgage = "Frazionamento e accollo"
    static let assumption = "Accollo di mutuo"
    static let escrow = "Deposito prezzo dal notaio"
    static let mortgageTypes = ["Ipoteca volontaria", "Ipoteca giudiziale", "Ipoteca legale"]
    static let adopted = "Assolto"
    static let notApplicable = "Non applicabile"

    static func main(_ section: SaleSection) -> [SaleInput] {
        switch section {
        case .parties: parties
        case .transfer: transfer
        case .assets, .special: []
        case .origins: origins
        case .burdens: burdens
        case .technical: []
        case .payments: payments
        case .possession: possession
        case .tax: tax
        case .closing: closing
        }
    }

    static let parties: [SaleInput] = [
        .init("place", "Luogo effettivo della stipula", hint: "Compila se diverso dallo studio indicato nei dati dell’atto."),
        .init("assistance", "Assistenza all’atto", .choice(["Senza assistenza", "Con testimoni", "Con interprete", "Con testimoni e interprete"]), required: true),
        .init("language", "Lingua, intervento e modalità di traduzione", .prose, required: true,
              when: .init("assistance", "Con interprete", "Con testimoni e interprete")),
        .init("formalities", "Altre formalità personali o dichiarazioni dei soggetti", .prose,
              hint: "Ad esempio coniuge interveniente, parte non in grado di firmare, doppia rappresentanza o consenso specifico.")
    ]

    static let transfer: [SaleInput] = [
        .init("effects", "Decorrenza degli effetti", .choice(["Immediata", "Sospensivamente condizionata", "Risolutivamente condizionata", "Altro assetto"]), required: true),
        .init("condition", "Evento, termine, prova e pubblicità della condizione", .prose, required: true,
              when: .init("effects", "Sospensivamente condizionata", "Risolutivamente condizionata", "Altro assetto")),
        .init("terms", "Precisazioni su accessioni, esclusioni o perimetro", .prose)
    ]

    static let assets: [SaleInput] = [
        .init("use", "Destinazione dichiarata", .choice(["Abitazione", "Pertinenza", "Unità strumentale", "Unità in costruzione",
              "Terreno agricolo", "Terreno edificabile", "Altro"]), required: true),
        .init("useDetails", "Destinazione o destinazioni ulteriori", .text, required: true, when: .init("use", "Altro")),
        .init("main", "Bene principale (se compreso in questo atto)", .property, when: .init("use", "Pertinenza")),
        .init("externalMain", "Identificazione del bene principale esterno all’atto", when: .init("use", "Pertinenza")),
        .init("commons", "Parti comuni, millesimi, accessi o uso esclusivo", .prose),
        .init("scope", "Consistenza di fatto, destinazione e pattuizioni sul bene", .prose)
    ]

    static let origins: [SaleInput] = [
        .init("continuity", "Esito della verifica della continuità", .choice(["Continuità verificata", "Formalità integrativa prevista", review]), required: true),
        .init("continuityDetail", "Formalità da eseguire e titolo che la consente", .prose, required: true,
              when: .init("continuity", "Formalità integrativa prevista")),
        .init("searchDate", "Data delle ispezioni ipotecarie", .date, required: true),
        .init("searchDetail", "Titolari verificati, periodo, annotazioni e note delle ispezioni", .prose)
    ]

    static let burdens: [SaleInput] = [
        .init("state", "Esito su ipoteche, gravami e vincoli", .choice([clear, burdensPresent, review]), required: true),
        .init("scope", "Precisazioni sull’estensione della garanzia e sulle formalità", .prose),
        .init("consents", "Assensi, interventi dei creditori o altri consensi collegati", .prose, when: .init("state", burdensPresent))
    ]

    static let building: [SaleInput] = [
        .init("urban", "Regime delle menzioni urbanistiche", .choice(["Titoli edilizi indicati", "Inizio anteriore al 1° settembre 1967", "Regime speciale", review]), required: true),
        .init("titles", "Comune, titoli originari e successivi, protocolli e date", .prose, required: true,
              when: .init("urban", "Titoli edilizi indicati", "Regime speciale")),
        .init("earlier", "Dichiarazione sull’inizio dell’opera e titoli per opere successive", .prose, required: true,
              when: .init("urban", "Inizio anteriore al 1° settembre 1967")),
        .init("deviations", "Difformità o tolleranze riscontrate", .choice(["Nessuna dichiarata", "Tolleranze attestate", "Sanatoria definita", "Pendenze o difformità", review]), required: true),
        .init("deviationDetail", "Relazione, attestazione, provvedimento o difformità", .prose, required: true,
              when: .init("deviations", "Tolleranze attestate", "Sanatoria definita", "Pendenze o difformità")),
        .init("cadastre", "Conformità di dati e planimetria allo stato di fatto", .choice(["Dichiarazione degli intestatari", "Attestazione del tecnico", "Regime speciale", review]), required: true),
        .init("plan", "Identificazione della planimetria depositata e/o attestazione", .prose, required: true,
              when: .init("cadastre", "Dichiarazione degli intestatari", "Attestazione del tecnico", "Regime speciale")),
        .init("cadastreOwners", "Intestazioni catastali e registri immobiliari", .choice(["Corrispondenza verificata", "Esito documentato a parte", review]), required: true),
        .init("cadastreOwnerDetail", "Disallineamento e adempimento concordato", .prose, required: true,
              when: .init("cadastreOwners", "Esito documentato a parte")),
        .init("energy", "Attestato di prestazione energetica", .choice([attached, legalException, review]), required: true),
        .init("energyDetails", "Codice, data, tecnico, consegna e dichiarazioni relative all’APE", .prose, required: true, when: .init("energy", attached)),
        .init("energyException", "Ragione dell’esclusione dall’APE", .prose, required: true, when: .init("energy", legalException)),
        .init("occupancy", "Agibilità", .choice(["Attestata", "Non documentata", "In corso", "Regime speciale", review]), required: true),
        .init("occupancyDetail", "Estremi o informativa e pattuizioni sull’agibilità", .prose, required: true,
              when: .init("occupancy", "Attestata", "Non documentata", "In corso", "Regime speciale")),
        .init("utilities", "Impianti, dichiarazioni di conformità e documenti", .prose)
    ]

    static let land: [SaleInput] = [
        .init("zoning", "Destinazione urbanistica del terreno", .prose, required: true),
        .init("cdu", "Certificato di destinazione urbanistica", .choice([attached, legalException, review]), required: true),
        .init("cduReference", "Comune, protocollo e data del CDU", required: true, when: .init("cdu", attached)),
        .init("cduDate", "Data di rilascio del CDU", .date, required: true, when: .init("cdu", attached)),
        .init("cduChanges", "Dichiarazione del soggetto su varianti o modifiche intervenute", .prose, required: true, when: .init("cdu", attached)),
        .init("cduException", "Presupposto documentato dell’esclusione dal CDU", .prose, required: true, when: .init("cdu", legalException)),
        .init("landNotes", "Usi civici, accessi, recinzioni, consorzi, concessioni e altri elementi del fondo", .prose)
    ]

    static let payments: [SaleInput] = [
        .init("total", "Prezzo complessivo", .amount, required: true),
        .init("allocation", "Riparto del prezzo tra immobili o categorie fiscali", .prose),
        .init("prior", "Contratto preliminare", .choice(["Non richiamato", "Richiamato"]), required: true),
        .init("priorDate", "Data del preliminare", .date, required: true, when: .init("prior", "Richiamato")),
        .init("priorDetail", "Parti, titolo, registrazione, trascrizione, subentro o nomina", .prose, required: true, when: .init("prior", "Richiamato")),
        .init("deposit", "Deposito sul conto dedicato", .choice(["Non richiesto", "Con incarico di deposito"]), required: true),
        .init("release", "Incarico, importo, beneficiari, eventi e prova per lo svincolo", .prose, required: true,
              when: .init("deposit", "Con incarico di deposito")),
        .init("agency", "Mediazione", .choice(["Senza mediazione", "Con mediazione"]), required: true),
        .init("receipt", "Quietanza", .choice(["Per le somme già incassate", "Da rilasciare separatamente", "Con pattuizione specifica"]), required: true),
        .init("receiptDetail", "Ambito e condizioni della quietanza", .prose, required: true, when: .init("receipt", "Con pattuizione specifica")),
        .init("legalMortgage", "Ipoteca legale della venditrice", .choice(["Rinuncia espressa", "Riservata", "Regime specifico"]), required: true),
        .init("legalMortgageDetails", "Estremi, condizioni o specificazione", .prose, required: true, when: .init("legalMortgage", "Riservata", "Regime specifico"))
    ]

    static let possession: [SaleInput] = [
        .init("delivery", "Consegna e immissione nel possesso", .choice(["Alla stipula", "Anticipata", "Differita", "Mediante subentro in godimento"]), required: true),
        .init("deliveryDate", "Data o criterio di consegna", required: true, when: .init("delivery", "Anticipata", "Differita")),
        .init("deliveryTerms", "Chiavi, verbale, indennità, condizioni o riparto dei frutti e spese", .prose),
        .init("occupation", "Stato di occupazione", .choice(["Libero", "Locato", "In comodato", "Occupato ad altro titolo", review]), required: true),
        .init("occupationDetail", "Occupante, titolo, scadenze, canoni, deposito e subentro", .prose, required: true,
              when: .init("occupation", "Locato", "In comodato", "Occupato ad altro titolo")),
        .init("condominium", "Condominio", .choice(["Non pertinente", "Dati condominiali da dichiarare"]), required: true),
        .init("administrator", "Amministratore, attestazione pagamenti e stato del contenzioso", .prose, required: true,
              when: .init("condominium", "Dati condominiali da dichiarare")),
        .init("expenses", "Spese pregresse e straordinarie, riparto, regolamento e tabelle", .prose, required: true,
              when: .init("condominium", "Dati condominiali da dichiarare")),
        .init("warranty", "Garanzie, vizi conosciuti, interventi o pattuizioni specifiche", .prose)
    ]

    static let tax: [SaleInput] = [
        .init("regime", "Regime dell’operazione", .choice(["Imposta di registro", "Cessione soggetta a IVA", "Cessione esente IVA", "Regime misto o particolare", review]), required: true),
        .init("regimeDetails", "Aliquota dichiarata, imponibilità, opzione, soggetti e/o riparto", .prose, required: true,
              when: .init("regime", "Cessione soggetta a IVA", "Cessione esente IVA", "Regime misto o particolare")),
        .init("firstHome", "Richieste di agevolazione prima casa", .choice(["Nessuna", "Richiesta espressa"]), required: true),
        .init("firstHomeDetail", "Beneficiari, beni e dichiarazioni per l’agevolazione", .prose, required: true,
              when: .init("firstHome", "Richiesta espressa")),
        .init("value", "Richiesta del prezzo-valore", .choice(["Non richiesto", "Richiesto"]), required: true),
        .init("base", "Base catastale dichiarata per il prezzo-valore", .amount, required: true, when: .init("value", "Richiesto")),
        .init("baseScope", "Beni, rendite e quote cui si riferisce la richiesta", .prose, when: .init("value", "Richiesto")),
        .init("specialRules", "Crediti d’imposta, agevolazioni ulteriori, plusvalenza o dichiarazioni fiscali", .prose),
        .init("expenses", "Spese dell’atto e delle formalità", .choice(["A carico dell’acquirente", "A carico del venditore", "Riparto pattuito"]), required: true),
        .init("expensesDetail", "Riparto preciso delle spese", .prose, required: true, when: .init("expenses", "Riparto pattuito"))
    ]

    static let closing: [SaleInput] = [
        .init("reading", "Lettura degli allegati", .choice(["Nessun allegato", "Lettura eseguita", "Dispensa documentata"]), required: true),
        .init("notes", "Formula finale, sottoscrizioni e formalità particolari", .prose),
        .init("time", "Ora (se indicata nell’atto)", hint: "Esempio: 15:30.")
    ]

    static func rows(_ table: SaleTable) -> [SaleInput] {
        switch table {
        case .rights: rightsRows
        case .origins: originRows
        case .burdens: burdenRows
        case .payments: paymentRows
        case .agency: agencyRows
        case .attachments: attachmentRows
        }
    }

    static let rightsRows: [SaleInput] = [
        .init("asset", "Immobile o terreno", .property, required: true),
        .init("seller", "Dante causa", .seller, required: true),
        .init("buyer", "Avente causa", .buyer, required: true),
        .init("right", "Diritto trasferito", .choice(["Piena proprietà", "Nuda proprietà", "Usufrutto", "Uso", "Abitazione",
              "Superficie", "Proprietà superficiaria", "Enfiteusi", "Altro diritto"]), required: true),
        .init("share", "Quota del diritto (es. 1/1)", .fraction, required: true),
        .init("duration", "Durata, riserve o modalità di esercizio", .prose, required: true,
              when: .init("right", "Usufrutto", "Uso", "Abitazione", "Superficie", "Altro diritto")),
        .init("terms", "Precisazioni sulla posizione acquistata", .prose)
    ]

    static let originRows: [SaleInput] = [
        .init("asset", "Bene (tutti se omesso)", .property),
        .init("kind", "Tipo di titolo", .choice(["Compravendita", "Successione", "Donazione", "Divisione", "Permuta", "Decreto di trasferimento",
              "Sentenza o usucapione", "Conferimento o riorganizzazione societaria", "Altro titolo"]), required: true),
        .init("date", "Data del titolo o apertura successione", .date, required: true),
        .init("title", "Autore, titolari, repertorio o estremi del titolo", .prose, required: true),
        .init("registration", "Trascrizione, registrazione o motivo documentato dell’assenza", .prose, required: true),
        .init("succession", "Devoluzione, titolo di accettazione e relativa trascrizione", .prose, required: true, when: .init("kind", "Successione")),
        .init("gift", "Donazione, rapporti successori, opposizioni o regime transitorio rilevante", .prose, required: true, when: .init("kind", "Donazione")),
        .init("notes", "Continuità, quote di provenienza o altri riferimenti", .prose)
    ]

    static let burdenRows: [SaleInput] = [
        .init("asset", "Bene interessato (tutti se omesso)", .property),
        .init("kind", "Tipo di formalità o vincolo", .choice(mortgageTypes + ["Pignoramento", "Sequestro", "Domanda giudiziale",
              "Preliminare trascritto", "Servitù", "Vincolo convenzionale o pubblicistico", "Uso civico", "Altro gravame"]), required: true),
        .init("subject", "Creditore, beneficiario o autorità", required: true),
        .init("reference", "Titolo della formalità ed estremi verificati", .prose, required: true),
        .init("registry", "Servizio di pubblicità immobiliare"),
        .init("registryDate", "Data della formalità", .date),
        .init("generalNumber", "Numero di registro generale"),
        .init("particularNumber", "Numero di registro particolare"),
        .init("rank", "Grado ipotecario", when: .init("kind", "Ipoteca volontaria", "Ipoteca giudiziale", "Ipoteca legale")),
        .init("secured", "Importo iscritto", .amount, when: .init("kind", "Ipoteca volontaria", "Ipoteca giudiziale", "Ipoteca legale")),
        .init("residual", "Capitale residuo o importo estintivo", .amount, when: .init("kind", "Ipoteca volontaria", "Ipoteca giudiziale", "Ipoteca legale")),
        .init("action", "Trattamento nella vendita", .choice(["Permane", "Cancellata o estinta con prova", "Cancellazione contestuale",
              "Cancellazione bancaria successiva", assumeMortgage, "Estinzione mediante deposito", "Altro trattamento documentato", review]), required: true),
        .init("detail", "Estremi dell’atto, assensi, obblighi e tempi operativi", .prose, required: true),
        .init("bank", "Effetti dell’accollo verso la banca e liberazione del debitore", .prose, required: true, when: .init("action", assumeMortgage))
    ]

    static let paymentRows: [SaleInput] = [
        .init("kind", "Modalità", .choice(["Bonifico", "Assegno circolare", "Assegno bancario", "Caparra imputata a prezzo", "Acconto già incassato",
              assumption, escrow, "Compensazione documentata", "Delegazione o pagamento al terzo", "Dilazione", "Altro mezzo documentato"]), required: true),
        .init("amount", "Importo imputato al prezzo", .amount, required: true),
        .init("status", "Quando", .choice(["Già eseguito", "Alla stipula", "Da eseguire dopo"]), required: true),
        .init("executionDate", "Data o scadenza certa", .date),
        .init("identifier", "TRN, CRO, numero assegno o riferimento della disposizione"),
        .init("institution", "Banca, emittente o intermediario"),
        .init("payer", "Ordinante o debitore da scheda", .party),
        .init("payee", "Beneficiario da scheda", .party),
        .init("detail", "Data o scadenza, ordinante, destinatario ed estremi verificabili", .prose, required: true),
        .init("security", "Garanzie, interessi, decadenze o condizioni", .prose, when: .init("status", "Da eseguire dopo"))
    ]

    static let agencyRows: [SaleInput] = [
        .init("name", "Nome, cognome o denominazione del mediatore", required: true),
        .init("identifiers", "Codice fiscale, partita IVA, REA e ufficio", .prose, required: true),
        .init("party", "Parte cui è imputata la provvigione", required: true),
        .init("amount", "Provvigione riferita alla parte", .amount, required: true),
        .init("detail", "Fattura, dati del rappresentante e modalità analitica di pagamento", .prose, required: true)
    ]

    static let attachmentRows: [SaleInput] = [
        .init("label", "Lettera o numero", required: true),
        .init("title", "Descrizione del documento", required: true),
        .init("reference", "Estremi, data o numero di protocollo")
    ]
}
