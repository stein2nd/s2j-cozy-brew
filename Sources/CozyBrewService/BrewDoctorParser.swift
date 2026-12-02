import Foundation

/// `brew doctor` の 1 件の Warning ブロック
public struct BrewDoctorWarning: Identifiable, Hashable, Sendable {
    /// 一覧内で一意な識別子
    public let id: String
    /// `Warning:` 行の見出し
    public let title: String
    /// 本文行（箇条書き以外）
    public let bodyLines: [String]
    /// インデント付きの子項目行
    public let items: [String]

    /// 警告ブロックを組み立てる
    public init(id: String, title: String, bodyLines: [String], items: [String]) {
        self.id = id
        self.title = title
        self.bodyLines = bodyLines
        self.items = items
    }
}

/// `brew doctor` テキスト出力のパース
public enum BrewDoctorParser {
    /// パース結果（前置き文と警告一覧）
    public struct Result: Sendable {
        /// Warning 直前の説明文
        public let preamble: String?
        /// 抽出した警告ブロック
        public let warnings: [BrewDoctorWarning]
    }

    /// 標準出力テキストを構造化する
    public static func parse(_ text: String) -> Result {
        let lines = text.components(separatedBy: .newlines)
        var preambleLines: [String] = []
        var warnings: [BrewDoctorWarning] = []
        var currentTitle: String?
        var bodyLines: [String] = []
        var items: [String] = []

        // パース途中で溜めた警告ブロックを一覧へ確定する。
        func flush() {
            guard let currentTitle else { return }
            let id = "\(currentTitle)-\(warnings.count)"
            warnings.append(
                BrewDoctorWarning(
                    id: id,
                    title: currentTitle,
                    bodyLines: bodyLines,
                    items: items
                )
            )
        }

        for rawLine in lines {
            let line = rawLine.trimmingCharacters(in: .newlines)
            if line.hasPrefix("==>") {
                continue
            }
            if line.hasPrefix("Warning:") {
                flush()
                currentTitle = line
                    .dropFirst("Warning:".count)
                    .trimmingCharacters(in: .whitespaces)
                bodyLines = []
                items = []
                continue
            }

            let trimmed = line.trimmingCharacters(in: .whitespaces)
            if trimmed.isEmpty {
                continue
            }

            if currentTitle == nil {
                if !trimmed.hasPrefix("✔") {
                    preambleLines.append(trimmed)
                }
                continue
            }

            if isItemLine(rawLine) {
                items.append(trimmed)
            } else {
                bodyLines.append(trimmed)
            }
        }
        flush()

        let preamble = preambleLines.isEmpty
            ? nil
            : preambleLines.joined(separator: "\n")

        return Result(preamble: preamble, warnings: warnings)
    }

    /// インデント付き子項目行かどうか判定する
    private static func isItemLine(_ line: String) -> Bool {
        guard line.hasPrefix("  ") || line.hasPrefix("\t") else { return false }
        let trimmed = line.trimmingCharacters(in: .whitespaces)
        guard !trimmed.isEmpty else { return false }
        return !trimmed.contains(":") && !trimmed.hasPrefix("You should")
    }
}
