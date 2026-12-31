import SwiftUI

struct SaleGuide: View {
    @ObservedObject var workspace: Workspace
    @Environment(\.closeRecordWindow) private var close
    let documentID: UUID
    let openDetails: () -> Void
    let openPerson: (Participant?) -> Void
    let openProperty: (RealProperty?) -> Void

    @State private var sale: SaleData
    @State private var saved: SaleData
    @State private var section: SaleSection
    @State private var selectedAsset: UUID?
    @State private var expandedRows: Set<UUID> = []
    @State private var showText = false
    @State private var showChecks = false

    static let navigate = Notification.Name("OpenNotaro.SaleGuide.navigate")

    init(workspace: Workspace, document: ActDocument, section: SaleSection,
         openDetails: @escaping () -> Void, openPerson: @escaping (Participant?) -> Void,
         openProperty: @escaping (RealProperty?) -> Void) {
        self.workspace = workspace
        self.documentID = document.id
        self.openDetails = openDetails
        self.openPerson = openPerson
        self.openProperty = openProperty
        let data = document.sale ?? SaleData()
        _sale = State(initialValue: data)
        _saved = State(initialValue: data)
        _section = State(initialValue: section)
    }

    private var document: ActDocument? { workspace.document(documentID) }
    private var records: NotarialRecords { document?.records ?? NotarialRecords() }

    var body: some View {
        Group {
            if let document {
                let currentRecords = records
                let checks = Dictionary(uniqueKeysWithValues: SaleSection.allCases.map { ($0, sale.issues(in: $0, records: currentRecords)) })
                VStack(spacing: 0) {
                    header(document)
                    Divider()
                    HStack(spacing: 0) {
                        navigation(checks)
                        Divider()
                        ScrollView {
                            VStack(alignment: .leading, spacing: 16) {
                                sectionHeading(checks[section, default: []])
                                if showText {
                                    preview(currentRecords)
                                } else {
                                    localEditNotice(document)
                                    sectionContent(currentRecords)
                                }
                            }
                            .frame(maxWidth: 770, alignment: .leading)
                            .padding(22)
                            .frame(maxWidth: .infinity, alignment: .leading)
                        }
                        .id(section)
                        .background(.white)
                    }
                    Divider()
                    footer
                }
            } else {
                ContentUnavailableView("Atto non disponibile", systemImage: "doc.badge.ellipsis")
            }
        }
        .frame(minWidth: 760, minHeight: 535)
        .foregroundStyle(Palette.ink)
        .task(id: sale) {
            guard sale != saved else { return }
            do { try await Task.sleep(for: .milliseconds(500)) } catch { return }
            apply()
        }
        .onChange(of: document?.sale) { _, latest in
            guard let latest, latest != saved else { return }
            sale = latest
            saved = latest
        }
        .onReceive(NotificationCenter.default.publisher(for: Self.navigate)) { notice in
            guard notice.object as? UUID == documentID, let next = notice.userInfo?["section"] as? SaleSection else { return }
            section = next
            showText = false
            showChecks = false
        }
        .onDisappear { apply() }
    }

    private func header(_ document: ActDocument) -> some View {
        HStack(spacing: 15) {
            Image(systemName: "house").font(.system(size: 20, weight: .medium))
                .foregroundStyle(Palette.accent)
                .frame(width: 42, height: 42)
                .background(Palette.softAccent, in: RoundedRectangle(cornerRadius: 8))
            VStack(alignment: .leading, spacing: 3) {
                Text("Compravendita guidata").font(.title2.weight(.semibold))
                Text(document.title).font(.caption).foregroundStyle(Palette.muted).lineLimit(1)
            }
            Spacer()
            Picker("Vista", selection: $showText) {
                Text("Compila").tag(false)
                Text("Testo generato").tag(true)
            }
            .labelsHidden()
            .pickerStyle(.segmented)
            .frame(width: 220)
        }
        .padding(.horizontal, 19).padding(.vertical, 13)
        .background(Palette.panel)
    }

