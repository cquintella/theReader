import AppKit
import Foundation
import WebKit

struct Marking: Identifiable, Equatable {
    let id: String
    let section: String
    let start: Int
    let end: Int
    let quote: String
    var note: String
    var kind: String
}

@MainActor
final class MarkingController: ObservableObject {
    @Published var items: [Marking] = []
    @Published var error: String?
    weak var webView: WKWebView?
    private var bookHash = ""
    private var section = ""
    private var pendingReveal: Marking?
    private var noteSelection: (selection: TextSelection, section: String)?

    func configure(bookHash: String, section: String) {
        self.bookHash = bookHash
        self.section = section
        refresh()
    }

    func setSection(_ section: String) {
        self.section = section
    }

    func documentDidLoad() {
        drawHighlights()
        if let item = pendingReveal, item.section == section {
            pendingReveal = nil
            revealInDocument(item)
        }
    }

    func reveal(_ item: Marking) {
        if item.section == section {
            revealInDocument(item)
        } else {
            pendingReveal = item
        }
    }

    func refresh() {
        do {
            let result = try command(["list", bookHash])
            items = result.split(separator: "\n").compactMap { line in
                let parts = line.split(separator: "\t", omittingEmptySubsequences: false)
                guard parts.count == 7, let id = decode(parts[0]), let section = decode(parts[1]),
                      let start = Int(parts[2]), let end = Int(parts[3]),
                      let quote = decode(parts[4]), let note = decode(parts[5]) else { return nil }
                return Marking(id: id, section: section, start: start, end: end, quote: quote, note: note, kind: String(parts[6]))
            }
            drawHighlights()
        } catch { self.error = error.localizedDescription }
    }

    func addSelection(kind: String, note: String = "") {
        captureSelection { [weak self] selection in
            guard let self else { return }
            self.saveSelection(selection, section: self.section, kind: kind, note: note)
        }
    }

    func beginNote(_ onReady: @escaping () -> Void) {
        captureSelection { [weak self] selection in
            guard let self else { return }
            self.noteSelection = (selection, self.section)
            onReady()
        }
    }

    func saveNote(_ note: String) {
        guard let pending = noteSelection else {
            error = localized("Selecione um trecho do livro antes de criar a anotação.")
            return
        }
        guard note.utf8.count <= 8192 else {
            error = localized("A anotação excede o limite de 8 KiB.")
            return
        }
        noteSelection = nil
        saveSelection(pending.selection, section: pending.section, kind: "note", note: note)
    }

    func cancelNote() { noteSelection = nil }

    private func captureSelection(_ onReady: @escaping (TextSelection) -> Void) {
        guard let webView else { return }
        let script = """
        (() => {
          const selection = window.getSelection();
          if (!selection || selection.rangeCount === 0 || selection.isCollapsed) return null;
          const range = selection.getRangeAt(0);
          if (!document.body.contains(range.commonAncestorContainer)) return null;
          const before = document.createRange(); before.selectNodeContents(document.body);
          before.setEnd(range.startContainer, range.startOffset);
          return JSON.stringify({ start: before.toString().length, end: before.toString().length + range.toString().length, quote: range.toString() });
        })()
        """
        webView.evaluateJavaScript(script) { [weak self] value, error in
            guard let self else { return }
            guard error == nil, let json = value as? String, let data = json.data(using: .utf8),
                  let selection = try? JSONDecoder().decode(TextSelection.self, from: data),
                  !selection.quote.isEmpty else {
                self.error = localized("Selecione um trecho do livro antes de criar a marcação.")
                return
            }
            guard selection.quote.utf8.count <= 8192 else {
                self.error = localized("O trecho selecionado excede o limite de 8 KiB.")
                return
            }
            onReady(selection)
        }
    }

    private func saveSelection(_ selection: TextSelection, section: String, kind: String, note: String) {
        let item = Marking(id: UUID().uuidString, section: section, start: selection.start, end: selection.end, quote: selection.quote, note: note, kind: kind)
        save(item)
    }

    func save(_ item: Marking) {
        do {
            let fields = [encode(item.id), encode(item.section), String(item.start), String(item.end), encode(item.quote), encode(item.note), encode(item.kind)]
            _ = try command(["save-stdin", bookHash], input: fields.joined(separator: "\n"))
            refresh()
        } catch { self.error = error.localizedDescription }
    }

    func delete(_ item: Marking) {
        do { _ = try command(["delete", bookHash, item.id]); refresh() }
        catch { self.error = error.localizedDescription }
    }

