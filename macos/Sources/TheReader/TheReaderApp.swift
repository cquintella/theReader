import AppKit
import SwiftUI
import UniformTypeIdentifiers

@MainActor
private final class OpenRequests: ObservableObject {
    static let shared = OpenRequests()
    @Published var url: URL?
}

@main
struct TheReaderApp: App {
    @NSApplicationDelegateAdaptor(ApplicationDelegate.self) private var applicationDelegate
    @StateObject private var openRequests = OpenRequests.shared
    @State private var isShowingImporter = false
    @State private var book: PreparedBook?
    @State private var isLoading = false
    @State private var loadingURL: URL?
    @State private var isShowingSplash = true
    @State private var isShowingHelp = false
    @State private var importError: String?
    @AppStorage("appLanguage") private var appLanguage = "pt-BR"

    private let bookTypes: [UTType] = ["epub", "mobi"].compactMap {
        UTType(filenameExtension: $0, conformingTo: .data)
    }

    private func openBook(_ url: URL) {
        guard url.isFileURL, ["epub", "mobi"].contains(url.pathExtension.lowercased()) else {
            importError = localized("Selecione um arquivo EPUB ou MOBI.")
            return
        }
        guard !isLoading else {
            if loadingURL == url { return }
            importError = localized("Aguarde a abertura do livro atual.")
            return
        }
        isLoading = true
        loadingURL = url
        let access = url.startAccessingSecurityScopedResource()
        Task {
            defer {
                if access { url.stopAccessingSecurityScopedResource() }
                isLoading = false
                loadingURL = nil
            }
            do {
                let loaded = try await Task.detached(priority: .userInitiated) { try BookLoader.load(url) }.value
                if let previous = book { try? FileManager.default.removeItem(at: previous.root) }
                book = loaded
            } catch {
                importError = error.localizedDescription
            }
        }
    }

    var body: some Scene {
        WindowGroup {
            Group {
                if let book {
                    ReadingView(book: book)
                } else {
                    WelcomeView(openBook: { isShowingImporter = true }, openHelp: { isShowingHelp = true })
                }
            }
                .overlay { if isLoading { ProgressView("Abrindo livro…").padding().background(.regularMaterial) } }
                .overlay {
                    if isShowingSplash && book == nil && !isLoading {
                        SplashView().allowsHitTesting(false)
                    }
                }
                .task {
                    try? await Task.sleep(for: .seconds(1.5))
                    isShowingSplash = false
                }
                .frame(minWidth: 420, minHeight: 560)
                .onDrop(of: [.fileURL], isTargeted: nil) { providers in
                    guard let provider = providers.first else { return false }
                    _ = provider.loadObject(ofClass: NSURL.self) { object, error in
                        let url = (object as? NSURL).map { $0 as URL }
                        let errorMessage = error?.localizedDescription
                        Task { @MainActor in
                            if let url {
                                openBook(url)
                            } else {
                                importError = errorMessage ?? localized("Não foi possível ler o arquivo arrastado.")
                            }
                        }
                    }
                    return true
                }
                .onReceive(openRequests.$url.compactMap { $0 }) { url in
                    openRequests.url = nil
                    openBook(url)
                }
                .onOpenURL { url in openBook(url) }
                .fileImporter(isPresented: $isShowingImporter, allowedContentTypes: bookTypes) { result in
                    switch result {
                    case .success(let url):
                        openBook(url)
                    case .failure(let error):
                        importError = error.localizedDescription
                    }
                }
                .alert("Não foi possível selecionar o livro", isPresented: Binding(
                    get: { importError != nil },
                    set: { if !$0 { importError = nil } }
                )) {
                    Button("OK", role: .cancel) { importError = nil }
                } message: {
                    Text(importError ?? "")
                }
                .sheet(isPresented: $isShowingHelp) {
                    HelpView()
                }
                .environment(\.locale, Locale(identifier: appLanguage))
        }
        .defaultSize(width: 520, height: 760)
        .commands {
            CommandGroup(replacing: .appInfo) {
                Button(localized("Sobre o theReader")) {
                    let credits = NSMutableAttributedString(string: "\(localized("Autor")): Carlos A. Quintella\ncaq@intelliurb.com\nGitHub: https://github.com/cquintella/theReader")
                    let linkText = "https://github.com/cquintella/theReader"
                    let range = (credits.string as NSString).range(of: linkText)
                    if let url = URL(string: linkText) {
                        credits.addAttribute(.link, value: url, range: range)
                    }
                    NSApp.orderFrontStandardAboutPanel(options: [
                        .applicationName: "theReader",
                        .applicationVersion: Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? "0.2.0",
                        .credits: credits
                    ])
                    NSApp.activate(ignoringOtherApps: true)
                }
            }
            CommandGroup(replacing: .newItem) {
                Button(localized("Abrir livro…")) { isShowingImporter = true }
                    .keyboardShortcut("o")
            }
            CommandGroup(replacing: .help) {
                Button(localized("Ajuda do theReader")) { isShowingHelp = true }
                    .keyboardShortcut("?", modifiers: .command)
            }
        }
        Settings {
            PreferencesView()
                .environment(\.locale, Locale(identifier: appLanguage))
        }
    }
}

