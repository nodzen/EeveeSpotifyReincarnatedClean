import Foundation
import Orion
import UIKit

class ProgressBarSliderHook: ClassHook<UIView> {
    typealias Group = SponsorBlockGroup
    static let targetName = "_TtCO17NowPlaying_ECMKit11ProgressBar6Slider"

    func layoutSubviews() {
        orig.layoutSubviews()
        SponsorBlockOverlay.shared.attach(to: target)
    }
}

struct SponsorBlockGroup: HookGroup {}

private var sliderHookActive = false

// Playback events come from the same observer as karaoke. The slider
// decoration is optional: its absence must not disable podcast skipping.
func activateSponsorBlock() {
    guard !sliderHookActive, UserDefaults.sponsorBlockOptions.enabled,
          NSClassFromString(ProgressBarSliderHook.targetName) is UIView.Type else { return }
    sliderHookActive = true
    SponsorBlockGroup().activate()
}
