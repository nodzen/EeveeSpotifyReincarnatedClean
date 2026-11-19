import Foundation

// Opt-in dumper for the configuration Spotify delivers over HTTP. On 9.2 the
// feature assignments come from remote-config-resolver/v3/configuration and the
// product state from nebula/v1/configuration/attributes; the legacy
// bootstrap/customize bodies stay captured for older builds. Bodies are copied
// before SpotifyResponsePatcher rewrites them, so the result is a Premium
// account's pristine configuration.
//
// The 9.2 remote config is a serialized ResolveResponse wrapper; its inner
// ResolveConfiguration is written as resolveconfiguration_9_2.bnk, ready to be
// dropped into EeveeSpotify.bundle. Captures live in Documents so they survive
// app relaunches and can be exported from Settings > Debug.
//
// Off until armed from Settings (or EEVEE_ENABLE_CONFIG_PROBE=1), because the
// bodies are account-specific. Diagnostic builds capture unconditionally.
enum PremiumConfigurationDumper {
    static let bundleResourceName = "resolveconfiguration_9_2.bnk"

    // Debug builds capture automatically: the variant exists to take this one
    // snapshot. Release builds only capture while armed from Settings.
    static var isArmed: Bool {
        EeveeDebug.buildEnabled
            || UserDefaults.premiumConfigurationDumpArmed
            || eeveeEnvFlag("EEVEE_ENABLE_CONFIG_PROBE")
    }

    private static let lock = NSLock()
    private static var buffers: [Int: Data] = [:]

    static func shouldProbe(_ url: URL) -> Bool {
        guard isArmed else { return false }
        return url.isRemoteConfiguration || url.isNebulaAttributes ||
            url.isBootstrap || url.isCustomize
    }

    static func append(_ data: Data, for task: URLSessionTask) {
        lock.lock(); defer { lock.unlock() }
        buffers[task.taskIdentifier, default: Data()].append(data)
    }

    static func flush(_ task: URLSessionTask, url: URL) {
        lock.lock()
        let data = buffers.removeValue(forKey: task.taskIdentifier)
        lock.unlock()

        guard let body = data, !body.isEmpty else {
            writeDebugLog("[CONFIGDUMP] \(url.path) <no-body>")
            return
        }

        let directory = dumpDirectory()
        let rawURL = directory.appendingPathComponent(rawFileName(for: url))
        do {
            try body.write(to: rawURL, options: .atomic)
        } catch {
            writeDebugLog("[CONFIGDUMP] write failed \(rawURL.path): \(error)")
            return
        }

        if url.isRemoteConfiguration {
            exportRemoteConfiguration(body, to: directory)
        } else if url.isNebulaAttributes {
            exportAccountAttributes(body, to: directory)
        }

        writeDebugLog("[CONFIGDUMP] \(url.path) bytes=\(body.count) -> \(rawURL.lastPathComponent)")
    }

    /// Files worth sharing: the ready-to-bundle snapshot and the readable
    /// summaries. Raw bodies stay behind unless the user opens the directory.
    static var exportURLs: [URL] {
        let directory = dumpDirectory()
        return [bundleResourceName, "configuration.txt", "account-attributes.txt"]
            .map { directory.appendingPathComponent($0) }
            .filter { FileManager.default.fileExists(atPath: $0.path) }
    }

    // MARK: - Export

