import SwiftUI

struct PageFooterSheet: View {
    @Environment(\.dismiss) private var dismiss
    @State private var footer: PageFooter
    @State private var firstPage: String
    let paper: Paper
    let pageIndex: Int
    let pageCount: Int
    let save: (PageFooter) -> Void

    init(footer: PageFooter, paper: Paper, pageIndex: Int, pageCount: Int, save: @escaping (PageFooter) -> Void) {
        _footer = State(initialValue: footer)
        _firstPage = State(initialValue: String(footer.firstPage))
        self.paper = paper
        self.pageIndex = pageIndex
        self.pageCount = pageCount
        self.save = save
    }

    private var start: Int? {
        guard let value = Int(firstPage.trimmed), PageFooter.startRange.contains(value) else { return nil }
        return value
    }

    private var settings: PageFooter {
        var settings = footer
        if let start { settings.firstPage = start }
        return settings
    }

    private var preview: String { settings.label(at: pageIndex, pageCount: pageCount) }
    private var fits: Bool { settings.fits(paper: paper, pageCount: pageCount) }

    var body: some View {
        VStack(alignment: .leading, spacing: 13) {
            Label("Piè di pagina", systemImage: "doc.text.below.ecg")
                .font(.system(size: 20, weight: .semibold))
            VStack(alignment: .leading, spacing: 6) {
                Text("Testo ripetuto su ogni pagina").font(.subheadline.weight(.medium))
                TextEditor(text: $footer.text)
                    .font(.system(size: 13))
                    .accessibilityLabel("Testo del piè di pagina")
                    .frame(height: 76)
                    .padding(3)
                    .overlay(RoundedRectangle(cornerRadius: 5).strokeBorder(Palette.edge))
                HStack {
                    Button("Aggiungi numero") { append(PageFooter.pageToken) }
                    Button("Aggiungi totale") { append(PageFooter.totalToken) }
                    Spacer()
                    Button("Svuota") { footer.text = "" }
                }
            }
            HStack(spacing: 18) {
                Picker("Allineamento", selection: $footer.alignment) {
                    ForEach(PageFooter.Alignment.allCases) { Text($0.label).tag($0) }
                }
                Text("Inizia da")
                TextField("Prima pagina", text: $firstPage)
                    .frame(width: 82)
            }
            if start == nil {
                Text("Usa un numero da 1 a 999.999.").font(.caption).foregroundStyle(Palette.amber)
            }
            if !fits {
                Text("Accorcia il testo per farlo rientrare nel margine.").font(.caption).foregroundStyle(Palette.amber)
            }
            VStack(alignment: .leading, spacing: 7) {
                Text("Anteprima").font(.caption.weight(.semibold)).foregroundStyle(Palette.muted)
                Text(preview.isEmpty ? "Piè di pagina vuoto" : preview)
                    .font(.system(size: 11))
                    .foregroundStyle(preview.isEmpty ? Palette.muted : Palette.ink)
                    .lineLimit(4)
                    .multilineTextAlignment(textAlignment)
                    .frame(maxWidth: .infinity, minHeight: 34, alignment: frameAlignment)
                    .padding(.horizontal, 10)
                    .background(Palette.panel, in: RoundedRectangle(cornerRadius: 5))
            }
            Divider()
            HStack {
                Spacer()
                Button("Annulla", role: .cancel) { dismiss() }.keyboardShortcut(.cancelAction)
                Button("Applica") {
                    guard start != nil, fits else { return }
                    save(settings)
                    dismiss()
                }
                .keyboardShortcut(.defaultAction)
                .buttonStyle(.borderedProminent)
                .tint(Palette.accent)
                .disabled(start == nil || !fits)
            }
        }
        .padding(21)
        .frame(width: 480)
        .foregroundStyle(Palette.ink)
    }

    private var textAlignment: TextAlignment {
        switch footer.alignment {
        case .left: .leading
        case .center: .center
        case .right: .trailing
        }
    }

    private var frameAlignment: Alignment {
        switch footer.alignment {
        case .left: .leading
        case .center: .center
        case .right: .trailing
        }
    }

    private func append(_ token: String) {
        if let last = footer.text.last, !last.isWhitespace { footer.text += " " }
        footer.text += token
    }
}
