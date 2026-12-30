import Foundation

extension UserDefaults {
    static var container: UserDefaults = .standard
    
    private static let musixmatchTokenKey = "musixmatchToken"
    private static let darkPopUpsKey = "darkPopUps"
    private static let disableLiquidGlassKey = "disableLiquidGlass"
    private static let amoledThemeKey = "amoledTheme"
    private static let patchTypeKey = "patchType"
    private static let trueShuffleEnabledKey = "trueShuffleEnabled"
    private static let overwriteConfigurationKey = "overwriteConfiguration"
    private static let hideLyricsUnderCoverArtKey = "hideLyricsUnderCoverArt"
    private static let lyricsColorsKey = "lyricsColors"
    private static let lyricsOptionsKey = "lyricsOptions"
    private static let hasShownCommonIssuesTipKey = "hasShownCommonIssuesTip"
    private static let hasPatchedBootstrapKey = "eeveeHasPatchedBootstrap"
    private static let iconNamePrettifyKey = "iconNamePrettify"
    private static let cleanShareLinksKey = "cleanShareLinks"
    private static let blockSpotifyAnalyticsKey = "blockSpotifyAnalytics"
    private static let debugLoggingEnabledKey = "debugLoggingEnabled"
    private static let premiumConfigurationDumpArmedKey = "premiumConfigurationDumpArmed"
    private static let blockRatingPromptsKey = "blockRatingPrompts"
    private static let localPlaylistDownloadEnabledKey = "localPlaylistDownloadEnabled"
    private static let spicyShareSpotifyTokenKey = "spicyShareSpotifyToken"
    private static let uncensorCrossProviderKey = "uncensorCrossProvider"

    static var musixmatchToken: String {
        get {
            container.string(forKey: musixmatchTokenKey) ?? ""
        }
        set (token) {
            container.set(token, forKey: musixmatchTokenKey)
        }
    }

    static var darkPopUps: Bool {
        get {
            container.object(forKey: darkPopUpsKey) as? Bool ?? true
        }
        set (darkPopUps) {
            container.set(darkPopUps, forKey: darkPopUpsKey)
        }
    }

    /// In-app toggle for the experimental Liquid Glass compatibility mode.
    /// The Solarium hooks return NO while this is true.
    static var disableLiquidGlass: Bool {
        get {
            container.object(forKey: disableLiquidGlassKey) as? Bool ?? false
        }
        set {
            container.set(newValue, forKey: disableLiquidGlassKey)
        }
    }

    static var amoledTheme: Bool {
        get {
            container.object(forKey: amoledThemeKey) as? Bool ?? false
        }
        set (amoledTheme) {
            container.set(amoledTheme, forKey: amoledThemeKey)
        }
    }

    static var patchType: EeveePatchType {
        get {
            if let rawValue = container.object(forKey: patchTypeKey) as? Int {
                return EeveePatchType(rawValue: rawValue) ?? .requests
            }

            // If the key is missing (fresh install / "reset data"), default to patching.
            // This avoids users silently falling back to Free tier.
            return .requests
        }
        set (patchType) {
            container.set(patchType.rawValue, forKey: patchTypeKey)
        }
    }

    static var trueShuffleEnabled: Bool {
        get {
            container.object(forKey: trueShuffleEnabledKey) as? Bool ?? false
        }
        set (isEnabled) {
            container.set(isEnabled, forKey: trueShuffleEnabledKey)
        }
    }
    
    static var overwriteConfiguration: Bool {
        get {
            container.bool(forKey: overwriteConfigurationKey)
        }
        set (overwriteConfiguration) {
            container.set(overwriteConfiguration, forKey: overwriteConfigurationKey)
        }
    }

    static var hideLyricsUnderCoverArt: Bool {
        get {
            container.object(forKey: hideLyricsUnderCoverArtKey) as? Bool ?? false
        }
        set {
            container.set(newValue, forKey: hideLyricsUnderCoverArtKey)
        }
    }
    
    static var hasPatchedBootstrap: Bool {
        get { container.bool(forKey: hasPatchedBootstrapKey) }
        set { container.set(newValue, forKey: hasPatchedBootstrapKey) }
    }

    static var hasShownCommonIssuesTip: Bool {
        get {
            container.bool(forKey: hasShownCommonIssuesTipKey)
        }
        set (hasShownCommonIssuesTip) {
            container.set(hasShownCommonIssuesTip, forKey: hasShownCommonIssuesTipKey)
        }
    }

    /// When true, icon names are prettified: underscores/hyphens become spaces,
    /// camelCase boundaries and numbers get spaces, and parentheses get a leading space.
    static var iconNamePrettify: Bool {
        get {
            container.object(forKey: iconNamePrettifyKey) as? Bool ?? true
        }
        set {
            container.set(newValue, forKey: iconNamePrettifyKey)
        }
    }

