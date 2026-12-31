import Foundation

private struct Input: Encodable {
    let id: String
    let label: String
    let kind: String
    let options: [String]
    let required: Bool
    let hint: String?
    let gate: Gate?

    init(_ input: SaleInput) {
        id = input.id
        label = input.label
        required = input.required
        hint = input.hint
        gate = input.gate.map(Gate.init)
        switch input.kind {
        case .text: (kind, options) = ("text", [])
        case .prose: (kind, options) = ("prose", [])
        case .date: (kind, options) = ("date", [])
        case .amount: (kind, options) = ("amount", [])
        case .fraction: (kind, options) = ("fraction", [])
        case .choice(let values): (kind, options) = ("choice", values)
        case .property: (kind, options) = ("property", [])
        case .party: (kind, options) = ("party", [])
        case .seller: (kind, options) = ("seller", [])
        case .buyer: (kind, options) = ("buyer", [])
        }
    }
}

private struct Gate: Encodable {
    let key: String
    let values: [String]

    init(_ gate: SaleInput.Gate) {
        key = gate.key
        values = gate.values
    }
}

private struct Table: Encodable {
    let id: String
    let title: String
    let singular: String
    let inputs: [Input]
    var gate: Gate?
}

private struct Section: Encodable {
    let id: String
    let title: String
    let heading: String?
    let inputs: [Input]
    let tables: [Table]
    let clauses: [Table]
}

private struct Model: Encodable {
    let id: String
    let title: String
    let sections: [Section]

    private static func table(_ source: GuideTable) -> Table {
        Table(id: source.id, title: source.title, singular: source.singular,
              inputs: source.form.inputs.map(Input.init), gate: source.gate.map(Gate.init))
    }

    static let guides = GuidedDeedKind.allCases.map { kind in
        Model(id: kind.rawValue, title: kind.title, sections: kind.sections.map { section in
            Section(id: section.id, title: section.title, heading: section.heading,
                    inputs: section.form.inputs.map(Input.init),
                    tables: section.tables.map(table), clauses: section.clauses.map(table))
        })
    }

    static let sale = Model(id: "sale", title: "Compravendita immobiliare", sections: SaleSection.allCases.map { section in
        let tables: [SaleTable]
        switch section {
        case .transfer: tables = [.rights]
        case .origins: tables = [.origins]
        case .burdens: tables = [.burdens]
        case .payments: tables = [.payments, .agency]
        case .closing: tables = [.attachments]
        default: tables = []
        }
        let forms = tables.map { table in
            let gate: SaleInput.Gate?
            switch table {
            case .burdens: gate = .init("state", SaleSchema.burdensPresent)
            case .agency: gate = .init("agency", "Con mediazione")
            default: gate = nil
            }
            return Table(id: table.rawValue, title: table.title, singular: table.singular,
                         inputs: SaleSchema.rows(table).map(Input.init), gate: gate.map(Gate.init))
        }
        let clauses = section == .special ? SaleSpecialCase.all.map {
            Table(id: $0.id, title: $0.title, singular: "Clausola", inputs: $0.inputs.map(Input.init))
        } : []
        return Section(id: section.rawValue, title: section.title, heading: section.heading,
                       inputs: SaleSchema.main(section).map(Input.init), tables: forms, clauses: clauses)
    })
}

private struct Choice: Encodable {
    let id: String
    let label: String
}

private struct Catalog: Encodable {
    let models = [Model.sale] + Model.guides
    let initialDetails = NotarialDetails()
    let initialPerson = Participant()
    let initialProperty = RealProperty()
    let initialRepresentation = Representation()
    let roles = ParticipantRole.allCases.map { Choice(id: $0.rawValue, label: $0.label) }
    let presence = SalePresence.allCases.map { Choice(id: $0.rawValue, label: $0.title) }
    let representationKinds = RepresentationKind.allCases.map { Choice(id: $0.rawValue, label: $0.label) }
    let saleAsset = SaleSchema.assets.map(Input.init)
    let saleBuilding = SaleSchema.building.map(Input.init)
    let saleLand = SaleSchema.land.map(Input.init)
}

private struct Request: Decodable {
    let action: String
    var kind: String?
    var records: NotarialRecords?
    var answers: [String: SaleAnswers]?
    var subjects: [String: SaleSubject]?
    var rows: [String: [SaleRow]]?
    var assets: [String: SaleAnswers]?
    var technical: [String: SaleAnswers]?
    var special: [SaleSpecialEntry]?
    var person: Participant?
    var query: String?
}

private struct Result: Encodable {
    let id: String
    let text: String
    let issues: [String]
}

@main
struct Bridge {
    static func main() {
        let encoder = JSONEncoder()
        let decoder = JSONDecoder()
        while let line = readLine() {
            do {
                let request = try decoder.decode(Request.self, from: Data(line.utf8))
                let data = try response(request, encoder: encoder)
                print(String(decoding: data, as: UTF8.self))
            } catch {
                let data = try? encoder.encode(["error": String(describing: error)])
                print(String(decoding: data ?? Data("{}".utf8), as: UTF8.self))
            }
        }
    }

    private static func references<T>(_ source: [String: T]?) -> [UUID: T] {
        (source ?? [:]).reduce(into: [:]) { result, pair in
            if let id = UUID(uuidString: pair.key) { result[id] = pair.value }
        }
    }

    private static func response(_ request: Request, encoder: JSONEncoder) throws -> Data {
        switch request.action {
        case "catalog": return try encoder.encode(Catalog())
        case "fiscal": return try encoder.encode(request.person?.candidate)
        case "municipalities":
            return try encoder.encode(Municipality.search(request.query ?? "").map {
                ["name": $0.name, "province": $0.province, "code": $0.code]
            })
        case "render":
            let records = request.records ?? NotarialRecords()
            let sections: [Result]
            if request.kind == "sale" {
                var sale = SaleData()
                sale.subjects = references(request.subjects)
                sale.assets = references(request.assets)
                sale.technical = references(request.technical)
                sale.special = request.special ?? []
                for section in SaleSection.allCases { sale.answers[section] = request.answers?[section.rawValue] }
                for table in SaleTable.allCases { sale.rows[table] = request.rows?[table.rawValue] }
                let renderer = SaleText(sale: sale, records: records)
                sections = SaleSection.allCases.map {
                    Result(id: $0.rawValue, text: renderer.render($0), issues: sale.issues(in: $0, records: records))
                }
            } else if let kind = request.kind.flatMap(GuidedDeedKind.init(rawValue:)) {
                let guide = GuidedDeed(kind: kind, answers: request.answers ?? [:],
                                       subjects: references(request.subjects), rows: request.rows ?? [:])
                sections = kind.sections.map {
                    Result(id: $0.id, text: guide.render($0.id, records: records) ?? "", issues: guide.issues(in: $0.id, records: records))
                }
            } else {
                return try encoder.encode(["error": "Modello sconosciuto."])
            }
            return try encoder.encode(sections.map {
                Result(id: $0.id, text: $0.text == SaleText.invisible ? "" : $0.text, issues: $0.issues)
            })
        default: return try encoder.encode(["error": "Operazione sconosciuta."])
        }
    }
}
