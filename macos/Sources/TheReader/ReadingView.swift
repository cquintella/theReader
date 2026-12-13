import AppKit
import CryptoKit
import SwiftUI
import WebKit

struct PreparedBook: Sendable {
    let root: URL
    let title: String
    let sections: [String]
    let navigation: [NavigationEntry]
    let hash: String
}

struct NavigationEntry: Sendable, Identifiable {
    let id: Int
    let depth: Int
    let label: String
    let path: String
}

enum BookLoadingError: LocalizedError {
    case missingHelper
    case missingCalibre
    case conversionFailed
    case importFailed(String)
    case emptyBook

    var errorDescription: String? {
        switch self {
        case .missingHelper: localized("Compile o núcleo Rust antes de abrir um livro.")
        case .missingCalibre: localized("O Calibre não foi encontrado em Aplicativos.")
        case .conversionFailed: localized("O Calibre não conseguiu converter o livro. O arquivo pode estar protegido por DRM, corrompido ou ser incompatível.")
        case .importFailed(let message): "\(localized("Não foi possível abrir o EPUB")): \(message)"
        case .emptyBook: localized("O livro não contém seções de leitura disponíveis.")
        }
    }
}

enum BookLoader {
    static func load(_ input: URL) throws -> PreparedBook {
        let handle = try FileHandle(forReadingFrom: input)
        defer { try? handle.close() }
        var hasher = SHA256()
        while let chunk = try handle.read(upToCount: 1024 * 1024), !chunk.isEmpty {
            hasher.update(data: chunk)
        }
        let hash = hasher.finalize().map { String(format: "%02x", $0) }.joined()
        let sourceDirectory = URL(fileURLWithPath: #filePath).deletingLastPathComponent()
            .deletingLastPathComponent().deletingLastPathComponent().deletingLastPathComponent()
        let bundledHelper = Bundle.main.bundleURL.appendingPathComponent("Contents/MacOS/thereader-import")
        let helper = FileManager.default.isExecutableFile(atPath: bundledHelper.path)
            ? bundledHelper : sourceDirectory.appendingPathComponent("core/target/debug/thereader-import")
        guard FileManager.default.isExecutableFile(atPath: helper.path) else { throw BookLoadingError.missingHelper }
        let root = FileManager.default.temporaryDirectory.appendingPathComponent("TheReader-\(UUID().uuidString)")
        let resources = root.appendingPathComponent("resources")
        try FileManager.default.createDirectory(at: resources, withIntermediateDirectories: true)
        do {
            var epub = input
            if ["mobi", "azw3", "azw4"].contains(input.pathExtension.lowercased()) {
                let calibre = URL(fileURLWithPath: "/Applications/calibre.app/Contents/MacOS/ebook-convert")
                guard FileManager.default.isExecutableFile(atPath: calibre.path) else { throw BookLoadingError.missingCalibre }
                epub = root.appendingPathComponent("converted.epub")
                let status = try run(calibre, arguments: [input.path, epub.path], output: root.appendingPathComponent("conversion.log"))
                guard status == 0 else { throw BookLoadingError.conversionFailed }
            }
            let output = root.appendingPathComponent("manifest.txt")
            let status = try run(helper, arguments: [epub.path, resources.path], output: output)
            guard status == 0 else {
                let error = (try? String(contentsOf: output, encoding: .utf8)) ?? "Erro desconhecido"
                throw BookLoadingError.importFailed(error)
            }
            let lines = try String(contentsOf: output, encoding: .utf8).split(separator: "\n")
            var title = input.deletingPathExtension().lastPathComponent
            var sections: [String] = []
            var navigation: [NavigationEntry] = []
            for line in lines {
                let parts = line.split(separator: "\t", omittingEmptySubsequences: false)
                if parts.count == 4, parts[0] == "NAV", let depth = Int(parts[1]),
                   let label = decodeHex(String(parts[2])), let path = decodeHex(String(parts[3])) {
                    navigation.append(NavigationEntry(id: navigation.count, depth: depth, label: label, path: path))
                    continue
                }
                guard parts.count == 2, let value = decodeHex(String(parts[1])) else { continue }
                if parts[0] == "TITLE", !value.isEmpty { title = value }
                if parts[0] == "SECTION" { sections.append(value) }
            }
            guard !sections.isEmpty else { throw BookLoadingError.emptyBook }
            return PreparedBook(root: root, title: title, sections: sections, navigation: navigation, hash: hash)
        } catch {
            try? FileManager.default.removeItem(at: root)
            throw error
        }
    }

    private static func run(_ executable: URL, arguments: [String], output: URL) throws -> Int32 {
        FileManager.default.createFile(atPath: output.path, contents: nil)
        let handle = try FileHandle(forWritingTo: output)
        defer { try? handle.close() }
        let process = Process()
        process.executableURL = executable
        process.arguments = arguments
        process.standardOutput = handle
        process.standardError = handle
        try process.run()
        process.waitUntilExit()
        return process.terminationStatus
    }

    private static func decodeHex(_ value: String) -> String? {
        guard value.count.isMultiple(of: 2) else { return nil }
        var bytes: [UInt8] = []
        var index = value.startIndex
        while index < value.endIndex {
            let end = value.index(index, offsetBy: 2)
            guard let byte = UInt8(value[index..<end], radix: 16) else { return nil }
            bytes.append(byte)
            index = end
        }
        return String(bytes: bytes, encoding: .utf8)
    }
}

private enum SidebarTab: String, CaseIterable {
    case contents, bookmarks, highlights, notes

