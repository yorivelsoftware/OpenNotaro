import Foundation

enum DivisioneSample {
    static let id = UUID(uuidString: "42447089-c1a7-45bc-8ab3-bf1693b9eb91")!

    static func make() -> ActDocument {
        let home = AdditionalSamples.apartment("Abitazione di via degli Oleandri", address: AdditionalSamples.address("via degli Oleandri", "36"),
                                              sheet: "841", parcel: "502", unit: "9", subaltern: "27")
        var flat = AdditionalSamples.apartment("Abitazione di via dei Lentischi", address: AdditionalSamples.address("via dei Lentischi", "81"),
                                             sheet: "912", parcel: "668", unit: "5", subaltern: "12")
        flat.floor = "primo"
        flat.consistency = "4 vani"
        flat.surface = "72 m²"
        flat.cadastralIncome = "682,36"
        var garage = AdditionalSamples.apartment("Autorimessa di via dei Lentischi", address: flat.location,
                                               sheet: flat.sheet, parcel: flat.parcel, unit: "B3", subaltern: "39")
        garage.floor = "interrato"
        garage.category = "C/6"
        garage.grade = "4"
        garage.consistency = "22 m²"
        garage.surface = "24 m²"
        garage.cadastralIncome = "147,11"
        garage.boundaries = "box B2, corsia di manovra e terrapieno"
        let orchard = AdditionalSamples.land("Terreno agricolo con uliveto", address: AdditionalSamples.address("via di Monte Pelato", "145"),
                                            sheet: "1082", parcel: "114", surface: "7.800 m²", category: "uliveto",
                                            boundaries: "via di Monte Pelato e particelle 113, 118 e 119")
        var first = AdditionalSamples.person("Sofia", "Moretti", .female, birth: "16/02/1978", street: "via degli Oleandri",
                                             civic: "36", status: "coniugata", profession: "ingegnera", role: .interveningParty,
                                             detail: "coerede, assegnataria del lotto A")
        first.maritalRegime = "comunione legale dei beni"
        let second = AdditionalSamples.person("Lorenzo", "Moretti", .male, birth: "06/06/1981", street: "via dei Lentischi",
                                              civic: "81", status: "celibe", profession: "fotografo", role: .interveningParty,
                                              detail: "coerede, assegnatario del lotto B")
        let third = AdditionalSamples.person("Chiara", "Moretti", .female, birth: "10/10/1984", street: "via delle Ginestre",
                                             civic: "93", status: "nubile", profession: "agronoma", role: .interveningParty,
                                             detail: "coerede, assegnataria del lotto C")

        let act = AdditionalSamples.opening("DIVISIONE EREDITARIA CON CONGUAGLIO E IPOTECA LEGALE")
        act.article(1, "Apertura della successione e provenienza")
        act.write("I comparenti sono gli unici figli di ")
        act.link("De cuius", type: .text, section: "Successione", value: "Aldo Moretti, vedovo")
        act.write(", la cui successione si è aperta in Roma il ")
        act.link("Data della morte", type: .date, section: "Successione", value: "12/01/2025")
        act.paragraph(". Dichiarano che la successione è regolata dalla legge e che ciascuno vi è chiamato per un terzo. L’accettazione espressa risulta dall’atto del 28 marzo 2025, repertorio DEMO-452, trascritto a Roma 1 ai nn. 28918/19711. La dichiarazione di successione è richiamata ai fini fiscali con riferimento dimostrativo DS-2025-761. La titolarità del defunto risulta dai titoli analitici indicati nel prospetto A.")
        act.paragraph("I condividenti dichiarano che i rapporti bancari e i debiti comuni sono già stati definiti separatamente. La comunione da sciogliere con questo atto comprende i quattro cespiti descritti di seguito. Le risultanze ipotecarie simulate attestano continuità dei titoli e assenza di iscrizioni e pignoramenti. Resta il passaggio a favore della particella 118, indicato nell’articolo 6.")
        act.article(2, "Consistenza della massa")
        AdditionalSamples.propertyList(in: act)
        act.write("La relazione di stima B, approvata dagli interessati, attribuisce all’intera massa il valore di ")
        let total = act.link("Valore della massa", type: .amount, section: "Stima e riparto", value: "600.000,00")
        act.write(". Alla quota di ciascun coerede corrisponde il valore di ")
        let share = act.link("Valore della quota di diritto", type: .amount, section: "Stima e riparto", value: "200.000,00")
        act.paragraph(". I valori sono adottati per la composizione dei lotti e la determinazione dei conguagli. Il trattamento tributario è determinato separatamente secondo la disciplina delle divisioni.")
        act.article(3, "Formazione e assegnazione dei lotti")
        act.write("Lotto A. A ")
        let firstName = act.bind("Nome assegnataria lotto A", to: .person(.fullName), of: first.id)
        act.write(" è attribuita la piena proprietà di «")
        act.bind("Denominazione del bene del lotto A", to: .property(.name), of: home.id)
        act.write("», del valore di ")
        act.link("Valore lotto A", type: .amount, section: "Stima e riparto", value: "320.000,00")
        act.paragraph(". L’assegnazione riguarda il bene di provenienza ereditaria. Il conguaglio a carico dell’assegnataria è regolato dal successivo articolo.")
        act.write("Lotto B. A ")
        let secondName = act.bind("Nome assegnatario lotto B", to: .person(.fullName), of: second.id)
        act.write(" sono attribuite la piena proprietà di «")
        act.bind("Denominazione dell’abitazione del lotto B", to: .property(.name), of: flat.id)
        act.write("», per ")
        act.link("Valore abitazione B", type: .amount, section: "Stima e riparto", value: "135.000,00")
        act.write(", e la piena proprietà di «")
        act.bind("Denominazione dell’autorimessa del lotto B", to: .property(.name), of: garage.id)
        act.write("», per ")
        act.link("Valore autorimessa B", type: .amount, section: "Stima e riparto", value: "50.000,00")
        act.write(". Il lotto vale complessivamente ")
        act.link("Valore lotto B", type: .amount, section: "Stima e riparto", value: "185.000,00")
        act.paragraph(". L’autorimessa conserva la destinazione pertinenziale all’abitazione.")
        act.write("Lotto C. A ")
        let thirdName = act.bind("Nome assegnataria lotto C", to: .person(.fullName), of: third.id)
        act.write(" è attribuita la piena proprietà di «")
        act.bind("Denominazione del bene del lotto C", to: .property(.name), of: orchard.id)
        act.write("», del valore di ")
        act.link("Valore lotto C", type: .amount, section: "Stima e riparto", value: "95.000,00")
        act.paragraph(". I coeredi accettano il riparto, con gli accessori, le quote comuni e le servitù specificate.")
        act.article(4, "Conguagli e quietanze")
        act.link(firstName)
        act.write(" è debitrice dei conguagli per complessivi ")
        act.link("Conguaglio totale del lotto A", type: .amount, section: "Conguagli", value: "120.000,00")
        act.write(". A ")
        act.link(secondName)
        act.write(" versa oggi ")
        let paidB = act.link("Conguaglio del lotto B", type: .amount, section: "Conguagli", value: "15.000,00")
        act.paragraph(" mediante bonifico dimostrativo DIV-CG-01. Il percettore dichiara l’accredito e rilascia quietanza integrale.")
        act.write("A ")
        act.link(thirdName)
        act.write(" spettano ")
        act.link("Conguaglio del lotto C", type: .amount, section: "Conguagli", value: "105.000,00")
        act.write(", di cui ")
        act.link("Acconto al lotto C", type: .amount, section: "Conguagli", value: "35.000,00")
        act.write(" già accreditati con bonifico dimostrativo DIV-CG-02. La creditrice quietanza questo acconto. Il residuo di ")
        let deferred = act.link("Conguaglio differito", type: .amount, section: "Conguagli", value: "70.000,00")
        act.write(" sarà corrisposto in due rate di ")
        act.link("Importo di ciascuna rata", type: .amount, section: "Conguagli", value: "35.000,00")
        act.write(" ciascuna entro il ")
        act.link("Prima scadenza", type: .date, section: "Conguagli", value: "04/06/2027")
        act.write(" e il ")
        act.link("Seconda scadenza", type: .date, section: "Conguagli", value: "04/12/2027")
        act.paragraph(". La dilazione è infruttifera sino alle scadenze. Restano dovuti gli interessi e gli altri rimedi applicabili in caso di inadempimento, con facoltà di pagamento anticipato. La quietanza finale sarà rilasciata all’effettivo accredito.")
        act.article(5, "Garanzia ipotecaria e pubblicità")
        act.link(secondName)
        act.write(", integralmente soddisfatto per ")
        act.link(paidB)
        act.write(", rinuncia all’ipoteca legale relativa al proprio conguaglio. A favore di ")
        act.link(thirdName)
        act.write(" si richiede l’iscrizione dell’ipoteca legale ai sensi dell’articolo 2817, numero 2, del codice civile sul solo immobile del lotto A, per il residuo capitale di ")
        act.link(deferred)
        act.paragraph(" e per gli accessori nei limiti di legge. Alla soddisfazione integrale il debitore potrà ottenere il consenso alla cancellazione in forma idonea, con spese a suo carico. Le parti richiedono la trascrizione dell’atto di divisione e le volture corrispondenti.")
        act.article(6, "Consegna dei lotti, pesi e verifiche tecniche")
        act.paragraph("Da oggi ciascuna parte consegue la disponibilità esclusiva del proprio lotto. I condividenti si scambiano chiavi, letture dei contatori e documenti condominiali. Godimento, spese ordinarie e frutti maturati da oggi seguono i rispettivi lotti. I rapporti interni anteriori si intendono regolati nel prospetto B, ferme le responsabilità verso i creditori.")
        act.paragraph("Sul lato nord del terreno del lotto C permane il passaggio pedonale e carrabile in favore della particella 118, costituito con atto del 22 aprile 1998, la cui fascia è indicata nella tavola C. Per gli edifici i condividenti indicano, nel caso, i titoli riportati nel prospetto tecnico D e dichiarano conformi allo stato di fatto dati e planimetrie catastali. Per il terreno è richiamato il certificato di destinazione urbanistica E, rilasciato dal Comune di Roma con protocollo dimostrativo 88126 del 15 ottobre 2026. Gli interessati dichiarano che da quella data non sono intervenute modificazioni degli strumenti urbanistici.")
        act.article(7, "Garanzie reciproche e spese")
        act.write("Il riparto assume una massa di ")
        act.link(total)
        act.write(" e quote di ")
        act.link(share)
        act.paragraph(". I condividenti si prestano le garanzie di legge con riferimento a molestie ed evizioni derivanti da causa anteriore alla divisione. Le spese comuni della divisione sono ripartite per un terzo ciascuno. Le spese della dilazione, dell’iscrizione e della successiva cancellazione della garanzia legale sono a carico dell’assegnataria del lotto A.")
        act.article(8, "Documenti richiamati, lettura e chiusura")
        act.paragraph("Il caso richiama i documenti simulati A, titoli di provenienza, B, stime e riparto, C, estratto del terreno, D, planimetrie e relazione tecnica, ed E, certificato di destinazione urbanistica. Dell’atto ho dato lettura ai comparenti, che lo approvano. Le sottoscrizioni sono rappresentate nel facsimile.")

        let records = NotarialRecords(details: AdditionalSamples.details("04/12/2026", repertoire: "DEMO-DIV-32"),
                                      participants: [first, second, third], properties: [home, flat, garage, orchard])
        return AdditionalSamples.finish(act, id: id, title: "Divisione ereditaria con conguaglio", records: records)
    }
}
