import Foundation

extension String {
    var trimmed: String { trimmingCharacters(in: .whitespacesAndNewlines) }
    var filled: String? { trimmed.isEmpty ? nil : trimmed }
    var prepositionA: String { lowercased().hasPrefix("a") ? "ad" : "a" }
}

enum ItalianDate {
    private static let locale = Locale(identifier: "it_IT")

    static func parse(_ raw: String) -> DateComponents? {
        let parts = raw.trimmed.split(separator: "/", omittingEmptySubsequences: false)
        guard parts.count == 3, (1...2).contains(parts[0].count), (1...2).contains(parts[1].count),
              parts[2].count == 4, let day = Int(parts[0]), let month = Int(parts[1]),
              let year = Int(parts[2]), year > 0 else { return nil }
        let components = DateComponents(year: year, month: month, day: day)
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(secondsFromGMT: 0)!
        guard let date = calendar.date(from: components),
              calendar.dateComponents([.year, .month, .day], from: date) == components else { return nil }
        return components
    }

    static func readable(_ date: DateComponents) -> String {
        guard let day = date.day, let month = date.month, let year = date.year else { return "" }
        return "\(day) \(monthNames[month - 1]) \(year)"
    }

    static func inWords(_ date: DateComponents) -> String {
        guard let day = date.day, let month = date.month, let year = date.year else { return "" }
        return "\(dayWords(day)) del mese di \(monthName(month)) dell’anno \(words(year))"
    }

    static func dayWords(_ day: Int) -> String { day == 1 ? "primo" : words(day) }

    static func monthName(_ month: Int) -> String { monthNames[month - 1] }

    static func words(_ value: Int) -> String {
        let formatter = NumberFormatter()
        formatter.locale = locale
        formatter.numberStyle = .spellOut
        return (formatter.string(from: NSNumber(value: value)) ?? String(value))
            .replacingOccurrences(of: "\u{00AD}", with: "")
    }

    private static let monthNames = [
        "gennaio", "febbraio", "marzo", "aprile", "maggio", "giugno",
        "luglio", "agosto", "settembre", "ottobre", "novembre", "dicembre"
    ]
}

struct Municipality: Identifiable {
    var id: String { code }
    let name: String
    let province: String
    let code: String

    var title: String { province.isEmpty ? name : "\(name) (\(province))" }

    private static let inventory: [(key: String, municipality: Municipality)] = {
        #if OPENNOTARO_PORTABLE
        let url: URL? = URL(fileURLWithPath: FileManager.default.currentDirectoryPath, isDirectory: true)
            .appendingPathComponent("Comuni.tsv")
        #elseif SWIFT_PACKAGE
        let url = Bundle.module.url(forResource: "Comuni", withExtension: "tsv")
        #else
        let url: URL? = Bundle.main.url(forResource: "Comuni", withExtension: "tsv")
            ?? URL(fileURLWithPath: CommandLine.arguments[0]).deletingLastPathComponent().appendingPathComponent("Comuni.tsv")
        #endif
        guard let url, let content = try? String(contentsOf: url, encoding: .utf8) else { return [] }
        return content.split(whereSeparator: \.isNewline).compactMap { line in
            let columns = line.split(separator: "\t", omittingEmptySubsequences: false)
            guard columns.count == 3 else { return nil }
            let item = Municipality(name: String(columns[0]), province: String(columns[1]), code: String(columns[2]))
            return (key(item.name), item)
        }
    }()

    static func search(_ query: String) -> [Municipality] {
        let key = key(query.trimmed)
        guard key.count >= 2 else { return [] }
        return inventory.lazy.filter { $0.key.hasPrefix(key) || $0.municipality.code == key.uppercased() }
            .prefix(7).map(\.municipality)
    }

    private static func key(_ string: String) -> String {
        string.folding(options: [.diacriticInsensitive, .caseInsensitive], locale: Locale(identifier: "it_IT"))
    }
}

enum RegistrySex: String, Codable, CaseIterable, Identifiable {
    case male, female
    var id: Self { self }
    var label: String { self == .male ? "M" : "F" }
}