    var title: LocalizedStringKey {
        switch self {
        case .contents: "Índice"
        case .bookmarks: "Marcadores"
        case .highlights: "Destaques"
        case .notes: "Anotações"
        }
    }
}

struct ReadingView: View {
    let book: PreparedBook
    @StateObject private var markings = MarkingController()
    @State private var currentSection = 0
    @State private var isIndexVisible = false
    @State private var sidebarTab: SidebarTab = .contents
    @State private var isSelectingMarkings = false
    @State private var selectedMarkingIDs: Set<String> = []
    @State private var isConfirmingDeletion = false
    @State private var isAddingNote = false
    @State private var editingMarking: Marking?
    @State private var noteDraft = ""
    @State private var openSectionAtEnd = false
    @State private var currentPage = 1
    @State private var sectionPages = 1
    @State private var isPageIndicatorVisible = false
    @State private var hidePageIndicatorTask: Task<Void, Never>?
    @State private var isMenuVisible = false
    @AppStorage("readingTheme") private var theme = ReadingTheme.light.rawValue
    @AppStorage("readingFontScale") private var fontScale = 100
    @AppStorage("readingToolbarPinned") private var isToolbarPinned = false

    private func showPageIndicator() {
        isPageIndicatorVisible = true
        hidePageIndicatorTask?.cancel()
        hidePageIndicatorTask = Task {
            do { try await Task.sleep(for: .seconds(2.5)) } catch { return }
            isPageIndicatorVisible = false
        }
    }

