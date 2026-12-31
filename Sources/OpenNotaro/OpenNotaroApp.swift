import AppKit
import SwiftUI

enum AppCommand: String {
    case newDraft, openWord, find, print, about, guide
    static let notification = Notification.Name("OpenNotaro.AppCommand")

    func send() {
        NotificationCenter.default.post(name: Self.notification, object: self)
    }
}

final class OpenNotaroAppDelegate: NSObject, NSApplicationDelegate {
    func applicationDidFinishLaunching(_ notification: Notification) {
        let application = NSApplication.shared
        if application.activationPolicy() != .regular { application.setActivationPolicy(.regular) }
        let icon = Bundle.main.url(forResource: "OpenNotaro", withExtension: "icns")
            .flatMap { NSImage(contentsOf: $0) }
        application.applicationIconImage = icon ?? Brand.mark
    }
}

@main
struct OpenNotaroApp: App {
    @NSApplicationDelegateAdaptor(OpenNotaroAppDelegate.self) private var appDelegate
    @StateObject private var workspace = Workspace()

    var body: some Scene {
        Window("OpenNotaro", id: "workspace") {
            WorkspaceView(workspace: workspace, editor: workspace.editor)
                .frame(minWidth: 1000, minHeight: 640)
                .preferredColorScheme(.light)
        }
        .defaultSize(width: 1320, height: 900)
        .windowStyle(.hiddenTitleBar)
        .commands {
            CommandGroup(replacing: .appInfo) {
                Button("Informazioni su OpenNotaro") { AppCommand.about.send() }
            }
            CommandGroup(replacing: .newItem) {
                Button("Nuovo atto") { AppCommand.newDraft.send() }
                    .keyboardShortcut("n")
                Button("Apri documento Word…") { AppCommand.openWord.send() }
                    .keyboardShortcut("o")
            }
            CommandGroup(replacing: .saveItem) {
                Button("Salva") { workspace.savePendingChanges() }
                    .keyboardShortcut("s")
            }
            CommandGroup(replacing: .printItem) {
                Button("Stampa…") { AppCommand.print.send() }
                    .keyboardShortcut("p")
            }
            CommandMenu("Redazione") {
                Button("Compilazione guidata…") { AppCommand.guide.send() }
                    .disabled(workspace.selected?.hasGuide != true || workspace.selected?.isTemplate == true)
                Button("Trova e sostituisci…") { AppCommand.find.send() }
                    .keyboardShortcut("f")
                Divider()
                Button("Grassetto") { workspace.editor.toggleBold() }
                    .keyboardShortcut("b")
                Button("Corsivo") { workspace.editor.toggleItalic() }
                    .keyboardShortcut("i")
                Button("Sottolineato") { workspace.editor.toggleUnderline() }
                    .keyboardShortcut("u")
            }
        }
    }
}

enum Palette {
    static let ink = Color(red: 0.13, green: 0.19, blue: 0.28)
    static let muted = Color(red: 0.34, green: 0.40, blue: 0.49)
    static let accent = Color(red: 0.10, green: 0.33, blue: 0.39)
    static let softAccent = Color(red: 0.87, green: 0.94, blue: 0.94)
    static let rail = Color(red: 0.94, green: 0.95, blue: 0.96)
    static let panel = Color(red: 0.966, green: 0.975, blue: 0.976)
    static let edge = Color(red: 0.87, green: 0.89, blue: 0.92)
    static let amber = Color(red: 0.60, green: 0.32, blue: 0.07)
}

struct IconTool: View {
    let icon: String
    let label: String
    var active = false
    var action: () -> Void

    var body: some View {
        Button(action: action) {
            Image(systemName: icon)
                .font(.system(size: 13, weight: .medium))
                .foregroundStyle(active ? Palette.accent : Palette.ink)
                .frame(width: 30, height: 29)
                .background(active ? Palette.softAccent : .clear, in: RoundedRectangle(cornerRadius: 5))
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(label)
        .help(label)
    }
}

struct WorkspaceView: View {
    @ObservedObject var workspace: Workspace
    @ObservedObject var editor: EditorController

    enum Panel: String, CaseIterable {
        case fields = "Atto"
        case people = "Comparenti"
        case property = "Immobili"
        case clauses = "Clausole"
        case checks = "Controlli"
    }

    enum Sheet: Identifiable {
        case new(ActDocument.Kind, UUID?, URL?)
        case rename
        case article
        case footer(UUID, Int)
        case field(FieldDefinition?)
        case clause
        case templateFromDraft
        case find

        var id: String {
            switch self {
            case .new(let kind, _, _): kind.rawValue
            case .rename: "rename"
            case .article: "article"
            case .footer(let id, _): "footer-\(id)"
            case .field(let field): field?.id.uuidString ?? "field"
            case .clause: "clause"
            case .templateFromDraft: "templateFromDraft"
            case .find: "find"
            }
        }
    }

    @State private var activePanel: Panel = .fields
    @State private var sheet: Sheet?
    @State private var pendingGuide: UUID?
    @State private var pendingExport: ExportType?
    @State private var pendingRemoval: FieldDefinition?
    @State private var showExportConfirmation = false
    @State private var showGuide = true
    @State private var showLibrary = false
    @State private var showOutline = false
    @State private var pendingRecordRemoval: RecordRemoval?
    @State private var pendingDocumentDeletion: ActDocument?
    @State private var trashExpanded = false
    @State private var recordWindows = RecordWindows()

    private enum RecordRemoval: Identifiable {
        case person(Participant)
        case property(RealProperty)

        var id: UUID {
            switch self {
            case .person(let person): person.id
            case .property(let property): property.id
            }
        }

        var name: String {
            switch self {
            case .person(let person): person.name.filled ?? "Comparente"
            case .property(let property): property.name
            }
        }
    }

    private var workspaceContent: some View {
        VStack(spacing: 0) {
            titleBar
            divider
            WritingRibbon(workspace: workspace, editor: editor, showOutline: $showOutline,
                          showLibrary: $showLibrary, showGuide: $showGuide, perform: runRibbonCommand)
            divider
            HStack(spacing: 0) {
                if showLibrary {
                    library
                    Divider()
                }
                VStack(spacing: 0) {
                    HStack(spacing: 0) {
                        if showOutline {
                            outline
                            Divider()
                        }
                        if workspace.selected != nil {
                            editorCanvas
                        } else {
                            ContentUnavailableView {
                                Label("Nessun atto aperto", systemImage: "doc")
                            } actions: {
                                Button("Nuovo atto") { sheet = .new(.draft, nil, nil) }
                                    .buttonStyle(.borderedProminent)
                                    .tint(Palette.accent)
                            }
                        }
                    }
                    divider
                    if workspace.selected != nil { statusBar }
                }
                if showGuide {
                    Divider()
                    inspector
                }
            }
        }
        .background(.white)
        .foregroundStyle(Palette.ink)
    }

