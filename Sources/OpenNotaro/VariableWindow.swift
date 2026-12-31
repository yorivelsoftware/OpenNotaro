import SwiftUI

struct VariableWindow: View {
    struct RecordSource {
        let workspace: Workspace
        let documentID: UUID
        let binding: RecordBinding
        let save: (UUID?) -> Void
        let open: (UUID) -> Void
    }

    private enum Mode: String, CaseIterable {
        case source = "Dato collegato"
        case occurrence = "Testo in questo punto"
    }

    @Environment(\.closeRecordWindow) private var close
    let field: FieldDefinition
    let documentTitle: String
    let sourceLabel: String?
    let sourceChoices: [String]
    let formattedSource: String?
    let saveSource: ((String) -> Void)?
    let saveOccurrence: ((String?) -> Void)?
    let openDetails: (() -> Void)?
    let splitOpening: (() -> Bool)?
    let recordSource: RecordSource?

    @State private var mode: Mode
    @State private var source: String
    @State private var visible: String
    @State private var custom: Bool
    @State private var feedback: String?
    @State private var selectedRecord: UUID?

    private var hasSource: Bool { saveSource != nil || recordSource != nil }

    init(field: FieldDefinition, documentTitle: String, sourceLabel: String?, sourceValue: String,
         sourceChoices: [String] = [], formattedSource: String?, localText: String?,
         saveSource: ((String) -> Void)?, saveOccurrence: ((String?) -> Void)?,
         openDetails: (() -> Void)? = nil, splitOpening: (() -> Bool)? = nil, recordSource: RecordSource? = nil) {
        self.field = field
        self.documentTitle = documentTitle
        self.sourceLabel = sourceLabel
        self.sourceChoices = sourceChoices
        self.formattedSource = formattedSource
        self.saveSource = saveSource
        self.saveOccurrence = saveOccurrence
        self.openDetails = openDetails
        self.splitOpening = splitOpening
        self.recordSource = recordSource
        _selectedRecord = State(initialValue: recordSource?.binding.recordID)
        _mode = State(initialValue: localText != nil || (saveSource == nil && recordSource == nil) ? .occurrence : .source)
        _source = State(initialValue: sourceValue)
        _visible = State(initialValue: localText ?? formattedSource ?? "")
        _custom = State(initialValue: localText != nil)
    }

    var body: some View {
        VStack(spacing: 0) {
            HStack(spacing: 12) {
                Image(systemName: "textformat")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundStyle(Palette.accent)
                    .frame(width: 38, height: 38)
                    .background(Palette.softAccent, in: RoundedRectangle(cornerRadius: 7))
                    .accessibilityHidden(true)
                VStack(alignment: .leading, spacing: 4) {
                    Text(field.name).font(.system(size: 20, weight: .semibold))
                        .accessibilityAddTraits(.isHeader)
                    Text(documentTitle).font(.system(size: 11)).foregroundStyle(Palette.muted).lineLimit(1)
                }
                Spacer()
            }
            .padding(.horizontal, 19).padding(.vertical, 13)
            Divider()
            VStack(alignment: .leading, spacing: 10) {
                if hasSource && saveOccurrence != nil {
                    Picker("Ambito della modifica", selection: $mode) {
                        ForEach(Mode.allCases, id: \.self) { item in Text(item.rawValue).tag(item) }
                    }
                    .labelsHidden()
                    .pickerStyle(.segmented)
                }
                if mode == .source {
                    if let recordSource {
                        RecordSourceEditor(workspace: recordSource.workspace, source: recordSource, selection: $selectedRecord)
                    }
                    else { sourceEditor }
                } else if saveOccurrence != nil { occurrenceEditor }
                if let feedback {
                    Text(feedback).font(.system(size: 11)).foregroundStyle(Palette.amber)
                }
                Spacer(minLength: 0)
            }
            .padding(.horizontal, 19).padding(.vertical, 12)
            .background(.white)

            Divider()
            HStack(spacing: 8) {
                if let openDetails {
                    Button(action: openDetails) { Label("Dati dell’atto", systemImage: "sidebar.right") }
                }
                if let splitOpening {
                    Button("Separa in variabili") {
                        if splitOpening() { close() }
                        else { feedback = "Ripristina prima il testo collegato o controlla i dati dell’apertura." }
                    }
                }
                Spacer()
                Button("Annulla", role: .cancel, action: close).keyboardShortcut(.cancelAction)
                Button("Salva", action: commit)
                    .keyboardShortcut(.defaultAction)
                    .buttonStyle(.borderedProminent).tint(Palette.accent)
                    .disabled(mode == .occurrence && custom && visible.filled == nil)
            }
            .padding(.horizontal, 19).padding(.vertical, 12)
        }
        .background(Palette.panel)
        .foregroundStyle(Palette.ink)
    }

