import Foundation

extension String { var localized: String { self } }

let query = LyricsSearchQuery(title: "Test", primaryArtist: "Example", spotifyTrackId: "1")
var options = LyricsOptions(romanization: false, musixmatchLanguage: "", lrclibUrl: "https://example.test",
                            geniusFallback: true, showFallbackReasons: false, hideOnError: false)
let limit = LyricsRetryLimit()
var calls = 0
func miss(_ source: LyricsSource = .lrclib, song: LyricsSearchQuery = query,
          at time: Double = 100, probe: Bool = false) {
    do {
        try limit.fetch(source, query: song, options: options, instrumentalOnly: probe, now: time) {
            calls += 1
            throw LyricsError.noSuchSong
        }
        fatalError("missing song succeeded")
    } catch { precondition(error as? LyricsError == .noSuchSong) }
}
for _ in 0..<14 { miss() }
precondition(calls == 2)
miss(.genius)
miss(probe: true)
var other = query
other.title = "Updated"
miss(song: other)
options.romanization = true
miss()
options.romanization = false
precondition(calls == 6, "separate metadata, options, provider and probe")
miss(at: 159)
precondition(calls == 6)
miss(at: 161)
precondition(calls == 7)
let ok = try limit.fetch(.lrclib, query: query, options: options, now: 162) { 42 }
precondition(ok == 42)
miss(at: 163)
miss(at: 164)
precondition(calls == 9, "successful second try clears misses")

for _ in 0..<5 {
    do {
        try limit.fetch(.spicylyrics, query: query, options: options, now: 170) {
            calls += 1
            throw URLError(.timedOut)
        }
    } catch { precondition((error as? URLError)?.code == .timedOut) }
}
precondition(calls == 14, "timeouts must not count as misses")
print("Lyrics retry limit, expiry and transient errors passed")