    var body: some View {
        ZStack(alignment: .top) {
            ZStack(alignment: .leading) {
                BookDocument(
                    root: book.root.appendingPathComponent("resources"),
                    path: book.sections[currentSection],
                    theme: ReadingTheme(rawValue: theme) ?? .light,
                    fontScale: fontScale,
                    openAtEnd: openSectionAtEnd,
                    markings: markings,
                    pageChanged: { currentPage = $0; sectionPages = $1 },
                    toggleIndex: { isIndexVisible.toggle() },
                    toggleMarkings: {
                        if isIndexVisible && sidebarTab == .bookmarks { isIndexVisible = false }
                        else { sidebarTab = .bookmarks; isIndexVisible = true }
                    },
                    addNote: { markings.beginNote { noteDraft = ""; isAddingNote = true } },
                    previousSection: { if currentSection > 0 { openSectionAtEnd = true; currentSection -= 1 } },
                    nextSection: { if currentSection + 1 < book.sections.count { openSectionAtEnd = false; currentSection += 1 } },
                    hasPreviousSection: currentSection > 0,
                    hasNextSection: currentSection + 1 < book.sections.count
                )
                if isMenuVisible || isToolbarPinned {
                    readingMenu
                        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
                }
                if isIndexVisible {
                    indexPanel
                }
            }
            .overlay(alignment: .bottom) {
                if isPageIndicatorVisible {
                    Text("Página \(currentPage) de \(sectionPages) · Seção \(currentSection + 1) de \(book.sections.count)")
                        .font(.caption)
                        .padding(.horizontal, 12).padding(.vertical, 7)
                        .background(.regularMaterial, in: Capsule())
                        .padding(.bottom, 12)
                        .allowsHitTesting(false)
                }
            }
            .onContinuousHover { phase in
                if case .active(let location) = phase {
                    showPageIndicator()
                    isMenuVisible = location.y < 120
                } else {
                    isMenuVisible = false
                }
            }
            .animation(.easeInOut(duration: 0.2), value: isIndexVisible)
        }
        .background {
            WindowThemeView(theme: ReadingTheme(rawValue: theme) ?? .light)
        }
        .onAppear { markings.configure(bookHash: book.hash, section: book.sections[currentSection]) }
        .onChange(of: currentSection) { index in markings.setSection(book.sections[index]) }
        .onChange(of: sidebarTab) { _ in
            isSelectingMarkings = false
            selectedMarkingIDs.removeAll()
        }
        .onChange(of: book.hash) { _ in
            currentSection = 0
            isSelectingMarkings = false
            selectedMarkingIDs.removeAll()
            markings.configure(bookHash: book.hash, section: book.sections[0])
        }
        .sheet(isPresented: $isAddingNote, onDismiss: { markings.cancelNote() }) {
            NoteEditor(text: $noteDraft, title: "Anotação", onSave: {
                markings.saveNote(noteDraft)
                if markings.error == nil { isAddingNote = false }
            }, onCancel: { isAddingNote = false })
        }
        .sheet(isPresented: Binding(get: { editingMarking != nil }, set: { if !$0 { editingMarking = nil } })) {
            NoteEditor(text: $noteDraft, title: "Editar anotação", onSave: {
                if var item = editingMarking { item.note = noteDraft; item.kind = "note"; markings.save(item) }
                if markings.error == nil { editingMarking = nil }
            }, onCancel: { editingMarking = nil })
        }
        .alert("Marcações", isPresented: Binding(get: { markings.error != nil }, set: { if !$0 { markings.error = nil } })) {
            Button("OK", role: .cancel) { markings.error = nil }
        } message: { Text(markings.error ?? "") }
        .confirmationDialog("Excluir marcações selecionadas?", isPresented: $isConfirmingDeletion, titleVisibility: .visible) {
            Button("Excluir selecionadas", role: .destructive) {
                for item in markings.items where selectedMarkingIDs.contains(item.id) {
                    markings.delete(item)
                    if markings.error != nil { break }
                    selectedMarkingIDs.remove(item.id)
                }
                if selectedMarkingIDs.isEmpty { isSelectingMarkings = false }
            }
            Button("Cancelar", role: .cancel) { }
        } message: {
            Text("As marcações selecionadas serão excluídas.")
        }
    }

