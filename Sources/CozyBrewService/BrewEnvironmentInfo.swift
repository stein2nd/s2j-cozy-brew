import CozyBrewCore
import Foundation

/// Homebrew 実行環境のスナップショット (read-only 表示用)
public struct BrewEnvironmentSnapshot: Sendable, Equatable {
    /// 検出した `brew` 実行ファイルのパス
    public let brewBinaryPath: String?
    /// Apple Silicon / Intel 等の表示ラベル
    public let architectureLabel: String?
    /// `brew --version` の出力
    public let brewVersionOutput: String?
    /// `brew config` の出力
    public let brewConfigOutput: String?
    /// `brew --prefix` の出力
    public let prefixPath: String?
    /// `brew --cellar` の出力
    public let cellarPath: String?
    /// `brew --repository` の出力
    public let repositoryPath: String?
    /// 操作履歴 JSON の保存パス
    public let operationHistoryPath: String
    /// アプリキャッシュディレクトリのパス
    public let cacheDirectoryPath: String
    /// Cozy Brew `.app` のパス
    public let appBundlePath: String?
    /// `brew` サブコマンドごとの stderr 等 (部分失敗)
    public let fetchErrors: [String: String]

    /// 表示用フィールドをまとめて保持する
    public init(
        brewBinaryPath: String?,
        architectureLabel: String?,
        brewVersionOutput: String?,
        brewConfigOutput: String?,
        prefixPath: String?,
        cellarPath: String?,
        repositoryPath: String?,
        operationHistoryPath: String,
        cacheDirectoryPath: String,
        appBundlePath: String?,
        fetchErrors: [String: String] = [:]
    ) {
        self.brewBinaryPath = brewBinaryPath
        self.architectureLabel = architectureLabel
        self.brewVersionOutput = brewVersionOutput
        self.brewConfigOutput = brewConfigOutput
        self.prefixPath = prefixPath
        self.cellarPath = cellarPath
        self.repositoryPath = repositoryPath
        self.operationHistoryPath = operationHistoryPath
        self.cacheDirectoryPath = cacheDirectoryPath
        self.appBundlePath = appBundlePath
        self.fetchErrors = fetchErrors
    }
}

/// Homebrew 環境情報を `brew` コマンドから収集する
public enum BrewEnvironmentFetcher {
    /// `brew config` 等を実行してスナップショットを組み立てる
    public static func fetch(
        brewProcess: BrewProcess,
        isBrewAvailable: Bool,
        operationHistoryPath: String,
        cacheDirectoryPath: String,
        appBundlePath: String?
    ) async -> BrewEnvironmentSnapshot {
        let located = BrewBinaryLocator.locate()
        let binaryPath = located?.path
        let archLabel = located.map(\.architecture).map(architectureLabel(for:))

        guard isBrewAvailable else {
            return BrewEnvironmentSnapshot(
                brewBinaryPath: binaryPath,
                architectureLabel: archLabel,
                brewVersionOutput: nil,
                brewConfigOutput: nil,
                prefixPath: nil,
                cellarPath: nil,
                repositoryPath: nil,
                operationHistoryPath: operationHistoryPath,
                cacheDirectoryPath: cacheDirectoryPath,
                appBundlePath: appBundlePath,
                fetchErrors: ["detection": "Homebrew is not available"]
            )
        }

        var errors: [String: String] = [:]

        async let versionTask = runBrew(brewProcess, args: ["--version"])
        async let configTask = runBrew(brewProcess, args: ["config"])
        async let prefixTask = runBrew(brewProcess, args: ["--prefix"])
        async let cellarTask = runBrew(brewProcess, args: ["--cellar"])
        async let repositoryTask = runBrew(brewProcess, args: ["--repository"])

        let versionResult = await versionTask
        let configResult = await configTask
        let prefixResult = await prefixTask
        let cellarResult = await cellarTask
        let repositoryResult = await repositoryTask

        mergeBrewResult(versionResult, key: "version", into: &errors)
        mergeBrewResult(configResult, key: "config", into: &errors)
        mergeBrewResult(prefixResult, key: "prefix", into: &errors)
        mergeBrewResult(cellarResult, key: "cellar", into: &errors)
        mergeBrewResult(repositoryResult, key: "repository", into: &errors)

        let versionOut = versionResult.output
        let configOut = configResult.output
        let prefixOut = prefixResult.output
        let cellarOut = cellarResult.output
        let repositoryOut = repositoryResult.output

        return BrewEnvironmentSnapshot(
            brewBinaryPath: binaryPath,
            architectureLabel: archLabel,
            brewVersionOutput: versionOut,
            brewConfigOutput: configOut,
            prefixPath: prefixOut,
            cellarPath: cellarOut,
            repositoryPath: repositoryOut,
            operationHistoryPath: operationHistoryPath,
            cacheDirectoryPath: cacheDirectoryPath,
            appBundlePath: appBundlePath,
            fetchErrors: errors
        )
    }

    /// アーキテクチャ列挙を人が読めるラベルに変換する
    public static func architectureLabel(for architecture: BrewBinaryLocator.BrewPath.Architecture) -> String {
        switch architecture {
        case .appleSilicon:
            "Apple Silicon"
        case .intel:
            "Intel"
        case let .custom(path):
            "Custom (\(path))"
        }
    }

    /// 1 回の `brew` 実行の成否と出力
    private struct BrewCommandResult: Sendable {
        let output: String?
        let failureMessage: String?
    }

    /// 終了コードを確認し stdout を返す
    private static func runBrew(_ process: BrewProcess, args: [String]) async -> BrewCommandResult {
        do {
            let result = try await process.run(args)
            guard result.exitCode == 0 else {
                let message = result.errorMessage.isEmpty ? "exit \(result.exitCode)" : result.errorMessage
                return BrewCommandResult(output: nil, failureMessage: message)
            }
            let trimmed = result.stdout.trimmingCharacters(in: .whitespacesAndNewlines)
            let output = trimmed.isEmpty ? nil : trimmed
            return BrewCommandResult(output: output, failureMessage: nil)
        } catch {
            return BrewCommandResult(output: nil, failureMessage: error.localizedDescription)
        }
    }

    /// 失敗したサブコマンドを `fetchErrors` 辞書へ記録する
    private static func mergeBrewResult(
        _ result: BrewCommandResult,
        key: String,
        into errors: inout [String: String]
    ) {
        if let failureMessage = result.failureMessage {
            errors[key] = failureMessage
        }
    }
}
