import AppKit

enum MortisCausaSample {
    static let deedID = UUID(uuidString: "42447089-c1a7-45bc-8ab3-bf1693b9eb86")!
    static let notesID = UUID(uuidString: "42447089-c1a7-45bc-8ab3-bf1693b9eb87")!

    static func deed() -> ActDocument {
        let act = FacsimileText()
        act.heading("FACSIMILE DIDATTICO", centered: true)
        act.heading("REPUBBLICA ITALIANA", centered: true)
        act.heading("TESTAMENTO PUBBLICO", centered: true)
        act.write("\n")
        act.link("Repertorio e raccolta", type: .deedReference, section: "Ricevimento")
        act.write("\n\n")
        act.write("Il giorno ")
        act.link("Data in lettere", type: .deedDate, section: "Ricevimento")
        act.write(", in ")
        act.link("Studio notarile", type: .officeAddress, section: "Ricevimento")
        act.write(", avanti a me notaio dott. ")
        act.link("Nome del notaio", type: .notaryName, section: "Ricevimento")
        act.paragraph(", notaio in Roma iscritto al Distretto Notarile di Roma, Velletri e Civitavecchia, alla presenza dei testimoni sotto indicati, è comparso il testatore.")
        act.write("\n")
        act.link("Testatore e testimoni", type: .appearances, section: "Comparenti")
        act.write("\n\n")
        act.paragraph("Io notaio sono certo dell’identità personale del testatore. I testimoni dichiarano di avere i requisiti di legge e rimangono presenti durante la dichiarazione delle volontà, la loro riduzione in iscritto, la lettura e le sottoscrizioni.")
        act.paragraph("Ho esaminato, nel caso simulato, il decreto di nomina dell’amministratore di sostegno. La misura riguarda l’assistenza resa necessaria dalla disabilità visiva e il decreto non limita la capacità di testare. L’amministratore ha accompagnato il testatore allo studio ed è rimasto fuori dalla sala per tutto il ricevimento. Nessun familiare, beneficiario o altro soggetto interviene alla dichiarazione.")
        act.paragraph("Dopo colloquio diretto e riservato ho accertato che il testatore comprende il significato delle disposizioni e manifesta le proprie volontà liberamente e consapevolmente. Alla presenza dei due testimoni egli mi dichiara personalmente le volontà che seguono, da me ridotte in iscritto.")

        act.article(1, "Revoca, famiglia e istituzione di erede")
        act.paragraph("Revoco le precedenti disposizioni testamentarie. Sono divorziato. I miei figli sono Primo Dalmari, Secondo Dalmari, tuttora minorenne, e Terzo Dalmari, che vive e lavora a Milano. Primino Dalmari è il solo figlio di Primo.")
        act.paragraph("Istituisco mio figlio Terzo erede del residuo di tutti i miei beni, diritti e rapporti trasmissibili, con i debiti e gli obblighi inerenti alla qualità di erede. I legati e le integrazioni qui disposti precedono l’attribuzione del residuo, nel rispetto delle quote inderogabili da determinare all’apertura della mia successione.")
        act.article(2, "Attribuzioni a Primo e integrazione della riserva")
        act.paragraph("Voglio attribuire a Primo quanto necessario per la sua riserva e quanto segue per assicurargli abitazione, alimenti e liberazione dal debito verso di me. Questi legati si imputano alla riserva di Primo nei limiti in cui debbano esservi imputati secondo legge. L’eventuale eccedenza necessaria a conservare tali attribuzioni grava sulla disponibile, se capiente.")
        act.paragraph("Lego inoltre a Primo, a carico dell’erede del residuo, l’eventuale differenza positiva tra la riserva a lui spettante per legge e il valore delle attribuzioni imputabili alla sua quota. Il calcolo si eseguirà all’apertura della successione tenendo conto dei debiti ereditari, delle liberalità rilevanti e del valore delle attribuzioni. Il conguaglio è dovuto in denaro e resta libero da vincoli, senza esclusione dei rimedi di legge.")
        act.article(3, "Diritto di abitazione e legato alimentare")
        act.paragraph("Lego a Primo, vita natural durante, il diritto reale di abitazione sull’appartamento da lui occupato in Roma, Piazza Re di Roma n. 7, piano primo, interno 2, subalterno dimostrativo 22. Il diritto comprende l’uso delle parti comuni necessario all’abitazione. È esercitato nei limiti dei bisogni suoi e della sua famiglia, secondo la legge, ed è personale. La proprietà dell’appartamento compete a Primino gravata da tale diritto.")
        act.paragraph("Lego a Primo gli alimenti per tutta la sua vita. Ne pongo il peso a carico di Primino quale legatario della palazzina. La prestazione comprende quanto occorre ai bisogni alimentari nel senso di legge, comprese le necessità essenziali di cura e assistenza, tenendo conto dell’abitazione già assicurata. Si commisura allo stato di bisogno di Primo e alle condizioni economiche dell’onerato secondo la disciplina degli alimenti.")
        act.paragraph("La prestazione è da rendere di regola in rate mensili anticipate o, per servizi e spese specifici, mediante fornitura o pagamento diretto concordato che soddisfi effettivamente il bisogno. La misura si adegua al mutamento delle circostanze. In mancanza di accordo resta ferma la determinazione da parte dell’autorità competente. Intendo un legato di alimenti e non una rendita periodica svincolata dal bisogno.")
        act.article(4, "Liberazione di Primo dal debito")
        act.write("Nel luglio 2024 ho prestato a Primo i fondi con cui ha pagato alla Banca Alfa S.p.A. ")
        act.link("Capitale del prestito a Primo", type: .amount, section: "Attribuzioni a Primo", value: "300.000,00")
        act.paragraph(". Non mi ha rimborsato. Lego a Primo la liberazione dal debito di restituzione derivante da questo prestito, limitatamente al credito che mi spetterà all’apertura della successione, compresi gli eventuali accessori a me dovuti per lo stesso titolo.")
        act.paragraph("Per la parte del credito che sarà estinta per effetto del legato, l’erede non richiederà pagamento e consegnerà i documenti del credito e le quietanze pertinenti. La disposizione riguarda solo il mio credito di restituzione e lascia salvi i diritti dei terzi e le norme sulla riduzione.")
        act.article(5, "Palazzina di Roma a Primino")
        act.paragraph("Lego a Primino Dalmari la proprietà della palazzina in Roma, Piazza Re di Roma n. 7, composta dei sei appartamenti indicati nella descrizione finale, con le pertinenze e le parti comuni spettanti per titolo. Il lascito comprende l’interno 2 con il diritto di abitazione sopra disposto a favore di Primo. Primino è onerato del legato alimentare in favore del padre secondo l’articolo 3.")
        act.paragraph("Dispongo tale attribuzione sulla porzione disponibile, nei limiti in cui essa risulti capiente e con salvezza delle norme inderogabili. Se Primino non può o non vuole avvalersi del legato, l’erede del residuo riceverà il cespite con il diritto di abitazione e sosterrà il legato alimentare nei limiti in cui subentra nel relativo peso.")
        act.article(6, "Villa di Ponza e riserva di Secondo")
        act.paragraph("Lego a Secondo Dalmari la villa in Ponza identificata nella descrizione finale, con le sue pertinenze. Il bene presenta irregolarità urbanistiche gravi in corso di accertamento. Il legato ha per oggetto il diritto che mi spetterà all’apertura della successione e si imputa in conto della riserva di Secondo, nei limiti di legge.")
        act.paragraph("Secondo può conservare il bene e ottenere dall’erede del residuo un conguaglio in denaro pari all’eventuale differenza positiva fra il valore della sua riserva e il valore effettivamente imputabile alla stessa. Nella stima della villa si considerano gli esiti dell’accertamento, i costi e le conseguenze della regolarizzazione se consentita, e gli eventuali provvedimenti che incidano sul bene e sul suo valore. Il conguaglio spetta anche se l’insufficienza dipende da cause diverse dalle irregolarità.")
        act.paragraph("L’attribuzione è in conto di legittima. La conservazione del lascito non esclude il supplemento e non comporta rinuncia alla tutela della riserva.")
        act.article(7, "Amministrazione di quanto attribuito a Secondo")
        act.paragraph("Nomino Terzo Dalmari curatore speciale ai sensi dell’articolo 356 del codice civile per amministrare, sino alla maggiore età di Secondo, i beni a lui lasciati nei limiti in cui la nomina opera senza gravare la legittima. La nomina riguarda i beni attribuiti con questo testamento. Terzo dovrà custodirli, adempiere agli obblighi applicabili e rendere conto. Ove occorrano autorizzazioni o Terzo sia in conflitto con Secondo, restano fermi i provvedimenti dell’autorità competente.")
        act.paragraph("Ai sensi dell’articolo 324, terzo comma, numero 3, del codice civile, escludo l’usufrutto legale della madre di Secondo sulla villa nella misura in cui il bene gli pervenga per attribuzione eccedente la sua riserva. Per la parte attribuita a titolo di legittima e per ciò che esula dai poteri del presente testamento vale la disciplina ordinaria.")
        act.article(8, "Casa di Piazza Duomo e conservazione della destinazione")
        act.paragraph("Attribuisco a Terzo la casa padronale a Milano, in Piazza Duomo, appartenente alla famiglia sin dall’Ottocento e identificata nella descrizione finale. Nei limiti della porzione disponibile, la attribuzione è gravata da un onere personale di conservazione per dieci anni dall’apertura della successione, a tutela dell’interesse familiare alla conservazione della dimora.")
        act.paragraph("In tale periodo Terzo conserverà la destinazione abitativa della casa e si asterrà dall’alienarla e dal destinarla ad attività commerciali, ricettive o turistiche. Sono salvi i casi di comprovata grave necessità e gli obblighi derivanti dalla legge. L’onere non opera nella misura in cui inciderebbe sulla legittima di Terzo, non si trasmette ai terzi acquirenti e cessa comunque alla scadenza. Intendo che l’attribuzione della casa resti ferma anche qualora l’onere non possa avere effetto.")
        act.article(9, "Legato a Filano della posizione nel preliminare di Lecco")
        act.write("Assegno al mio amico ")
        act.link("Beneficiario del preliminare", type: .text, section: "Posizione contrattuale", value: "Filano Sereni")
        act.write(" il beneficio della mia posizione di promissario acquirente nel preliminare per il terreno edificabile in Lecco, stipulato il ")
        act.link("Data del preliminare", type: .date, section: "Posizione contrattuale", value: "01/07/2024")
        act.paragraph(" a rogito del notaio Ambrogio Milanesi. Dispongo in suo favore il diritto di ottenere dall’erede gli atti necessari alla cessione della posizione, nei limiti della sua trasmissibilità e purché il promittente venditore abbia validamente consentito o consenta al subentro.")
        act.write("Il prezzo pattuito è di ")
        act.link("Prezzo del terreno", type: .amount, section: "Posizione contrattuale", value: "300.000,00")
        act.write(", di cui ")
        act.link("Caparra versata", type: .amount, section: "Posizione contrattuale", value: "50.000,00")
        act.paragraph(" versati da me a titolo di caparra. Il fascicolo didattico indica un valore attuale del terreno di euro cinquecentomila. Se il subentro si perfeziona, Filano assume a proprio carico il residuo prezzo di euro duecentocinquantamila, nella misura in cui la caparra è imputabile al prezzo secondo il contratto, oltre alle spese del definitivo e agli impegni inerenti alla posizione ceduta.")
        act.paragraph("L’erede consegnerà la documentazione, manterrà gli adempimenti necessari per conservare la posizione e richiederà tempestivamente il consenso del promittente ove occorra. Se il consenso indispensabile manca o il rapporto non è più trasferibile, Filano non acquista il terreno, né una somma in sua sostituzione. L’eventuale rapporto residuo seguirà la successione secondo legge.")
        act.article(10, "Condizione relativa alla convenzione arbitrale")
        act.paragraph("Il legato a Filano è sospensivamente condizionato alla sua dichiarazione scritta all’erede, da rendere entro sessanta giorni da quando gli saranno comunicati il legato e il testo del preliminare, di volersi avvalere della convenzione arbitrale esistente per la controversia relativa all’esecuzione del preliminare, se e per quanto validamente operante per diritti compromettibili.")
        act.paragraph("Se la convenzione è valida ed efficace, il rifiuto di avvalersene espresso nella dichiarazione impedisce l’acquisto del beneficio. Se la convenzione risulta nulla, inefficace o inapplicabile, il legato resta regolato dalle altre condizioni. L’accesso all’autorità competente per accertare tali circostanze e tutelare diritti indisponibili rimane libero. Il testamento non costituisce per sé una convenzione arbitrale con il promittente venditore.")
        act.article(11, "Salvezza delle quote e identificazione dei cespiti")
        act.paragraph("Le attribuzioni e i conguagli operano nel rispetto delle riserve risultanti all’apertura della successione. Nella disponibile privilegio, a parità di possibilità, la conservazione del diritto di abitazione, del legato alimentare e della liberazione di Primo. Gli oneri non gravano la riserva oltre i limiti consentiti. Seguono le descrizioni delle unità di Roma, della villa in Ponza e della casa in Milano. Il terreno di Lecco è oggetto del preliminare e rimane distinto dai beni qui indicati.")
        act.link("Descrizione dei beni immobili", type: .properties, section: "Patrimonio")
        act.write("\n")
        act.article(12, "Dichiarazione prima della lettura e sottoscrizioni")
        act.paragraph("Prima della lettura il testatore mi dichiara, presenti i testimoni, che può sottoscrivere solo con grave difficoltà a causa della marcata riduzione della vista e della debolezza fisica connessa alla malattia. Io notaio faccio menzione di tale dichiarazione prima di procedere alla lettura. Il testatore conferma che intende sottoscrivere personalmente.")
        act.paragraph("Io notaio ho dato lettura integrale dell’atto al testatore in presenza di entrambi i testimoni. Il testatore, riconosciutolo conforme alla propria volontà, lo approva e, pur con la dichiarata grave difficoltà, lo sottoscrive personalmente. Sottoscrivono quindi, alla presenza del testatore, i testimoni e io notaio, alle ore undici e quaranta. Sottoscrizioni e formalità sono qui rappresentate a soli fini didattici.")
        return AdditionalSamples.finish(act, id: deedID, title: "Mortis Causa · 17 giugno 2026 · Testamento pubblico",
                                        records: records())
    }

