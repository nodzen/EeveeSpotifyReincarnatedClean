import Foundation
import ObjectiveC.runtime

/// Tracks live playback position and the current track's Spotify ID, for the
/// karaoke overlay's animation loop.
///
/// The observer is shared, but karaoke keeps its own state even when
/// SponsorBlock is disabled.
final class KaraokePlaybackTracker {
    static let shared = KaraokePlaybackTracker()

    private let queue = DispatchQueue(label: "com.eevee.karaoke.playback")

    private var lastPosition: Double = 0
    private var lastPositionStamp: TimeInterval = 0
    private var lastDuration: Double = 0
    private var lastPlaybackSpeed: Double = 1.0
    private var lastIsPlaying: Bool = false
    private var lastTrackId: String?

    private var didDumpStateShape = false
    private var didDumpTrackShape = false

    private init() {}

    /// Call from the player-state-change observer with the raw state object.
    func processStateChange(state: AnyObject) {
        if !didDumpStateShape {
            didDumpStateShape = true
            karaokeDumpClassMethods("playerState", of: state)
        }

        func safeValue(_ key: String) -> Any? {
            guard state.responds(to: Selector(key)) else { return nil }
            return state.value(forKey: key)
        }

        let trackObj = safeValue("track") as AnyObject?
        if let object = trackObj as? NSObject {
            if !didDumpTrackShape {
                didDumpTrackShape = true
                karaokeDumpClassMethods("playbackTrack", of: object)
            }
            captureLyricsPlaybackTrack(object)
        }
        let uriObj: Any? = trackObj.flatMap { obj -> Any? in
            guard obj.responds(to: NSSelectorFromString("URI")) else { return nil }
            return obj.value(forKey: "URI")
        }
        let uriString: String = {
            if let s = uriObj as? String { return s }
            if let u = uriObj as? URL { return u.absoluteString }
            return ""
        }()

        // Cheapest way to tell "an ad played" apart from "an ad was
        // requested": the player committed to an ad URI or an ad-flagged
        // track. No account or device identifiers in the log.
        let isAdFlag = (trackObj?.responds(to: Selector(("isAd"))) == true)
            ? (trackObj?.value(forKey: "isAd") as? Bool ?? false)
            : false
        if isAdFlag || uriString.hasPrefix("spotify:ad:") {
            writeDebugLog("[ORACLE][AD_LEAK] Player entered ad track! uri=\(uriString) isAd=\(isAdFlag)")
        }

        // spotify:track:<id> — same extraction style used elsewhere in the
        // codebase for episode URIs (extractEpisodeID in SponsorBlockSkipper).
        let cleanURI = uriString.components(separatedBy: "#").first?
            .components(separatedBy: "?").first ?? uriString
        let rawTrackId = cleanURI.hasPrefix("spotify:track:")
            ? String(cleanURI.dropFirst("spotify:track:".count))
            : nil
        let trackId = rawTrackId.flatMap { $0.isEmpty ? nil : $0 }

        let positionRaw = (safeValue("position") as? NSNumber)?.doubleValue
        let durationRaw: Double = (safeValue("duration") as? NSNumber)?.doubleValue ?? 0
        let playbackSpeed = (safeValue("playbackSpeed") as? NSNumber)?.doubleValue
        let isPlaying = safeValue("isPlaying") as? Bool

        queue.async {
            self.lastPosition = positionRaw ?? self.lastPosition
            self.lastPositionStamp = self.uptimeSec()
            if durationRaw > 0 {
                self.lastDuration = durationRaw
            }
            self.lastPlaybackSpeed = playbackSpeed ?? self.lastPlaybackSpeed
            self.lastIsPlaying = isPlaying ?? self.lastIsPlaying
            if !uriString.isEmpty && trackId == nil {
                // Never show the previous song's karaoke button on a podcast.
                self.lastTrackId = nil
            }
            if let trackId = trackId, !trackId.isEmpty {
                self.lastTrackId = trackId
                if ScrollsitaLyricsCardPatcher.notePlaybackTrack(trackId) {
                    writeDebugLog("[LyricsPlayback] changed track=\(trackId); starting provider prefetch")
                    prefetchLyricsIfNeeded(trackId: trackId)
                }
            }
        }
    }

    /// Track-ID-only update, independent of processStateChange above.
    func updateTrackIdFromLyricsFetch(_ trackId: String) {
        guard !trackId.isEmpty else { return }
        queue.async {
            self.lastTrackId = trackId
        }
    }

    /// Estimated current playback position in milliseconds, interpolated
    /// between actual state-change callbacks the same way SponsorBlockSkipper
    /// does — needed because callbacks don't fire every frame, but the
    /// karaoke animation needs a smooth value every frame.
    func currentPositionMs() -> Int {
        queue.sync {
            let elapsed = (lastPositionStamp == 0) ? 0 : (uptimeSec() - lastPositionStamp)
            let estSeconds = lastIsPlaying
                ? lastPosition + elapsed * lastPlaybackSpeed
                : lastPosition
            return Int(max(0, estSeconds) * 1000)
        }
    }

    func currentTrackId() -> String? {
        queue.sync { lastTrackId }
    }

    func durationMs() -> Int {
        queue.sync { Int(max(0, lastDuration) * 1000) }
    }

    func isPlaying() -> Bool {
        queue.sync { lastIsPlaying }
    }

    private func uptimeSec() -> TimeInterval {
        Double(DispatchTime.now().uptimeNanoseconds) / 1_000_000_000.0
    }
}
