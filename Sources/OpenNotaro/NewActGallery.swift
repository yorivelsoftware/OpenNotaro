import SwiftUI

struct NewActGallery: View {
    @Environment(\.dismiss) private var dismiss
    let templates: [ActDocument]
    let create: (String, UUID?, Paper?) -> Void

    @State private var selectedID: UUID?
    @State private var query = ""
    @State private var title = ""
    @State private var blankPaper = Paper.protocolSheet

    init(templates: [ActDocument], selectedID: UUID?, create: @escaping (String, UUID?, Paper?) -> Void) {
        self.templates = templates
        self.create = create
        _selectedID = State(initialValue: selectedID)
    }

    private var selected: ActDocument? { templates.first { $0.id == selectedID } }
    private var selectionName: String { selected?.title ?? "Atto vuoto" }
    private var paper: Paper { selected?.paper ?? blankPaper }
    private var visibleTemplates: [ActDocument] {
        guard let term = query.filled else { return templates }
        return templates.filter { template in
            template.title.localizedStandardContains(term) || template.fields.contains { $0.name.localizedStandardContains(term) }
                || template.guide?.kind.sections.contains { section in
                    section.searchTerms.contains { $0.localizedStandardContains(term) }
                } == true
        }
    }

    var body: some View {
        VStack(spacing: 0) {
            HStack(alignment: .center, spacing: 14) {
                Image(nsImage: Brand.mark).resizable().scaledToFit()
                    .frame(width: 34, height: 31)
                    .accessibilityHidden(true)
                Text("Nuovo atto")
                    .font(.system(size: 24, weight: .semibold))
                    .accessibilityAddTraits(.isHeader)
                Spacer()
                HStack(spacing: 7) {
                    Image(systemName: "magnifyingglass").foregroundStyle(Palette.muted)
                    TextField("Cerca nei modelli", text: $query)
                        .textFieldStyle(.plain)
                        .accessibilityIdentifier("cerca-modelli")
                    if !query.isEmpty {
                        Button { query = "" } label: { Image(systemName: "xmark.circle.fill") }
                            .buttonStyle(.plain).accessibilityLabel("Svuota ricerca")
                    }
                }
                .font(.system(size: 12))
                .padding(9)
                .frame(width: 245)
                .background(.white, in: RoundedRectangle(cornerRadius: 7))
                .overlay(RoundedRectangle(cornerRadius: 7).strokeBorder(Palette.edge))
            }
            .padding(.horizontal, 23)
            .padding(.vertical, 15)
            .background(Palette.panel)
            Rectangle().fill(Palette.edge).frame(height: 1)
            HStack(spacing: 0) {
                gallery
                Rectangle().fill(Palette.edge).frame(width: 1)
                details
            }
            Rectangle().fill(Palette.edge).frame(height: 1)
            HStack(spacing: 10) {
                Spacer()
                Button("Annulla", role: .cancel) { dismiss() }
                    .keyboardShortcut(.cancelAction)
                Button("Crea atto", action: createAct)
                    .buttonStyle(.borderedProminent)
                    .tint(Palette.accent)
                    .keyboardShortcut(.defaultAction)
                    .accessibilityIdentifier("crea-atto")
            }
            .padding(.horizontal, 23)
            .padding(.vertical, 13)
            .background(.white)
        }
        .frame(width: 820, height: 500)
        .foregroundStyle(Palette.ink)
    }

