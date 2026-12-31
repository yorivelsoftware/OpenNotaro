import SwiftUI

struct GuidedDeedView: View {
    @ObservedObject var workspace: Workspace
    @Environment(\.closeRecordWindow) private var close
    let documentID: UUID
    let openDetails: () -> Void
    let openPerson: (Participant?) -> Void
    let openProperty: (RealProperty?) -> Void

    @State private var draft: GuidedDeed
    @State private var saved: GuidedDeed
    @State private var selectedSection: String
    @State private var showText = false
    @State private var showChecks = false
    @State private var expanded: Set<UUID> = []

    static let navigate = Notification.Name("OpenNotaro.GuidedDeedView.navigate")

    init(workspace: Workspace, documentID: UUID, guide: GuidedDeed, section: String,
         openDetails: @escaping () -> Void, openPerson: @escaping (Participant?) -> Void,
         openProperty: @escaping (RealProperty?) -> Void) {
        self.workspace = workspace
        self.documentID = documentID
        self.openDetails = openDetails
        self.openPerson = openPerson
        self.openProperty = openProperty
        _draft = State(initialValue: guide)
        _saved = State(initialValue: guide)
        _selectedSection = State(initialValue: section)
    }

    private var document: ActDocument? { workspace.document(documentID) }

    var body: some View {
        Group {
            if let document, let section = draft.kind.sections.first(where: { $0.id == selectedSection }) {
                let records = document.records ?? NotarialRecords()
                let checks = Dictionary(uniqueKeysWithValues: draft.kind.sections.map { ($0.id, draft.issues(in: $0.id, records: records)) })
                VStack(spacing: 0) {
                    header(document)
                    Divider()
                    HStack(spacing: 0) {
                        navigation(checks)
                        Divider()
                        ScrollView {
                            VStack(alignment: .leading, spacing: 15) {
                                Text(section.title).font(.title2.weight(.semibold)).accessibilityAddTraits(.isHeader)
                                review(checks[section.id, default: []])
                                if showText {
                                    let generated = draft.render(section.id, records: records)
                                    Text(generated == SaleText.invisible ? "Nessuna clausola attiva." : generated ?? "")
                                        .font(.system(size: 13, design: .monospaced))
                                        .textSelection(.enabled)
                                        .frame(maxWidth: .infinity, alignment: .leading)
                                        .padding(15)
                                        .background(Palette.panel, in: RoundedRectangle(cornerRadius: 8))
                                } else {
                                    localEditNotice(document, section: section)
                                    form(section, records: records)
                                }
                            }
                            .frame(maxWidth: 750, alignment: .leading)
                            .padding(22)
                            .frame(maxWidth: .infinity, alignment: .leading)
                        }
                        .id(selectedSection)
                        .background(.white)
                    }
                    Divider()
                    footer
                }
            } else {
                ContentUnavailableView("Atto non disponibile", systemImage: "doc.badge.ellipsis")
            }
        }
        .frame(minWidth: 780, minHeight: 535)
        .foregroundStyle(Palette.ink)
        .task(id: draft) {
            guard draft != saved else { return }
            do { try await Task.sleep(for: .milliseconds(350)) } catch { return }
            apply()
        }
        .onDisappear { apply() }
        .onChange(of: document?.guide) { _, latest in
            guard let latest, latest != saved else { return }
            draft = latest
            saved = latest
        }
        .onReceive(NotificationCenter.default.publisher(for: Self.navigate)) { notice in
            guard notice.object as? UUID == documentID, let next = notice.userInfo?["section"] as? String,
                  draft.kind.sections.contains(where: { $0.id == next }) else { return }
            select(next)
            showText = false
        }
    }

