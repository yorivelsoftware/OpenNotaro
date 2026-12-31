import Foundation

struct GuidedDeedChecks {
    let data: GuidedDeed
    let records: NotarialRecords

    func issues(in section: String) -> [String] {
        switch section {
        case GuideSection.assetsID: assets()
        case "donation": gifts()
        case "enjoyment": enjoyment()
        case "estate": estate()
        case "lots": lots()
        case "equalization": equalization()
        case "loan": borrowers()
        case "amortization": dateOrder(data.data(section)["first"], data.data(section)["last"], message: "La scadenza finale precede la prima rata.")
        case "disbursement": loanPayments()
        case "security": mortgages()
        case "route": easementRoutes()
        case "exercise": easementExpenses()
        case "consideration": easementPrice()
        case "enterprise": cannotAct(data.data(section)["founder"], role: "Disponente")
        case "successors": successors()
        case "familySettlement": familySettlement()
        case "clauses": clauses()
        case "closing": annexes()
        default: []
        }
    }

    private func assets() -> [String] {
        let checks = data.entries("propertyChecks")
        var issues = records.properties.flatMap { property in
            var problems = property.problems.map { "\(property.name) · \($0)." }
            let matching = checks.filter { $0["asset"] == property.id.uuidString }
            if matching.count != 1 { problems.append("\(property.name) · associa una sola verifica completa all’immobile.") }
            if let mode = matching.first?["verification"],
               (mode == GuideCatalog.registeredBuilding && property.kind != .building) ||
               (mode == GuideCatalog.land && property.kind != .land) {
                problems.append("\(property.name) · tipologia catastale e percorso tecnico non coerenti.")
            }
            return problems
        }
        let used: Set<String>
        switch data.kind {
        case .donation: used = references("gifts", "asset")
        case .division: used = references("assignments", "asset")
        case .mortgage: used = references("mortgages", "asset")
        case .easement: used = references("routes", "dominant").union(references("routes", "servient"))
        case .family: return issues
        }
        if records.properties.isEmpty { issues.append("Aggiungi almeno una scheda immobile.") }
        if !used.isEmpty {
            issues += records.properties.filter { !used.contains($0.id.uuidString) }.map {
                "\($0.name) · collega l’immobile all’operazione o rimuovi la scheda dall’atto."
            }
        }
        return issues
    }

    private func gifts() -> [String] {
        let entries = data.entries("gifts")
        var issues = operativeParties(entries, ["from", "to"]) + distinctParties(entries, "from", "to", message: "Donante e donatario devono essere soggetti distinti.")
        issues += amountsMatch(entries, "value", data.data("donation")["value"], message: "La somma delle attribuzioni differisce dal valore dei diritti donati.")
        issues += conflictsInRights(entries)
        for row in entries where row["right"] == "nuda proprietà" && row["reserve"] == "Riserva del donante a termine" {
            issues += dateOrder(records.details.date, row["end"], message: "Il termine della riserva è anteriore alla stipula.", strictlyAfter: true)
        }
        return issues
    }

    private func enjoyment() -> [String] {
        let delivery = data.data("enjoyment")
        if delivery["delivery"] == "Differita a data convenuta" {
            return dateOrder(records.details.date, delivery["date"], message: "La consegna differita deve seguire la data della stipula.", strictlyAfter: true)
        }
        if delivery["delivery"] == "Godimento trattenuto dall’usufruttuario", !data.entries("gifts").isEmpty,
           !data.entries("gifts").contains(where: { $0["right"] == "nuda proprietà" }) {
            return ["Il godimento trattenuto dall’usufruttuario richiede un’attribuzione di nuda proprietà."]
        }
        return []
    }

