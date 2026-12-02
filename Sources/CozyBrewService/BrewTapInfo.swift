import Foundation

/// `brew tap-info <tap> --json` の 1 行 (v1)
public struct BrewTapInfoRecord: Codable, Sendable {
    /// Tap 名
    public let name: String
    /// Tap が提供する Formula 名一覧
    public let formulaNames: [String]?
    /// Tap が提供する Cask トークン一覧
    public let caskTokens: [String]?

    /// Tap 情報レコードを保持する
    public init(name: String, formulaNames: [String]? = nil, caskTokens: [String]? = nil) {
        self.name = name
        self.formulaNames = formulaNames
        self.caskTokens = caskTokens
    }

    private enum CodingKeys: String, CodingKey {
        case name
        case formulaNames = "formula_names"
        case caskTokens = "cask_tokens"
    }
}

/// untap 確認ダイアログ用の要約
public struct TapRemovalSummary: Sendable, Equatable {
    /// Tap 内の Formula 数
    public let formulaCount: Int
    /// Tap 内の Cask 数
    public let caskCount: Int
    /// この Tap 由来でローカルに入っている名前
    public let installedNames: [String]

    /// ダイアログ表示用の件数と名前を保持する
    public init(formulaCount: Int, caskCount: Int, installedNames: [String]) {
        self.formulaCount = formulaCount
        self.caskCount = caskCount
        self.installedNames = installedNames
    }
}

/// `brew tap-info` JSON の解釈
public enum BrewTapInfo {
    /// `brew tap-info` の JSON をパースし、インストール済みパッケージと照合する
    public static func removalSummary(
        record: BrewTapInfoRecord,
        installedPackages: [Package]
    ) -> TapRemovalSummary {
        let formulaNames = record.formulaNames ?? []
        let caskTokens = record.caskTokens ?? []
        let installedSet = Set(installedPackages.map(\.fullName))
        let installedFromTap = (formulaNames + caskTokens).filter { installedSet.contains($0) }
        return TapRemovalSummary(
            formulaCount: formulaNames.count,
            caskCount: caskTokens.count,
            installedNames: installedFromTap.sorted()
        )
    }
}
