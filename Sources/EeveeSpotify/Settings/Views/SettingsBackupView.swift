import SwiftUI
import UniformTypeIdentifiers

private struct SettingsDocument: FileDocument {
    static var readableContentTypes: [UTType] { [.json] }
    let data: Data

    init(data: Data) { self.data = data }

    init(configuration: ReadConfiguration) throws {
        guard let data = configuration.file.regularFileContents else { throw CocoaError(.fileReadCorruptFile) }
        self.data = data
    }

    func fileWrapper(configuration: WriteConfiguration) throws -> FileWrapper {
        FileWrapper(regularFileWithContents: data)
    }
}

struct SettingsBackupView: View {
    @State private var document: SettingsDocument?
    @State private var exporting = false
    @State private var importing = false
    @State private var busy = false
    @State private var pending: SettingsBackup?
    @State private var status = ""

    var body: some View {
        List {
            Section(footer: Text("settings_backup_footer".localized)) {
                Button { exportSettings() } label: {
                    Label("settings_export".localized, systemImage: "square.and.arrow.up")
                }
                Button { importing = true } label: {
                    Label("settings_import".localized, systemImage: "square.and.arrow.down")
                }
            }
            .disabled(busy)

            if busy { ProgressView() }
            if !status.isEmpty { Text(status) }
            if let pending {
                Section(header: Text("settings_import_confirm".localized)) {
                    Button("settings_apply".localized) {
                        pending.restore()
                        self.pending = nil
                        status = "settings_import_done".localized
                    }
                    Button("Cancel".uiKitLocalized) { self.pending = nil }
                }
            }
        }
        .listStyle(GroupedListStyle())
        .fileExporter(isPresented: $exporting, document: document, contentType: .json,
                      defaultFilename: "EeveeClean-settings") { result in
            document = nil
            if case .failure(let error) = result { report(error) }
        }
        .fileImporter(isPresented: $importing, allowedContentTypes: [.json]) { result in
            switch result {
            case .failure(let error): report(error)
            case .success(let url): load(url)
            }
        }
    }

    private func report(_ error: Error) {
        if (error as NSError).code != NSUserCancelledError { status = "settings_backup_error".localized }
    }

    private func exportSettings() {
        pending = nil
        status = ""
        do {
            document = try SettingsDocument(data: SettingsBackup().encoded())
            exporting = true
        } catch { report(error) }
    }

    private func load(_ url: URL) {
        pending = nil
        status = ""
        busy = true
        DispatchQueue.global(qos: .userInitiated).async {
            let result = Result {
                let scoped = url.startAccessingSecurityScopedResource()
                defer { if scoped { url.stopAccessingSecurityScopedResource() } }
                let file = try FileHandle(forReadingFrom: url)
                defer { try? file.close() }
                let data = try file.read(upToCount: SettingsBackup.maxBytes + 1) ?? Data()
                return try SettingsBackup.validated(data)
            }
            DispatchQueue.main.async {
                busy = false
                switch result {
                case .success(let backup): pending = backup
                case .failure(let error): report(error)
                }
            }
        }
    }
}
