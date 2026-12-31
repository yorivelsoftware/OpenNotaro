import AppKit
import SwiftUI

struct EditorSheet<Content: View>: View {
    @Environment(\.dismiss) private var dismiss
    var title: String
    var confirm = "Salva"
    var enabled = true
    let action: () -> Void
    @ViewBuilder let content: Content

    var body: some View {
        VStack(alignment: .leading, spacing: 15) {
            Text(title).font(.system(size: 19, weight: .semibold))
            content
            HStack {
                Spacer()
                Button("Annulla", role: .cancel) { dismiss() }
                    .keyboardShortcut(.cancelAction)
                Button(confirm) {
                    action()
                    dismiss()
                }
                .keyboardShortcut(.defaultAction)
                .buttonStyle(.borderedProminent)
                .tint(Palette.accent)
                .disabled(!enabled)
            }
        }
        .padding(22)
        .frame(width: 415)
        .foregroundStyle(Palette.ink)
    }
}

struct NewDocumentSheet: View {
    let kind: ActDocument.Kind
    let templates: [ActDocument]
    let sourceFile: URL?
    let action: (String, UUID?) -> Void

    @State private var name: String
    @State private var template: UUID?
    @FocusState private var focusName: Bool

    init(kind: ActDocument.Kind, templates: [ActDocument], initialTemplate: UUID?, sourceFile: URL?,
         action: @escaping (String, UUID?) -> Void) {
        self.kind = kind
        self.templates = templates
        self.sourceFile = sourceFile
        self.action = action
        _template = State(initialValue: initialTemplate)
        _name = State(initialValue: sourceFile?.deletingPathExtension().lastPathComponent
                      ?? "")
    }

    var body: some View {
        let cleaned = name.trimmingCharacters(in: .whitespacesAndNewlines)
        EditorSheet(title: title, confirm: sourceFile == nil ? "Crea" : "Importa",
                    enabled: !cleaned.isEmpty, action: { action(cleaned, template) }) {
            TextField("Titolo", text: $name, prompt: Text(kind == .draft ? "Titolo dell’atto" : "Nome del modello"))
                .textFieldStyle(.roundedBorder)
                .focused($focusName)
                .onAppear { focusName = true }
            if sourceFile == nil, !templates.isEmpty {
                Picker("Parti da", selection: $template) {
                    Text("Foglio vuoto").tag(UUID?.none)
                    ForEach(templates) { item in
                        Text(item.title).tag(Optional(item.id))
                    }
                }
            }
        }
    }

    private var title: String {
        if sourceFile != nil { return "Importa documento Word" }
        return kind == .draft ? "Nuovo atto" : "Nuovo modello"
    }
}

struct NameSheet: View {
    let heading: String
    let action: (String) -> Void
    @State private var name: String
    @FocusState private var focusName: Bool

    init(heading: String, initial: String, action: @escaping (String) -> Void) {
        self.heading = heading
        self.action = action
        _name = State(initialValue: initial)
    }

    var body: some View {
        let cleaned = name.trimmingCharacters(in: .whitespacesAndNewlines)
        EditorSheet(title: heading, enabled: !cleaned.isEmpty, action: { action(cleaned) }) {
            TextField("Nome", text: $name)
                .textFieldStyle(.roundedBorder)
                .focused($focusName)
                .onAppear { focusName = true }
        }
    }
}

struct FieldSheet: View {
    let existing: FieldDefinition?
    let action: (FieldDefinition, Bool) -> Void

    @State private var name: String
    @State private var section: String
    @State private var type: FieldType
    @State private var required: Bool
    @State private var rawOptions: String
    @State private var insert = true
    @FocusState private var focusName: Bool

    init(existing: FieldDefinition?, action: @escaping (FieldDefinition, Bool) -> Void) {
        self.existing = existing
        self.action = action
        _name = State(initialValue: existing?.name ?? "")
        _section = State(initialValue: existing?.section ?? "Dati dell’atto")
        _type = State(initialValue: existing?.type ?? .text)
        _required = State(initialValue: existing?.required ?? true)
        _rawOptions = State(initialValue: existing?.options.joined(separator: ", ") ?? "")
    }

