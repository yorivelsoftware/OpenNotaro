import Foundation

struct SaleSpecialCase: Identifiable {
    let id: String
    let title: String
    let inputs: [SaleInput]

    init(_ id: String, _ title: String, _ labels: String...) {
        self.id = id
        self.title = title
        self.inputs = [.init("asset", "Bene interessato (tutti se omesso)", .property)] +
            labels.enumerated().map { index, label in
                SaleInput("detail\(index + 1)", label, .prose, required: index < 2)
            }
    }

    static let all: [SaleSpecialCase] = [
        .init("builder", "Immobile da costruire e ristrutturazione rilevante",
              "Ambito applicativo, titolo edilizio e stato di avanzamento",
              "Fideiussione, polizza decennale, consegna e frazionamento o titolo idoneo",
              "Capitolato, allegati, termine e rimedi"),
        .init("protected", "Interesse culturale e prelazione pubblica",
              "Provvedimento di tutela, vincolo e beni interessati",
              "Denuncia, termini, effetti della prelazione e consegna"),
        .init("rural", "Prelazione agraria e affitto di fondo rustico",
              "Qualifica del fondo, coltivatori, confinanti e contratti",
              "Denuntiatio, scadenze, rinunce, verifiche e rimedi"),
        .init("tenant", "Prelazione del conduttore",
              "Contratto, destinazione, presupposti e soggetti legittimati",
              "Offerta notificata, termini, rinunce e stato del diritto"),
        .init("publicHousing", "Edilizia convenzionata, PEEP e prezzo massimo",
              "Convenzione, durata, diritto trasferito e requisiti soggettivi",
              "Prezzo massimo, affrancazione, autorizzazioni e adempimenti"),
        .init("civicUse", "Usi civici e domini collettivi",
              "Ente, accertamento e titolo sulla natura del terreno",
              "Procedimento, provvedimenti e incidenza sul diritto trasferibile"),
        .init("heritage", "Provenienza donativa o successoria complessa",
              "Titoli, cronologia, aperture delle successioni e formalità",
              "Verifica del regime transitorio, legittimari, opposizioni o tutele pattuite"),
        .init("seizure", "Vendita con pignoramento, sequestro o causa pendente",
              "Procedimento, autorità, soggetti e formalità",
              "Provvedimenti o assensi, cancellazione e condizioni di esecuzione"),
        .init("crisis", "Impresa in crisi, procedura concorsuale o liquidazione",
              "Procedura, titolare dei poteri e titolo di legittimazione",
              "Autorizzazioni, condizioni di vendita e liberazione dei gravami"),
        .init("incapacity", "Minore, tutela o amministrazione di sostegno",
              "Rappresentante, ufficio, decreto ed eventuale conflitto",
              "Autorizzazione efficace, cautele e destinazione delle somme"),
        .init("foreign", "Soggetti, procure e documenti esteri",
              "Legge applicabile, poteri, documenti ed eventuale reciprocità",
              "Traduzione, apostille o legalizzazione e lingua dell’atto"),
        .init("company", "Società, enti, fondazioni o enti ecclesiastici",
              "Ente, organo, poteri, delibera e rappresentanza",
              "Autorizzazioni, interesse dell’ente, conflitti e verifiche"),
        .init("trust", "Trust, vincolo di destinazione o fondo patrimoniale",
              "Titolo, legge applicabile, pubblicità e beni vincolati",
              "Poteri, consensi, scioglimento o permanenza del vincolo"),
        .init("spouse", "Comunione legale, coniugi o unioni civili",
              "Regime, provenienza e qualità dei soggetti",
              "Consensi, dichiarazioni di personalità o interventi necessari"),
        .init("split", "Diritti disgiunti, usufrutto, superficie o servitù",
              "Rapporto tra diritti, quote, fondi o oggetto",
              "Durata, modalità di esercizio, corrispettivo e pubblicità"),
        .init("fraction", "Frazionamento, fusione o porzione da individuare",
              "Titoli e identificativi originari e derivati",
              "Elaborato, confini, parti comuni e adempimenti"),
        .init("environment", "Vincolo paesaggistico, ambientale o area contaminata",
              "Autorità, provvedimenti o informazioni ambientali",
              "Condizioni, obblighi, bonifica o titolo autorizzativo"),
        .init("landscape", "Vincolo idrogeologico, fascia di rispetto o demanio",
              "Vincolo, concessione, estremi e autorità competente",
              "Effetti sul bene, limiti di godimento e adempimenti"),
        .init("options", "Preliminare per persona da nominare o cessione di contratto",
              "Contratto originario, termini, forma e posizione da trasferire",
              "Nomina, accettazione o consenso del ceduto e imputazione dei pagamenti"),
        .init("third", "Pagamento, stipulazione o liberalità a favore di terzo",
              "Interesse, rapporto tra i soggetti, provvista e piano causale",
              "Effetti, accettazione o rifiuto, imputazioni e oneri fiscali"),
        .init("rent", "Godimento con acquisto, leasing o locazione",
              "Titolo, canoni, quota imputata e termini",
              "Pagamento di riscatto, subentro, deposito e consegna"),
        .init("condition", "Condizione, vendita con riserva o retrovendita",
              "Evento, validità, termine e individuazione del diritto",
              "Effetti reali, pubblicità, prova, restituzioni e garanzie"),
        .init("mixed", "Scambio, conguaglio o corrispettivo articolato",
              "Struttura dell’operazione, valori e prestazioni",
              "Tracciabilità, imponibili, garanzie e tempi"),
        .init("heritageAsset", "Carico fiscale, superbonus o altre agevolazioni",
              "Presupposti, periodo, proventi o crediti interessati",
              "Riparto, eventuali opzioni, documenti e adempimenti"),
        .init("pendingWork", "Lavori, trattenute o saldo subordinato",
              "Capitolato, obbligato, termine e importo",
              "Collaudo, prova per lo svincolo, contestazioni e rimedi"),
        .init("extra", "Altro caso da redigere",
              "Circostanza o istituto",
              "Testo della pattuizione o della dichiarazione da inserire")
    ]
}
