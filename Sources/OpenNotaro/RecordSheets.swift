import SwiftUI

struct RecordForm<Content: View>: View {
    @Environment(\.closeRecordWindow) private var dismiss
    let title: String
    let subtitle: String
    let save: () -> Void
    @ViewBuilder let content: Content

    var body: some View {
        VStack(spacing: 0) {
            VStack(alignment: .leading, spacing: 5) {
                Text(title).font(.system(size: 23, weight: .semibold))
                Text(subtitle).font(.system(size: 12)).foregroundStyle(Palette.muted)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, 24)
            .padding(.vertical, 17)
            .background(Palette.panel)
            Divider()
            ScrollView {
                content.padding(20)
            }
            .background(Palette.panel)
            Divider()
            HStack {
                Spacer()
                Button("Annulla", role: .cancel) { dismiss() }.keyboardShortcut(.cancelAction)
                Button("Salva scheda") { save(); dismiss() }
                    .buttonStyle(.borderedProminent)
                    .tint(Palette.accent)
                    .keyboardShortcut(.defaultAction)
            }
            .padding(.horizontal, 24)
            .padding(.vertical, 13)
            .background(Palette.panel)
        }
        .frame(minWidth: 620, idealWidth: 746, maxWidth: .infinity,
               minHeight: 440, idealHeight: 565, maxHeight: .infinity)
        .foregroundStyle(Palette.ink)
        .background(Palette.panel)
    }
}

struct RecordSection<Content: View>: View {
    let title: String
    @ViewBuilder let content: Content

    var body: some View {
        VStack(alignment: .leading, spacing: 11) {
            Text(title).font(.system(size: 13, weight: .semibold))
                .foregroundStyle(Palette.accent)
            content
        }
        .padding(13)
        .frame(maxWidth: .infinity, alignment: .topLeading)
        .background(.white, in: RoundedRectangle(cornerRadius: 8))
        .overlay(RoundedRectangle(cornerRadius: 8).strokeBorder(Palette.edge, lineWidth: 1))
    }
}

struct NamedInput: View {
    let title: String
    @Binding var value: String
    var prompt = ""
    var axis: Axis = .horizontal