    private func navigation(_ checks: [SaleSection: [String]]) -> some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 4) {
                ForEach(SaleSection.allCases) { item in
                    let count = checks[item, default: []].count
                    Button { section = item; showChecks = false } label: {
                        HStack(spacing: 8) {
                            Image(systemName: item.icon).frame(width: 16)
                            Text(item.title).font(.system(size: 12, weight: section == item ? .semibold : .regular))
                            Spacer(minLength: 4)
                            if count == 0 {
                                Image(systemName: "checkmark").foregroundStyle(Palette.accent).accessibilityLabel("Dati compilati")
                            } else {
                                Text("\(count)").monospacedDigit().foregroundStyle(Palette.amber)
                                    .accessibilityLabel("\(count) controlli aperti")
                            }
                        }
                        .padding(.horizontal, 8)
                        .padding(.vertical, 8)
                        .background(section == item ? Palette.softAccent : .clear, in: RoundedRectangle(cornerRadius: 6))
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    .accessibilityIdentifier("sale-step-\(item.rawValue)")
                    .accessibilityAddTraits(section == item ? .isSelected : [])
                }
            }
            .padding(10)
        }
        .frame(width: 206)
        .background(Palette.rail)
    }

    private func sectionHeading(_ checks: [String]) -> some View {
        VStack(alignment: .leading, spacing: 9) {
            Text(section.title).font(.title2.weight(.semibold)).accessibilityAddTraits(.isHeader)
            if !checks.isEmpty {
                DisclosureGroup(isExpanded: $showChecks) {
                    VStack(alignment: .leading, spacing: 5) {
                        ForEach(Array(checks.enumerated()), id: \.offset) { _, message in
                            Text(message).frame(maxWidth: .infinity, alignment: .leading)
                        }
                    }
                    .padding(.top, 5)
                } label: {
                    Label("\(checks.count) da completare o verificare", systemImage: "exclamationmark.circle")
                }
                .font(.system(size: 12))
                .foregroundStyle(Palette.amber)
            }
        }
    }

    private func preview(_ records: NotarialRecords) -> some View {
        let text = SaleText(sale: sale, records: records).render(section)
        return Text(text == SaleText.invisible ? "Nessuna clausola attiva." : text)
            .font(.system(size: 13, design: .monospaced))
            .textSelection(.enabled)
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(15)
            .background(Palette.panel, in: RoundedRectangle(cornerRadius: 8))
    }

    @ViewBuilder
    private func localEditNotice(_ document: ActDocument) -> some View {
        if let field = document.fields.first(where: { $0.saleSection == section }) {
            let links = document.body.spans.map(\.link).filter { $0.field == field.id }
            let overrides = links.filter { document.occurrenceText?[$0.occurrence] != nil }
            if !overrides.isEmpty {
                HStack {
                    Label("Il testo dell’atto contiene una modifica locale.", systemImage: "pencil")
                    Spacer()
                    Button("Ripristina testo guidato") {
                        for link in overrides { workspace.setOccurrenceText(nil, link: link, in: documentID) }
                    }
                }
                .padding(9)
                .background(Palette.panel, in: RoundedRectangle(cornerRadius: 6))
            } else if links.isEmpty && workspace.selectedID == documentID {
                Button("Inserisci la sezione nel testo") { workspace.insertSaleSection(section) }
            }
        }
    }

    @ViewBuilder
    private func sectionContent(_ records: NotarialRecords) -> some View {
        switch section {
        case .parties:
            GuideSubjects(subjects: $sale.subjects, records: records, openDetails: openDetails, openPerson: openPerson)
            fields(SaleSchema.parties, binding: general(.parties), records: records)
        case .transfer:
            fields(SaleSchema.transfer, binding: general(.transfer), records: records)
            let sellers = sale.people(for: .seller, records: records)
            let buyers = sale.people(for: .buyer, records: records)
            if sale.rows[.rights, default: []].isEmpty, sellers.count == 1, buyers.count == 1, !records.properties.isEmpty {
                Button("Imposta piena proprietà per tutti i beni") {
                    sale.rows[.rights] = records.properties.map { property in
                        SaleRow(answers: ["asset": property.id.uuidString, "seller": sellers[0].id.uuidString,
                                          "buyer": buyers[0].id.uuidString, "right": "Piena proprietà", "share": "1/1"])
                    }
                }
                .help("Crea un trasferimento 1/1 per ogni bene, da verificare prima di proseguire.")
            }
            rowPanel(.rights, records: records)
        case .assets, .technical:
            assetPanel(records, technical: section == .technical)
        case .origins:
            fields(SaleSchema.origins, binding: general(.origins), records: records)
            rowPanel(.origins, records: records)
        case .burdens:
            fields(SaleSchema.burdens, binding: general(.burdens), records: records)
            if sale.answers[.burdens]?["state"] == SaleSchema.burdensPresent { rowPanel(.burdens, records: records) }
        case .payments:
            fields(SaleSchema.payments, binding: general(.payments), records: records)
            rowPanel(.payments, records: records)
            if sale.answers[.payments]?["agency"] == "Con mediazione" { rowPanel(.agency, records: records) }
        case .possession:
            fields(SaleSchema.possession, binding: general(.possession), records: records)
        case .tax:
            fields(SaleSchema.tax, binding: general(.tax), records: records)
        case .special:
            specialPanel(records)
        case .closing:
            rowPanel(.attachments, records: records)
            fields(SaleSchema.closing, binding: general(.closing), records: records)
        }
    }

    @ViewBuilder
    private func assetPanel(_ records: NotarialRecords, technical: Bool) -> some View {
        let current = records.properties.first { $0.id == selectedAsset } ?? records.properties.first
        Button("Aggiungi fabbricato o terreno", systemImage: "plus") { openProperty(nil) }
        if let current {
            HStack {
                Picker("Bene", selection: Binding(get: { current.id }, set: { selectedAsset = $0 })) {
                    ForEach(records.properties) { Text($0.name).tag($0.id) }
                }
                Button("Modifica scheda") { openProperty(current) }
            }
            if technical {
                fields(current.kind == .building ? SaleSchema.building : SaleSchema.land,
                       binding: Binding(get: { sale.technical[current.id, default: [:]] },
                                        set: { sale.technical[current.id] = $0 }), records: records)
            } else {
                fields(SaleSchema.assets, binding: Binding(get: { sale.assets[current.id, default: [:]] },
                                                           set: { sale.assets[current.id] = $0 }), records: records)
            }
        } else {
            Text("Aggiungi una scheda con ubicazione e dati catastali.").foregroundStyle(Palette.muted)
        }
    }

    private func rowPanel(_ table: SaleTable, records: NotarialRecords) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text(table.title).font(.headline)
                Spacer()
                Button(table.addLabel, systemImage: "plus") {
                    let row = SaleRow()
                    sale.rows[table, default: []].append(row)
                    expandedRows.insert(row.id)
                }
                .accessibilityIdentifier("sale-add-\(table.rawValue)")
            }
            ForEach(Array(sale.rows[table, default: []].enumerated()), id: \.element.id) { index, row in
                let title = [row.answers["kind"], row.answers["name"], row.answers["title"], row.answers["right"]]
                    .compactMap { $0?.filled }.first ?? "\(table.singular) \(index + 1)"
                card(id: row.id, title: title, remove: { sale.rows[table, default: []].removeAll { $0.id == row.id } }) {
                    fields(SaleSchema.rows(table),
                           binding: Binding(get: { sale.rows[table]?.first { $0.id == row.id }?.answers ?? [:] },
                                            set: { value in
                                                guard let i = sale.rows[table]?.firstIndex(where: { $0.id == row.id }) else { return }
                                                sale.rows[table]?[i].answers = value
                                            }), records: records)
                }
            }
        }
    }

    private func specialPanel(_ records: NotarialRecords) -> some View {
        VStack(alignment: .leading, spacing: 9) {
            Menu("Aggiungi caso particolare", systemImage: "plus") {
                ForEach(SaleSpecialCase.all) { definition in
                    Button(definition.title) {
                        let item = SaleSpecialEntry(kind: definition.id)
                        sale.special.append(item)
                        expandedRows.insert(item.id)
                    }
                }
            }
            .fixedSize()
            if sale.special.isEmpty {
                Text("Aggiungi solo le clausole che riguardano questo atto.").foregroundStyle(Palette.muted)
            }
            ForEach(sale.special) { entry in
                card(id: entry.id, title: entry.definition?.title ?? "Caso da verificare",
                     remove: { sale.special.removeAll { $0.id == entry.id } }) {
                    if let definition = entry.definition {
                        fields(definition.inputs, binding: Binding(get: { sale.special.first { $0.id == entry.id }?.answers ?? [:] },
                                                                  set: { value in
                                                                      guard let i = sale.special.firstIndex(where: { $0.id == entry.id }) else { return }
                                                                      sale.special[i].answers = value
                                                                  }), records: records)
                    }
                }
            }
        }
    }

    private func card<Content: View>(id: UUID, title: String, remove: @escaping () -> Void,
                                    @ViewBuilder content: @escaping () -> Content) -> some View {
        DisclosureGroup(isExpanded: Binding(get: { expandedRows.contains(id) }, set: { expanded in
            if expanded { expandedRows.insert(id) } else { expandedRows.remove(id) }
        })) {
            VStack(alignment: .leading, spacing: 11) {
                content()
                Button("Rimuovi", systemImage: "trash", role: .destructive, action: remove)
                    .controlSize(.small)
            }
            .padding(.top, 9)
        } label: {
            Text(title).font(.system(size: 13, weight: .semibold)).lineLimit(2)
        }
        .padding(11)
        .background(Palette.panel, in: RoundedRectangle(cornerRadius: 7))
    }

    private func general(_ key: SaleSection) -> Binding<SaleAnswers> {
        Binding(get: { sale.answers[key, default: [:]] }, set: { sale.answers[key] = $0 })
    }

    private func fields(_ inputs: [SaleInput], binding: Binding<SaleAnswers>, records: NotarialRecords) -> some View {
        SaleFields(inputs: inputs, answers: binding, sale: sale, records: records)
    }

    private var footer: some View {
        HStack {
            Text(sale == saved ? "Modifiche applicate al testo" : "Applicazione delle modifiche…")
                .font(.caption).foregroundStyle(Palette.muted)
            Spacer()
            Button("Torna all’atto") { apply(); close() }
                .buttonStyle(.borderedProminent).tint(Palette.accent)
        }
        .padding(.horizontal, 17).padding(.vertical, 9)
        .background(Palette.panel)
    }

    private func apply() {
        guard sale != saved, let current = document?.sale else { return }
        guard current == saved else {
            sale = current
            saved = current
            return
        }
        saved = sale
        workspace.setSaleData(sale, in: documentID)
    }
}

