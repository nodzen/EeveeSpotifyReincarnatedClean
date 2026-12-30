import Foundation

// Adapted from SideloadLabs #429. The coordinator already coalesces requests
// in flight. This only remembers completed, explicit misses, never lyrics.
final class LyricsRetryLimit {
    static let shared = LyricsRetryLimit()

    private struct Key: Hashable {
        let source: LyricsSource
        let query: LyricsSearchQuery
        let options: LyricsOptions
        let instrumentalOnly: Bool
    }

    private let lock = NSLock()
    private var misses: [Key: (count: Int, last: TimeInterval)] = [:]

    func fetch<T>(_ source: LyricsSource, query: LyricsSearchQuery, options: LyricsOptions,
                  instrumentalOnly: Bool = false, now: TimeInterval = ProcessInfo.processInfo.systemUptime,
                  _ request: () throws -> T) throws -> T {
        let key = Key(source: source, query: query, options: options, instrumentalOnly: instrumentalOnly)
        lock.lock()
        misses = misses.filter { now - $0.value.last < 60 }
        let blocked = (misses[key]?.count ?? 0) >= 2
        lock.unlock()
        guard !blocked else { throw LyricsError.noSuchSong }

        do {
            let value = try request()
            lock.lock()
            misses[key] = nil
            lock.unlock()
            return value
        } catch LyricsError.noSuchSong {
            lock.lock()
            if misses.count >= 128, misses[key] == nil,
               let oldest = misses.min(by: { $0.value.last < $1.value.last })?.key {
                misses[oldest] = nil
            }
            misses[key] = ((misses[key]?.count ?? 0) + 1, now)
            lock.unlock()
            throw LyricsError.noSuchSong
        }
    }
}
