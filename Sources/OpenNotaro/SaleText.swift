import Foundation

struct SaleText {
    let sale: SaleData
    let records: NotarialRecords

    static let invisible = "\u{2060}"

    func render(_ section: SaleSection) -> String {
        switch section {
        case .parties: parties()
        case .transfer: transfer()
        case .assets: assets()
        case .origins: origins()
        case .burdens: burdens()
        case .technical: technical()
        case .payments: payments()
        case .possession: possession()
        case .tax: tax()
        case .special: special()
        case .closing: closing()
        }
    }

    private func block(_ pieces: [String?], separator: String = "\n") -> String {
        pieces.compactMap { $0?.filled }.joined(separator: separator)
    }

    private func missing(_ label: String) -> String { "⟦\(label)⟧" }
    private func required(_ values: SaleAnswers, _ key: String, _ label: String) -> String {
        values[key]?.filled ?? missing(label)
    }

    private func sentence(_ text: String) -> String {
        guard let last = text.last, !".!?".contains(last) else { return text }
        return text + "."
    }

    private func detail(_ values: SaleAnswers, _ key: String, _ prefix: String) -> String? {
        values[key]?.filled.map { sentence(prefix + " " + $0) }
    }

    private func money(_ values: SaleAnswers, _ key: String, _ label: String) -> String {
        FieldDefinition(name: label, section: "", type: .amount).formatted(values[key, default: ""]) ?? missing(label)
    }

    private func date(_ values: SaleAnswers, _ key: String, _ label: String) -> String {
        values[key].flatMap(ItalianDate.parse).map(ItalianDate.readable) ?? missing(label)
    }

    private func asset(_ row: SaleAnswers, _ key: String = "asset") -> String? {
        guard row[key]?.filled != nil else { return nil }
        return records.properties.first { $0.id == sale.reference(key, in: row) }?.name ?? missing("Immobile da ricollegare")
    }

    private func party(_ row: SaleAnswers, _ key: String, _ kind: SaleInput.Kind) -> String? {
        guard row[key]?.filled != nil else { return nil }
        return sale.people(for: kind, records: records).first { $0.id == sale.reference(key, in: row) }
            .map(sale.partyName) ?? missing("Soggetto da ricollegare")
    }

    private func rows(_ table: SaleTable) -> [SaleRow] { sale.rows[table, default: []] }
    private func main(_ section: SaleSection) -> SaleAnswers { sale.answers[section, default: [:]] }

    private func parties() -> String {
        let data = main(.parties)
        let appearing = records.participants.filter { sale.subject($0).presence == .appearing }
        let details = records.details
        let opener: String
        if let location = data["place"]?.filled {
            let when = ItalianDate.parse(details.date).map(ItalianDate.inWords) ?? missing("Data dell’atto")
            let name = details.notary.filled ?? missing("Nome del notaio")
            let seat = details.seat.filled ?? missing("Sede notarile")
            let district = details.district.filled ?? missing("Distretto notarile")
            let title = details.notarySex == .female ? "notaia" : "notaio"
            let registration = details.notarySex == .female ? "iscritta" : "iscritto"
            opener = "Il giorno \(when), in \(location), avanti a me \(title) \(name), \(title) in \(seat), \(registration) al Distretto Notarile di \(district), \(details.appearanceFormula(appearing))."
        } else {
            opener = details.introduction(participants: appearing) ?? missing("Dati dell’apertura notarile")
        }
        let appearances = appearing.map { person in
            let note = sale.subject(person).note.filled
            return block([sentence(person.text.filled ?? missing("Dati del comparente")), note.map(sentence)])
        }
        let mentioned = records.participants.filter { sale.subject($0).presence == .mentioned }.map { person in
            let information = sale.subject(person).note.filled ?? person.roleText.filled ?? missing("Ragione della menzione")
            return sentence("È menzionato quale soggetto non comparente \(person.name.filled ?? missing("Nominativo")), \(information)")
        }
        let represented = records.participants.filter { sale.subject($0).presence == .represented }.map { person in
            let mode = sale.subject(person)
            let representative = appearing.first { $0.id == mode.representative }?.name.filled ?? missing("Rappresentante comparente")
            var principal = person
            principal.representation = nil
            return sentence("Interviene per il tramite di \(representative) il soggetto \(principal.text.filled ?? missing("Rappresentato")), in forza di \(mode.authority.filled ?? missing("Titolo ed estremi dei poteri"))")
        }
        let assistance = note(data, key: "assistance", label: "Assistenza all’atto", prefix: "Assistenza all’atto")
        return block([opener, appearances.isEmpty ? missing("Comparizioni") : block(appearances),
                      block(represented), block(mentioned), assistance,
                      detail(data, "language", "Lingua e traduzione."),
                      detail(data, "formalities", "Ulteriori formalità personali.")], separator: "\n\n")
    }