    private var editorCanvas: some View {
        EditorSurface(editor: editor)
            .accessibilityIdentifier("document-editor")
            .overlay(alignment: .topTrailing) {
                if let picker = editor.clausePicker {
                    ClausePickerView(picker: picker, choose: editor.confirmClause, dismiss: editor.dismissClausePicker) {
                        editor.dismissClausePicker()
                        sheet = .clause
                    }
                    .padding(12)
                }
            }
    }

    var body: some View {
        workspaceContent
        .sheet(item: $sheet, onDismiss: openPendingGuide, content: presentedSheet)
        .onReceive(editor.variableActivated, perform: openVariable)
        .onReceive(editor.footerActivated) { openFooter(pageIndex: $0) }
        .onChange(of: editor.selectedField) { _, id in
            guard let document = workspace.selected, !document.isTemplate,
                  let field = document.fields.first(where: { $0.id == id }), field.type.isGenerated,
                  sheet == nil, activePanel != .checks else { return }
            activePanel = panel(for: field)
        }
        .confirmationDialog("Rimuovi la scheda", isPresented: Binding(
            get: { pendingRecordRemoval != nil },
            set: { if !$0 { pendingRecordRemoval = nil } }
        ), presenting: pendingRecordRemoval) { item in
            Button("Rimuovi \(item.name)", role: .destructive) {
                editRecords { records in
                    switch item {
                    case .person(let person): records.participants.removeAll { $0.id == person.id }
                    case .property(let property): records.properties.removeAll { $0.id == property.id }
                    }
                }
            }
        } message: { _ in
            Text("Il testo collegato sarà aggiornato.")
        }
        .onReceive(NotificationCenter.default.publisher(for: AppCommand.notification)) { note in
            guard let command = note.object as? AppCommand else { return }
            switch command {
            case .newDraft: sheet = .new(.draft, nil, nil)
            case .openWord: importWord()
            case .find: sheet = .find
            case .print: export(.printDocument)
            case .about: showAbout()
            case .guide: openGuide()
            }
        }
        .alert("OpenNotaro", isPresented: Binding(
            get: { workspace.errorMessage != nil },
            set: { if !$0 { workspace.errorMessage = nil } }
        )) {
            Button("OK") { workspace.errorMessage = nil }
        } message: {
            Text(workspace.errorMessage ?? "")
        }
        .alert("Esportare come bozza?", isPresented: $showExportConfirmation) {
            Button("Annulla", role: .cancel) {}
            Button(pendingExport == .printDocument ? "Stampa bozza" : "Esporta bozza") {
                if let pendingExport { performExport(pendingExport, draft: true) }
            }
        } message: {
            Text("Alcuni campi richiedono attenzione. La copia riporterà la dicitura BOZZA.")
        }
        .confirmationDialog("Rimuovi il campo dal modello", isPresented: Binding(
            get: { pendingRemoval != nil },
            set: { if !$0 { pendingRemoval = nil } }
        ), presenting: pendingRemoval) { field in
            Button("Rimuovi \(field.name)", role: .destructive) { workspace.removeField(field) }
        } message: { _ in
            Text("Le occorrenze nel documento diventano testo libero.")
        }
    }

    private var titleBar: some View {
        HStack(spacing: 10) {
            Color.clear.frame(width: 69, height: 1)
            IconTool(icon: "sidebar.left", label: "Raccolta di atti e modelli", active: showLibrary) {
                showLibrary.toggle()
            }
            Image(nsImage: Brand.mark)
                .resizable()
                .scaledToFit()
                .frame(width: 23, height: 23)
                .accessibilityHidden(true)
            Text("OpenNotaro").font(.system(size: 14, weight: .semibold))
            IconTool(icon: "arrow.uturn.backward", label: "Annulla", action: editor.undo)
            IconTool(icon: "arrow.uturn.forward", label: "Ripristina", action: editor.redo)
            Rectangle().fill(Palette.edge).frame(width: 1, height: 16).padding(.horizontal, 4)
            Button {
                sheet = .rename
            } label: {
                HStack(spacing: 6) {
                    Text(workspace.selected?.title ?? "Redazione")
                        .font(.system(size: 13, weight: .medium))
                        .lineLimit(1)
                    Image(systemName: "pencil").font(.system(size: 10)).foregroundStyle(Palette.muted)
                }
            }
            .buttonStyle(.plain)
            .help("Rinomina documento")
            .accessibilityLabel("Rinomina documento")
            Spacer()
            Button {
                sheet = .new(.draft, nil, nil)
            } label: { Label("Nuovo atto", systemImage: "plus") }
                .buttonStyle(.borderless)
                .foregroundStyle(Palette.accent)
                .font(.system(size: 12, weight: .semibold))
            Label(saveLabel, systemImage: workspace.saveFailed ? "exclamationmark.circle" : "checkmark.circle")
                .font(.system(size: 11, weight: .medium))
                .foregroundStyle(workspace.saveFailed ? Palette.amber : Palette.muted)
            if let document = workspace.selected {
                if document.isTemplate {
                    Button {
                        sheet = .new(.draft, document.id, nil)
                    } label: {
                        Label("Usa modello", systemImage: "plus")
                    }
                    .buttonStyle(.borderedProminent)
                    .tint(Palette.accent)
                } else {
                    Menu {
                        Button("Esporta in Word (.docx)") { export(.docx) }
                        Button("Esporta in PDF…") { export(.pdf) }
                        Button("Stampa…") { export(.printDocument) }
                        Divider()
                        Button("Salva come modello…") { sheet = .templateFromDraft }
                    } label: {
                        Label("Esporta", systemImage: "square.and.arrow.up")
                    }
                    .menuStyle(.borderlessButton)
                    .fixedSize()
                    .padding(.horizontal, 7)
                    .padding(.vertical, 4)
                    .background(Palette.softAccent, in: RoundedRectangle(cornerRadius: 6))
                }
            }
            IconTool(icon: "sidebar.right", label: "Mostra o nascondi redazione guidata", active: showGuide) {
                showGuide.toggle()
            }
        }
        .padding(.trailing, 13)
        .frame(height: 52)
        .background(Palette.panel)
    }