    private func estate() -> [String] {
        let heirs = data.entries("heirs")
        var issues = operativeParties(heirs, ["person"])
        if hasDuplicates(heirs.compactMap { $0["person"] }) { issues.append("Indica ciascun coerede una sola volta.") }
        if !heirs.isEmpty, let total = shareSum(heirs), !sameShare(total, 1) {
            issues.append("Le quote di diritto della massa divisa devono coprire l’intero.")
        }
        issues += dateOrder(data.data("estate")["date"], records.details.date, message: "La successione è indicata come aperta dopo la stipula.")
        return issues
    }

    private func lots() -> [String] {
        let lots = data.entries("assignments")
        var issues = operativeParties(lots, ["recipient"]) + conflictsInRights(lots)
        let heirs = references("heirs", "person")
        if lots.contains(where: { $0["recipient"].map { !heirs.contains($0) } ?? false }) {
            issues.append("Ogni assegnatario deve figurare tra i coeredi della divisione.")
        }
        issues += amountsMatch(lots, "value", data.data("estate")["value"], message: "Il valore dei lotti non coincide con il valore della massa divisa.")
        return issues
    }

    private func equalization() -> [String] {
        let mode = data.data("equalization")["mode"]
        guard mode == "Con conguaglio" || mode == "Senza conguaglio" else { return [] }
        let adjustments = mode == "Con conguaglio" ? data.entries("adjustments") : []
        let assignments = data.entries("assignments")
        let heirs = data.entries("heirs")
        let participants = references("heirs", "person")
        var issues = distinctParties(adjustments, "debtor", "creditor", message: "Debitore e creditore del conguaglio devono essere diversi.")
        if mode == "Con conguaglio" && adjustments.isEmpty { issues.append("Aggiungi i versamenti e le eventuali rate di conguaglio.") }
        for row in adjustments {
            if ["debtor", "creditor"].contains(where: { key in row[key].map { !participants.contains($0) } ?? false }) {
                issues.append("Debitore e creditore del conguaglio devono appartenere alla divisione.")
            }
            if row["guarantee"] == "Iscrizione richiesta", let asset = row["asset"], let debtor = row["debtor"],
               !assignments.contains(where: { $0["asset"] == asset && $0["recipient"] == debtor }) {
                issues.append("L’ipoteca legale va collegata a un bene assegnato al debitore di quel conguaglio.")
            }
            if row["guarantee"] == "Iscrizione richiesta" && row["status"] == "Quietanzato" {
                issues.append("Verifica l’ipoteca legale: la voce di conguaglio risulta già quietanzata.")
            }
            if row["status"] == "Differito" {
                issues += dateOrder(records.details.date, row["due"], message: "Una rata di conguaglio scade prima o il giorno della stipula.", strictlyAfter: true)
            }
        }
        guard !assignments.isEmpty, let estate = amount(data.data("estate")["value"]) else { return issues }
        for heir in heirs {
            guard let person = heir["person"], !person.isEmpty, let share = SaleData.fraction(heir["share"]),
                  let assigned = sum(assignments.filter { $0["recipient"] == person }, "value"),
                  let due = sum(adjustments.filter { $0["debtor"] == person }, "amount"),
                  let received = sum(adjustments.filter { $0["creditor"] == person }, "amount") else { continue }
            if !sameMoney(assigned - due + received, estate * share) {
                issues.append("\(name(person)) · valore attribuito e conguagli non riconciliano la quota di diritto.")
            }
        }
        return issues
    }

    private func borrowers() -> [String] {
        let lender = data.data("loan")["lender"]
        let entries = data.entries("borrowers")
        var issues = cannotAct(lender, role: "Mutuante") + operativeParties(entries, ["person"])
        let ids = entries.compactMap { $0["person"] }
        if hasDuplicates(ids) { issues.append("Indica ciascun mutuatario una sola volta.") }
        if let lender, ids.contains(lender) { issues.append("Il mutuante non può figurare anche tra i mutuatari.") }
        return issues
    }