    private func note(_ data: SaleAnswers, key: String, label: String, prefix: String) -> String {
        sentence("\(prefix) — \(required(data, key, label))")
    }

    private func transfer() -> String {
        let data = main(.transfer)
        let list = rows(.rights).map { row -> String in
            let a = row.answers
            let seller = party(a, "seller", .seller) ?? missing("Dante causa")
            let buyer = party(a, "buyer", .buyer) ?? missing("Avente causa")
            let name = asset(a) ?? missing("Bene")
            let right = required(a, "right", "Diritto").lowercased()
            let share = required(a, "share", "Quota")
            return block([sentence("\(seller) aliena a \(buyer), che acquista, il diritto di \(right) per la quota di \(share) sul bene \(name)"),
                          detail(a, "duration", "Durata e modalità di esercizio."), detail(a, "terms", "Precisazioni.")])
        }
        return block([list.isEmpty ? missing("Trasferimenti") : block(list, separator: "\n\n"),
                      note(data, key: "effects", label: "Decorrenza", prefix: "Decorrenza degli effetti"),
                      data["effects"] != "Immediata" ? detail(data, "condition", "Pattuizione sugli effetti.") : nil,
                      detail(data, "terms", "Pattuizioni sul perimetro del trasferimento.")], separator: "\n\n")
    }

    private func assets() -> String {
        if records.properties.isEmpty { return missing("Identificazione dei beni") }
        return records.properties.map { original in
            var property = original
            property.right = ""
            property.share = ""
            let a = sale.assets[property.id, default: [:]]
            let isAccessory = a["use"] == "Pertinenza"
            return block([sentence(property.text),
                          note(a, key: "use", label: "Destinazione", prefix: "Destinazione"),
                          a["use"] == "Altro" ? detail(a, "useDetails", "Destinazione dichiarata.") : nil,
                          isAccessory ? asset(a, "main").map { sentence("Bene principale — " + $0) } : nil,
                          isAccessory ? detail(a, "externalMain", "Bene principale esterno.") : nil,
                          detail(a, "commons", "Parti comuni e accessi."), detail(a, "scope", "Precisazioni sul bene.")])
        }.joined(separator: "\n\n")
    }

    private func origins() -> String {
        let data = main(.origins)
        let list = rows(.origins).map { row -> String in
            let a = row.answers
            return block([sentence("\(required(a, "kind", "Tipo di provenienza")) del \(date(a, "date", "Data")) per \(asset(a) ?? "i beni indicati")"),
                          note(a, key: "title", label: "Titolo", prefix: "Titolo"),
                          note(a, key: "registration", label: "Pubblicità del titolo", prefix: "Pubblicità del titolo"),
                          a["kind"] == "Successione" ? detail(a, "succession", "Devoluzione e accettazione.") : nil,
                          a["kind"] == "Donazione" ? detail(a, "gift", "Provenienza donativa e verifiche.") : nil,
                          detail(a, "notes", "Precisazioni.")])
        }
        return block([list.isEmpty ? missing("Titoli di provenienza") : block(list, separator: "\n\n"),
                      sentence("Ispezioni ipotecarie del \(date(data, "searchDate", "Data delle ispezioni"))"),
                      note(data, key: "continuity", label: "Verifica continuità", prefix: "Continuità"),
                      data["continuity"] == "Formalità integrativa prevista" ? detail(data, "continuityDetail", "Formalità integrativa.") : nil,
                      detail(data, "searchDetail", "Esiti ulteriori delle ispezioni.")], separator: "\n\n")
    }

