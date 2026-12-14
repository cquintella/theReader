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
    @State private var isShowingAbout = false
    @State private var isShowingRegistration = false
    @State private var availableUpdate: AvailableUpdate?
    @State private var hasCheckedForUpdate = false
    @State private var importError: String?
    @AppStorage("appLanguage") private var appLanguage = "pt-BR"

    private let bookTypes: [UTType] = ["epub", "mobi", "azw3", "azw4"].compactMap {
        UTType(filenameExtension: $0, conformingTo: .data)
    }

    private func openBook(_ url: URL) {
        guard url.isFileURL, ["epub", "mobi", "azw3", "azw4"].contains(url.pathExtension.lowercased()) else {
            importError = localized("Selecione um arquivo EPUB, MOBI, AZW3 ou AZW4.")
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
                } else if isShowingSplash && !isLoading {
                    SplashView()
                } else {
                    WelcomeView(openBook: { isShowingImporter = true }, openHelp: { isShowingHelp = true }, update: availableUpdate)
                }
            }
                .overlay { if isLoading { ProgressView("Abrindo livro…").padding().background(.regularMaterial) } }
                .task {
                    try? await Task.sleep(for: .seconds(1.5))
                    isShowingSplash = false
                }
                .task {
                    guard !hasCheckedForUpdate else { return }
                    hasCheckedForUpdate = true
                    if let version = Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String {
                        availableUpdate = try? await UpdateChecker.latest(currentVersion: version)
                    }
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
                .sheet(isPresented: $isShowingAbout) {
                    AboutView()
                        .environment(\.locale, Locale(identifier: appLanguage))
                }
                .sheet(isPresented: $isShowingRegistration) {
                    RegistrationView()
                        .environment(\.locale, Locale(identifier: appLanguage))
                }
                .environment(\.locale, Locale(identifier: appLanguage))
        }
        .defaultSize(width: 520, height: 760)
        .commands {
            CommandGroup(replacing: .appInfo) {
                Button(localized("Sobre o theReader")) {
                    isShowingAbout = true
                }
            }
            CommandGroup(replacing: .newItem) {
                Button(localized("Abrir livro…")) { isShowingImporter = true }
                    .keyboardShortcut("o")
            }
            CommandGroup(after: .appInfo) {
                Button(localized("Registrar…")) { isShowingRegistration = true }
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

private struct AboutView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var isShowingAssociation = false

    var body: some View {
        VStack(spacing: 12) {
            Image(nsImage: NSApp.applicationIconImage).resizable().scaledToFit().frame(width: 80, height: 80)
            Text("theReader").font(.title)
            Text("\(localized("Versão")) \(Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? "0.3.2")")
                .foregroundStyle(.secondary)
            Text("\(localized("Autor")): Carlos A. Quintella")
            Link("caq@intelliurb.com", destination: URL(string: "mailto:caq@intelliurb.com")!)
            Link("GitHub", destination: URL(string: "https://github.com/cquintella/theReader")!)
            Button("Associe arquivos ao tR") { isShowingAssociation = true }
                .padding(.top, 4)
            Button("Fechar") { dismiss() }.keyboardShortcut(.cancelAction)
        }
        .padding(24)
        .frame(width: 400)
        .sheet(isPresented: $isShowingAssociation) { AssociationHelpView() }
    }
}

private struct AssociationHelpView: View {
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("Associe arquivos ao tR").font(.headline)
            Text("No Finder, selecione um arquivo EPUB, pressione ⌘I e escolha theReader em Abrir com. Clique em Alterar Tudo. Repita para MOBI, AZW3 e AZW4.")
            Text("Para usar o theReader no Calibre, feche o Calibre e execute este comando na pasta do projeto, ajustando o caminho da instalação se necessário:")
            Text("./macos/configure-calibre.sh /Applications/calibre.app")
                .font(.system(.body, design: .monospaced)).textSelection(.enabled)
            Text("O script está disponível no repositório do projeto. O Calibre usará o aplicativo padrão do macOS para esses formatos.")
            Link("Abrir repositório no GitHub", destination: URL(string: "https://github.com/cquintella/theReader")!)
            HStack {
                Spacer()
                Button("Fechar") { dismiss() }.keyboardShortcut(.cancelAction)
            }
        }
        .padding(24)
        .frame(width: 520)
    }
}

private struct PreferencesView: View {
    @AppStorage("appLanguage") private var appLanguage = "pt-BR"
    @AppStorage("readingTheme") private var theme = ReadingTheme.light.rawValue
    @State private var isShowingRegistration = false
    @State private var isShowingKeyboard = false

