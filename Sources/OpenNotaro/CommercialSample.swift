import AppKit

enum CommercialSample {
    static let deedID = UUID(uuidString: "42447089-c1a7-45bc-8ab3-bf1693b9eb88")!
    static let notesID = UUID(uuidString: "42447089-c1a7-45bc-8ab3-bf1693b9eb89")!
    private static let traceURL = "https://www.giustizia.it/cmsresources/cms/documents/400_notai12giu2024_traccia_commerciale_elaborato_estratto_1.pdf"

    static func deed() -> ActDocument {
        let act = FacsimileText()
        act.heading("FACSIMILE DIDATTICO", centered: true)
        act.heading("REPUBBLICA ITALIANA", centered: true)
        act.heading("ALFA S.R.L. IN LIQUIDAZIONE", centered: true)
        act.heading("VERBALE DI ASSEMBLEE TOTALITARIE", centered: true)
        act.write("\n")
        act.link("Repertorio e raccolta", type: .deedReference, section: "Ricevimento")
        act.write("\n\n")
        act.write("Il giorno ")
        act.link("Data in lettere", type: .deedDate, section: "Ricevimento")
        act.write(", presso il mio ufficio secondario in ")
        act.link("Ufficio secondario del notaio", type: .officeAddress, section: "Ricevimento")
        act.write(", avanti a me notaio dott. ")
        act.link("Nome del notaio", type: .notaryName, section: "Ricevimento")
        act.paragraph(", notaio in Roma iscritto al Distretto Notarile di Roma, Velletri e Civitavecchia, è comparso Caio Varenni, della cui identità personale sono certo, quale liquidatore unico di Alfa S.r.l. in liquidazione. Mi richiede di verbalizzare le riunioni indicate di seguito.")
        act.paragraph("Il facsimile assume il riscontro dei titoli e delle attestazioni identificati come A–F. I nomi completi, i riferimenti di fascicolo, le modalità statutarie di attuazione, i valori di stima e l’accordo sull’uscita sono integrati per l’esercizio.")
        act.write("\n")
        act.link("Intervenuti e qualità", type: .appearances, section: "Assemblea")
        act.write("\n")

        act.article(1, "Costituzione della prima assemblea")
        act.write("Alle ore nove e trenta Caio assume la presidenza nei modi previsti dallo statuto. La società ha sede in Roma, ")
        act.link("Indirizzo della sede originaria", type: .text, section: "Società", value: "via Tuscolana n. 1")
        act.write(", durata sino al ")
        act.link("Scadenza della società", type: .date, section: "Società", value: "31/12/2030")
        act.write(" e capitale, tuttora iscritto, di ")
        act.link("Capitale sociale", type: .amount, section: "Capitale", value: "120.000,00")
        act.paragraph(". Tizio, Caio e Mevio, tutti trentenni, sono intestatari di partecipazioni per euro 40.000,00 ciascuno.")
        act.paragraph("Tizio e Caio sono presenti in studio. Mevio è collegato con il mezzo audiovisivo previsto dallo statuto. Il presidente ne accerta identità e legittimazione, verifica che possa seguire, intervenire ed esaminare i documenti in tempo reale e dà atto che il collegamento è stabile. Flavia è presente in studio. Per la quota acquistata in comunione legale, i coniugi designano Mevio quale unico rappresentante comune, per quanto richiesto dall’art. 2468, quinto comma, c.c. La designazione risulta dal documento A. Flavia interviene anche per i profili patrimoniali propri e non esprime un voto separato.")
        act.paragraph("La riunione non è stata ritualmente convocata. È tuttavia rappresentato l’intero capitale, il liquidatore unico è presente e non risulta nominato un organo di controllo. Tutti dichiarano di avere ricevuto l’ordine del giorno e i documenti, accettano la sede della riunione e non si oppongono alla trattazione. Il presidente dichiara costituita l’assemblea totalitaria ai sensi dell’art. 2479-bis, ultimo comma, c.c. La presenza di Mevio è registrata anche se, per la mora, non gli è attribuito voto deliberativo.")
        act.article(2, "Dichiarazione di recesso e stato dei conferimenti")
        act.paragraph("La PEC del 15 aprile 2024 invoca soltanto difficoltà finanziarie personali. Il presidente dà atto che lo statuto non contempla tale causa, che la società è a tempo determinato e che non emerge una causa legale di recesso allora esercitabile. Il rapporto sociale è pertanto proseguito. Mevio, interpellato, conferma che la PEC non indicava alcuna diversa causa.")
        act.write("Tizio e Caio hanno liberato integralmente le rispettive quote. Mevio ha versato euro 10.000,00, pari al venticinque per cento del sottoscritto. A seguito della diffida del 2 maggio 2024 e dell’inutile decorso del termine di trenta giorni, residuano ")
        act.link("Conferimento ancora dovuto", type: .amount, section: "Uscita di Mevio", value: "30.000,00")
        act.paragraph(". Sono stati verificati esigibilità, ricezione e contenuto della diffida. Mevio riconosce di non aver pagato. Oggi si decide sulla distinta causa statutaria di concorrenza. La procedura di vendita in danno dell’art. 2466 c.c. non viene dichiarata esaurita.")
        act.article(3, "Deliberazione di esclusione per giusta causa")
        act.paragraph("Il presidente richiama la clausola statutaria vigente prima dei fatti, secondo cui costituisce giusta causa di esclusione l’esercizio continuativo in proprio di un’impresa che offra alla stessa clientela e nello stesso mercato i servizi oggetto dell’attività sociale. Nel fascicolo didattico la clausola attribuisce la decisione all’assemblea e ne prevede l’efficacia dopo la comunicazione all’interessato e il perfezionamento del rimborso mediante acquisto da parte di altri soci.")
        act.paragraph("La relazione B documenta servizi di manutenzione e assistenza di apparati di stampa offerti stabilmente da Mevio, anche dopo la contestazione, a clienti di Alfa e nella stessa area di mercato. Il presidente gli dà la parola. Mevio dichiara di aver ricevuto la contestazione e i documenti, riconosce la prosecuzione dell’attività descritta e rende le proprie osservazioni sulle conseguenze economiche. L’assemblea valuta documenti, durata e incidenza dell’attività sul rapporto fiduciario.")
        act.paragraph("Tizio e Caio, titolari in totale di euro 80.000,00 di capitale, votano a favore. La quota di Mevio è rappresentata alla riunione e il presidente la tiene fuori dal voto per la mora. Non si registrano altri voti. Con la maggioranza richiesta anche computando l’intero capitale come denominatore, l’assemblea delibera l’esclusione di Mevio per la causa statutaria accertata, ai sensi dell’art. 2473-bis c.c. Caio provvede alla comunicazione della decisione e all’attuazione dell’acquisto indicato di seguito.")
        act.article(4, "Valore, pagamento e accordo con gli interessati")
        act.write("Il prospetto C, redatto alla data dell’esclusione, stima il patrimonio netto effettivo in ")
        act.link("Patrimonio netto effettivo stimato", type: .amount, section: "Valutazione", value: "1.120.000,00")
        act.paragraph(". La cifra comprende la copertura delle perdite con l’apporto di Tizio e l’acquisto della villa per legato. Il credito di euro 30.000,00 per il conferimento ancora dovuto è computato una volta, in quanto l’accordo ne assicura il pagamento in sede di esecuzione. Si assume che dalla stima non emergano altre rettifiche nette.")
        act.write("Il valore lordo del terzo di capitale è ")
        act.link("Valore lordo della quota", type: .amount, section: "Valutazione", value: "373.333,33")
        act.write(". Mediante l’acquisto previsto dall’accordo D, Tizio e Caio versano in totale euro 30.000,00 direttamente alla società, per conto di Mevio e a liberazione del conferimento, e ")
        act.link("Saldo complessivo ai coniugi", type: .amount, section: "Valutazione", value: "343.333,33")
        act.paragraph(" a Mevio e Flavia secondo le istruzioni congiunte dei coniugi. Il pagamento a favore di Alfa è parte del valore lordo, senza duplicazione. Nessuna somma viene addebitata o anticipata dalla società per l’acquisto.")
        act.paragraph("Tizio e Caio acquistano ciascuno metà della partecipazione uscente e sostengono rispettivamente euro 186.666,67 ed euro 186.666,66. Nell’accordo D la società e gli interessati riconoscono i conteggi e, a fronte di reciproche concessioni sui tempi di pagamento, sulla stima e sulle pretese contestate relative all’uscita, transigono le pretese disponibili specificamente individuate. Il conferimento dovuto è pagato per intero. Restano salve la disciplina delle cause di invalidità e la tutela dei terzi.")
        act.paragraph("L’assemblea approva l’attuazione nei termini economici appena indicati e incarica Caio di conferire una procura speciale a un professionista indipendente, con contenuto predeterminato, per la sottoscrizione dell’accordo in nome di Alfa. Caio e Tizio intervengono nell’acquisto in proprio. La società non sostiene il prezzo e conserva il diritto di ricevere integralmente il conferimento.")
        act.paragraph("L’accordo e il titolo attuativo sono documentati separatamente in forma idonea al deposito. Flavia sottoscrive personalmente per i propri diritti e, per Mevio, in forza di procura speciale autentica verificata nel fascicolo dimostrativo. La videoconferenza di Mevio è usata per l’intervento assembleare. Nessuna dichiarazione inserita in questo verbale sostituisce le sottoscrizioni del negozio di acquisto.")
        act.paragraph("Alle ore undici si chiude la prima riunione. Caio dà esecuzione alla decisione secondo lo statuto. Nel fascicolo didattico risultano la consegna della comunicazione ai coniugi, il perfezionamento del titolo attuativo, le quietanze e la ricevuta del deposito ex art. 2470 c.c. La seconda riunione si apre solo dopo tali riscontri.")
        act.article(5, "Costituzione della seconda assemblea")
        act.paragraph("Alle ore quindici, nello stesso ufficio, Caio assume la presidenza di una seconda assemblea. Constatati gli adempimenti descritti, risultano legittimati Tizio e Caio, ciascuno titolare di una partecipazione di euro 60.000,00 interamente liberata. Essi rappresentano il cento per cento del capitale, sono informati e non si oppongono alla trattazione. Caio è tuttora liquidatore unico. Non vi è organo di controllo nominato. Il presidente dichiara costituita l’assemblea in forma totalitaria.")
        act.article(6, "Ripianamento delle perdite e conferma del capitale")
        act.paragraph("Caio presenta la situazione patrimoniale E. Le perdite di euro 120.000,00 hanno interamente assorbito il patrimonio netto originario. Il versamento a fondo perduto di pari importo eseguito da Tizio il 1° ottobre 2024 è stato incassato e non è rimborsabile. La situazione verificata non evidenzia perdite ulteriori. Il capitale nominale di euro 120.000,00 non è stato formalmente ridotto.")
        act.paragraph("Tullia, vedova e madre dei gemelli Tizio e Caio, è deceduta il 15 ottobre 2024. Assumendo una massa netta di euro 3.000.000,00 e che siano gli unici legittimari, i beni ereditari attribuiti pro indiviso per euro 2.000.000,00 coprono le rispettive riserve. La villa in Roma, di valore stimato pari a euro 1.000.000,00, è stata legata ad Alfa. Si dà atto dell’acquisto all’apertura della successione e degli accertamenti sui documenti testamentari, sul possesso e sulla pubblicità immobiliare, come dal fascicolo F.")
        act.link("Villa oggetto del legato", type: .properties, section: "Patrimonio sociale")
        act.write("\n")
        act.paragraph("L’assemblea, con il voto favorevole di entrambi i soci, approva l’impiego dell’apporto del 1° ottobre a integrale copertura delle perdite e prende atto del ripristino patrimoniale del capitale iscritto. Restano ferme le due partecipazioni nominali di euro 60.000,00 ciascuna. Non si procede a un aumento di capitale e non si attribuiscono a Tizio nuove partecipazioni per il suo apporto. La villa resta nel patrimonio sociale.")
        act.article(7, "Revoca dello stato di liquidazione")
        act.paragraph("Preso atto del venir meno della causa di scioglimento per perdita del capitale, dell’assenza di altre cause e della mancata distribuzione dell’attivo, l’assemblea, all’unanimità, revoca lo stato di liquidazione ai sensi dell’art. 2487-ter c.c.")
        act.paragraph("La revoca è depositata per l’iscrizione. Essa ha effetto dopo sessanta giorni dall’iscrizione, secondo la tutela dei creditori prevista dalla legge, salvo il loro consenso o il pagamento dei creditori che non consentano, nei casi di legge. In presenza di opposizione si procede secondo il rinvio all’art. 2445 c.c. Caio resta liquidatore sino all’efficacia della revoca e cura le relative formalità.")
        act.article(8, "Nomina dell’organo amministrativo")
        act.paragraph("Con effetto dalla revoca della liquidazione, l’assemblea nomina all’unanimità un consiglio di amministrazione di due componenti, Tizio e Caio, sino all’approvazione del bilancio del terzo esercizio del mandato. Tizio assume la presidenza ai sensi dello statuto. I nominati accettano e dichiarano l’assenza di cause di ineleggibilità e interdizioni applicabili. Al consiglio spettano i poteri previsti dalla legge e dallo statuto. La consegna dalla liquidazione si compirà quando la revoca avrà effetto.")
        act.article(9, "Trasferimento della sede")
        act.write("L’assemblea delibera all’unanimità il trasferimento della sede sociale da Roma al Comune di Velletri, con indirizzo in ")
        act.link("Nuovo indirizzo sociale", type: .text, section: "Società", value: "Viale Francia n. 4")
        act.paragraph(". Lo statuto indica il Comune di Velletri e l’indirizzo è comunicato al Registro delle imprese. La modifica ha effetto con l’iscrizione richiesta dalla legge.")
        act.article(10, "Partecipazioni temporanee per futuri soci")
        act.paragraph("L’assemblea adotta all’unanimità la seguente clausola per i futuri ingressi. Al nuovo socio che non sia coniuge né parente o affine in linea retta entro il secondo grado di almeno uno tra Tizio e Caio può essere attribuita, con la sua adesione espressa al momento dell’ingresso, una partecipazione a termine di tre anni. Non è ammessa l’emissione se la scadenza oltrepassa la durata della società, salvo sua previa proroga. La clausola non converte le partecipazioni attuali e non dispone alcuna emissione odierna.")
        act.paragraph("Durante il triennio il socio partecipa agli utili effettivamente distribuibili e deliberati secondo lo statuto. Conserva il voto, l’informazione, il controllo e le altre prerogative garantite dalla legge. Restano salve le cause legali di recesso e le regole del capitale e della liquidazione. Il termine esatto e la quota di capitale sottoscritta sono indicati nel titolo di ingresso.")
        act.paragraph("Alla scadenza, predeterminata e indipendente da una scelta discrezionale altrui, la partecipazione si estingue e le partecipazioni degli altri soci si accrescono proporzionalmente, con i conseguenti aggiornamenti pubblicitari. L’emissione deve lasciare almeno una partecipazione ordinaria. Al socio uscente spetta un importo non superiore alla misura nominale della partecipazione e comunque non superiore al suo valore effettivo, se inferiore. La previsione non garantisce il recupero del conferimento in caso di perdite.")
        act.paragraph("Il rimborso a carico della società avviene solo nei limiti in cui sia consentita una distribuzione. Se le risorse disponibili non bastano, gli amministratori sottopongono ai soci le modalità ammesse, incluse le procedure di tutela dei creditori se si propone una riduzione reale del capitale. La società non acquista proprie partecipazioni e la scadenza non autorizza distribuzioni in violazione di legge.")
        act.article(11, "Divieto temporaneo di cedere le partecipazioni")
        act.paragraph("Per stabilizzare la compagine dopo la riattivazione, l’assemblea delibera all’unanimità che le partecipazioni non possano essere trasferite volontariamente tra vivi sino al 20 novembre 2027, data corrispondente al compimento del triennio dalla data di questo verbale. Il divieto opera dall’iscrizione della modifica statutaria. Restano salvi la successione per causa di morte, gli atti imposti dalla legge e ogni diritto inderogabile di recesso. L’acquisto già attuato per l’uscita di Mevio precede l’efficacia di questa previsione.")
        act.article(12, "Deposito, allegati e chiusura")
        act.paragraph("Il liquidatore provvede agli adempimenti di competenza, al deposito delle deliberazioni e del testo aggiornato dello statuto. Dopo l’efficacia della revoca gli amministratori curano la pubblicità delle nomine e gli adempimenti conseguenti. Sono richiamati nel fascicolo simulato A, legittimazione e designazione del rappresentante, B, contestazione e relazione, C, stima, D, procura, accordo, titolo e quietanze, E, situazione patrimoniale, e F, documentazione successoria, immobiliare e statutaria. I riferimenti individuano documenti ipotizzati nell’esercizio.")
        act.paragraph("Alle ore sedici e trenta il presidente dichiara chiusa la riunione. Io notaio ho dato lettura del verbale a Caio, che lo approva. La sottoscrizione del comparente e quella del notaio sono indicate ai soli fini della simulazione.")
        return AdditionalSamples.finish(act, id: deedID, title: "Alfa S.r.l. · Verbale d’assemblea", records: records())
    }