    private func burdens() -> String {
        let data = main(.burdens)
        if data["state"] == SaleSchema.clear {
            return block(["La parte venditrice dichiara che sui beni non gravano formalità pregiudizievoli o vincoli da dichiarare.",
                          detail(data, "scope", "Precisazioni sulla garanzia.")])
        }
        guard data["state"] == SaleSchema.burdensPresent else {
            return missing("Esito delle verifiche su gravami e vincoli")
        }
        let list = rows(.burdens).map { row -> String in
            let a = row.answers
            let mortgage = SaleSchema.mortgageTypes.contains(a["kind", default: ""])
            let action = a["action"]
            let registry = block([a["registry"]?.filled,
                                  a["registryDate"]?.filled.map { _ in date(a, "registryDate", "Data della formalità") },
                                  a["generalNumber"]?.filled.map { "R.G. " + $0 },
                                  a["particularNumber"]?.filled.map { "R.P. " + $0 }], separator: " · ")
            return block([sentence("\(required(a, "kind", "Formalità")) per \(asset(a) ?? "i beni indicati"), a favore di \(required(a, "subject", "Beneficiario o creditore"))"),
                          note(a, key: "reference", label: "Estremi della formalità", prefix: "Estremi della formalità"),
                          registry.filled.map { sentence("Pubblicità immobiliare — " + $0) },
                          mortgage ? detail(a, "rank", "Grado ipotecario.") : nil,
                          mortgage && a["secured"]?.filled != nil ? sentence("Importo iscritto \(money(a, "secured", "Importo iscritto"))") : nil,
                          mortgage && (a["residual"]?.filled != nil || action == SaleSchema.assumeMortgage)
                            ? sentence("Residuo o importo estintivo \(money(a, "residual", "Capitale residuo"))") : nil,
                          note(a, key: "action", label: "Trattamento", prefix: "Trattamento"),
                          note(a, key: "detail", label: "Titoli, assensi e modalità di attuazione", prefix: "Attuazione"),
                          action == SaleSchema.assumeMortgage ? detail(a, "bank", "Effetti verso il creditore.") : nil])
        }
        return block([list.isEmpty ? missing("Descrizione dei gravami presenti") : block(list, separator: "\n\n"),
                      detail(data, "scope", "Precisazioni sulla garanzia."),
                      detail(data, "consents", "Assensi e interventi collegati.")], separator: "\n\n")
    }

    private func technical() -> String {
        if records.properties.isEmpty { return missing("Dichiarazioni tecniche per immobile") }
        return records.properties.map { property in
            let a = sale.technical[property.id, default: [:]]
            let text = property.kind == .land ? landText(a) : buildingText(a)
            return block([sentence(property.name), text])
        }.joined(separator: "\n\n")
    }

    private func buildingText(_ a: SaleAnswers) -> String {
        var lines: [String?] = [
            note(a, key: "urban", label: "Titoli edilizi", prefix: "Regime edilizio"),
            a["urban"] == "Inizio anteriore al 1° settembre 1967" ? detail(a, "earlier", "Dichiarazione sull’inizio dell’opera.")
                : a["urban"] != SaleSchema.review ? detail(a, "titles", "Titoli edilizi dichiarati.") : nil,
            note(a, key: "deviations", label: "Esito verifica difformità", prefix: "Risultanze sulle difformità")
        ]
        if SaleSchema.building.first(where: { $0.id == "deviationDetail" })?.visible(in: a) == true {
            lines.append(detail(a, "deviationDetail", "Relazione o provvedimento."))
        }
        switch a["cadastre"] {
        case "Dichiarazione degli intestatari":
            lines.append("Gli intestatari dichiarano la conformità allo stato di fatto dei dati catastali e della planimetria depositata.")
        case "Attestazione del tecnico":
            lines.append("La conformità allo stato di fatto dei dati catastali e della planimetria è attestata dal tecnico abilitato indicato di seguito.")
        case "Regime speciale": lines.append("Le parti richiamano il regime catastale specificato di seguito.")
        default: lines.append(missing("Dichiarazione o attestazione catastale"))
        }
        lines += [
            SaleSchema.building.first(where: { $0.id == "plan" })?.visible(in: a) == true ? detail(a, "plan", "Planimetria e documentazione.") : nil,
            note(a, key: "cadastreOwners", label: "Verifica delle intestazioni", prefix: "Intestazioni catastali"),
            a["cadastreOwners"] == "Esito documentato a parte" ? detail(a, "cadastreOwnerDetail", "Esito del confronto.") : nil
        ]
        switch a["energy"] {
        case SaleSchema.attached: lines.append(note(a, key: "energyDetails", label: "Estremi e dichiarazioni APE", prefix: "Prestazione energetica e attestato allegato"))
        case SaleSchema.legalException: lines.append(note(a, key: "energyException", label: "Presupposto dell’esclusione APE", prefix: "Esclusione motivata dall’APE"))
        default: lines.append(missing("Verifica APE"))
        }
        lines += [note(a, key: "occupancy", label: "Agibilità", prefix: "Agibilità"),
                  a["occupancy"] != SaleSchema.review ? detail(a, "occupancyDetail", "Documentazione e pattuizioni.") : nil,
                  detail(a, "utilities", "Impianti e documentazione.")]
        return block(lines)
    }

