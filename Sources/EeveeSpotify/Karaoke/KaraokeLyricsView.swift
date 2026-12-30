import SwiftUI

/// Karaoke lyrics view. Uses a SwiftUI TimelineView (the supported,
/// declarative equivalent of a manual CADisplayLink/Timer loop inside
/// SwiftUI) to re-evaluate playback position ~30 times per second,
/// determines which line is "active" right now, and renders all lines
/// with KaraokeLineView — auto-scrolling so the active line stays
/// vertically centered, matching Spicetify's lyrics panel behavior.
///
/// Lyrics text alignment (left/center/right, UserDefaults.karaokeOptions.
/// textAlignment) drives both the VStack's own alignment below and the
/// matching per-row alignment inside KaraokeFlowLayout — centered by
/// default, matching Spotify's own lyrics view and Spicetify's, rather
/// than ragged left-aligned text, but configurable via Settings. The
/// screen width is read explicitly via GeometryReader and threaded all
/// the way down to KaraokeLineView as a concrete `availableWidth`, rather
/// than relying on `.frame(maxWidth: .infinity)` to implicitly pass a
/// usable width to the custom Layout-conforming KaraokeFlowLayoutImpl.
/// That implicit approach is what an earlier version of this file used,
/// and it doesn't actually work for a custom Layout: `.frame(maxWidth:
/// .infinity)` expands the *outer* container to fill available space, but
/// during the sizing query it can still propose a nil/unspecified width
/// to the *child* — and KaraokeFlowLayoutImpl's sizeThatFits falls back
/// to `proposal.width ?? .infinity` when that happens, meaning no
/// wrapping decision gets made at all: the whole line renders as one long
/// unwrapped row at its natural width, which then gets positioned (not
/// centered the way a plain Text would be) within the expanded frame —
/// reading as left-aligned/overflowing rather than centered. Giving
/// KaraokeLineView a concrete, non-nil width to apply via `.frame(width:)`
/// (a fixed constraint, not a flexible one) removes that ambiguity
/// entirely.
@available(iOS 15.0, *)
struct KaraokeLyricsView: View {
    let lyrics: KaraokeLyricsDto
    let trackId: String
    let onDismiss: () -> Void
    private let options = UserDefaults.karaokeOptions
    @State private var offsetMs: Int
    @State private var showTiming = false

    init(lyrics: KaraokeLyricsDto, trackId: String, onDismiss: @escaping () -> Void) {
        self.lyrics = lyrics
        self.trackId = trackId
        self.onDismiss = onDismiss
        _offsetMs = State(initialValue: UserDefaults.karaokeTiming.offset(for: trackId))
    }

    var body: some View {
        GeometryReader { geo in
            ZStack(alignment: .topTrailing) {
                KaraokeBackgroundView()
                content(screenWidth: geo.size.width)
                controls
            }
        }
        .preferredColorScheme(.dark)
    }

    @available(iOS 15.0, *)
    private func content(screenWidth: CGFloat) -> some View {
        TimelineView(.periodic(from: .now, by: 1.0 / 30.0)) { _ in
            // Reading the tracker here, inside the TimelineView's per-tick
            // closure, is what actually drives the animation — TimelineView
            // re-invokes this closure on its schedule, and since this read
            // is a plain computed value (not @State), there's no separate
            // "fire a side effect to update state" step needed; the new
            // value flows straight into the child views' bodies each tick.
            let currentMs = max(0, KaraokePlaybackTracker.shared.currentPositionMs() + offsetMs)
            let activeIndex = activeLineIndex(at: currentMs)

            KaraokeScrollingLines(
                lyrics: lyrics,
                currentMs: currentMs,
                activeLineIndex: activeIndex,
                screenWidth: screenWidth,
                options: options
            )
            .onChange(of: KaraokePlaybackTracker.shared.currentTrackId()) { current in
                if current != trackId { onDismiss() }
            }
        }
    }

    private func activeLineIndex(at currentMs: Int) -> Int? {
        guard !lyrics.lines.isEmpty else { return nil }
        for (index, line) in lyrics.lines.enumerated().reversed() {
            if currentMs >= line.startMs {
                return index
            }
        }
        return nil
    }

    private func adjust(_ ms: Int) {
        offsetMs = KaraokeTiming.clamp(ms)
        UserDefaults.karaokeTiming.set(offsetMs, for: trackId)
    }

