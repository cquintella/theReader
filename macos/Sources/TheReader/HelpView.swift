import AppKit
import SwiftUI
import WebKit

struct HelpView: View {
    @Environment(\.dismiss) private var dismiss
    @AppStorage("appLanguage") private var appLanguage = "pt-BR"

    var body: some View {
        VStack(spacing: 0) {
            HStack {
                Text("Ajuda do TheReader").font(.headline)
                Spacer()
                Button("Fechar") { dismiss() }
                    .keyboardShortcut(.cancelAction)
            }
            .padding()
            Divider()
            HelpDocument(language: appLanguage)
        }
        .frame(minWidth: 520, minHeight: 380)
    }
}

private struct HelpDocument: NSViewRepresentable {
    let language: String
    func makeNSView(context: Context) -> WKWebView {
        WKWebView()
    }

    func updateNSView(_ view: WKWebView, context: Context) {
        let name = language == "en" ? "help-en" : "help"
        if let url = Bundle.module.url(forResource: name, withExtension: "html") {
            if view.url != url { view.loadFileURL(url, allowingReadAccessTo: url.deletingLastPathComponent()) }
        } else if view.url == nil {
            view.loadHTMLString("<html lang=\"pt-BR\"><body><p>Ajuda indisponível.</p></body></html>", baseURL: nil)
        }
    }
}