    private var readingMenu: some View {
        VStack(spacing: 6) {
            HStack(spacing: 8) {
                Button { isIndexVisible.toggle() } label: { ReaderIcon(kind: .index) }
                    .help("Índice").accessibilityLabel("Índice")
                Button { openSectionAtEnd = false; currentSection = 0; (markings.webView as? ReadingWebView)?.goToStart() } label: { ReaderIcon(kind: .home) }
                    .help("Ir para a capa").accessibilityLabel("Ir para a capa")
                Button("≪") { (markings.webView as? ReadingWebView)?.movePages(-10) }
                    .help("Voltar dez páginas").accessibilityLabel("Voltar dez páginas")
                    .disabled(currentSection == 0 && currentPage == 1)
                Button("‹") { (markings.webView as? ReadingWebView)?.movePage(forward: false) }
                    .help("Página anterior").accessibilityLabel("Página anterior")
                    .disabled(currentSection == 0 && currentPage == 1)
                Spacer()
                Button("›") { (markings.webView as? ReadingWebView)?.movePage(forward: true) }
                    .help("Próxima página").accessibilityLabel("Próxima página")
                    .disabled(currentSection + 1 >= book.sections.count && currentPage >= sectionPages)
                Button("≫") { (markings.webView as? ReadingWebView)?.movePages(10) }
                    .help("Avançar dez páginas").accessibilityLabel("Avançar dez páginas")
                    .disabled(currentSection + 1 >= book.sections.count && currentPage >= sectionPages)
                Button("A−") { fontScale = max(70, fontScale - 10) }
                    .disabled(fontScale <= 70)
                    .help("Diminuir fonte")
                    .accessibilityLabel("Diminuir fonte")
                Button("A+") { fontScale = min(200, fontScale + 10) }
                    .disabled(fontScale >= 200)
                    .help("Aumentar fonte")
                    .accessibilityLabel("Aumentar fonte")
                Menu {
                    ForEach(ReadingTheme.allCases, id: \.rawValue) { item in
                        Button(LocalizedStringKey(item.label)) { theme = item.rawValue }
                    }
                } label: {
                    ReaderIcon(kind: .palette)
                }
                .help("Tema").accessibilityLabel("Tema")
                Button { NSApp.sendAction(Selector(("showSettingsWindow:")), to: nil, from: nil) } label: {
                    Image(systemName: "gearshape")
                }
                .help("Preferências").accessibilityLabel("Preferências")
                Button { isToolbarPinned.toggle() } label: {
                    Image(systemName: isToolbarPinned ? "pin.fill" : "pin")
                }
                .help(Text(LocalizedStringKey(isToolbarPinned ? "Desafixar barra" : "Fixar barra")))
                .accessibilityLabel(Text(LocalizedStringKey(isToolbarPinned ? "Desafixar barra" : "Fixar barra")))
                .accessibilityValue(isToolbarPinned ? Text("Ativada") : Text("Desativada"))
            }
            Text(book.title).font(.caption).lineLimit(1)
        }
        .padding(10)
        .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 12))
        .padding(8)
    }

    private var visibleMarkings: [Marking] {
        let kind: String
        switch sidebarTab {
        case .contents: return []
        case .bookmarks: kind = "bookmark"
        case .highlights: kind = "highlight"
        case .notes: kind = "note"
        }
        return markings.items.filter { $0.kind == kind }
    }

    private var indexPanel: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack {
                Text("Biblioteca de leitura").font(.headline)
                Spacer()
                if sidebarTab != .contents {
                    Button {
                        isSelectingMarkings.toggle()
                        selectedMarkingIDs.removeAll()
                    } label: { Image(systemName: isSelectingMarkings ? "xmark" : "trash") }
                    .disabled(visibleMarkings.isEmpty && !isSelectingMarkings)
                    .help(Text(LocalizedStringKey(isSelectingMarkings ? "Cancelar seleção" : "Selecionar marcações para excluir")))
                    .accessibilityLabel(Text(LocalizedStringKey(isSelectingMarkings ? "Cancelar seleção" : "Selecionar marcações para excluir")))
                }
                Button("Fechar") {
                    isIndexVisible = false
                    isSelectingMarkings = false
                    selectedMarkingIDs.removeAll()
                }
            }.padding()
            Picker("Exibir", selection: $sidebarTab) {
                ForEach(SidebarTab.allCases, id: \.self) { tab in
                    Text(tab.title).tag(tab)
                }
            }
            .pickerStyle(.segmented)
            .labelsHidden()
            .padding(.horizontal)
            .padding(.bottom, 8)
            Divider()
            if sidebarTab == .contents {
                List(book.navigation) { entry in
                    Button(entry.label) {
                        let path = entry.path.split(separator: "#", maxSplits: 1).first.map(String.init) ?? entry.path
                        if let index = book.sections.firstIndex(of: path) {
                            openSectionAtEnd = false
                            currentSection = index
                            isIndexVisible = false
                        }
                    }
                    .buttonStyle(.plain)
                    .padding(.leading, CGFloat(min(entry.depth, 8)) * 12)
                }
            } else {
                markingsList
            }
        }
        .frame(width: 380)
        .frame(maxHeight: .infinity)
        .background(.regularMaterial)
        .shadow(radius: 8)
        .transition(.move(edge: .leading))
    }

    private var markingsList: some View {
        VStack(alignment: .leading) {
            if isSelectingMarkings {
                HStack {
                    Text("Selecione as marcações para excluir.").font(.caption)
                    Spacer()
                    Button("Excluir selecionadas", role: .destructive) { isConfirmingDeletion = true }
                        .disabled(selectedMarkingIDs.isEmpty)
                }.padding(.horizontal)
            }
            List {
                ForEach(visibleMarkings) { item in
                    HStack(alignment: .top) {
                        if isSelectingMarkings {
                            Toggle(isOn: Binding(
                                get: { selectedMarkingIDs.contains(item.id) },
                                set: { selected in
                                    if selected { selectedMarkingIDs.insert(item.id) }
                                    else { selectedMarkingIDs.remove(item.id) }
                                }
                            )) { Text(item.quote).lineLimit(1) }
                            .labelsHidden()
                            .toggleStyle(.checkbox)
                            .accessibilityLabel(Text(item.quote))
                        }
                        VStack(alignment: .leading) {
                            Button(item.quote) {
                                if isSelectingMarkings {
                                    if !selectedMarkingIDs.insert(item.id).inserted { selectedMarkingIDs.remove(item.id) }
                                } else if let index = book.sections.firstIndex(of: item.section) {
                                    currentSection = index
                                    markings.reveal(item)
                                    isIndexVisible = false
                                }
                            }.buttonStyle(.plain).lineLimit(3)
                            if !item.note.isEmpty { MarkdownPreview(text: item.note).font(.caption).lineLimit(3) }
                            if !isSelectingMarkings && item.kind == "note" {
                                Button("Editar anotação") { editingMarking = item; noteDraft = item.note }.font(.caption)
                            }
                        }
                    }
                }
            }
        }
    }

}

