import Foundation

extension GuideCatalog {
    static let donation: [GuideSection] = [
        GuideSection(id: "donation", title: "Liberalità e diritti", icon: "gift", heading: "Donazione, accettazione e diritti trasferiti",
            form: GuideForm(inputs: [
                .init("purpose", "Motivo della liberalità", .prose),
                .init("value", "Valore totale dei diritti donati", .amount, required: true),
                .init("basis", "Criteri di stima e documenti di riferimento", .prose, required: true)
            ], paragraphs: [
                .init("Il valore complessivo dichiarato dei diritti donati è {value}. Criteri di stima: {basis}"),
                .init("La liberalità è disposta per il seguente motivo: {purpose}", ifFilled: "purpose")
            ]), tables: [
                GuideTable(id: "gifts", title: "Attribuzioni", singular: "Attribuzione", form: GuideForm(inputs: [
                    .init("from", "Donante", .party, required: true),
                    .init("to", "Donatario", .party, required: true),
                    .init("asset", "Immobile", .property, required: true),
                    .init("right", "Diritto donato", .choice(["piena proprietà", "nuda proprietà", "usufrutto"]), required: true),
                    .init("share", "Quota del diritto (es. 2/3)", .fraction, required: true),
                    .init("value", "Valore della singola attribuzione", .amount, required: true),
                    .init("reserve", "Assetto dell’usufrutto", .choice(["Riserva vitalizia del donante", "Riserva del donante a termine", "Usufrutto preesistente o attribuito separatamente"]), required: true,
                          when: .init("right", "nuda proprietà")),
                    .init("end", "Termine della riserva", .date, required: true, when: .init("reserve", "Riserva del donante a termine")),
                    .init("existing", "Titolare, titolo ed estensione dell’usufrutto", .prose, required: true,
                          when: .init("reserve", "Usufrutto preesistente o attribuito separatamente")),
                    .init("usufructTerms", "Durata, decorrenza e modalità dell’usufrutto donato", .prose, required: true, when: .init("right", "usufrutto"))
                ], paragraphs: [
                    .init("{from}, per spirito di liberalità, dona a {to}, che accetta, la quota di {share} del diritto di {right} sul bene «{asset}», del valore dichiarato di {value}"),
                    .init("Il donante riserva a sé l’usufrutto vitalizio sulla quota attribuita", when: .init("reserve", "Riserva vitalizia del donante"), ifFilled: "right"),
                    .init("Il donante riserva a sé l’usufrutto sulla quota attribuita sino al {end}, salvo estinzione anteriore per legge", when: .init("reserve", "Riserva del donante a termine"), ifFilled: "right"),
                    .init("La nuda proprietà è regolata in rapporto all’usufrutto come segue: {existing}", when: .init("reserve", "Usufrutto preesistente o attribuito separatamente")),
                    .init("L’usufrutto donato è regolato come segue: {usufructTerms}", when: .init("right", "usufrutto"))
                ]))
            ]),
        GuideSection(id: "enjoyment", title: "Godimento e consegna", icon: "key", heading: "Godimento, possesso e spese del bene",
            form: GuideForm(inputs: [
                .init("delivery", "Modalità di consegna", .choice(["Immediata", "Differita a data convenuta", "Godimento trattenuto dall’usufruttuario", "Immobile occupato o locato"]), required: true),
                .init("date", "Data della consegna", .date, required: true, when: .init("delivery", "Differita a data convenuta")),
                .init("occupation", "Titolo di occupazione, canoni e gestione", .prose, required: true, when: .init("delivery", "Immobile occupato o locato")),
                .init("costs", "Custodia, manutenzione, spese ordinarie e straordinarie", .prose)
            ], paragraphs: [
                .init("Le parti dichiarano che la consegna materiale avviene contestualmente alla stipula", when: .init("delivery", "Immediata")),
                .init("La consegna materiale avverrà il {date}", when: .init("delivery", "Differita a data convenuta")),
                .init("Il godimento del bene resta all’usufruttuario nei limiti del suo diritto", when: .init("delivery", "Godimento trattenuto dall’usufruttuario")),
                .init("La detenzione e i rapporti di godimento in corso sono regolati come segue: {occupation}", when: .init("delivery", "Immobile occupato o locato")),
                .init("Quanto a custodia, manutenzione e spese, le parti convengono: {costs}", ifFilled: "costs")
            ])),
        clauses([
            clause("returnGift", "Riversibilità a favore del donante", inputs: [
                .init("scope", "Bene e quota cui si applica", .prose, required: true),
                .init("event", "Evento", .choice(["Premorienza del donatario", "Premorienza del donatario e dei suoi discendenti"]), required: true)
            ], paragraphs: [
                .init("Ai sensi dell’articolo 791 del codice civile le parti pattuiscono la riversibilità esclusivamente a favore del donante per {scope}, al verificarsi del seguente evento: {event}. La clausola sarà indicata nella nota di trascrizione")
            ]),
            clause("collation", "Dispensa da collazione", inputs: [
                .init("recipient", "Donatario beneficiario della dispensa", .party, required: true),
                .init("scope", "Attribuzioni cui si riferisce", .prose, required: true)
            ], paragraphs: [
                .init("Il donante dispensa {recipient} dalla collazione relativamente a {scope}, nei limiti della porzione disponibile")
            ]),
            clause("charge", "Onere a carico del donatario", inputs: [
                .init("recipient", "Donatario obbligato", .party, required: true),
                .init("burden", "Prestazione, termini, beneficiario e rimedi", .prose, required: true)
            ], paragraphs: [
                .init("La donazione a favore di {recipient} è gravata, nei limiti di legge, dal seguente onere: {burden}")
            ]),
            clause("inventory", "Inventario, garanzie e gestione dell’usufrutto", inputs: [
                .init("terms", "Inventario, eventuali esoneri, anticipazioni e spese", .prose, required: true)
            ], paragraphs: [.init("Per l’esercizio dell’usufrutto le parti convengono: {terms}")])
        ])
    ]