enum FiscalCode {
    private static let letters = Array("ABCDEFGHIJKLMNOPQRSTUVWXYZ")
    private static let months = Array("ABCDEHLMPRST")
    private static let oddValues = [1, 0, 5, 7, 9, 13, 15, 17, 19, 21, 2, 4, 18, 20, 11, 3, 6, 8, 12, 14, 16, 10, 22, 25, 24, 23]
    private static let substitutions = Array("LMNPQRSTUV")
    private static let digitPositions = [6, 7, 9, 10, 12, 13, 14]

    static func calculate(surname: String, name: String, birth: DateComponents, sex: RegistrySex, place: String) -> String? {
        let code = normalized(place)
        guard code.range(of: #"^[A-Z][0-9]{3}$"#, options: .regularExpression) != nil,
              let month = birth.month, months.indices.contains(month - 1), let day = birth.day, (1...31).contains(day),
              let year = birth.year, let familyCode = namePart(surname), let givenCode = namePart(name, given: true)
        else { return nil }
        let encodedDay = day + (sex == .female ? 40 : 0)
        let base = familyCode + givenCode + String(format: "%02d%@%02d", year % 100, String(months[month - 1]), encodedDay) + code
        guard let check = controlCharacter(base) else { return nil }
        return base + String(check)
    }

    static func normalized(_ code: String) -> String {
        code.filter { !$0.isWhitespace }.uppercased()
    }

    static func isValid(_ code: String) -> Bool {
        let code = normalized(code)
        let characters = Array(code)
        guard characters.count == 16, let check = characters.last, controlCharacter(String(characters.dropLast())) == check
        else { return false }
        let base = ordinaryBase(code)
        guard base.range(of: #"^[A-Z]{6}[0-9]{2}[ABCDEHLMPRST][0-9]{2}[A-Z][0-9]{3}$"#, options: .regularExpression) != nil
        else { return false }
        let decoded = Array(base)
        guard let month = months.firstIndex(of: decoded[8]), let rawDay = Int(String(decoded[9...10])) else { return false }
        let maxDay = [31, 29, 31, 30, 31, 30, 31, 31, 30, 31, 30, 31][month]
        return (1...maxDay).contains(rawDay) || (41...(40 + maxDay)).contains(rawDay)
    }

    static func matches(_ code: String, calculated: String) -> Bool {
        isValid(code) && ordinaryBase(normalized(code)) == ordinaryBase(calculated)
    }

    private static func ordinaryBase(_ code: String) -> String {
        var characters = Array(code.prefix(15))
        guard characters.count == 15 else { return "" }
        for index in digitPositions {
            if let digit = substitutions.firstIndex(of: characters[index]) { characters[index] = Character(String(digit)) }
        }
        return String(characters)
    }

    private static func namePart(_ string: String, given: Bool = false) -> String? {
        let ascii = string.folding(options: [.diacriticInsensitive, .widthInsensitive], locale: Locale(identifier: "it_IT"))
            .uppercased().filter { letters.contains($0) }
        guard !ascii.isEmpty else { return nil }
        let consonants = Array(ascii.filter { !"AEIOU".contains($0) })
        if given && consonants.count >= 4 { return String([consonants[0], consonants[2], consonants[3]]) }
        let vowels = ascii.filter { "AEIOU".contains($0) }
        return String((String(consonants) + vowels + "XXX").prefix(3))
    }

    private static func controlCharacter(_ base: String) -> Character? {
        guard base.count == 15 else { return nil }
        var sum = 0
        for (index, character) in base.enumerated() {
            guard let value = letters.firstIndex(of: character) ?? (character.isASCII ? character.wholeNumberValue : nil)
            else { return nil }
            sum += index.isMultiple(of: 2) ? oddValues[value] : value
        }
        return letters[sum % 26]
    }
}

struct CivicAddress: Codable, Equatable {
    var street = ""
    var number = ""
    var town = ""
    var province = ""
    var postcode = ""

    var place: String {
        [town.filled, province.filled.map { "(\($0.uppercased()))" }]
            .compactMap { $0 }.joined(separator: " ")
    }

    var text: String {
        let line = [street.filled, number.filled.map { $0.lowercased() == "snc" ? "s.n.c." : "n. \($0)" }].compactMap { $0 }.joined(separator: " ")
        if let line = line.filled, let place = place.filled {
            return "\(line) \(place.prepositionA) \(place)"
        }
        return line.filled ?? place
    }
}

enum ParticipantRole: String, Codable, CaseIterable, Identifiable {
    case seller, buyer, principal, attorney, witness, spouse, interpreter, transferor, transferee
    case bareOwner, usufructuary, interveningParty, other
    var id: Self { self }

    var label: String {
        switch self {
        case .seller: "Parte venditrice"
        case .buyer: "Parte acquirente"
        case .principal: "Parte conferente"
        case .attorney: "Procuratore"
        case .witness: "Testimone"
        case .spouse: "Coniuge interveniente"
        case .interpreter: "Interprete"
        case .transferor: "Parte cedente"
        case .transferee: "Parte cessionaria"
        case .bareOwner: "Titolare della nuda proprietà"
        case .usufructuary: "Parte usufruttuaria"
        case .interveningParty: "Parte interveniente"
        case .other: "Altro ruolo"
        }
    }
}

enum RepresentationKind: String, Codable, CaseIterable, Identifiable {
    case attorney, legal, parent, guardian, other
    var id: Self { self }

    var label: String {
        switch self {
        case .attorney: "Procura"
        case .legal: "Rappresentanza legale"
        case .parent: "Responsabilità genitoriale"
        case .guardian: "Tutela"
        case .other: "Altro potere"
        }
    }

    var formula: String {
        switch self {
        case .attorney: "in forza di procura"
        case .legal: "quale rappresentante legale"
        case .parent: "nell’esercizio della responsabilità genitoriale"
        case .guardian: "in qualità di tutore"
        case .other: "per il potere indicato"
        }
    }
}

enum RepresentedSubjectKind: String, Codable, CaseIterable, Identifiable {
    case individual, organization
    var id: Self { self }
    var label: String { self == .individual ? "Persona fisica" : "Società o ente" }
}

struct Representation: Codable, Equatable {
    var kind: RepresentationKind = .attorney
    var subjectKind: RepresentedSubjectKind = .individual
    var subjectName = ""
    var subjectAddress = CivicAddress()
    var subjectTaxCode = ""
    var vatNumber = ""
    var registerReference = ""
    var authority = ""
    var authorityDate = ""
    var authorityReference = ""

    var problems: [String] {
        var result: [String] = []
        if subjectName.filled == nil { result.append("rappresentato da indicare") }
        if authority.filled == nil { result.append("fonte dei poteri da indicare") }
        if authorityDate.filled != nil && ItalianDate.parse(authorityDate) == nil {
            result.append("data della fonte dei poteri da verificare")
        }
        if subjectTaxCode.filled != nil && subjectKind == .individual && !FiscalCode.isValid(subjectTaxCode) {
            result.append("codice fiscale del rappresentato da verificare")
        }
        return result
    }

    var text: String {
        let subject = [
            subjectName.filled ?? "⟦soggetto rappresentato⟧",
            subjectAddress.text.filled.map { "\(subjectKind == .organization ? "con sede" : "con recapito") in \($0)" },
            subjectTaxCode.filled.map { "codice fiscale \($0.uppercased())" },
            subjectKind == .organization ? vatNumber.filled.map { "partita IVA \($0)" } : nil,
            subjectKind == .organization ? registerReference.filled : nil
        ].compactMap { $0 }.joined(separator: ", ")
        let source = [
            authority.filled,
            ItalianDate.parse(authorityDate).map { "del \(ItalianDate.readable($0))" },
            authorityReference.filled.map { "(\($0))" }
        ].compactMap { $0 }.joined(separator: " ")
        return "interviene in nome e per conto di " + subject + ", " + kind.formula
            + (source.filled.map { "; fonte dei poteri: \($0)" } ?? "")
    }
}

struct Participant: Codable, Equatable, Identifiable {
    var id = UUID()
    var givenName = ""
    var surname = ""
    var birthDate = ""
    var birthPlace = ""
    var birthProvince = ""
    var birthPlaceCode = ""
    var sex: RegistrySex?
    var address = CivicAddress()
    var isDomicile = true
    var civilStatus = ""
    var maritalRegime = ""
    var profession = ""
    var nationality = ""
    var fiscalCode = ""
    var role: ParticipantRole = .other
    var roleDetail = ""
    var representation: Representation?

    var name: String {
        [surname.filled?.uppercased(), givenName.filled].compactMap { $0 }.joined(separator: " ")
    }

    var roleText: String {
        if let custom = roleDetail.filled { return custom }
        return role == .other ? "" : role.label.lowercased()
    }

    var partyName: String? {
        if let representation { return representation.subjectName.filled }
        return name.filled
    }

    var candidate: String? {
        guard let date = ItalianDate.parse(birthDate), let sex else { return nil }
        return FiscalCode.calculate(surname: surname, name: givenName, birth: date, sex: sex, place: birthPlaceCode)
    }

    var problems: [String] {
        var result: [String] = []
        if surname.filled == nil { result.append("cognome mancante") }
        if givenName.filled == nil { result.append("nome mancante") }
        if ItalianDate.parse(birthDate) == nil { result.append("data di nascita da completare") }
        if birthPlace.filled == nil { result.append("luogo di nascita mancante") }
        if sex == nil { result.append("sesso anagrafico da indicare") }
        if address.street.filled == nil || address.town.filled == nil { result.append("indirizzo incompleto") }
        if roleText.filled == nil { result.append("ruolo nell’atto mancante") }
        if !FiscalCode.isValid(fiscalCode) {
            result.append(fiscalCode.filled == nil ? "codice fiscale da confermare" : "codice fiscale da verificare")
        } else if let candidate, !FiscalCode.matches(fiscalCode, calculated: candidate) {
            result.append("codice fiscale da confrontare con i dati di nascita")
        }
        result.append(contentsOf: representation?.problems ?? [])
        return result
    }

    var text: String {
        let female = sex == .female
        let birth = ItalianDate.parse(birthDate).map(ItalianDate.readable)
        let birthplace = [birthPlace.filled, birthProvince.filled.map { "(\($0.uppercased()))" }].compactMap { $0 }.joined(separator: " ")
        let origin = [birthplace.filled.map { "\($0.prepositionA) \($0)" }, birth.map { "il \($0)" }].compactMap { $0 }.joined(separator: " ")
        let residence = address.text.filled.map { "\(isDomicile ? (female ? "domiciliata" : "domiciliato") : "residente") \(address.street.filled == nil ? $0.prepositionA : "in") \($0)" }
        return [
            name.filled, origin.filled.map { "\(female ? "nata" : "nato") \($0)" }, residence,
            civilStatus.filled.map { "stato civile \($0)" },
            maritalRegime.filled.map { "in regime di \($0)" },
            profession.filled.map { "di professione \($0)" },
            nationality.filled.map { "di cittadinanza \($0)" },
            fiscalCode.filled.map { "codice fiscale \(FiscalCode.normalized($0))" },
            roleText.filled.map { "\(female ? "indicata" : "indicato") come \($0)" },
            representation?.text
        ].compactMap { $0 }.joined(separator: ", ")
    }
}

enum PropertyKind: String, Codable, CaseIterable, Identifiable {
    case building, land
    var id: Self { self }
    var name: String { self == .building ? "Fabbricato" : "Terreno" }
}

struct RealProperty: Codable, Equatable, Identifiable {
    var id = UUID()
    var kind: PropertyKind = .building
    var description = ""
    var location = CivicAddress()
    var floor = ""
    var unit = ""
    var cadastralTown = ""
    var cadastralCode = ""
    var section = ""
    var sheet = ""
    var parcel = ""
    var subaltern = ""
    var category = ""
    var grade = ""
    var consistency = ""
    var surface = ""
    var cadastralIncome = ""
    var dominicalIncome = ""
    var agriculturalIncome = ""
    var right = ""
    var share = ""
    var boundaries = ""

    var name: String { description.filled ?? kind.name }

    var identifier: String {
        [sheet.filled.map { "Foglio \($0)" }, parcel.filled.map { "part. \($0)" },
         subaltern.filled.map { "sub. \($0)" }].compactMap { $0 }.joined(separator: " · ")
    }

    var problems: [String] {
        var result: [String] = []
        if location.town.filled == nil && cadastralTown.filled == nil { result.append("comune mancante") }
        if sheet.filled == nil { result.append("foglio catastale mancante") }
        if parcel.filled == nil { result.append("particella mancante") }
        let amounts = kind == .building ? [cadastralIncome] : [dominicalIncome, agriculturalIncome]
        if amounts.contains(where: { $0.filled != nil && formattedAmount($0) == nil }) {
            result.append("importi catastali da verificare")
        }
        return result
    }

    var text: String {
        let address = location.text.filled.map { "ubicato \(location.street.filled == nil ? $0.prepositionA : "in") \($0)" }
        let position = kind == .building
            ? [floor.filled.map { "piano \($0)" }, unit.filled.map { "interno \($0)" }].compactMap { $0 }
            : []
        let identifying = [
            section.filled.map { "sezione \($0)" }, sheet.filled.map { "foglio \($0)" },
            parcel.filled.map { "particella \($0)" }, subaltern.filled.map { "subalterno \($0)" }
        ].compactMap { $0 }
        let cadastralPlace = cadastralTown.filled ?? location.town.filled
        let cadastre = ("Catasto \(kind == .building ? "Fabbricati" : "Terreni")"
            + (cadastralPlace.map { " del Comune di \($0)" } ?? "")
            + (cadastralCode.filled.map { " (\($0.uppercased()))" } ?? ""))
        let details = [
            category.filled.map { "\(kind == .building ? "categoria" : "qualità") \($0)" },
            grade.filled.map { "classe \($0)" },
            kind == .building ? consistency.filled.map { "consistenza \($0)" } : nil,
            surface.filled.map { "superficie \($0)" },
            kind == .building ? formattedAmount(cadastralIncome).map { "rendita catastale \($0)" } : nil,
            kind == .land ? formattedAmount(dominicalIncome).map { "reddito dominicale \($0)" } : nil,
            kind == .land ? formattedAmount(agriculturalIncome).map { "reddito agrario \($0)" } : nil
        ].compactMap { $0 }
        let title = [name, address].compactMap { $0 } + position
        let coordinates = ([cadastre] + identifying + details).joined(separator: ", ")
        let rights = [right.filled.map { "diritto di \($0)" }, share.filled.map { "quota \($0)" },
                      boundaries.filled.map { "confini \($0)" }].compactMap { $0 }
        return ([title.joined(separator: ", "), coordinates] + rights).joined(separator: "; ")
    }

    func formattedAmount(_ raw: String) -> String? {
        FieldDefinition(name: "", section: "", type: .amount).formatted(raw)
    }
}

struct NotarialDetails: Codable, Equatable {
    var date = ""
    var notary = ""
    var notarySex: RegistrySex = .male
    var seat = ""
    var district = ""
    var office = CivicAddress()
    var repertoire = ""
    var collection = ""

    var problems: [String] {
        var result: [String] = []
        if ItalianDate.parse(date) == nil { result.append("data dell’atto da completare") }
        if notary.filled == nil { result.append("nome del notaio mancante") }
        if seat.filled == nil { result.append("sede notarile mancante") }
        if district.filled == nil { result.append("distretto mancante") }
        if office.street.filled == nil || office.town.filled == nil { result.append("indirizzo dello studio incompleto") }
        return result
    }

    func appearanceFormula(_ participants: [Participant]) -> String {
        guard participants.count == 1 else { return "sono comparsi" }
        return participants[0].sex == .female ? "è comparsa" : "è comparso"
    }

    func introduction(participants: [Participant]) -> String? {
        guard notary.filled != nil || date.filled != nil || seat.filled != nil else { return nil }
        let female = notarySex == .female
        let day = ItalianDate.parse(date).map(ItalianDate.inWords) ?? "⟦data dell’atto⟧"
        let name = notary.filled ?? "⟦nome del notaio⟧"
        let seat = seat.filled ?? "⟦sede notarile⟧"
        let district = district.filled ?? "⟦distretto notarile⟧"
        let address = office.text.filled ?? "⟦indirizzo dello studio⟧"
        let arrival = appearanceFormula(participants)
        return "Il giorno \(day), avanti a me \(female ? "notaia dott.ssa" : "notaio dott.") \(name), \(female ? "notaia" : "notaio") in \(seat), \(female ? "iscritta" : "iscritto") al Distretto Notarile di \(district), nel mio studio sito in \(address), \(arrival):"
    }
}

struct NotarialRecords: Codable, Equatable {
    var details = NotarialDetails()
    var participants: [Participant] = []
    var properties: [RealProperty] = []

    func text(for type: FieldType) -> String? {
        switch type {
        case .deedOpening: details.introduction(participants: participants)
        case .deedDate: ItalianDate.parse(details.date).map(ItalianDate.inWords)
        case .deedDay: ItalianDate.parse(details.date)?.day.map(ItalianDate.dayWords)
        case .deedMonth: ItalianDate.parse(details.date)?.month.map(ItalianDate.monthName)
        case .deedYear: ItalianDate.parse(details.date)?.year.map(ItalianDate.words)
        case .deedNumericDate: ItalianDate.parse(details.date).map { String(format: "%02d/%02d/%04d", $0.day ?? 0, $0.month ?? 0, $0.year ?? 0) }
        case .notaryTitle: details.notarySex == .female ? "notaia dott.ssa" : "notaio dott."
        case .notaryName: details.notary.filled
        case .notaryRole: details.notarySex == .female ? "notaia" : "notaio"
        case .notarySeat: details.seat.filled
        case .notaryRegistered: details.notarySex == .female ? "iscritta" : "iscritto"
        case .notarialDistrict: details.district.filled
        case .officeAddress: details.office.text.filled
        case .officeStreet: details.office.street.filled
        case .officeNumber: details.office.number.filled
        case .officeCivic: details.office.number.filled.map { $0.lowercased() == "snc" ? " s.n.c." : " n. \($0)" }
        case .officeTown: details.office.town.filled
        case .officeTownPhrase: details.office.town.filled.map { " \($0.prepositionA) \($0)" }
        case .officeProvince: details.office.province.filled?.uppercased()
        case .officeProvincePhrase: details.office.province.filled.map { " (\($0.uppercased()))" }
        case .officePostcode: details.office.postcode.filled
        case .appearanceFormula: details.appearanceFormula(participants)
        case .appearances: block(participants.map { $0.text.filled ?? "⟦comparente da completare⟧" })
        case .properties: block(properties.map(\.text))
        case .sellerNames: names(for: .seller)
        case .buyerNames: names(for: .buyer)
        case .deedReference:
            [details.repertoire.filled.map { "Repertorio n. \($0)" },
             details.collection.filled.map { "Raccolta n. \($0)" }].compactMap { $0 }.joined(separator: "  ·  ").filled
        default: nil
        }
    }

    func problems(for type: FieldType) -> [String] {
        switch type {
        case .deedOpening: details.problems
        case .deedDate: ItalianDate.parse(details.date) == nil ? ["data dell’atto da completare"] : []
        case .appearances: participants.flatMap { person in
            person.problems.map { "\(person.name.filled ?? "Comparente"): \($0)" }
        }
        case .properties: properties.flatMap { property in property.problems.map { "\(property.name): \($0)" } }
        case .sellerNames: participants.filter { $0.role == .seller && $0.partyName == nil }.map { _ in "Nome della parte venditrice mancante" }
        case .buyerNames: participants.filter { $0.role == .buyer && $0.partyName == nil }.map { _ in "Nome della parte acquirente mancante" }
        default: []
        }
    }

    private func names(for role: ParticipantRole) -> String? {
        let names = participants.filter { $0.role == role }.compactMap(\.partyName)
            .reduce(into: [String]()) { result, name in
                if !result.contains(name) { result.append(name) }
            }
        #if os(Windows)
        guard let last = names.last else { return nil }
        return names.count == 1 ? last : names.dropLast().joined(separator: ", ") + " e " + last
        #else
        return names.formatted(.list(type: .and).locale(Locale(identifier: "it_IT"))).filled
        #endif
    }

    private func block(_ values: [String]) -> String? {
        guard !values.isEmpty else { return nil }
        return values.enumerated().map { index, text in
            text + (index == values.count - 1 ? "." : ";")
        }.joined(separator: "\n\n")
    }
}
