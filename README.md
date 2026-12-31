# OpenNotaro per Mac

App nativa per la redazione di atti. Il progetto usa Swift, SwiftUI e AppKit con TextKit per la videoscrittura. La raccolta include esempi compilati, tra cui una compravendita articolata a Caprauna con dati fittizi.

## Versioni desktop

La versione nativa per macOS richiede macOS 14 o successivo. Le build macOS per Apple Silicon e Intel, l’installer Windows x64 e l’AppImage Linux x64 vengono prodotti dal workflow **Build e release**. I pacchetti verificati sono disponibili dalla pagina [GitHub Releases](https://github.com/yorivelsoftware/OpenNotaro/releases).

L’edizione Windows e Linux usa lo stesso motore Swift per testo, modelli e controlli. Ha una propria interfaccia Electron con compilazione per sezioni, schede, clausole, correzioni locali, autosalvataggio ed esportazione PDF e DOCX. Usa un archivio locale distinto e l’anteprima di stampa su A4. Le funzionalità dell’editor nativo Mac, come la videoscrittura impaginata su foglio protocollo e la modifica dei modelli, sono disponibili nell’edizione macOS.

Per compilare l’edizione desktop servono Node.js 24 e Swift. Da `Portable` esegui `npm ci`, `npm run engine` e `npm test`. Per avviare l’app usa `npm start`. Per creare il pacchetto sulla piattaforma di destinazione usa `npm run dist -- --win --x64` o `npm run dist -- --linux --x64`.

## Avvio

Apri [OpenNotaro.app](dist/OpenNotaro.app) nel Finder. Questa build è per il Mac su cui viene compilata e richiede macOS 14 o successivo. Per ricompilare con Xcode o i Command Line Tools esegui `./scripts/build-app.sh`. Le verifiche di integrazione si eseguono con `./scripts/build-app.sh --check`.

## Redigere atti e creare modelli

- Da **Inserisci → Articolo** puoi introdurre un titolo numerato. **Richiamo** inserisce un riferimento che segue la numerazione dell’articolo. Puoi collegare i titoli esistenti o spostare un articolo dal menu contestuale dell’indice.
- A inizio paragrafo digita **/** seguito dal nome di una clausola. Usa le frecce e Invio per sceglierla oppure Esc per chiudere. Se salvi dalla selezione una clausola con variabili intere, i campi vengono collegati ai dati dell’atto in cui la inserisci.
- Fai doppio clic in fondo al foglio o scegli **Inserisci → Piè di pagina** per cambiare il testo ripetuto, l’allineamento e il numero di partenza. **Aggiungi numero** e **Aggiungi totale** inseriscono i campi automatici nel piè di pagina. Il totale indica il numero di fogli dell’atto.
- **Inserisci → Numero nel testo** inserisce un campo che segue il foglio in cui si trova. Nelle bozze, un doppio clic consente di scrivere un numero diverso solo in quel punto e di ripristinare il calcolo automatico. Il PDF riproduce i valori impaginati. Il DOCX usa i campi Word per il numero di pagina e il totale.
- Nella sezione **Esempi** della raccolta trovi **Costituzione di S.r.l. · Officina delle Mappe**, **Procura speciale per acquisto** e **Inter Vivos · 18 giugno 2026**. Per l’esercizio Inter Vivos sono disponibili l’atto con le schede compilate e la motivazione con fonti consultabili.
- **Visualizza → Segni delle variabili** mostra o nasconde le sottolineature. La linea continua indica un collegamento, quella doppia una correzione locale e quella puntinata un valore mancante.
- Il menu **…** accanto a ogni atto o modello lo sposta nel **Cestino** della raccolta. Da lì puoi ripristinarlo o confermare l’eliminazione definitiva.
- Da **Home → Carattere** cerca tra i font disponibili in macOS. Gli stili predefiniti usano **Times New Roman** per titolo e articoli e **Courier** per il corpo.
- In **Esempi → Alfa S.r.l.** trovi il verbale della traccia commerciale del 20 novembre 2024 e la motivazione. Il verbale documenta l’uscita del socio, la revoca della liquidazione e le modifiche statutarie.
- In **Esempi → Mortis Causa · 17 giugno 2026** trovi il testamento pubblico didattico, con testatore, testimoni e immobili compilati, e la motivazione con le fonti.
- **File → Nuovo atto** apre la galleria. Cerca un modello per titolo o per campo, oppure scegli **Atto vuoto** e imposta il tipo di foglio prima di creare il documento.
- La barra superiore raggruppa i comandi in **Home**, **Inserisci**, **Layout**, **Revisione** e **Visualizza**. Da **Inserisci** puoi aggiungere un’interruzione di pagina, un simbolo o un campo guidato.
- Apri **OpenNotaro → Informazioni su OpenNotaro** per vedere il logo, la versione e il credito a Yorivel Software.

- Apri **Raccolta di atti e modelli** e scegli **Compravendita a Caprauna · Facsimile**. È disponibile anche la [copia PDF sul protocollo](output/pdf/Compravendita-Caprauna-Facsimile.pdf).
- Le schede in **Atto**, **Comparenti** e **Immobili** si aprono in finestre separate. Ogni finestra salva sull’atto da cui è stata aperta.
- In **Atto** compila data, notaio, studio, repertorio e raccolta. La formula collegata scrive la data in lettere.
- In **Comparenti** crea una scheda per persona, con generalità, nascita, recapito, stato civile, professione e ruolo. Seleziona un comune dall’elenco oppure digita il codice catastale di nascita. Con **Usa codice calcolato** puoi riportare la proposta nella scheda e correggerla secondo il codice attribuito. La scheda distingue il ruolo nell’atto dal titolo di rappresentanza e permette di compilare il soggetto rappresentato, persona fisica oppure società o ente.
- In **Immobili** aggiungi un fabbricato o un terreno e compila ubicazione, identificativi, dati catastali, diritti e quote. Il menu contestuale delle schede consente di riordinarle.
- Da ogni scheda puoi usare **Inserisci nell’atto** per collegare al punto del cursore l’apertura, le comparizioni o la descrizione degli immobili. Le modifiche alle schede aggiornano le occorrenze collegate e il testo libero resta modificabile.
- Fai doppio clic su una variabile per aprirla. Puoi cambiare il **Dato collegato** per aggiornare le occorrenze che lo seguono o modificare il **Testo in questo punto**. Anche una correzione fatta direttamente nella variabile vale in quel punto. Puoi ripristinare il testo collegato dalla finestra della variabile.
- **Inserisci → Campo da scheda** collega un singolo dato, per esempio il codice fiscale di una persona o il subalterno di un immobile. Il collegamento segue la scheda anche quando la riordini. Con un doppio clic sul valore puoi aprire o cambiare la scheda collegata. Nei modelli puoi predisporre un campo da associare a una scheda del nuovo atto.
- **Inserisci → Campo dell’atto → Elementi dell’apertura** permette di usare separatamente date, nome, titolo e sede del notaio, distretto e parti dell’indirizzo. Su una formula intera già presente usa **Separa in variabili**. Il doppio clic sul testo collegato di un comparente o immobile apre la scheda corrispondente.
- Premendo **+** nella raccolta **Modelli** puoi comporre un altro tipo di atto con campi semplici e blocchi generati dalle schede. Puoi anche aprire una minuta DOCX e usare **Esporta → Salva come modello**.
- Il menu del foglio alterna **Foglio protocollo** con 25 righe e due margini verticali interni della stessa larghezza e **A4 bianco**. Il PDF e la stampa riproducono il foglio dell’editor. Il DOCX esporta il testo modificabile con impaginazione di base.
- L’archivio locale si trova in `~/Library/Application Support/OpenNotaro/Archivio.json`. Le bozze, le schede e i modelli si salvano automaticamente.

## Cinque facsimili avanzati

Apri **Raccolta di atti e modelli → Esempi**. Gli atti sono compilati su foglio protocollo, con dati fittizi, indice degli articoli e campi modificabili con un doppio clic. I richiami agli allegati descrivono i documenti del caso simulato.

- **Donazione immobiliare con riserva di usufrutto**. Abitazione e autorimessa, nuda proprietà attribuita in quote diverse, usufrutto vitalizio, riversibilità e dispensa da collazione. [Donazioni · Notariato](https://www.notariato.it/it/news/donazioni-approvata-la-riforma-promossa-dal-notariato/)
- **Divisione ereditaria con conguaglio**. Tre coeredi, quattro immobili, conguagli in parte versati e ipoteca legale sul lotto dell’assegnataria per il saldo. [Divisione con conguagli · Notariato](https://www.notariato.it/it/ufficio_studi/studio-n-11-2020t-la-divisione-nel-sistema-delle-plusvalenze-immobiliari/)
- **Mutuo ipotecario con terzo datore e fideiussione**. Banca rappresentata per procura, erogazione ripartita, ammortamento a tasso fisso e garanzie reali e personali con limiti distinti. [Mutuo informato · Notariato](https://www.notariato.it/it/guida/mutuo-informato/) · [Ipoteca e fideiussione · Notariato](https://www.notariato.it/it/casa/ipoteca-e-fideiussione/)
- **Servitù prediale di passaggio pedonale e carrabile**. Tracciato delimitato, uso e manutenzione del cancello, riparto delle spese, variazioni del percorso e frazionamenti. [Codice civile, artt. 1027 e seguenti · Normattiva](https://www.normattiva.it/eli/id/1942/04/04/042U0262/CONSOLIDATED)
- **Patto di famiglia con trasferimento di quota di controllo**. Stima della quota di S.r.l., partecipazione del coniuge e dei figli, liquidazione anche in natura, rinuncia parziale e garanzia delle rate. [Patti di famiglia · Notariato](https://www.notariato.it/wp-content/uploads/FAMIGLIA-Patti-di-famiglia.pdf)

## Creare un atto dai cinque modelli guidati

Apri **File → Nuovo atto** e scegli un modello **Guidata**. La compilazione si apre in una finestra separata con i dati del nuovo atto da inserire. Puoi riaprirla da **Redazione → Compilazione guidata**, dal pannello **Atto** o con un doppio clic su una sezione collegata nel documento.

1. In **Atto e comparenti** compila l’apertura. Aggiungi le persone e scegli se compaiono, intervengono tramite un rappresentante, sono menzionate o restano solo nel fascicolo. Per un ente, indica denominazione e poteri nella rappresentanza del comparente.
2. Crea le schede immobiliari e collega ciascuna alle attribuzioni, ai lotti, alle garanzie o ai fondi. Registra per ogni bene provenienza, esito delle ispezioni e dichiarazioni tecniche applicabili.
3. Usa le righe ripetibili per gli elementi che cambiano da un atto all’altro. In **Clausole facoltative → Aggiungi clausola** trovi le opzioni del modello e **Clausola da redigere** per una pattuizione ulteriore.
4. Verifica gli avvisi nella colonna delle sezioni e controlla **Testo generato**. Il documento si aggiorna durante la compilazione. Puoi correggere un passaggio nell’editor o ripristinare il testo collegato dalla guida.

| Modello | Campi e percorsi |
|---|---|
| Donazione immobiliare | Piena e nuda proprietà, usufrutto, quote per bene e donatario, riserva vitalizia o a termine, accettazione, riversibilità, collazione e oneri. |
| Divisione ereditaria | Successione, massa, quote, lotti, conguagli quietanzati o differiti, iscrizione o rinuncia all’ipoteca legale e intervento dei creditori. |
| Mutuo ipotecario | Mutuante, più debitori, tasso fisso, variabile o misto, erogazioni, ipoteca del mutuatario o di un terzo, grado, fideiussione e liberazione parziale. |
| Servitù prediale di passaggio | Titolari dei fondi, tracciati, accessi, durata, esercizio, manutenzione, corrispettivo e spostamento del percorso. |
| Patto di famiglia | Azienda, ramo o partecipazioni, discendenti assegnatari, legittimari, liquidazioni in denaro o in natura, rinunce, garanzie e recesso. |

Le guide controllano riferimenti, date, quote e quadrature. I valori, le condizioni, le dichiarazioni richieste e gli estremi documentali vanno determinati per il singolo atto. [Donazioni · Notariato](https://www.notariato.it/it/famiglia/donazioni/) · [Mutuo informato · Notariato](https://www.notariato.it/it/guida/mutuo-informato/) · [Patti di famiglia · Notariato](https://www.notariato.it/it/impresa/i-patti-di-famiglia/) · [Codice civile · Normattiva](https://www.normattiva.it/eli/id/1942/04/04/042U0262/CONSOLIDATED)

## Compravendita guidata avanzata

Da **File → Nuovo atto** scegli **Compravendita immobiliare · Guidata avanzata**. La compilazione si apre automaticamente. Puoi riaprirla da **Redazione → Compilazione guidata**, dal pulsante nel pannello **Atto** o con un doppio clic sulle relative sezioni del testo.

1. Compila i dati dell’atto, inserisci i soggetti e scegli come intervengono. Per indicare un rappresentato distinto, seleziona il suo comparente e riporta il titolo dei poteri. Usa **Menzionato, non comparente** per un soggetto citato nel testo e **Solo nel fascicolo** per escluderlo dal testo.
2. Crea le schede dei fabbricati e dei terreni. Aggiungi un trasferimento per ogni combinazione di bene, dante causa, avente causa, diritto e quota. Le pertinenze possono essere collegate alla scheda del bene principale.
3. Completa provenienze e verifiche tecniche per bene. In **Ipoteche e vincoli** scegli l’esito delle verifiche. Se rilevi formalità, aggiungi una riga per ciascuna e indica trattamento, importi, assensi ed eventuale accollo.
4. Inserisci il prezzo e le relative voci. Puoi distinguere caparra, acconti, saldo, accollo, dilazioni e deposito prezzo. La mediazione ha righe proprie. Completa consegna, occupazione, condominio, regime fiscale e allegati.
5. Aggiungi i **Casi particolari** che ricorrono nell’operazione, per esempio prelazione agraria, edilizia convenzionata, immobile da costruire, soggetti protetti, provenienza donativa, procure estere o diritti disgiunti. Per una fattispecie ulteriore usa **Altro caso da redigere**.

La colonna delle sezioni mostra i controlli aperti. **Testo generato** mostra la formulazione delle opzioni scelte. Le modifiche si applicano automaticamente e **Torna all’atto** le applica subito. Il menu contestuale di una variabile consente una correzione locale e la guida consente di ripristinare il testo collegato. I controlli coprono completezza e coerenza dei dati, comprese somme, riferimenti e quote. Ogni presupposto giuridico o documentale va accertato nel caso concreto. [Documenti per la compravendita · Notariato](https://www.notariato.it/it/casa/lista-documenti-da-fornire-caso-di-compravendita-immobiliare/) · [Acquisto dal costruttore · Notariato](https://www.notariato.it/it/casa/comprare-casa-dal-costruttore/) · [Guida fiscale · Agenzia delle Entrate](https://www1.agenziaentrate.gov.it/web_app_entrate/guida_acquisto_casa.html)

## Codici catastali e codice fiscale

La ricerca offline include i 7.894 comuni dell’elenco ISTAT aggiornato al 21 febbraio 2026. Per comuni storici e Stati esteri si può inserire a mano il codice catastale, consultando l’archivio dell’Agenzia delle Entrate. [Elenco ISTAT](https://www.istat.it/classificazione/codici-dei-comuni-delle-province-e-delle-regioni/) · [Archivio Comuni e Stati Esteri](https://arcom.agenziaentrate.gov.it/CitizenArCom/)

Il calcolatore propone il codice fiscale per persone fisiche sulla base dei dati inseriti. Il confronto accetta le sostituzioni di omocodia con carattere di controllo coerente. [D.M. 23 dicembre 1976](https://www.gazzettaufficiale.it/eli/gu/1976/12/29/345/so/0/sg/pdf#page=3)

[Specifica funzionale](https://chatgpt.com/space/page_ba778c547c548191865610eb0e00ab7a)