    private var controls: some View {
        HStack {
            HStack(spacing: 0) {
                Button { showTiming.toggle() } label: {
                    Image(systemName: "clock").frame(width: 44, height: 44)
                }
                .accessibilityLabel(Text("karaoke_timing".localized))
                if showTiming {
                    Button { adjust(offsetMs - KaraokeTiming.step) } label: {
                        Image(systemName: "minus").frame(width: 44, height: 44)
                    }
                    .disabled(offsetMs <= -KaraokeTiming.limit)
                    .accessibilityLabel(Text("karaoke_later".localized))
                    Button { adjust(0) } label: {
                        Text(String(format: "%+.1f", Double(offsetMs) / 1000) + " " + "karaoke_seconds".localized)
                            .font(.subheadline.monospacedDigit())
                            .frame(minWidth: 58, minHeight: 44)
                    }
                    .accessibilityHint(Text("karaoke_reset_timing".localized))
                    Button { adjust(offsetMs + KaraokeTiming.step) } label: {
                        Image(systemName: "plus").frame(width: 44, height: 44)
                    }
                    .disabled(offsetMs >= KaraokeTiming.limit)
                    .accessibilityLabel(Text("karaoke_earlier".localized))
                }
            }
            .background(Capsule().fill(Color.black.opacity(0.55)))
            Spacer()
            Button(action: onDismiss) {
                Image(systemName: "chevron.down")
                    .frame(width: 44, height: 44)
                    .background(Circle().fill(Color.black.opacity(0.55)))
            }
            .accessibilityLabel(Text("Close".uiKitLocalized))
        }
        .foregroundColor(.white)
        .padding(.horizontal, 16)
        .padding(.top, 12)
    }
}

/// Separated into its own view so SwiftUI can diff/update just the
/// scrolling content each tick without re-creating the ScrollViewReader's
/// identity, which would otherwise reset scroll position every frame.
@available(iOS 15.0, *)
private struct KaraokeScrollingLines: View {
    let lyrics: KaraokeLyricsDto
    let currentMs: Int
    let activeLineIndex: Int?
    let screenWidth: CGFloat

    private let horizontalPadding: CGFloat = 24
    let options: KaraokeOptions

    private var vstackAlignment: HorizontalAlignment {
        switch options.textAlignment {
        case .leading: return .leading
        case .center: return .center
        case .trailing: return .trailing
        }
    }

    var body: some View {
        ScrollViewReader { proxy in
            ScrollView(showsIndicators: false) {
                VStack(alignment: vstackAlignment, spacing: 28) {
                    Spacer().frame(height: 80)

                    ForEach(Array(lyrics.lines.enumerated()), id: \.offset) { index, line in
                        KaraokeLineView(
                            line: line,
                            currentMs: currentMs,
                            isActiveLine: index == activeLineIndex,
                            alignment: options.textAlignment,
                            availableWidth: max(0, screenWidth - horizontalPadding * 2)
                        )
                        .id(index)
                        .padding(.horizontal, horizontalPadding)
                        // Counter-flip each row — see the note on the outer
                        // ScrollView's own flip below for why this needs to
                        // happen twice.
                        .scaleEffect(x: 1, y: options.reversedDirection ? -1 : 1)
                    }

                    KaraokeCreditsFooterView(lyrics: lyrics)
                        .scaleEffect(x: 1, y: options.reversedDirection ? -1 : 1)

                    Spacer().frame(height: 200)
                }
                .frame(maxWidth: .infinity)
            }
            .onAppear {
                // Without this, opening the view mid-song shows the very
                // top of the lyrics (the ScrollView's default starting
                // position) rather than the line that's actually playing
                // right now — .onChange below only fires on a *change*,
                // not for the initial value, so the very first active line
                // needs its own explicit, unanimated jump to center here.
                guard let activeLineIndex = activeLineIndex, activeLineIndex < lyrics.lines.count else { return }
                proxy.scrollTo(activeLineIndex, anchor: .center)
            }
            .onChange(of: activeLineIndex) { newIndex in
                guard let newIndex = newIndex, newIndex < lyrics.lines.count else { return }
                // Approximates ScrollIntoCenterView's piecewise curve (slow
                // start, speed up, slight overshoot past 1.0 around 65-85%,
                // settle back) with a single cubic timing curve — SwiftUI's
                // withAnimation only takes one Bezier, not the original's
                // 4-segment piecewise function, but control points beyond
                // 1.0 still produce a similar overshoot-and-settle feel.
                withAnimation(.timingCurve(0.3, 1.4, 0.7, 1.0, duration: 0.8)) {
                    proxy.scrollTo(newIndex, anchor: .center)
                }
            }
            // Standard "inverted list" technique (the same one chat apps
            // use to keep newest content pinned near the bottom, growing
            // upward): flip the WHOLE scroll content vertically here, then
            // counter-flip each individual row above so ITS OWN text still
            // reads right-side-up. The net effect is that line order reads
            // bottom-to-top instead of top-to-bottom — what would normally
            // render at the top now renders at the bottom and vice versa —
            // while each line's own text stays upright. Using scaleEffect
            // (y-axis only), not a 180° rotation, specifically so this
            // doesn't ALSO mirror left/right — that would fight the
            // leading/trailing alignment setting above, flipping which
            // side "leading"/"trailing" ends up on.
            .scaleEffect(x: 1, y: options.reversedDirection ? -1 : 1)
        }
    }
}
