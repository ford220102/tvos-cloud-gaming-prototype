import Foundation

enum StreamURL {
    static func parse(_ text: String) -> URL? {
        let cleaned = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !cleaned.isEmpty, cleaned.count <= 4096,
              let parts = URLComponents(string: cleaned),
              parts.scheme?.lowercased() == "https",
              let host = parts.host, !host.isEmpty,
              parts.user == nil, parts.password == nil,
              parts.fragment == nil,
              parts.path.lowercased().hasSuffix(".m3u8"),
              let url = parts.url else { return nil }
        return url
    }
}