    private static func exportRemoteConfiguration(_ body: Data, to directory: URL) {
        guard let response = try? ResolveResponse(serializedBytes: body),
              !response.configuration.assignedValues.isEmpty,
              let configuration = try? response.configuration.serializedData() else {
            writeDebugLog("[CONFIGDUMP] remote configuration did not parse; raw body kept")
            return
        }

        let url = directory.appendingPathComponent(bundleResourceName)
        do {
            try configuration.write(to: url, options: .atomic)
        } catch {
            writeDebugLog("[CONFIGDUMP] snapshot write failed \(url.path): \(error)")
            return
        }

        // BundleHelper reads the .bnk as a bare ResolveConfiguration, so prove
        // the exported file loads that way before counting the capture as good.
        guard let written = try? Data(contentsOf: url),
              let snapshot = try? ResolveConfiguration(serializedBytes: written),
              snapshot.assignedValues.count == response.configuration.assignedValues.count else {
            writeDebugLog("[CONFIGDUMP] snapshot read-back failed; file kept for inspection")
            return
        }

        let summary = configurationSummary(response.configuration, capturedAt: Date())
        try? summary.write(
            to: directory.appendingPathComponent("configuration.txt"),
            atomically: true,
            encoding: .utf8
        )
        writeDebugLog(
            "[CONFIGDUMP] premium snapshot assignments=\(response.configuration.assignedValues.count) "
            + "-> \(url.lastPathComponent)"
        )
    }

    private static func exportAccountAttributes(_ body: Data, to directory: URL) {
        guard let response = try? AccountAttributesResponse(serializedBytes: body),
              !response.accountAttributes.isEmpty else {
            writeDebugLog("[CONFIGDUMP] account attributes did not parse; raw body kept")
            return
        }

        let attributes = response.accountAttributes
        func describeAttribute(_ name: String) -> String {
            attributes[name].map { describe($0) } ?? "absent"
        }
        var lines = [
            "# EeveeSpotify account attributes dump",
            "# captured: \(ISO8601DateFormatter().string(from: Date()))",
            "# type: \(describeAttribute("type"))",
            "# player-license: \(describeAttribute("player-license"))",
            "# on-demand: \(describeAttribute("on-demand"))",
            "# key\tvalue",
        ]
        for key in attributes.keys.sorted() {
            lines.append("\(key)\t\(describe(attributes[key]!))")
        }

        try? (lines.joined(separator: "\n") + "\n").write(
            to: directory.appendingPathComponent("account-attributes.txt"),
            atomically: true,
            encoding: .utf8
        )
        writeDebugLog("[CONFIGDUMP] account attributes=\(attributes.count)")
    }

    private static func configurationSummary(
        _ configuration: ResolveConfiguration,
        capturedAt: Date
    ) -> String {
        var lines = [
            "# EeveeSpotify Premium configuration dump",
            "# captured: \(ISO8601DateFormatter().string(from: capturedAt))",
            "# assignment: \(configuration.configurationAssignmentID)",
            "# assignments: \(configuration.assignedValues.count)",
            "# scope\tname\tvalue",
        ]
        for value in configuration.assignedValues {
            lines.append("\(value.propertyID.scope)\t\(value.propertyID.name)\t\(describe(value))")
        }
        return lines.joined(separator: "\n") + "\n"
    }

    private static func describe(_ value: AssignedValue) -> String {
        switch value.structuredValue {
        case .boolValue(let bool)?: return "bool:\(bool.value)"
        case .intValue(let int)?: return "int:\(int.value)"
        case .enumValue(let enumValue)?: return "enum:\(enumValue.value)"
        case nil: return "<none>"
        }
    }

    private static func describe(_ attribute: AccountAttribute) -> String {
        switch attribute.value {
        case .boolValue(let bool)?: return "bool:\(bool)"
        case .longValue(let long)?: return "int:\(long)"
        case .stringValue(let string)?: return "string:\(string)"
        case nil: return "<none>"
        }
    }

    // MARK: - Files

    private static func rawFileName(for url: URL) -> String {
        if url.isRemoteConfiguration { return "remote-config.bin" }
        if url.isNebulaAttributes { return "account-attributes.bin" }
        if url.isBootstrap { return "bootstrap.bin" }
        if url.isCustomize { return "customize.bin" }
        return "response.bin"
    }

    private static func dumpDirectory() -> URL {
        let documents = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
        let directory = documents.appendingPathComponent("EeveePremiumConfig", isDirectory: true)
        try? FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        return directory
    }
}
