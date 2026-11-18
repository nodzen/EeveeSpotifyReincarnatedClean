import Foundation

// Off-by-default debug probe: dumps the raw remote-configuration bodies
// (9.2 remote-config-resolver / nebula attributes, plus the legacy 9.1
// bootstrap / customize responses) to the app tmp dir before any rewriting,
// so a Premium account's pristine configuration can be captured for a new
// bundled snapshot. Flip `enabled` (or set EEVEE_ENABLE_CONFIG_PROBE=1) to
// capture, then flip back before shipping.
enum RemoteConfigResponseProbe {
    // Body dumps are opt-in even in a debug build because they carry
    // account-specific configuration and product state.
    static var enabled: Bool = EeveeDebug.enabled && eeveeEnvFlag("EEVEE_ENABLE_CONFIG_PROBE")

    private static let lock = NSLock()
    private static var buffers: [Int: Data] = [:]
    private static var dumpDirReady = false
    private static var sequence: Int = 0

    static func shouldProbe(_ url: URL) -> Bool {
        guard enabled else { return false }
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
        sequence += 1
        let seq = sequence
        lock.unlock()
        guard let body = data, !body.isEmpty else {
            NSLog("[CONFIGDUMP] %@ <no-body>", url.path)
            return
        }

        let dir = ensureDumpDir()
        let slug = url.path.replacingOccurrences(of: "/", with: "_")
        let filename = "\(String(format: "%03d", seq))\(slug).bin"
        let fullPath = (dir as NSString).appendingPathComponent(filename)
        do {
            try body.write(to: URL(fileURLWithPath: fullPath))
        } catch {
            NSLog("[CONFIGDUMP] write-failed %@: %@", fullPath, "\(error)")
            return
        }
        writeDebugLog("[CONFIGDUMP] \(url.path) bytes=\(body.count) -> \(fullPath)")
    }

    private static func ensureDumpDir() -> String {
        let dir = (NSTemporaryDirectory() as NSString).appendingPathComponent("eevee_remoteconfig")
        if !dumpDirReady {
            try? FileManager.default.createDirectory(atPath: dir, withIntermediateDirectories: true)
            dumpDirReady = true
            writeDebugLog("[CONFIGDUMP] dump dir = \(dir)")
        }
        return dir
    }
}
