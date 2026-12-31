import Foundation

extension GuideCatalog {
    static let family: [GuideSection] = [
        GuideSection(id: "enterprise", title: "Da trasferire e famiglia", icon: "building.2", heading: "Presupposti del patto, titolarità e stima",
            form: GuideForm(inputs: [
                .init("founder", "Disponente", .party, required: true),
                .init("object", "Oggetto del patto", .choice(["Partecipazioni sociali", "Azienda", "Ramo d’azienda"]), required: true),
                .init("name", "Denominazione dell’impresa o società", required: true),
                .init("details", "Sede, iscrizione, identità dell’impresa e titolo del disponente", .prose, required: true),
                .init("company", "Capitale, diritti, statuto e consensi al trasferimento", .prose, required: true, when: .init("object", "Partecipazioni sociali")),
                .init("business", "Azienda, beni, rapporti, autorizzazioni e perimetro del trasferimento", .prose, required: true, when: .init("object", "Azienda", "Ramo d’azienda")),
                .init("value", "Valore convenzionale complessivo trasferito", .amount, required: true),
                .init("report", "Data, perizia e criterio di stima", .prose, required: true),
                .init("family", "Verifica degli attuali legittimari, rapporti familiari e interventi", .prose, required: true)
            ], paragraphs: [
                .init("{founder} dichiara la propria titolarità e conviene con gli intervenuti di stipulare un patto di famiglia avente a oggetto {object} dell’impresa «{name}». I dati identificativi e il titolo sono i seguenti: {details}"),
                .init("Ai fini della compatibilità del trasferimento con statuto e disciplina societaria, i partecipanti danno atto di quanto segue: {company}", when: .init("object", "Partecipazioni sociali")),
                .init("La consistenza e il perimetro aziendale sono determinati come segue: {business}", when: .init("object", "Azienda", "Ramo d’azienda")),
                .init("I partecipanti approvano il valore complessivo di {value} per le attribuzioni del patto, in base alla seguente stima: {report}"),
                .init("Quanto ai soggetti che sarebbero legittimari se oggi si aprisse la successione del disponente, si dà atto di quanto segue: {family}")
            ])),
        GuideSection(id: "successors", title: "Assegnazione ai discendenti", icon: "person.crop.circle.badge.checkmark",
                     heading: "Trasferimento e accettazione", tables: [
            GuideTable(id: "successionGrants", title: "Attribuzioni ai discendenti", singular: "Attribuzione", form: GuideForm(inputs: [
                .init("recipient", "Discendente assegnatario", .party, required: true),
                .init("kinship", "Rapporto di parentela e qualità del discendente", required: true),
                .init("scope", "Partecipazione, diritti e quota oppure azienda o ramo trasferito", .prose, required: true),
                .init("value", "Valore della singola attribuzione", .amount, required: true),
                .init("effects", "Decorrenza, consegna e formalità di efficacia", .prose, required: true)
            ], paragraphs: [
                .init("Il disponente trasferisce a {recipient}, qui intervenuto in qualità di {kinship}, che accetta ai sensi degli articoli 768-bis e seguenti del codice civile, quanto segue: {scope}"),
                .init("Il valore dell’attribuzione è {value}. Le parti regolano consegna, efficacia e relativi adempimenti come segue: {effects}")
            ]))
        ]),
        GuideSection(id: "familySettlement", title: "Legittimari e liquidazioni", icon: "eurosign.circle", heading: "Partecipazione dei legittimari, liquidazioni e rinunce",
            form: GuideForm(inputs: [
                .init("mode", "Altri legittimari", .choice(["Presenti e da regolare", "Nessun altro legittimario attuale"]), required: true),
                .init("basis", "Criteri di determinazione e riscontro delle quote di riserva", .prose, required: true)
            ], paragraphs: [
                .init("Le liquidazioni e le quote sono determinate assumendo l’assetto familiare e il valore sopra dichiarati. Le parti precisano: {basis}"),
                .init("Il disponente dichiara che, ove oggi si aprisse la sua successione, non vi sarebbero altri legittimari oltre agli assegnatari indicati", when: .init("mode", "Nessun altro legittimario attuale"))
            ]), tables: [
                GuideTable(id: "entitlements", title: "Posizioni dei non assegnatari", singular: "Liquidazione", form: GuideForm(inputs: [
                    .init("recipient", "Legittimario non assegnatario", .party, required: true),
                    .init("capacity", "Rapporto con il disponente", required: true),
                    .init("share", "Quota di riserva (es. 1/4)", .fraction, required: true),
                    .init("gross", "Liquidazione prima di eventuali rinunce", .amount, required: true),
                    .init("waiver", "Rinuncia alla liquidazione", .choice(["Nessuna rinuncia", "Rinuncia parziale", "Rinuncia integrale"]), required: true),
                    .init("amountWaived", "Importo cui si rinuncia", .amount, required: true, when: .init("waiver", "Rinuncia parziale")),
                    .init("reason", "Estensione e dichiarazione del rinunciante", .prose, required: true, when: .init("waiver", "Rinuncia parziale", "Rinuncia integrale"))
                ], paragraphs: [
                    .init("Per {recipient}, in qualità di {capacity} del disponente, la liquidazione corrispondente alla quota di riserva di {share} è determinata in {gross}"),
                    .init("Il legittimario rinuncia a {amountWaived} della liquidazione del presente patto: {reason}", when: .init("waiver", "Rinuncia parziale")),
                    .init("Il legittimario rinuncia integralmente alla liquidazione del presente patto: {reason}", when: .init("waiver", "Rinuncia integrale"))
                ]), gate: .init("mode", "Presenti e da regolare")),
                GuideTable(id: "settlements", title: "Pagamenti e attribuzioni in natura", singular: "Voce", form: GuideForm(inputs: [
                    .init("debtor", "Assegnatario obbligato", .party, required: true),
                    .init("recipient", "Legittimario beneficiario", .party, required: true),
                    .init("amount", "Importo o valore imputato alla liquidazione", .amount, required: true),
                    .init("kind", "Modalità della liquidazione", .choice(["Denaro quietanzato", "Denaro differito", "Attribuzione immobiliare", "Altra attribuzione in natura"]), required: true),
                    .init("due", "Scadenza della singola rata", .date, required: true, when: .init("kind", "Denaro differito")),
                    .init("asset", "Immobile attribuito", .property, required: true, when: .init("kind", "Attribuzione immobiliare")),
                    .init("right", "Diritto sull’immobile", .choice(["piena proprietà", "nuda proprietà", "usufrutto"]), required: true, when: .init("kind", "Attribuzione immobiliare")),
                    .init("share", "Quota del diritto (es. 1/1)", .fraction, required: true, when: .init("kind", "Attribuzione immobiliare")),
                    .init("terms", "Contabile e quietanza, condizioni o identificazione del diritto", .prose, required: true)
                ], paragraphs: [
                    .init("{debtor} versa a {recipient} {amount}, già ricevuti e quietanzati secondo quanto segue: {terms}", when: .init("kind", "Denaro quietanzato")),
                    .init("{debtor} verserà a {recipient} {amount} entro il {due}, secondo le seguenti modalità e condizioni: {terms}", when: .init("kind", "Denaro differito")),
                    .init("{debtor} attribuisce a {recipient}, che accetta in liquidazione per il valore di {amount}, la quota di {share} del diritto di {right} sull’immobile «{asset}», alle seguenti condizioni: {terms}", when: .init("kind", "Attribuzione immobiliare")),
                    .init("{debtor} attribuisce in natura a {recipient}, che accetta in liquidazione per il valore di {amount}, quanto segue: {terms}", when: .init("kind", "Altra attribuzione in natura"))
                ]), required: false, gate: .init("mode", "Presenti e da regolare"))
            ]),
        GuideSection(id: "familyEffects", title: "Effetti e scioglimento", icon: "doc.badge.clock", heading: "Effetti successori, modifiche e rimedi",
            form: GuideForm(inputs: [
                .init("withdrawal", "Recesso convenzionale", .choice(["Senza facoltà convenzionale", "Con facoltà espressamente prevista"]), required: true),
                .init("withdrawalTerms", "Titolari, presupposti, termini e modalità", .prose, required: true, when: .init("withdrawal", "Con facoltà espressamente prevista")),
                .init("companyTerms", "Ulteriori adempimenti societari o aziendali", .prose)
            ], paragraphs: [
                .init("Le attribuzioni in liquidazione sono imputate alle quote di legittima secondo l’articolo 768-quater del codice civile. Quanto ricevuto in esecuzione del patto è sottratto a collazione e riduzione nei limiti previsti dalla medesima disposizione"),
                .init("Restano ferme la disciplina dei vizi del consenso, la tutela dei legittimari non partecipanti e la procedura di mediazione previste dagli articoli 768-quinquies, 768-sexies e 768-octies del codice civile"),
                .init("I contraenti non prevedono un diritto convenzionale di recesso. Lo scioglimento o la modificazione consensuali seguono l’articolo 768-septies del codice civile", when: .init("withdrawal", "Senza facoltà convenzionale")),
                .init("I contraenti prevedono, ai sensi dell’articolo 768-septies del codice civile, il recesso mediante dichiarazione agli altri contraenti certificata da notaio, secondo quanto segue: {withdrawalTerms}", when: .init("withdrawal", "Con facoltà espressamente prevista")),
                .init("Ulteriori adempimenti: {companyTerms}", ifFilled: "companyTerms")
            ])),
        clauses([
            clause("installmentSecurity", "Garanzia delle liquidazioni differite", inputs: [
                .init("kind", "Garanzia", .choice(["Garanzia bancaria", "Fideiussione", "Ipoteca", "Altra garanzia"]), required: true),
                .init("guarantor", "Garante o soggetto obbligato", .party),
                .init("cap", "Massimale", .amount, required: true),
                .init("terms", "Creditori, rate coperte, titolo, escussione e durata", .prose, required: true)
            ], paragraphs: [
                .init("Per la liquidazione differita è prevista la seguente garanzia: {kind}, fino a {cap}. Condizioni e riferimento al titolo: {terms}"),
                .init("Il soggetto indicato per la garanzia è {guarantor}", ifFilled: "guarantor")
            ]),
            clause("familyGovernance", "Impegni di continuità e governance", inputs: [
                .init("terms", "Durata, assunzione di impegni e atti societari separati", .prose, required: true)
            ], paragraphs: [.init("Per la continuità aziendale si conviene quanto segue, ferme le competenze degli organi sociali: {terms}")]),
            clause("familyDeferment", "Decorrenza e inadempimento delle liquidazioni", inputs: [
                .init("terms", "Dilazione, interessi, prova del pagamento e rimedi", .prose, required: true)
            ], paragraphs: [.init("Le parti disciplinano il pagamento differito e l’eventuale inadempimento come segue: {terms}")])
        ])
    ]
}
