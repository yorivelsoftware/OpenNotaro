import Foundation

enum DonazioneSample {
    static let id = UUID(uuidString: "42447089-c1a7-45bc-8ab3-bf1693b9eb90")!

    static func make() -> ActDocument {
        let homeAddress = AdditionalSamples.address("via delle Viole", "24")
        var home = AdditionalSamples.apartment("Abitazione con balcone", address: homeAddress, sheet: "713",
                                             parcel: "265", unit: "7", subaltern: "18")
        home.right = "nuda proprietà oggetto di donazione"
        var garage = AdditionalSamples.apartment("Autorimessa pertinenziale", address: homeAddress, sheet: "713",
                                               parcel: "265", unit: "G12", subaltern: "43")
        garage.floor = "primo interrato"
        garage.category = "C/6"
        garage.grade = "5"
        garage.consistency = "18 m²"
        garage.surface = "20 m²"
        garage.cadastralIncome = "112,48"
        garage.right = home.right
        garage.boundaries = "corsia di manovra, box G11 e muro perimetrale"

        let donor = AdditionalSamples.person("Elena", "Valenti", .female, birth: "08/04/1952", street: "via delle Viole",
                                           civic: "24", status: "vedova", profession: "insegnante in pensione",
                                           role: .transferor, detail: "donante e riservataria dell’usufrutto")
        let daughter = AdditionalSamples.person("Ilaria", "Valenti", .female, birth: "15/09/1981", street: "via dei Gelsi",
                                               civic: "8", status: "nubile", profession: "architetta",
                                               role: .bareOwner, detail: "figlia della donante e donataria")
        let son = AdditionalSamples.person("Andrea", "Valenti", .male, birth: "23/01/1986", street: "via dei Ciclamini",
                                          civic: "93", status: "divorziato", profession: "restauratore",
                                          role: .bareOwner, detail: "figlio della donante e donatario")

        let act = AdditionalSamples.opening("DONAZIONE IMMOBILIARE CON RISERVA DI USUFRUTTO VITALIZIO")
        act.paragraph("I due testimoni indicati in comparizione dichiarano di avere i requisiti di legge e assistono alla ricezione, alla lettura e alle sottoscrizioni.")
        act.article(1, "Provenienza e situazione della titolarità")
        act.write("La donante dichiara di avere acquistato la piena proprietà esclusiva dei beni con ")
        act.link("Titolo di provenienza", type: .text, section: "Provenienza",
                 value: "rogito del notaio Emilio Ferri di Roma del 18 maggio 2001, repertorio 9821, trascritto a Roma 1 il 25 maggio 2001 ai nn. 22540/14892")
        act.paragraph(". L’acquisto è anteriore al matrimonio della donante. Il successivo decesso del coniuge non ha inciso sulla titolarità dei beni. Le ispezioni aggiornate utilizzate nel caso documentano la continuità delle trascrizioni e l’assenza di formalità pregiudizievoli. Restano le servitù condominiali risultanti dal titolo e il godimento delle parti comuni.")
        act.article(2, "Descrizione dei beni")
        AdditionalSamples.propertyList(in: act)
        act.paragraph("L’autorimessa è destinata durevolmente a servizio dell’abitazione. Seguono i beni le quote delle parti comuni e i diritti di accesso alla rampa e alla corsia. La donante individua la consistenza di entrambi i cespiti nelle planimetrie depositate, richiamate nel caso sotto la lettera A.")
        act.article(3, "Donazione, quote e accettazione")
        let donorName = act.bind("Nome della donante", to: .person(.fullName), of: donor.id)
        act.write(" dona ai due figli, che contestualmente accettano, la nuda proprietà di entrambi gli immobili. A ")
        act.bind("Nome della prima donataria", to: .person(.fullName), of: daughter.id)
        act.write(" spetta la quota indivisa di ")
        let daughterShare = act.link("Quota della prima donataria", type: .text, section: "Attribuzioni", value: "due terzi (2/3)")
        act.write(". A ")
        act.bind("Nome del secondo donatario", to: .person(.fullName), of: son.id)
        act.write(" spetta la quota indivisa di ")
        let sonShare = act.link("Quota del secondo donatario", type: .text, section: "Attribuzioni", value: "un terzo (1/3)")
        act.paragraph(". La donazione è effettuata per spirito di liberalità. Le accettazioni sono rese personalmente nel medesimo atto, con il consenso espresso alla riserva e alla clausola di riversibilità.")
        act.article(4, "Riserva di usufrutto e gestione dei beni")
        act.link(donorName)
        act.paragraph(" riserva a sé, ai sensi dell’articolo 796 del codice civile, l’usufrutto vitalizio sull’intero dei due immobili. La donante conserva la detenzione materiale e la facoltà di abitare, utilizzare l’autorimessa e percepire eventuali frutti nei limiti del suo diritto. I donatari acquistano da oggi la nuda proprietà. Alla morte dell’usufruttuaria il diritto si estinguerà e la piena proprietà si consoliderà nelle corrispondenti quote, salvo gli effetti di eventi precedenti.")
        act.paragraph("Le parti danno atto della consegna ai donatari dell’inventario descrittivo simulato B e convengono di conservare un verbale fotografico dello stato dei beni. Manutenzione ordinaria, custodia e spese del godimento competono all’usufruttuaria. Per riparazioni straordinarie, interessi sulle relative somme e obblighi nei confronti del condominio si applicano le disposizioni di legge, ferma la responsabilità per il deterioramento causato dall’omessa manutenzione ordinaria. Chi riceve convocazioni o richieste relative a lavori straordinari ne dà tempestiva comunicazione agli altri titolari.")
        act.article(5, "Riversibilità e rapporti successori")
        act.paragraph("Ai sensi dell’articolo 791 del codice civile, la donante stipula la riversibilità esclusivamente a proprio favore per il caso di premorienza di ciascun donatario. L’evento opera sulla sola quota donata al premorto e comprende il caso in cui egli lasci discendenti. La quota dell’altro donatario resta regolata da questa donazione. La clausola sarà espressamente menzionata nella formalità. Al verificarsi dell’evento, i soggetti interessati cureranno la relativa pubblicità con la documentazione idonea.")
        act.paragraph("La donante dispensa entrambi i figli dalla collazione nei limiti della porzione disponibile. Resta ferma la disciplina della riserva e delle azioni dei legittimari. Le parti danno atto che le stime che seguono descrivono il valore odierno del caso e che le operazioni successorie eventualmente necessarie si svolgeranno secondo le regole e i valori applicabili a quel momento.")
        act.article(6, "Valori dichiarati e riparto")
        act.write("Valore convenzionale della piena proprietà ")
        act.link("Valore piena proprietà", type: .amount, section: "Stima", value: "390.000,00")
        act.write(", di cui ")
        act.link("Valore pieno dell’abitazione", type: .amount, section: "Stima", value: "360.000,00")
        act.write(" per l’abitazione e ")
        act.link("Valore pieno dell’autorimessa", type: .amount, section: "Stima", value: "30.000,00")
        act.paragraph(" per l’autorimessa.")
        act.write("Le parti stimano economicamente la nuda proprietà in ")
        let bare = act.link("Valore nuda proprietà", type: .amount, section: "Stima", value: "273.000,00")
        act.write(" e l’usufrutto riservato in ")
        act.link("Valore usufrutto riservato", type: .amount, section: "Stima", value: "117.000,00")
        act.paragraph(". La liquidazione tributaria segue gli autonomi criteri di legge.")
        act.write("Sul convenzionale valore di ")
        act.link(bare)
        act.write(", la quota di ")
        act.link(daughterShare)
        act.write(" è stimata in ")
        act.link("Valore attribuzione prima donataria", type: .amount, section: "Stima", value: "182.000,00")
        act.write(" e la quota di ")
        act.link(sonShare)
        act.write(" in ")
        act.link("Valore attribuzione secondo donatario", type: .amount, section: "Stima", value: "91.000,00")
        act.paragraph(".")
        act.article(7, "Dichiarazioni edilizie, catastali e documenti dell’immobile")
        act.write("La donante indica quali titoli del fabbricato ")
        act.link("Titoli edilizi", type: .text, section: "Verifiche immobiliari",
                 value: "concessione edilizia del Comune di Roma n. 392/1996 e variante n. 171/1998")
        act.paragraph(". Dichiara che i dati catastali e le planimetrie richiamate corrispondono allo stato di fatto secondo le disposizioni vigenti. Le intestazioni catastali sono state raffrontate ai registri immobiliari. Ai donatari sono consegnati, nel caso, il regolamento condominiale, l’ultimo riparto deliberato e copia dell’attestato energetico dell’abitazione.")
        act.article(8, "Adempimenti e chiusura")
        act.paragraph("Le spese dell’atto sono sostenute dai donatari in proporzione alle rispettive quote, ferma la disciplina verso l’erario. È richiesta la trascrizione del trasferimento della nuda proprietà con evidenza della riserva e della clausola di riversibilità. Gli allegati citati identificano documenti simulati. Dell’atto ho dato lettura ai comparenti alla presenza dei testimoni e tutti lo approvano. Le sottoscrizioni sono rappresentate nel facsimile.")
        let records = NotarialRecords(details: AdditionalSamples.details("03/12/2026", repertoire: "DEMO-DON-31"),
                                      participants: [donor, daughter, son] + AdditionalSamples.witnesses(),
                                      properties: [home, garage])
        return AdditionalSamples.finish(act, id: id, title: "Donazione immobiliare con riserva di usufrutto", records: records)
    }
}
