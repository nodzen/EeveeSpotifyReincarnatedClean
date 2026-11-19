// Client-side gates that only exist in a Premium account's configuration.
// Verified key by key against a Premium dump and a free dump of the same
// Spotify 9.2 build: everything here is absent (or false) for free, except
// is_premium_only, which free receives as true and Premium does not send.
//
// Server-side entitlements are deliberately absent: offline downloads,
// lossless/high bitrate, lyrics-offline, audio quality and Jam hosting are
// enforced by the backend, so the app would show a surface that cannot work.
enum PremiumFeatureReveals {
    static let replacements: [EeveePropertyReplacement] = [
        // SongDNA: the song DNA page plus its context-menu entry.
        EeveePropertyReplacement(name: "is_song_dna_enabled", scope: "ios-songdna-featureproperties", modification: .forceBool(true)),
        EeveePropertyReplacement(name: "sharing_enabled", scope: "ios-songdna-featureproperties", modification: .forceBool(true)),
        EeveePropertyReplacement(name: "enable_auto_create_playlist", scope: "ios-songdna-featureproperties", modification: .forceBool(true)),
        EeveePropertyReplacement(name: "is_song_dna_context_menu_enabled", scope: "ios-home-cncontextmenu", modification: .forceBool(true)),

        // Multilingual (translated) lyrics: the only two lyrics values that
        // differ between the two dumps.
        EeveePropertyReplacement(name: "enable_lyrics_multilanguage_fullscreen", scope: "ios-feature-lyrics", modification: .forceBool(true)),
        EeveePropertyReplacement(name: "enable_lyrics_multilanguage_npv", scope: "ios-feature-lyrics", modification: .forceBool(true)),

        // Smart Shuffle: the recommendation card in the Now Playing scroll.
        EeveePropertyReplacement(name: "npv_scroll_card_enabled", scope: "ios-smartshuffle-npvscrollrecscard-impl", modification: .forceBool(true)),
        EeveePropertyReplacement(name: "npv_scroll_card_enabled_on_ipad", scope: "ios-smartshuffle-npvscrollrecscard-impl", modification: .forceBool(true)),
        EeveePropertyReplacement(name: "enable_keep_previous_recommendations_in_same_position_whenever_possible", scope: "ios-smartshuffle-npvscrollrecscard-impl", modification: .forceBool(true)),

        // Reshuffle and the shuffle settings Premium accounts get.
        EeveePropertyReplacement(name: "is_reshuffle_enabled", scope: "ios-feature-queue", modification: .forceBool(true)),
        EeveePropertyReplacement(name: "enable_reshuffle_signal", scope: "core-player", modification: .forceBool(true)),
        EeveePropertyReplacement(name: "enable_shuffle_settings", scope: "core-player", modification: .forceBool(true)),
        EeveePropertyReplacement(name: "enable_user_settings_can_disable_smart_shuffle", scope: "core-player", modification: .forceBool(true)),

        // Zephyr: playback-speed disclosure and synced lyrics.
        EeveePropertyReplacement(name: "enabled", scope: "ios-zephyr", modification: .forceBool(true)),
        EeveePropertyReplacement(name: "sync_lyrics_enabled", scope: "ios-zephyr", modification: .forceBool(true)),
        EeveePropertyReplacement(name: "track_context_menu_enabled", scope: "ios-zephyr", modification: .forceBool(true)),

        // Martini AI agent card.
        EeveePropertyReplacement(name: "agent_card_enabled", scope: "ios-feature-aiagent", modification: .forceBool(true)),

        // AI DJ: free gets is_premium_only=true; Premium gets the settings rows.
        EeveePropertyReplacement(name: "is_premium_only", scope: "ios-endless-djmusic-impl", modification: .forceBool(false)),
        EeveePropertyReplacement(name: "enable_dj_voice_commentary_setting", scope: "ios-endless-djsettings-impl", modification: .forceBool(true)),
    ]
}
