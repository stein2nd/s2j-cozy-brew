import Foundation

/// Cozy Brew アプリ専用の `UserDefaults` (Settings 画面の正本)
public enum CozyBrewAppSettings {
    /// 設定用 `UserDefaults` のスイート名
    public static let suiteName = CakebrewMigration.cozyBrewUserDefaultsSuite
    private static let telemetryOptInKey = "cozybrew.telemetry.opt_in"

    /// アプリ設定の読み書き先
    public static var defaults: UserDefaults {
        UserDefaults(suiteName: suiteName) ?? .standard
    }

    /// 匿名統計の opt-in。未実装のため現状はどこにも送信しない (デフォルトオフ)
    public static var isTelemetryOptIn: Bool {
        get { defaults.bool(forKey: telemetryOptInKey) }
        set { defaults.set(newValue, forKey: telemetryOptInKey) }
    }
}

public extension CakebrewMigration {
    /// Cakebrew 移行 UI の状態
    enum Status: Sendable, Equatable {
        /// レガシー設定が見つからない
        case noLegacyFound
        /// 設定はあるが未インポート
        case legacyAvailableNotImported
        /// インポート済み
        case importCompleted
    }

    /// 移行ダイアログを出すべき状態を判定する
    static func currentStatus() -> Status {
        guard detectLegacyPreferences() != nil else { return .noLegacyFound }
        if hasCompletedMigration() {
            return .importCompleted
        }
        return .legacyAvailableNotImported
    }
}
