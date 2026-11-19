// Client-side gates a Premium account gets from Spotify's configuration and a
// free account does not. Flipping them exposes the surface; the per-track and
// per-request data still comes from Spotify's backend, so a free account can
// see an empty page but never gets a working Premium-only service.
//
// SongDNA and AI DJ are the two that live entirely in the app config on 9.2.
// Offline downloads, lossless/very-high bitrate, audio quality and Jam hosting
// stay untouched: those are account entitlements the server enforces.
enum PremiumFeatureReveals {
    static let replacements: [EeveePropertyReplacement] = [
        // SongDNA: the "song DNA" page, credits chips and its context menu.
        EeveePropertyReplacement(name: "is_song_dna_enabled", scope: "ios-songdna-featureproperties", modification: .forceBool(true)),
        EeveePropertyReplacement(name: "sharing_enabled", scope: "ios-songdna-featureproperties", modification: .forceBool(true)),
        EeveePropertyReplacement(name: "enable_auto_create_playlist", scope: "ios-songdna-featureproperties", modification: .forceBool(true)),
        EeveePropertyReplacement(name: "enable_search", scope: "ios-songdna-featureproperties", modification: .forceBool(true)),
        EeveePropertyReplacement(name: "enable_sample_chain", scope: "ios-songdna-featureproperties", modification: .forceBool(true)),
        EeveePropertyReplacement(name: "enable_go_to_blend_playlist", scope: "ios-songdna-featureproperties", modification: .forceBool(true)),
        EeveePropertyReplacement(name: "enable_go_to_covers_playlist", scope: "ios-songdna-featureproperties", modification: .forceBool(true)),
        EeveePropertyReplacement(name: "is_contributor_sheet_enabled", scope: "ios-songdna-featureproperties", modification: .forceBool(true)),
        EeveePropertyReplacement(name: "is_song_dna_context_menu_enabled", scope: "ios-home-cncontextmenu", modification: .forceBool(true)),
        EeveePropertyReplacement(name: "songdna_chip_enabled", scope: "ios-lyrics-credits", modification: .forceBool(true)),
        EeveePropertyReplacement(name: "songdna_credits_enabled", scope: "ios-lyrics-credits", modification: .forceBool(true)),

        // AI DJ: the only Premium gate is the premium-only switch; the DJ
        // settings rows ship enabled for Premium accounts.
        EeveePropertyReplacement(name: "is_premium_only", scope: "ios-endless-djmusic-impl", modification: .forceBool(false)),
        EeveePropertyReplacement(name: "enable_dj_persona_v2", scope: "ios-endless-djsettings-impl", modification: .forceBool(true)),
        EeveePropertyReplacement(name: "enable_dj_voice_commentary_setting", scope: "ios-endless-djsettings-impl", modification: .forceBool(true)),
        EeveePropertyReplacement(name: "prompt_via_signal", scope: "ios-endless-aidjproperties-impl", modification: .forceBool(true)),
    ]
}
