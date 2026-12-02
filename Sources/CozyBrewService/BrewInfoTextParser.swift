import Foundation

/// `brew info` のプレーンテキストから、JSON に無いセクションを抽出する
public enum BrewInfoTextParser {
    /// 抽出した `brew info` テキストセクション
    public struct ParsedSections: Sendable, Hashable {
        /// インストール済み Keg の行
        public let installedKegLines: [String]
        /// Options セクションのフラグと説明
        public let optionLines: [BrewInfoOptionLine]
        /// Analytics セクションの行
        public let analyticsLines: [String]

        /// 空または指定された各セクション行で初期化する
        public init(
            installedKegLines: [String] = [],
            optionLines: [BrewInfoOptionLine] = [],
            analyticsLines: [String] = []
        ) {
            self.installedKegLines = installedKegLines
            self.optionLines = optionLines
            self.analyticsLines = analyticsLines
        }
    }

    /// `brew info` の 1 行オプション（`--foo` と説明文）
    public struct BrewInfoOptionLine: Sendable, Hashable {
        /// インストール時フラグ
        public let flag: String
        /// フラグの説明
        public let description: String

        /// オプション行を保持する
        public init(flag: String, description: String) {
            self.flag = flag
            self.description = description
        }
    }

    /// `brew info` 標準出力をパースする
    public static func parse(stdout: String) -> ParsedSections {
        let lines = stdout
            .split(whereSeparator: \.isNewline)
            .map { String($0) }

        let installed = sectionBody(
            in: lines,
            headers: ["==> Installed Kegs and Versions", "==> Installed Versions", "==> Installed Kegs"]
        )
        let options = parseOptions(sectionBody(in: lines, headers: ["==> Options"]))
        let analytics = sectionBody(in: lines, headers: ["==> Analytics"])

        return ParsedSections(
            installedKegLines: installed,
            optionLines: options,
            analyticsLines: analytics
        )
    }

    /// 見出しの直後から次の `==>` 見出しまでの本文行を取り出す
    private static func sectionBody(in lines: [String], headers: [String]) -> [String] {
        guard let startIndex = lines.firstIndex(where: { line in
            headers.contains(where: { line.hasPrefix($0) })
        }) else {
            return []
        }
        var body: [String] = []
        for index in lines.index(after: startIndex) ..< lines.count {
            let line = lines[index]
            if line.hasPrefix("==> ") {
                break
            }
            let trimmed = line.trimmingCharacters(in: .whitespacesAndNewlines)
            if trimmed.isEmpty {
                continue
            }
            body.append(trimmed)
        }
        return body
    }

    /// Options セクションの行をフラグと説明のペアに分解する
    private static func parseOptions(_ lines: [String]) -> [BrewInfoOptionLine] {
        var options: [BrewInfoOptionLine] = []
        var index = 0
        while index < lines.count {
            let flag = lines[index].trimmingCharacters(in: .whitespacesAndNewlines)
            if flag.hasPrefix("--") {
                let nextLine = index + 1 < lines.count ? lines[index + 1] : ""
                let next = nextLine.trimmingCharacters(in: .whitespacesAndNewlines)
                if !next.isEmpty, !next.hasPrefix("--") {
                    options.append(BrewInfoOptionLine(flag: flag, description: next))
                    index += 2
                    continue
                }
                options.append(BrewInfoOptionLine(flag: flag, description: ""))
            }
            index += 1
        }
        return options
    }
}

/// パッケージ詳細の CLI 寄せ表示 (`brew info` 補完)
public struct PackageInfoExtras: Sendable, Hashable {
    /// stable / HEAD 等の一行要約
    public let versionSummary: String?
    /// インストール済み Keg の表示行
    public let installedKegLines: [String]
    /// インストールオプション一覧
    public let options: [BrewInfoTextParser.BrewInfoOptionLine]
    /// ランタイム依存の行
    public let runtimeDependencies: [BrewRuntimeDependencyLine]
    /// Analytics セクションの行
    public let analyticsLines: [String]

    /// 詳細表示用の補足フィールドをまとめる
    public init(
        versionSummary: String? = nil,
        installedKegLines: [String] = [],
        options: [BrewInfoTextParser.BrewInfoOptionLine] = [],
        runtimeDependencies: [BrewRuntimeDependencyLine] = [],
        analyticsLines: [String] = []
    ) {
        self.versionSummary = versionSummary
        self.installedKegLines = installedKegLines
        self.options = options
        self.runtimeDependencies = runtimeDependencies
        self.analyticsLines = analyticsLines
    }
}

/// ランタイム依存 1 行分の表示情報
public struct BrewRuntimeDependencyLine: Sendable, Hashable {
    /// 依存 Formula 名
    public let name: String
    /// ローカルにインストール済みか
    public let isInstalled: Bool
    /// 直接宣言された依存か
    public let declaredDirectly: Bool

