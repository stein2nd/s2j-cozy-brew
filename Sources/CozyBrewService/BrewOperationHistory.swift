import Foundation

/// CozyBrew が記録する操作履歴 (インストール・Tap 等)
public struct BrewOperationRecord: Codable, Identifiable, Sendable, Hashable {
    /// 操作の種類
    public enum Kind: String, Codable, Sendable {
        /// パッケージのインストール
        case install
        /// パッケージのアンインストール
        case uninstall
        /// 単体アップグレード
        case upgrade
        /// 一括アップグレード
        case upgradeAll
        /// Tap の追加
        case tap
        /// Tap の削除
        case untap
        /// 他アプリからの移行
        case migration
    }

    /// レコードの一意 ID
    public let id: UUID
    /// 操作日時
    public let date: Date
    /// 操作種別
    public let kind: Kind
    /// 一覧用の短いタイトル
    public let title: String
    /// 補足説明（任意）
    public let detail: String?

    /// 新しい操作履歴行を作る
    public init(
        id: UUID = UUID(),
        date: Date = Date(),
        kind: Kind,
        title: String,
        detail: String? = nil
    ) {
        self.id = id
        self.date = date
        self.kind = kind
        self.title = title
        self.detail = detail
    }
}

/// `Application Support` 配下に JSON で永続化する操作履歴ストア
public struct BrewOperationHistoryStore: Sendable {
    private static let maxEntries = 500
    private let fileURL: URL

    /// 履歴 JSON の保存先 URL
    public var persistenceFileURL: URL {
        fileURL
    }

    /// 既定または指定パスでストアを初期化する
    public init(fileURL: URL? = nil) {
        if let fileURL {
            self.fileURL = fileURL
        } else {
            let base = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask).first
                ?? FileManager.default.temporaryDirectory
            let directory = base.appendingPathComponent("S2JCozyBrew", isDirectory: true)
            self.fileURL = directory.appendingPathComponent("operation-history.json")
        }
    }

    /// ディスクから履歴を読み込み、新しい順に並べる
    public func load() -> [BrewOperationRecord] {
        guard let data = try? Data(contentsOf: fileURL) else {
            return []
        }
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        guard let records = try? decoder.decode([BrewOperationRecord].self, from: data) else {
            return []
        }
        return records.sorted { $0.date > $1.date }
    }

    /// 件数上限を守りつつ履歴をディスクへ保存する
    public func save(_ records: [BrewOperationRecord]) throws {
        let directory = fileURL.deletingLastPathComponent()
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        let trimmed = Array(records.sorted { $0.date > $1.date }.prefix(Self.maxEntries))
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
        encoder.dateEncodingStrategy = .iso8601
        let data = try encoder.encode(trimmed)
        try data.write(to: fileURL, options: [.atomic])
    }

    /// 先頭に 1 件追加して保存し、再読込した配列を返す
    public func append(
        _ record: BrewOperationRecord,
        to existing: [BrewOperationRecord]
    ) throws -> [BrewOperationRecord] {
        let next = [record] + existing
        try save(next)
        return load()
    }

    /// Cakebrew 由来の履歴を重複なくマージして保存する
    public func mergeCakebrewImported(
        _ imported: [BrewOperationRecord],
        into existing: [BrewOperationRecord]
    ) throws -> [BrewOperationRecord] {
        let existingIDs = Set(existing.map(\.id))
        let novel = imported.filter { !existingIDs.contains($0.id) }
        var next = novel + existing
        next.sort { $0.date > $1.date }
        try save(next)
        return load()
    }
}
