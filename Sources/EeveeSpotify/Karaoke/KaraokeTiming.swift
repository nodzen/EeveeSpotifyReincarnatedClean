import Foundation

// Only adjusted songs are stored. A positive correction advances the text,
// never the player. Keep this bounded even if used on every song.
struct KaraokeTiming: Codable {
    private struct Entry: Codable {
        let id: String
        let ms: Int
    }

    static let limit = 5000
    static let step = 100
    private var entries: [Entry] = []

    func offset(for id: String) -> Int {
        Self.clamp(entries.first { $0.id == id }?.ms ?? 0)
    }

    mutating func set(_ ms: Int, for id: String) {
        guard !id.isEmpty else { return }
        entries.removeAll { $0.id == id }
        if ms == 0 { return }
        entries.insert(Entry(id: id, ms: Self.clamp(ms)), at: 0)
        if entries.count > 200 { entries.removeLast() }
    }

    static func clamp(_ ms: Int) -> Int { max(-limit, min(limit, ms)) }
}

extension UserDefaults {
    @UserDefault(key: "eeveeKaraokeTiming", defaultValue: KaraokeTiming())
    static var karaokeTiming
}