    var body: some View {
        VStack(alignment: .leading, spacing: 3) {
            Text(title).font(.system(size: 10, weight: .medium)).foregroundStyle(Palette.muted)
            TextField(title, text: $value, prompt: Text(prompt), axis: axis)
                .textFieldStyle(.roundedBorder)
                .accessibilityLabel(title)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

struct AddressInputs: View {
    @Binding var address: CivicAddress

    var body: some View {
        HStack {
            NamedInput(title: "Via o piazza", value: $address.street)
            NamedInput(title: "Civico", value: $address.number).frame(width: 65)
        }
        NamedInput(title: "Comune", value: $address.town)
        HStack {
            NamedInput(title: "Provincia", value: $address.province, prompt: "Sigla")
            NamedInput(title: "CAP", value: $address.postcode)
        }
    }
}

struct MunicipalityInput: View {
    let title: String
    @Binding var name: String
    var province: Binding<String>?
    @Binding var code: String
    var prompt = ""
    @State private var searching = false

    var body: some View {
        let query = Binding(get: { name }, set: { value in
            if value != name {
                name = value
                province?.wrappedValue = ""
                code = ""
                searching = true
            }
        })
        HStack(alignment: .bottom) {
            NamedInput(title: title, value: query, prompt: prompt)
            if let province { NamedInput(title: "Provincia", value: province).frame(width: 72) }
        }
        if searching {
            ForEach(Municipality.search(name)) { place in
                Button {
                    name = place.name
                    province?.wrappedValue = place.province
                    code = place.code
                    searching = false
                } label: {
                    HStack {
                        Text(place.title)
                        Spacer()
                        Text(place.code).monospaced()
                    }
                }
                .buttonStyle(.plain)
                .font(.system(size: 11))
                .foregroundStyle(Palette.accent)
            }
        }
    }
}

struct NotarialDetailsSheet: View {
    @State var details: NotarialDetails
    let save: (NotarialDetails) -> Void

    var body: some View {
        RecordForm(title: "Dati dell’atto", subtitle: "Data, notaio, studio e riferimenti", save: { save(details) }) {
            HStack(alignment: .top, spacing: 14) {
                VStack(spacing: 12) {
                    RecordSection(title: "Stipula") {
                        NamedInput(title: "Data dell’atto", value: $details.date, prompt: "gg/mm/aaaa")
                        if let date = ItalianDate.parse(details.date) {
                            Text(ItalianDate.inWords(date)).font(.system(size: 11)).foregroundStyle(Palette.accent)
                                .textSelection(.enabled)
                        }
                        HStack {
                            NamedInput(title: "Repertorio", value: $details.repertoire)
                            NamedInput(title: "Raccolta", value: $details.collection)
                        }
                    }
                    RecordSection(title: "Notaio") {
                        NamedInput(title: "Nome e cognome", value: $details.notary)
                        Picker("Titolo", selection: $details.notarySex) {
                            Text("Notaio dott.").tag(RegistrySex.male)
                            Text("Notaia dott.ssa").tag(RegistrySex.female)
                        }
                        NamedInput(title: "Sede notarile", value: $details.seat)
                        NamedInput(title: "Distretto notarile", value: $details.district)
                    }
                }
                VStack(spacing: 12) {
                    RecordSection(title: "Studio") { AddressInputs(address: $details.office) }
                    RecordSection(title: "Anteprima apertura") {
                        Text(details.introduction(participants: []) ?? "Compila i dati per vedere la formula di apertura.")
                            .font(.system(size: 13, design: .serif))
                            .foregroundStyle(details.notary.isEmpty ? Palette.muted : Palette.ink)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }
            }
        }
    }
}

struct ParticipantSheet: View {
    @State private var person: Participant
    @State private var isRepresentative: Bool
    @State private var representation: Representation
    let isNew: Bool
    let save: (Participant) -> Void

    init(person: Participant, isNew: Bool, save: @escaping (Participant) -> Void) {
        _person = State(initialValue: person)
        _isRepresentative = State(initialValue: person.representation != nil)
        _representation = State(initialValue: person.representation ?? Representation())
        self.isNew = isNew
        self.save = save
    }

    var body: some View {
        RecordForm(title: isNew ? "Nuovo comparente" : "Scheda del comparente",
                   subtitle: "Generalità, domicilio, codice fiscale e ruolo",
                   save: {
            person.fiscalCode = FiscalCode.normalized(person.fiscalCode)
            person.representation = isRepresentative ? representation : nil
            save(person)
        }) {
            HStack(alignment: .top, spacing: 14) {
                VStack(spacing: 12) {
                    RecordSection(title: "Generalità") {
                        HStack {
                            NamedInput(title: "Cognome", value: $person.surname)
                            NamedInput(title: "Nome", value: $person.givenName)
                        }
                        HStack {
                            NamedInput(title: "Data di nascita", value: $person.birthDate, prompt: "gg/mm/aaaa")
                            Picker("Sesso anagrafico", selection: $person.sex) {
                                Text("—").tag(RegistrySex?.none)
                                ForEach(RegistrySex.allCases) { sex in Text(sex.label).tag(Optional(sex)) }
                            }
                            .frame(width: 145)
                        }
                        MunicipalityInput(title: "Comune o luogo di nascita", name: $person.birthPlace,
                                          province: $person.birthProvince, code: $person.birthPlaceCode)
                        NamedInput(title: "Codice catastale di nascita", value: $person.birthPlaceCode, prompt: "Belfiore, es. H501")
                    }

                    RecordSection(title: "Codice fiscale") {
                        NamedInput(title: "Codice fiscale da riportare", value: $person.fiscalCode)
                            .font(.system(.body, design: .monospaced))
                        if let candidate = person.candidate {
                            HStack {
                                Text(candidate).font(.system(size: 12, weight: .semibold, design: .monospaced))
                                    .textSelection(.enabled)
                                Spacer()
                                Button("Usa codice calcolato") { person.fiscalCode = candidate }.buttonStyle(.borderless)
                            }
                        } else {
                            Text("Per il calcolo servono nome, cognome, data, sesso e codice catastale di nascita.")
                                .font(.system(size: 11)).foregroundStyle(Palette.muted)
                        }
                        if let warning = person.problems.first(where: { $0.hasPrefix("codice fiscale") }) {
                            Text(warning.prefix(1).uppercased() + warning.dropFirst()).font(.system(size: 11)).foregroundStyle(Palette.amber)
                        }
                        Link("Archivio ufficiale di comuni e Stati esteri",
                             destination: URL(string: "https://arcom.agenziaentrate.gov.it/CitizenArCom/")!)
                            .font(.system(size: 11))
                    }
                }

                VStack(spacing: 12) {
                    RecordSection(title: "Recapito") {
                        Picker("Tipo di indirizzo", selection: $person.isDomicile) {
                            Text("Domicilio").tag(true)
                            Text("Residenza").tag(false)
                        }
                        .pickerStyle(.segmented)
                        AddressInputs(address: $person.address)
                    }
                    RecordSection(title: "Ruolo e stato personale") {
                        Picker("Ruolo", selection: $person.role) {
                            ForEach(ParticipantRole.allCases) { role in Text(role.label).tag(role) }
                        }
                        NamedInput(title: "Formula alternativa per il ruolo", value: $person.roleDetail)
                        NamedInput(title: "Stato civile", value: $person.civilStatus, prompt: "es. vedovo")
                        NamedInput(title: "Regime patrimoniale", value: $person.maritalRegime)
                        NamedInput(title: "Professione", value: $person.profession)
                        NamedInput(title: "Cittadinanza", value: $person.nationality)
                    }
                    RecordSection(title: "In proprio o per conto altrui") {
                        Toggle("Interviene in rappresentanza", isOn: $isRepresentative)
                        if isRepresentative { RepresentationInputs(representation: $representation) }
                    }
                }
            }
        }
    }
}

struct RepresentationInputs: View {
    @Binding var representation: Representation

    var body: some View {
        Picker("Titolo", selection: $representation.kind) {
            ForEach(RepresentationKind.allCases) { kind in Text(kind.label).tag(kind) }
        }
        Picker("Rappresentato", selection: $representation.subjectKind) {
            ForEach(RepresentedSubjectKind.allCases) { kind in Text(kind.label).tag(kind) }
        }
        NamedInput(title: representation.subjectKind == .organization ? "Denominazione" : "Nome e cognome",
                   value: $representation.subjectName)
        if representation.subjectKind == .organization {
            HStack {
                NamedInput(title: "Codice fiscale ente", value: $representation.subjectTaxCode)
                NamedInput(title: "Partita IVA", value: $representation.vatNumber)
            }
            NamedInput(title: "Registro imprese e REA", value: $representation.registerReference)
        } else {
            NamedInput(title: "Codice fiscale del rappresentato", value: $representation.subjectTaxCode)
        }
        AddressInputs(address: $representation.subjectAddress)
        NamedInput(title: "Fonte dei poteri", value: $representation.authority, prompt: "es. procura speciale")
        HStack {
            NamedInput(title: "Data della fonte", value: $representation.authorityDate, prompt: "gg/mm/aaaa")
            NamedInput(title: "Repertorio o riferimento", value: $representation.authorityReference)
        }
    }
}

struct RealPropertySheet: View {
    @State var property: RealProperty
    let isNew: Bool
    let save: (RealProperty) -> Void

    var body: some View {
        let building = property.kind == .building
        RecordForm(title: isNew ? "Nuovo immobile" : "Scheda dell’immobile", subtitle: "Ubicazione, catasto e diritti",
                   save: { save(property) }) {
            HStack(alignment: .top, spacing: 14) {
                VStack(spacing: 12) {
                    RecordSection(title: "Immobile") {
                        Picker("Tipo", selection: $property.kind) {
                            ForEach(PropertyKind.allCases) { type in Text(type.name).tag(type) }
                        }
                        .pickerStyle(.segmented)
                        NamedInput(title: "Descrizione", value: $property.description, prompt: "es. Appartamento")
                        AddressInputs(address: $property.location)
                        if building {
                            HStack {
                                NamedInput(title: "Piano", value: $property.floor)
                                NamedInput(title: "Interno", value: $property.unit)
                            }
                        }
                    }
                    RecordSection(title: "Diritti e confini") {
                        HStack {
                            NamedInput(title: "Diritto", value: $property.right, prompt: "es. piena proprietà")
                            NamedInput(title: "Quota", value: $property.share, prompt: "es. 1/1")
                        }
                        NamedInput(title: "Confini", value: $property.boundaries, axis: .vertical)
                    }
                }
                VStack(spacing: 12) {
                    RecordSection(title: building ? "Catasto Fabbricati" : "Catasto Terreni") {
                        MunicipalityInput(title: "Comune catastale", name: $property.cadastralTown,
                                          code: $property.cadastralCode, prompt: property.location.town)
                        NamedInput(title: "Codice catastale", value: $property.cadastralCode)
                        HStack {
                            NamedInput(title: "Sezione", value: $property.section)
                            NamedInput(title: "Foglio", value: $property.sheet)
                            NamedInput(title: "Particella", value: $property.parcel)
                            NamedInput(title: "Subalterno", value: $property.subaltern)
                        }
                        HStack {
                            NamedInput(title: building ? "Categoria" : "Qualità", value: $property.category)
                            NamedInput(title: "Classe", value: $property.grade)
                        }
                        HStack {
                            if building { NamedInput(title: "Consistenza", value: $property.consistency, prompt: "es. 5 vani") }
                            NamedInput(title: "Superficie", value: $property.surface, prompt: "es. 94 m²")
                        }
                        if building {
                            NamedInput(title: "Rendita catastale", value: $property.cadastralIncome, prompt: "es. 646,87")
                        } else {
                            HStack {
                                NamedInput(title: "Reddito dominicale", value: $property.dominicalIncome)
                                NamedInput(title: "Reddito agrario", value: $property.agriculturalIncome)
                            }
                        }
                    }
                }
            }
        }
    }
}
