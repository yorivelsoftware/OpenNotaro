import Foundation

enum GuidedDeedKind: String, Codable, CaseIterable {
    case donation, division, mortgage, easement, family

    var templateID: UUID {
        let suffix: String
        switch self {
        case .donation: suffix = "01"
        case .division: suffix = "02"
        case .mortgage: suffix = "03"
        case .easement: suffix = "04"
        case .family: suffix = "05"
        }
        return UUID(uuidString: "96512281-30E8-4A9A-B0CE-93943C525A" + suffix)!
    }

    var title: String {
        switch self {
        case .donation: "Donazione immobiliare"
        case .division: "Divisione ereditaria"
        case .mortgage: "Mutuo ipotecario"
        case .easement: "Servitù prediale di passaggio"
        case .family: "Patto di famiglia"
        }
    }

    var icon: String {
        switch self {
        case .donation: "gift"
        case .division: "square.split.2x2"
        case .mortgage: "building.columns"
        case .easement: "point.topleft.down.to.point.bottomright.curvepath"
        case .family: "person.3"
        }
    }

    var sections: [GuideSection] { GuideCatalog.sections[self, default: []] }
}

struct GuideParagraph {
    let pattern: String
    let gate: SaleInput.Gate?
    let whenFilled: String?

    init(_ pattern: String, when gate: SaleInput.Gate? = nil, ifFilled key: String? = nil) {
        self.pattern = pattern
        self.gate = gate
        self.whenFilled = key
    }

    func visible(in answers: SaleAnswers) -> Bool {
        if let gate, !gate.values.contains(answers[gate.key, default: ""]) { return false }
        if let whenFilled, answers[whenFilled]?.filled == nil { return false }
        return true
    }
}

struct GuideForm {
    var inputs: [SaleInput] = []
    var paragraphs: [GuideParagraph] = []
}

struct GuideTable: Identifiable {
    let id: String
    let title: String
    let singular: String
    let form: GuideForm
    var required = true
    var gate: SaleInput.Gate? = nil

    func visible(in answers: SaleAnswers) -> Bool {
        guard let gate else { return true }
        return gate.values.contains(answers[gate.key, default: ""])
    }
}

struct GuideSection: Identifiable {
    static let partiesID = "parties"
    static let assetsID = "assets"

    let id: String
    let title: String
    let icon: String
    var heading: String? = nil
    var form = GuideForm()
    var tables: [GuideTable] = []
    var clauses: [GuideTable] = []

    var linkedFieldRequired: Bool { id != "clauses" && (id != Self.assetsID || heading != nil) }

    var searchTerms: [String] {
        form.inputs.map(\.label) + (tables + clauses).flatMap { [$0.title] + $0.form.inputs.map(\.label) }
    }
}

struct GuidedDeed: Codable, Equatable {
    let kind: GuidedDeedKind
    var answers: [String: SaleAnswers] = [:]
    var subjects: [UUID: SaleSubject] = [:]
    var rows: [String: [SaleRow]] = [:]

    var participation: SaleData {
        SaleData(answers: [.parties: answers[GuideSection.partiesID, default: [:]]], subjects: subjects)
    }

    func data(_ section: String) -> SaleAnswers { answers[section, default: [:]] }
    func entries(_ table: String) -> [SaleAnswers] { rows[table, default: []].map(\.answers) }

