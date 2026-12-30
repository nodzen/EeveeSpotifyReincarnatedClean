import SwiftUI
import UIKit

struct EeveeSettingsView: View {
    let navigationController: UINavigationController
    static let spotifyAccentColor = Color(hex: "#1ed760")
    
    @State private var query = ""
    @State private var hasShownCommonIssuesTip = UserDefaults.hasShownCommonIssuesTip
    @State private var isClearingData = false
    @State private var debugLoggingEnabled = UserDefaults.debugLoggingEnabled
    @State private var premiumConfigDumpArmed = UserDefaults.premiumConfigurationDumpArmed

    private func confirmDestructive(
        title: String,
        message: String,
        confirmTitle: String,
        onConfirm: @escaping () -> Void
    ) {
        let alert = UIAlertController(title: title, message: message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "Cancel".uiKitLocalized, style: .cancel))
        alert.addAction(UIAlertAction(title: confirmTitle, style: .destructive) { _ in
            onConfirm()
        })
        WindowHelper.shared.present(alert)
    }

    private func share(_ items: [Any]) {
        let activityVC = UIActivityViewController(activityItems: items, applicationActivities: nil)
        guard let host = WindowHelper.shared.topViewController else { return }
        if let popover = activityVC.popoverPresentationController {
            popover.sourceView = host.view
            popover.sourceRect = CGRect(x: host.view.bounds.midX, y: host.view.bounds.midY, width: 0, height: 0)
        }
        host.present(activityVC, animated: true)
    }

    private func pushSettingsController(with view: any View, title: String) {
        let viewController = EeveeSettingsViewController(
            navigationController.view.frame,
            settingsView: AnyView(view),
            navigationTitle: title
        )
        navigationController.pushViewController(viewController, animated: true)
    }
    
    init(navigationController: UINavigationController) {
        self.navigationController = navigationController
        UIView.appearance().tintColor = UIColor(EeveeSettingsView.spotifyAccentColor)
    }

    private func open(_ page: SettingsPage) {
        let title = page.rawValue.localized
        switch page {
        case .patching: pushSettingsController(with: EeveePatchingSettingsView(), title: title)
        case .lyrics: pushSettingsController(with: EeveeLyricsSettingsView(), title: title)
        case .home:
            pushSettingsController(with: HomeSettingsView { editor in
                pushSettingsController(with: editor, title: "home_hidden_shelf_titles".localized)
            }, title: title)
        case .customization: pushSettingsController(with: EeveeUISettingsView(), title: title)
        case .experiments: pushSettingsController(with: EeveeExperimentsSettingsView(), title: title)
        case .sponsorblock: pushSettingsController(with: SponsorBlockSettingsView(), title: title)
        case .appIcon: pushSettingsController(with: EeveeAppIconPickerView(), title: title)
        case .backup: pushSettingsController(with: SettingsBackupView(), title: title)
        case .miscellaneous: pushSettingsController(with: EeveeMiscellaneousSettingsView(), title: title)
        }
    }

    private func icon(for page: SettingsPage) -> (Color, String) {
        switch page {
        case .patching: return (.orange, "hammer.fill")
        case .lyrics: return (.blue, "quote.bubble.fill")
        case .home: return (.green, "house.fill")
        case .customization: return (Color(hex: "#64D2FF"), "paintpalette.fill")
        case .experiments: return (.purple, "testtube.2")
        case .sponsorblock: return (.red, "forward.end.fill")
        case .appIcon: return (.pink, "app.badge.fill")
        case .backup: return (Color(hex: "#32B4A0"), "externaldrive.fill")
        case .miscellaneous: return (.gray, "ellipsis.circle.fill")
        }
    }

    private var searchField: some View {
        HStack {
            Image(systemName: "magnifyingglass").foregroundColor(.secondary)
            TextField("settings_search".localized, text: $query)
                .autocapitalization(.none)
                .disableAutocorrection(true)
            if !query.isEmpty {
                Button { query = "" } label: {
                    Image(systemName: "xmark.circle.fill").foregroundColor(.secondary)
                }
                .buttonStyle(BorderlessButtonStyle())
                .accessibilityLabel(Text("settings_clear_search".localized))
            }
        }
    }

    var body: some View {
        let results = SettingsPage.results(query: query, modern: EeveeSpotify.isSpotify91OrNewer) { $0.localized }
        return List {
            EeveeSettingsVersionView()
            searchField
            if query.isEmpty {
                if !hasShownCommonIssuesTip {
                    CommonIssuesTipView {
                        hasShownCommonIssuesTip = true
                        UserDefaults.hasShownCommonIssuesTip = true
                    }
                }
            }

            ForEach(results, id: \.page) { result in
                let (color, symbol) = icon(for: result.page)
                Button { open(result.page) } label: {
                    NavigationSectionView(color: color, title: result.page.rawValue.localized,
                                          imageSystemName: symbol, detail: result.detail)
                }
            }
            if results.isEmpty {
                Text("settings_no_matches".localized).foregroundColor(.secondary)
            }
            if query.isEmpty { maintenance }
        }
        .listStyle(GroupedListStyle())
        .animation(.default, value: isClearingData)
        .animation(.default, value: hasShownCommonIssuesTip)
        .onAppear {
            WindowHelper.shared.overrideUserInterfaceStyle(.dark)
        }
    }

    @ViewBuilder
    private var maintenance: some View {
        DisclosureGroup("debug_title".localized) {
            Toggle(
                "debug_file_logging".localized,
                isOn: $debugLoggingEnabled
            )

            Toggle("capture_premium_config".localized, isOn: $premiumConfigDumpArmed)
                .onChange(of: premiumConfigDumpArmed) { armed in
                    UserDefaults.premiumConfigurationDumpArmed = armed
                    writeDebugLog("Premium configuration capture \(armed ? "armed" : "disarmed")")
                }

            Text("capture_config_hint".localized)
                .font(.caption)
                .foregroundColor(.secondary)

            Button {
                let dumpURLs = PremiumConfigurationDumper.exportURLs
                guard !dumpURLs.isEmpty else {
                    PopUpHelper.showPopUp(
                        message: "capture_config_empty".localized,
                        buttonText: "OK"
                    )
                    return
                }
                share(dumpURLs)
            } label: {
                HStack {
                    Image(systemName: "square.and.arrow.up")
                    Text("export_premium_config".localized)
                }
            }

            Button {
                let logPath = eeveeDebugLogURL().path
                guard FileManager.default.fileExists(atPath: logPath),
                      let logData = FileManager.default.contents(atPath: logPath),
                      logData.count > 0 else {
                    PopUpHelper.showPopUp(message: "no_debug_log_found".localized, buttonText: "no_debug_log_found_ok".localized)
                    return
                }
                share([URL(fileURLWithPath: logPath)])
            } label: {
                HStack {
                    Image(systemName: "square.and.arrow.up")
                    Text("export_debug_log".localized)
                }
            }

            Button {
                let logPath = eeveeDebugLogURL().path
                try? "".write(toFile: logPath, atomically: true, encoding: .utf8)
                if debugLoggingEnabled {
                    writeDebugLog("Log cleared by user")
                }
                PopUpHelper.showPopUp(message: "debug_log_cleared".localized, buttonText: "debug_log_cleared_ok".localized)
            } label: {
                HStack {
                    Image(systemName: "trash")
                    Text("clear_debug_log".localized)
                }
                .foregroundColor(.red)
            }

            Button {
                confirmDestructive(
                    title: "reset_tweak_settings".localized,
                    message: "reset_tweak_hint".localized,
                    confirmTitle: "reset_tweak_settings".localized
                ) {
                    isClearingData = true

                    DispatchQueue.global(qos: .userInitiated).async {
                        OfflineHelper.resetTweakSettings(clearCaches: true)

                        DispatchQueue.main.async {
                            exitApplication()
                        }
                    }
                }
            } label: {
                HStack {
                    Image(systemName: "arrow.counterclockwise.circle.fill")
                    Text("reset_tweak_settings".localized)
                }
                .foregroundColor(.red)
            }
        }
        .onChange(of: debugLoggingEnabled) { enabled in
            UserDefaults.debugLoggingEnabled = enabled
            if enabled {
                writeDebugLog("File logging enabled by user")
            }
        }

        Section(footer: Text("reset_data_description".localized)) {
            Button {
                confirmDestructive(
                    title: "reset_data".localized,
                    message: "reset_data_description".localized,
                    confirmTitle: "reset_data".localized
                ) {
                    isClearingData = true

                    DispatchQueue.global(qos: .userInitiated).async {
                        OfflineHelper.resetData(clearCaches: true)

                        DispatchQueue.main.async {
                            exitApplication()
                        }
                    }
                }
            } label: {
                if isClearingData {
                    ProgressView()
                }
                else {
                    Text("reset_data".localized)
                }
            }
        }

        Section(footer: Text("resetFooter".localized)) {
            Button {
                confirmDestructive(
                    title: "resetButtonTitle".localized,
                    message: "fullResetSubtitle".localized,
                    confirmTitle: "resetButtonTitle".localized
                ) {
                    isClearingData = true
                    DispatchQueue.global(qos: .userInitiated).async {
                        FullResetHelper.wipeSpotifyState()
                        DispatchQueue.main.async {
                            exitApplication()
                        }
                    }
                }
            } label: {
                HStack {
                    Image(systemName: "exclamationmark.triangle.fill")
                    Text("resetButtonTitle".localized)
                }
                .foregroundColor(.red)
            }
        }

        Section {
            Color.clear
                .frame(height: 90)
                .listRowBackground(Color.clear)
                .listRowInsets(EdgeInsets())
        }
    }
}
