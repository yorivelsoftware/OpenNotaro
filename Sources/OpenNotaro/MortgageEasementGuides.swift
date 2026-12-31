import Foundation

extension GuideCatalog {
    static let mortgage: [GuideSection] = [
        GuideSection(id: "loan", title: "Mutuante e credito", icon: "building.columns", heading: "Parti, capitale e destinazione del finanziamento",
            form: GuideForm(inputs: [
                .init("lender", "Mutuante o procuratore della banca", .party, required: true),
                .init("principal", "Capitale complessivo del mutuo", .amount, required: true),
                .init("purpose", "Destinazione del finanziamento", .prose, required: true),
                .init("regime", "Regime del contratto", .choice(["Mutuo ordinario", "Credito immobiliare ai consumatori", "Mutuo fondiario", "Regime specifico"]), required: true),
                .init("regimeDetails", "Presupposti del regime, documenti informativi e condizioni", .prose, required: true)
            ], paragraphs: [
                .init("Il mutuante {lender} concede ai mutuatari di seguito indicati un finanziamento di {principal} destinato a {purpose}"),
                .init("Le parti indicano quale regime applicabile «{regime}» e richiamano i relativi presupposti e documenti: {regimeDetails}")
            ]), tables: [
                GuideTable(id: "borrowers", title: "Mutuatari", singular: "Mutuatario", form: GuideForm(inputs: [
                    .init("person", "Mutuatario", .party, required: true),
                    .init("liability", "Responsabilità, quote o solidarietà", .prose, required: true)
                ], paragraphs: [.init("{person} accetta il finanziamento e si obbliga alla restituzione secondo il seguente assetto: {liability}")]))
            ]),
        GuideSection(id: "amortization", title: "Tassi e ammortamento", icon: "calendar", heading: "Interessi, ammortamento e rimborso",
            form: GuideForm(inputs: [
                .init("rateType", "Regime degli interessi", .choice(["Tasso fisso", "Tasso variabile", "Tasso misto"]), required: true),
                .init("fixed", "Tasso annuo nominale (es. 3,60%)", required: true, when: .init("rateType", "Tasso fisso")),
                .init("indexed", "Indice, rilevazione, spread, revisione ed eventuali limiti", .prose, required: true, when: .init("rateType", "Tasso variabile")),
                .init("mixed", "Periodi, condizioni di passaggio e criterio di calcolo", .prose, required: true, when: .init("rateType", "Tasso misto")),
                .init("periods", "Numero e periodicità delle rate", required: true),
                .init("first", "Prima scadenza nominale", .date, required: true),
                .init("last", "Scadenza finale", .date, required: true),
                .init("plan", "Piano, arrotondamenti e addebito", .prose, required: true),
                .init("costs", "TAEG o altro indicatore applicabile e voci di costo", .prose, required: true),
                .init("default", "Mora, inadempimento, rimborso anticipato e rimedi", .prose, required: true)
            ], paragraphs: [
                .init("Il tasso fisso annuo nominale è pari a {fixed}", when: .init("rateType", "Tasso fisso")),
                .init("Gli interessi a tasso variabile sono determinati come segue: {indexed}", when: .init("rateType", "Tasso variabile")),
                .init("Il finanziamento è a tasso misto con la seguente articolazione: {mixed}", when: .init("rateType", "Tasso misto")),
                .init("Il rimborso è articolato in {periods}. La prima scadenza nominale è il {first} e la scadenza finale è il {last}. Il piano e le modalità di addebito sono i seguenti: {plan}"),
                .init("Le condizioni economiche complessive e le relative voci di costo sono: {costs}"),
                .init("In materia di mora, inadempimento e rimborso anticipato si conviene quanto segue, salve le norme inderogabili: {default}")
            ])),
        GuideSection(id: "disbursement", title: "Erogazione e quietanze", icon: "arrow.left.arrow.right", heading: "Erogazione e destinazione delle somme", tables: [
            GuideTable(id: "tranches", title: "Erogazioni o tranches programmate", singular: "Erogazione", form: GuideForm(inputs: [
                .init("amount", "Importo", .amount, required: true),
                .init("receiver", "Destinatario della somma", .party, required: true),
                .init("status", "Modalità di erogazione", .choice(["Già resa disponibile", "Differita o condizionata", "Per stato avanzamento lavori"]), required: true),
                .init("instructions", "Contabile e quietanza, oppure condizioni e tempi di svincolo", .prose, required: true)
            ], paragraphs: [
                .init("L’importo di {amount} è stato messo a disposizione di {receiver}. Modalità e quietanza: {instructions}", when: .init("status", "Già resa disponibile")),
                .init("L’importo di {amount} sarà messo a disposizione di {receiver} una volta soddisfatte le seguenti condizioni: {instructions}", when: .init("status", "Differita o condizionata", "Per stato avanzamento lavori"))
            ]))
        ]),
        GuideSection(id: "security", title: "Ipoteche e grado", icon: "lock.shield", heading: "Concessione delle ipoteche e limiti di garanzia",
            form: GuideForm(inputs: [
                .init("release", "Durata, rinnovo, estinzione e cancellazione", .prose, required: true)
            ], paragraphs: [.init("Durata e gestione delle iscrizioni, con le cancellazioni o liberazioni richieste nei casi applicabili: {release}")]),
            tables: [
                GuideTable(id: "mortgages", title: "Beni gravati e concedenti", singular: "Ipoteca", form: GuideForm(inputs: [
                    .init("grantor", "Concedente ipoteca", .party, required: true),
                    .init("capacity", "Qualità del concedente", .choice(["Mutuatario", "Terzo datore d’ipoteca"]), required: true),
                    .init("asset", "Immobile gravato", .property, required: true),
                    .init("right", "Diritto e quota oggetto della concessione", required: true),
                    .init("cap", "Somma dell’iscrizione", .amount, required: true),
                    .init("grade", "Grado dell’iscrizione", .choice(["primo grado", "grado successivo"]), required: true),
                    .init("prior", "Formalità prioritarie e trattamento convenuto", .prose, required: true, when: .init("grade", "grado successivo")),
                    .init("scope", "Credito e accessori coperti, limiti e richiami alla nota", .prose, required: true)
                ], paragraphs: [
                    .init("{grantor}, quale {capacity}, concede in favore della parte mutuante ipoteca volontaria di {grade} sul diritto di {right} relativo a «{asset}», per la somma d’iscrizione di {cap}"),
                    .init("Formalità prioritarie: {prior}", when: .init("grade", "grado successivo")),
                    .init("La concessione del terzo ha natura di garanzia reale sul bene indicato. Eventuali obbligazioni personali richiedono un distinto titolo", when: .init("capacity", "Terzo datore d’ipoteca")),
                    .init("La garanzia è regolata, quanto al credito e agli accessori, come segue: {scope}")
                ]))
            ]),
        clauses([
            clause("surety", "Fideiussione personale con massimale", inputs: [
                .init("guarantor", "Fideiussore", .party, required: true),
                .init("cap", "Massimale complessivo", .amount, required: true),
                .init("terms", "Durata, obbligazioni garantite, escussione ed eccezioni", .prose, required: true)
            ], paragraphs: [.init("{guarantor} presta fideiussione, accettata dal mutuante, entro il massimale complessivo di {cap}, secondo quanto segue: {terms}")]),
            clause("insurance", "Assicurazione e destinazione dell’indennizzo", inputs: [
                .init("terms", "Coperture, libera scelta, polizza e vincolo applicabile", .prose, required: true)
            ], paragraphs: [.init("La copertura assicurativa e la destinazione dell’eventuale indennizzo sono disciplinate come segue: {terms}")]),
            clause("subrogation", "Surrogazione o estinzione di finanziamento precedente", inputs: [
                .init("terms", "Finanziamento, quietanza, provenienza della provvista e formalità", .prose, required: true)
            ], paragraphs: [.init("In relazione al finanziamento precedente e alle formalità coordinate con questo atto, le parti dichiarano: {terms}")]),
            clause("partialRelease", "Frazionamento, restrizione o liberazione parziale", inputs: [
                .init("terms", "Cespite, quota di debito, condizioni, titolo e pubblicità", .prose, required: true)
            ], paragraphs: [.init("Per gli eventuali adempimenti di frazionamento o liberazione parziale si conviene quanto segue: {terms}")])
        ])
    ]

