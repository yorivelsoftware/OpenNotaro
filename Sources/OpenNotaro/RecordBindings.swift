import Foundation

enum RecordAttribute: Codable, Equatable {
    case person(PersonAttribute)
    case property(PropertyAttribute)

    var title: String {
        switch self {
        case .person(let attribute): attribute.title
        case .property(let attribute): attribute.title
        }
    }

    var isPerson: Bool {
        if case .person = self { return true }
        return false
    }

    var section: String { isPerson ? "Campi dei comparenti" : "Campi degli immobili" }

    func contains(_ id: UUID, in records: NotarialRecords?) -> Bool {
        switch self {
        case .person: records?.participants.contains(where: { $0.id == id }) == true
        case .property: records?.properties.contains(where: { $0.id == id }) == true
        }
    }

    func options(in records: NotarialRecords?) -> [RecordLinkOption] {
        switch self {
        case .person(let attribute):
            return (records?.participants ?? []).map {
                RecordLinkOption(id: $0.id, title: $0.name.filled ?? "Comparente",
                                 detail: $0.roleText, value: attribute.value(for: $0))
            }
        case .property(let attribute):
            return (records?.properties ?? []).map {
                RecordLinkOption(id: $0.id, title: $0.name, detail: $0.identifier, value: attribute.value(for: $0))
            }
        }
    }
}

struct RecordLinkOption: Identifiable {
    let id: UUID
    let title: String
    let detail: String
    let value: String?

    var label: String { [title, detail.filled].compactMap { $0 }.joined(separator: " · ") }
}

struct RecordBinding: Codable, Equatable {
    let attribute: RecordAttribute
    var recordID: UUID?

    func value(in records: NotarialRecords?) -> String? {
        guard let recordID, let records else { return nil }
        switch attribute {
        case .person(let field):
            return records.participants.first(where: { $0.id == recordID }).flatMap(field.value(for:))
        case .property(let field):
            return records.properties.first(where: { $0.id == recordID }).flatMap(field.value(for:))
        }
    }

    func problem(in records: NotarialRecords?, required: Bool) -> String? {
        guard let recordID else {
            return required ? "Associa il campo a una scheda" : nil
        }
        guard attribute.contains(recordID, in: records) else {
            return "La scheda collegata è stata rimossa. Scegline un’altra."
        }
        if case .property(let field) = attribute,
           let property = records?.properties.first(where: { $0.id == recordID }), !field.applies(to: property.kind) {
            return "\(attribute.title) non disponibile per la tipologia dell’immobile collegato"
        }
        if required && value(in: records) == nil {
            return "\(attribute.title) da compilare nella scheda collegata"
        }
        return nil
    }
}

enum PersonAttribute: String, Codable, CaseIterable, Identifiable {
    case fullName
    case givenName
    case surname
    case fiscalCode
    case birthDate
    case birthPlace
    case birthProvince
    case birthCode
    case address
    case street
    case civic
    case municipality
    case postcode
    case civilStatus
    case maritalRegime
    case profession
    case nationality
    case role
    case representedSubject

    var id: Self { self }

    var title: String {
        switch self {
        case .fullName: "Nome e cognome"
        case .givenName: "Nome"
        case .surname: "Cognome"
        case .fiscalCode: "Codice fiscale"
        case .birthDate: "Data di nascita"
        case .birthPlace: "Luogo di nascita"
        case .birthProvince: "Provincia di nascita"
        case .birthCode: "Codice catastale di nascita"
        case .address: "Indirizzo completo"
        case .street: "Via"
        case .civic: "Civico"
        case .municipality: "Comune di recapito"
        case .postcode: "CAP"
        case .civilStatus: "Stato civile"
        case .maritalRegime: "Regime patrimoniale"
        case .profession: "Professione"
        case .nationality: "Cittadinanza"
        case .role: "Ruolo"
        case .representedSubject: "Soggetto rappresentato"
        }
    }

    var group: String {
        switch self {
        case .fullName, .givenName, .surname, .fiscalCode: "Generalità"
        case .birthDate, .birthPlace, .birthProvince, .birthCode: "Nascita"
        case .address, .street, .civic, .municipality, .postcode: "Recapito"
        default: "Ruolo e stato personale"
        }
    }

