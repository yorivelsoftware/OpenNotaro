import AppKit
import SwiftUI

struct WritingRibbon: View {
    private enum Tab: String, CaseIterable {
        case home = "Home"
        case insert = "Inserisci"
        case layout = "Layout"
        case review = "Revisione"
        case view = "Visualizza"
    }

    enum Command {
        case newAct, openWord, save, find, checks, clauses, pdf, print, about, article, footer
    }

    @ObservedObject var workspace: Workspace
    @ObservedObject var editor: EditorController
    @Binding var showOutline: Bool
    @Binding var showLibrary: Bool
    @Binding var showGuide: Bool
    let perform: (Command) -> Void

    @State private var tab = Tab.home
    @State private var expanded = true

    private var protocolPaper: Bool { workspace.selected?.paper == .protocolSheet }

    var body: some View {
        VStack(spacing: 0) {
            tabs
            if expanded {
                Divider()
                ScrollView(.horizontal) {
                    HStack(alignment: .center, spacing: 0) {
                        commands
                        Spacer(minLength: 10)
                    }
                    .padding(.horizontal, 12)
                    .frame(height: 75)
                }
                .scrollIndicators(.never)
                .background(.white)
            }
        }
        .background(Palette.panel)
    }

    private var tabs: some View {
        HStack(spacing: 5) {
            Menu {
                Button("Nuovo atto…", systemImage: "doc.badge.plus") { perform(.newAct) }
                Button("Apri documento Word…", systemImage: "folder") { perform(.openWord) }
                Button("Salva", systemImage: "square.and.arrow.down") { perform(.save) }
                Divider()
                Button("Esporta in PDF…", systemImage: "arrow.up.document") { perform(.pdf) }
                Button("Stampa…", systemImage: "printer") { perform(.print) }
                Divider()
                Button("Informazioni su OpenNotaro", systemImage: "info.circle") { perform(.about) }
            } label: {
                Label("File", systemImage: "doc")
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundStyle(Palette.accent)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
            }
            .fixedSize()
            .menuStyle(.borderlessButton)
            .background(Palette.softAccent, in: RoundedRectangle(cornerRadius: 6))
            ForEach(Tab.allCases, id: \.self) { item in
                Button {
                    tab = item
                    expanded = true
                } label: {
                    Text(item.rawValue)
                        .font(.system(size: 12, weight: tab == item ? .semibold : .medium))
                        .foregroundStyle(tab == item ? Palette.accent : Palette.muted)
                        .padding(.horizontal, 12)
                        .frame(height: 30)
                        .background(tab == item ? Color.white : .clear, in: RoundedRectangle(cornerRadius: 5))
                        .overlay(alignment: .bottom) {
                            if tab == item {
                                Capsule().fill(Palette.accent).frame(height: 2).padding(.horizontal, 10)
                            }
                        }
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityAddTraits(tab == item ? .isSelected : [])
            }
            Spacer()
            IconTool(icon: expanded ? "chevron.up" : "chevron.down",
                     label: expanded ? "Comprimi la barra dei comandi" : "Espandi la barra dei comandi") { expanded.toggle() }
        }
        .padding(.horizontal, 13)
        .padding(.vertical, 4)
    }

    @ViewBuilder
    private var commands: some View {
        switch tab {
        case .home: home
        case .insert: insert
        case .layout: layout
        case .review: review
        case .view: view
        }
    }

    private var home: some View {
        Group {
            RibbonGroup("Appunti") {
                HStack(spacing: 2) {
                    RibbonButton("Incolla", icon: "clipboard", action: editor.paste)
                    VStack(spacing: 0) {
                        IconTool(icon: "scissors", label: "Taglia", action: editor.cut)
                        IconTool(icon: "document.on.document", label: "Copia", action: editor.copy)
                    }
                    Menu {
                        Button("Incolla come testo semplice") { editor.pastePlain() }
                    } label: { Image(systemName: "chevron.down").font(.system(size: 10)) }
                    .menuIndicator(.hidden)
                    .menuStyle(.borderlessButton)
                    .fixedSize()
                    .accessibilityLabel("Opzioni Incolla")
                }
            }
            RibbonGroup("Carattere") { characters }
            RibbonGroup("Paragrafo") { paragraphs }
            RibbonGroup("Stili") {
                HStack(spacing: 4) {
                    styleTile("Normale", size: 13, weight: .regular, level: 0)
                    styleTile("Titolo", size: 17, weight: .semibold, level: 1)
                    styleTile("Articolo", size: 14, weight: .bold, level: 2)
                }
            }
            RibbonGroup("Modifica") {
                HStack(spacing: 2) {
                    RibbonButton("Trova", icon: "magnifyingglass") { perform(.find) }
                    RibbonButton("Seleziona", icon: "selection.pin.in.out", action: editor.selectAll)
                }
            }
        }
    }

    private var characters: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack(spacing: 5) {
                FontFamilyPicker(current: editor.format.font, choose: editor.setFamily)
                Menu {
                    ForEach([8, 9, 10, 11, 12, 14, 16, 18, 20, 21, 24, 28, 36, 48, 72], id: \.self) { size in
                        Button("\(size)") { editor.setSize(Double(size)) }.disabled(protocolPaper && size > 21)
                    }
                } label: { Text("\(editor.format.size)").monospacedDigit() }
                .ribbonPicker()
                .accessibilityLabel("Dimensione carattere")
                icon("textformat.size.larger", "Aumenta dimensione") { editor.setSize(Double(editor.format.size + 1)) }
                icon("textformat.size.smaller", "Riduci dimensione") { editor.setSize(Double(editor.format.size - 1)) }
                icon("eraser", "Azzera formattazione carattere", action: editor.clearCharacterStyle)
            }
            HStack(spacing: 2) {
                icon("bold", "Grassetto", active: editor.format.bold, action: editor.toggleBold)
                icon("italic", "Corsivo", active: editor.format.italic, action: editor.toggleItalic)
                icon("underline", "Sottolineato", active: editor.format.underline, action: editor.toggleUnderline)
                icon("strikethrough", "Barrato", active: editor.format.strike, action: editor.toggleStrike)
                scriptControl("Pedice", level: -1)
                scriptControl("Apice", level: 1)
                colorMenu(title: "Colore del testo", icon: "character.textbox",
                          options: [("Nero", .black), ("Blu notte", inkBlue), ("Rosso", inkRed), ("Verde", inkGreen)],
                          choose: editor.setInk)
                Menu {
                    Button("Nessuna evidenziazione") { editor.setHighlight(nil) }
                    Divider()
                    ForEach([("Giallo", NSColor(calibratedRed: 1, green: 0.94, blue: 0.57, alpha: 1)),
                             ("Verde", NSColor(calibratedRed: 0.73, green: 0.91, blue: 0.74, alpha: 1)),
                             ("Azzurro", NSColor(calibratedRed: 0.72, green: 0.86, blue: 0.99, alpha: 1))], id: \.0) { item in
                        Button(item.0) { editor.setHighlight(item.1) }
                    }
                } label: {
                    Image(systemName: "highlighter").foregroundStyle(Palette.ink)
                }
                .menuStyle(.borderlessButton).fixedSize()
                .accessibilityLabel("Evidenziazione testo")
                .help("Evidenziazione testo")
            }
        }
    }

    private var paragraphs: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack(spacing: 2) {
                icon("list.bullet", "Elenchi…", action: editor.openListPanel)
                icon("decrease.indent", "Diminuisci rientro") { editor.changeIndent(-18) }
                icon("increase.indent", "Aumenta rientro") { editor.changeIndent(18) }
                icon("paragraphsign", "Mostra segni di formattazione", active: editor.showsFormatting, action: editor.toggleFormattingMarks)
            }
            HStack(spacing: 2) {
                icon("text.alignleft", "Allinea a sinistra", active: editor.format.alignment == .left) { editor.setAlignment(.left) }
                icon("text.aligncenter", "Centra", active: editor.format.alignment == .center) { editor.setAlignment(.center) }
                icon("text.alignright", "Allinea a destra", active: editor.format.alignment == .right) { editor.setAlignment(.right) }
                icon("text.justify", "Giustifica", active: editor.format.alignment == .justified) { editor.setAlignment(.justified) }
            }
        }
    }

    private var insert: some View {
        Group {
            RibbonGroup("Pagina") {
                HStack(spacing: 5) {
                    RibbonButton("Interruzione", icon: "doc.badge.plus", action: editor.insertPageBreak)
                    RibbonButton("Piè di pagina", icon: "rectangle.bottomthird.inset.filled") { perform(.footer) }
                    RibbonButton("Numero nel testo", icon: "number", action: workspace.insertPageNumber)
                }
            }
            RibbonGroup("Contenuto") {
                HStack(spacing: 5) {
                    RibbonButton("Tabella", icon: "tablecells", action: editor.openTablePanel)
                        .disabled(protocolPaper)
                        .help(protocolPaper ? "Tabelle disponibili su A4 bianco" : "Inserisci tabella")
                    RibbonButton("Collegamento", icon: "link", action: editor.openLinkPanel)
                    Menu {
                        ForEach(["€", "§", "°", "«", "»", "·", "–", "×", "²", "½", "¼"], id: \.self) { symbol in
                            Button(symbol) { editor.insertText(symbol) }
                        }
                    } label: { Label("Simbolo", systemImage: "character") }
                    .menuStyle(.borderlessButton).fixedSize()
                }
            }
            RibbonGroup("Articoli") {
                HStack(spacing: 5) {
                    RibbonButton("Articolo", icon: "list.number") { perform(.article) }
                    Menu {
                        if let document = workspace.selected {
                            let entries = Articles.entries(in: document)
                            ForEach(entries) { article in
                                Button(article.label) { workspace.insertArticleReference(article.id) }
                            }
                            if !entries.isEmpty { Divider() }
                        }
                        Button("Collega articoli esistenti", action: workspace.connectArticles)
                    } label: { Label("Richiamo", systemImage: "link") }
                    .menuStyle(.borderlessButton).fixedSize()
                }
            }
            RibbonGroup("Redazione notarile") {
                HStack(spacing: 6) {
                    Menu {
                        GeneratedFieldRows(types: FieldType.allCases.filter { $0.isGenerated && $0 != .recordValue && $0 != .articleNumber && $0 != .pageNumber && !$0.isGuidedSection }, insert: workspace.insertGenerated)
                    } label: { Label("Campo dell’atto", systemImage: "text.badge.plus") }
                    .menuStyle(.borderlessButton).fixedSize()
                    .disabled(workspace.selected?.isTemplate == true)
                    RecordFieldMenu(document: workspace.selected, insert: workspace.insertRecordField)
                    RibbonButton("Clausole", icon: "text.append") { perform(.clauses) }
                }
            }
        }
    }

    private var layout: some View {
        Group {
            RibbonGroup("Imposta pagina") {
                HStack(spacing: 7) {
                    ForEach(Paper.allCases) { paper in
                        RibbonButton(paper.title, icon: paper == .protocolSheet ? "doc.plaintext" : "doc",
                                     active: workspace.selected?.paper == paper) { workspace.setPaper(paper) }
                    }
                    RibbonButton("Interruzione", icon: "doc.badge.plus", action: editor.insertPageBreak)
                }
            }
            RibbonGroup("Paragrafo") {
                RibbonButton("Interlinea", icon: "line.3.horizontal.decrease", action: editor.openSpacingPanel)
                    .disabled(protocolPaper)
                    .help(protocolPaper ? "Il protocollo segue la distanza tra le righe" : "Regola interlinea e spaziatura")
            }
        }
    }

    private var review: some View {
        Group {
            RibbonGroup("Controllo atto") {
                HStack(spacing: 6) {
                    RibbonButton("Controlli", icon: "checklist") { perform(.checks) }
                    RibbonButton("Trova e sostituisci", icon: "magnifyingglass") { perform(.find) }
                }
            }
            RibbonGroup("Consegna") {
                HStack(spacing: 5) {
                    RibbonButton("Esporta PDF", icon: "arrow.up.document") { perform(.pdf) }
                    RibbonButton("Stampa", icon: "printer") { perform(.print) }
                }
            }
        }
    }

    private var view: some View {
        Group {
            RibbonGroup("Pannelli") {
                HStack(spacing: 6) {
                    RibbonButton("Raccolta", icon: "sidebar.left", active: showLibrary) { showLibrary.toggle() }
                    RibbonButton("Indice", icon: "list.bullet.rectangle", active: showOutline) { showOutline.toggle() }
                    RibbonButton("Schede dell’atto", icon: "sidebar.right", active: showGuide) { showGuide.toggle() }
                }
            }
            RibbonGroup("Lettura") {
                RibbonButton("Segni delle variabili", icon: "underline", active: editor.showsVariableMarks,
                             action: editor.toggleVariableMarks)
                    .help("Linea continua per i campi collegati, doppia per le modifiche locali e puntinata per i campi mancanti")
            }
            RibbonGroup("Zoom") {
                HStack(spacing: 5) {
                    RibbonButton("100%", icon: "1.magnifyingglass") { editor.setZoom(1) }
                    RibbonButton("Adatta larghezza", icon: "arrow.left.and.right", action: editor.fitPageWidth)
                    RibbonButton("Segni di formattazione", icon: "paragraphsign", active: editor.showsFormatting,
                                 action: editor.toggleFormattingMarks)
                }
            }
        }
    }

    private func icon(_ icon: String, _ label: String, active: Bool = false, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Image(systemName: icon)
                .font(.system(size: 12, weight: .medium))
                .frame(width: 26, height: 23)
                .background(active ? Palette.softAccent : .clear, in: RoundedRectangle(cornerRadius: 4))
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .foregroundStyle(active ? Palette.accent : Palette.ink)
        .accessibilityLabel(label)
        .help(label)
    }

    private func scriptControl(_ title: String, level: Int) -> some View {
        let active = editor.format.script == level
        return Button { editor.toggleScript(level) } label: {
            HStack(alignment: .firstTextBaseline, spacing: 0) {
                Text("x").font(.system(size: 12, weight: .semibold))
                Text("2").font(.system(size: 8, weight: .medium))
                    .baselineOffset(level == 1 ? 4 : -3)
            }
            .frame(width: 26, height: 23)
            .background(active ? Palette.softAccent : .clear, in: RoundedRectangle(cornerRadius: 4))
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .foregroundStyle(active ? Palette.accent : Palette.ink)
        .help(title)
        .accessibilityLabel(title)
    }

    private func styleTile(_ title: String, size: CGFloat, weight: Font.Weight, level: Int) -> some View {
        Button { editor.applyHeading(level) } label: {
            VStack(spacing: 2) {
                Text("Aa").font(.system(size: size, weight: weight, design: .serif))
                Text(title).font(.system(size: 9))
            }
            .frame(width: 53, height: 43)
            .background(Palette.panel, in: RoundedRectangle(cornerRadius: 4))
            .overlay(RoundedRectangle(cornerRadius: 4).strokeBorder(Palette.edge))
        }
        .buttonStyle(.plain)
        .help("Applica stile \(title)")
        .accessibilityLabel(title)
    }

    private var inkBlue: NSColor { NSColor(calibratedRed: 0.13, green: 0.24, blue: 0.43, alpha: 1) }
    private var inkRed: NSColor { NSColor(calibratedRed: 0.64, green: 0.15, blue: 0.14, alpha: 1) }
    private var inkGreen: NSColor { NSColor(calibratedRed: 0.11, green: 0.37, blue: 0.28, alpha: 1) }

    private func colorMenu(title: String, icon: String, options: [(String, NSColor)],
                           choose: @escaping (NSColor) -> Void) -> some View {
        Menu {
            ForEach(options, id: \.0) { option in Button(option.0) { choose(option.1) } }
        } label: { Image(systemName: icon) }
            .menuStyle(.borderlessButton).fixedSize()
            .accessibilityLabel(title).help(title)
    }
}

