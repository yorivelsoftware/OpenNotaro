import AppKit
import SwiftUI

enum Brand {
    #if SWIFT_PACKAGE
    private static let resources = Bundle.module
    #else
    private static let resources = Bundle.main
    #endif

    static let mark = load("OpenNotaroMark", fallback: "book.closed")
    static let wordmark = load("OpenNotaroWordmark", fallback: "book.closed")

    static let version = Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? "0.12.1"
    static let build = Bundle.main.object(forInfoDictionaryKey: "CFBundleVersion") as? String ?? "11"

    private static func load(_ name: String, fallback: String) -> NSImage {
        if let location = resources.url(forResource: name, withExtension: "png"),
           let image = NSImage(contentsOf: location) { return image }
        return NSImage(systemSymbolName: fallback, accessibilityDescription: "OpenNotaro") ?? NSImage()
    }
}

struct AboutOpenNotaro: View {
    @Environment(\.closeRecordWindow) private var close

    var body: some View {
        VStack(spacing: 0) {
            VStack(spacing: 13) {
                Image(nsImage: Brand.wordmark)
                    .resizable()
                    .scaledToFit()
                    .frame(width: 362, height: 107)
                    .accessibilityLabel("OpenNotaro")
                Text("Redazione notarile per Mac")
                    .font(.system(size: 13, weight: .medium))
                    .foregroundStyle(Palette.muted)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(Palette.softAccent.opacity(0.55))

            VStack(alignment: .leading, spacing: 11) {
                HStack(alignment: .top, spacing: 13) {
                    Image(systemName: "chevron.left.forwardslash.chevron.right")
                        .foregroundStyle(Palette.accent)
                        .font(.system(size: 14, weight: .medium))
                        .frame(width: 32, height: 32)
                        .background(Palette.softAccent, in: RoundedRectangle(cornerRadius: 7))
                        .accessibilityHidden(true)
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Sviluppato da").font(.system(size: 11)).foregroundStyle(Palette.muted)
                        Text("Yorivel Software").font(.system(size: 17, weight: .semibold)).foregroundStyle(Palette.ink)
                    }
                    Spacer()
                    VStack(alignment: .trailing, spacing: 4) {
                        Text("Versione \(Brand.version)").font(.system(size: 12, weight: .medium))
                        Text("Build \(Brand.build)").font(.system(size: 11)).foregroundStyle(Palette.muted)
                    }
                }
                Divider()
                HStack {
                    Spacer()
                    Button("Chiudi", action: close)
                        .keyboardShortcut(.defaultAction)
                }
            }
            .padding(.horizontal, 24)
            .padding(.vertical, 16)
            .background(.white)
        }
        .frame(minWidth: 450, minHeight: 295)
        .foregroundStyle(Palette.ink)
    }
}
