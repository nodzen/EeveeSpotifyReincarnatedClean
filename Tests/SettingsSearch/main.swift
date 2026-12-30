import Foundation

func localizations(_ language: String) throws -> [String: String] {
    let path = "layout/Library/Application Support/EeveeSpotify.bundle/\(language).lproj/Localizable.strings"
    let data = try Data(contentsOf: URL(fileURLWithPath: path))
    return try PropertyListSerialization.propertyList(from: data, format: nil) as! [String: String]
}

let ru = try localizations("ru")
let en = try localizations("en")
func search(_ query: String, version: String = "9.2.10", labels: [String: String] = ru) -> [SettingsPage.Result] {
    let modern = VersionHookTarget.forSpotifyVersion(version) == .v91
    return SettingsPage.results(query: query, modern: modern) { labels[$0] ?? $0 }
}

precondition(search("").map(\.page) == SettingsPage.allCases)
precondition(search("sponsor block").map(\.page) == [.sponsorblock])
precondition(search("sponsor block", version: "9.0.48").isEmpty)
precondition(search("ШАФЛ").first?.page == .patching)
precondition(search("скрыть лишние").first?.page == .home)
precondition(search("скрыть лишние").first?.detail == ru["home_unwanted_shelves"])
precondition(search("Чёрная тема").first?.page == .customization)
precondition(search("амолед").first?.page == .customization)
precondition(search("караоке").first?.page == .lyrics)
precondition(search("AMO LÉD").first?.page == .customization)
precondition(search("clean share links").first?.page == .miscellaneous)
precondition(search("Spicy Lyrics").first?.page == .lyrics)
precondition(search("lrclib", labels: en).first?.page == .lyrics)
precondition(search("иконка").first?.page == .appIcon)
precondition(search("запись звука").first?.page == .experiments)
precondition(search("бэкап").first?.page == .backup)
precondition(search("импорт").first?.page == .backup)
precondition(search("backup", labels: en).first?.page == .backup)
precondition(search("zzzzz").isEmpty)
for labels in [ru, en] {
    for key in ["settings_search", "settings_clear_search", "settings_no_matches", "reset_tweak_hint"]
        + SettingsPage.allCases.map(\.rawValue) {
        precondition(labels[key]?.isEmpty == false, "missing \(key)")
    }
}
print("Settings search and 9.2.10 navigation tests passed")
