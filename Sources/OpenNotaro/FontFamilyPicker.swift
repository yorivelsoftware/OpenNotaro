import AppKit
import SwiftUI

struct FontFamilyPicker: View {
    let current: String
    let choose: (String) -> Void

    @State private var showing = false
    @State private var search = ""
    @State private var families: [String] = []
    @FocusState private var searching: Bool

    private var matches: [String] {
        let query = search.trimmed
        return query.isEmpty ? families : families.filter { $0.localizedStandardContains(query) }
    }

    var body: some View {
        Button {
            search = ""
            families = Self.installedFamilies(including: current)
            showing = true
        } label: {
            HStack(spacing: 5) {
                Text(current).lineLimit(1).frame(width: 86, alignment: .leading)
                Image(systemName: "chevron.down").font(.system(size: 8, weight: .semibold))
            }
            .foregroundStyle(Palette.ink)
        }
        .buttonStyle(.bordered)
        .controlSize(.small)
        .accessibilityLabel("Carattere")
        .accessibilityValue(current)
        .popover(isPresented: $showing, arrowEdge: .bottom) {
            VStack(spacing: 7) {
                TextField("Cerca un carattere", text: $search)
                    .textFieldStyle(.roundedBorder)
                    .focused($searching)
                    .onSubmit {
                        if let first = matches.first { select(first) }
                    }
                    .padding([.top, .horizontal], 9)
                Divider()
                if matches.isEmpty {
                    Text("Nessun carattere trovato")
                        .foregroundStyle(Palette.muted)
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                } else {
                    ScrollViewReader { reader in
                        ScrollView {
                            LazyVStack(spacing: 2) {
                                ForEach(matches, id: \.self) { family in
                                    Button { select(family) } label: {
                                        HStack {
                                            Text(family).font(.custom(family, size: 14))
                                                .lineLimit(1)
                                            Spacer()
                                            if family == current { Image(systemName: "checkmark") }
                                        }
                                        .padding(.horizontal, 8)
                                        .frame(height: 27)
                                        .background(family == current ? Palette.softAccent : .clear,
                                                    in: RoundedRectangle(cornerRadius: 4))
                                        .contentShape(Rectangle())
                                    }
                                    .buttonStyle(.plain)
                                    .accessibilityAddTraits(family == current ? .isSelected : [])
                                    .id(family)
                                }
                            }
                            .padding(.horizontal, 6)
                            .padding(.bottom, 6)
                        }
                        .onAppear { reader.scrollTo(current, anchor: .center) }
                        .onChange(of: search) { _, _ in
                            if let first = matches.first { reader.scrollTo(first, anchor: .top) }
                        }
                    }
                }
            }
            .frame(width: 280, height: 340)
            .foregroundStyle(Palette.ink)
            .onAppear { searching = true }
        }
    }

    static func installedFamilies(including current: String) -> [String] {
        var visible = Set(NSFontManager.shared.availableFontFamilies.filter { !$0.hasPrefix(".") })
        visible.insert(current)
        return visible.sorted { $0.localizedStandardCompare($1) == .orderedAscending }
    }

    private func select(_ family: String) {
        showing = false
        choose(family)
    }
}