    private static func records() -> NotarialRecords {
        let testator = AdditionalSamples.person(
            "Tizio", "Dalmari", .male, birth: "08/09/1961", street: "piazza Re di Roma", civic: "7",
            status: "divorziato", profession: "pensionato", role: .interveningParty, detail: "testatore")
        let first = AdditionalSamples.person(
            "Ada", "Severi", .female, birth: "24/08/1978", street: "via della Minuta", civic: "42",
            status: "coniugata", profession: "bibliotecaria", role: .witness, detail: "testimone del ricevimento")
        let second = AdditionalSamples.person(
            "Pietro", "Dusi", .male, birth: "11/03/1975", street: "via dei Compassi", civic: "15",
            status: "coniugato", profession: "insegnante", role: .witness, detail: "testimone del ricevimento")
        let piazza = AdditionalSamples.address("Piazza Re di Roma", "7")
        var properties = (1...6).map { unit in
            var flat = AdditionalSamples.apartment("Palazzina di Roma, appartamento interno \(unit)",
                                                  address: piazza, sheet: "608", parcel: "417",
                                                  unit: String(unit), subaltern: String(20 + unit))
            flat.floor = ["rialzato", "primo", "primo", "secondo", "secondo", "terzo"][unit - 1]
            return flat
        }
        let villa = RealProperty(description: "Villa di Ponza", location: CivicAddress(
            street: "via della Cala", number: "12", town: "Ponza", province: "LT"),
            floor: "terra e primo", unit: "unico", cadastralTown: "Ponza", cadastralCode: "G871",
            sheet: "18", parcel: "710", subaltern: "1", category: "A/7", grade: "3", consistency: "9 vani",
            surface: "215 m²", cadastralIncome: "1.340,20", right: "piena proprietà", share: "1/1",
            boundaries: "via della Cala, area di pertinenza e proprietà confinante")
        var milan = AdditionalSamples.apartment("Casa padronale di Milano",
            address: CivicAddress(street: "Piazza Duomo", number: "19", town: "Milano", province: "MI"),
            sheet: "388", parcel: "447", unit: "5", subaltern: "13")
        milan.cadastralTown = "Milano"
        milan.cadastralCode = "F205"
        properties += [villa, milan]
        return NotarialRecords(details: AdditionalSamples.details("17/06/2026", repertoire: "DEMO-MC-1706"),
                               participants: [testator, first, second], properties: properties)
    }