    private var gallery: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 13) {
                Text("Modelli di redazione")
                    .font(.system(size: 13, weight: .semibold))
                    .accessibilityAddTraits(.isHeader)
                LazyVGrid(columns: [GridItem(.adaptive(minimum: 135, maximum: 170), spacing: 12)], spacing: 13) {
                    if query.filled == nil { card(nil) }
                    ForEach(visibleTemplates) { template in card(template) }
                }
                if query.filled != nil && visibleTemplates.isEmpty {
                    ContentUnavailableView.search(text: query)
                        .frame(maxWidth: .infinity, minHeight: 180)
                }
            }
            .padding(20)
        }
        .background(Palette.rail)
    }

    private func card(_ template: ActDocument?) -> some View {
        let isSelected = selectedID == template?.id
        return Button {
            selectedID = template?.id
        } label: {
            VStack(alignment: .leading, spacing: 8) {
                GalleryPage(paper: template?.paper ?? blankPaper, paragraphs: excerpt(template))
                    .frame(width: 77, height: 108)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 9)
                    .background(Palette.panel, in: RoundedRectangle(cornerRadius: 5))
                Text(template?.title ?? "Atto vuoto")
                    .font(.system(size: 11, weight: .semibold))
                    .lineLimit(2, reservesSpace: true)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
            .padding(8)
            .background(.white, in: RoundedRectangle(cornerRadius: 8))
            .overlay(RoundedRectangle(cornerRadius: 8)
                .strokeBorder(isSelected ? Palette.accent : Palette.edge, lineWidth: isSelected ? 2 : 1))
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }

    private var details: some View {
        VStack(alignment: .leading, spacing: 12) {
            GalleryPage(paper: paper, paragraphs: excerpt(selected))
                .frame(width: 106, height: 149)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 3)
                .accessibilityHidden(true)
            Text(selectionName).font(.system(size: 17, weight: .semibold))
                .lineLimit(2)
            if let selected {
                let count = selected.fields.filter { $0.type.isGuidedSection }.count
                let items = selected.hasGuide ? "\(count) sezioni guidate" : "\(selected.fields.count) campi"
                Label("\(items) · \(selected.paper.title)", systemImage: "list.bullet.rectangle")
                    .font(.system(size: 11)).foregroundStyle(Palette.muted)
            } else {
                Picker("Foglio", selection: $blankPaper) {
                    ForEach(Paper.allCases) { item in Text(item.title).tag(item) }
                }
            }
            VStack(alignment: .leading, spacing: 5) {
                Text("Titolo del nuovo atto").font(.system(size: 11, weight: .medium))
                TextField("Titolo del nuovo atto", text: $title,
                          prompt: Text(selected?.title ?? "Atto senza titolo"))
                    .textFieldStyle(.roundedBorder)
                    .accessibilityIdentifier("titolo-nuovo-atto")
            }
            Spacer(minLength: 0)
        }
        .padding(18)
        .frame(width: 273)
        .background(.white)
    }

    private func excerpt(_ template: ActDocument?) -> [String] {
        guard let template else { return [] }
        return template.body.attributed().string.components(separatedBy: .newlines)
            .compactMap(\.filled).prefix(9).map { String($0.prefix(85)) }
    }

    private func createAct() {
        create(title.filled ?? selected?.title ?? "Atto senza titolo", selectedID, selected == nil ? blankPaper : nil)
        dismiss()
    }
}

private struct GalleryPage: View {
    let paper: Paper
    let paragraphs: [String]

    var body: some View {
        GeometryReader { geometry in
            let width = geometry.size.width
            let height = geometry.size.height
            let margins = width * 0.17
            ZStack(alignment: .topLeading) {
                RoundedRectangle(cornerRadius: 2)
                    .fill(.white)
                    .shadow(color: Palette.ink.opacity(0.13), radius: 3, y: 1)
                if paper == .protocolSheet {
                    Path { lines in
                        for number in 0..<18 {
                            let y = height * (0.17 + CGFloat(number) * 0.04)
                            lines.move(to: CGPoint(x: 4, y: y))
                            lines.addLine(to: CGPoint(x: width - 4, y: y))
                        }
                    }
                    .stroke(Palette.edge, lineWidth: 0.45)
                    Path { rules in
                        for x in [margins, width - margins] {
                            rules.move(to: CGPoint(x: x, y: height * 0.14))
                            rules.addLine(to: CGPoint(x: x, y: height * 0.86))
                        }
                    }
                    .stroke(Palette.accent.opacity(0.5), lineWidth: 0.55)
                }
                VStack(alignment: .leading, spacing: height * 0.012) {
                    ForEach(Array(paragraphs.enumerated()), id: \.offset) { index, text in
                        Text(text)
                            .font(.system(size: max(3, width * 0.038), weight: index == 0 ? .bold : .regular, design: .serif))
                            .lineLimit(index == 0 ? 2 : 3)
                            .foregroundStyle(Palette.ink)
                    }
                }
                .padding(.horizontal, margins + 2)
                .padding(.vertical, height * 0.15)
            }
            .clipped()
        }
        .accessibilityHidden(true)
    }
}
