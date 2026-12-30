import Foundation

var state = SponsorBlockFetchState()
var options = SponsorBlockOptions(enabled: true, logOnly: false, showOverlay: true,
    showToast: true, respectManualSeek: false, serverURL: "https://example.test",
    minSegmentDuration: 1, categories: SponsorBlockOptions.defaultCategories, colors: [:])

let first = state.begin("a", options: options, now: 0)!
precondition(state.begin("a", options: options, now: 1) == nil)
precondition(state.accept(first, episode: "a", options: options, failed: false, now: 2))
options.categories["sponsor"] = .manualSkip
precondition(state.begin("a", options: options, now: 3) == nil, "same categories")
options.categories["intro"] = .autoSkip
let more = state.begin("a", options: options, now: 4)!
precondition(!state.accept(first, episode: "a", options: options, failed: false, now: 5))
let other = state.begin("b", options: options, now: 6)!
let back = state.begin("a", options: options, now: 7)!
for stale in [more, other] {
    precondition(!state.accept(stale, episode: "a", options: options, failed: false, now: 8))
}
precondition(state.accept(back, episode: "a", options: options, failed: true, now: 9))
precondition(state.begin("a", options: options, now: 38) == nil, "avoid a retry per tick")
precondition(state.begin("a", options: options, now: 39) != nil)
options.serverURL = "https://other.test"
let newServer = state.begin("a", options: options, now: 40)!
options.enabled = false
precondition(!state.accept(newServer, episode: "a", options: options, failed: false, now: 41))
precondition(state.begin("a", options: options, now: 42) == nil)
options.enabled = true
precondition(state.begin("a", options: options, now: 43) != nil)
print("SponsorBlock category changes and stale reply tests passed")
