import Foundation

extension String { var localized: String { self } }

// Keep every written key in a private test suite, including wrapped values.
private let suiteName = "eevee.backup.\(UUID().uuidString)"
private let suite = UserDefaults(suiteName: suiteName)!
@propertyWrapper struct UserDefault<Value: Codable> {
    let key: String
    let defaultValue: Value
    var wrappedValue: Value {
        get {
            guard let data = suite.data(forKey: key) else { return defaultValue }
            return try! JSONDecoder().decode(Value.self, from: data)
        }
        set { suite.set(try! JSONEncoder().encode(newValue), forKey: key) }
    }
}
UserDefaults.container = suite
defer { suite.removePersistentDomain(forName: suiteName) }

UserDefaults.amoledTheme = true
UserDefaults.homeHidden = [.dj, .episodeCarousels]
UserDefaults.homeUnwantedShelvesHidden = true
UserDefaults.homeHiddenShelfTitles = ["Мой фильтр", "Other"]
UserDefaults.karaokeOptions = KaraokeOptions(textAlignment: .trailing, reversedDirection: true)
UserDefaults.musixmatchToken = "test-secret"
UserDefaults.spicyShareSpotifyToken = true
suite.set("test-secret", forKey: "spotify.account")
let data = try SettingsBackup().encoded()
let text = String(decoding: data, as: UTF8.self)
precondition(!text.contains("test-secret") && !text.contains("Token") && !text.contains("spotify.account"))
var raw = try JSONSerialization.jsonObject(with: data) as! [String: Any]
raw["spicyShareSpotifyToken"] = true
raw["spotify.account"] = "malicious"
raw["debugLoggingEnabled"] = true
let restored = try SettingsBackup.validated(JSONSerialization.data(withJSONObject: raw))

UserDefaults.amoledTheme = false
UserDefaults.homeHidden = []
UserDefaults.homeUnwantedShelvesHidden = false
UserDefaults.homeHiddenShelfTitles = []
UserDefaults.karaokeOptions = KaraokeOptions(textAlignment: .leading, reversedDirection: false)
UserDefaults.spicyShareSpotifyToken = false
precondition(!UserDefaults.amoledTheme, "validation must not apply anything")
restored.restore()
precondition(UserDefaults.homeHidden == [.dj, .episodeCarousels])
precondition(UserDefaults.homeUnwantedShelvesHidden && UserDefaults.amoledTheme)
precondition(UserDefaults.homeHiddenShelfTitles == ["Мой фильтр", "Other"])
precondition(UserDefaults.karaokeOptions.textAlignment == .trailing && UserDefaults.karaokeOptions.reversedDirection)
precondition(!UserDefaults.spicyShareSpotifyToken && !UserDefaults.debugLoggingEnabled)
precondition(UserDefaults.musixmatchToken == "test-secret" && suite.string(forKey: "spotify.account") == "test-secret")

func rejects(_ file: Data) { precondition((try? SettingsBackup.validated(file)) == nil) }
rejects(Data("{}".utf8))
rejects(Data(repeating: 32, count: SettingsBackup.maxBytes + 1))
for (key, value) in [("version", 2 as Any), ("format", "wrong"), ("amoled", "yes"),
                     ("hidden", ["dj","dj"]), ("hidden", ["unexpected"]),
                     ("shelfTitles", ["", "x"]), ("shelfTitles", Array(repeating: "a", count: 65))] {
    var bad = raw
    bad[key] = value
    rejects(try JSONSerialization.data(withJSONObject: bad))
}
print("Settings backup round trip, isolation and rejection tests passed")
