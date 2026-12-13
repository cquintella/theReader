import Foundation

func localized(_ key: String) -> String {
    let language = UserDefaults.standard.string(forKey: "appLanguage") ?? "pt-BR"
    let path = Bundle.main.path(forResource: language, ofType: "lproj")
        ?? Bundle.module.path(forResource: language, ofType: "lproj")
    guard let path, let bundle = Bundle(path: path) else { return key }
    return bundle.localizedString(forKey: key, value: key, table: nil)
}
