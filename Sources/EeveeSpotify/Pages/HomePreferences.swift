import Foundation

enum HomePart: String, CaseIterable, Codable {
    case shortcuts, promos, previews, dj, pills
    case episodeCarousels = "episode_carousels"

    var marker: String? {
        switch self {
        case .shortcuts: return "Home_AnchorsAndShortcutsKit"
        case .promos: return "Discovery_PromoElement"
        case .previews: return "Discovery_PreviewElement"
        case .dj: return "Discovery_DJElement"
        case .episodeCarousels, .pills: return nil
        }
    }
}

extension UserDefaults {
    @UserDefault(key: "eeveeHomeHidden", defaultValue: [HomePart]())
    private static var homeHiddenSections

    @UserDefault(key: "eeveeHomeEpisodeCarouselsHidden", defaultValue: false)
    private static var homeEpisodeCarouselsHidden

    static var homeHidden: [HomePart] {
        get {
            var parts = homeHiddenSections
            if homeEpisodeCarouselsHidden { parts.append(.episodeCarousels) }
            return parts
        }
        set {
            homeEpisodeCarouselsHidden = newValue.contains(.episodeCarousels)
            homeHiddenSections = newValue.filter { $0 != .episodeCarousels }
        }
    }
}

extension UserDefaults {
    @UserDefault(key: "eeveeHomeRecommendationsHidden", defaultValue: false)
    static var homeUnwantedShelvesHidden

    @UserDefault(key: "eeveeHomeHiddenShelfTitles", defaultValue: HomeShelfPolicy.defaultHiddenTitles)
    static var homeHiddenShelfTitles
}
