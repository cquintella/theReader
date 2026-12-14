import AppKit
import SwiftUI

enum ReadingAction: String, CaseIterable, Identifiable {
    case previousPage, nextPage, sectionStart, sectionEnd, contents
    case bookmark, highlight, note, markings

    var id: String { rawValue }
    var storageKey: String { "readingShortcut." + rawValue }

    var label: LocalizedStringKey {
        switch self {
        case .previousPage: "Página anterior"
        case .nextPage: "Próxima página"
        case .sectionStart: "Início da seção"
        case .sectionEnd: "Fim da seção"
        case .contents: "Índice"
        case .bookmark: "Incluir marcador"
        case .highlight: "Destacar"
        case .note: "Incluir anotação"
        case .markings: "Ver marcações"
        }
    }

    var defaultKey: String {
        switch self {
        case .previousPage: "left"
        case .nextPage: "right"
        case .sectionStart: "up"
        case .sectionEnd: "down"
        case .contents: "tab"
        case .bookmark: "cmd-shift-b"
        case .highlight: "cmd-shift-h"
        case .note: "cmd-shift-n"
        case .markings: "cmd-shift-m"
        }
    }
}

enum ReadingShortcuts {
    static let letters = Array("abcdefghijklmnopqrstuvwxyz").map(String.init)
    static let options = ["left", "right", "up", "down", "tab"] + letters + letters.map { "cmd-shift-" + $0 }

    static func value(for action: ReadingAction) -> String {
        let saved = UserDefaults.standard.string(forKey: action.storageKey)
        return saved.flatMap { options.contains($0) ? $0 : nil } ?? action.defaultKey
    }

    static func display(_ key: String) -> String {
        switch key {
        case "left": "←"
        case "right": "→"
        case "up": "↑"
        case "down": "↓"
        case "tab": "Tab"
        default:
            key.hasPrefix("cmd-shift-") ? "⌘⇧" + String(key.suffix(1)).uppercased() : key.uppercased()
        }
    }

    static func key(for event: NSEvent) -> String? {
        let modifiers = event.modifierFlags.intersection([.command, .control, .option, .shift])
        if modifiers.isEmpty {
            switch event.keyCode {
            case 123: return "left"
            case 124: return "right"
            case 126: return "up"
            case 125: return "down"
            case 48: return "tab"
            default: break
            }
        }
        guard let character = event.charactersIgnoringModifiers?.lowercased(), letters.contains(character) else { return nil }
        if modifiers.isEmpty { return character }
        if modifiers == [.command, .shift] { return "cmd-shift-" + character }
        return nil
    }

    static func action(for event: NSEvent) -> ReadingAction? {
        guard let key = key(for: event) else { return nil }
        return ReadingAction.allCases.first { value(for: $0) == key }
    }
}

struct KeyboardPreferencesView: View {
    @State private var bindings = Dictionary(uniqueKeysWithValues: ReadingAction.allCases.map { ($0, ReadingShortcuts.value(for: $0)) })

    private func set(_ key: String, for action: ReadingAction) {
        let oldKey = bindings[action] ?? action.defaultKey
        if let other = ReadingAction.allCases.first(where: { $0 != action && bindings[$0] == key }) {
            bindings[other] = oldKey
            UserDefaults.standard.set(oldKey, forKey: other.storageKey)
        }
        bindings[action] = key
        UserDefaults.standard.set(key, forKey: action.storageKey)
    }

    private func applyPreset(vim: Bool) {
        for action in ReadingAction.allCases {
            let key: String
            switch (vim, action) {
            case (true, .previousPage): key = "h"
            case (true, .nextPage): key = "l"
            case (true, .sectionStart): key = "k"
            case (true, .sectionEnd): key = "j"
            default: key = action.defaultKey
            }
            bindings[action] = key
            UserDefaults.standard.set(key, forKey: action.storageKey)
        }
    }

    var body: some View {
        Form {
            HStack {
                Button("Padrão") { applyPreset(vim: false) }
                Button("Estilo Vim") { applyPreset(vim: true) }
            }
            Text("Ao escolher uma tecla já usada, as ações trocam de tecla.")
                .font(.caption).foregroundStyle(.secondary)
            ForEach(ReadingAction.allCases) { action in
                Picker(action.label, selection: Binding(
                    get: { bindings[action] ?? action.defaultKey },
                    set: { set($0, for: action) }
                )) {
                    ForEach(ReadingShortcuts.options, id: \.self) { key in
                        Text(ReadingShortcuts.display(key)).tag(key)
                    }
                }
            }
        }
        .padding(20)
        .frame(width: 440)
    }
}
