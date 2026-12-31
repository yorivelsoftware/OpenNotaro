import SwiftUI

struct RecordFieldMenu: View {
    let document: ActDocument?
    var people: Bool? = nil
    let insert: (RecordAttribute, UUID?) -> Void

    private var peopleRows: Bool { people != false }
    private var propertyRows: Bool { people != true }
    private var records: NotarialRecords { document?.records ?? NotarialRecords() }

    var body: some View {
        Menu {
            if document?.isTemplate == true {
                if peopleRows {
                    Menu("Comparente da associare") {
                        RecordFieldRows(person: true, insert: { insert($0, nil) })
                    }
                }
                if propertyRows {
                    Menu("Immobile da associare") {
                        RecordFieldRows(person: false, insert: { insert($0, nil) })
                    }
                }
            } else {
                if peopleRows {
                    ForEach(records.participants) { person in
                        Menu([person.name.filled ?? "Comparente", person.roleText.filled]
                            .compactMap { $0 }.joined(separator: " · ")) {
                            RecordFieldRows(person: true, insert: { insert($0, person.id) })
                        }
                    }
                }
                if propertyRows {
                    ForEach(records.properties) { property in
                        Menu([property.name, property.identifier.filled].compactMap { $0 }.joined(separator: " · ")) {
                            RecordFieldRows(person: false, propertyKind: property.kind, insert: { insert($0, property.id) })
                        }
                    }
                }
            }
        } label: {
            Label("Campo da scheda", systemImage: "link.badge.plus")
        }
        .menuStyle(.borderlessButton)
        .fixedSize()
        .disabled(document?.isTemplate != true && !(peopleRows && !records.participants.isEmpty)
                  && !(propertyRows && !records.properties.isEmpty))
    }
}

struct RecordFieldRows: View {
    let person: Bool
    var propertyKind: PropertyKind? = nil
    let insert: (RecordAttribute) -> Void

    var body: some View {
        if person {
            ForEach(["Generalità", "Nascita", "Recapito", "Ruolo e stato personale"], id: \.self) { group in
                Section(group) {
                    ForEach(PersonAttribute.allCases.filter { $0.group == group }) { attribute in
                        let field = RecordAttribute.person(attribute)
                        Button(field.title) { insert(field) }
                    }
                }
            }
        } else {
            ForEach(["Immobile e ubicazione", "Catasto", "Superfici e rendite", "Diritti e confini"], id: \.self) { group in
                Section(group) {
                    ForEach(PropertyAttribute.allCases.filter { $0.group == group && (propertyKind.map($0.applies(to:)) ?? true) }) { attribute in
                        let field = RecordAttribute.property(attribute)
                        Button(field.title) { insert(field) }
                    }
                }
            }
        }
    }
}