private struct ReaderIcon: View {
    enum Kind { case index, home, palette }
    let kind: Kind

    var body: some View {
        Canvas { context, size in
            let x = size.width / 24
            let y = size.height / 24
            var path = Path()
            switch kind {
            case .index:
                for row in [5.0, 11.0, 17.0] {
                    path.move(to: CGPoint(x: 4 * x, y: row * y))
                    path.addLine(to: CGPoint(x: 20 * x, y: row * y))
                }
            case .home:
                path.move(to: CGPoint(x: 3 * x, y: 11 * y))
                path.addLine(to: CGPoint(x: 12 * x, y: 3 * y))
                path.addLine(to: CGPoint(x: 21 * x, y: 11 * y))
                path.move(to: CGPoint(x: 6 * x, y: 9 * y))
                path.addLine(to: CGPoint(x: 6 * x, y: 20 * y))
                path.addLine(to: CGPoint(x: 18 * x, y: 20 * y))
                path.addLine(to: CGPoint(x: 18 * x, y: 9 * y))
            case .palette:
                path.addEllipse(in: CGRect(x: 3 * x, y: 3 * y, width: 18 * x, height: 18 * y))
                for point in [(8.0, 8.0), (15.0, 7.0), (18.0, 13.0), (9.0, 16.0)] {
                    path.addEllipse(in: CGRect(x: point.0 * x, y: point.1 * y, width: 2 * x, height: 2 * y))
                }
            }
            context.stroke(path, with: .foreground, style: StrokeStyle(lineWidth: 1.6, lineCap: .round, lineJoin: .round))
        }
        .frame(width: 20, height: 20)
        .accessibilityHidden(true)
    }
}

private struct NoteEditor: View {
    @Binding var text: String
    let title: String
    let onSave: () -> Void
    let onCancel: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(LocalizedStringKey(title)).font(.headline)
            TextEditor(text: $text)
                .font(.body)
                .frame(minWidth: 440, minHeight: 176)
                .border(.secondary.opacity(0.35))
                .accessibilityLabel("Texto da anotação")
            Text("Prévia").font(.subheadline)
            ScrollView {
                MarkdownPreview(text: text)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .textSelection(.enabled)
                    .padding(8)
            }
            .frame(minHeight: 120, maxHeight: 200)
            .border(.secondary.opacity(0.35))
            .accessibilityLabel("Prévia da anotação")
            HStack {
                Spacer()
                Button("Cancelar", action: onCancel).keyboardShortcut(.cancelAction)
                Button("Salvar", action: onSave).keyboardShortcut(.defaultAction)
            }
        }
        .padding(20)
    }
}

private struct MarkdownPreview: View {
    let text: String

    var body: some View {
        if let rendered = try? AttributedString(markdown: text, options: .init(interpretedSyntax: .full)) {
            Text(rendered)
        } else {
            Text(text)
        }
    }
}

private enum ReadingTheme: String, CaseIterable {
    case light, dark, sepia, console

    var label: String {
        switch self {
        case .light: "Claro"
        case .dark: "Escuro"
        case .sepia: "Sépia"
        case .console: "Console"
        }
    }

    var colors: (background: String, foreground: String) {
        switch self {
        case .light: ("#ffffff", "#171717")
        case .dark: ("#181818", "#eeeeee")
        case .sepia: ("#f4ecd8", "#403528")
        case .console: ("#000000", "#53e06d")
        }
    }

    var windowColor: NSColor {
        switch self {
        case .light: NSColor(srgbRed: 1, green: 1, blue: 1, alpha: 1)
        case .dark: NSColor(srgbRed: 24 / 255, green: 24 / 255, blue: 24 / 255, alpha: 1)
        case .sepia: NSColor(srgbRed: 244 / 255, green: 236 / 255, blue: 216 / 255, alpha: 1)
        case .console: NSColor(srgbRed: 0, green: 0, blue: 0, alpha: 1)
        }
    }

    var appearance: NSAppearance.Name {
        switch self {
        case .light, .sepia: .aqua
        case .dark, .console: .darkAqua
        }
    }
}