    private static func records() -> NotarialRecords {
        let caio = AdditionalSamples.person(
            "Caio", "Varenni", .male, birth: "08/02/1994", street: "via dei Compassi", civic: "42",
            status: "celibe", profession: "imprenditore", role: .interveningParty,
            detail: "socio, liquidatore unico e presidente delle assemblee")
        let tizio = AdditionalSamples.person(
            "Tizio", "Varenni", .male, birth: "08/02/1994", street: "via della Minuta", civic: "15",
            status: "celibe", profession: "imprenditore", role: .interveningParty,
            detail: "socio ed ex amministratore unico")
        var mevio = AdditionalSamples.person(
            "Mevio", "Dalmari", .male, birth: "15/05/1994", street: "via dei Quaderni", civic: "7",
            status: "coniugato con Flavia", profession: "imprenditore", role: .interveningParty,
            detail: "socio collegato in videoconferenza nella prima riunione")
        mevio.maritalRegime = "comunione legale dei beni"
        var flavia = AdditionalSamples.person(
            "Flavia", "Sereni", .female, birth: "17/06/1993", street: "via dei Quaderni", civic: "7",
            status: "coniugata con Mevio", profession: "consulente", role: .spouse,
            detail: "coniuge interveniente per i profili patrimoniali della quota")
        flavia.maritalRegime = "comunione legale dei beni"
        let villa = RealProperty(description: "Villa di Roma acquisita per legato da Tullia",
            location: AdditionalSamples.address("via delle Tavole", "32"), floor: "terra e primo",
            unit: "unico", cadastralTown: "Roma", cadastralCode: "H501", sheet: "498", parcel: "573",
            subaltern: "1", category: "A/7", grade: "3", consistency: "9 vani", surface: "238 m²",
            cadastralIncome: "1.546,80", right: "piena proprietà", share: "1/1", boundaries: "via delle Tavole e proprietà confinanti")
        var details = AdditionalSamples.details("20/11/2024", repertoire: "DEMO-COMM-241120")
        details.office = CivicAddress(street: "Corso Italia", number: "1", town: "Latina", province: "LT")
        return NotarialRecords(details: details, participants: [caio, tizio, mevio, flavia], properties: [villa])
    }

