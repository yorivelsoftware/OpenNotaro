import Foundation

enum MutuoSample {
    static let id = UUID(uuidString: "42447089-c1a7-45bc-8ab3-bf1693b9eb92")!

    static func make() -> ActDocument {
        var attorney = AdditionalSamples.person("Lucia", "Benedetti", .female, birth: "21/03/1975", street: "via Lucrino",
                                                civic: "15", status: "nubile", profession: "funzionaria di banca",
                                                role: .attorney, detail: "procuratrice della banca mutuante")
        attorney.representation = Representation(kind: .attorney, subjectKind: .organization,
            subjectName: "Banca Capitolina Demo S.p.A.", subjectAddress: AdditionalSamples.address("via delle Stampe", "101"),
            subjectTaxCode: "90000000001", vatNumber: "90000000001", registerReference: "Registro delle imprese di Roma, iscrizione dimostrativa DEMO-BC-1",
            authority: "procura speciale ricevuta dal notaio Alberto Vieri in Roma", authorityDate: "19/11/2026",
            authorityReference: "repertorio simulato 15183, allegato A")
        let borrower = AdditionalSamples.person("Marco", "Sanna", .male, birth: "12/07/1987", street: "via dei Salici",
                                               civic: "11", status: "celibe", profession: "fisioterapista",
                                               role: .interveningParty, detail: "mutuatario e primo concedente ipoteca")
        let grantor = AdditionalSamples.person("Anna", "Sanna", .female, birth: "28/05/1957", street: "via dei Faggi",
                                              civic: "65", status: "vedova", profession: "bibliotecaria in pensione",
                                              role: .interveningParty, detail: "madre del mutuatario e terza datrice d’ipoteca")
        let surety = AdditionalSamples.person("Davide", "Sanna", .male, birth: "16/04/1982", street: "via delle Mimose",
                                             civic: "92", status: "celibe", profession: "tecnico informatico",
                                             role: .interveningParty, detail: "fratello del mutuatario e fideiussore a importo limitato")

        let borrowerHome = AdditionalSamples.apartment("Abitazione del mutuatario", address: borrower.address, sheet: "544",
                                                      parcel: "379", unit: "8", subaltern: "26")
        var parentHome = AdditionalSamples.apartment("Abitazione della terza datrice", address: grantor.address, sheet: "946",
                                                    parcel: "1458", unit: "3", subaltern: "11")
        parentHome.floor = "secondo"
        parentHome.consistency = "4,5 vani"
        parentHome.surface = "94 m²"
        parentHome.cadastralIncome = "874,24"
        parentHome.boundaries = "vano scala, cortile e proprietà confinante al subalterno 12"

        let act = AdditionalSamples.opening("MUTUO A TASSO FISSO CON IPOTECA DI TERZO E FIDEIUSSIONE LIMITATA")
        act.article(1, "Poteri, funzione del finanziamento e documenti")
        act.paragraph("La procuratrice interviene esclusivamente in nome della banca. La procura simulata A comprende la stipula del finanziamento, l’accettazione delle garanzie e le disposizioni di erogazione. Il mutuatario destina parte del finanziamento al saldo del prezzo dell’abitazione acquistata nella medesima giornata e parte alle spese di adeguamento. La madre interviene quale proprietaria del secondo immobile. Il fratello interviene per assumere la garanzia personale specificamente descritta.")
        act.paragraph("La banca e il mutuatario danno atto della consegna delle informazioni precontrattuali, del prospetto informativo europeo standardizzato e dell’offerta vincolante utilizzati nella simulazione. La banca dichiara di avere acquisito la documentazione sulla sostenibilità del credito. Le condizioni economiche dettagliate, comprese le voci di costo e il TAEG, sono identificate nella scheda finanziaria richiamata come B. Il piano C indica quote capitale, quote interessi e debito residuo.")
        act.article(2, "Capitale, erogazione, mandato e quietanza")
        act.bind("Denominazione della banca", to: .person(.representedSubject), of: attorney.id)
        act.write(" concede a ")
        let borrowerName = act.bind("Nome del mutuatario", to: .person(.fullName), of: borrower.id)
        act.write(" un mutuo di ")
        let principal = act.link("Capitale mutuato", type: .amount, section: "Credito", value: "210.000,00")
        act.paragraph(". La banca accredita sul conto di erogazione del mutuatario l’intero importo e ne documenta la disponibilità con contabile dimostrativa MUT-01.")
        act.write("Su disposizione espressa del mutuatario, ")
        act.link("Quota destinata al venditore", type: .amount, section: "Erogazione", value: "195.000,00")
        act.write(" sono girati al venditore indicato nel rogito d’acquisto, a saldo del prezzo, con contabile MUT-02. La somma residua di ")
        act.link("Quota a disposizione del mutuatario", type: .amount, section: "Erogazione", value: "15.000,00")
        act.paragraph(" rimane sul medesimo conto per gli adeguamenti. Il mutuatario dichiara di avere ricevuto la provvista e ne rilascia quietanza. La documentazione dell’incasso del prezzo compete alle parti della compravendita.")
        act.article(3, "Interessi, ammortamento e scadenze")
        act.write("Sul debito residuo maturano interessi corrispettivi al tasso annuo nominale fisso di ")
        act.link("Tasso annuo nominale", type: .text, section: "Ammortamento", value: "3,60%")
        act.write(". Il mutuatario restituisce il capitale e gli interessi in ")
        act.link("Numero delle rate", type: .text, section: "Ammortamento", value: "240 rate mensili")
        act.write(", con piano alla francese. La rata indicativa di soli capitale e interessi è di ")
        act.link("Rata mensile capitale e interessi", type: .amount, section: "Ammortamento", value: "1.228,73")
        act.paragraph(", salvo il conguaglio di arrotondamento nell’ultima rata. Il calcolo mensile usa un tasso periodale dello 0,30 per cento.")
        act.write("La prima scadenza nominale è il ")
        act.link("Scadenza della prima rata", type: .date, section: "Ammortamento", value: "10/01/2027")
        act.write(", l’ultima il ")
        act.link("Scadenza dell’ultima rata", type: .date, section: "Ammortamento", value: "10/12/2046")
        act.paragraph(". Il pagamento avviene mediante addebito sul conto comunicato alla banca. Se il giorno nominale è festivo, l’addebito è eseguito il primo giorno operativo successivo senza mora per il solo differimento. Le parti individuano nel piano C il calcolo della rata e l’arrotondamento conclusivo.")
        act.paragraph("Per le somme scadute e non pagate si applica, nei limiti inderogabili, una mora del 5,60 per cento annuo, computata per i giorni di ritardo sull’importo scaduto secondo le pattuizioni applicabili. La banca comunica gli insoluti e la loro composizione. L’eventuale risoluzione e l’esigibilità anticipata seguono la disciplina e i presupposti applicabili al finanziamento e al consumatore.")
        act.article(4, "Identificazione dei cespiti e provenienze")
        AdditionalSamples.propertyList(in: act)
        act.paragraph("Il titolo di acquisto del mutuatario è il rogito dimostrativo rep. DEMO-ACQ-33 precedente al presente contratto. L’immobile della terza datrice proviene da acquisto personale anteriore al matrimonio, con atto del 17 febbraio 1984, rep. 11841, trascritto a Roma 1 ai nn. 7221/4594. Le risultanze simulate della relazione notarile D consentono l’iscrizione nel grado previsto. L’iscrizione sull’abitazione del mutuatario è presentata dopo la trascrizione del suo acquisto.")
        act.article(5, "Iscrizioni e limiti delle due ipoteche")
        act.link(borrowerName)
        act.write(" concede ipoteca volontaria di primo grado sulla piena proprietà di «")
        act.bind("Cespite del mutuatario", to: .property(.name), of: borrowerHome.id)
        act.write("» fino alla somma d’iscrizione di ")
        act.link("Somma iscritta sul bene del mutuatario", type: .amount, section: "Ipoteche", value: "300.000,00")
        act.paragraph(".")
        act.bind("Nome della terza datrice", to: .person(.fullName), of: grantor.id)
        act.write(" concede in favore della stessa banca ipoteca volontaria di primo grado sulla piena proprietà di «")
        act.bind("Cespite della terza datrice", to: .property(.name), of: parentHome.id)
        act.write("» fino alla distinta somma d’iscrizione di ")
        act.link("Somma iscritta sul bene della terza datrice", type: .amount, section: "Ipoteche", value: "120.000,00")
        act.paragraph(". La garanzia della terza datrice incide esclusivamente sul cespite individuato e opera entro tale limite. La terza datrice conserva la proprietà e il godimento del bene e prende atto delle conseguenze dell’espropriazione in caso di inadempimento, fermi i diritti e le facoltà che le spettano per legge.")
        act.write("Entrambe le iscrizioni assistono l’unico finanziamento di ")
        act.link(principal)
        act.paragraph(". Le somme d’iscrizione coprono il credito effettivamente dovuto per capitale, interessi e accessori nei rispettivi limiti di legge e di titolo. Quanto effettivamente riscosso a valere su una garanzia riduce il medesimo debito. Le note identificano separatamente titolari, cespiti e importi. I concedenti si impegnano a comunicare eventi che incidano sulla consistenza dei beni o sulla garanzia.")
        act.article(6, "Garanzia personale circoscritta")
        act.bind("Nome del fideiussore", to: .person(.fullName), of: surety.id)
        act.write(" garantisce personalmente alla banca le obbligazioni di restituzione maturate in dipendenza di questo mutuo fino all’importo complessivo di ")
        act.link("Massimale della fideiussione", type: .amount, section: "Fideiussione", value: "45.000,00")
        act.paragraph(", comprensivo di capitale, interessi e spese. La banca accetta. Della garanzia restano esclusi altri rapporti con la banca e aumenti o proroghe convenzionali successivi privi di consenso espresso del garante. La richiesta, formulata per iscritto, deve indicare credito, insoluti e somme già recuperate. Restano ferme eccezioni, regresso, surrogazione e termini secondo la legge.")
        act.article(7, "Estinzione, pubblicità e chiusura")
        act.paragraph("Restano esercitabili il rimborso anticipato e la portabilità alle condizioni previste dalla disciplina applicabile. Estinto il debito, la banca rilascia attestazione e cura, nei casi di legge, la comunicazione per la cancellazione delle ipoteche. Per cancellazioni parziali o liberazioni anticipate è necessario il titolo idoneo. In prossimità della scadenza ventennale le iscrizioni sono rinnovabili nei termini di legge per il credito ancora garantito.")
        act.paragraph("Le procure, le contabili, il prospetto e il piano citati sono riferimenti documentali simulati. Dell’atto ho dato lettura ai comparenti, che lo approvano. Le sottoscrizioni sono rappresentate nel facsimile.")
        let records = NotarialRecords(details: AdditionalSamples.details("10/12/2026", repertoire: "DEMO-MUT-34"),
                                      participants: [attorney, borrower, grantor, surety], properties: [borrowerHome, parentHome])
        return AdditionalSamples.finish(act, id: id, title: "Mutuo ipotecario con terzo datore e fideiussione", records: records)
    }
}
