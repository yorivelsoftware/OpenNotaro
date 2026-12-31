import AppKit

enum InterVivosSample {
    static let deedID = UUID(uuidString: "42447089-c1a7-45bc-8ab3-bf1693b9eb84")!
    static let notesID = UUID(uuidString: "42447089-c1a7-45bc-8ab3-bf1693b9eb85")!

    static func deed() -> ActDocument {
        let act = AdditionalSamples.opening("CESSIONE DI PRELIMINARE E COMPRAVENDITA CON ACCOLLO")
        act.article(1, "Preliminare e provvista")
        act.paragraph("Alfa S.r.l. e Caia Venturi hanno stipulato il 5 gennaio 2025, a rogito del notaio Ambrogio Milanesi di Milano, il preliminare relativo all’appartamento e all’autorimessa in Roma, via Fabio Massimo n. 1. Il preliminare prevede la facoltà di indicare un diverso acquirente e fissa al 18 giugno 2026 il termine essenziale per la stipula. Nel fascicolo didattico esso è identificato come PRE-05.")
        act.paragraph("Caia ha agito in nome proprio, su intesa con Tizio Lucenti, effettivo interessato all’acquisto. Alfa riconosce di aver ricevuto da Caia euro centomila a titolo di caparra confirmatoria ed euro duecentomila a titolo di acconto. Caia e Tizio dichiarano che la provvista di entrambi i pagamenti proveniva integralmente da Tizio. I riferimenti simulati dei bonifici sono PRE-01 e PRE-02.")
        act.article(2, "Cessione contestuale e regolazione dei rapporti")
        act.paragraph("Caia cede a Tizio, che accetta, la propria posizione nel preliminare. Alfa, come sopra rappresentata, presta il proprio consenso contestuale alla cessione, accetta Tizio quale unica parte acquirente e libera Caia dalle obbligazioni ancora da eseguire. Le tre parti imputano al prezzo dovuto da Tizio entrambi i versamenti già ricevuti, compresa la caparra ora imputata alla prestazione per effetto dell’adempimento.")
        act.paragraph("La cessione avviene senza autonomo corrispettivo. Tra Caia e Tizio, l’imputazione a favore di Tizio dell’intera provvista già impiegata regola integralmente i soli rapporti economici inerenti al preliminare e ai due versamenti descritti. Caia non trattiene somme e Tizio non deve rifonderle. Restano estranei a questo accordo gli altri rapporti eventualmente derivanti dalla cessata convivenza.")
        act.article(3, "Vendita e individuazione del diritto")
        act.paragraph("In immediata esecuzione del preliminare così ceduto, Alfa S.r.l. vende a Tizio Lucenti, che acquista in proprio, la piena proprietà, per l’intero, delle due unità descritte di seguito, con le quote delle parti comuni spettanti per titolo e per legge.")
        act.link("Appartamento e autorimessa", type: .properties, section: "Immobili")
        act.write("\n")
        act.paragraph("Le parti convengono espressamente la piena proprietà in capo a Tizio come assetto sostitutivo per rispettare il termine essenziale. Tizietto, diciassettenne, è estraneo al presente contratto. Nessun diritto, debito o garanzia è qui assunto in nome suo. Tizio potrà valutare un successivo atto di attribuzione della nuda proprietà con riserva di usufrutto, previa verifica delle condizioni e delle tutele allora necessarie.")
        act.article(4, "Provenienza e intervento di Mevio")
        act.paragraph("Alfa dichiara di avere acquistato il fabbricato da Mevia con atto del 10 febbraio 2024, trascritto il 12 febbraio 2024 nel fascicolo dimostrativo. L’acquisto anteriore di Mevia ricadeva nella comunione legale con Mevio. Mevio, intervenuto in proprio e informato del vizio derivante dal suo mancato consenso, dichiara, per quanto occorra, di convalidare l’alienazione del 10 febbraio 2024 ai sensi dell’articolo 184 del codice civile.")
        act.paragraph("La convalida concerne il titolo già stipulato e non costituisce una nuova vendita. Nel caso simulato le ispezioni aggiornate non mostrano domande giudiziali o formalità pregiudizievoli ulteriori rispetto all’ipoteca specificata nell’articolo seguente. I riferimenti e la continuità delle formalità sono riportati nel prospetto dimostrativo della provenienza.")
        act.article(5, "Accollo e permanenza dell’ipoteca")
        act.write("Sulle unità permane la quota di ipoteca volontaria iscritta a garanzia del mutuo del costruttore e già frazionata con la corrispondente quota di debito. Il capitale residuo attestato per la data odierna è di ")
        act.link("Capitale residuo accollato", type: .amount, section: "Prezzo e pagamenti", value: "400.000,00")
        act.paragraph(". Tizio, in via esclusiva dal lato acquirente, assume verso Alfa il pagamento di detta quota e delle rate, degli interessi e degli accessori dovuti per essa secondo il piano consegnato, con decorrenza odierna.")
        act.paragraph("L’accollo è pattuito con effetti interni tra Tizio e Alfa. La banca non interviene e non si dà atto di una sua adesione o della liberazione di Alfa. Rimangono fermi i diritti del creditore e l’ipoteca sui beni. Alfa trasmetterà alla banca copia dell’atto secondo le condizioni del finanziamento e comunicherà a Tizio l’esito di ogni eventuale richiesta di adesione. Tizio terrà indenne Alfa dai pagamenti che questa fosse tenuta a effettuare per la quota a lui accollata.")
        act.article(6, "Prezzo e modalità di pagamento")
        act.write("Il prezzo è convenuto in ")
        act.link("Prezzo di vendita", type: .amount, section: "Prezzo e pagamenti", value: "1.000.000,00")
        act.paragraph(". Le parti lo imputano alle seguenti poste.")
        act.paragraph("a) euro 100.000,00 per la caparra imputata al prezzo ed euro 200.000,00 per l’acconto già ricevuto, dei quali Alfa rilascia quietanza a Tizio secondo l’accordo di cessione.")
        act.paragraph("b) euro 400.000,00 regolati mediante l’accollo descritto sopra. Alfa accetta tale modalità di regolazione nel rapporto di compravendita, fermi gli effetti nei confronti della banca.")
        act.write("c) ")
        act.link("Pagamento alla stipula", type: .amount, section: "Prezzo e pagamenti", value: "200.000,00")
        act.paragraph(" versati oggi da Tizio ad Alfa con bonifico dimostrativo DEF-01, del quale Alfa rilascia quietanza.")
        act.write("d) ")
        act.link("Saldo in deposito", type: .amount, section: "Prezzo e pagamenti", value: "100.000,00")
        act.paragraph(" costituiti in deposito sul conto dedicato del notaio con bonifico dimostrativo DEF-02. La relativa somma non è quietanzata a favore di Alfa e potrà esserle corrisposta secondo gli articoli successivi.")
        act.paragraph("Ai fini della dichiarazione sulle modalità di pagamento le parti confermano i quattro riferimenti dimostrativi e dichiarano, nell’ipotesi assunta per l’esercizio, di non essersi avvalse di mediatori. Alfa rinuncia all’ipoteca legale derivante dalla vendita, ferma l’ipoteca volontaria della banca.")
        act.article(7, "Lavori, verifica e prova per lo svincolo")
        act.write("Alfa sostituirà a propria cura e spese la pavimentazione e gli infissi interni dell’appartamento entro il ")
        act.link("Termine dei lavori", type: .date, section: "Lavori e deposito", value: "15/10/2026")
        act.paragraph(", rispettando materiali, quantità e prestazioni specificati nel capitolato E. Tizio assicurerà l’accesso nelle giornate concordate, senza che ciò comporti accettazione anticipata.")
        act.paragraph("Il tecnico indipendente Anna Salvi, incaricato congiuntamente, documenterà data di conclusione, esito di ciascuna verifica e conformità al capitolato con verbale sottoscritto e inviato a entrambe le parti via PEC. Il tecnico potrà redigere il verbale dopo il termine, purché attesti con riscontri documentali l’esecuzione integrale entro il 15 ottobre. Le parti concordano espressamente tale verbale come mezzo di prova ai fini dello svincolo, ferma la regolarità della trascrizione.")
        act.paragraph("Il notaio svincolerà il saldo ad Alfa dopo avere ricevuto la prova della tempestiva esecuzione e decorsi cinque giorni lavorativi dalla comunicazione del verbale senza contestazione motivata. In presenza di una contestazione tempestiva e documentata manterrà il deposito fino a istruzioni congiunte in forma idonea o a un provvedimento esecutivo. Il notaio non è incaricato di decidere la controversia tecnica.")
        act.article(8, "Riduzione del prezzo")
        act.paragraph("In caso di mancato completamento integrale dei lavori entro il termine, il prezzo si riduce a euro 900.000,00. Accertato l’inadempimento con le modalità appena convenute, il notaio restituisce a Tizio euro 100.000,00 dal conto dedicato, con la stessa regola in caso di contestazione. Alfa non ha diritto al saldo per opere eseguite oltre il termine in assenza di un successivo accordo scritto.")
        act.paragraph("La riduzione regola economicamente la specifica obbligazione relativa ai lavori descritti e si tiene conto del suo importo per evitare duplicazioni sul medesimo pregiudizio. Restano impregiudicati le garanzie e i rimedi inderogabili, le responsabilità per dolo o colpa grave e i diritti relativi a vizi o inadempimenti diversi. Eventuali rinunce ulteriori potranno essere valutate separatamente una volta insorta e delimitata la controversia.")
        act.article(9, "Regolamento e spese condominiali")
        act.paragraph("Alfa consegna il regolamento condominiale, allegato D, e Tizio dichiara di averlo esaminato. Il regolamento adottato in questo facsimile prevede il riparto secondo legge e tabelle applicabili, comprese le unità rimaste ad Alfa. È espunta la clausola di esonero generalizzato della venditrice sino all’ultima vendita.")
        act.paragraph("Alfa sostiene internamente gli oneri di sua competenza maturati fino al trasferimento e tiene indenne Tizio delle richieste imputabili a tali oneri, fermi i rapporti con il condominio e l’articolo 63 delle disposizioni di attuazione del codice civile. Le parti prendono atto dell’attestazione dimostrativa dell’amministratore e concordano la comunicazione del trasferimento.")
        act.article(10, "Dichiarazioni edilizie, catastali ed energetiche")
        act.paragraph("Alfa dichiara, nell’ipotesi simulata, che il fabbricato fu assentito con titolo originario ROM-DEMO-1975/41 e che la ristrutturazione integrale è stata autorizzata con permesso ROM-DEMO-2024/311. La relazione tecnica C descrive le lievi differenze dimensionali ed esecutive e ne attesta la riconducibilità, nel caso ipotizzato, all’articolo 34-bis del D.P.R. 380/2001, previo esame dei titoli, dell’agibilità e degli eventuali vincoli.")
        act.paragraph("In relazione alle unità e con riferimento alle planimetrie aggiornate allegate sotto B, Alfa dichiara la conformità allo stato di fatto dei dati catastali e delle planimetrie secondo le disposizioni vigenti. Io notaio ho verificato per il caso simulato la corrispondenza tra le intestazioni catastali e le risultanze dei registri immobiliari.")
        act.paragraph("Tizio dichiara di avere ricevuto le informazioni e la documentazione sulla prestazione energetica. Si allega sotto F copia dell’attestato per l’appartamento. L’autorimessa, non climatizzata, è trattata secondo il relativo regime di esclusione verificato nel caso simulato.")
        act.article(11, "Garanzie del costruttore e accertamenti")
        act.paragraph("Ai fini dell’esercizio si assume che la ristrutturazione e lo stato delle opere alla data del preliminare rientrino nel D.Lgs. 122/2005. Alfa ha consegnato la fideiussione dimostrativa alla stipula del preliminare per le somme riscosse prima del trasferimento. La società consegna a Tizio la polizza indennitaria decennale dimostrativa POL-DEMO-2026/06, conforme al modello applicabile, di cui sono riportati gli estremi nell’allegato G.")
        act.paragraph("Per la stipula sono acquisiti l’atto di frazionamento della quota di finanziamento e dell’ipoteca, il conteggio della banca e la documentazione dei poteri. Il definitivo è redatto assumendo il positivo esito di tali verifiche, oltre alla verifica dei titoli di provenienza e a quella edilizia.")
        act.article(12, "Consegna, spese e chiusura")
        act.paragraph("Il possesso e le chiavi sono consegnati oggi a Tizio, con le modalità di accesso concordate per i lavori. Le spese dell’atto sono integralmente a carico di Tizio. Nel caso didattico Alfa è l’impresa che ha eseguito l’intervento, ultimato il 30 aprile 2026. La vendita dell’abitazione e del garage destinato al suo servizio è assoggettata a IVA, ricorrendo l’ipotesi dell’art. 10, primo comma, n. 8-bis del D.P.R. 633/1972. Tizio non richiede agevolazioni prima casa.")
        act.paragraph("Sono richiamati gli allegati dimostrativi A, procura apostillata e traduzione, B, planimetrie, C, relazione tecnica, D, regolamento, E, capitolato, F, attestato energetico, G, documenti assicurativi e H, frazionamento e conteggio bancario. Nel fascicolo di esercitazione le relative sigle identificano atti ipotizzati. Non equivalgono a documenti effettivamente prodotti.")
        act.paragraph("Dell’atto ho dato lettura ai comparenti, che lo approvano. L’atto è chiuso alle ore sedici e trenta. Le sottoscrizioni di Calpurnio, Caia, Tizio, Mevio e del notaio sono indicate ai soli fini della simulazione.")
        act.write("\u{000C}")
        act.heading("ALLEGATO D · ESTRATTO DEL REGOLAMENTO DIDATTICO")
        act.paragraph("Le spese comuni sono ripartite per valore delle unità secondo le tabelle applicabili, salvi i criteri di uso e utilità differenziata previsti dalla legge. Partecipano al riparto tutte le unità interessate, comprese quelle ancora intestate ad Alfa. L’amministratore comunica ai partecipanti il prospetto di riparto con i rendiconti.")
        act.heading("ALLEGATO E · ESTRATTO DEL CAPITOLATO DIDATTICO")
        act.paragraph("Alfa rimuove e smaltisce la pavimentazione esistente negli ambienti abitabili e posa la finitura concordata su supporto idoneo. Sostituisce le porte interne con telai, ferramenta e finiture conformi al campione firmato, ripristinando le opere interessate. Il tecnico verifica posa, apertura, chiusura, integrità, pulizia e data di ultimazione. Ogni difetto residuo è descritto nel verbale con riscontro fotografico.")
        return AdditionalSamples.finish(act, id: deedID, title: "Inter Vivos · 18 giugno 2026 · Atto", records: records())
    }