private struct WindowThemeView: NSViewRepresentable {
    let theme: ReadingTheme

    func makeNSView(context: Context) -> WindowThemeAdapter {
        WindowThemeAdapter()
    }

    func updateNSView(_ view: WindowThemeAdapter, context: Context) {
        view.theme = theme
    }
}

private final class WindowThemeAdapter: NSView {
    var theme: ReadingTheme = .light { didSet { applyTheme() } }

    override func viewDidMoveToWindow() {
        super.viewDidMoveToWindow()
        applyTheme()
    }

    private func applyTheme() {
        guard let window else { return }
        window.styleMask.insert(.fullSizeContentView)
        window.titlebarAppearsTransparent = true
        window.backgroundColor = theme.windowColor
        window.appearance = NSAppearance(named: theme.appearance)
    }
}

private struct BookDocument: NSViewRepresentable {
    let root: URL
    let path: String
    let theme: ReadingTheme
    let fontScale: Int
    let openAtEnd: Bool
    @ObservedObject var markings: MarkingController
    let pageChanged: (Int, Int) -> Void
    let toggleIndex: () -> Void
    let toggleMarkings: () -> Void
    let addNote: () -> Void
    let previousSection: () -> Void
    let nextSection: () -> Void
    let hasPreviousSection: Bool
    let hasNextSection: Bool

    func makeNSView(context: Context) -> ReadingWebView {
        let configuration = WKWebViewConfiguration()
        configuration.defaultWebpagePreferences.allowsContentJavaScript = false
        let view = ReadingWebView(frame: .zero, configuration: configuration)
        view.navigationDelegate = view
        markings.webView = view
        view.markings = markings
        return view
    }

    func updateNSView(_ view: ReadingWebView, context: Context) {
        view.toggleIndex = toggleIndex
        view.toggleMarkings = toggleMarkings
        view.addNote = addNote
        view.previousSection = previousSection
        view.nextSection = nextSection
        view.hasPreviousSection = hasPreviousSection
        view.hasNextSection = hasNextSection
        view.pageChanged = pageChanged
        view.theme = theme
        view.fontScale = min(200, max(70, fontScale))
        let file = root.appendingPathComponent(path)
        if view.url != file {
            view.scrollToEndOnLoad = openAtEnd
            view.loadFileURL(file, allowingReadAccessTo: root)
        }
    }
}

private final class ReadingWebView: WKWebView, WKNavigationDelegate {
    var toggleIndex: (() -> Void)?
    var toggleMarkings: (() -> Void)?
    var addNote: (() -> Void)?
    var previousSection: (() -> Void)?
    var nextSection: (() -> Void)?
    var hasPreviousSection = false
    var hasNextSection = false
    private var pendingPages = 0
    var pageChanged: ((Int, Int) -> Void)?
    var scrollToEndOnLoad = false
    weak var markings: MarkingController?
    var theme: ReadingTheme = .light {
        didSet { if theme != oldValue { applyTheme { self.updatePageInfo() } } }
    }
    var fontScale = 100 {
        didSet { if fontScale != oldValue { applyFontScale() } }
    }
    private var keyMonitor: Any?
    private var contextText = ""
    private var contextPoint = NSPoint.zero