    static let easement: [GuideSection] = [
        GuideSection(id: "route", title: "Fondi e tracciato", icon: "map", heading: "Fondi, titolari e costituzione del passaggio",
            tables: [
                GuideTable(id: "holders", title: "Titolari dei fondi", singular: "Titolare", form: GuideForm(inputs: [
                    .init("owner", "Titolare", .party, required: true),
                    .init("asset", "Fondo", .property, required: true),
                    .init("share", "Quota della piena proprietà", .fraction, required: true)
                ], paragraphs: [.init("{owner} interviene quale titolare per la quota di {share} della piena proprietà del fondo «{asset}»")])),
                GuideTable(id: "routes", title: "Rapporti di servitù", singular: "Tracciato", form: GuideForm(inputs: [
                    .init("dominant", "Fondo dominante", .property, required: true),
                    .init("servient", "Fondo servente", .property, required: true),
                    .init("use", "Modalità di passaggio", .choice(["pedonale", "carrabile", "pedonale e carrabile"]), required: true),
                    .init("benefit", "Utilità concreta del fondo dominante", .prose, required: true),
                    .init("layout", "Tracciato, accessi, vertici, larghezza e lunghezza", .prose, required: true),
                    .init("plan", "Tavola o documento di delimitazione", required: true),
                    .init("term", "Durata", .choice(["Perpetua", "A termine"]), required: true),
                    .init("end", "Termine della servitù", .date, required: true, when: .init("term", "A termine"))
                ], paragraphs: [
                    .init("I titolari del fondo «{servient}» costituiscono sul medesimo, a favore del fondo «{dominant}», i cui titolari accettano, servitù di passaggio {use}. L’utilità per il fondo dominante consiste in {benefit}"),
                    .init("Il peso è limitato al seguente tracciato, individuato anche nel documento {plan}: {layout}"),
                    .init("La servitù è costituita a tempo indeterminato", when: .init("term", "Perpetua")),
                    .init("La servitù è costituita fino al {end}", when: .init("term", "A termine"))
                ]))
            ]),
        GuideSection(id: "exercise", title: "Uso e manutenzione", icon: "key", heading: "Modalità di esercizio, manutenzione e limiti",
            form: GuideForm(inputs: [
                .init("users", "Utilizzatori, mezzi, fasce orarie o limiti", .prose, required: true),
                .init("access", "Accesso", .choice(["Libero", "Con cancello o dispositivo", "Con modalità concordate"]), required: true),
                .init("devices", "Consegna dei dispositivi, soccorso e accessi temporanei", .prose, required: true,
                      when: .init("access", "Con cancello o dispositivo", "Con modalità concordate")),
                .init("maintenance", "Riparto dei costi", .choice(["Criteri di legge", "Riparto convenzionale"]), required: true),
                .init("dominantShare", "Quota spese fondo dominante (es. 65/100)", .fraction, required: true, when: .init("maintenance", "Riparto convenzionale")),
                .init("servientShare", "Quota spese fondo servente (es. 35/100)", .fraction, required: true, when: .init("maintenance", "Riparto convenzionale")),
                .init("works", "Lavori, urgenze, avvisi e ripristini", .prose),
                .init("prohibitions", "Divieti specifici di sosta, deposito o aggravamento", .prose)
            ], paragraphs: [
                .init("Il passaggio è esercitato dai soggetti e con i mezzi di seguito indicati: {users}"),
                .init("L’accesso è libero nei limiti del titolo", when: .init("access", "Libero")),
                .init("L’accesso è regolato come segue: {devices}", when: .init("access", "Con cancello o dispositivo", "Con modalità concordate")),
                .init("Le opere e il relativo concorso alle spese seguono i criteri di legge", when: .init("maintenance", "Criteri di legge")),
                .init("Le spese per le opere di utilità comune sono ripartite per {dominantShare} a carico dei titolari del fondo dominante e per {servientShare} a carico dei titolari del fondo servente", when: .init("maintenance", "Riparto convenzionale")),
                .init("Interventi, comunicazioni e ripristini: {works}", ifFilled: "works"),
                .init("Limiti ulteriori di esercizio: {prohibitions}", ifFilled: "prohibitions")
            ])),
        GuideSection(id: "consideration", title: "Titolo e corrispettivo", icon: "eurosign.circle", heading: "Titolo della costituzione e corrispettivo",
            form: GuideForm(inputs: [
                .init("mode", "Titolo della costituzione", .choice(["Onerosa", "Gratuita con causa da indicare"]), required: true),
                .init("price", "Corrispettivo complessivo", .amount, required: true, when: .init("mode", "Onerosa")),
                .init("cause", "Causa concreta e forma della costituzione gratuita", .prose, required: true, when: .init("mode", "Gratuita con causa da indicare"))
            ], paragraphs: [
                .init("Per la costituzione della servitù è pattuito un corrispettivo complessivo di {price}", when: .init("mode", "Onerosa")),
                .init("La costituzione avviene a titolo gratuito con la seguente causa dichiarata: {cause}", when: .init("mode", "Gratuita con causa da indicare"))
            ]), tables: [
                GuideTable(id: "easementPayments", title: "Voci del corrispettivo", singular: "Pagamento", form: GuideForm(inputs: [
                    .init("payer", "Pagatore", .party, required: true),
                    .init("recipient", "Beneficiario", .party, required: true),
                    .init("amount", "Importo", .amount, required: true),
                    .init("status", "Stato del pagamento", .choice(["Ricevuto e quietanzato", "Da versare"]), required: true),
                    .init("date", "Scadenza", .date, required: true, when: .init("status", "Da versare")),
                    .init("proof", "Modalità e riferimenti del versamento", .prose, required: true)
                ], paragraphs: [
                    .init("{recipient} dichiara di avere ricevuto da {payer} {amount} e ne rilascia quietanza. Estremi del versamento: {proof}", when: .init("status", "Ricevuto e quietanzato")),
                    .init("{payer} verserà a {recipient} {amount} entro il {date}, secondo le seguenti modalità: {proof}", when: .init("status", "Da versare"))
                ]), gate: .init("mode", "Onerosa"))
            ]),
        clauses([
            clause("relocation", "Spostamento convenzionale del tracciato", inputs: [
                .init("terms", "Condizioni, tracciato sostitutivo, costi e formalità", .prose, required: true)
            ], paragraphs: [.init("Per le variazioni di tracciato le parti convengono quanto segue, ferme le facoltà previste dall’articolo 1068 del codice civile: {terms}")]),
            clause("subdivision", "Frazionamento dei fondi e limiti d’uso", inputs: [
                .init("terms", "Porzioni, percorsi e modalità di esercizio", .prose, required: true)
            ], paragraphs: [.init("In caso di divisione dei fondi restano ferme le regole di legge. Le parti precisano: {terms}")]),
            clause("landAssent", "Assenso di terzo o formalità anteriore", inputs: [
                .init("terms", "Titolare, titolo anteriore, consensi e grado", .prose, required: true)
            ], paragraphs: [.init("Quanto ai diritti o alle formalità anteriori sul fondo servente, si dà atto di quanto segue: {terms}")])
        ])
    ]
}