private struct RibbonGroup<Content: View>: View {
    let title: String
    @ViewBuilder let content: Content

    init(_ title: String, @ViewBuilder content: () -> Content) {
        self.title = title
        self.content = content()
    }

    var body: some View {
        VStack(spacing: 3) {
            content.frame(height: 48)
            Text(title)
                .font(.system(size: 9, weight: .medium))
                .foregroundStyle(Palette.muted)
        }
        .padding(.horizontal, 9)
        .padding(.vertical, 4)
        .overlay(alignment: .trailing) {
            Rectangle().fill(Palette.edge).frame(width: 1).padding(.vertical, 7)
        }
    }
}

private struct RibbonButton: View {
    let label: String
    let icon: String
    let active: Bool
    let action: () -> Void

    init(_ label: String, icon: String, active: Bool = false, action: @escaping () -> Void) {
        self.label = label
        self.icon = icon
        self.active = active
        self.action = action
    }

    var body: some View {
        Button(action: action) {
            VStack(spacing: 4) {
                Image(systemName: icon).font(.system(size: 17, weight: .medium))
                    .foregroundStyle(Palette.accent)
                Text(label).font(.system(size: 9, weight: .medium))
                    .lineLimit(1)
            }
            .padding(.horizontal, 6)
            .frame(minWidth: 52, minHeight: 44)
            .background(active ? Palette.softAccent : .clear, in: RoundedRectangle(cornerRadius: 5))
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .fixedSize()
        .help(label)
        .accessibilityLabel(label)
    }
}

private struct RibbonPicker: ViewModifier {
    func body(content: Content) -> some View {
        content
            .menuStyle(.borderlessButton)
            .fixedSize()
            .font(.system(size: 11))
            .padding(.horizontal, 5)
            .padding(.vertical, 2)
            .background(Palette.panel, in: RoundedRectangle(cornerRadius: 4))
            .overlay(RoundedRectangle(cornerRadius: 4).strokeBorder(Palette.edge))
    }
}

private extension View {
    func ribbonPicker() -> some View { modifier(RibbonPicker()) }
}