    private func landText(_ a: SaleAnswers) -> String {
        let cdu: String
        switch a["cdu"] {
        case SaleSchema.attached: cdu = sentence("Si allega il certificato di destinazione urbanistica del \(date(a, "cduDate", "Data CDU")), \(required(a, "cduReference", "Estremi del CDU"))")
        case SaleSchema.legalException: cdu = note(a, key: "cduException", label: "Esclusione dal CDU", prefix: "Presupposto dell’esclusione dal CDU")
        default: cdu = missing("Verifica del certificato di destinazione urbanistica")
        }
        return block([note(a, key: "zoning", label: "Destinazione urbanistica", prefix: "Destinazione urbanistica"),
                      cdu, a["cdu"] == SaleSchema.attached ? detail(a, "cduChanges", "Dichiarazione sulle modifiche.") : nil,
                      detail(a, "landNotes", "Precisazioni sul fondo.")])
    }

    private func payments() -> String {
        let data = main(.payments)
        let payments = rows(.payments).map { row -> String in
            let a = row.answers
            let parties = block([party(a, "payer", .party).map { "da " + $0 },
                                 party(a, "payee", .party).map { "a favore di " + $0 }], separator: " ")
            let title = [required(a, "kind", "Modalità di pagamento"), money(a, "amount", "Importo della voce"),
                         required(a, "status", "Tempo di pagamento"), parties.filled].compactMap { $0 }
            let references = block([a["executionDate"]?.filled.map { _ in date(a, "executionDate", "Data o scadenza") },
                                    a["institution"]?.filled, a["identifier"]?.filled], separator: " · ")
            return block([sentence(title.joined(separator: " · ")),
                          references.filled.map(sentence),
                          note(a, key: "detail", label: "Estremi analitici della voce", prefix: "Estremi"),
                          a["status"] == "Da eseguire dopo" ? detail(a, "security", "Garanzie e condizioni.") : nil])
        }
        let prior = data["prior"] == "Richiamato" ? sentence("È richiamato il contratto preliminare del \(date(data, "priorDate", "Data del preliminare")), \(required(data, "priorDetail", "Estremi del preliminare"))") : nil
        let brokers: String?
        switch data["agency"] {
        case "Senza mediazione": brokers = "Le parti dichiarano di non essersi avvalse di mediazione."
        case "Con mediazione":
            let list = rows(.agency).map { row -> String in
                let a = row.answers
                return block([sentence("Mediazione di \(required(a, "name", "Mediatore")), \(required(a, "identifiers", "Identificativi del mediatore"))"),
                              sentence("Per \(required(a, "party", "Parte tenuta alla provvigione")), provvigione di \(money(a, "amount", "Provvigione"))"),
                              note(a, key: "detail", label: "Estremi della provvigione e pagamento", prefix: "Estremi")])
            }
            brokers = list.isEmpty ? missing("Dati dei mediatori") : block(list)
        default: brokers = missing("Dichiarazioni sulla mediazione")
        }
        let receipt: String
        switch data["receipt"] {
        case "Per le somme già incassate": receipt = "La parte venditrice rilascia quietanza per le sole somme che dichiara di avere effettivamente incassato."
        case "Da rilasciare separatamente": receipt = "La quietanza sarà resa separatamente secondo l’avvenuto pagamento."
        case "Con pattuizione specifica": receipt = note(data, key: "receiptDetail", label: "Pattuizione sulla quietanza", prefix: "Quietanza")
        default: receipt = missing("Quietanza")
        }
        let legalMortgage: String
        switch data["legalMortgage"] {
        case "Rinuncia espressa": legalMortgage = "La parte venditrice rinuncia all’ipoteca legale spettantele per questa vendita."
        case "Riservata", "Regime specifico":
            legalMortgage = note(data, key: "legalMortgageDetails", label: "Trattamento dell’ipoteca legale", prefix: "Ipoteca legale")
        default: legalMortgage = missing("Ipoteca legale")
        }
        return block([sentence("Il corrispettivo complessivo è convenuto in \(money(data, "total", "Prezzo"))"),
                      detail(data, "allocation", "Ripartizione del prezzo."), prior,
                      payments.isEmpty ? missing("Modalità analitiche di pagamento") : block(payments, separator: "\n\n"),
                      data["deposit"] == "Con incarico di deposito" ? note(data, key: "release", label: "Incarico e condizioni per lo svincolo", prefix: "Deposito sul conto dedicato") : nil,
                      receipt, legalMortgage, brokers], separator: "\n\n")
    }

