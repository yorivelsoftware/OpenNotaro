import Foundation

enum ServituSample {
    static let id = UUID(uuidString: "42447089-c1a7-45bc-8ab3-bf1693b9eb93")!

    static func make() -> ActDocument {
        let dominant = AdditionalSamples.land("Fondo dominante · podere delle Piane", address: AdditionalSamples.address("via di Pratolungo", "85"),
                                             sheet: "661", parcel: "412", surface: "6.200 m²", category: "seminativo",
                                             boundaries: "fosso consorziale, particelle 411, 413 e 418")
        var servient = AdditionalSamples.land("Fondo servente · appezzamento del Fontanile", address: AdditionalSamples.address("via di Pratolungo", "81"),
                                             sheet: dominant.sheet, parcel: "413", surface: "4.700 m²", category: "seminativo arborato",
                                             boundaries: "via di Pratolungo, particelle 407, 412 e 418")
        servient.dominicalIncome = "40,76"
        servient.agriculturalIncome = "25,32"
        var first = AdditionalSamples.person("Elisa", "Bruni", .female, birth: "26/05/1980", street: "via dei Crisanti",
                                            civic: "6", status: "coniugata", profession: "veterinaria", role: .transferee,
                                            detail: "comproprietaria per metà del fondo dominante")
        first.maritalRegime = "separazione dei beni"
        let second = AdditionalSamples.person("Dario", "Bruni", .male, birth: "04/08/1983", street: "via del Grano",
                                             civic: "33", status: "celibe", profession: "agricoltore", role: .transferee,
                                             detail: "comproprietario per metà del fondo dominante")
        let owner = AdditionalSamples.person("Pietro", "Landi", .male, birth: "18/02/1968", street: "via di Pratolungo",
                                            civic: "81", status: "divorziato", profession: "vivaista", role: .transferor,
                                            detail: "proprietario esclusivo del fondo servente")

        let act = AdditionalSamples.opening("COSTITUZIONE ONEROSA DI SERVITÙ PREDIALE DI PASSAGGIO")
        act.article(1, "Titolarità e utilità per il fondo dominante")
        act.paragraph("I due fratelli Bruni sono comproprietari per metà ciascuno della particella 412, acquistata con atto del 14 aprile 2022, repertorio 18042, trascritto a Roma 1 ai nn. 30106/20618. Landi è pieno proprietario della particella 413 in forza di atto del 3 maggio 2008, repertorio 11530, trascritto a Roma 1 ai nn. 31224/18711. I fondi sono contigui. Il fondo dominante dispone di accesso pedonale dal lato opposto. Il passaggio oggetto della convenzione gli procura un accesso carrabile regolare a via di Pratolungo, utile anche per la coltivazione e la manutenzione del fondo.")
        act.article(2, "Beni interessati e delimitazione del tracciato")
        AdditionalSamples.propertyList(in: act)
        act.paragraph("Nella tavola simulata A, in scala 1:500 e con orientamento nord, il perimetro del peso è segnato in rosso. Il lato corto A–B coincide con l’imbocco sulla strada pubblica. Il lato C–D termina sul confine comune con la particella dominante. I vertici e le distanze dai cippi sono riportati nella stessa tavola.")
        act.write("La fascia ha lunghezza di ")
        act.link("Lunghezza del tracciato", type: .text, section: "Tracciato", value: "42 metri")
        act.write(", larghezza utile di ")
        act.link("Larghezza del tracciato", type: .text, section: "Tracciato", value: "3,60 metri")
        act.write(" e superficie convenzionale di ")
        act.link("Superficie gravata", type: .text, section: "Tracciato", value: "151,20 metri quadrati")
        act.paragraph(". La fascia resta parte integrante della particella servente. Le parti richiedono che in nota siano indicati i due fondi, la natura del diritto e il richiamo alla tavola di delimitazione.")
        act.article(3, "Costituzione, accettazione e limiti di esercizio")
        act.bind("Titolarità del fondo servente", to: .person(.fullName), of: owner.id)
        act.write(" costituisce a carico di «")
        act.bind("Denominazione del fondo servente", to: .property(.name), of: servient.id)
        act.write("» e a favore di «")
        act.bind("Denominazione del fondo dominante", to: .property(.name), of: dominant.id)
        act.paragraph("» servitù perpetua di passaggio pedonale e carrabile. I titolari del fondo dominante accettano per l’intero fondo. Il diritto è esercitabile in entrambe le direzioni dai titolari del fondo dominante, dai loro aventi causa, conduttori, ospiti, incaricati e fornitori per l’accesso e l’uso del fondo dominante.")
        act.write("Il transito ordinario comprende autovetture e mezzi necessari alla coltivazione e alla manutenzione, per un peso complessivo a pieno carico non superiore a ")
        act.link("Massa massima per il transito ordinario", type: .text, section: "Esercizio", value: "3,5 tonnellate")
        act.paragraph(", compatibilmente con le dimensioni e la sicurezza della sede. Il transito di mezzi più pesanti per lavori non urgenti è subordinato al previo accordo scritto tra i titolari e al ripristino di eventuali danni a carico di chi ne richiede il passaggio. Deve essere sempre assicurato il transito dei mezzi di soccorso in quanto fisicamente compatibile.")
        act.paragraph("Sono esclusi la sosta, il deposito di materiali, la deviazione del percorso per servizio ad altri fondi e la posa di condotte, cavi o sottoservizi. Se l’uso del dominante cambia, il transito resta nei limiti del titolo e del divieto di aggravamento. Salve le misure temporanee necessarie per sicurezza o interventi urgenti, il passaggio è praticabile in ogni giorno e a ogni ora.")
        act.article(4, "Cancello, opere, riparto e interventi urgenti")
        act.paragraph("Sul lato A–B resta il cancello comune di accesso. Il concedente può mantenerlo chiuso purché consegni a ciascun titolare del fondo dominante dispositivi funzionanti e consenta una manovra manuale di sicurezza. L’accesso ai soccorritori è gestito dagli utilizzatori senza ritardo. Nessun dispositivo può impedire il transito pattuito. I soggetti interessati ripristinano l’assetto di chiusura dopo l’uso.")
        act.write("Per le opere necessarie di comune utilità sulla fascia e sul cancello, il riparto pattuito è ")
        let dominantShare = act.link("Quota spese fondo dominante", type: .text, section: "Manutenzione", value: "65%")
        act.write(" a carico dei titolari del fondo dominante, tra loro in parti uguali, e ")
        act.link("Quota spese fondo servente", type: .text, section: "Manutenzione", value: "35%")
        act.paragraph(" a carico del titolare del fondo servente. Le opere per il solo esercizio della servitù sono a carico del dominante, salve disposizioni diverse. Restano a carico di chi ne risponde i danni causati da uso eccedente o da specifiche condotte imputabili.")
        act.paragraph("Per opere non urgenti, i titolari si comunicano intervento, preventivo, tempi e chiusure previste. Le lavorazioni sono organizzate recando il minor incomodo possibile al fondo servente. In caso di pericolo è consentita l’esecuzione di opere strettamente necessarie, con avviso immediato e successivo rendiconto. Spese e lavori saranno documentati con fatture e attestazioni di pagamento.")
        act.article(5, "Corrispettivo e quietanza")
        act.write("Il corrispettivo a favore del concedente è convenuto in ")
        act.link("Corrispettivo complessivo della servitù", type: .amount, section: "Corrispettivo", value: "18.000,00")
        act.write(". È stato pagato con due bonifici di ")
        act.link("Versamento di ciascun comproprietario", type: .amount, section: "Corrispettivo", value: "9.000,00")
        act.paragraph(" ciascuno, riferimenti dimostrativi PASS-01 e PASS-02, disposti dai rispettivi comproprietari. Il concedente dichiara l’avvenuto accredito e rilascia quietanza integrale. L’importo è il corrispettivo della costituzione. Restano autonomi i costi successivi di manutenzione.")
        act.article(6, "Mutamenti del tracciato, frazionamenti e divieti")
        act.paragraph("Ogni variazione convenzionale del tracciato richiede un titolo idoneo alla trascrizione e l’individuazione della nuova fascia. Restano ferme le facoltà previste dall’articolo 1068 del codice civile. Il concedente mantiene libero il percorso e può goderne in modo compatibile. Le specificazioni del titolo valgono nei confronti dei successori nei limiti di legge. In caso di divisione dei fondi si applica l’articolo 1071, con salvaguardia del divieto di aggravamento e della liberazione delle porzioni del fondo servente estranee all’esercizio, nei casi di legge.")
        act.write("Il riparto convenuto del ")
        act.link(dominantShare)
        act.paragraph(" sul fondo dominante riguarda il complesso dei suoi titolari. L’eventuale divisione interna delle spese da parte dei comproprietari lascia ferma la misura complessiva a carico del lato dominante.")
        act.article(7, "Urbanistica, ispezioni, pubblicità e spese")
        act.write("Per i terreni è richiamato il certificato di destinazione urbanistica del Comune di Roma ")
        act.link("Estremi del certificato urbanistico", type: .text, section: "Verifiche", value: "prot. DEMO-CDU-509 del 19 ottobre 2026")
        act.paragraph(", con dichiarazione degli interessati che da quella data non sono intervenute modificazioni degli strumenti urbanistici. Le ispezioni simulate documentano la cancellazione, già eseguita, dell’ipoteca precedentemente iscritta sul fondo servente. È richiamata la formalità di annotazione a Roma 1, n. DEMO-6321 del 14 aprile 2026. Non risultano altre formalità pregiudizievoli nel caso assunto.")
        act.paragraph("Si richiede la trascrizione contro il concedente e a favore dei titolari del fondo dominante, che sostengono le spese dell’atto per metà ciascuno, fermi gli obblighi verso l’erario. Tavola A, contabili B e certificato C sono simulati. Letto e approvato. Sottoscrizioni simulate.")
        let records = NotarialRecords(details: AdditionalSamples.details("07/12/2026", repertoire: "DEMO-SER-35"),
                                      participants: [first, second, owner], properties: [dominant, servient])
        return AdditionalSamples.finish(act, id: id, title: "Servitù prediale di passaggio pedonale e carrabile", records: records)
    }
}
