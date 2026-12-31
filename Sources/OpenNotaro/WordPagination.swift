import Foundation

enum WordPagination {
    private static let wordNamespace = "http://schemas.openxmlformats.org/wordprocessingml/2006/main"
    private static let officeRelationships = "http://schemas.openxmlformats.org/officeDocument/2006/relationships"
    private static let footerPath = "word/openNotaroFooter.xml"
    private static let footerID = "rIdOpenNotaroFooter"
    private static let contentTypes = "[Content_Types].xml"
    private static let document = "word/document.xml"
    private static let tokens = try! NSRegularExpression(pattern: #"\{pagina\}|\{totale\}"#)
    private static let relationships = "word/_rels/document.xml.rels"

    static func apply(to data: Data, pageMarker: String, breakMarker: String, footer: PageFooter) throws -> Data {
        let folder = FileManager.default.temporaryDirectory.appendingPathComponent("OpenNotaro-Word-" + UUID().uuidString)
        let archive = folder.appendingPathComponent("document.docx")
        let contents = folder.appendingPathComponent("contents")
        try FileManager.default.createDirectory(at: contents, withIntermediateDirectories: true)
        defer { try? FileManager.default.removeItem(at: folder) }
        try data.write(to: archive)
        try run("/usr/bin/ditto", ["-x", "-k", archive.path, contents.path], in: folder)

        func read(_ path: String) throws -> XMLDocument {
            try XMLDocument(contentsOf: contents.appendingPathComponent(path), options: .nodePreserveWhitespace)
        }
        func write(_ xml: XMLDocument, to path: String) throws {
            try xml.xmlData(options: []).write(to: contents.appendingPathComponent(path))
        }

        let main = try read(document)
        try replaceMarkers(pageMarker: pageMarker, breakMarker: breakMarker, in: main, firstPage: footer.number(at: 0))
        var files = [document]
        let sections = try main.nodes(forXPath: "//*[local-name()='sectPr']").compactMap { $0 as? XMLElement }
        for section in sections {
            let numberType = element("w:pgNumType", ["w:start": String(footer.number(at: 0))])
            if let margin = section.children?.first(where: { $0.localName == "pgMar" }) {
                (margin as? XMLElement)?.addAttribute(XMLNode.attribute(withName: "w:footer", stringValue: "660") as! XMLNode)
                section.insertChild(numberType, at: margin.index + 1)
            } else {
                section.addChild(numberType)
            }
            if !footer.text.isEmpty {
                section.insertChild(element("w:footerReference", ["w:type": "default", "r:id": footerID]), at: 0)
            }
        }
        if !footer.text.isEmpty {
            let types = try read(contentTypes)
            types.rootElement()?.addChild(element("Override", [
                "PartName": "/" + footerPath,
                "ContentType": "application/vnd.openxmlformats-officedocument.wordprocessingml.footer+xml"
            ]))
            try write(types, to: contentTypes)
            let links = try read(relationships)
            links.rootElement()?.addChild(element("Relationship", [
                "Id": footerID, "Type": officeRelationships + "/footer", "Target": "openNotaroFooter.xml"
            ]))
            try write(links, to: relationships)
            try write(makeFooter(footer), to: footerPath)
            files += [contentTypes, relationships, footerPath]
        }
        try write(main, to: document)
        try run("/usr/bin/zip", ["-q", archive.path] + files, in: contents)
        return try Data(contentsOf: archive)
    }

    private static func makeFooter(_ settings: PageFooter) -> XMLDocument {
        let root = element("w:ftr")
        root.addNamespace(XMLNode.namespace(withName: "w", stringValue: wordNamespace) as! XMLNode)
        for line in settings.text.components(separatedBy: "\n") {
            let paragraph = element("w:p")
            let properties = element("w:pPr")
            properties.addChild(element("w:jc", ["w:val": settings.alignment.rawValue]))
            paragraph.addChild(properties)
            let source = line as NSString
            var start = 0
            for match in tokens.matches(in: line, range: NSRange(location: 0, length: source.length)) {
                if start < match.range.location {
                    paragraph.addChild(runText(source.substring(with: NSRange(location: start, length: match.range.location - start))))
                }
                let page = source.substring(with: match.range) == PageFooter.pageToken
                paragraph.addChild(field(page ? "PAGE" : "NUMPAGES",
                                         result: runText(page ? String(settings.number(at: 0)) : "1")))
                start = NSMaxRange(match.range)
            }
            if start < source.length { paragraph.addChild(runText(source.substring(from: start))) }
            root.addChild(paragraph)
        }
        let doc = XMLDocument(rootElement: root)
        doc.characterEncoding = "UTF-8"
        return doc
    }

    private static func replaceMarkers(pageMarker: String, breakMarker: String, in document: XMLDocument,
                                       firstPage: Int) throws {
        let pattern = [pageMarker, breakMarker].map(NSRegularExpression.escapedPattern(for:)).joined(separator: "|")
        let regex = try NSRegularExpression(pattern: pattern)
        let runs = try document.nodes(forXPath: "//*[local-name()='r']")
        for case let run as XMLElement in runs {
            guard let paragraph = run.parent as? XMLElement else { continue }
            let content = run.children?.filter { $0.localName != "rPr" } ?? []
            guard content.contains(where: {
                $0.localName == "t" && ($0.stringValue?.contains(pageMarker) == true || $0.stringValue?.contains(breakMarker) == true)
            }) else { continue }
            let style = run.children?.first { $0.localName == "rPr" }
            var index = run.index
            run.detach()
            func insert(_ node: XMLNode) {
                paragraph.insertChild(node, at: index)
                index += 1
            }
            for child in content {
                guard child.localName == "t", let text = child.stringValue else {
                    if let copy = child.copy() as? XMLNode {
                        let keptRun = element("w:r")
                        if let properties = style?.copy() as? XMLNode { keptRun.addChild(properties) }
                        keptRun.addChild(copy)
                        insert(keptRun)
                    }
                    continue
                }
                let source = text as NSString
                let matches = regex.matches(in: text, range: NSRange(location: 0, length: source.length))
                var start = 0
                for match in matches {
                    if start < match.range.location {
                        let piece = source.substring(with: NSRange(location: start, length: match.range.location - start))
                        insert(runText(piece, style: style))
                    }
                    if source.substring(with: match.range) == pageMarker {
                        insert(field("PAGE", result: runText(String(firstPage), style: style)))
                    } else {
                        let breakRun = element("w:r")
                        breakRun.addChild(element("w:br", ["w:type": "page"]))
                        insert(breakRun)
                    }
                    start = NSMaxRange(match.range)
                }
                if start < source.length { insert(runText(source.substring(from: start), style: style)) }
            }
        }
    }

    private static func field(_ instruction: String, result: XMLElement) -> XMLElement {
        let field = element("w:fldSimple", ["w:instr": instruction])
        field.addChild(result)
        return field
    }

    private static func runText(_ value: String, style: XMLNode? = nil) -> XMLElement {
        let run = element("w:r")
        if let style = style?.copy() as? XMLNode { run.addChild(style) }
        let text = element("w:t", ["xml:space": "preserve"])
        text.stringValue = value
        run.addChild(text)
        return run
    }

    private static func element(_ name: String, _ attributes: [String: String] = [:]) -> XMLElement {
        let element = XMLElement(name: name)
        for (key, value) in attributes {
            element.addAttribute(XMLNode.attribute(withName: key, stringValue: value) as! XMLNode)
        }
        return element
    }

    private static func run(_ executable: String, _ arguments: [String], in folder: URL) throws {
        let process = Process()
        process.executableURL = URL(fileURLWithPath: executable)
        process.currentDirectoryURL = folder
        process.arguments = arguments
        process.standardOutput = FileHandle.nullDevice
        process.standardError = FileHandle.nullDevice
        try process.run()
        process.waitUntilExit()
        guard process.terminationStatus == 0 else { throw CocoaError(.fileWriteUnknown) }
    }
}