struct GuideSubjects: View {
    @Binding var subjects: [UUID: SaleSubject]
    let records: NotarialRecords
    let openDetails: () -> Void
    let openPerson: (Participant?) -> Void
    var accessibilityPrefix = "sale"

    var body: some View {
        VStack(alignment: .leading, spacing: 11) {
            HStack {
                Button("Dati dell’atto", systemImage: "calendar", action: openDetails)
                Button("Aggiungi soggetto", systemImage: "person.badge.plus") { openPerson(nil) }
            }
            Text("Imposta il ruolo nella scheda della persona. Per una società puoi indicare l’ente e i poteri nella rappresentanza del comparente.")
                .font(.caption).foregroundStyle(Palette.muted)
            ForEach(records.participants) { person in
                let item = (subjects[person.id] ?? SaleSubject())
                let binding = Binding(get: { (subjects[person.id] ?? SaleSubject()) }, set: { value in
                    guard value != (subjects[person.id] ?? SaleSubject()) else { return }
                    if value == SaleSubject() { subjects.removeValue(forKey: person.id) }
                    else { subjects[person.id] = value }
                })
                VStack(alignment: .leading, spacing: 7) {
                    HStack {
                        Button { openPerson(person) } label: {
                            Label(person.name.filled ?? "Soggetto senza nome", systemImage: "person.crop.circle")
                        }
                        .buttonStyle(.plain)
                        .font(.system(size: 13, weight: .semibold))
                        Text(person.role.label).font(.caption).foregroundStyle(Palette.muted)
                        Spacer()
                    }
                    Picker("Presenza nell’atto", selection: binding.presence) {
                        ForEach(SalePresence.allCases) { Text($0.title).tag($0) }
                    }
                    .accessibilityIdentifier("\(accessibilityPrefix)-presence")
                    if item.presence == .represented {
                        let candidates = records.participants.filter { $0.id != person.id && (subjects[$0.id] ?? SaleSubject()).presence == .appearing }
                        Picker("Comparente che rappresenta", selection: binding.representative) {
                            Text("Seleziona").tag(UUID?.none)
                            ForEach(candidates) { Text($0.name).tag(Optional($0.id)) }
                            if let previous = item.representative, !candidates.contains(where: { $0.id == previous }) {
                                Text("Scheda da ricollegare").tag(Optional(previous))
                            }
                        }
                        TextField("Titolo ed estremi dei poteri", text: binding.authority, axis: .vertical)
                            .lineLimit(2...4).textFieldStyle(.roundedBorder)
                    }
                    if item.presence == .mentioned || item.presence == .appearing {
                        TextField(item.presence == .mentioned ? "Ragione della menzione" : "Integrazione della comparizione",
                                  text: binding.note, axis: .vertical)
                            .lineLimit(1...4).textFieldStyle(.roundedBorder)
                    }
                }
                .padding(11)
                .background(Palette.panel, in: RoundedRectangle(cornerRadius: 7))
            }
        }
    }
}