private struct PreferencesView: View {
    @AppStorage("appLanguage") private var appLanguage = "pt-BR"

    var body: some View {
        Form {
            Picker("Idioma", selection: $appLanguage) {
                Text("Português (Brasil)").tag("pt-BR")
                Text("English").tag("en")
            }
        }
        .padding(24)
        .frame(width: 360)
    }
}

private final class ApplicationDelegate: NSObject, NSApplicationDelegate {
    func applicationDidFinishLaunching(_ notification: Notification) {
        let project = URL(fileURLWithPath: #filePath).deletingLastPathComponent()
            .deletingLastPathComponent().deletingLastPathComponent().deletingLastPathComponent()
        let icon = Bundle.main.url(forResource: "AppIcon", withExtension: "icns")
            ?? project.appendingPathComponent("macos/Resources/AppIcon.icns")
        if let image = NSImage(contentsOf: icon) {
            NSApp.applicationIconImage = image
        }
        if Bundle.main.bundleURL.pathExtension.lowercased() != "app" {
            let bundledApp = project.appendingPathComponent("macos/.build/TheReader.app")
            if FileManager.default.fileExists(atPath: bundledApp.path), NSWorkspace.shared.open(bundledApp) {
                NSApp.terminate(nil)
                return
            }
        }
        NSApp.setActivationPolicy(.regular)
        NSApp.activate(ignoringOtherApps: true)
    }

    func application(_ application: NSApplication, open urls: [URL]) {
        if let url = urls.first { OpenRequests.shared.url = url }
    }

    func application(_ sender: NSApplication, openFile filename: String) -> Bool {
        OpenRequests.shared.url = URL(fileURLWithPath: filename)
        return true
    }

    func application(_ sender: NSApplication, openFiles filenames: [String]) {
        if let filename = filenames.first {
            OpenRequests.shared.url = URL(fileURLWithPath: filename)
            sender.reply(toOpenOrPrint: .success)
        } else {
            sender.reply(toOpenOrPrint: .failure)
        }
    }
}

private struct SplashView: View {
    var body: some View {
        ZStack {
            Color(red: 0.96, green: 0.93, blue: 0.88)
            if let url = Bundle.module.url(forResource: "splash", withExtension: "png"),
               let image = NSImage(contentsOf: url) {
                Image(nsImage: image).resizable().scaledToFit()
                    .accessibilityLabel("Livro de capa vermelha")
            }
        }
        .ignoresSafeArea()
        .accessibilityLabel("Abrindo theReader")
    }
}

private struct WelcomeView: View {
    let openBook: () -> Void
    let openHelp: () -> Void

    var body: some View {
        VStack(spacing: 0) {
            Spacer()
            VStack(spacing: 18) {
                Text("theReader")
                    .font(.system(size: 38, weight: .regular, design: .serif))
                    .accessibilityAddTraits(.isHeader)
                Text("Seu espaço de leitura.")
                    .font(.title3)
                    .foregroundStyle(.secondary)
                Button("Abrir livro…", action: openBook)
                    .controlSize(.large)
                    .padding(.top, 8)
            }
            .padding(32)
            Spacer()
            Button("Ajuda", action: openHelp)
                .buttonStyle(.link)
                .padding(.bottom, 24)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}
