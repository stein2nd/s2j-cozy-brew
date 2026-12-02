import Foundation

/// `Package` の表示用文字列を Foundation 型として正規化する
enum PackageText {
    /// 空白のみなら空文字、それ以外はトリムした値を返す
    static func normalizeRequired(_ value: String) -> String {
        normalizeOptional(value) ?? ""
    }

    /// 前後空白を除き、空なら `nil` を返す
    static func normalizeOptional(_ value: String?) -> String? {
        guard let value else { return nil }
        let trimmed = String(value).trimmingCharacters(in: .whitespacesAndNewlines)
        return trimmed.isEmpty ? nil : trimmed
    }
}
