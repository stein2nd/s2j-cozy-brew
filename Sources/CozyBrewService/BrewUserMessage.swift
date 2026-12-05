import Foundation

/// brew 連携向けの非ローカライズ定数（ユーザー向け文言は `CozyBrewL10n`）
public enum BrewUserMessage {
    /// システム設定「アプリの管理」 (App Management) へのショートカット
    public static let appManagementSettingsURL =
        URL(string: "x-apple.systempreferences:com.apple.settings.PrivacySecurity.extension?AppMgmt")
}