    private var sourceEditor: some View {
        VStack(alignment: .leading, spacing: 7) {
            if sourceChoices.isEmpty {
                NamedInput(title: sourceLabel ?? "Valore", value: $source,
                           axis: field.type == .longText ? .vertical : .horizontal)
            } else {
                Picker(sourceLabel ?? "Valore", selection: $source) {
                    Text("Da compilare").tag("")
                    ForEach(sourceChoices, id: \.self) { Text($0).tag($0) }
                }
            }
            if saveOccurrence != nil {
                Text("Aggiorna le occorrenze che seguono il dato collegato.")
                    .font(.system(size: 11)).foregroundStyle(Palette.muted)
            }
        }
    }

    private var occurrenceEditor: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Testo in questo punto").font(.system(size: 12, weight: .medium))
            TextEditor(text: Binding(
                get: { visible },
                set: { visible = $0; custom = true }
            ))
            .font(.system(size: 13))
            .scrollContentBackground(.hidden)
            .padding(5)
            .frame(minHeight: 65, maxHeight: .infinity)
            .background(Palette.panel, in: RoundedRectangle(cornerRadius: 6))
            .overlay(RoundedRectangle(cornerRadius: 6).strokeBorder(Palette.edge))
            .accessibilityLabel("Testo della variabile in questo punto")
            HStack {
                Text("La modifica vale solo in questo punto.")
                    .font(.system(size: 11)).foregroundStyle(Palette.muted)
                Spacer()
                if custom {
                    Button("Ripristina testo collegato") {
                        visible = formattedSource ?? ""
                        custom = false
                    }
                    .buttonStyle(.link)
                }
            }
        }
    }

    private func commit() {
        switch mode {
        case .source:
            if let recordSource { recordSource.save(selectedRecord) }
            else { saveSource?(source) }
        case .occurrence: saveOccurrence?(custom ? visible : nil)
        }
        close()
    }
}


private struct RecordSourceEditor: View {
    @ObservedObject var workspace: Workspace
    let source: VariableWindow.RecordSource
    @Binding var selection: UUID?

    var body: some View {
        let records = workspace.document(source.documentID)?.records
        let options = source.binding.attribute.options(in: records)
        let chosen = options.first { $0.id == selection }
        return VStack(alignment: .leading, spacing: 9) {
            Picker("Scheda collegata", selection: $selection) {
                Text("Da associare").tag(UUID?.none)
                if let current = source.binding.recordID, !options.contains(where: { $0.id == current }) {
                    Text("Scheda rimossa").tag(Optional(current))
                }
                ForEach(options) { option in Text(option.label).tag(Optional(option.id)) }
            }
            .accessibilityIdentifier("scheda-collegata")
            if let chosen {
                VStack(alignment: .leading, spacing: 3) {
                    Text("Valore nella scheda").font(.system(size: 11)).foregroundStyle(Palette.muted)
                    Text(chosen.value ?? "Campo da compilare")
                        .textSelection(.enabled).font(.system(size: 13, weight: .medium))
                }
                Button {
                    source.open(chosen.id)
                } label: { Label("Apri scheda", systemImage: "arrow.up.right.square") }
            } else {
                Text(options.isEmpty ? "Aggiungi una scheda all’atto per associarla al campo."
                     : "Scegli la scheda da usare per tutte le occorrenze di questo campo.")
                    .font(.system(size: 11)).foregroundStyle(Palette.muted)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

struct GeneratedFieldRows: View {
    let types: [FieldType]
    let insert: (FieldType) -> Void

    var body: some View {
        let components = types.filter { FieldType.openingComponents.contains($0) }
        ForEach(types.filter { !FieldType.openingComponents.contains($0) }) { type in
            Button(type.title) { insert(type) }
        }
        if !components.isEmpty {
            Menu("Elementi dell’apertura") {
                ForEach(components) { type in Button(type.title) { insert(type) } }
            }
        }
    }
}
