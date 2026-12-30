import SwiftUI

struct HomeSettingsView: View {
    let openEditor: (HomeHiddenShelfTitlesView) -> Void
    @State private var hidden = Set(UserDefaults.homeHidden)
    @State private var unwantedShelvesHidden = UserDefaults.homeUnwantedShelvesHidden
    @State private var hiddenTitles = HomeShelfPolicy.sanitizedTitles(UserDefaults.homeHiddenShelfTitles)

    var body: some View {
        List {
            Section(header: Text("home_hide".localized), footer: Text("restart_is_required_description".localized)) {
                ForEach([HomePart.pills, .shortcuts, .promos, .previews, .dj], id: \.self) { toggle($0) }
            }
            Section(footer: Text("home_episode_carousels_footer".localized)) {
                toggle(.episodeCarousels)
            }
            Section(footer: Text("home_unwanted_shelves_footer".localized)) {
                Toggle("home_unwanted_shelves".localized, isOn: $unwantedShelvesHidden)
                Button("home_hidden_shelf_titles".localized) {
                    openEditor(HomeHiddenShelfTitlesView(titles: $hiddenTitles))
                }
            }
            if !hidden.isEmpty || unwantedShelvesHidden || hiddenTitles != HomeShelfPolicy.defaultHiddenTitles {
                Section {
                    Button("home_reset".localized) {
                        hidden = []
                        unwantedShelvesHidden = false
                        hiddenTitles = HomeShelfPolicy.defaultHiddenTitles
                    }
                }
            }
            SpacerView()
        }
        .listStyle(GroupedListStyle())
        .onChange(of: hidden) { UserDefaults.homeHidden = HomePart.allCases.filter($0.contains) }
        .onChange(of: unwantedShelvesHidden) { UserDefaults.homeUnwantedShelvesHidden = $0 }
        .onChange(of: hiddenTitles) { UserDefaults.homeHiddenShelfTitles = HomeShelfPolicy.sanitizedTitles($0) }
    }

    private func toggle(_ part: HomePart) -> some View {
        Toggle("home_\(part.rawValue)".localized, isOn: Binding(
            get: { hidden.contains(part) },
            set: { if $0 { hidden.insert(part) } else { hidden.remove(part) } }
        ))
    }
}
