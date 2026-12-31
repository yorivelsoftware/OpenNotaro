import Foundation

enum FieldType: String, Codable, CaseIterable, Identifiable {
    case text, longText, date, amount, choice, boolean, recordValue, articleNumber, pageNumber, saleSection, guidedSection
    case deedOpening, deedDate, appearances, properties, sellerNames, buyerNames, deedReference
    case deedDay, deedMonth, deedYear, deedNumericDate
    case notaryTitle, notaryName, notaryRole, notarySeat, notaryRegistered, notarialDistrict
    case officeAddress, officeStreet, officeNumber, officeCivic, officeTown, officeTownPhrase, officeProvince
    case officeProvincePhrase, officePostcode, appearanceFormula

    var id: Self { self }

    var title: String {
        switch self {
        case .text: "Testo"
        case .longText: "Testo lungo"
        case .date: "Data"
        case .amount: "Importo"
        case .choice: "Scelta"
        case .boolean: "Sì / No"
        case .recordValue: "Campo da scheda"
        case .articleNumber: "Numero articolo"
        case .pageNumber: "Numero di pagina"
        case .saleSection: "Sezione di compravendita"
        case .guidedSection: "Sezione guidata"
        case .deedOpening: "Apertura notarile"
        case .deedDate: "Data dell’atto in lettere"
        case .appearances: "Comparizioni"
        case .properties: "Descrizione degli immobili"
        case .sellerNames: "Nomi della parte venditrice"
        case .buyerNames: "Nomi della parte acquirente"
        case .deedReference: "Repertorio e raccolta"
        case .deedDay: "Giorno dell’atto in lettere"
        case .deedMonth: "Mese dell’atto"
        case .deedYear: "Anno dell’atto in lettere"
        case .deedNumericDate: "Data dell’atto in cifre"
        case .notaryTitle: "Titolo del notaio"
        case .notaryName: "Nome e cognome del notaio"
        case .notaryRole: "Qualifica del notaio"
        case .notarySeat: "Sede notarile"
        case .notaryRegistered: "Formula di iscrizione"
        case .notarialDistrict: "Distretto notarile"
        case .officeAddress: "Indirizzo completo dello studio"
        case .officeStreet: "Via dello studio"
        case .officeNumber: "Numero civico dello studio"
        case .officeCivic: "Civico con prefisso"
        case .officeTown: "Comune dello studio"
        case .officeTownPhrase: "Comune con preposizione"
        case .officeProvince: "Provincia dello studio"
        case .officeProvincePhrase: "Provincia tra parentesi"
        case .officePostcode: "CAP dello studio"
        case .appearanceFormula: "Formula di comparizione"
        }
    }

    var isGenerated: Bool {
        switch self {
        case .text, .longText, .date, .amount, .choice, .boolean: false
        default: true
        }
    }

    var isGuidedSection: Bool { self == .saleSection || self == .guidedSection }

    static let openingComponents: [Self] = [
        .deedDate, .deedNumericDate, .deedDay, .deedMonth, .deedYear,
        .notaryTitle, .notaryName, .notaryRole, .notarySeat, .notaryRegistered, .notarialDistrict,
        .officeAddress, .officeStreet, .officeNumber, .officeCivic, .officeTown, .officeTownPhrase,
        .officeProvince, .officeProvincePhrase, .officePostcode, .appearanceFormula
    ]

    var normallyRequired: Bool {
        switch self {
        case .deedReference, .officeNumber, .officeCivic, .officeProvince, .officeProvincePhrase, .officePostcode: false
        default: true
        }
    }

    var sourceInput: WritableKeyPath<NotarialDetails, String>? {
        switch self {
        case .deedDate, .deedNumericDate, .deedDay, .deedMonth, .deedYear: \.date
        case .notaryName: \.notary
        case .notarySeat: \.seat
        case .notarialDistrict: \.district
        case .officeStreet: \.office.street
        case .officeNumber, .officeCivic: \.office.number
        case .officeTown, .officeTownPhrase: \.office.town
        case .officeProvince, .officeProvincePhrase: \.office.province
        case .officePostcode: \.office.postcode
        default: nil
        }
    }

    var sourceLabel: String {
        switch self {
        case .deedDate, .deedNumericDate, .deedDay, .deedMonth, .deedYear: "Data dell’atto (gg/mm/aaaa)"
        case .officeCivic: FieldType.officeNumber.title
        case .officeTownPhrase: FieldType.officeTown.title
        case .officeProvincePhrase: FieldType.officeProvince.title
        default: title
        }
    }

    var example: String {
        switch self {
        case .date: "gg/mm/aaaa"
        case .amount: "es. 145.000,00"
        default: "Inserisci il valore"
        }
    }
}

struct FieldDefinition: Codable, Identifiable, Equatable {
    var id = UUID()
    var name: String
    var section: String
    var type: FieldType = .text
    var required = true
    var options: [String] = []
    var recordBinding: RecordBinding?
    var articleAnchor: UUID?
    var saleSection: SaleSection?
    var guideSection: String?

    var placeholder: String { "⟦\(name)⟧" }
    var empty: String { "⟦\(name) da compilare⟧" }

    func formatted(_ raw: String) -> String? {
        let value = raw.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !value.isEmpty else { return nil }

        switch type {
        case .text, .longText:
            return value
        case .date:
            let formatter = DateFormatter()
            formatter.locale = Locale(identifier: "it_IT")
            formatter.calendar = Calendar(identifier: .gregorian)
            formatter.dateFormat = "dd/MM/yyyy"
            formatter.isLenient = false
            guard let date = formatter.date(from: value), formatter.string(from: date) == value else { return nil }
            formatter.dateFormat = "d MMMM yyyy"
            return formatter.string(from: date)
        case .amount:
            let pattern = #"^(?:[0-9]+|[0-9]{1,3}(?:\.[0-9]{3})+)(?:,[0-9]{1,2})?$"#
            guard value.range(of: pattern, options: .regularExpression) != nil,
                  let amount = Decimal(string: value.replacingOccurrences(of: ".", with: ""), locale: Locale(identifier: "it_IT"))
            else { return nil }
            let formatter = NumberFormatter()
            formatter.locale = Locale(identifier: "it_IT")
            formatter.numberStyle = .decimal
            formatter.usesGroupingSeparator = true
            formatter.minimumFractionDigits = 2
            formatter.maximumFractionDigits = 2
            return formatter.string(from: amount as NSDecimalNumber).map { "€ " + $0 }
        case .choice:
            return options.contains(value) ? value : nil
        case .boolean:
            return ["Sì", "No"].contains(value) ? value : nil
        default:
            return nil
        }
    }

    func issue(for raw: String) -> String? {
        if raw.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            return required ? "Campo obbligatorio" : nil
        }
        return formatted(raw) == nil ? "Formato non valido" : nil
    }
}