    private func loanPayments() -> [String] {
        amountsMatch(data.entries("tranches"), "amount", data.data("loan")["principal"],
                     message: "Il totale delle erogazioni, incluse quelle differite, non coincide con il capitale del mutuo.")
    }

    private func mortgages() -> [String] {
        let borrowers = references("borrowers", "person")
        let entries = data.entries("mortgages")
        var issues = operativeParties(entries, ["grantor"])
        let keys = entries.compactMap { row -> String? in
            guard let asset = row["asset"], let grantor = row["grantor"], let right = row["right"]?.filled else { return nil }
            return asset + "|" + grantor + "|" + right.lowercased()
        }
        if hasDuplicates(keys) { issues.append("Verifica le iscrizioni duplicate per concedente, immobile e diritto.") }
        for row in entries {
            guard let grantor = row["grantor"], let capacity = row["capacity"], !borrowers.isEmpty else { continue }
            if capacity == "Mutuatario" && !borrowers.contains(grantor) {
                issues.append("\(name(grantor)) · il concedente è indicato come mutuatario ma non è nell’elenco dei debitori.")
            } else if capacity == "Terzo datore d’ipoteca" && borrowers.contains(grantor) {
                issues.append("\(name(grantor)) · un mutuatario non può essere qualificato come terzo datore per questo mutuo.")
            }
        }
        return issues
    }

    private func easementRoutes() -> [String] {
        let routes = data.entries("routes")
        let holders = data.entries("holders")
        var issues = operativeParties(holders, ["owner"])
        let assigned = Set(routes.flatMap { row in [row["dominant"], row["servient"]].compactMap { $0 } })
        let keys = holders.compactMap { row -> String? in
            guard let asset = row["asset"], let owner = row["owner"] else { return nil }
            return asset + "|" + owner
        }
        if hasDuplicates(keys) { issues.append("Indica ogni titolare una volta per ciascun fondo.") }
        for row in routes {
            if let dominant = row["dominant"], dominant == row["servient"] {
                issues.append("Il fondo dominante e quello servente devono essere distinti.")
            }
            if row["term"] == "A termine" {
                issues += dateOrder(records.details.date, row["end"], message: "Il termine della servitù deve seguire la costituzione.", strictlyAfter: true)
            }
        }
        for asset in records.properties where assigned.contains(asset.id.uuidString) {
            let parties = holders.filter { $0["asset"] == asset.id.uuidString }
            if parties.isEmpty || shareSum(parties).map({ !sameShare($0, 1) }) == true {
                issues.append("\(asset.name) · collega tutti i titolari e indica le relative quote per l’intero fondo.")
            }
        }
        if !assigned.isEmpty, holders.contains(where: { $0["asset"].map { !assigned.contains($0) } ?? false }) {
            issues.append("C’è un titolare associato a un fondo estraneo ai tracciati scelti.")
        }
        return issues
    }

    private func easementExpenses() -> [String] {
        let info = data.data("exercise")
        guard info["maintenance"] == "Riparto convenzionale",
              let dominant = SaleData.fraction(info["dominantShare"]), let servient = SaleData.fraction(info["servientShare"]),
              !sameShare(dominant + servient, 1) else { return [] }
        return ["Le quote di manutenzione dei due fondi devono sommare all’intero."]
    }

    private func easementPrice() -> [String] {
        let information = data.data("consideration")
        guard information["mode"] == "Onerosa" else { return [] }
        let entries = data.entries("easementPayments")
        return distinctParties(entries, "payer", "recipient", message: "Chi versa il corrispettivo e chi lo riceve devono essere soggetti distinti.")
            + amountsMatch(entries, "amount", information["price"], message: "I pagamenti del passaggio non coincidono con il corrispettivo dichiarato.")
            + entries.filter { $0["status"] == "Da versare" }.flatMap {
                dateOrder(records.details.date, $0["date"], message: "Un pagamento differito ha una scadenza anteriore alla stipula.")
            }
    }

