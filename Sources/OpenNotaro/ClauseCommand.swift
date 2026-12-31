import Foundation

struct ClauseCommand: Equatable {
    let range: NSRange
    let query: String

    private static let pattern = try! NSRegularExpression(pattern: #"^[\t ]*/([\p{L}\p{M}\p{N}\t _’'-]*)$"#)

    static func find(in string: String, caret: NSRange) -> Self? {
        let text = string as NSString
        guard caret.length == 0, caret.location > 0, caret.location <= text.length else { return nil }
        if let previous = UnicodeScalar(text.character(at: caret.location - 1)), CharacterSet.newlines.contains(previous) {
            return nil
        }
        let paragraph = text.paragraphRange(for: NSRange(location: caret.location - 1, length: 1))
        let prefix = text.substring(with: NSRange(location: paragraph.location, length: caret.location - paragraph.location)) as NSString
        guard let match = pattern.firstMatch(in: prefix as String, range: NSRange(location: 0, length: prefix.length)) else { return nil }
        let slash = match.range(at: 1).location - 1
        return Self(range: NSRange(location: paragraph.location + slash, length: prefix.length - slash),
                    query: prefix.substring(with: match.range(at: 1)).trimmed)
    }
}

struct ClausePicker: Equatable {
    let command: ClauseCommand
    let items: [Clause]
    var selectedIndex: Int

    var selection: Clause? { items.indices.contains(selectedIndex) ? items[selectedIndex] : nil }
}