    private static func records() -> NotarialRecords {
        var attorney = AdditionalSamples.person(
            "Calpurnio", "Riva", .male, birth: "08/09/1976", street: "via della Minuta", civic: "8",
            status: "coniugato", profession: "dirigente", role: .seller, detail: "procuratore speciale della società venditrice")
        attorney.representation = Representation(
            subjectKind: .organization, subjectName: "Alfa S.r.l.", subjectAddress: AdditionalSamples.address("via delle Minute", "15"),
            subjectTaxCode: "99000000002", vatNumber: "99000000002", registerReference: "REA RM-DEMO-1806",
            authority: "procura speciale ricevuta a Pechino, apostillata e munita di traduzione italiana conforme",
            authorityDate: "11/06/2026", authorityReference: "PECHINO-DEMO-61, allegato A")
        let caia = AdditionalSamples.person(
            "Caia", "Venturi", .female, birth: "04/03/1981", street: "via delle Bozze", civic: "22",
            status: "libero", profession: "consulente", role: .transferor, detail: "promissaria acquirente cedente")
        let tizio = AdditionalSamples.person(
            "Tizio", "Lucenti", .male, birth: "26/08/1978", street: "via dei Compassi", civic: "7",
            status: "libero", profession: "architetto", role: .buyer, detail: "cessionario del preliminare, acquirente e accollante")
        var mevio = AdditionalSamples.person(
            "Mevio", "Farnetti", .male, birth: "16/02/1968", street: "via dei Quaderni", civic: "11",
            status: "coniugato con Mevia", profession: "restauratore", role: .spouse,
            detail: "coniuge interveniente ai fini della convalida")
        mevio.maritalRegime = "comunione legale dei beni"
        let address = AdditionalSamples.address("via Fabio Massimo", "1")
        let apartment = AdditionalSamples.apartment("Appartamento", address: address, sheet: "451", parcel: "880", unit: "7", subaltern: "12")
        let garage = RealProperty(description: "Autorimessa", location: address, floor: "interrato", unit: "B3",
                                  cadastralTown: "Roma", cadastralCode: "H501", sheet: "451", parcel: "880", subaltern: "31",
                                  category: "C/6", grade: "4", consistency: "19 m²", surface: "20 m²",
                                  cadastralIncome: "123,64", right: "piena proprietà", share: "1/1",
                                  boundaries: "corsello comune, autorimessa B2 e vano tecnico")
        return NotarialRecords(details: AdditionalSamples.details("18/06/2026", repertoire: "DEMO-IV-1806"),
                               participants: [attorney, caia, tizio, mevio], properties: [apartment, garage])
    }