    /// 依存行を組み立てる
    public init(name: String, isInstalled: Bool, declaredDirectly: Bool) {
        self.name = name
        self.isInstalled = isInstalled
        self.declaredDirectly = declaredDirectly
    }
}

/// `brew info` JSON とテキストから `PackageInfoExtras` を組み立てる
public enum PackageInfoExtrasBuilder {
    /// `versions` オブジェクトを CLI 風の一行文字列にする
    public static func versionSummary(from versions: BrewFormulaVersions?) -> String? {
        guard let versions else { return nil }
        var parts: [String] = []
        if let stable = versions.stable, !stable.isEmpty {
            var segment = "stable \(stable)"
            if versions.bottle == true {
                segment += " (bottled)"
            }
            parts.append(segment)
        }
        if let head = versions.head, !head.isEmpty {
            parts.append(head)
        }
        guard !parts.isEmpty else { return nil }
        return parts.joined(separator: ", ")
    }

    /// JSON の runtime 依存を表示行に変換する
    public static func runtimeLines(
        from records: [FormulaRuntimeDependency],
        installedNames: Set<String>
    ) -> [BrewRuntimeDependencyLine] {
        records.map { dep in
            BrewRuntimeDependencyLine(
                name: dep.fullName,
                isInstalled: installedNames.contains(dep.fullName),
                declaredDirectly: dep.declaredDirectly ?? false
            )
        }
    }

    /// テキスト解析行が空ならインストール済みバージョンから Keg 行を合成する
    public static func mergeInstalledKegLines(
        textLines: [String],
        formulaName: String,
        linkedKeg: String?,
        installedVersions: [String]
    ) -> [String] {
        if !textLines.isEmpty {
            return textLines
        }
        guard !installedVersions.isEmpty else { return [] }
        return installedVersions.map { version in
            let linked = linkedKeg == version ? " [Linked]" : ""
            return "\(formulaName) \(version)\(linked)"
        }
    }
}

/// `brew info --json=v2` の `versions` オブジェクト
public struct BrewFormulaVersions: Codable, Sendable, Hashable {
    /// stable チャンネルのバージョン
    public let stable: String?
    /// HEAD ビルドのラベル
    public let head: String?
    /// bottled かどうか
    public let bottle: Bool?

    /// バージョン各フィールドを保持する
    public init(stable: String? = nil, head: String? = nil, bottle: Bool? = nil) {
        self.stable = stable
        self.head = head
        self.bottle = bottle
    }

    private enum CodingKeys: String, CodingKey {
        case stable
        case head
        case bottle
    }

    /// 型が混在する JSON からゆるくデコードする
    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        stable = JSONLenient.decodeString(from: container, forKey: .stable)
        head = JSONLenient.decodeString(from: container, forKey: .head)
        bottle = try container.decodeIfPresent(Bool.self, forKey: .bottle)
    }
}

/// インストール済み Keg 行の runtime 依存 (JSON)
public struct FormulaRuntimeDependency: Codable, Sendable, Hashable {
    /// Formula の full_name
    public let fullName: String
    /// 直接宣言された依存か（省略時は nil）
    public let declaredDirectly: Bool?

    private enum CodingKeys: String, CodingKey {
        case fullName = "full_name"
        case declaredDirectly = "declared_directly"
    }

    /// 依存レコードを保持する
    public init(fullName: String, declaredDirectly: Bool? = nil) {
        self.fullName = fullName
        self.declaredDirectly = declaredDirectly
    }
}

/// `brew info` の `installed[]` 1 行 (runtime_dependencies を含む)
public struct FormulaInstalledKegRecord: Codable, Sendable {
    /// インストールされているバージョン文字列
    public let version: String
    /// ユーザーが明示的にインストールしたか
    public let installedOnRequest: Bool?
    /// 依存として入ったか
    public let installedAsDependency: Bool?
    /// この Keg のランタイム依存
    public let runtimeDependencies: [FormulaRuntimeDependency]?

    private enum CodingKeys: String, CodingKey {
        case version
        case installedOnRequest = "installed_on_request"
        case installedAsDependency = "installed_as_dependency"
        case runtimeDependencies = "runtime_dependencies"
    }

    /// Homebrew JSON から Keg 1 行をデコードする
    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        version = JSONLenient.decodeString(from: container, forKey: .version) ?? ""
        installedOnRequest = try container.decodeIfPresent(Bool.self, forKey: .installedOnRequest)
        installedAsDependency = try container.decodeIfPresent(Bool.self, forKey: .installedAsDependency)
        runtimeDependencies = try container.decodeIfPresent(
            [FormulaRuntimeDependency].self,
            forKey: .runtimeDependencies
        )
    }

    /// 一覧用の `InstalledVersion` に変換する
    public func asInstalledVersion() -> InstalledVersion {
        InstalledVersion(
            version: version,
            installedOnRequest: installedOnRequest ?? false,
            installedAsDependency: installedAsDependency ?? false
        )
    }
}
