import SwiftUI

struct ClausePickerView: View {
    let picker: ClausePicker
    let choose: (Clause) -> Void
    let dismiss: () -> Void
    let create: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 7) {
            HStack(spacing: 7) {
                Image(systemName: "text.append").foregroundStyle(Palette.accent)
                Text("Inserisci clausola").font(.system(size: 12, weight: .semibold))
                Spacer()
                Button(action: dismiss) { Image(systemName: "xmark.circle") }
                    .buttonStyle(.plain)
                    .accessibilityLabel("Chiudi ricerca clausole")
            }
            .padding(.horizontal, 12).padding(.top, 10)
            Divider()
            if picker.items.isEmpty {
                VStack(alignment: .leading, spacing: 8) {
                    Text("Nessuna clausola trovata").font(.system(size: 12)).foregroundStyle(Palette.muted)
                    Button("Nuova clausola…", action: create).buttonStyle(.link)
                }
                .padding(.horizontal, 12).padding(.bottom, 10)
            } else {
                ScrollViewReader { reader in
                    ScrollView {
                        VStack(spacing: 2) {
                            ForEach(Array(picker.items.enumerated()), id: \.element.id) { index, clause in
                                Button { choose(clause) } label: {
                                    HStack {
                                        Text(clause.title).font(.system(size: 12, weight: .medium)).lineLimit(1)
                                        Spacer()
                                        if index == picker.selectedIndex {
                                            Image(systemName: "return").font(.system(size: 10)).foregroundStyle(Palette.accent)
                                        }
                                    }
                                    .padding(.horizontal, 8)
                                    .frame(height: 31)
                                    .background(index == picker.selectedIndex ? Palette.softAccent : .clear,
                                                in: RoundedRectangle(cornerRadius: 5))
                                    .contentShape(Rectangle())
                                }
                                .buttonStyle(.plain)
                                .accessibilityAddTraits(index == picker.selectedIndex ? .isSelected : [])
                                .id(clause.id)
                            }
                        }
                        .padding(.horizontal, 5)
                    }
                    .frame(height: CGFloat(min(picker.items.count, 6) * 33 - 2))
                    .onChange(of: picker.selection?.id) { _, id in
                        if let id { reader.scrollTo(id) }
                    }
                }
                if let selection = picker.selection {
                    Text(selection.body.attributed().string)
                        .font(.system(size: 11)).foregroundStyle(Palette.muted).lineLimit(4)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(.horizontal, 12).padding(.bottom, 11)
                }
            }
        }
        .frame(width: 290)
        .foregroundStyle(Palette.ink)
        .background(.white, in: RoundedRectangle(cornerRadius: 9))
        .overlay(RoundedRectangle(cornerRadius: 9).strokeBorder(Palette.edge))
        .shadow(color: Palette.ink.opacity(0.13), radius: 11, x: 0, y: 4)
    }
}