    static func notes() -> ActDocument {
        let act = FacsimileText()
        act.heading("TRACCIA MORTIS CAUSA · 17 GIUGNO 2026", centered: true)
        act.heading("MOTIVAZIONE E ISTITUTI", centered: true)
        act.paragraph("Svolgimento didattico della traccia del concorso notarile. Nel facsimile di testamento sono simulati generalità, repertorio, dati catastali, orario e contenuto del decreto di nomina. Le scelte introdotte per attuare le volontà nei limiti di legge sono motivate di seguito.")
        source("Notaio BLOG · Traccia Mortis Causa del 17 giugno 2026",
               "https://notaioblog.org/2026/06/18/traccia-mortis-causa-mercoledi-17-giugno-2026-concorso-notarile-a-400-posti-da-notaio-d-d-16-12-2025/", in: act)

        act.article(1, "Forma pubblica, visione e capacità del testatore")
        act.paragraph("L’art. 603 c.c. richiede che il notaio riceva dal testatore la dichiarazione delle volontà alla presenza di due testimoni, la riduca in iscritto e la legga in loro presenza. Si menzionano queste formalità, luogo, data e ora della sottoscrizione. Si verificano i requisiti e l’estraneità dei testimoni e si raccolgono le sottoscrizioni del testatore, dei testimoni e del notaio.")
        act.paragraph("La grave difficoltà di firmare richiede che il testatore ne dichiari la causa e che il notaio ne faccia menzione prima della lettura. Tizio, nel caso dato, firma con difficoltà, quindi il testo mantiene la sua sottoscrizione. Se sopravvenisse una vera impossibilità, la dichiarazione contemporanea e la menzione della causa andrebbero adeguate. La sola ipovisione non integra il caso di testamento di persona sorda, muta o sordomuta incapace di leggere per il quale l’art. 603 prevede quattro testimoni.")
        act.paragraph("La malattia terminale e la disabilità visiva non provano incapacità naturale. Il notaio verifica la capacità concreta al momento della dichiarazione (art. 591 c.c.) e acquisisce il decreto di nomina, incluse eventuali modificazioni. Gli artt. 409 e 411 c.c. impongono di verificare le limitazioni effettivamente disposte. L’amministratore non sostituisce né assiste Tizio nell’espressione della volontà. Il fatto che lo abbia accompagnato è compatibile con la sua assenza durante il ricevimento. Cass. civ. n. 2648/2026 sottolinea il carattere personalissimo della funzione testamentaria e l’estraneità dell’amministratore alla formazione dell’atto.")
        source("Consiglio Nazionale del Notariato · Il testamento pubblico",
               "https://www.notariato.it/it/famiglia/testamenti/", in: act)
        source("Cassazione n. 2648/2026 · massima sulla capacità di testare e l’amministratore di sostegno",
               "https://www.studiocastellini-notai.it/notizie/Cassazione--sentenza--6-febbraio-2026--n--2648--sez--II-civile.aspx", in: act)

        act.article(2, "Riserva, calcolo e tutela del legittimario")
        act.paragraph("Assumendo che i tre figli siano gli unici legittimari alla morte, l’art. 537 c.c. riserva loro due terzi in parti uguali, quindi due noni ciascuno, con un terzo disponibile. L’ex coniuge divorziato non ha la quota riservata al coniuge superstite. Si applica alla data di apertura il calcolo dell’art. 556 c.c., detraendo i debiti del defunto dal relitto e riunendo fittiziamente il donato. I debiti personali di Primo non si detraggono come passivo del testatore.")
        act.paragraph("Il facsimile istituisce Terzo erede del residuo e attribuisce a Primo e Secondo legati in conto della loro riserva. Se il valore imputabile è insufficiente, prevede un distinto conguaglio testamentario in denaro. La clausola permette di conservare il bene e integrare la quota. Evita la scelta fra rinuncia al legato e riserva tipica del legato in sostituzione, salvo espressa facoltà di supplemento ex art. 551, secondo comma. La formulazione non presuppone che il valore dei singoli lasciti esaurisca oggi la legittima.")
        act.paragraph("Si applicano le regole di imputazione e riduzione, incluse quelle degli artt. 553 ss. c.c. La preferenza espressa per i legati di Primo opera nei limiti dell’art. 558 c.c. L’art. 549 esclude pesi sulla riserva fuori dalle ipotesi di legge. Una clausola di salvezza non rende capiente la disponibile e non preclude le azioni dei legittimari. Qualora si volesse attribuire a Primo esclusivamente il valore della sua quota senza ulteriori benefici, bisognerebbe ridimensionare i legati specifici alla misura compatibile con la concreta massa. Il facsimile privilegia, nei limiti della disponibile, le volontà più determinate sull’abitazione, sugli alimenti e sul debito.")
        code(in: act)

        act.article(3, "Abitazione, alimenti e ambito della protezione")
        act.paragraph("Il diritto reale di abitazione è costituito per legato sull’unità individuata, con durata vitalizia, secondo gli artt. 1022 ss. e 649 c.c. L’art. 1024 vieta la cessione e la locazione e il carattere strettamente personale è il fondamento della sua ordinaria sottrazione a espropriazione autonoma. La proprietà compete a Primino e resta gravata dall’abitazione. Prima di fare affidamento sull’opponibilità si verificano titolo, formalità pubblicitarie e gravami anteriori.")
        act.paragraph("Il legato di alimenti è posto a carico di Primino come legatario onerato, ai sensi degli artt. 662, 660 e 671 c.c. Si riferisce alle effettive necessità di Primo nelle condizioni degli artt. 438 ss., senza creare una rendita fissa indipendente dallo stato di bisogno. Nel rapporto successorio l’onerato a titolo particolare risponde nel limite della cosa legata. L’art. 447 c.c. e l’art. 545 c.p.c. regolano rispettivamente i limiti relativi al credito alimentare e la sua impignorabilità, salva l’eccezione per cause di alimenti con l’autorizzazione prevista dalla legge.")
        act.paragraph("Una rendita vitalizia gratuita, eventualmente costituita per testamento ai sensi dell’art. 1872 c.c., è un istituto diverso. L’art. 1881 consente di prevedere l’impignorabilità e l’insequestrabilità solo entro i limiti del bisogno alimentare. Qui il richiamo espresso agli alimenti e ai bisogni effettivi di Primo giustifica il legato dell’art. 660.")
        act.paragraph("L’eventuale conguaglio ordinario in denaro e i beni liberamente trasferibili entrano nel patrimonio di Primo e possono essere aggrediti secondo le regole comuni. Non si può rendere indisponibile o impignorabile la legittima con una dichiarazione testamentaria. Le azioni e le eccezioni spettanti ai creditori restano distinte dai limiti propri dei singoli diritti. L’ordinanza interlocutoria n. 23/2025 documenta il contrasto sui rimedi dei creditori del legittimario totalmente pretermesso. Non la si tratta come una decisione che immunizzi la quota.")
        source("Consiglio Nazionale del Notariato · Studio 21-2013/E sul diritto di abitazione nell’esecuzione",
               "https://www.notariato.it/wp-content/uploads/21-13-e.pdf", in: act)
        source("Normattiva · Art. 545 c.p.c. nel testo coordinato",
               "https://www.normattiva.it/atto/caricaDettaglioAtto?atto.codiceRedazionale=12A04974&atto.dataPubblicazioneGazzetta=2012-04-28&tipoDettaglio=originario", in: act)
        source("Corte di cassazione · Ordinanza interlocutoria n. 23/2025",
               "https://www.cortedicassazione.it/it/civile_dettaglio.page?contentId=SZC40173", in: act)

        act.article(4, "Legato di liberazione dal debito")
        act.paragraph("Tizio ha prestato fondi a Primo. Il pagamento effettuato nei confronti di Alfa spiega l’impiego della provvista, mentre l’oggetto della disposizione è il distinto credito restitutorio di Tizio verso Primo. Il legato di liberazione ex art. 658 c.c. estingue il debito esistente all’apertura nei limiti del credito del testatore. Gli eredi consegnano al legatario i titoli del debito secondo la stessa norma. È un’attribuzione mortis causa distinta dalla remissione tra vivi ex art. 1236 c.c.")
        act.paragraph("L’operazione non elimina altri debiti di Primo né diritti di Alfa o di altri creditori. Si verifica l’effettiva esistenza del credito e se e in quale misura il valore della liberazione incida sul calcolo della riserva. Qualora il legato sia ridotto, l’effetto estintivo può venir meno nei confronti del legittimario vittorioso. Non si qualifica il prestito originario come donazione già consumata in assenza di elementi in tal senso.")
        source("Cassazione n. 23404/2022 · Effetti del legato di liberazione e della riduzione",
               "https://www.ilcaso.it/giurisprudenza/archivio/27913.pdf", in: act)

        act.article(5, "Villa irregolare e supplemento di Secondo")
        act.paragraph("La nullità urbanistica formale dell’art. 46 del D.P.R. 380/2001 è prevista per gli atti tra vivi ivi indicati. Il testamento che identifica un immobile esistente non sana le opere né garantisce che l’immobile possa essere successivamente alienato. Occorre distinguere titolo successorio, esito dell’accertamento edilizio, eventuale sanatoria, costi e possibili misure demolitorie. Una futura divisione o alienazione richiede il proprio controllo di commerciabilità.")
        act.paragraph("La villa è legata a Secondo in conto, con supplemento patrimoniale determinabile alla data di apertura sulla base del suo valore effettivo, comprensivo delle conseguenze delle irregolarità. La scelta evita di imporre l’alternativa fra trattenere il cespite e rivendicare la quota. Il conguaglio è una disposizione testamentaria a carico del residuo e non un bene immobile diverso né una divisione d’autorità.")
        source("Normattiva · D.P.R. 380/2001, art. 46",
               "https://www.normattiva.it/eli/id/2001/10/20/001G0429/CONSOLIDATED/20241104", in: act)

        act.article(6, "Curatore per i beni del minore e usufrutto legale")
        act.paragraph("L’art. 356 c.c. permette al disponente di nominare un curatore speciale per amministrare i beni lasciati al minore. L’ufficio è circoscritto ai cespiti attribuiti e non sostituisce la responsabilità genitoriale. Il facsimile limita la nomina alla parte per cui è compatibile con l’intangibilità della riserva, senza risolvere in astratto le diverse ricostruzioni del rapporto tra gli artt. 356 e 549. Terzo non rappresenta il minore in proprio conflitto di interessi, per esempio quando quantifica come erede il conguaglio da lui dovuto. In quel caso si applicano le tutele e le regole di rappresentanza pertinenti.")
        act.paragraph("Per escludere l’usufrutto legale serve una previsione distinta ai sensi dell’art. 324, terzo comma, n. 3, c.c. La norma esclude che produca effetto per i beni spettanti a titolo di legittima. L’applicazione concreta va circoscritta al valore imputabile alla disponibile. La nomina di Terzo quale amministratore del lascito non rimuove da sola l’usufrutto legale della madre.")
        source("Consiglio Nazionale del Notariato · Genitori e figli, artt. 324 e 356 c.c.",
               "https://www.notariato.it/wp-content/uploads/FAMIGLIA-Genitori-e-figli.pdf", in: act)

        act.article(7, "Limite temporaneo per la dimora familiare")
        act.paragraph("Il facsimile traduce il desiderio di conservazione in un onere personale, di durata decennale, con un interesse di famiglia esplicitato, destinazione abitativa e riserva delle necessità gravi. L’art. 1379 c.c. richiede un interesse apprezzabile e convenienti limiti di tempo per il divieto convenzionale, criteri utilizzati nel valutare anche il vincolo testamentario. Cass. n. 23548/2023 esclude la perpetuità del vincolo di destinazione imposto con onere testamentario.")
        act.paragraph("Si considerano gli artt. 647 e 648 c.c. sulla validità e sugli effetti dell’onere. La disposizione chiarisce che l’attribuzione non dipende in modo esclusivo dal vincolo e non prevede la risoluzione automatica per ogni violazione. Non impone una inalienabilità reale opponibile senza limiti a terzi, non reca fedecommesso e non grava la riserva di Terzo.")
        source("Corte di cassazione · Rassegna civile, ordinanza n. 23548/2023",
               "https://www.cortedicassazione.it/resources/cms/documents/RASSEGNA_MENSILE_AGOSTO_2023settore_civile.pdf#page=34", in: act)

        act.article(8, "Preliminare di Lecco e posizione di Filano")
        act.paragraph("Il preliminare attribuisce una posizione contrattuale, non la proprietà del terreno. Nel facsimile il legato ha effetto obbligatorio nei confronti dell’erede e gli impone di cooperare per consentire il subentro di Filano. L’effetto di cessione richiede la verifica della trasmissibilità e il consenso del contraente ceduto secondo gli artt. 1406 e 1407 c.c. Se il preliminare contiene consenso preventivo, si verificano i relativi limiti e si adempiono le formalità necessarie.")
        act.paragraph("Si controllano lo stato del preliminare, la forma della cessione, l’eventuale trascrizione, i termini, l’effetto del contenzioso e la natura della caparra. Per Filano, in ipotesi di imputazione integrale della caparra al prezzo, l’esborso residuo è di euro 250.000. L’incremento di valore rispetto al prezzo originario è di euro 200.000. La valutazione economica del lascito considera anche i 50.000 già versati, i rischi della controversia, gli oneri e l’effettiva acquisibilità del rapporto. Il testamento lascia a Filano soltanto questa specifica utilità e non dispone una vendita del terreno altrui né un diritto a un equivalente pecuniario.")
        source("Notaio Fiorelli Bertoli · Cessione del contratto tra vivi e a causa di morte",
               "https://www.notaiofiorellibertoli.com/la-cessione-del-contratto-per-atto-tra-vivi-e-a-causa-di-morte/", in: act)

        act.article(9, "Condizione arbitrale e tutela giurisdizionale")
        act.paragraph("L’atto non sostituisce una clausola compromissoria valida con una volontà unilaterale. La condizione concerne la scelta di Filano di avvalersi di una convenzione esistente nei limiti della sua validità e operatività. Vanno letti il preliminare e la clausola, accertando forma, ambito, compromettibilità, soggetti vincolati ed eventuali tutele inderogabili. Gli artt. 806 e 808 c.p.c. e l’art. 24 della Costituzione distinguono la scelta valida dell’arbitrato dall’esclusione illegittima della tutela.")
        act.paragraph("Un divieto assoluto di contestare anche una clausola invalida rischierebbe l’illiceità. Si evita di far dipendere la liberalità da una rinuncia indiscriminata al diritto di difesa. L’art. 634 c.c. considera in via ordinaria come non apposte le condizioni testamentarie impossibili o illecite, salvo il rilievo del motivo illecito determinante nei casi dell’art. 626. Il testatore conserva il legato, con gli altri suoi presupposti, se la convenzione non opera. Una controversia sulla validità della clausola può essere accertata nelle sedi competenti.")
        source("Fondazione Italiana del Notariato · Arbitrato, convenzione e diritti disponibili",
               "https://elibrary.fondazionenotariato.it/articolo.asp?art=02%2F0222&mn=3", in: act)
        code(in: act)

        return AdditionalSamples.finish(act, id: notesID,
                                        title: "Mortis Causa · 17 giugno 2026 · Motivazione", records: nil)
    }

    private static func code(in act: FacsimileText) {
        source("Normattiva · Codice civile",
               "https://www.normattiva.it/eli/id/1942/04/04/042U0262/CONSOLIDATED/20260614", in: act)
    }

    private static func source(_ label: String, _ url: String, in act: FacsimileText) {
        var attributes = Sample.attributes(.protocolSheet, size: 10)
        attributes[.link] = URL(string: url)
        act.text.append(NSAttributedString(string: label + "\n", attributes: attributes))
    }
}
