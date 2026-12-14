import Foundation

struct AvailableUpdate {
    let version: String
    let releaseURL: URL
}

enum UpdateChecker {
    private struct Release: Decodable {
        let tag_name: String
        let prerelease: Bool
        let draft: Bool
    }

    private static func components(_ value: String) -> [Int]? {
        let version = value.hasPrefix("v") ? String(value.dropFirst()) : value
        let parts = version.split(separator: ".", omittingEmptySubsequences: false)
        guard parts.count == 3 else { return nil }
        var numbers: [Int] = []
        for part in parts {
            guard !part.isEmpty, part.allSatisfy({ $0.isASCII && $0.isNumber }),
                  let number = Int(part) else { return nil }
            numbers.append(number)
        }
        return numbers
    }

    static func latest(currentVersion: String) async throws -> AvailableUpdate? {
        guard let current = components(currentVersion),
              let endpoint = URL(string: "https://api.github.com/repos/cquintella/theReader/releases/latest") else { return nil }
        var request = URLRequest(url: endpoint, cachePolicy: .reloadIgnoringLocalCacheData, timeoutInterval: 10)
        request.setValue("application/vnd.github+json", forHTTPHeaderField: "Accept")
        let (data, response) = try await URLSession.shared.data(for: request)
        guard let http = response as? HTTPURLResponse, http.statusCode == 200, data.count <= 1_048_576 else { return nil }
        let release = try JSONDecoder().decode(Release.self, from: data)
        guard !release.draft, !release.prerelease, let latest = components(release.tag_name),
              current.lexicographicallyPrecedes(latest),
              let url = URL(string: "https://github.com/cquintella/theReader/releases/tag/\(release.tag_name)") else { return nil }
        return AvailableUpdate(version: release.tag_name, releaseURL: url)
    }
}