    static let division: [GuideSection] = [
        GuideSection(id: "estate", title: "Successione e quote", icon: "clock.arrow.circlepath", heading: "Apertura della successione e massa divisibile",
            form: GuideForm(inputs: [
                .init("deceased", "Generalità del defunto", required: true),
                .init("date", "Data di apertura della successione", .date, required: true),
                .init("place", "Ultimo domicilio del defunto", required: true),
                .init("basis", "Titolo della delazione", .choice(["Successione legittima", "Successione testamentaria", "Successione in parte testamentaria e in parte legittima"]), required: true),
                .init("will", "Testamento, pubblicazione o atti integrativi", .prose, required: true,
                      when: .init("basis", "Successione testamentaria", "Successione in parte testamentaria e in parte legittima")),
                .init("acceptance", "Accettazioni, trascrizioni e dichiarazione di successione", .prose, required: true),
                .init("value", "Valore netto della massa divisa", .amount, required: true),
                .init("scope", "Perimetro della divisione, altri beni e passività", .prose, required: true)
            ], paragraphs: [
                .init("La successione di {deceased} si è aperta il {date} con ultimo domicilio in {place}. Il titolo della delazione è: {basis}"),
                .init("Disposizioni testamentarie e relativi atti: {will}", when: .init("basis", "Successione testamentaria", "Successione in parte testamentaria e in parte legittima")),
                .init("Le accettazioni, la pubblicità e gli adempimenti successori risultano come segue: {acceptance}"),
                .init("La massa oggetto della divisione è determinata in {value}. Le parti ne precisano il perimetro come segue: {scope}")
            ]), tables: [
                GuideTable(id: "heirs", title: "Coeredi e quote di diritto", singular: "Coerede", form: GuideForm(inputs: [
                    .init("person", "Coerede", .party, required: true),
                    .init("share", "Quota di diritto nella massa divisa", .fraction, required: true)
                ], paragraphs: [.init("{person} partecipa alla divisione per la quota di {share}")]))
            ]),
        GuideSection(id: "lots", title: "Lotti e assegnazioni", icon: "square.split.2x2", heading: "Formazione dei lotti e assegnazioni",
            form: GuideForm(inputs: [.init("valuation", "Perizia o accordo sui valori", .prose, required: true)],
                            paragraphs: [.init("I condividenti approvano la formazione dei lotti e i valori determinati come segue: {valuation}")]),
            tables: [
                GuideTable(id: "assignments", title: "Beni assegnati", singular: "Assegnazione", form: GuideForm(inputs: [
                    .init("lot", "Denominazione del lotto (es. Lotto A)", required: true),
                    .init("recipient", "Condividente assegnatario", .party, required: true),
                    .init("asset", "Immobile assegnato", .property, required: true),
                    .init("right", "Diritto oggetto di assegnazione", .choice(["piena proprietà", "nuda proprietà", "usufrutto"]), required: true),
                    .init("share", "Quota del diritto assegnato (es. 1/1)", .fraction, required: true),
                    .init("value", "Valore dell’attribuzione del bene o della quota", .amount, required: true),
                    .init("terms", "Accessori, pesi e pattuizioni sulla consegna", .prose)
                ], paragraphs: [
                    .init("{lot}. È assegnata a {recipient}, che accetta, la quota di {share} del diritto di {right} sull’immobile «{asset}», del valore di {value}"),
                    .init("Precisazioni relative all’assegnazione: {terms}", ifFilled: "terms")
                ]))
            ]),
        GuideSection(id: "equalization", title: "Conguagli e ipoteca legale", icon: "eurosign.circle", heading: "Conguagli, pagamenti e ipoteca legale",
            form: GuideForm(inputs: [
                .init("mode", "Conguagli previsti", .choice(["Senza conguaglio", "Con conguaglio"]), required: true),
                .init("possession", "Presa di possesso, frutti e spese pregresse", .prose, required: true)
            ], paragraphs: [
                .init("Le attribuzioni sono convenute senza conguaglio", when: .init("mode", "Senza conguaglio")),
                .init("Possesso, rapporti anteriori e facoltà inerenti al godimento sono regolati come segue: {possession}")
            ]), tables: [
                GuideTable(id: "adjustments", title: "Pagamenti di conguaglio", singular: "Conguaglio", form: GuideForm(inputs: [
                    .init("debtor", "Coerede debitore", .party, required: true),
                    .init("creditor", "Coerede creditore", .party, required: true),
                    .init("amount", "Importo della voce", .amount, required: true),
                    .init("status", "Pagamento", .choice(["Quietanzato", "Differito"]), required: true),
                    .init("proof", "Modalità, estremi e quietanza", .prose, required: true, when: .init("status", "Quietanzato")),
                    .init("due", "Scadenza della singola rata o del saldo", .date, required: true, when: .init("status", "Differito")),
                    .init("guarantee", "Ipoteca legale", .choice(["Iscrizione richiesta", "Rinuncia espressa", "Altra regolazione da motivare"]), required: true),
                    .init("asset", "Bene assegnato al debitore da gravare", .property, required: true, when: .init("guarantee", "Iscrizione richiesta")),
                    .init("terms", "Accessori, rinuncia, quietanza o garanzie sostitutive", .prose, required: true)
                ], paragraphs: [
                    .init("Per conguaglio {debtor} deve a {creditor} {amount}"),
                    .init("Il creditore quietanza l’importo secondo le seguenti risultanze: {proof}", when: .init("status", "Quietanzato")),
                    .init("Il pagamento dovrà essere effettuato entro il {due}", when: .init("status", "Differito")),
                    .init("Si richiede l’iscrizione dell’ipoteca legale ex articolo 2817, numero 2, del codice civile sul bene «{asset}» assegnato al debitore: {terms}", when: .init("guarantee", "Iscrizione richiesta")),
                    .init("Il creditore rinuncia espressamente all’ipoteca legale relativa alla presente voce di conguaglio: {terms}", when: .init("guarantee", "Rinuncia espressa")),
                    .init("Le parti regolano la garanzia secondo quanto segue: {terms}", when: .init("guarantee", "Altra regolazione da motivare"))
                ]), required: false, gate: .init("mode", "Con conguaglio"))
            ]),
        clauses([
            clause("divisionWarranty", "Garanzie reciproche e molestie", inputs: [
                .init("terms", "Garanzie, comunicazioni e gestione delle contestazioni", .prose, required: true)
            ], paragraphs: [.init("Quanto alle garanzie tra condividenti per molestie o evizione, ferme le disposizioni di legge, si conviene: {terms}")]),
            clause("divisionalCreditors", "Intervento o opposizione di creditori", inputs: [
                .init("terms", "Creditori, titoli, consensi, iscrizioni o opposizioni", .prose, required: true)
            ], paragraphs: [.init("In merito all’intervento di creditori e all’opponibilità della divisione, le parti precisano: {terms}")]),
            clause("sharedParts", "Beni o diritti che restano comuni", inputs: [
                .init("scope", "Beni, quote e regole di uso o riparto", .prose, required: true)
            ], paragraphs: [.init("La presente divisione lascia in comune quanto segue, con la relativa disciplina: {scope}")])
        ])
    ]
}
