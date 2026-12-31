import Foundation

enum PattoFamigliaSample {
    static let id = UUID(uuidString: "42447089-c1a7-45bc-8ab3-bf1693b9eb94")!

    static func make() -> ActDocument {
        var founder = AdditionalSamples.person("Giulio", "Rinaldi", .male, birth: "11/01/1958", street: "via della Ceramica",
                                              civic: "20", status: "coniugato", profession: "imprenditore", role: .transferor,
                                              detail: "disponente e socio di controllo")
        founder.maritalRegime = "separazione dei beni"
        var spouse = AdditionalSamples.person("Mirella", "Neri", .female, birth: "28/12/1960", street: "via della Ceramica",
                                             civic: "20", status: "coniugata", profession: "insegnante", role: .spouse,
                                             detail: "coniuge del disponente e destinataria della liquidazione")
        spouse.maritalRegime = founder.maritalRegime
        let daughter = AdditionalSamples.person("Paola", "Rinaldi", .female, birth: "25/10/1984", street: "via dei Granai",
                                               civic: "66", status: "nubile", profession: "dirigente", role: .transferee,
                                               detail: "figlia assegnataria della partecipazione")
        let olderSon = AdditionalSamples.person("Stefano", "Rinaldi", .male, birth: "05/09/1987", street: "via del Fontanile",
                                               civic: "3", status: "celibe", profession: "medico", role: .interveningParty,
                                               detail: "figlio non assegnatario")
        let youngerSon = AdditionalSamples.person("Enrico", "Rinaldi", .male, birth: "16/11/1991", street: "via delle Fornaci",
                                                 civic: "38", status: "celibe", profession: "grafico", role: .interveningParty,
                                                 detail: "figlio non assegnatario, con rinuncia parziale alla liquidazione")
        var property = AdditionalSamples.apartment("Abitazione attribuita al coniuge in liquidazione", address: AdditionalSamples.address("via delle Fornaci", "48"),
                                                  sheet: "638", parcel: "215", unit: "4", subaltern: "19")
        property.floor = "secondo"
        property.consistency = "4 vani"
        property.surface = "83 m²"
        property.cadastralIncome = "651,24"
        property.boundaries = "pianerottolo, affaccio su corte interna e subalterno 20"

        let act = AdditionalSamples.opening("PATTO DI FAMIGLIA CON TRASFERIMENTO DI QUOTA DI CONTROLLO DI S.R.L.")
        act.paragraph("I due testimoni indicati in comparizione dichiarano di avere i requisiti di legge e assistono alla ricezione, alla lettura e alle sottoscrizioni.")
        act.article(1, "Titolarità della quota e compagine familiare")
        let founderName = act.bind("Nome del disponente", to: .person(.fullName), of: founder.id)
        act.write(" è titolare in via esclusiva di una partecipazione in «")
        let company = act.link("Denominazione della società", type: .text, section: "Società",
                               value: "Fornaci Capitolina Demo S.r.l.")
        act.write("», con sede in ")
        act.link("Sede e iscrizione della società", type: .text, section: "Società",
                 value: "Roma, via della Ceramica n. 112, iscritta al Registro delle imprese di Roma con riferimento simulato DEMO-FC-250")
        act.write(". Il capitale, interamente liberato, è di ")
        act.link("Capitale sociale", type: .amount, section: "Società", value: "250.000,00")
        act.write(". La quota del disponente ha valore nominale di ")
        let nominal = act.link("Valore nominale della quota trasferita", type: .amount, section: "Società", value: "175.000,00")
        act.write(", pari al ")
        let percent = act.link("Percentuale della partecipazione", type: .text, section: "Società", value: "70%")
        act.paragraph(" del capitale e dei voti nell’assemblea ordinaria. Il restante capitale è intestato ad altri soci estranei al trasferimento.")
        act.paragraph("Il disponente dichiara che, ove oggi si aprisse la sua successione, sarebbero legittimari il coniuge e i tre figli tutti qui intervenuti. Il matrimonio è regolato dalla separazione dei beni. I figli sono maggiorenni e capaci. I partecipanti confermano, sulla base degli atti di stato civile richiamati sotto A, di avere preso in esame la composizione familiare e le posizioni rilevanti ai fini dell’articolo 768-quater del codice civile.")
        act.article(2, "Statuto, stima e trasferimento")
        act.paragraph("Dallo statuto e dalle risultanze del Registro delle imprese richiamati sotto B, nel caso simulato, la quota risulta libera da pegni, sequestri, usufrutti e vincoli di trasferimento, con facoltà di cessione al discendente senza gradimento o prelazione. La relazione di stima C esamina bilancio, posizione finanziaria, continuità aziendale e valore del blocco di controllo. Le parti approvano la stima ai fini di questo patto.")
        act.write("Il valore economico convenzionale della partecipazione trasferita è ")
        let appraised = act.link("Valore economico della quota di controllo", type: .amount, section: "Stima e legittima",
                                 value: "1.800.000,00")
        act.paragraph(". La stima riguarda la partecipazione oggetto del patto e tiene conto del controllo che essa attribuisce.")
        act.link(founderName)
        act.write(" trasferisce a ")
        let daughterName = act.bind("Nome della figlia assegnataria", to: .person(.fullName), of: daughter.id)
        act.write(", che accetta ai sensi degli articoli 768-bis e seguenti del codice civile, l’intera sua partecipazione in «")
        act.link(company)
        act.write("», del valore nominale di ")
        act.link(nominal)
        act.write(" pari al ")
        act.link(percent)
        act.paragraph(". Il trasferimento comprende i diritti patrimoniali e di voto della quota. Il disponente lascia all’assegnataria la piena titolarità. L’eventuale incarico di amministratore sarà deciso nelle forme societarie competenti. Il trasferimento ha effetto verso la società dal deposito previsto dall’articolo 2470 del codice civile.")
        act.article(3, "Determinazione delle liquidazioni")
        act.write("Assunto il valore di ")
        act.link(appraised)
        act.write(" e applicate le quote di riserva dell’articolo 542 del codice civile sulla base della composizione familiare descritta, le parti determinano il valore dovuto al coniuge, per un quarto, in ")
        let spouseEntitlement = act.link("Liquidazione lorda del coniuge", type: .amount, section: "Stima e legittima", value: "450.000,00")
        act.write(", e a ciascuno dei due figli non assegnatari, per un sesto, in ")
        let sonEntitlement = act.link("Liquidazione lorda per ciascun figlio non assegnatario", type: .amount,
                                      section: "Stima e legittima", value: "300.000,00")
        act.write(". Il totale lordo è ")
        act.link("Liquidazioni lorde complessive", type: .amount, section: "Stima e legittima", value: "1.050.000,00")
        act.paragraph(". L’obbligo di liquidazione è assunto dall’assegnataria nei confronti di ciascuno dei beneficiari, secondo le pattuizioni che seguono.")
        act.article(4, "Liquidazione al coniuge con attribuzione immobiliare")
        act.bind("Nome del coniuge", to: .person(.fullName), of: spouse.id)
        act.write(" accetta di conseguire quanto dovuto, pari a ")
        act.link(spouseEntitlement)
        act.write(", in parte in natura e in parte in denaro. ")
        act.link(daughterName)
        act.write(" le trasferisce la piena proprietà dell’immobile di seguito individuato, concordemente valutato in ")
        act.link("Valore dell’immobile attribuito al coniuge", type: .amount, section: "Liquidazione del coniuge", value: "210.000,00")
        act.paragraph(". Il coniuge accetta l’attribuzione e consente l’imputazione dell’importo alla liquidazione.")
        AdditionalSamples.propertyList(in: act)
        act.paragraph("L’immobile proviene all’assegnataria in forza dell’acquisto del 13 settembre 2014, repertorio 17240, trascritto a Roma 1 ai nn. 66490/44991. La cedente dichiara che il bene è libero e dà atto della consegna. L’ispezione documentale simulata D conferma la continuità dei titoli e l’assenza di formalità ostative. La cedente indica la concessione edilizia comunale n. 131/1981 e la variante n. 276/1983. Dichiara conformi allo stato di fatto i dati catastali e la planimetria richiamata nel prospetto E. La ricevente dichiara di avere ricevuto la documentazione energetica. Sono trasferiti gli accessori, le quote comuni e gli inerenti diritti.")
        act.write("La differenza è regolata con ")
        act.link("Bonifico immediato al coniuge", type: .amount, section: "Liquidazione del coniuge", value: "90.000,00")
        act.write(" già accreditati con contabile simulata PF-01, e ")
        act.link("Residuo differito del coniuge", type: .amount, section: "Liquidazione del coniuge", value: "150.000,00")
        act.write(" in due rate di ")
        act.link("Rata unitaria del coniuge", type: .amount, section: "Liquidazione del coniuge", value: "75.000,00")
        act.write(", con scadenza il ")
        let firstDate = act.link("Scadenza al primo anniversario", type: .date, section: "Scadenze", value: "09/12/2027")
        act.write(" e il ")
        let secondDate = act.link("Scadenza al secondo anniversario", type: .date, section: "Scadenze", value: "09/12/2028")
        act.paragraph(". La ricevente quietanza la somma accreditata e riconosce l’avvenuta liquidazione in natura per il valore convenuto, con riserva del credito residuo.")
        act.article(5, "Liquidazioni ai figli non assegnatari e rinuncia parziale")
        act.bind("Nome del primo figlio non assegnatario", to: .person(.fullName), of: olderSon.id)
        act.write(" accetta la liquidazione di ")
        act.link(sonEntitlement)
        act.write(", di cui ")
        act.link("Bonifico immediato al primo figlio", type: .amount, section: "Liquidazione dei figli", value: "120.000,00")
        act.write(" già accreditati con contabile simulata PF-02 e quietanzati. I rimanenti ")
        act.link("Residuo differito del primo figlio", type: .amount, section: "Liquidazione dei figli", value: "180.000,00")
        act.write(" sono da versare in tre rate di ")
        act.link("Rata unitaria del primo figlio", type: .amount, section: "Liquidazione dei figli", value: "60.000,00")
        act.write(" il ")
        act.link(firstDate)
        act.write(", il ")
        act.link(secondDate)
        act.write(" e il ")
        act.link("Scadenza al terzo anniversario", type: .date, section: "Scadenze", value: "09/12/2029")
        act.paragraph(".")
        act.bind("Nome del secondo figlio non assegnatario", to: .person(.fullName), of: youngerSon.id)
        act.write(", informato del valore spettantegli pari a ")
        act.link(sonEntitlement)
        act.write(", rinuncia espressamente, per la sola liquidazione del presente patto, alla parte di ")
        act.link("Rinuncia parziale del secondo figlio", type: .amount, section: "Liquidazione dei figli", value: "60.000,00")
        act.write(". Il suo credito è così determinato in ")
        act.link("Liquidazione netta del secondo figlio", type: .amount, section: "Liquidazione dei figli", value: "240.000,00")
        act.write(", di cui ")
        act.link("Bonifico immediato al secondo figlio", type: .amount, section: "Liquidazione dei figli", value: "160.000,00")
        act.write(" già accreditati con contabile simulata PF-03. Quietanza il versamento e conserva il diritto di ricevere ")
        act.link("Saldo del secondo figlio", type: .amount, section: "Liquidazione dei figli", value: "80.000,00")
        act.write(" entro il ")
        act.link(firstDate)
        act.paragraph(". La rinuncia è limitata alla liquidazione sopra indicata. Rimangono impregiudicati i diritti concernenti il futuro patrimonio ereditario secondo la disciplina applicabile.")
        act.article(6, "Dilazioni, garanzie e inadempimento")
        act.write("Il valore netto complessivo delle liquidazioni, inclusa l’attribuzione immobiliare, è ")
        act.link("Liquidazioni nette complessive", type: .amount, section: "Garanzie", value: "990.000,00")
        act.write(". Rimane da corrispondere in via differita ")
        let balance = act.link("Residuo totale oggetto di garanzia", type: .amount, section: "Garanzie", value: "410.000,00")
        act.paragraph(". Le rate, infruttifere fino alle singole scadenze, sono accreditate sui recapiti bancari comunicati per iscritto. Restano fermi gli interessi e i rimedi di legge per il ritardo. Il mutamento delle coordinate è comunicato con un mezzo che consenta di verificare la ricezione.")
        act.write("A copertura delle rate, l’assegnataria consegna la garanzia bancaria simulata ")
        act.link("Riferimento della garanzia bancaria", type: .text, section: "Garanzie", value: "DEMO-BG-615 del 9 dicembre 2026")
        act.write(" di complessivi ")
        act.link(balance)
        act.paragraph(", con massimali distinti corrispondenti ai residui di ciascun creditore e scadenza al 9 giugno 2030. Ciascun beneficiario può chiedere al garante il pagamento del proprio insoluto nei limiti del massimale, secondo i requisiti documentali della garanzia. Le somme pagate riducono il debito e il relativo massimale. Le scadenze o condizioni che aggravino o estendano la garanzia richiedono il consenso del garante. La garanzia è richiamata sotto F e i creditori ne approvano il testo nella simulazione.")
        act.article(7, "Effetti successori, circolazione e rimedi")
        act.paragraph("Le attribuzioni ai partecipanti non assegnatari sono imputate alle rispettive quote di legittima secondo l’articolo 768-quater. Quanto ricevuto dai contraenti in esecuzione del patto è sottratto a collazione e riduzione nei limiti previsti dalla medesima norma. I legittimari che non abbiano partecipato conservano, all’apertura della successione, le pretese previste dall’articolo 768-sexies, comprensive degli interessi legali. Restano ferme le tutele per vizi del consenso e il relativo termine previsto dall’articolo 768-quinquies.")
        act.paragraph("I contraenti non stipulano una facoltà convenzionale di recesso. Le modificazioni o lo scioglimento consensuale richiedono il nuovo accordo nei modi dell’articolo 768-septies. Le controversie derivanti dal patto sono preventivamente devolute al procedimento di mediazione secondo l’articolo 768-octies e la disciplina applicabile.")
        act.article(8, "Adempimenti, dichiarazioni finali e chiusura")
        act.paragraph("Si richiedono il deposito al Registro delle imprese, la trascrizione immobiliare e le volture. Ai fini tributari si verificano separatamente le attribuzioni e, ove rilevanti, il controllo e il periodo di detenzione. Gli allegati A–F e le contabili sono simulati. Letto ai comparenti in presenza dei testimoni, tutti approvano. Le sottoscrizioni sono simulate.")
        let records = NotarialRecords(details: AdditionalSamples.details("09/12/2026", repertoire: "DEMO-PAT-36"),
                                      participants: [founder, spouse, daughter, olderSon, youngerSon] + AdditionalSamples.witnesses(),
                                      properties: [property])
        return AdditionalSamples.finish(act, id: id, title: "Patto di famiglia con trasferimento di quota di controllo", records: records)
    }
}
