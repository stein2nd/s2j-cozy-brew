import Foundation

/// brew コマンド実行結果
public struct BrewResult {
    /// コマンドの標準出力の全文。
    public let stdout: String
    /// コマンドの標準エラーの全文。
    public let stderr: String
    /// プロセスの終了コード。
    public let exitCode: Int32

    /// 出力文字列と終了コードから結果を作る。
    public init(stdout: String, stderr: String, exitCode: Int32) {
        self.stdout = stdout
        self.stderr = stderr
        self.exitCode = exitCode
    }

    /// 実行が成功したかどうか
    public var isSuccess: Bool {
        exitCode == 0
    }

    /// エラーメッセージ (stderr が空の場合は stdout から取得)
    public var errorMessage: String {
        if !stderr.isEmpty {
            return stderr
        }
        return stdout
    }
}