    static func notes() -> ActDocument {
        let act = FacsimileText()
        act.heading("TRACCIA INTER VIVOS · 18 GIUGNO 2026", centered: true)
        act.heading("MOTIVAZIONE E ISTITUTI", centered: true)
        act.paragraph("Svolgimento didattico per la traccia del concorso notarile. L’atto collegato stipula il definitivo in giornata con intero acquisto di Tizio. Generalità complete, repertori, documenti, esiti delle verifiche e adesione delle parti a tale assetto sono ipotesi dichiarate del facsimile.")
        source("Traccia pubblicata da Notaio BLOG",
               "https://notaioblog.org/2026/06/18/traccia-inter-vivos-giovedi-18-giugno-2026-concorso-notarile-a-400-posti-da-notaio-d-d-16-12-2025/", in: act)

        act.article(1, "Interposizione e circolazione del preliminare")
        act.paragraph("Caia ha stipulato in nome proprio. La provenienza del denaro da Tizio non lo sostituisce a Caia nel rapporto con Alfa. In base ai fatti indicati si ipotizza un’interposizione reale, compatibile con il mandato senza rappresentanza degli artt. 1705 e 1706 c.c. La simulazione dell’identità della parte richiederebbe un ulteriore accordo con Alfa che la traccia non dà per accertato.")
        act.paragraph("Gli artt. 1401–1405 c.c. consentono l’electio amici con accettazione o procura anteriore e forma corrispondente a quella del contratto. Va verificata la portata della riserva e il termine. Il termine suppletivo è di tre giorni, mentre la scadenza del definitivo non costituisce da sola un termine più lungo per la nomina. Con la cessione trilaterale espressa degli artt. 1406 ss. c.c., ricevuta nello stesso atto prima del definitivo, si ottiene il consenso attuale di Alfa e si regola esplicitamente la liberazione di Caia ai sensi dell’art. 1408.")
        act.paragraph("La retroattività propria della nomina efficace non viene attribuita alla cessione. Si verifica l’eventuale trascrizione del preliminare e il coordinamento pubblicitario della cessione e del definitivo. La caparra, adempiente la parte, può essere imputata al prezzo ex art. 1385 c.c. Il regolamento della provvista fra gli ex conviventi ha oggetto circoscritto alla singola operazione.")
        code(in: act)

        act.article(2, "Il minore, l’usufrutto e la nuda proprietà")
        act.paragraph("Usufrutto vitalizio e nuda proprietà possono essere acquistati separatamente. Per un acquisto diretto in nome di Tizietto occorrono rappresentanza e autorizzazione per l’atto eccedente l’ordinaria amministrazione, con verifica dell’interesse del minore ai sensi dell’art. 320 c.c. Il conflitto con Tizio va valutato in concreto anche per riparto di valore, garanzia e usufrutto concorrente. Se il conflitto riguarda il solo padre, rappresenta l’altro genitore nei limiti previsti dall’art. 320. In caso di conflitto per entrambi o per chi esercita in via esclusiva la responsabilità, occorre il curatore speciale.")
        act.paragraph("L’art. 21 del D.Lgs. 149/2022 consente l’autorizzazione del notaio rogante su richiesta scritta. La sua efficacia ordinaria richiede venti giorni dalle comunicazioni di legge senza reclamo. La traccia non permette di presumere un provvedimento giudiziale urgente già efficace. L’assenza di autorizzazione non viene aggirata facendo sottoscrivere il minore, qualificando il padre come suo rappresentante o rinviando una ratifica.")
        act.paragraph("L’art. 1411 c.c. consente a Tizio di stipulare con Alfa, trattenendo l’usufrutto e destinando al figlio la nuda proprietà con una stipulazione a favore di terzo. Il terzo acquista per effetto del contratto, salvo patto contrario, e può rifiutare. La dichiarazione di volerne profittare stabilizza il beneficio rispetto alla revoca e richiede una verifica autonoma di rappresentanza e poteri. L’intento liberale del padre può giustificarne l’interesse. Prezzo e accollo devono restare a carico di Tizio.")
        act.paragraph("L’ipoteca già iscritta sulla piena proprietà può tuttavia essere fatta valere anche sul diritto destinato al figlio. Occorre distinguere l’assenza di debito personale dalla soggezione reale a espropriazione, oltre a valutare oneri e costi propri della nuda proprietà. La configurabilità di un’attribuzione semplicemente favorevole dipende dal concreto assetto. La variante con stipulazione in favore del minore è praticabile da esaminare, ad esempio dopo una liberazione della nuda proprietà con il consenso della banca e verifica di un beneficio privo di obblighi negoziali a suo carico. La traccia non accerta questi presupposti.")
        act.paragraph("In una variante in cui i presupposti fossero verificati, la clausola potrebbe prevedere che Alfa trasferisce a Tizio l’usufrutto vitalizio e, su stipulazione di Tizio ai sensi dell’art. 1411 c.c., attribuisce a Tizietto la nuda proprietà liberata dall’ipoteca identificata. Restano a esclusivo carico di Tizio prezzo, accollo e spese del rogito, con salvezza del diritto del terzo di rifiutare il beneficio. Servirebbero l’intervento o il titolo della banca e i controlli documentali coerenti con quella diversa struttura.")
        act.paragraph("Perciò l’atto usa il consenso espresso dei tre contraenti per far acquistare subito a Tizio la piena proprietà, senza assorbire i controlli di un futuro atto. Un successivo trasferimento della nuda proprietà al figlio con riserva di usufrutto richiederà verifica di forma, capacità, conflitti, interesse e gravami a quella data. Se le parti rifiutassero l’assetto sostitutivo, occorrerebbe ottenere gli atti necessari oppure concordare un rinvio con Alfa, confrontandosi con il termine essenziale ex art. 1457 c.c.")
        source("Ministero dell’Economia e delle Finanze · art. 21 D.Lgs. 149/2022",
               "https://def.finanze.it/DocTribFrontend/getAttoNormativoDetail.do?ACTION=getArticolo&codiceOrdinamento=0000000000000210000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000&id=%7BFC989F56-9BFD-480D-91A8-B70F08DA0FC3%7D", in: act)
        source("Fondazione Italiana del Notariato · Acquisto mediante contratto a favore di terzo",
               "https://elibrary.fondazionenotariato.it/articolo.asp?arg=58&art=11%2F1107&mn=2", in: act)
        source("Consiglio Nazionale del Notariato · Studio 60-2023/PC sulla nomina del curatore",
               "https://notariato.it/wp-content/uploads/Studio60-2023PCpc_sf_ml-002.pdf", in: act)

        act.article(3, "Accollo, frazionamento e prezzo")
        act.paragraph("Ai sensi dell’art. 1273 c.c., il patto tra debitore e terzo regola l’accollo. Con l’adesione della banca si producono gli effetti esterni. La liberazione del debitore originario dipende dalla condizione espressa o dalla dichiarazione del creditore prevista dalla norma. Si verifica il contratto di mutuo, incluso l’eventuale consenso bancario contrattualmente necessario, e la corrispondenza tra quota di debito e unità gravate.")
        act.paragraph("Al prezzo di euro 1.000.000 concorrono euro 300.000 di versamenti anteriori, euro 400.000 di accollo, euro 200.000 versati alla stipula ed euro 100.000 depositati per il saldo eventuale. L’accollo non cancella l’ipoteca. Il frazionamento e il conteggio sono verificati prima del rogito anche ai fini dell’art. 8 del D.Lgs. 122/2005, ove applicabile. Tizio sopporta anche le spese dell’atto, che restano distinte dal prezzo.")
        source("Normattiva · D.Lgs. 122/2005",
               "https://www.normattiva.it/eli/id/2005/07/06/005G0148/CONSOLIDATED", in: act)

        act.article(4, "Deposito condizionato e riduzione")
        act.paragraph("L’art. 1, commi 63 e 66, della legge 147/2013 consente il deposito sul conto dedicato. Le parti possono indicare la prestazione che rende esigibile l’importo e il modo di provarne l’esecuzione. Il saldo viene depositato oggi senza attribuirlo ad Alfa prima della verifica. Il capitolato e il verbale delimitano l’incarico di svincolo e impediscono che il notaio debba valutare da solo la conformità dei lavori.")
        act.paragraph("Il mancato risultato entro la data convenuta riduce il prezzo a euro 900.000 e dà luogo alla restituzione del deposito. La previsione riguarda un’obbligazione precisa e opera senza estendere il suo effetto a pretese estranee. La rinuncia preventiva e indiscriminata richiesta dalla traccia è incompatibile, per le fattispecie coperte, con gli artt. 33 e 36 del Codice del consumo, inclusa la tutela in caso di inadempimento, e incontra il limite dell’art. 1229 c.c. per dolo o colpa grave. La clausola sul prezzo conserva i rimedi inderogabili e considera la riduzione per evitare una duplicazione del medesimo ristoro.")
        source("Normattiva · Legge 147/2013, art. 1",
               "https://www.normattiva.it/eli/id/2013/12/27/13G00191/CONSOLIDATED/20210621", in: act)
        source("Normattiva · Codice del consumo, artt. 33–36",
               "https://www.normattiva.it/eli/id/2005/10/08/005G0232/CONSOLIDATED/20250521", in: act)

        act.article(5, "Regolamento predisposto dal costruttore")
        act.paragraph("L’art. 1123 c.c. ammette una diversa convenzione sul riparto delle spese. Una deroga richiede consenso negoziale di chi ne subisce gli effetti. Il costruttore originariamente unico proprietario può predisporre un regolamento contrattuale, ma la sua predisposizione o allegazione non prova da sola tale consenso. Occorre verificare titoli, adesioni, opponibilità, limiti inderogabili e trasparenza delle clausole.")
        act.paragraph("Una esenzione totale fino all’ultima vendita ha termine di fatto indeterminato e sposta i costi sui consumatori. È valutabile alla luce degli artt. 33–36 del Codice del consumo e delle regole sugli accordi condominiali. Un’eventuale deroga circoscritta a singole spese e tempo definito richiederebbe un assetto concretamente verificato. Il facsimile mantiene il riparto legale e conserva gli effetti dell’art. 63 disp. att. c.c. nei confronti del condominio.")
        source("Corte di cassazione · Rassegna civile 2022 sulle convenzioni di riparto",
               "https://www.cortedicassazione.it/resources/cms/documents/Rassegna_civile_anno_2022_VOLUME_I_1.pdf#page=368", in: act)

        act.article(6, "Edilizia, catasto e tutele dell’acquirente")
        act.paragraph("La planimetria in catasto documenta la rappresentazione catastale e non sana opere edilizie. La dichiarazione di conformità catastale e il controllo dell’intestazione seguono l’art. 29, comma 1-bis, della legge 52/1985. Titoli edilizi e loro riferibilità seguono la disciplina urbanistica, incluse le menzioni applicabili del D.P.R. 380/2001. La mera descrizione di una difformità come lieve non vale attestazione di tolleranza.")
        act.paragraph("Nel facsimile si ipotizza una verifica tecnica positiva e documentata ex art. 34-bis. Se tale verifica desse esito diverso, andrebbero valutati regolarizzazione, incidenza sulla commerciabilità, obblighi informativi e garanzie. L’urgenza non consente di rendere dichiarazioni inesatte. L’agibilità e l’APE sono oggetto di valutazioni distinte.")
        act.paragraph("Per l’integrale ristrutturazione si verificano titolo edilizio, stato delle opere al preliminare, definizione di immobile da costruire e presupposti temporali. Il facsimile esplicita l’ipotesi di applicazione del D.Lgs. 122/2005, incluso il regime di fideiussione e polizza decennale. Il definitivo presuppone che i documenti richiesti risultino effettivamente acquisiti e coerenti con il subentro di Tizio.")
        source("Normattiva · Testo unico dell’edilizia",
               "https://www.normattiva.it/eli/id/2001/10/20/001G0429/CONSOLIDATED/20241104", in: act)
        source("Normattiva · D.L. 78/2010, art. 19, conformità catastale",
               "https://www.normattiva.it/atto/caricaDettaglioAtto?atto.articolo.numero=19&atto.codiceRedazionale=010G0101&atto.dataPubblicazioneGazzetta=2010-05-31", in: act)
        source("Consiglio Nazionale del Notariato · Acquisto in costruzione",
               "https://www.notariato.it/it/guida/acquisto-in-costruzione/", in: act)
        source("Agenzia delle Entrate · Guida all’acquisto della casa",
               "https://www1.agenziaentrate.gov.it/web_app_entrate/guida_acquisto_casa.html", in: act)

        act.article(7, "Comunione legale e stabilità del titolo")
        act.paragraph("Nella comunione legale il consenso dell’altro coniuge è richiesto per gli atti eccedenti l’ordinaria amministrazione, secondo gli artt. 180 e 184 c.c. Per l’immobile l’alienazione con consenso mancante è annullabile su iniziativa del coniuge pretermesso. Vanno verificati la data della conoscenza, il limite annuale collegato alla trascrizione e l’eventuale proposizione tempestiva dell’azione. La data del contratto del 2024 non prova da sola la data della trascrizione.")
        act.paragraph("Si ipotizzano in questo svolgimento la trascrizione del titolo il 12 febbraio 2024 e l’assenza di azioni tempestive risultanti dagli accertamenti. Mevio convalida per quanto occorra esplicitando il vizio. Il suo intervento è prudenziale nel quadro assunto ed evita di trattare Mevia e Mevio come nuovi alienanti. Un giudizio o una formalità pregiudizievoli richiederebbero un diverso esame del titolo.")
        code(in: act)

        act.article(8, "Procura estera e parti necessarie")
        act.paragraph("La procura deve soddisfare la forma richiesta per l’atto da concludere, secondo l’art. 1392 c.c. e le regole applicabili alla rappresentanza volontaria, fra cui l’art. 60 della legge 218/1995. Si esaminano atto pubblico estero, originalità, traduzione conforme, poteri dell’amministratore e ampiezza della procura. Il procuratore deve poter consentire alla cessione, vendere le unità alle condizioni previste e assumere gli impegni inerenti a prezzo, accollo, lavori e deposito.")
        act.paragraph("Per il documento notarile della Cina continentale si verifica l’apostille secondo la Convenzione dell’Aja, applicabile nei rapporti con la Cina dal 7 novembre 2023, e la traduzione conforme. L’apostille riguarda la provenienza formale e non attribuisce poteri mancanti. Se i requisiti non risultassero provati, la procura non potrebbe essere utilizzata per il rogito nei termini ipotizzati.")
        act.paragraph("Nel rogito intervengono Alfa per Calpurnio, Caia come cedente, Tizio come cessionario e acquirente e Mevio nei limiti della convalida. La banca non deve intervenire nel semplice accollo interno ipotizzato. Tizietto rimane estraneo. La provenienza è trattata mediante il titolo di Alfa già esistente, quindi l’intervento di Mevia come alienante è superfluo in questo assetto.")
        source("Normattiva · Legge 218/1995, art. 60",
               "https://www.normattiva.it/eli/id/1995/06/03/095G0256/CONSOLIDATED", in: act)
        source("Ambasciata d’Italia a Pechino · Traduzione e apostille",
               "https://ambpechino.esteri.it/it/servizi-consolari-e-visti/servizi-per-il-cittadino-italiano/traduzione-e-apostille-dei-documenti/", in: act)

        return AdditionalSamples.finish(act, id: notesID,
                                        title: "Inter Vivos · 18 giugno 2026 · Motivazione", records: nil)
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