    static func notes() -> ActDocument {
        let act = FacsimileText()
        act.heading("TRACCIA COMMERCIALE · 20 NOVEMBRE 2024", centered: true)
        act.heading("MOTIVAZIONE E ISTITUTI", centered: true)
        act.paragraph("Svolgimento didattico del tema B estratto. La traccia lascia aperti lo statuto di dettaglio, la prova degli atti concorrenti, la volontà dei coniugi sull’accordo e i valori effettivi. Il facsimile dichiara le ipotesi necessarie per mostrare un’uscita definita e una successiva assemblea con la nuova compagine. Le ipotesi non sono fatti attestati dalla traccia.")
        source("Ministero della Giustizia · Tema B estratto il 20 novembre 2024", traceURL, in: act)

        act.article(1, "Notaio, luogo e assemblea totalitaria")
        act.paragraph("Si assume la regolare istituzione dell’ufficio secondario di Latina. La competenza territoriale del notaio di Roma si verifica secondo l’art. 26 della legge notarile. La sede dell’assemblea è questione distinta dalla sede e dalla competenza del notaio. In difetto di convocazione l’art. 2479-bis, ultimo comma, c.c. richiede la partecipazione dell’intero capitale, la presenza o informazione di tutti gli amministratori e sindaci e l’assenza di opposizioni alla trattazione.")
        act.paragraph("La presenza del liquidatore unico rileva in funzione dell’assetto in liquidazione. Non si presume l’esistenza di un organo di controllo non indicato. L’assemblea totalitaria, con consenso al luogo, può tenersi fuori dalla sede sociale secondo la Massima Milano n. 141. Il mezzo audiovisivo previsto dallo statuto permette l’intervento di Mevio se identità, legittimazione, circolazione dei documenti e partecipazione in tempo reale sono effettivamente assicurate.")
        act.paragraph("L’irregolarità della convocazione non si sana con il solo voto favorevole dei due soci. Se la connessione non permette l’intervento o manca una condizione della totalitarietà, il notaio non presuppone che la riunione sia validamente costituita. Le due assemblee dello stesso giorno rispondono a due distinte verifiche dei presenti e dei poteri.")
        source("Normattiva · Legge notarile, art. 26",
               "https://www.normattiva.it/eli/stato/LEGGE/1913/02/16/89/CONSOLIDATED", in: act)
        source("Consiglio Notarile di Milano · Assemblea totalitaria fuori sede, Massima n. 141",
               "https://www.consiglionotarilemilano.it/massime-commissione-societa/141/", in: act)
        source("Consiglio Notarile di Milano · Intervento a distanza",
               "https://www.consiglionotarilemilano.it/massime-commissione-societa/187/", in: act)

        act.article(2, "Recesso e permanenza di Mevio come socio")
        act.paragraph("Nella S.r.l. l’art. 2473 c.c. lascia spazio a cause e modalità statutarie, nel rispetto delle cause legali inderogabili. Vanno distinte le cause legate al mancato consenso a specifiche decisioni, il diritto previsto per la società a tempo indeterminato e le cause particolari risultanti da altre norme. Per il tempo indeterminato opera il preavviso di almeno centottanta giorni e lo statuto può elevarlo fino a un anno. L’esercizio va riferito a un fatto legittimante, comunicato nelle forme e nei termini applicabili.")
        act.paragraph("Alfa dura sino al 31 dicembre 2030. Le difficoltà economiche personali del socio, in assenza di una previsione statutaria o di una causa legale, non legittimano il recesso. La PEC è un mezzo di comunicazione e non crea una causa. Ne segue che la diffida del 2 maggio può riferirsi a un rapporto ancora in corso e che il conferimento sottoscritto rimane dovuto. Lo stato di liquidazione sopravvenuto non rende efficace la dichiarazione di aprile.")
        act.paragraph("Il recesso efficace dà luogo al rimborso in proporzione al patrimonio sociale, determinato tenendo conto del valore di mercato al momento indicato dall’art. 2473. In caso di disaccordo interviene l’esperto nominato dal tribunale con relazione giurata. La norma disciplina i centottanta giorni dal ricevimento della comunicazione e l’ordine dei mezzi per il rimborso. La società può impedire il recesso nelle ipotesi previste dalla legge, tra cui la revoca della deliberazione che lo ha legittimato. La revoca dello stato di liquidazione è a sua volta causa legale per il socio che non abbia consentito.")
        source("Consiglio Notarile di Milano · Cause convenzionali di recesso",
               "https://www.consiglionotarilemilano.it/massime-commissione-societa/74/", in: act)

        act.article(3, "Mora nel conferimento e procedimento dell’art. 2466 c.c.")
        act.paragraph("Il debito è di euro 30.000,00, pari al capitale sottoscritto da Mevio meno il quarto già versato. Si verificano esigibilità, diffida valida e decorso del termine di trenta giorni. Il mancato pagamento non estingue automaticamente la partecipazione. L’organo gestorio può agire per ottenere il conferimento oppure seguire la procedura di vendita agli altri soci in proporzione, a rischio e pericolo del moroso e secondo il valore risultante dall’ultimo bilancio approvato. In mancanza di offerte può esservi vendita all’incanto se lo statuto la consente.")
        act.paragraph("Se la vendita non può avere luogo per mancanza di compratori, la legge prevede l’esclusione da parte dell’organo competente, il trattenimento delle somme riscosse e la corrispondente riduzione del capitale. Il meccanismo è diverso dalla liquidazione della quota per giusta causa. La diffida, pur incontestata, non dimostra l’esito di questi passaggi. In liquidazione va verificata l’attribuzione dei relativi poteri al liquidatore.")
        act.paragraph("L’art. 2466, quarto comma, esclude il voto del socio moroso nelle decisioni. Cass. n. 1185/2020 distingue questo limite dalla permanenza del diritto di controllo finché il socio rimane tale. Nella discussione sull’esatta portata del diritto di intervento si adotta la soluzione prudente di far partecipare Mevio, sentirlo e rappresentare tutta la quota, senza computarne un voto favorevole. I due voti validi raggiungono il quorum anche assumendo come base l’intero capitale.")
        source("Corte di cassazione · Rassegna civile e Cass. n. 1185/2020",
               "https://www.cortedicassazione.it/resources/cms/documents/rassegna_civile_2020_vol_II.pdf#page=47", in: act)

        act.article(4, "Giusta causa, procedimento statutario e coniuge")
        act.paragraph("Per l’art. 2473-bis c.c. occorrono una fattispecie statutaria specifica e una giusta causa effettivamente integrata. Un generico richiamo alla concorrenza non basta a identificare la condotta senza esaminare clausola, oggetto e mercato. Si ipotizzano per l’esercizio una disposizione anteriore e sufficientemente determinata, condotte attuali documentate, preventiva contestazione e possibilità di difesa. Si seguono le regole statutarie su organo, quorum, comunicazione ed efficacia. La delibera resta soggetta ai rimedi applicabili, incluso l’art. 2479-ter c.c.")
        act.paragraph("La partecipazione sottoscritta durante la comunione legale è trattata, in assenza di elementi di personalità dell’acquisto, secondo l’art. 177, lett. a), c.c. La contitolarità patrimoniale, l’intestazione risultante dal Registro e la legittimazione a esercitare i diritti sociali vanno distinti. Se si applica l’art. 2468, quinto comma, la quota ha un rappresentante comune, senza duplicazione del voto. La designazione di Mevio e la presenza di Flavia coprono la questione di legittimazione senza attribuirle un voto autonomo. Flavia prende parte al distinto accordo patrimoniale anche per i diritti propri.")
        act.paragraph("L’esclusione per giusta causa rinvia al regime di liquidazione dell’art. 2473, con esclusione del rimborso mediante riduzione del capitale. Si verifica, prima di dare attuazione, che l’uscita sia finanziabile mediante acquisto da parte di soci o di un terzo, o con riserve disponibili nei limiti consentiti. Se non vi è un mezzo lecito e praticabile, l’efficacia dell’esclusione va riesaminata. Nel facsimile si adotta l’acquisto interamente finanziato da Tizio e Caio, senza coinvolgere risorse sociali né violare l’art. 2474 c.c.")
        source("Giurisprudenza delle imprese · Distinzione tra morosità e specifiche cause statutarie",
               "https://giurisprudenzadelleimprese.it/sentenza/illegittima-esclusione-del-socio-di-s-r-l-estraneo-alla-ricapitalizzazione-evitata-con-rinuncia-ai-crediti/", in: act)

        act.article(5, "Valore della quota ed efficacia dell’accordo")
        act.paragraph("La soglia nominale di euro 40.000,00 non rappresenta il valore di mercato della quota. Il prospetto simulato parte da un patrimonio netto azzerato, aggiunge l’apporto netto di euro 120.000,00 e il valore recuperabile della villa di euro 1.000.000,00. A fronte di reali rettifiche per passività, imposte, rischio d’incasso, oneri sull’immobile o altre componenti, il risultato cambierebbe. Il credito residuo è già incluso nella situazione di partenza e non va aggiunto una seconda volta.")
        act.paragraph("In questo scenario un terzo di euro 1.120.000,00 dà euro 373.333,33 arrotondati. La destinazione di euro 30.000,00 alla società, per conto di Mevio, lascia euro 343.333,33 da corrispondere ai coniugi. Il pagamento del conferimento sostituisce un credito iscritto con denaro e non incrementa nuovamente il patrimonio netto. Si distingue questo schema di pagamento da una compensazione fra società e soci acquirenti, che non presenterebbe automaticamente la necessaria reciprocità dei crediti.")
        act.paragraph("L’assemblea può approvare una stima e un programma di attuazione. Non può rendere unilateralmente incontestabile il diritto patrimoniale del socio escluso. In caso di dissenso si ricorre al procedimento di stima previsto dall’art. 2473. Un accordo transattivo con reciproche concessioni, ex artt. 1965 ss. c.c., è possibile su diritti disponibili già individuati. Va concluso anche con il coniuge quando rilevano i suoi diritti. La relativa certezza obbligatoria non elimina i rimedi per invalidità o i diritti dei terzi. Caio è anche acquirente e l’accordo è eseguito per Alfa da un rappresentante indipendente con poteri limitati, previa verifica del conflitto di interessi e senza sacrificare il credito sociale da conferimento.")
        act.paragraph("Il verbale dà atto del distinto negozio in forma idonea e della procura autentica usata da Flavia. La videoconferenza assembleare, da sola, non equivale alla sottoscrizione del trasferimento. La seconda assemblea è ricevuta se risulta perfezionata l’attuazione dell’uscita e documentato il deposito del titolo ex art. 2470 c.c. Se questi presupposti mancano, si rinvia la seconda assemblea e non si presume l’assenza di Mevio dalla nuova compagine.")
        code(in: act)

        act.article(6, "Apporto a fondo perduto e legato alla società")
        act.paragraph("La copertura della perdita va distinta dalla ricostituzione nominale. L’apporto a fondo perduto non attribuisce al versante nuove quote né un credito di restituzione durante la vita sociale. Il suo impiego a copertura si riscontra nelle scritture e nella situazione patrimoniale. Poiché nel caso assunto il capitale iscritto non è stato ridotto, la copertura integrale consente il ripristino senza aumento. Se fosse già stata iscritta una riduzione, occorrerebbe la diversa operazione necessaria per tornare alla cifra originaria.")
        act.paragraph("Per la successione di Tullia, il legato di specie si acquista di diritto alla morte, salva rinuncia, ai sensi dell’art. 649 c.c. Si verificano testamento, titolarità, richiesta del possesso agli onerati e trascrizione ex art. 2648. La società in liquidazione conserva soggettività giuridica. Nello scenario la massa è netta, non vi sono altre liberalità rilevanti e la riserva dei due figli ex artt. 537 e 556 c.c. è complessivamente di due terzi. Il legato rientra quindi nella disponibile. Il valore della villa non equivale da solo a denaro o riserva liberamente distribuibile.")
        source("Organismo Italiano di Contabilità · OIC 28, apporti a copertura delle perdite",
               "https://www.fondazioneoic.eu/wp-content/uploads/2011/02/2019-01-OIC-28-Patrimonio-netto.pdf", in: act)
        source("Organismo Italiano di Contabilità · OIC 16, beni acquisiti a titolo gratuito",
               "https://www.fondazioneoic.eu/wp-content/uploads/2024/11/2019-01-OIC-16-Immobilizzazioni-materiali.pdf", in: act)

        act.article(7, "Revoca, efficacia differita e sede")
        act.paragraph("L’art. 2487-ter c.c. richiede la preventiva eliminazione della causa di scioglimento e le maggioranze per le modifiche statutarie. La revoca è iscrivibile ma, di regola, non ha effetto prima del decorso di sessanta giorni dall’iscrizione. Il consenso o il pagamento dei creditori rilevanti possono consentire l’efficacia anticipata nei casi di legge. In caso di opposizione si applica il richiamo all’art. 2445 c.c. La mancata distribuzione dell’attivo rende l’operazione coerente con la prosecuzione e non sostituisce le verifiche di legge.")
        act.paragraph("Tizio e Caio votano dopo la conclusione dell’uscita nel caso costruito e consentono entrambi alla revoca. Non si usa il voto sulla revoca per sopprimere un eventuale recesso del socio non consenziente. Liquidatore e amministratori hanno mandati distinti nel tempo. La nomina è deliberata con decorrenza dall’efficacia della revoca, mentre la modifica del Comune della sede segue gli effetti pubblicitari degli artt. 2480 e 2436 c.c. Il trasferimento nazionale, di per sé, non è il trasferimento all’estero rilevante per l’art. 2473.")
        source("Consiglio Notarile di Milano · Deposito di atti con effetti differiti",
               "https://www.consiglionotarilemilano.it/massime-registro-imprese/i-06/", in: act)

        act.article(8, "Limiti alla circolazione delle quote")
        act.paragraph("L’art. 2469 c.c. pone la libera circolazione come regola dispositiva. Lo statuto può prevedere intrasferibilità, prelazione, gradimento o limitazioni relative a soggetti, atti o durata. Vanno distinti il divieto assoluto, il gradimento mero e i limiti che in concreto impediscono la trasmissione per causa di morte. Per le ipotesi previste dalla legge opera la tutela di uscita e il suo differimento convenzionale è disciplinato dal secondo comma. La prelazione o una limitazione parziale effettiva non equivalgono sempre a un divieto assoluto.")
        act.paragraph("Il vincolo proposto ha una scadenza certa e lascia un intervallo di circolazione prima del termine sociale del 2030. Nella lettura del Consiglio Notarile di Milano n. 152 il limite di due anni riguarda il differimento del recesso nei casi disciplinati dalla norma, mentre un divieto realmente temporaneo anche più lungo può essere ammissibile secondo un diverso inquadramento. Il facsimile conserva espressamente i diritti inderogabili di uscita, limita il divieto alle cessioni volontarie tra vivi e non prolunga il vincolo in ragione dell’iscrizione tardiva.")
        source("Consiglio Notarile di Milano · Divieto temporaneo di trasferimento, Massima n. 152",
               "https://www.consiglionotarilemilano.it/massime-commissione-societa/152/", in: act)
        source("Consiglio Notarile di Milano · Intrasferibilità parziale, Massima n. 201",
               "https://www.consiglionotarilemilano.it/massime-commissione-societa/201-clausole-statutarie-di-intrasferibilita-parziale-delle-azioni-o-quote-artt-2355-bis-e-2469-c-c/", in: act)

        act.article(9, "Partecipazioni sociali a tempo")
        act.paragraph("La temporaneità può essere attribuita alla partecipazione fin dall’origine mediante un termine finale o un evento oggettivo non meramente potestativo. Va distinta dal recesso, che è un atto del socio, e dal riscatto o dall’esclusione, nei quali il socio può subire una decisione altrui. L’ingresso volontario con condizioni economiche note e la scadenza certa costituiscono la base degli orientamenti favorevoli di Firenze n. 66 e Milano n. 190. Sono essenziali la determinabilità dei destinatari, l’adesione al momento dell’ingresso e il coordinamento con la durata della società.")
        act.paragraph("La richiesta di attribuire soltanto utili e di azzerare tutti i diritti amministrativi non viene recepita integralmente. Nella S.r.l. ordinaria si coordinano artt. 2468, 2476 e 2479 c.c. Una eventuale categoria speciale con voto ridotto o assente presuppone l’applicabilità di una disciplina specifica, ad esempio per le S.r.l. PMI ex art. 26 del D.L. 179/2012. La traccia non documenta quei requisiti. Anche in quel contesto occorre valutare le tutele informative e di controllo. Nel facsimile il nuovo socio ha pertanto le prerogative legali oltre agli utili distribuiti.")
        act.paragraph("Gli orientamenti sulle quote auto-estinguibili ammettono criteri di liquidazione determinati al momento dell’ingresso, anche differenti dal valore di recesso legale. Un riferimento al nominale è compatibile con questa logica se inserito in una genuina partecipazione a termine e coordinato con il rischio dell’investimento, l’art. 2265 c.c. e la tutela del capitale. Il facsimile usa il nominale come tetto e preserva l’incidenza delle perdite. La scadenza non trasforma l’investimento in un credito garantito.")
        act.paragraph("L’accrescimento delle partecipazioni residue e il pagamento sono due piani distinti. Qualora la società liquidi la partecipazione, valgono i limiti alle distribuzioni e, se si rende necessaria una riduzione reale, la tutela dei creditori. Lo statuto deve disciplinare anche gli effetti della liquidazione anticipata della società, i diritti legali di uscita e il caso in cui non vi siano risorse distribuibili. Il facsimile riserva questi controlli all’atto di emissione e all’attuazione della clausola.")
        source("Consiglio Notarile di Firenze · Partecipazioni a tempo, Orientamento n. 66",
               "https://www.consiglionotarilefirenze.it/index.php/orientamenti/societa-di-capitali/azioni-e-quote.html", in: act)
        source("Consiglio Notarile di Milano · Quote auto-estinguibili, Massima n. 190",
               "https://www.consiglionotarilemilano.it/massime-commissione-societa/190/", in: act)
        source("Consiglio Notarile di Milano · Quote a voto ridotto o maggiorato nelle S.r.l. PMI, Massima n. 174",
               "https://www.consiglionotarilemilano.it/massime-commissione-societa/174/", in: act)
        code(in: act)

        return AdditionalSamples.finish(act, id: notesID, title: "Alfa S.r.l. · Motivazione", records: nil)
    }

    private static func code(in act: FacsimileText) {
        source("Normattiva · Codice civile",
               "https://www.normattiva.it/eli/id/1942/04/04/042U0262/CONSOLIDATED/20241120", in: act)
    }

    private static func source(_ label: String, _ url: String, in act: FacsimileText) {
        var attributes = Sample.attributes(.protocolSheet, size: 10)
        attributes[.link] = URL(string: url)
        act.text.append(NSAttributedString(string: label + "\n", attributes: attributes))
    }
}