    func render(_ id: String, records: NotarialRecords) -> String? {
        guard let section = kind.sections.first(where: { $0.id == id }) else { return nil }
        if id == GuideSection.partiesID { return SaleText(sale: participation, records: records).render(.parties) }
        let answers = data(id)
        var blocks = render(section.form, using: answers, records: records)
        if id == GuideSection.assetsID {
            blocks += records.properties.map { $0.text + "." }
        }
        for table in (section.tables + section.clauses) where table.visible(in: answers) {
            let entries = entries(table.id)
            if entries.isEmpty && table.required && (table.id != GuideCatalog.propertyChecks.id || !records.properties.isEmpty) {
                blocks.append("⟦\(table.title) da compilare⟧")
            }
            for entry in entries {
                let paragraphs = render(table.form, using: entry, records: records)
                if !paragraphs.isEmpty { blocks.append(paragraphs.joined(separator: "\n")) }
            }
        }
        if id == "closing" {
            let assistance = data(GuideSection.partiesID)["assistance"] ?? ""
            let audience = assistance.contains("testimoni") ? " ai comparenti alla presenza dei testimoni" : " ai comparenti"
            blocks.append("Richiesto, io notaio ho ricevuto il presente atto e ne ho dato lettura\(audience). I comparenti lo approvano e lo sottoscrivono nei modi indicati in atto.")
        }
        return blocks.isEmpty ? SaleText.invisible : blocks.joined(separator: "\n\n")
    }

    func issues(in id: String, records: NotarialRecords) -> [String] {
        guard let section = kind.sections.first(where: { $0.id == id }) else { return ["Sezione guidata non disponibile."] }
        let participation = participation
        var issues = participation.inputIssues(section.form.inputs, for: data(id), records: records)
        for table in (section.tables + section.clauses) where table.visible(in: data(id)) {
            let entries = entries(table.id)
            if entries.isEmpty && table.required && (table.id != GuideCatalog.propertyChecks.id || !records.properties.isEmpty) {
                issues.append("Aggiungi almeno una voce in «\(table.title)».")
            }
            for (index, entry) in entries.enumerated() {
                issues += participation.inputIssues(table.form.inputs, for: entry, records: records).map {
                    "\(table.singular) \(index + 1) · \($0)"
                }
            }
        }
        if id == GuideSection.partiesID { issues += participation.appearanceIssues(records) }
        issues += GuidedDeedChecks(data: self, records: records).issues(in: id)
        return issues
    }

    private static let token = try! NSRegularExpression(pattern: #"\{([A-Za-z][A-Za-z0-9]*)\}"#)

    private func render(_ form: GuideForm, using values: SaleAnswers, records: NotarialRecords) -> [String] {
        let participation = participation
        let visible = Set(SaleInput.visible(form.inputs, in: values).map(\.id))
        let answers = values.filter { visible.contains($0.key) }
        return form.paragraphs.filter { $0.visible(in: answers) }.map { paragraph in
            let template = paragraph.pattern as NSString
            let text = NSMutableString(string: paragraph.pattern)
            let range = NSRange(location: 0, length: template.length)
            for match in Self.token.matches(in: paragraph.pattern, range: range).reversed() {
                let key = template.substring(with: match.range(at: 1))
                let input = form.inputs.first { $0.id == key }
                let raw = answers[key]?.filled
                let value: String?
                let kind = input?.kind ?? .text
                switch kind {
                case .party, .seller, .buyer:
                    let people = participation.people(for: kind, records: records)
                    value = people.first { $0.id == raw.flatMap(UUID.init(uuidString:)) }.map(participation.partyName)
                case .property:
                    value = records.properties.first { $0.id == raw.flatMap(UUID.init(uuidString:)) }?.name
                case .amount:
                    value = raw.flatMap(FieldDefinition(name: "", section: "", type: .amount).formatted)
                case .date: value = raw.flatMap(ItalianDate.parse).map(ItalianDate.readable)
                case .fraction: value = SaleData.fraction(raw) == nil ? nil : raw
                case .choice(let allowed):
                    value = raw.flatMap { allowed.contains($0) && $0 != SaleSchema.review ? $0 : nil }
                default: value = raw
                }
                text.replaceCharacters(in: match.range, with: value ?? "⟦\(input?.label ?? key)⟧")
            }
            let result = text as String
            return result.last.map { ".!?…".contains($0) } == true ? result : result + "."
        }
    }
}
