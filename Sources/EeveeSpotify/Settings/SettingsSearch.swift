import Foundation

// A result always opens the page that owns the matching option.
enum SettingsPage: String, CaseIterable {
    case patching, lyrics, home = "home_settings", customization, experiments
    case sponsorblock, appIcon, miscellaneous, backup = "settings_backup"

    private var keywords: [String] {
        switch self {
        case .patching:
            return ["do_not_patch_premium", "overwrite_configuration", "true_shuffle"]
        case .lyrics:
            return ["lyrics_source", "genius_fallback", "hide_lyrics_on_error", "romanized_lyrics",
                    "karaoke_appearance_title", "karaoke_alignment", "karaoke_reversed_direction",
                    "musixmatch_language", "lrclib_api", "spicy_token_sharing", "uncensor_cross_provider",
                    "show_fallback_reasons", "PetitLyrics", "SpicyLyrics"]
        case .home:
            return ["home_pills", "home_shortcuts", "home_promos", "home_previews", "home_dj",
                    "home_episode_carousels", "home_unwanted_shelves", "home_hidden_shelf_titles"]
        case .customization:
            return ["amoled_theme", "disable_liquid_glass", "hide_lyrics_under_cover_art",
                    "lyrics_background_color_section", "display_original_colors", "static_color", "dark_popups"]
        case .experiments:
            return ["audio_recording", "enable_recording", "save_artwork", "embed_genius_lyrics", "show_instagram_destination"]
        case .sponsorblock:
            return ["enableSponsorblock", "categoriesHeader", "showColoredOverlay", "showToast", "skipToast",
                    "respectManualSeek", "draftsTitle", "markSegment", "intro_category", "outro_category",
                    "logOnlyToggle", "serverHeader", "advancedTitle", "trackLogToggle"]
        case .appIcon:
            return ["prettifyIconNames", "exportAppIcon"]
        case .backup:
            return ["settings_export", "settings_import", "settings_backup_alias"]
        case .miscellaneous:
            return ["clean_share_links", "block_spotify_analytics", "block_rating_prompts",
                    "livecontainer_sharing", "local_playlist_download_button"]
        }
    }

    struct Result {
        let page: SettingsPage
        let detail: String?
    }

    static func normalize(_ text: String) -> String {
        text.folding(options: [.caseInsensitive, .diacriticInsensitive], locale: Locale(identifier: "en_US_POSIX"))
            .components(separatedBy: CharacterSet.alphanumerics.inverted).joined()
    }

    static func results(query: String, modern: Bool, localize: (String) -> String) -> [Result] {
        let term = normalize(query)
        func matches(_ key: String) -> Bool {
            if key == "karaoke_appearance_title" && "караоке".contains(term) { return true }
            if key == "amoled_theme" && "амолед".contains(term) { return true }
            return normalize(localize(key)).contains(term) || normalize(key).contains(term)
        }
        return allCases.compactMap { page in
            if !modern && page == .sponsorblock { return nil }
            if term.isEmpty || matches(page.rawValue) { return Result(page: page, detail: nil) }
            let match = page.keywords.first { key in
                if modern && ["dark_popups", "show_instagram_destination"].contains(key) { return false }
                if !modern && ["true_shuffle", "hide_lyrics_under_cover_art"].contains(key) { return false }
                return matches(key)
            }
            return match.map { Result(page: page, detail: localize($0)) }
        }
    }
}
