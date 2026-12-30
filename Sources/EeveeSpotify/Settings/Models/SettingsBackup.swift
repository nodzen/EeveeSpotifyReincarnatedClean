import Foundation

// Clean adaptation of SideloadLabs a25e253. A fixed schema, not a defaults
// dump: even a crafted file cannot set arbitrary Spotify keys, enable logging,
// change provider URLs, or turn on token sharing. No per-track IDs are stored.
struct SettingsBackup: Codable {
    static let maxBytes = 256 * 1024
    private var format = "EeveeSpotifyClean.settings"
    private var version = 1

    private var amoled = UserDefaults.amoledTheme
    private var darkPopups = UserDefaults.darkPopUps
    private var disableGlass = UserDefaults.disableLiquidGlass
    private var iconNames = UserDefaults.iconNamePrettify
    private var cleanLinks = UserDefaults.cleanShareLinks
    private var blockAnalytics = UserDefaults.blockSpotifyAnalytics
    private var blockRatings = UserDefaults.blockRatingPrompts
    private var hideLyrics = UserDefaults.hideLyricsUnderCoverArt
    private var shuffle = UserDefaults.trueShuffleEnabled
    private var karaoke = UserDefaults.karaokeOptions
    private var hidden = UserDefaults.homeHidden
    private var hideShelves = UserDefaults.homeUnwantedShelvesHidden
    private var shelfTitles = HomeShelfPolicy.sanitizedTitles(UserDefaults.homeHiddenShelfTitles)

    func encoded() throws -> Data {
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
        return try encoder.encode(self)
    }

    static func validated(_ data: Data) throws -> SettingsBackup {
        guard data.count <= maxBytes else { throw CocoaError(.fileReadTooLarge) }
        let settings = try JSONDecoder().decode(Self.self, from: data)
        guard settings.format == "EeveeSpotifyClean.settings", settings.version == 1,
              Set(settings.hidden).count == settings.hidden.count,
              HomeShelfPolicy.sanitizedTitles(settings.shelfTitles) == settings.shelfTitles else {
            throw CocoaError(.fileReadCorruptFile)
        }
        return settings
    }

    func restore() {
        UserDefaults.amoledTheme = amoled
        UserDefaults.darkPopUps = darkPopups
        UserDefaults.disableLiquidGlass = disableGlass
        UserDefaults.iconNamePrettify = iconNames
        UserDefaults.cleanShareLinks = cleanLinks
        UserDefaults.blockSpotifyAnalytics = blockAnalytics
        UserDefaults.blockRatingPrompts = blockRatings
        UserDefaults.hideLyricsUnderCoverArt = hideLyrics
        UserDefaults.trueShuffleEnabled = shuffle
        UserDefaults.karaokeOptions = karaoke
        UserDefaults.homeHidden = hidden
        UserDefaults.homeUnwantedShelvesHidden = hideShelves
        UserDefaults.homeHiddenShelfTitles = shelfTitles
    }
}