    override func rightMouseDown(with event: NSEvent) {
        let point = convert(event.locationInWindow, from: nil)
        let y = isFlipped ? point.y : bounds.height - point.y
        let script = """
        (() => {
          const x = \(Double(point.x)), y = \(Double(y));
          const selection = window.getSelection();
          if (selection && !selection.isCollapsed && selection.rangeCount > 0) {
            const hit = Array.from(selection.getRangeAt(0).getClientRects()).some(r => x >= r.left && x <= r.right && y >= r.top && y <= r.bottom);
            if (hit) return selection.toString();
          }
          const range = document.caretRangeFromPoint(x, y);
          if (!range || !selection || range.startContainer.nodeType !== Node.TEXT_NODE) return '';
          const text = range.startContainer.textContent, position = range.startOffset;
          let segmenter;
          try { segmenter = new Intl.Segmenter(document.documentElement.lang || undefined, {granularity: 'word'}); }
          catch (_) { segmenter = new Intl.Segmenter(undefined, {granularity: 'word'}); }
          const segments = segmenter.segment(text);
          for (const word of segments) {
            if (word.isWordLike && position >= word.index && position <= word.index + word.segment.length) {
              range.setStart(range.startContainer, word.index); range.setEnd(range.startContainer, word.index + word.segment.length);
              selection.removeAllRanges(); selection.addRange(range); return word.segment;
            }
          }
          return '';
        })()
        """
        evaluateJavaScript(script) { [weak self] value, _ in
            guard let self, let text = value as? String, !text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else { return }
            self.contextText = text
            self.contextPoint = point
            let menu = NSMenu()
            self.addContextItem(to: menu, title: "Consultar dicionário do computador", action: #selector(self.lookupLocal), enabled: true)
            self.addContextItem(to: menu, title: "Consultar dicionário web", action: #selector(self.lookupWeb), enabled: true)
            menu.addItem(.separator())
            self.addContextItem(to: menu, title: "Incluir marcador", action: #selector(self.createBookmark), enabled: true)
            self.addContextItem(to: menu, title: "Destacar", action: #selector(self.createHighlight), enabled: true)
            self.addContextItem(to: menu, title: "Incluir anotação", action: #selector(self.createNote), enabled: true)
            menu.popUp(positioning: nil, at: point, in: self)
        }
    }

    private func addContextItem(to menu: NSMenu, title: String, action: Selector, enabled: Bool) {
        let item = NSMenuItem(title: localized(title), action: action, keyEquivalent: "")
        item.target = self
        item.isEnabled = enabled
        menu.addItem(item)
    }

    @objc private func lookupLocal() {
        showDefinition(for: NSAttributedString(string: contextText), at: contextPoint)
    }

    @objc private func lookupWeb() {
        let language = UserDefaults.standard.string(forKey: "appLanguage") == "en" ? "en" : "pt"
        var components = URLComponents()
        components.scheme = "https"
        components.host = "\(language).wiktionary.org"
        components.path = "/w/index.php"
        components.queryItems = [URLQueryItem(name: "search", value: contextText)]
        if let url = components.url { NSWorkspace.shared.open(url) }
    }

    @objc private func createBookmark() { markings?.addSelection(kind: "bookmark") }
    @objc private func createHighlight() { markings?.addSelection(kind: "highlight") }
    @objc private func createNote() { addNote?() }

    override func setFrameSize(_ newSize: NSSize) {
        super.setFrameSize(newSize)
        if url != nil { updatePageInfo() }
    }

    func webView(_ webView: WKWebView, didFinish navigation: WKNavigation!) {
        applyTheme { self.applyFontScale() }
        markings?.documentDidLoad()
    }

    private func applyFontScale() {
        let script = """
        (() => {
          if (!document.body) return;
          const previous = window.__thereaderFontScale || 1;
          const factor = \(Double(fontScale) / 100.0);
          const baseline = window.__thereaderFontBaseline || (window.__thereaderFontBaseline = new WeakMap());
          let anchor = null;
          const walker = document.createTreeWalker(document.body, NodeFilter.SHOW_TEXT);
          let node;
          while ((node = walker.nextNode())) {
            if (!node.textContent.trim()) continue;
            const range = document.createRange(); range.selectNodeContents(node);
            const visible = Array.from(range.getClientRects()).find(rect => rect.right > 0 && rect.left < window.innerWidth && rect.bottom > 0 && rect.top < window.innerHeight);
            if (visible) { anchor = node; break; }
          }
          const elements = [document.body, ...document.body.querySelectorAll('*')].filter(element => !['SCRIPT', 'STYLE'].includes(element.tagName) && !(element instanceof SVGElement));
          const sizes = elements.map(element => {
            let base = baseline.get(element);
            if (base === undefined) { base = parseFloat(getComputedStyle(element).fontSize) / previous; baseline.set(element, base); }
            return base;
          });
          elements.forEach((element, index) => { if (Number.isFinite(sizes[index])) element.style.setProperty('font-size', `${sizes[index] * factor}px`, 'important'); });
          window.__thereaderFontScale = factor;
          if (anchor && !\(scrollToEndOnLoad ? "true" : "false")) {
            const range = document.createRange(); range.selectNodeContents(anchor);
            const rect = range.getBoundingClientRect();
            window.scrollTo(Math.max(0, Math.floor((rect.left + window.scrollX) / window.innerWidth) * window.innerWidth), 0);
          }
        })()
        """
        evaluateJavaScript(script) { [weak self] _, _ in
            guard let self else { return }
            if self.scrollToEndOnLoad {
                self.scrollToEndOnLoad = false
                self.evaluateJavaScript("window.scrollTo(document.documentElement.scrollWidth, 0)") { _, _ in
                    self.updatePageInfo()
                    self.resumePageJump()
                }
            } else {
                self.updatePageInfo()
                self.resumePageJump()
            }
        }
    }

    private func applyTheme(completion: (() -> Void)? = nil) {
        let colors = theme.colors
        let css = """
        html { height: 100%; overflow: hidden; }
        body { box-sizing: border-box !important; height: 100vh !important; width: 100vw !important; margin: 0 !important; padding: 2rem !important; column-width: calc(100vw - 4rem) !important; column-gap: 4rem !important; column-fill: auto !important; }
        html, body { background: \(colors.background) !important; color: \(colors.foreground) !important; }
        body :is(p, div, span, h1, h2, h3, h4, h5, h6, li, blockquote, td, th, pre, code) { color: \(colors.foreground) !important; background-color: transparent !important; }
        img { max-width: 100% !important; max-height: calc(100vh - 4rem) !important; width: auto !important; height: auto !important; object-fit: contain !important; }
        svg { max-width: 100%; height: auto; }
        """
        let script = """
        (() => {
          let style = document.getElementById('thereader-theme');
          if (!style) { style = document.createElement('style'); style.id = 'thereader-theme'; document.head.appendChild(style); }
          style.textContent = `\(css)`;
        })()
        """
        evaluateJavaScript(script) { _, _ in completion?() }
    }

    override func viewDidMoveToWindow() {
        super.viewDidMoveToWindow()
        if let keyMonitor { NSEvent.removeMonitor(keyMonitor); self.keyMonitor = nil }
        guard window != nil else { return }
        keyMonitor = NSEvent.addLocalMonitorForEvents(matching: .keyDown) { [weak self] event in
            guard let self, event.window === self.window else { return event }
            if event.window?.firstResponder is NSTextView { return event }
            let modifiers = event.modifierFlags.intersection([.command, .control, .option, .shift])
            if modifiers == [.command, .shift] {
                switch event.charactersIgnoringModifiers?.lowercased() {
                case "b": self.createBookmark()
                case "h": self.createHighlight()
                case "n": self.createNote()
                case "m": self.toggleMarkings?()
                default: return event
                }
                return nil
            }
            guard modifiers.isEmpty else { return event }
            switch event.keyCode {
            case 48:
                self.toggleIndex?()
            case 123:
                self.movePage(forward: false)
            case 124:
                self.movePage(forward: true)
            case 126:
                self.evaluateJavaScript("window.scrollTo(0, 0)") { _, _ in self.updatePageInfo() }
            case 125:
                self.evaluateJavaScript("window.scrollTo(document.documentElement.scrollWidth, 0)") { _, _ in self.updatePageInfo() }
            default:
                return event
            }
            return nil
        }
    }

    func goToStart() {
        pendingPages = 0
        evaluateJavaScript("window.scrollTo(0, 0)") { [weak self] _, _ in self?.updatePageInfo() }
    }

    func movePage(forward: Bool) { movePages(forward ? 1 : -1) }

    func movePages(_ count: Int) {
        guard count != 0 else { return }
        let script = """
        (() => {
          const width = window.innerWidth;
          const pages = Math.max(1, Math.ceil((document.documentElement.scrollWidth - 1) / width));
          const current = Math.max(0, Math.min(pages - 1, Math.round(window.scrollX / width)));
          const target = Math.max(0, Math.min(pages - 1, current + \(count)));
          window.scrollTo(target * width, 0);
          return \(count) - (target - current);
        })()
        """
        evaluateJavaScript(script) { [weak self] result, _ in
            guard let self else { return }
            self.updatePageInfo()
            guard let remaining = result as? Int, remaining != 0 else { return }
            if remaining > 0 && self.hasNextSection {
                self.pendingPages = remaining - 1
                self.nextSection?()
            } else if remaining < 0 && self.hasPreviousSection {
                self.pendingPages = remaining + 1
                self.previousSection?()
            }
        }
    }

    private func resumePageJump() {
        let remaining = pendingPages
        pendingPages = 0
        if remaining != 0 { movePages(remaining) }
    }

    private func updatePageInfo() {
        let script = "[Math.floor((window.scrollX + 1) / window.innerWidth) + 1, Math.max(1, Math.ceil((document.documentElement.scrollWidth - 1) / window.innerWidth))]"
        evaluateJavaScript(script) { [weak self] result, _ in
            guard let values = result as? [Int], values.count == 2 else { return }
            self?.pageChanged?(values[0], values[1])
        }
    }
}