struct SaleFields: View {
    let inputs: [SaleInput]
    @Binding var answers: SaleAnswers
    let sale: SaleData
    let records: NotarialRecords
    var accessibilityPrefix = "sale"

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            ForEach(SaleInput.visible(inputs, in: answers)) { input in
                VStack(alignment: .leading, spacing: 4) {
                    Text(input.label + (input.required ? " *" : ""))
                        .font(.system(size: 12, weight: .medium))
                    control(input)
                        .accessibilityLabel(input.label)
                        .accessibilityIdentifier("\(accessibilityPrefix)-field-\(input.id)")
                    if let hint = input.hint { Text(hint).font(.caption).foregroundStyle(Palette.muted) }
                }
            }
        }
    }

    @ViewBuilder
    private func control(_ input: SaleInput) -> some View {
        let value = Binding(get: { answers[input.id, default: ""] }, set: { newValue in
            guard newValue != answers[input.id, default: ""] else { return }
            if newValue.isEmpty { answers.removeValue(forKey: input.id) }
            else { answers[input.id] = newValue }
        })
        switch input.kind {
        case .choice(let options):
            choices(input, value: value, options: options.map { ($0, $0) })
        case .property:
            choices(input, value: value, options: records.properties.map { ($0.id.uuidString, $0.name) })
        case .party, .seller, .buyer:
            choices(input, value: value, options: sale.people(for: input.kind, records: records).map { ($0.id.uuidString, sale.partyName($0)) })
        case .prose:
            TextField(input.label, text: value, axis: .vertical).lineLimit(2...6).textFieldStyle(.roundedBorder)
        case .date:
            TextField("gg/mm/aaaa", text: value).textFieldStyle(.roundedBorder)
        case .amount:
            TextField("0,00", text: value).textFieldStyle(.roundedBorder)
        case .fraction:
            TextField("1/1", text: value).textFieldStyle(.roundedBorder)
        case .text:
            TextField(input.label, text: value).textFieldStyle(.roundedBorder)
        }
    }

    private func choices(_ input: SaleInput, value: Binding<String>, options: [(String, String)]) -> some View {
        Picker(input.label, selection: value) {
            Text(input.required ? "Seleziona" : "Non impostato").tag("")
            ForEach(options, id: \.0) { option in Text(option.1).tag(option.0) }
            if !value.wrappedValue.isEmpty && !options.contains(where: { $0.0 == value.wrappedValue }) {
                Text("Valore da ricollegare").tag(value.wrappedValue)
            }
        }
        .labelsHidden()
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}
