import AppKit

/// 同一 bundle ID のプロセスが既にいる場合は前面化して自プロセスを終了する。
@MainActor
enum SingleInstanceLaunchGuard {
    /// 別インスタンスへ譲って終了する場合は `true`。
    @discardableResult
    static func terminateIfAnotherInstanceIsRunning() -> Bool {
        guard let bundleID = Bundle.main.bundleIdentifier else {
            return false
        }
        let current = NSRunningApplication.current
        let others = NSRunningApplication.runningApplications(withBundleIdentifier: bundleID)
            .filter { $0.processIdentifier != current.processIdentifier }

        guard let existing = others.first else {
            return false
        }

        existing.activate(options: [.activateAllWindows])
        NSApp.terminate(nil)
        return true
    }
}
