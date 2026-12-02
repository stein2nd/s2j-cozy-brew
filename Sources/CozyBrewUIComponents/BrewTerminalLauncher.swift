import AppKit
import Foundation

/// ターミナル起動や AppleScript 失敗時のエラー
public enum BrewTerminalLauncherError: LocalizedError {
    case appleScriptFailed(String)

    /// エラー内容をユーザー向けに説明する
    public var errorDescription: String? {
        switch self {
        case let .appleScriptFailed(detail):
            "Could not open Terminal: \(detail)"
        }
    }
}

/// クリップボードと Terminal (Apple Events) へのコマンド委譲
public enum BrewTerminalLauncher {
    /// コマンド文字列をクリップボードにコピーする
    @MainActor
    public static func copyToPasteboard(_ command: String) {
        let pasteboard = NSPasteboard.general
        pasteboard.clearContents()
        pasteboard.setString(command, forType: .string)
    }

    /// クリップボードにコピーし、Terminal でコマンドを実行する
    @MainActor
    public static func copyAndRunInTerminal(command: String) throws {
        copyToPasteboard(command)
        try runAppleScriptOpeningTerminal(with: command)
    }

    /// AppleScript で Terminal を前面に出し、エスケープ済みコマンドを実行する
    private static func runAppleScriptOpeningTerminal(with command: String) throws {
        let escaped = appleScriptEscaped(command)
        let source = """
        tell application "Terminal"
            activate
            do script "\(escaped)"
        end tell
        """
        var errorInfo: NSDictionary?
        guard let script = NSAppleScript(source: source) else {
            throw BrewTerminalLauncherError.appleScriptFailed("Invalid AppleScript")
        }
        script.executeAndReturnError(&errorInfo)
        if let errorInfo {
            let message = (errorInfo[NSAppleScript.errorMessage] as? String) ?? String(describing: errorInfo)
            throw BrewTerminalLauncherError.appleScriptFailed(message)
        }
    }

    /// AppleScript 文字列リテラルに埋め込めるようバックスラッシュと引用符をエスケープする
    private static func appleScriptEscaped(_ value: String) -> String {
        value
            .replacingOccurrences(of: "\\", with: "\\\\")
            .replacingOccurrences(of: "\"", with: "\\\"")
    }
}