    func value(for person: Participant) -> String? {
        switch self {
        case .fullName: person.name.filled
        case .givenName: person.givenName.filled
        case .surname: person.surname.filled
        case .fiscalCode: FiscalCode.normalized(person.fiscalCode).filled
        case .birthDate: ItalianDate.parse(person.birthDate).map(ItalianDate.readable)
        case .birthPlace: person.birthPlace.filled
        case .birthProvince: person.birthProvince.filled
        case .birthCode: person.birthPlaceCode.filled
        case .address: person.address.text.filled
        case .street: person.address.street.filled
        case .civic: person.address.number.filled
        case .municipality: person.address.town.filled
        case .postcode: person.address.postcode.filled
        case .civilStatus: person.civilStatus.filled
        case .maritalRegime: person.maritalRegime.filled
        case .profession: person.profession.filled
        case .nationality: person.nationality.filled
        case .role: person.roleText.filled
        case .representedSubject: person.representation?.subjectName.filled
        }
    }
}

enum PropertyAttribute: String, Codable, CaseIterable, Identifiable {
    case name
    case kind
    case address
    case floor
    case unit
    case cadastralTown
    case cadastralCode
    case section
    case sheet
    case parcel
    case subaltern
    case category
    case grade
    case consistency
    case surface
    case cadastralIncome
    case dominicalIncome
    case agriculturalIncome
    case right
    case share
    case boundaries

    var id: Self { self }

    var title: String {
        switch self {
        case .name: "Denominazione"
        case .kind: "Tipo di immobile"
        case .address: "Ubicazione"
        case .floor: "Piano"
        case .unit: "Interno"
        case .cadastralTown: "Comune catastale"
        case .cadastralCode: "Codice catastale"
        case .section: "Sezione catastale"
        case .sheet: "Foglio"
        case .parcel: "Particella"
        case .subaltern: "Subalterno"
        case .category: "Categoria o qualità"
        case .grade: "Classe"
        case .consistency: "Consistenza"
        case .surface: "Superficie"
        case .cadastralIncome: "Rendita catastale"
        case .dominicalIncome: "Reddito dominicale"
        case .agriculturalIncome: "Reddito agrario"
        case .right: "Diritto"
        case .share: "Quota"
        case .boundaries: "Confini"
        }
    }

    var group: String {
        switch self {
        case .name, .kind, .address, .floor, .unit: "Immobile e ubicazione"
        case .cadastralTown, .cadastralCode, .section, .sheet, .parcel, .subaltern, .category, .grade: "Catasto"
        case .consistency, .surface, .cadastralIncome, .dominicalIncome, .agriculturalIncome: "Superfici e rendite"
        case .right, .share, .boundaries: "Diritti e confini"
        }
    }

    func applies(to kind: PropertyKind) -> Bool {
        switch self {
        case .floor, .unit, .consistency, .cadastralIncome: kind == .building
        case .dominicalIncome, .agriculturalIncome: kind == .land
        default: true
        }
    }

    func value(for property: RealProperty) -> String? {
        guard applies(to: property.kind) else { return nil }
        switch self {
        case .name: return property.name
        case .kind: return property.kind.name
        case .address: return property.location.text.filled
        case .floor: return property.floor.filled
        case .unit: return property.unit.filled
        case .cadastralTown: return property.cadastralTown.filled ?? property.location.town.filled
        case .cadastralCode: return property.cadastralCode.filled
        case .section: return property.section.filled
        case .sheet: return property.sheet.filled
        case .parcel: return property.parcel.filled
        case .subaltern: return property.subaltern.filled
        case .category: return property.category.filled
        case .grade: return property.grade.filled
        case .consistency: return property.consistency.filled
        case .surface: return property.surface.filled
        case .cadastralIncome: return property.formattedAmount(property.cadastralIncome)
        case .dominicalIncome: return property.formattedAmount(property.dominicalIncome)
        case .agriculturalIncome: return property.formattedAmount(property.agriculturalIncome)
        case .right: return property.right.filled
        case .share: return property.share.filled
        case .boundaries: return property.boundaries.filled
        }
    }
}