    /// When true, the `si` tracking parameter is stripped from shared Spotify links.
    static var cleanShareLinks: Bool {
        get {
            container.object(forKey: cleanShareLinksKey) as? Bool ?? false
        }
        set (cleanShareLinks) {
            container.set(cleanShareLinks, forKey: cleanShareLinksKey)
        }
    }

    /// Blocks only dedicated non-essential measurement endpoints. Core
    /// Spotify playback, authentication and content traffic remains allowed.
    static var blockSpotifyAnalytics: Bool {
        get {
            container.object(forKey: blockSpotifyAnalyticsKey) as? Bool ?? true
        }
        set {
            container.set(newValue, forKey: blockSpotifyAnalyticsKey)
        }
    }

    /// Suppresses the App Store rating prompt.
    static var blockRatingPrompts: Bool {
        get {
            container.object(forKey: blockRatingPromptsKey) as? Bool ?? true
        }
        set {
            container.set(newValue, forKey: blockRatingPromptsKey)
        }
    }

    static var localPlaylistDownloadEnabled: Bool {
        get {
            container.object(forKey: localPlaylistDownloadEnabledKey) as? Bool ?? true
        }
        set {
            container.set(newValue, forKey: localPlaylistDownloadEnabledKey)
        }
    }

    /// Sends the Spotify account bearer token to the Spicy Lyrics API.
    /// Off by default: the token can act as the user until it expires.
    static var spicyShareSpotifyToken: Bool {
        get {
            container.object(forKey: spicyShareSpotifyTokenKey) as? Bool ?? false
        }
        set {
            container.set(newValue, forKey: spicyShareSpotifyTokenKey)
        }
    }

    /// Allows the lyrics uncensor pass to query providers other than the one
    /// selected for playback. Off by default to avoid hidden third-party calls.
    static var uncensorCrossProvider: Bool {
        get {
            container.object(forKey: uncensorCrossProviderKey) as? Bool ?? false
        }
        set {
            container.set(newValue, forKey: uncensorCrossProviderKey)
        }
    }

    /// Enables the file-backed diagnostic log in normal release builds.
    /// Keep this opt-in because the log may contain track and request metadata.
    static var debugLoggingEnabled: Bool {
        get {
            container.object(forKey: debugLoggingEnabledKey) as? Bool ?? false
        }
        set {
            container.set(newValue, forKey: debugLoggingEnabledKey)
        }
    }

    /// When true, the next configuration fetches are copied to Documents for
    /// the Premium snapshot dumper. Off by default: dumps are account-specific.
    static var premiumConfigurationDumpArmed: Bool {
        get {
            container.object(forKey: premiumConfigurationDumpArmedKey) as? Bool ?? false
        }
        set {
            container.set(newValue, forKey: premiumConfigurationDumpArmedKey)
        }
    }

    /// Removes every preference owned by EeveeSpotify, leaving Spotify's own
    /// keys untouched. Used by the "reset tweak settings" recovery action.
    static func resetEeveeSettings() {
        let eeveeKeys = [
            musixmatchTokenKey,
            darkPopUpsKey,
            disableLiquidGlassKey,
            amoledThemeKey,
            patchTypeKey,
            trueShuffleEnabledKey,
            overwriteConfigurationKey,
            hideLyricsUnderCoverArtKey,
            lyricsColorsKey,
            lyricsOptionsKey,
            hasShownCommonIssuesTipKey,
            hasPatchedBootstrapKey,
            iconNamePrettifyKey,
            cleanShareLinksKey,
            blockSpotifyAnalyticsKey,
            debugLoggingEnabledKey,
            premiumConfigurationDumpArmedKey,
            blockRatingPromptsKey,
            spicyShareSpotifyTokenKey,
            uncensorCrossProviderKey,
            localPlaylistDownloadEnabledKey,
            "karaokeOptions",
            "eeveeKaraokeTiming",
            "sponsorBlockOptions",
            "eeveeHomeHidden",
            "eeveeHomeEpisodeCarouselsHidden",
            "eeveeHomeRecommendationsHidden",
            "eeveeHomeHiddenShelfTitles",
            "experimentsOptions",
            "com.apple.SwiftUI.DisableSolarium",
        ]
        for key in eeveeKeys {
            container.removeObject(forKey: key)
        }
        // Recorder preferences live under "EVRec." and are owned by the ObjC side.
        for key in container.dictionaryRepresentation().keys where key.hasPrefix("EVRec.") {
            container.removeObject(forKey: key)
        }
        UserDefaults.standard.removeObject(forKey: "com.apple.SwiftUI.DisableSolarium")
    }
}
