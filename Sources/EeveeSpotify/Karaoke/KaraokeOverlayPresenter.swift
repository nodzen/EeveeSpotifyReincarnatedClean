import UIKit
import SwiftUI

final class KaraokeOverlayPresenter {
    /// True while the karaoke view itself is on screen. KaraokeButtonOverlay
    /// checks this (alongside isAvailableForCurrentTrack) so the floating
    /// launcher button hides itself once the karaoke view is open — without
    /// this, the button's overlay window (which sits above the app's main
    /// window so it can float over the Now Playing screen) would also float
    /// on top of the karaoke view once presented, and tapping it again
    /// would stack a second presentation on top of the first.
    private(set) static var isPresented = false

    /// Call this wherever the user triggers the karaoke view — the visible
    /// "Word-Synced Lyrics" button on the Now Playing screen
    /// (KaraokeButtonOverlay) is the primary trigger; the long-press
    /// gesture (KaraokeGestureTrigger) remains as a secondary shortcut.
    static func present() {
        guard !isPresented else { return }
        guard #available(iOS 15.0, *) else {
            writeDebugLog("[Karaoke] present() skipped: requires iOS 15+")
            return
        }
        guard let host = WindowHelper.shared.topViewController else {
            writeDebugLog("[Karaoke] present() called but no top view controller found")
            return
        }
        guard let trackId = KaraokePlaybackTracker.shared.currentTrackId(),
              let lyrics = KaraokeLyricsStore.shared.lyrics(forTrackId: trackId) else {
            writeDebugLog("[Karaoke] present() called but no karaoke (Syllable) data available for current track")
            return
        }

        let view = KaraokeLyricsView(lyrics: lyrics, trackId: trackId, onDismiss: { [weak host] in
            isPresented = false
            host?.dismiss(animated: true)
        })
        let hosting = UIHostingController(rootView: view)
        hosting.overrideUserInterfaceStyle = .dark
        hosting.modalPresentationStyle = .fullScreen
        hosting.view.backgroundColor = .black

        isPresented = true
        host.present(hosting, animated: true)
    }

    /// True if karaoke data exists for the current track — callers (e.g.
    /// whatever decides whether to show a "Karaoke" button at all) should
    /// check this rather than always presenting and risking a no-op.
    static func isAvailableForCurrentTrack() -> Bool {
        guard let trackId = KaraokePlaybackTracker.shared.currentTrackId() else { return false }
        return KaraokeLyricsStore.shared.lyrics(forTrackId: trackId) != nil
    }
}
