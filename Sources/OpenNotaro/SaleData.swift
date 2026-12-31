import Foundation

enum SalePresence: String, Codable, CaseIterable, Identifiable {
    case appearing, mentioned, represented, fileOnly
    var id: Self { self }

    var title: String {
        switch self {
        case .appearing: "Comparente"
        case .mentioned: "Menzionato, non comparente"
        case .represented: "Rappresentato da un comparente"
        case .fileOnly: "Solo nel fascicolo"
        }
    }
}

struct SaleSubject: Codable, Equatable {
    var presence = SalePresence.appearing
    var representative: UUID?
    var authority = ""
    var note = ""
}

struct SaleRow: Codable, Equatable, Identifiable {
    var id = UUID()
    var answers: SaleAnswers = [:]
}

struct SaleSpecialEntry: Codable, Equatable, Identifiable {
    var id = UUID()
    let kind: String
    var answers: SaleAnswers = [:]

    var definition: SaleSpecialCase? { SaleSpecialCase.all.first { $0.id == kind } }
}

struct SaleData: Codable, Equatable {
    var answers: [SaleSection: SaleAnswers] = [:]
    var subjects: [UUID: SaleSubject] = [:]
    var assets: [UUID: SaleAnswers] = [:]
    var technical: [UUID: SaleAnswers] = [:]
    var rows: [SaleTable: [SaleRow]] = [:]
    var special: [SaleSpecialEntry] = []

    func subject(_ person: Participant) -> SaleSubject { subjects[person.id] ?? SaleSubject() }

    func people(for kind: SaleInput.Kind, records: NotarialRecords) -> [Participant] {
        records.participants.filter { person in
            let status = subject(person).presence
            switch kind {
            case .seller:
                return person.role == .seller && (status == .appearing || status == .represented)
            case .buyer:
                return person.role == .buyer && (status == .appearing || status == .represented)
            default:
                return status != .fileOnly
            }
        }
    }

    func partyName(_ person: Participant) -> String {
        subject(person).presence == .represented ? person.name : person.partyName ?? person.name
    }

    func reference(_ key: String, in data: SaleAnswers) -> UUID? {
        data[key].flatMap(UUID.init(uuidString:))
    }

    static func amount(_ raw: String?) -> Decimal? {
        guard let raw = raw?.filled,
              raw.range(of: #"^(?:[0-9]+|[0-9]{1,3}(?:\.[0-9]{3})+)(?:,[0-9]{1,2})?$"#,
                        options: .regularExpression) != nil else { return nil }
        return Decimal(string: raw.replacingOccurrences(of: ".", with: ""), locale: Locale(identifier: "it_IT"))
    }

    static func fraction(_ raw: String?) -> Decimal? {
        guard let parts = raw?.split(separator: "/", omittingEmptySubsequences: false), parts.count == 2,
              let numerator = Int(parts[0].trimmingCharacters(in: .whitespaces)),
              let denominator = Int(parts[1].trimmingCharacters(in: .whitespaces)),
              numerator > 0, denominator >= numerator, denominator <= 1_000_000_000 else { return nil }
        return Decimal(numerator) / Decimal(denominator)
    }

    func issues(in section: SaleSection, records: NotarialRecords) -> [String] {
        let data = answers[section, default: [:]]
        let questions = inputIssues(SaleSchema.main(section), for: data, records: records)
        let additional: [String]
        switch section {
        case .parties: additional = partyIssues(records)
        case .transfer: additional = transferIssues(records)
        case .assets: additional = assetIssues(records)
        case .origins:
            let titles = rows[.origins, default: []]
            let coverage = records.properties.filter { property in
                !titles.contains { reference("asset", in: $0.answers) == property.id || $0.answers["asset"]?.filled == nil }
            }
            additional = (titles.isEmpty ? ["Aggiungi almeno un titolo di provenienza."] : []) +
                rowIssues(.origins, records: records) + coverage.map { "Provenienza non associata a \($0.name)." }
        case .burdens: additional = burdenIssues(records)
        case .technical: additional = technicalIssues(records)
        case .payments: additional = paymentIssues(records)
        case .possession: additional = []
        case .tax: additional = taxIssues()
        case .special:
            additional = special.flatMap { entry -> [String] in
                guard let definition = entry.definition else { return ["Un caso particolare non è riconosciuto."] }
                return inputIssues(definition.inputs, for: entry.answers, records: records).map { "\(definition.title) · \($0)" }
            }
        case .closing: additional = closingIssues(records)
        }
        return questions + additional
    }