    private func successors() -> [String] {
        let entries = data.entries("successionGrants")
        var issues = operativeParties(entries, ["recipient"])
        if let founder = data.data("enterprise")["founder"], references("successionGrants", "recipient").contains(founder) {
            issues.append("Il disponente deve essere distinto dai discendenti assegnatari.")
        }
        issues += amountsMatch(entries, "value", data.data("enterprise")["value"], message: "Le singole attribuzioni non sommano al valore del trasferimento.")
        return issues
    }

    private func familySettlement() -> [String] {
        guard data.data("familySettlement")["mode"] == "Presenti e da regolare" else { return [] }
        let entitlements = data.entries("entitlements")
        let payments = data.entries("settlements")
        let recipients = references("entitlements", "recipient")
        let assignees = references("successionGrants", "recipient")
        var issues = operativeParties(entitlements, ["recipient"])
        if hasDuplicates(entitlements.compactMap { $0["recipient"] }) { issues.append("Indica una sola posizione lorda per ciascun legittimario.") }
        if !assignees.isDisjoint(with: recipients) { issues.append("Un assegnatario è stato indicato anche come legittimario non assegnatario.") }
        if payments.contains(where: { $0["recipient"].map { !recipients.contains($0) } ?? false }) {
            issues.append("Ogni pagamento deve essere associato a un legittimario non assegnatario indicato nel patto.")
        }
        if payments.contains(where: { $0["debtor"].map { !assignees.contains($0) } ?? false }) {
            issues.append("Indica l’assegnatario obbligato per ogni pagamento o attribuzione in natura.")
        }
        issues += conflictsInRights(payments.filter { $0["kind"] == "Attribuzione immobiliare" })
        issues += payments.filter { $0["kind"] == "Denaro differito" }.flatMap {
            dateOrder(records.details.date, $0["due"], message: "Una liquidazione differita scade prima o il giorno della stipula.", strictlyAfter: true)
        }
        for entry in entitlements {
            guard let recipient = entry["recipient"], let gross = amount(entry["gross"]), let waiver = entry["waiver"] else { continue }
            if let value = amount(data.data("enterprise")["value"]), let share = SaleData.fraction(entry["share"]),
               !sameMoney(value * share, gross) {
                issues.append("\(name(recipient)) · valore lordo e quota di riserva non coincidono.")
            }
            let waived: Decimal?
            switch waiver {
            case "Rinuncia integrale": waived = gross
            case "Rinuncia parziale": waived = amount(entry["amountWaived"])
            default: waived = 0
            }
            guard let waived, let covered = sum(payments.filter { $0["recipient"] == recipient }, "amount") else { continue }
            if waiver == "Rinuncia parziale" && !(waived > 0 && waived < gross) {
                issues.append("\(name(recipient)) · la rinuncia parziale deve essere positiva e inferiore al lordo.")
            } else if !sameMoney(covered, gross - waived) {
                issues.append("\(name(recipient)) · liquidazione e pagamenti non coincidono dopo le rinunce.")
            }
        }
        return issues
    }

    private func clauses() -> [String] {
        switch data.kind {
        case .donation:
            let recipients = references("gifts", "to")
            return (data.entries("collation") + data.entries("charge")).compactMap {
                guard let person = $0["recipient"], !recipients.contains(person) else { return nil }
                return "\(name(person)) · la clausola deve riferirsi a un donatario dell’atto."
            }
        case .mortgage:
            return operativeParties(data.entries("surety"), ["guarantor"])
        case .family:
            if data.entries("installmentSecurity").isEmpty || (data.data("familySettlement")["mode"] == "Presenti e da regolare"
                && data.entries("settlements").contains(where: { $0["kind"] == "Denaro differito" })) { return [] }
            return ["È indicata una garanzia per rate senza liquidazioni differite attive."]
        case .division, .easement:
            return []
        }
    }

