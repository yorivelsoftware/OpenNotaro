import Foundation

enum GuideCatalog {
    static let review = SaleSchema.review
    static let special = "Regime speciale o esclusione motivata"
    static let registeredBuilding = "Fabbricato censito"
    static let land = "Terreno"

    static let sections: [GuidedDeedKind: [GuideSection]] = [
        .donation: catalog(parties(requiringWitnesses: true), donation, realty: true),
        .division: catalog(parties(), division, realty: true),
        .mortgage: catalog(parties(), mortgage, realty: true),
        .easement: catalog(parties(), easement, realty: true),
        .family: catalog(parties(), family, realty: false)
    ]

    private static func catalog(_ parties: GuideSection, _ terms: [GuideSection], realty: Bool) -> [GuideSection] {
        let properties = GuideSection(id: GuideSection.assetsID, title: realty ? "Immobili e verifiche" : "Immobili nell’operazione",
                                      icon: "house", heading: realty ? "Identificazione, provenienza e verifiche degli immobili" : nil,
                                      tables: [propertyChecks])
        return [parties] + Array(terms.prefix(1)) + [properties] + Array(terms.dropFirst()) + [closing]
    }

    private static func parties(requiringWitnesses: Bool = false) -> GuideSection {
        let inputs = SaleSchema.parties.map {
            $0.id == "assistance" && requiringWitnesses
                ? SaleInput("assistance", "Assistenza all’atto", .choice(["Con testimoni", "Con testimoni e interprete"]), required: true)
                : $0
        }
        return GuideSection(id: GuideSection.partiesID, title: "Atto e comparenti", icon: "person.2",
                            form: GuideForm(inputs: inputs))
    }

    static let propertyChecks = GuideTable(id: "propertyChecks", title: "Titoli, catasto e formalità", singular: "Verifica",
        form: GuideForm(inputs: [
            .init("asset", "Immobile", .property, required: true),
            .init("title", "Provenienza, estremi e continuità", .prose, required: true),
            .init("search", "Data dell’ispezione nei registri immobiliari", .date, required: true),
            .init("burdens", "Esito dell’ispezione", .choice(["Libero da formalità pregiudizievoli", "Formalità da mantenere", "Formalità da cancellare o regolare", review]), required: true),
            .init("burdenDetails", "Estremi delle formalità, assensi e adempimenti", .prose, required: true,
                  when: .init("burdens", "Formalità da mantenere", "Formalità da cancellare o regolare")),
            .init("verification", "Tipo di verifica immobile", .choice([registeredBuilding, land, special, review]), required: true),
            .init("buildingTitle", "Titoli edilizi o dichiarazione applicabile", .prose, required: true, when: .init("verification", registeredBuilding)),
            .init("plan", "Intestazione, planimetria e dichiarazione o attestazione catastale", .prose, required: true,
                  when: .init("verification", registeredBuilding)),
            .init("energy", "Attestato energetico oppure ragione dell’esclusione", .prose, when: .init("verification", registeredBuilding)),
            .init("landUse", "Destinazione urbanistica, CDU, allegazione o esclusione", .prose, required: true, when: .init("verification", land)),
            .init("exception", "Motivazione e dichiarazioni sostitutive applicabili", .prose, required: true, when: .init("verification", special))
        ], paragraphs: [
            .init("Quanto a «{asset}», la provenienza e la continuità dei titoli risultano da {title}"),
            .init("Le ispezioni aggiornate al {search} hanno il seguente esito: {burdens}"),
            .init("Formalità e trattamento convenuto: {burdenDetails}", when: .init("burdens", "Formalità da mantenere", "Formalità da cancellare o regolare")),
            .init("Titoli e dichiarazioni edilizie: {buildingTitle}\nIdentificazione e conformità catastale: {plan}", when: .init("verification", registeredBuilding)),
            .init("Documentazione energetica: {energy}", when: .init("verification", registeredBuilding), ifFilled: "energy"),
            .init("Destinazione urbanistica e documentazione del terreno: {landUse}", when: .init("verification", land)),
            .init("Dichiarazioni e regime applicabile: {exception}", when: .init("verification", special)),
            .init("⟦Regime tecnico dell’immobile da verificare⟧", when: .init("verification", "", review))
        ]))

    static let closing = GuideSection(id: "closing", title: "Oneri, allegati e chiusura", icon: "paperclip", heading: "Oneri, pubblicità e chiusura",
        form: GuideForm(inputs: [
            .init("costs", "Spese dell’atto e riparto interno", .prose, required: true),
            .init("tax", "Regime fiscale e dichiarazioni richieste", .prose, required: true),
            .init("registration", "Formalità da eseguire ed eventuali deleghe", .prose, required: true),
            .init("readingNotes", "Ora, lettura degli allegati e formalità di sottoscrizione", .prose)
        ], paragraphs: [
            .init("Le spese dell’atto e dei conseguenti adempimenti sono regolate come segue: {costs}"),
            .init("Ai fini tributari le parti dichiarano: {tax}"),
            .init("Si richiedono le seguenti formalità: {registration}"),
            .init("{readingNotes}", ifFilled: "readingNotes")
        ]), tables: [
            GuideTable(id: "annexes", title: "Allegati", singular: "Allegato",
                       form: GuideForm(inputs: [
                        .init("letter", "Lettera o numero dell’allegato", required: true),
                        .init("document", "Documento ed estremi", .prose, required: true)
                       ], paragraphs: [.init("È allegato sotto «{letter}» il seguente documento: {document}")]), required: false)
        ])

    static var customClause: GuideTable {
        clause("freeClause", "Clausola da redigere", inputs: [
            .init("text", "Testo integrale della clausola", .prose, required: true)
        ], paragraphs: [.init("{text}")])
    }

    static func clause(_ id: String, _ title: String, inputs: [SaleInput], paragraphs: [GuideParagraph]) -> GuideTable {
        GuideTable(id: id, title: title, singular: "Clausola", form: GuideForm(inputs: inputs, paragraphs: paragraphs), required: false)
    }

    static func clauses(_ options: [GuideTable]) -> GuideSection {
        GuideSection(id: "clauses", title: "Clausole facoltative", icon: "text.badge.plus", clauses: options + [customClause])
    }
}