    func inputIssues(_ inputs: [SaleInput], for data: SaleAnswers, records: NotarialRecords) -> [String] {
        SaleInput.visible(inputs, in: data).compactMap { field in
            guard let raw = data[field.id]?.filled else { return field.required ? "\(field.label) da compilare." : nil }
            let valid: Bool
            switch field.kind {
            case .choice(let values):
                if raw == SaleSchema.review { return "\(field.label) da verificare." }
                valid = values.contains(raw)
            case .date: valid = ItalianDate.parse(raw) != nil
            case .amount: valid = Self.amount(raw) != nil
            case .fraction: valid = Self.fraction(raw) != nil
            case .property: valid = records.properties.contains { $0.id == UUID(uuidString: raw) }
            case .seller, .buyer, .party:
                valid = people(for: field.kind, records: records).contains { $0.id == UUID(uuidString: raw) }
            case .text, .prose: valid = true
            }
            return valid ? nil : "\(field.label) non valido o scheda non più disponibile."
        }
    }

    private func rowIssues(_ table: SaleTable, records: NotarialRecords) -> [String] {
        rows[table, default: []].enumerated().flatMap { index, row in
            inputIssues(SaleSchema.rows(table), for: row.answers, records: records)
                .map { "\(table.singular) \(index + 1) · \($0)" }
        }
    }

    private func partyIssues(_ records: NotarialRecords) -> [String] {
        var issues = appearanceIssues(records)
        if people(for: .seller, records: records).isEmpty { issues.append("Indica almeno una parte venditrice abilitata a intervenire.") }
        if people(for: .buyer, records: records).isEmpty { issues.append("Indica almeno una parte acquirente abilitata a intervenire.") }
        return issues
    }

    func appearanceIssues(_ records: NotarialRecords) -> [String] {
        let appearing = records.participants.filter { subject($0).presence == .appearing }
        var issues = records.details.problems
        if appearing.isEmpty { issues.append("Aggiungi almeno un comparente.") }
        for person in records.participants {
            let item = subject(person)
            let label = person.name.filled ?? "Soggetto senza nome"
            switch item.presence {
            case .appearing, .represented:
                issues += person.problems.map { "\(label) · \($0)." }
                if item.presence == .represented {
                    if !appearing.contains(where: { $0.id == item.representative }) {
                        issues.append("\(label) · indica un rappresentante che compaia.")
                    }
                    if item.authority.filled == nil { issues.append("\(label) · indica titolo ed estremi dei poteri.") }
                    if person.representation != nil {
                        issues.append("\(label) · usa il rapporto con il comparente oppure la rappresentanza nella scheda della persona; verifica il doppio dato.")
                    }
                }
            case .mentioned:
                if person.name.filled == nil { issues.append("Un soggetto menzionato è privo di nome.") }
                if item.note.filled == nil && person.roleText.filled == nil {
                    issues.append("\(label) · indica la ragione della menzione.")
                }
            case .fileOnly: break
            }
        }
        let assistance = answers[.parties]?["assistance"]
        let witnesses = appearing.filter { $0.role == .witness }.count
        let interpreters = appearing.filter { $0.role == .interpreter }.count
        if assistance?.contains("testimoni") == true && witnesses < 2 { issues.append("Collega le schede dei due testimoni presenti.") }
        if assistance?.contains("interprete") == true && interpreters == 0 { issues.append("Collega la scheda dell’interprete presente.") }
        if assistance == "Senza assistenza" && (witnesses > 0 || interpreters > 0) {
            issues.append("La modalità di assistenza non è coerente con i presenti.")
        }
        return issues
    }

    private func transferIssues(_ records: NotarialRecords) -> [String] {
        let transfers = rows[.rights, default: []]
        var issues = rowIssues(.rights, records: records)
        if transfers.isEmpty { issues.append("Indica almeno un trasferimento con immobile, dante causa, avente causa e quota.") }
        for property in records.properties {
            let transfersForProperty = transfers.filter { reference("asset", in: $0.answers) == property.id }
            if transfersForProperty.isEmpty { issues.append("Nessun trasferimento associato a \(property.name).") }
            let byRight = Dictionary(grouping: transfersForProperty) { $0.answers["right", default: ""] }
            for (right, entries) in byRight.sorted(by: { $0.key < $1.key }) where !right.isEmpty {
                let total = entries.compactMap { Self.fraction($0.answers["share"]) }.reduce(Decimal.zero, +)
                if total > Decimal(1) + Decimal(sign: .plus, exponent: -12, significand: 1) {
                    issues.append("\(property.name) · le quote per \(right.lowercased()) superano l’intero.")
                }
            }
        }
        return issues
    }

    private func assetIssues(_ records: NotarialRecords) -> [String] {
        if records.properties.isEmpty { return ["Aggiungi almeno un fabbricato o un terreno."] }
        return records.properties.flatMap { property -> [String] in
            let data = assets[property.id, default: [:]]
            var issues = property.problems
            if property.category.filled == nil { issues.append("Categoria o qualità catastale da indicare.") }
            if property.location.street.filled == nil { issues.append("Ubicazione o località da indicare.") }
            issues += inputIssues(SaleSchema.assets, for: data, records: records)
            if data["use"] == "Pertinenza", data["main"]?.filled == nil && data["externalMain"]?.filled == nil {
                issues.append("Indica il bene principale della pertinenza.")
            }
            if reference("main", in: data) == property.id {
                issues.append("La pertinenza non può coincidere col suo bene principale.")
            }
            if let use = data["use"], use.hasPrefix("Terreno") && property.kind != .land {
                issues.append("Destinazione di terreno su una scheda fabbricato.")
            }
            return issues.map { "\(property.name) · \($0)" }
        }
    }