    private var saveLabel: String {
        if workspace.saveFailed { return "Salvataggio non riuscito" }
        return workspace.hasPendingSave ? "Salvataggio…" : "Salvato su questo Mac"
    }

    private var library: some View {
        VStack(alignment: .leading, spacing: 13) {
            Button {
                sheet = .new(.draft, nil, nil)
            } label: {
                Label("Nuovo atto", systemImage: "plus")
                    .font(.system(size: 13, weight: .semibold))
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.vertical, 3)
            }
            .buttonStyle(.borderedProminent)
            .tint(Palette.accent)
            .padding(.horizontal, 15)
            .padding(.top, 17)
            Button(action: importWord) {
                Label("Apri documento Word…", systemImage: "folder")
                    .font(.system(size: 12, weight: .medium))
                    .foregroundStyle(Palette.ink)
            }
            .buttonStyle(.plain)
            .padding(.horizontal, 19)
            divider.padding(.horizontal, 15)
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    collection("Bozze", documents: workspace.drafts.filter { $0.facsimile != true })
                    collection("Esempi", documents: workspace.drafts.filter { $0.facsimile == true })
                    collection("Modelli", documents: workspace.templates) { sheet = .new(.template, nil, nil) }
                }
                .padding(.horizontal, 11)
                .padding(.vertical, 1)
            }
            .frame(maxHeight: .infinity)
            divider.padding(.horizontal, 15)
            trashCollection.padding(.horizontal, 11).padding(.bottom, 12)
        }
        .frame(width: 214)
        .background(Palette.rail)
    }

    @ViewBuilder
    private func collection(_ title: String, documents: [ActDocument], add: (() -> Void)? = nil) -> some View {
        VStack(alignment: .leading, spacing: 5) {
            HStack {
                Text(title)
                    .font(.system(size: 11, weight: .semibold))
                    .foregroundStyle(Palette.muted)
                Spacer()
                if let add { IconTool(icon: "plus", label: "Nuovo modello", action: add) }
            }
            .frame(height: 22)
            .padding(.horizontal, 8)
            ForEach(documents) { document in
                HStack(spacing: 0) {
                    Button {
                        workspace.select(document.id)
                        activePanel = .fields
                    } label: {
                        documentRow(document)
                    }
                    .buttonStyle(.plain)
                    documentMenu(document, trashed: false)
                }
                .background(workspace.selectedID == document.id ? Palette.softAccent : .clear,
                            in: RoundedRectangle(cornerRadius: 6))
                .contextMenu { documentActions(document, trashed: false) }
            }
        }
    }

    private var trashCollection: some View {
        DisclosureGroup(isExpanded: $trashExpanded) {
            if workspace.trashedDocuments.isEmpty {
                Text("Cestino vuoto")
                    .font(.system(size: 11)).foregroundStyle(Palette.muted)
                    .padding(8)
            } else {
                ScrollView {
                    VStack(spacing: 3) {
                        ForEach(workspace.trashedDocuments) { document in
                            HStack(spacing: 0) {
                                documentRow(document)
                                documentMenu(document, trashed: true)
                            }
                            .contextMenu { documentActions(document, trashed: true) }
                        }
                    }
                }
                .frame(height: CGFloat(min(3, workspace.trashedDocuments.count) * 48))
            }
        } label: {
            Label("Cestino", systemImage: "trash")
                .font(.system(size: 11, weight: .semibold)).foregroundStyle(Palette.muted)
        }
        .padding(.horizontal, 8)
        .confirmationDialog("Eliminare definitivamente?",
                            isPresented: Binding(get: { pendingDocumentDeletion != nil },
                                                 set: { if !$0 { pendingDocumentDeletion = nil } }),
                            presenting: pendingDocumentDeletion) { document in
            Button("Elimina definitivamente", role: .destructive) { workspace.deleteFromTrash(document.id) }
            Button("Annulla", role: .cancel) {}
        } message: { document in
            Text("«\(document.title)» sarà rimosso dal Cestino.")
        }
    }

    private func documentRow(_ document: ActDocument) -> some View {
        HStack(alignment: .top, spacing: 8) {
            Image(systemName: document.isTemplate ? "doc.on.doc" : "doc.text")
                .font(.system(size: 13)).foregroundStyle(Palette.accent)
                .padding(.top, 1)
            Text(document.title)
                .font(.system(size: 12, weight: workspace.selectedID == document.id ? .semibold : .medium))
                .lineLimit(2)
                .multilineTextAlignment(.leading)
        }
        .padding(.horizontal, 8)
        .padding(.vertical, 8)
        .frame(maxWidth: .infinity, alignment: .leading)
        .contentShape(Rectangle())
        .help(document.title)
    }

    private func documentMenu(_ document: ActDocument, trashed: Bool) -> some View {
        Menu {
            documentActions(document, trashed: trashed)
        } label: {
            Image(systemName: "ellipsis").foregroundStyle(Palette.muted)
                .frame(width: 22, height: 24)
        }
        .menuStyle(.borderlessButton)
        .menuIndicator(.hidden)
        .fixedSize()
        .accessibilityLabel("Azioni per \(document.title)")
    }

    @ViewBuilder
    private func documentActions(_ document: ActDocument, trashed: Bool) -> some View {
        if trashed {
            Button("Ripristina", systemImage: "arrow.uturn.backward") {
                workspace.restoreFromTrash(document.id)
                activePanel = .fields
            }
            Button("Elimina definitivamente…", systemImage: "trash.slash", role: .destructive) {
                pendingDocumentDeletion = document
            }
        } else {
            Button("Sposta nel Cestino", systemImage: "trash", role: .destructive) {
                workspace.moveToTrash(document.id)
                trashExpanded = true
                activePanel = .fields
            }
        }
    }

    private func runRibbonCommand(_ command: WritingRibbon.Command) {
        switch command {
        case .newAct: sheet = .new(.draft, nil, nil)
        case .openWord: importWord()
        case .save: workspace.savePendingChanges()
        case .find: sheet = .find
        case .article: sheet = .article
        case .footer: openFooter()
        case .checks:
            showGuide = true
            activePanel = .checks
        case .clauses:
            showGuide = true
            activePanel = .clauses
        case .pdf: export(.pdf)
        case .print: export(.printDocument)
        case .about: showAbout()
        }
    }

    private func openFooter(pageIndex: Int? = nil) {
        if let id = workspace.selectedID { sheet = .footer(id, pageIndex ?? editor.position.page - 1) }
    }

    private func showAbout() {
        recordWindows.open("informazioni", title: "Informazioni su OpenNotaro",
                           size: NSSize(width: 465, height: 305), resizable: false) {
            AboutOpenNotaro()
        }
    }

    private var outline: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 9) {
                Text("Articoli").font(.system(size: 12, weight: .semibold))
                Button("Collega numerazione", action: workspace.connectArticles)
                    .buttonStyle(.link)
                    .font(.system(size: 10))
                    .help("Rende automatici i numeri degli articoli già presenti")
                if let document = workspace.selected {
                    let articles = Articles.entries(in: document)
                    if articles.isEmpty {
                        let lines = document.body.attributed().string.components(separatedBy: "\n")
                            .filter { $0.lowercased().hasPrefix("articolo ") }
                        if lines.isEmpty {
                            Text("Inserisci un articolo per iniziare.")
                                .font(.system(size: 11)).foregroundStyle(Palette.muted)
                        }
                        ForEach(Array(lines.enumerated()), id: \.offset) { _, line in
                            Button(line) {
                                if let range = editor.matches(line).first { editor.go(to: range) }
                            }
                            .buttonStyle(.plain)
                            .font(.system(size: 11))
                        }
                    } else {
                        ForEach(articles) { article in
                            Button(article.label) {
                                editor.go(to: NSRange(location: article.location, length: 0))
                            }
                            .buttonStyle(.plain)
                            .font(.system(size: 11))
                            .contextMenu {
                                Button("Sposta prima") { workspace.moveArticle(article.id, by: -1) }
                                    .disabled(article.id == articles.first?.id)
                                Button("Sposta dopo") { workspace.moveArticle(article.id, by: 1) }
                                    .disabled(article.id == articles.last?.id)
                            }
                        }
                    }
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(11)
        }
        .frame(width: 154)
        .background(Palette.panel)
    }

    private var statusBar: some View {
        HStack(spacing: 9) {
            Text("Pagina \(editor.position.page) di \(editor.position.pageCount)")
            toolDivider.frame(height: 11)
            Text("\(editor.position.words) parole")
            Spacer(minLength: 2)
            Text(workspace.selected?.paper.title ?? "")
            toolDivider.frame(height: 11)
            Slider(value: Binding(get: { editor.zoom }, set: editor.setZoom), in: 0.5...1.6)
                .frame(width: 73)
                .tint(Palette.accent)
                .accessibilityLabel("Zoom")
            Button("\(Int((editor.zoom * 100).rounded()))%") { editor.setZoom(1) }
                .buttonStyle(.plain)
                .monospacedDigit()
                .frame(width: 35, alignment: .trailing)
                .help("Ripristina zoom al 100%")
        }
        .font(.system(size: 11, weight: .medium))
        .foregroundStyle(Palette.muted)
        .padding(.horizontal, 13)
        .frame(height: 31)
        .background(Palette.panel)
    }

    private var inspector: some View {
        VStack(alignment: .leading, spacing: 0) {
            if let document = workspace.selected {
                let records = document.records ?? NotarialRecords()
                let sections: [Panel] = document.isTemplate ? [.fields, .clauses, .checks] : [.fields, .people, .property]
                HStack(alignment: .firstTextBaseline, spacing: 6) {
                    Text(document.isTemplate ? "Modello" : "Schede dell’atto")
                        .font(.system(size: 19, weight: .semibold))
                    Spacer()
                    if !document.isTemplate {
                        let count = document.issues().count
                        Menu {
                            Button("Clausole dello studio") { activePanel = .clauses }
                            Button(count == 0 ? "Controlli" : "Controlli (\(count))") { activePanel = .checks }
                            if activePanel == .clauses || activePanel == .checks {
                                Divider()
                                Button("Torna alle schede") { activePanel = .fields }
                            }
                            if editor.selectedField != nil {
                                Button("Scollega il valore selezionato") { editor.unlinkSelection() }
                            }
                        } label: {
                            Label(count == 0 ? "Strumenti" : "Controlli \(count)", systemImage: count == 0 ? "ellipsis.circle" : "checklist")
                                .font(.system(size: 11))
                        }
                        .menuStyle(.borderlessButton)
                        .fixedSize()
                        .accessibilityLabel("Clausole e controlli")
                    }
                }
                .padding(.horizontal, 17)
                .padding(.top, 17)
                .padding(.bottom, 13)
                HStack(spacing: 4) {
                    ForEach(sections, id: \.self) { panel in
                        let text = document.isTemplate && panel == .fields ? "Campi" : panel.rawValue
                        let count = panel == .people ? records.participants.count : panel == .property ? records.properties.count : 0
                        Button { activePanel = panel } label: {
                            HStack(spacing: 4) {
                                Text(text)
                                if count > 0 { Text("\(count)").monospacedDigit().foregroundStyle(Palette.muted) }
                            }
                            .font(.system(size: 11, weight: .semibold))
                            .foregroundStyle(activePanel == panel ? Palette.accent : Palette.muted)
                            .frame(maxWidth: .infinity)
                            .frame(height: 32)
                            .background(activePanel == panel ? Color.white : .clear, in: RoundedRectangle(cornerRadius: 5))
                            .contentShape(Rectangle())
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(3)
                .background(Palette.softAccent.opacity(0.65), in: RoundedRectangle(cornerRadius: 7))
                .padding(.horizontal, 15)
                .padding(.bottom, 12)
                divider
                ScrollView {
                    switch activePanel {
                    case .fields:
                        if document.isTemplate { fieldsPanel(document) }
                        else {
                            actPanel(document, records: records)
                            if document.fields.contains(where: { !$0.type.isGenerated }) { fieldsPanel(document) }
                        }
                    case .people: peoplePanel(records)
                    case .property: propertyPanel(records)
                    case .clauses: clausesPanel
                    case .checks: checksPanel(document)
                    }
                }
            }
        }
        .frame(width: 350)
        .background(Palette.panel)
    }

    private func actPanel(_ document: ActDocument, records: NotarialRecords) -> some View {
        let details = records.details
        return VStack(alignment: .leading, spacing: 12) {
            if document.hasGuide {
                Button {
                    openGuide(in: document.id)
                } label: {
                    Label(document.sale != nil ? "Compila compravendita" : "Compilazione guidata", systemImage: "list.bullet.clipboard")
                        .frame(maxWidth: .infinity, alignment: .leading)
                }
                .buttonStyle(.borderedProminent).tint(Palette.accent)
                .accessibilityIdentifier("open-sale-guide")
            }
            recordCard(icon: "calendar", title: details.notary.filled ?? "Dati dell’atto",
                       detail: [ItalianDate.parse(details.date).map(ItalianDate.readable), details.seat.filled]
                        .compactMap { $0 }.joined(separator: " · ").filled ?? "Data, notaio, studio e repertorio",
                       issue: document.fields.contains { $0.type == .deedOpening } && !details.problems.isEmpty) {
                openDetails()
            }
            insertionMenu("Inserisci nell’atto", types: [.deedOpening, .deedReference] + FieldType.openingComponents)
        }
        .padding(15)
    }

    private func peoplePanel(_ records: NotarialRecords) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Button { openPerson(nil) } label: { Label("Aggiungi comparente", systemImage: "plus") }
                    .buttonStyle(.borderedProminent).tint(Palette.accent)
                Spacer(minLength: 4)
                RecordFieldMenu(document: workspace.selected, people: true, insert: workspace.insertRecordField)
            }
            if records.participants.isEmpty {
                Text("Aggiungi una persona per comporre la sua comparizione.")
                    .font(.system(size: 12)).foregroundStyle(Palette.muted)
            }
            ForEach(records.participants) { person in
                recordCard(icon: "person", title: person.name.filled ?? "Comparente",
                           detail: [person.roleText.filled ?? "Ruolo da indicare", person.representation?.kind.label]
                            .compactMap { $0 }.joined(separator: " · "), issue: !person.problems.isEmpty) {
                    openPerson(person)
                }
                .contextMenu {
                    Button("Modifica scheda") { openPerson(person) }
                    Menu("Inserisci campo") {
                        RecordFieldRows(person: true, insert: { workspace.insertRecordField($0, recordID: person.id) })
                    }
                    Button("Sposta prima") { reorder(person.id, by: -1, in: \.participants) }
                        .disabled(records.participants.first?.id == person.id)
                    Button("Sposta dopo") { reorder(person.id, by: 1, in: \.participants) }
                        .disabled(records.participants.last?.id == person.id)
                    Divider()
                    Button("Rimuovi…", role: .destructive) { pendingRecordRemoval = .person(person) }
                }
            }
            insertionMenu("Inserisci nell’atto", types: [.appearances, .sellerNames, .buyerNames])
        }
        .padding(15)
    }

    private func propertyPanel(_ records: NotarialRecords) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Button { openProperty(nil) } label: { Label("Aggiungi immobile", systemImage: "plus") }
                    .buttonStyle(.borderedProminent).tint(Palette.accent)
                Spacer(minLength: 4)
                RecordFieldMenu(document: workspace.selected, people: false, insert: workspace.insertRecordField)
            }
            if records.properties.isEmpty {
                Text("Aggiungi un fabbricato o un terreno con i suoi dati catastali.")
                    .font(.system(size: 12)).foregroundStyle(Palette.muted)
            }
            ForEach(records.properties) { property in
                recordCard(icon: property.kind == .building ? "building.2" : "map",
                           title: property.name, detail: property.identifier.filled ?? property.kind.name,
                           issue: !property.problems.isEmpty) { openProperty(property) }
                    .contextMenu {
                        Button("Modifica scheda") { openProperty(property) }
                        Menu("Inserisci campo") {
                            RecordFieldRows(person: false, propertyKind: property.kind,
                                            insert: { workspace.insertRecordField($0, recordID: property.id) })
                        }
                        Button("Sposta prima") { reorder(property.id, by: -1, in: \.properties) }
                            .disabled(records.properties.first?.id == property.id)
                        Button("Sposta dopo") { reorder(property.id, by: 1, in: \.properties) }
                            .disabled(records.properties.last?.id == property.id)
                        Divider()
                        Button("Rimuovi…", role: .destructive) { pendingRecordRemoval = .property(property) }
                    }
            }
            insertionMenu("Inserisci nell’atto", types: [.properties])
        }
        .padding(15)
    }

    private func insertionMenu(_ label: String, types: [FieldType]) -> some View {
        Menu {
            GeneratedFieldRows(types: types, insert: workspace.insertGenerated)
        } label: { Label(label, systemImage: "text.insert") }
            .menuStyle(.borderlessButton)
            .fixedSize()
            .font(.system(size: 11, weight: .semibold))
            .foregroundStyle(Palette.accent)
    }

    private func recordCard(icon: String, title: String, detail: String, issue: Bool, edit: @escaping () -> Void) -> some View {
        Button(action: edit) {
            HStack(spacing: 10) {
                Image(systemName: icon)
                    .font(.system(size: 14, weight: .medium))
                    .foregroundStyle(Palette.accent)
                    .frame(width: 31, height: 31)
                    .background(Palette.softAccent, in: RoundedRectangle(cornerRadius: 6))
                VStack(alignment: .leading, spacing: 3) {
                    Text(title).font(.system(size: 12, weight: .semibold)).lineLimit(1)
                    Text(detail).font(.system(size: 11)).foregroundStyle(Palette.muted).lineLimit(2)
                }
                Spacer(minLength: 1)
                if issue {
                    Image(systemName: "exclamationmark.circle").foregroundStyle(Palette.amber)
                        .accessibilityLabel("Scheda da verificare")
                }
                Image(systemName: "chevron.right").font(.system(size: 10, weight: .semibold)).foregroundStyle(Palette.muted)
            }
            .padding(10)
            .frame(maxWidth: .infinity)
            .background(.white, in: RoundedRectangle(cornerRadius: 7))
            .overlay(RoundedRectangle(cornerRadius: 7).strokeBorder(Palette.edge, lineWidth: 1))
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }

    private func panel(for field: FieldDefinition) -> Panel {
        if let binding = field.recordBinding { return binding.attribute.isPerson ? .people : .property }
        return switch field.type {
        case .appearances, .sellerNames, .buyerNames: .people
        case .properties: .property
        default: .fields
        }
    }

    private func editRecords(_ edit: (inout NotarialRecords) -> Void) {
        var records = workspace.selected?.records ?? NotarialRecords()
        edit(&records)
        workspace.updateRecords(records)
    }

    private func reorder<Record: Identifiable>(_ id: UUID, by offset: Int,
                                                in path: WritableKeyPath<NotarialRecords, [Record]>) where Record.ID == UUID {
        editRecords { records in
            guard let index = records[keyPath: path].firstIndex(where: { $0.id == id }) else { return }
            let destination = index + offset
            guard records[keyPath: path].indices.contains(destination) else { return }
            records[keyPath: path].swapAt(index, destination)
        }
    }

    private func fieldsPanel(_ document: ActDocument) -> some View {
        let visible = document.fields.filter { $0.type != .articleNumber && $0.type != .pageNumber && (document.isTemplate || !$0.type.isGenerated) }
        let sections = visible.reduce(into: [String]()) { list, field in
            if !list.contains(field.section) { list.append(field.section) }
        }
        let required = visible.filter(\.required)
        let filled = required.filter { $0.formatted(document.values[$0.id, default: ""]) != nil }.count

        return ScrollViewReader { proxy in
            VStack(alignment: .leading, spacing: 15) {
                if document.isTemplate {
                    HStack {
                        Button { sheet = .field(nil) } label: {
                            Label("Aggiungi campo", systemImage: "plus")
                        }
                        .buttonStyle(.borderedProminent)
                        .tint(Palette.accent)
                        RecordFieldMenu(document: document, insert: workspace.insertRecordField)
                    }
                } else if !required.isEmpty {
                    VStack(alignment: .leading, spacing: 6) {
                        Text("\(filled) di \(required.count) campi obbligatori compilati")
                            .font(.system(size: 11, weight: .medium)).foregroundStyle(Palette.muted)
                        ProgressView(value: Double(filled), total: Double(required.count))
                            .tint(Palette.accent)
                    }
                }
                if document.fields.isEmpty {
                    Text(document.isTemplate
                         ? "Seleziona un punto del testo e aggiungi un campo da compilare."
                         : "Questo documento è in redazione libera. Puoi salvarlo come modello per aggiungere dei campi.")
                        .font(.system(size: 12))
                        .foregroundStyle(Palette.muted)
                }
                ForEach(sections, id: \.self) { section in
                    VStack(alignment: .leading, spacing: 10) {
                        divider
                        Text(section)
                            .font(.system(size: 13, weight: .semibold))
                        ForEach(visible.filter { $0.section == section }) { field in
                            if document.isTemplate {
                                templateField(field).id(field.id)
                            } else {
                                draftField(field, document: document).id(field.id)
                            }
                        }
                    }
                }
                if let document = workspace.selected, !document.isTemplate, let field = editor.selectedField,
                   document.fields.contains(where: { $0.id == field }) {
                    Button("Scollega il valore selezionato") { editor.unlinkSelection() }
                        .font(.system(size: 11))
                        .buttonStyle(.link)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(16)
            .onChange(of: editor.selectedField) { _, id in
                if let id { proxy.scrollTo(id, anchor: nil) }
            }
        }
    }

    private func templateField(_ field: FieldDefinition) -> some View {
        HStack {
            VStack(alignment: .leading, spacing: 3) {
                Text(field.name).font(.system(size: 12, weight: .medium))
                Text(field.type.title + (field.required ? " · Obbligatorio" : ""))
                    .font(.system(size: 10)).foregroundStyle(Palette.muted)
            }
            Spacer()
            IconTool(icon: "plus.square", label: "Inserisci \(field.name) nell’atto") { editor.insertField(field) }
            Menu {
                Button("Vai al campo nel testo") { editor.selectField(field.id) }
                if !field.type.isGuidedSection {
                    Button("Modifica campo…") { sheet = .field(field) }
                    Button("Rimuovi campo…", role: .destructive) { pendingRemoval = field }
                }
            } label: {
                Image(systemName: "ellipsis")
            }
            .menuStyle(.borderlessButton)
            .fixedSize()
            .accessibilityLabel("Opzioni per \(field.name)")
        }
    }

    private func draftField(_ field: FieldDefinition, document: ActDocument) -> some View {
        let binding = Binding(get: { workspace.selected?.values[field.id, default: ""] ?? "" },
                              set: { workspace.setValue($0, field: field) })
        let raw = document.values[field.id, default: ""]
        let invalid = !raw.isEmpty && field.issue(for: raw) != nil
        return VStack(alignment: .leading, spacing: 3) {
            HStack(spacing: 2) {
                Text(field.name + (field.required ? " *" : ""))
                    .font(.system(size: 11, weight: .medium))
                    .foregroundStyle(Palette.ink)
                Spacer()
                IconTool(icon: "scope", label: "Vai a \(field.name) nel testo",
                         active: editor.selectedField == field.id) { editor.selectField(field.id) }
                    .frame(width: 25, height: 16)
            }
            switch field.type {
            case .choice, .boolean:
                Picker(field.name, selection: binding) {
                    Text("Seleziona…").tag("")
                    ForEach(field.type == .boolean ? ["Sì", "No"] : field.options, id: \.self) { value in
                        Text(value).tag(value)
                    }
                }
                .labelsHidden()
                .accessibilityLabel(field.name)
            case .longText:
                TextField(field.name, text: binding, prompt: Text(field.type.example), axis: .vertical)
                    .textFieldStyle(.roundedBorder)
                    .lineLimit(2...5)
                    .accessibilityLabel(field.name)
            default:
                TextField(field.name, text: binding, prompt: Text(field.type.example))
                    .textFieldStyle(.roundedBorder)
                    .accessibilityLabel(field.name)
            }
            if invalid {
                Text("Formato non valido").font(.system(size: 10)).foregroundStyle(Palette.amber)
            }
        }
    }

    private var clausesPanel: some View {
        VStack(alignment: .leading, spacing: 13) {
            Button { sheet = .clause } label: { Label("Nuova clausola", systemImage: "plus") }
                .buttonStyle(.bordered)
            if workspace.clauses.isEmpty {
                Text("Salva una clausola dello studio e inseriscila dove stai scrivendo.")
                    .font(.system(size: 12)).foregroundStyle(Palette.muted)
            }
            ForEach(workspace.clauses) { clause in
                divider
                Text(clause.title).font(.system(size: 13, weight: .semibold))
                Text(clause.body.attributed().string).font(.system(size: 11))
                    .foregroundStyle(Palette.muted).lineLimit(4)
                Button("Inserisci nell’atto") { workspace.insertClause(clause) }
                    .buttonStyle(.link)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(16)
    }

    private func checksPanel(_ document: ActDocument) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            if document.isTemplate {
                let linked = Set(document.body.spans.map(\.link.field))
                let missing = document.fields.filter { !linked.contains($0.id) }
                if missing.isEmpty {
                    Label("Tutti i campi sono collegati", systemImage: "checkmark.circle")
                        .foregroundStyle(Palette.accent)
                }
                ForEach(missing) { field in
                    Label("\(field.name) non compare nel testo", systemImage: "exclamationmark.circle")
                        .foregroundStyle(Palette.amber)
                }
                Button("Usa modello") { sheet = .new(.draft, document.id, nil) }
            } else if document.issues().isEmpty {
                Label("Nessun campo da correggere", systemImage: "checkmark.circle")
                    .foregroundStyle(Palette.accent)
            } else {
                ForEach(document.issues()) { issue in
                    Button {
                        editor.selectField(issue.field.id)
                        activePanel = panel(for: issue.field)
                        if issue.field.recordBinding != nil,
                           let span = document.body.spans.first(where: { $0.link.field == issue.field.id }) {
                            openVariable(VariableActivation(link: span.link, offset: 0))
                        }
                    } label: {
                        VStack(alignment: .leading, spacing: 3) {
                            Label(issue.field.name, systemImage: "exclamationmark.circle")
                                .font(.system(size: 12, weight: .semibold))
                                .foregroundStyle(Palette.amber)
                            Text(issue.message).font(.system(size: 11)).foregroundStyle(Palette.muted)
                        }
                    }
                    .buttonStyle(.plain)
                }
            }
        }
        .font(.system(size: 12))
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(16)
    }

    @ViewBuilder
    private func presentedSheet(_ item: Sheet) -> some View {
        switch item {
        case .new(let kind, let template, let file):
            if kind == .draft && file == nil {
                NewActGallery(templates: workspace.templates, selectedID: template) { name, templateID, paper in
                    workspace.newDocument(kind: .draft, named: name, from: templateID, paper: paper)
                    if workspace.selected?.hasGuide == true { pendingGuide = workspace.selectedID }
                    activePanel = .fields
                }
            } else {
                let options = file == nil ? workspace.templates : []
                NewDocumentSheet(kind: kind, templates: options, initialTemplate: template, sourceFile: file) { name, templateID in
                    workspace.newDocument(kind: kind, named: name, from: templateID, wordFile: file)
                    activePanel = .fields
                }
            }
        case .article:
            NameSheet(heading: "Titolo del nuovo articolo", initial: "", action: workspace.insertArticle)
        case .footer(let id, let pageIndex):
            if let document = workspace.document(id) {
                PageFooterSheet(footer: document.footer, paper: document.paper, pageIndex: pageIndex,
                                pageCount: editor.position.pageCount) {
                    workspace.setPageFooter($0, in: id)
                }
            }
        case .rename:
            NameSheet(heading: "Rinomina documento", initial: workspace.selected?.title ?? "", action: workspace.rename)
        case .templateFromDraft:
            NameSheet(heading: "Salva come modello", initial: workspace.selected?.title ?? "") {
                workspace.createTemplate(fromDraft: $0)
                activePanel = .fields
            }
        case .field(let field):
            FieldSheet(existing: field) { definition, insert in
                if field == nil { workspace.addField(definition, insert: insert) }
                else { workspace.editField(definition) }
            }
        case .clause:
            ClauseSheet(selection: editor.selectedText(), action: workspace.addClause)
        case .find:
            FindSheet(editor: editor)
        }
    }

    private func openVariable(_ activation: VariableActivation) {
        guard let document = workspace.selected,
              let field = document.fields.first(where: { $0.id == activation.link.field }) else { return }
        if field.type.isGuidedSection {
            if document.isTemplate { editor.selectField(field.id); return }
            if !activation.forceVariable && document.occurrenceText?[activation.link.occurrence] == nil {
                openGuide(in: document.id, saleSection: field.saleSection, section: field.guideSection)
                return
            }
        }
        if field.type == .articleNumber {
            if let heading = Articles.entries(in: document).first(where: { $0.id == field.id }) {
                editor.go(to: NSRange(location: heading.location, length: 0))
            }
            return
        }
        let local = document.occurrenceText?[activation.link.occurrence]
        if field.type == .pageNumber && document.isTemplate {
            openFooter()
            return
        }
        if !document.isTemplate, local == nil, !activation.forceVariable, let records = document.records {
            if field.type == .appearances,
               let person = record(at: activation.offset, in: records.participants, text: {
                   $0.text.filled ?? "⟦comparente da completare⟧"
               }) {
                openPerson(person)
                return
            }
            if field.type == .properties,
               let property = record(at: activation.offset, in: records.properties, text: \.text) {
                openProperty(property)
                return
            }
        }

        let sourceLabel: String?
        let sourceValue: String
        let choices: [String]
        let saveSource: ((String) -> Void)?
        if document.isTemplate {
            sourceLabel = "Nome del campo"
            sourceValue = field.name
            choices = []
            saveSource = { [weak workspace] raw in
                guard let name = raw.filled else { return }
                var changed = field
                changed.name = name
                workspace?.editField(changed, in: document.id)
            }
        } else if let path = field.type.sourceInput {
            sourceLabel = field.type.sourceLabel
            sourceValue = (document.records?.details ?? NotarialDetails())[keyPath: path]
            choices = []
            saveSource = { [weak workspace] raw in
                workspace?.editRecords(in: document.id) { $0.details[keyPath: path] = raw.trimmed }
            }
        } else if !field.type.isGenerated {
            sourceLabel = field.name
            sourceValue = document.values[field.id, default: ""]
            choices = field.type == .boolean ? ["Sì", "No"] : field.options
            saveSource = { [weak workspace] raw in workspace?.setValue(raw, field: field, in: document.id) }
        } else {
            sourceLabel = nil
            sourceValue = ""
            choices = []
            saveSource = nil
        }

        let saveOccurrence: ((String?) -> Void)? = document.isTemplate ? nil : { [weak workspace] value in
            workspace?.setOccurrenceText(value, link: activation.link, in: document.id)
        }
        let detailsAction: (() -> Void)? = !document.isTemplate && (field.type == .deedOpening ||
            field.type == .deedReference || FieldType.openingComponents.contains(field.type)) ? {
                openDetails(in: document.id)
            } : nil
        let split: (() -> Bool)? = field.type == .deedOpening ? { [weak workspace] in
            workspace?.splitOpening(activation.link, in: document.id) ?? false
        } : nil

        let recordSource = document.isTemplate ? nil : field.recordBinding.map { binding in
            VariableWindow.RecordSource(
                workspace: workspace,
                documentID: document.id,
                binding: binding,
                save: { [weak workspace] target in
                    workspace?.assignRecord(target, fieldID: field.id, in: document.id)
                },
                open: { target in openLinkedRecord(target, binding: binding, documentID: document.id) }
            )
        }

        recordWindows.open("variabile:\(document.id):\(activation.link.occurrence)", title: "Variabile — \(field.name)",
                           size: NSSize(width: 523, height: 345)) {
            VariableWindow(field: field, documentTitle: document.title, sourceLabel: sourceLabel,
                           sourceValue: sourceValue, sourceChoices: choices, formattedSource: field.type == .pageNumber
                               ? editor.pageNumber(for: activation.link) : document.output(for: field),
                           localText: local, saveSource: saveSource, saveOccurrence: saveOccurrence,
                           openDetails: detailsAction, splitOpening: split, recordSource: recordSource)
        }
    }

    private func openLinkedRecord(_ id: UUID, binding: RecordBinding, documentID: UUID) {
        guard let records = workspace.document(documentID)?.records else { return }
        if binding.attribute.isPerson {
            if let person = records.participants.first(where: { $0.id == id }) {
                openPerson(person, in: documentID)
            }
        } else if let property = records.properties.first(where: { $0.id == id }) {
            openProperty(property, in: documentID)
        }
    }

    private func record<Record>(at offset: Int, in records: [Record], text: (Record) -> String) -> Record? {
        var start = 0
        for record in records {
            let end = start + text(record).utf16.count
            if (start...end).contains(offset) { return record }
            start = end + 3
        }
        return nil
    }

    private func openPendingGuide() {
        guard let id = pendingGuide else { return }
        pendingGuide = nil
        openGuide(in: id)
    }

    private func openGuide(in documentID: UUID? = nil, saleSection: SaleSection? = nil, section: String? = nil) {
        guard let id = documentID ?? workspace.selectedID,
              let document = workspace.document(id), !document.isTemplate, document.hasGuide else { return }
        let guideTitle = document.guide?.kind.title ?? "Compravendita guidata"
        recordWindows.open("compilazione:\(id)", title: "\(guideTitle) — \(document.title)",
                           size: NSSize(width: 940, height: 684)) {
            if let guide = document.guide {
                GuidedDeedView(workspace: workspace, documentID: id, guide: guide, section: section ?? GuideSection.partiesID,
                               openDetails: { openDetails(in: id) }, openPerson: { openPerson($0, in: id) },
                               openProperty: { openProperty($0, in: id) })
            } else {
                SaleGuide(workspace: workspace, document: document, section: saleSection ?? .parties,
                          openDetails: { openDetails(in: id) }, openPerson: { openPerson($0, in: id) },
                          openProperty: { openProperty($0, in: id) })
            }
        }
        if let section {
            NotificationCenter.default.post(name: GuidedDeedView.navigate, object: id, userInfo: ["section": section])
        } else if let saleSection {
            NotificationCenter.default.post(name: SaleGuide.navigate, object: id, userInfo: ["section": saleSection])
        }
    }

    private func openDetails(in documentID: UUID? = nil) {
        guard let document = documentID.flatMap(workspace.document) ?? workspace.selected else { return }
        recordWindows.open("atto:\(document.id)", title: "Dati dell’atto — \(document.title)") {
            NotarialDetailsSheet(details: document.records?.details ?? NotarialDetails()) { [weak workspace] details in
                workspace?.editRecords(in: document.id) { $0.details = details }
            }
        }
    }

    private func openPerson(_ existing: Participant?, in documentID: UUID? = nil) {
        guard let document = documentID.flatMap(workspace.document) ?? workspace.selected else { return }
        let key = existing?.id.uuidString ?? "nuovo"
        let name = existing?.name.filled ?? "Nuovo comparente"
        recordWindows.open("comparente:\(document.id):\(key)", title: "\(name) — \(document.title)") {
            ParticipantSheet(person: existing ?? Participant(), isNew: existing == nil) { [weak workspace] person in
                workspace?.editRecords(in: document.id) { records in
                    if let index = records.participants.firstIndex(where: { $0.id == person.id }) {
                        records.participants[index] = person
                    } else if existing == nil { records.participants.append(person) }
                }
            }
        }
    }

    private func openProperty(_ existing: RealProperty?, in documentID: UUID? = nil) {
        guard let document = documentID.flatMap(workspace.document) ?? workspace.selected else { return }
        let key = existing?.id.uuidString ?? "nuovo"
        recordWindows.open("immobile:\(document.id):\(key)", title: "\(existing?.name ?? "Nuovo immobile") — \(document.title)") {
            RealPropertySheet(property: existing ?? RealProperty(), isNew: existing == nil) { [weak workspace] property in
                workspace?.editRecords(in: document.id) { records in
                    if let index = records.properties.firstIndex(where: { $0.id == property.id }) {
                        records.properties[index] = property
                    } else if existing == nil { records.properties.append(property) }
                }
            }
        }
    }

    private func importWord() {
        if let file = workspace.chooseWordFile() { sheet = .new(.draft, nil, file) }
    }

    private func export(_ type: ExportType) {
        guard let document = workspace.selected, !document.isTemplate else { return }
        if document.issues().isEmpty {
            performExport(type, draft: false)
        } else {
            pendingExport = type
            showExportConfirmation = true
        }
    }

    private func performExport(_ type: ExportType, draft: Bool) {
        workspace.showExport(type, draft: draft)
    }

    private var divider: some View { Rectangle().fill(Palette.edge).frame(height: 1) }
    private var toolDivider: some View { Rectangle().fill(Palette.edge).frame(width: 1, height: 19).padding(.horizontal, 3) }
}