    private func possession() -> String {
        let a = main(.possession)
        let condominium = a["condominium"] == "Dati condominiali da dichiarare"
        return block([note(a, key: "delivery", label: "Consegna e possesso", prefix: "Consegna"),
                      ["Anticipata", "Differita"].contains(a["delivery"] ?? "") ? detail(a, "deliveryDate", "Data o criterio di consegna.") : nil,
                      detail(a, "deliveryTerms", "Pattuizioni sul possesso."),
                      note(a, key: "occupation", label: "Stato di occupazione", prefix: "Stato di occupazione"),
                      ["Locato", "In comodato", "Occupato ad altro titolo"].contains(a["occupation"] ?? "") ? detail(a, "occupationDetail", "Titolo di godimento e subentro.") : nil,
                      condominium ? detail(a, "administrator", "Amministrazione e attestazioni condominiali.") : nil,
                      condominium ? detail(a, "expenses", "Spese, riparto e regolamento.") : nil,
                      detail(a, "warranty", "Garanzie e pattuizioni particolari.")], separator: "\n\n")
    }

    private func tax() -> String {
        let a = main(.tax)
        return block([note(a, key: "regime", label: "Regime fiscale", prefix: "Regime tributario"),
                      ["Cessione soggetta a IVA", "Cessione esente IVA", "Regime misto o particolare"].contains(a["regime"] ?? "")
                        ? detail(a, "regimeDetails", "Presupposti e applicazione.") : nil,
                      a["firstHome"] == "Richiesta espressa" ? note(a, key: "firstHomeDetail", label: "Dichiarazioni prima casa", prefix: "Richiesta di agevolazione prima casa") : nil,
                      a["value"] == "Richiesto" ? sentence("L’acquirente richiede, per i beni e le quote ammissibili, il regime del prezzo-valore. La base catastale dichiarata è \(money(a, "base", "Base catastale"))") : nil,
                      a["value"] == "Richiesto" ? detail(a, "baseScope", "Ambito della richiesta.") : nil,
                      detail(a, "specialRules", "Ulteriori dichiarazioni fiscali."),
                      note(a, key: "expenses", label: "Spese dell’atto", prefix: "Spese e formalità"),
                      a["expenses"] == "Riparto pattuito" ? detail(a, "expensesDetail", "Riparto concordato.") : nil], separator: "\n\n")
    }

    private func special() -> String {
        let text = sale.special.map { entry -> String in
            guard let definition = entry.definition else { return missing("Caso particolare da verificare") }
            let a = entry.answers
            let heading = asset(a).map { definition.title + " · " + $0 } ?? definition.title
            let details = definition.inputs.dropFirst().compactMap { input -> String? in
                let value = a[input.id]?.filled ?? (input.required ? missing(input.label) : nil)
                return value.map(sentence)
            }
            return block([sentence(heading)] + details)
        }.joined(separator: "\n\n")
        return text.isEmpty ? Self.invisible : text + "\n\n"
    }

    private func closing() -> String {
        let a = main(.closing)
        let attachments = rows(.attachments).map { row -> String in
            let x = row.answers
            let detail = x["reference"]?.filled.map { " (" + $0 + ")" } ?? ""
            return sentence("Allegato \(required(x, "label", "Contrassegno")) — \(required(x, "title", "Documento"))\(detail)")
        }
        let reading: String?
        switch a["reading"] {
        case "Nessun allegato": reading = nil
        case "Lettura eseguita": reading = "È stata data lettura degli allegati."
        case "Dispensa documentata": reading = "Le parti dispensano il notaio dalla lettura degli allegati nei limiti consentiti."
        default: reading = missing("Lettura degli allegati")
        }
        return block([block(attachments), reading,
                      a["notes"]?.filled.map(sentence) ?? "Richiesto ho ricevuto il presente atto. Ne ho dato lettura ai comparenti, che lo approvano e lo sottoscrivono con me notaio.",
                      a["time"]?.filled.map { sentence("Ora della sottoscrizione " + $0) }], separator: "\n\n")
    }
}