    private func burdenIssues(_ records: NotarialRecords) -> [String] {
        guard answers[.burdens]?["state"] == SaleSchema.burdensPresent else { return [] }
        let burdens = rows[.burdens, default: []]
        var issues = rowIssues(.burdens, records: records)
        if burdens.isEmpty { issues.append("Aggiungi almeno una formalità per descrivere i gravami presenti.") }
        for (index, row) in burdens.enumerated() where row.answers["action"] == SaleSchema.assumeMortgage {
            if !SaleSchema.mortgageTypes.contains(row.answers["kind", default: ""]) {
                issues.append("Formalità \(index + 1) · l’accollo va collegato a un’ipoteca identificata.")
            }
            if Self.amount(row.answers["residual"]) == nil {
                issues.append("Formalità \(index + 1) · indica il capitale residuo per l’accollo.")
            }
        }
        return issues
    }

    private func technicalIssues(_ records: NotarialRecords) -> [String] {
        records.properties.flatMap { property -> [String] in
            let data = technical[property.id, default: [:]]
            let inputs = property.kind == .building ? SaleSchema.building : SaleSchema.land
            var issues = inputIssues(inputs, for: data, records: records)
            if data["deviations"] == "Pendenze o difformità" {
                issues.append("Verifica l’effetto delle difformità sulla stipula e adegua le menzioni.")
            }
            let calendar = Calendar(identifier: .gregorian)
            if property.kind == .land, data["cdu"] == SaleSchema.attached,
               let issueDate = data["cduDate"].flatMap(ItalianDate.parse).flatMap(calendar.date(from:)),
               let actDate = ItalianDate.parse(records.details.date).flatMap(calendar.date(from:)), issueDate > actDate {
                issues.append("La data del CDU è successiva alla stipula.")
            }
            return issues.map { "\(property.name) · \($0)" }
        }
    }

    private func paymentIssues(_ records: NotarialRecords) -> [String] {
        let payments = rows[.payments, default: []]
        let amounts = payments.compactMap { Self.amount($0.answers["amount"]) }
        let data = answers[.payments, default: [:]]
        var issues = rowIssues(.payments, records: records)
        if payments.isEmpty { issues.append("Aggiungi le singole voci imputate al prezzo.") }
        if let total = Self.amount(data["total"]) {
            if total <= 0 { issues.append("Il prezzo di una compravendita deve essere positivo.") }
            if !amounts.isEmpty && payments.count == amounts.count && amounts.reduce(Decimal.zero, +) != total {
                issues.append("La somma delle voci imputate al prezzo non coincide con il prezzo complessivo.")
            }
        }
        let activeBurdens = answers[.burdens]?["state"] == SaleSchema.burdensPresent ? rows[.burdens, default: []] : []
        let assumed = activeBurdens.contains { $0.answers["action"] == SaleSchema.assumeMortgage }
        let paymentAssumes = payments.contains { $0.answers["kind"] == SaleSchema.assumption }
        if assumed != paymentAssumes { issues.append("Coordina le voci di accollo con le ipoteche e il prezzo.") }
        let paymentEscrow = payments.contains { $0.answers["kind"] == SaleSchema.escrow }
        if data["deposit"]?.filled != nil && (data["deposit"] == "Con incarico di deposito") != paymentEscrow {
            issues.append("Coordina l’incarico di deposito con la relativa voce del prezzo.")
        }
        if data["agency"] == "Con mediazione" {
            if rows[.agency, default: []].isEmpty { issues.append("Indica i dati del mediatore e della provvigione.") }
            issues += rowIssues(.agency, records: records)
        }
        return issues
    }

    private func taxIssues() -> [String] {
        let data = answers[.tax, default: [:]]
        if data["regime"] == "Cessione soggetta a IVA" && data["value"] == "Richiesto" {
            return ["Il prezzo-valore non è coerente con una cessione soggetta a IVA."]
        }
        return []
    }

    private func closingIssues(_ records: NotarialRecords) -> [String] {
        let attachments = rows[.attachments, default: []]
        let reading = answers[.closing]?["reading"]
        let labels = attachments.compactMap { $0.answers["label"]?.filled?.lowercased() }
        var issues = rowIssues(.attachments, records: records)
        if Set(labels).count != labels.count { issues.append("Usa una lettera o un numero diverso per ciascun allegato.") }
        if reading?.filled != nil && (reading == "Nessun allegato") != attachments.isEmpty {
            issues.append("Allinea la menzione della lettura agli allegati presenti.")
        }
        return issues
    }
}