    var body: some View {
        Form {
            Picker("Idioma", selection: $appLanguage) {
                Text("Português (Brasil)").tag("pt-BR")
                Text("English").tag("en")
            }
            Picker("Tema", selection: $theme) {
                ForEach(ReadingTheme.allCases, id: \.rawValue) { item in
                    Text(LocalizedStringKey(item.label)).tag(item.rawValue)
                }
            }
            Button("Configurar teclas…") { isShowingKeyboard = true }
            Button("Registrar…") { isShowingRegistration = true }
        }
        .padding(24)
        .frame(width: 360)
        .sheet(isPresented: $isShowingRegistration) { RegistrationView() }
        .sheet(isPresented: $isShowingKeyboard) {
            VStack {
                KeyboardPreferencesView()
                Button("Fechar") { isShowingKeyboard = false }
                    .keyboardShortcut(.cancelAction)
                    .padding(.bottom)
            }
        }
    }
}

private final class ApplicationDelegate: NSObject, NSApplicationDelegate {
    func applicationShouldTerminateAfterLastWindowClosed(_ sender: NSApplication) -> Bool {
        true
    }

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
        Text("tR")
        .font(.custom("Times New Roman", size: 180))
        .foregroundStyle(.orange)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(SplashWindowStyle())
        .accessibilityLabel("Abrindo theReader")
    }
}

private struct SplashWindowStyle: NSViewRepresentable {
    func makeNSView(context: Context) -> SplashWindowStyleView { SplashWindowStyleView() }
    func updateNSView(_ view: SplashWindowStyleView, context: Context) {}
}

private final class SplashWindowStyleView: NSView {
    private weak var styledWindow: NSWindow?
    private var originalBackground: NSColor?
    private var originalOpaque = true
    private var originalShadow = true
    private var originalTitlebarTransparent = false
    private var originalTitleVisibility: NSWindow.TitleVisibility = .visible
    private var originalFullSizeContent = false
    private var originalButtonVisibility: [NSWindow.ButtonType: Bool] = [:]

    override func viewDidMoveToWindow() {
        super.viewDidMoveToWindow()
        restoreWindow()
        guard let window else { return }
        styledWindow = window
        originalBackground = window.backgroundColor
        originalOpaque = window.isOpaque
        originalShadow = window.hasShadow
        originalTitlebarTransparent = window.titlebarAppearsTransparent
        originalTitleVisibility = window.titleVisibility
        originalFullSizeContent = window.styleMask.contains(.fullSizeContentView)
        for type in [NSWindow.ButtonType.closeButton, .miniaturizeButton, .zoomButton] {
            if let button = window.standardWindowButton(type) {
                originalButtonVisibility[type] = button.isHidden
                button.isHidden = true
            }
        }
        window.isOpaque = false
        window.backgroundColor = .clear
        window.hasShadow = false
        window.styleMask.insert(.fullSizeContentView)
        window.titlebarAppearsTransparent = true
        window.titleVisibility = .hidden
    }

    private func restoreWindow() {
        guard let window = styledWindow else { return }
        window.backgroundColor = originalBackground
        window.isOpaque = originalOpaque
        window.hasShadow = originalShadow
        window.titlebarAppearsTransparent = originalTitlebarTransparent
        window.titleVisibility = originalTitleVisibility
        if !originalFullSizeContent { window.styleMask.remove(.fullSizeContentView) }
        for (type, isHidden) in originalButtonVisibility {
            window.standardWindowButton(type)?.isHidden = isHidden
        }
        originalButtonVisibility.removeAll()
        styledWindow = nil
    }
}

private struct WelcomeView: View {
    let openBook: () -> Void
    let openHelp: () -> Void
    let update: AvailableUpdate?

    var body: some View {
        VStack(spacing: 0) {
            Spacer()
            VStack(spacing: 18) {
                Text("theReader")
                    .font(.system(size: 38, weight: .regular, design: .serif))
                    .accessibilityAddTraits(.isHeader)
                Text(verbatim: "An Intelliurb App designed by Carlos A. Quintella")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                Text("Seu espaço de leitura.")
                    .font(.title3)
                    .foregroundStyle(.secondary)
                Button("Abrir livro…", action: openBook)
                    .controlSize(.large)
                    .padding(.top, 8)
                if let update {
                    Link(destination: update.releaseURL) {
                        HStack(spacing: 4) {
                            Text("Nova versão disponível:")
                            Text(verbatim: update.version)
                        }
                    }
                    .font(.callout)
                }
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