    var body: some View {
        let name = name.trimmingCharacters(in: .whitespacesAndNewlines)
        let section = section.trimmingCharacters(in: .whitespacesAndNewlines)
        let options = rawOptions.split(separator: ",").reduce(into: [String]()) { result, raw in
            let value = raw.trimmingCharacters(in: .whitespacesAndNewlines)
            if !value.isEmpty && !result.contains(value) { result.append(value) }
        }
        let valid = !name.isEmpty && !section.isEmpty && (type != .choice || options.count >= 2)

        EditorSheet(title: existing == nil ? "Aggiungi campo" : "Modifica campo", enabled: valid, action: {
            let item = FieldDefinition(id: existing?.id ?? UUID(), name: name, section: section, type: type,
                                       required: required, options: type == .choice ? options : [], recordBinding: existing?.recordBinding)
            action(item, existing == nil && insert)
        }) {
            TextField("Nome del campo", text: $name)
                .textFieldStyle(.roundedBorder)
                .focused($focusName)
                .onAppear { focusName = true }
            TextField("Sezione", text: $section).textFieldStyle(.roundedBorder)
            Picker("Tipo di campo", selection: $type) {
                ForEach(FieldType.allCases.filter { $0 != .articleNumber && $0 != .pageNumber && !$0.isGuidedSection && ($0 != .recordValue || existing?.recordBinding != nil) }) {
                    type in Text(type.title).tag(type)
                }
            }
            .disabled(existing?.recordBinding != nil)
            if type == .choice {
                TextField("Opzioni separate da virgola", text: $rawOptions).textFieldStyle(.roundedBorder)
            }
            Toggle("Campo obbligatorio", isOn: $required)
            if existing == nil { Toggle("Inserisci nel punto selezionato", isOn: $insert) }
        }
    }
}

struct ClauseSheet: View {
    let selection: NSAttributedString?
    let action: (String, NSAttributedString) -> Void

    @State private var name = ""
    @State private var text: String

    init(selection: NSAttributedString?, action: @escaping (String, NSAttributedString) -> Void) {
        self.selection = selection
        self.action = action
        _text = State(initialValue: selection?.string ?? "")
    }

    var body: some View {
        let title = name.trimmingCharacters(in: .whitespacesAndNewlines)
        EditorSheet(title: "Nuova clausola",
                    enabled: !title.isEmpty && !text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty,
                    action: {
            let body = (selection?.string == text ? selection : nil)
                ?? NSAttributedString(string: text, attributes: Sample.attributes(.standard))
            action(title, body)
        }) {
            TextField("Nome della clausola", text: $name).textFieldStyle(.roundedBorder)
            TextEditor(text: $text)
                .font(.system(size: 13))
                .frame(height: 114)
                .border(Palette.edge)
                .accessibilityLabel("Testo della clausola")
        }
    }
}

struct FindSheet: View {
    @Environment(\.dismiss) private var dismiss
    let editor: EditorController
    @State private var search = ""
    @State private var replacement = ""
    @FocusState private var focusSearch: Bool

    var body: some View {
        let matches = editor.matches(search)
        EditorSheet(title: "Trova e sostituisci", confirm: "Vai al risultato", enabled: !matches.isEmpty,
                    action: { if let first = matches.first { editor.go(to: first) } }) {
            TextField("Trova", text: $search)
                .textFieldStyle(.roundedBorder)
                .focused($focusSearch)
                .onAppear { focusSearch = true }
            TextField("Sostituisci con", text: $replacement).textFieldStyle(.roundedBorder)
            HStack {
                Text(search.isEmpty ? "" : "\(matches.count) risultati")
                    .font(.system(size: 11)).foregroundStyle(Palette.muted)
                Spacer()
                Button("Sostituisci nel testo libero") {
                    editor.replaceAll(search, with: replacement)
                    dismiss()
                }
                .disabled(matches.isEmpty)
            }
        }
    }
}