    private func annexes() -> [String] {
        let names = data.entries("annexes").compactMap { $0["letter"]?.filled?.lowercased() }
        return hasDuplicates(names) ? ["I contrassegni degli allegati devono essere distinti."] : []
    }

    private func conflictsInRights(_ entries: [SaleAnswers]) -> [String] {
        records.properties.compactMap { asset in
            let rows = entries.filter { $0["asset"] == asset.id.uuidString }
            guard let full = shareSum(rows.filter { $0["right"] == "piena proprietà" }),
                  let bare = shareSum(rows.filter { $0["right"] == "nuda proprietà" }),
                  let usufruct = shareSum(rows.filter { $0["right"] == "usufrutto" }) else { return nil }
            let maxTransfer = full + max(bare, usufruct)
            return maxTransfer > 1 && !sameShare(maxTransfer, 1)
                ? "\(asset.name) · la combinazione delle quote e dei diritti eccede l’intero." : nil
        }
    }

    private func operativeParties(_ entries: [SaleAnswers], _ keys: [String]) -> [String] {
        entries.flatMap { row in
            keys.flatMap { cannotAct(row[$0], role: "Parte dell’operazione") }
        }
    }

    private func cannotAct(_ value: String?, role: String) -> [String] {
        guard let value, let person = records.participants.first(where: { $0.id.uuidString == value }) else { return [] }
        let presence = data.subjects[person.id]?.presence ?? .appearing
        if presence == .mentioned || presence == .fileOnly || person.role == .witness || person.role == .interpreter {
            return ["\(person.name) · «\(role)» richiede un soggetto che interviene personalmente o per rappresentanza."]
        }
        return []
    }

    private func distinctParties(_ entries: [SaleAnswers], _ first: String, _ second: String, message: String) -> [String] {
        entries.contains { $0[first] != nil && $0[first] == $0[second] } ? [message] : []
    }

    private func references(_ table: String, _ key: String) -> Set<String> {
        Set(data.entries(table).compactMap { $0[key]?.filled })
    }

    private func name(_ id: String) -> String {
        guard let person = records.participants.first(where: { $0.id.uuidString == id }) else { return "Soggetto da ricollegare" }
        return data.participation.partyName(person)
    }

    private func hasDuplicates(_ values: [String]) -> Bool { Set(values).count != values.count }
    private func amount(_ raw: String?) -> Decimal? { SaleData.amount(raw) }

    private func sum(_ entries: [SaleAnswers], _ key: String) -> Decimal? {
        let values = entries.compactMap { amount($0[key]) }
        return values.count == entries.count ? values.reduce(0, +) : nil
    }

    private func shareSum(_ entries: [SaleAnswers]) -> Decimal? {
        let shares = entries.compactMap { SaleData.fraction($0["share"]) }
        return shares.count == entries.count ? shares.reduce(0, +) : nil
    }

    private func amountsMatch(_ entries: [SaleAnswers], _ key: String, _ stated: String?, message: String) -> [String] {
        guard !entries.isEmpty, let declared = amount(stated), let calculated = sum(entries, key) else { return [] }
        return sameMoney(declared, calculated) ? [] : [message]
    }

    private func sameMoney(_ lhs: Decimal, _ rhs: Decimal) -> Bool { abs(lhs - rhs) <= Decimal(1) / 100 }
    private func sameShare(_ lhs: Decimal, _ rhs: Decimal) -> Bool { abs(lhs - rhs) < Decimal(1) / 1_000_000_000 }

    private func dateOrder(_ from: String?, _ to: String?, message: String, strictlyAfter: Bool = false) -> [String] {
        let calendar = Calendar(identifier: .gregorian)
        guard let lhs = from.flatMap(ItalianDate.parse).flatMap(calendar.date(from:)),
              let rhs = to.flatMap(ItalianDate.parse).flatMap(calendar.date(from:)) else { return [] }
        return rhs < lhs || (strictlyAfter && rhs == lhs) ? [message] : []
    }
}