    private func header(_ document: ActDocument) -> some View {
        HStack(spacing: 13) {
            Image(systemName: draft.kind.icon)
                .font(.title2.weight(.medium)).foregroundStyle(Palette.accent)
                .frame(width: 42, height: 42)
                .background(Palette.softAccent, in: RoundedRectangle(cornerRadius: 8))
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 3) {
                Text(draft.kind.title).font(.title2.weight(.semibold))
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
        .padding(.horizontal, 18)
        .padding(.vertical, 13)
        .background(Palette.panel)
    }

    private func navigation(_ checks: [String: [String]]) -> some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 4) {
                ForEach(draft.kind.sections) { section in
                    let count = checks[section.id, default: []].count
                    Button { select(section.id) } label: {
                        HStack(spacing: 8) {
                            Image(systemName: section.icon).frame(width: 16)
                            Text(section.title).font(.system(size: 12, weight: selectedSection == section.id ? .semibold : .regular))
                            Spacer(minLength: 4)
                            if count == 0 {
                                Image(systemName: "checkmark").foregroundStyle(Palette.accent).accessibilityLabel("Dati compilati")
                            } else {
                                Text("\(count)").monospacedDigit().foregroundStyle(Palette.amber)
                                    .accessibilityLabel("\(count) controlli aperti")
                            }
                        }
                        .padding(.horizontal, 8).padding(.vertical, 8)
                        .background(selectedSection == section.id ? Palette.softAccent : .clear, in: RoundedRectangle(cornerRadius: 6))
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    .accessibilityIdentifier("deed-step-\(section.id)")
                    .accessibilityAddTraits(selectedSection == section.id ? .isSelected : [])
                }
            }
            .padding(10)
        }
        .frame(width: 215)
        .background(Palette.rail)
    }

    @ViewBuilder
    private func review(_ checks: [String]) -> some View {
        if !checks.isEmpty {
            DisclosureGroup(isExpanded: $showChecks) {
                VStack(alignment: .leading, spacing: 4) {
                    ForEach(Array(checks.enumerated()), id: \.offset) { _, message in
                        Text(message).frame(maxWidth: .infinity, alignment: .leading)
                    }
                }
                .padding(.top, 7)
            } label: {
                Label("\(checks.count) da completare o verificare", systemImage: "exclamationmark.circle")
            }
            .font(.system(size: 12))
            .foregroundStyle(Palette.amber)
        }
    }

    @ViewBuilder
    private func localEditNotice(_ document: ActDocument, section: GuideSection) -> some View {
        if let field = document.fields.first(where: { $0.guideSection == section.id }) {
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
                .font(.caption)
            } else if links.isEmpty && workspace.selectedID == documentID {
                Button("Inserisci la sezione nel testo") { workspace.insertGuideSection(section.id, in: documentID) }
            }
        }
    }

    @ViewBuilder
    private func form(_ section: GuideSection, records: NotarialRecords) -> some View {
        if section.id == GuideSection.partiesID {
            GuideSubjects(subjects: $draft.subjects, records: records, openDetails: openDetails, openPerson: openPerson,
                          accessibilityPrefix: "deed")
        }
        if section.id == GuideSection.assetsID {
            Button("Aggiungi fabbricato o terreno", systemImage: "plus") { openProperty(nil) }
            ForEach(records.properties) { asset in
                Button { openProperty(asset) } label: {
                    HStack {
                        Label(asset.name, systemImage: asset.kind == .land ? "map" : "house")
                        Spacer()
                        Text(asset.identifier).font(.caption).foregroundStyle(Palette.muted)
                        Image(systemName: "pencil")
                    }
                    .padding(8)
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .background(Palette.panel, in: RoundedRectangle(cornerRadius: 6))
            }
        }
        if !section.form.inputs.isEmpty {
            inputs(section.form, answers: Binding(get: { draft.data(section.id) },
                                                   set: { draft.answers[section.id] = $0 }), records: records)
        }
        ForEach(section.tables.filter { $0.visible(in: draft.data(section.id)) }) { table in
            if table.id != GuideCatalog.propertyChecks.id || !records.properties.isEmpty || !draft.entries(table.id).isEmpty {
                VStack(alignment: .leading, spacing: 8) {
                    HStack {
                        Text(table.title).font(.headline)
                        Spacer()
                        Button("Aggiungi voce", systemImage: "plus") { add(table, records: records) }
                            .accessibilityIdentifier("deed-add-\(table.id)")
                    }
                    rows(table, records: records)
                }
            }
        }
        if !section.clauses.isEmpty {
            Menu("Aggiungi clausola", systemImage: "plus") {
                ForEach(section.clauses) { clause in
                    Button(clause.title) { add(clause, records: records) }
                }
            }
            .accessibilityIdentifier("deed-clauses")
            ForEach(section.clauses) { rows($0, records: records, clause: true) }
        }
    }

    private func add(_ table: GuideTable, records: NotarialRecords) {
        var row = SaleRow()
        if table.id == GuideCatalog.propertyChecks.id,
           let unchecked = records.properties.first(where: { asset in
               !draft.entries(table.id).contains { $0["asset"] == asset.id.uuidString }
           }) {
            row.answers["asset"] = unchecked.id.uuidString
            row.answers["verification"] = unchecked.kind == .building ? GuideCatalog.registeredBuilding : GuideCatalog.land
        }
        draft.rows[table.id, default: []].append(row)
        expanded.insert(row.id)
    }

    private func inputs(_ form: GuideForm, answers: Binding<SaleAnswers>, records: NotarialRecords) -> some View {
        SaleFields(inputs: form.inputs, answers: answers, sale: draft.participation, records: records, accessibilityPrefix: "deed")
    }

    private func rows(_ table: GuideTable, records: NotarialRecords, clause: Bool = false) -> some View {
        ForEach(Array(draft.rows[table.id, default: []].enumerated()), id: \.element.id) { index, row in
            DisclosureGroup(isExpanded: Binding(get: { expanded.contains(row.id) }, set: {
                if $0 { expanded.insert(row.id) } else { expanded.remove(row.id) }
            })) {
                VStack(alignment: .leading, spacing: 10) {
                    inputs(table.form, answers: Binding(get: {
                        draft.rows[table.id]?.first { $0.id == row.id }?.answers ?? [:]
                    }, set: { answers in
                        guard let position = draft.rows[table.id]?.firstIndex(where: { $0.id == row.id }) else { return }
                        draft.rows[table.id]?[position].answers = answers
                    }), records: records)
                    Button("Rimuovi", systemImage: "trash", role: .destructive) {
                        draft.rows[table.id]?.removeAll { $0.id == row.id }
                        expanded.remove(row.id)
                    }
                    .controlSize(.small)
                }
                .padding(.top, 8)
            } label: {
                Text(clause ? table.title : "\(table.singular) \(index + 1)")
                    .font(.system(size: 13, weight: .semibold))
            }
            .padding(11)
            .background(Palette.panel, in: RoundedRectangle(cornerRadius: 7))
        }
    }

    private var footer: some View {
        HStack {
            Text(draft == saved ? "Modifiche applicate al testo" : "Applicazione delle modifiche…")
                .font(.caption).foregroundStyle(Palette.muted)
            Spacer()
            Button("Torna all’atto") { apply(); close() }
                .buttonStyle(.borderedProminent).tint(Palette.accent)
        }
        .padding(.horizontal, 17)
        .padding(.vertical, 9)
        .background(Palette.panel)
    }

    private func select(_ id: String) {
        guard id != selectedSection else { return }
        apply()
        selectedSection = id
        showChecks = false
    }

    private func apply() {
        guard draft != saved, let current = document?.guide else { return }
        guard current == saved else {
            draft = current
            saved = current
            return
        }
        saved = draft
        workspace.setGuideData(draft, in: documentID)
    }
}
