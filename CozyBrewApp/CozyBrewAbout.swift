import CozyBrewUIComponents
import Foundation

/// About ウィンドウに渡す文言・バンドル内リソース名・外部リンクをまとめる。
enum CozyBrewAbout {
    /// About 画面で表示する GPL 全文のリソース名。
    static let licenseResourceName = "LICENSE.txt"

    /// 同梱 OSS 一覧（Acknowledgements）のリソース名。
    static let acknowledgementsResourceName = "ACKNOWLEDGEMENTS.md"

    /// About ヘッダー下段リンクの表示タイトル。
    static let primaryLinkTitle = "GitHub Repository"
    /// About ヘッダー下段リンクの URL。
    static let primaryLinkURL = URL(string: "https://github.com/stein2nd/s2j-cozy-brew")!

    /// About 本文（Markdown）。アプリ名・バージョン等は `AboutView` 側で表示する。
    static var markdown: String {
        "\(CozyBrewL10n.aboutMarkdown)\n\n---\n\n\(CozyBrewL10n.aboutAcknowledgementsGuidance)"
    }
}