    private func drawHighlights() {
        guard let webView else { return }
        let visible = items.filter { $0.section == section && $0.kind != "bookmark" }
            .map { ["start": $0.start, "end": $0.end, "quote": $0.quote] as [String: Any] }
        guard let data = try? JSONSerialization.data(withJSONObject: visible),
              let payload = String(data: data, encoding: .utf8) else { return }
        let script = """
        (() => {
          document.querySelectorAll('mark[data-thereader]').forEach(mark => {
            const parent = mark.parentNode; while (mark.firstChild) parent.insertBefore(mark.firstChild, mark); parent.removeChild(mark); parent.normalize();
          });
          const entries = \(payload).sort((a, b) => b.start - a.start);
          for (const item of entries) {
            const walker = document.createTreeWalker(document.body, NodeFilter.SHOW_TEXT);
            let node, offset = 0, nodes = [];
            while ((node = walker.nextNode())) { const end = offset + node.length; if (end > item.start && offset < item.end) nodes.push({node, start: Math.max(0, item.start - offset), end: Math.min(node.length, item.end - offset)}); offset = end; }
            if (nodes.map(n => n.node.data.slice(n.start, n.end)).join('') !== item.quote) continue;
            for (const part of nodes.reverse()) {
              const range = document.createRange(); range.setStart(part.node, part.start); range.setEnd(part.node, part.end);
              const mark = document.createElement('mark'); mark.setAttribute('data-thereader', ''); range.surroundContents(mark);
            }
          }
        })()
        """
        webView.evaluateJavaScript(script, completionHandler: nil)
    }

    private func revealInDocument(_ item: Marking) {
        guard let webView else { return }
        let data = try? JSONSerialization.data(withJSONObject: ["start": item.start, "end": item.end, "quote": item.quote] as [String: Any])
        guard let data, let payload = String(data: data, encoding: .utf8) else { return }
        let script = """
        (() => {
          const item = \(payload), walker = document.createTreeWalker(document.body, NodeFilter.SHOW_TEXT);
          let node, offset = 0, first = null, last = null;
          while ((node = walker.nextNode())) { const end = offset + node.length;
            if (!first && item.start >= offset && item.start < end) first = [node, item.start - offset];
            if (item.end > offset && item.end <= end) { last = [node, item.end - offset]; break; } offset = end;
          }
          if (!first || !last) return false;
          const range = document.createRange(); range.setStart(first[0], first[1]); range.setEnd(last[0], last[1]);
          if (range.toString() !== item.quote) return false;
          window.getSelection().removeAllRanges(); window.getSelection().addRange(range);
          const rect = range.getBoundingClientRect();
          window.scrollTo(Math.floor((rect.left + window.scrollX) / window.innerWidth) * window.innerWidth, 0); return true;
        })()
        """
        webView.evaluateJavaScript(script) { [weak self] value, error in
            if error != nil || value as? Bool != true { self?.error = localized("Não foi possível localizar o trecho desta marcação.") }
        }
    }

    private func command(_ arguments: [String], input: String? = nil) throws -> String {
        let source = URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent().deletingLastPathComponent().deletingLastPathComponent()
        let bundled = Bundle.main.bundleURL.appendingPathComponent("Contents/MacOS/thereader-import")
        let executable = FileManager.default.isExecutableFile(atPath: bundled.path) ? bundled : source.appendingPathComponent("core/target/debug/thereader-import")
        let support = try FileManager.default.url(for: .applicationSupportDirectory, in: .userDomainMask, appropriateFor: nil, create: true).appendingPathComponent("TheReader", isDirectory: true)
        try FileManager.default.createDirectory(at: support, withIntermediateDirectories: true)
        let process = Process()
        process.executableURL = executable
        process.arguments = ["markings", support.appendingPathComponent("markings.sqlite").path] + arguments
        let output = Pipe()
        process.standardOutput = output
        let errors = Pipe()
        process.standardError = errors
        let inputPipe = Pipe()
        if input != nil { process.standardInput = inputPipe }
        try process.run()
        if let input {
            try inputPipe.fileHandleForWriting.write(contentsOf: Data(input.utf8))
            try inputPipe.fileHandleForWriting.close()
        }
        let data = output.fileHandleForReading.readDataToEndOfFile()
        let errorData = errors.fileHandleForReading.readDataToEndOfFile()
        process.waitUntilExit()
        guard process.terminationStatus == 0 else {
            throw NSError(domain: "TheReader", code: Int(process.terminationStatus), userInfo: [NSLocalizedDescriptionKey: String(decoding: errorData, as: UTF8.self)])
        }
        return String(decoding: data, as: UTF8.self)
    }

    private func encode(_ value: String) -> String {
        value.utf8.map { String(format: "%02x", $0) }.joined()
    }

    private func decode(_ value: Substring) -> String? {
        guard value.count.isMultiple(of: 2) else { return nil }
        var bytes: [UInt8] = []
        var cursor = value.startIndex
        while cursor < value.endIndex {
            let end = value.index(cursor, offsetBy: 2)
            guard let byte = UInt8(value[cursor..<end], radix: 16) else { return nil }
            bytes.append(byte)
            cursor = end
        }
        return String(bytes: bytes, encoding: .utf8)
    }
}

private struct TextSelection: Decodable {
    let start: Int
    let end: Int
    let quote: String
}
