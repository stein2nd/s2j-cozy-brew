import Foundation

/// Homebrew 公式カタログ API (formulae.brew.sh)
public enum BrewFormulaeAPIClient {
    /// Formula 全件カタログの URL
    public static let formulaCatalogURL = URL(string: "https://formulae.brew.sh/api/formula.json")!
    /// Cask 全件カタログの URL
    public static let caskCatalogURL = URL(string: "https://formulae.brew.sh/api/cask.json")!

    /// 長時間ダウンロード向けの共有 URLSession
    private static let session: URLSession = {
        let config = URLSessionConfiguration.default
        config.timeoutIntervalForRequest = 120
        config.timeoutIntervalForResource = 300
        // オフライン時に `data(from:)` が長時間ブロックされ、カタログ一覧がスピナーのまま止まるのを避ける
        config.waitsForConnectivity = false
        // CFNetwork は User-Agent 組み立て時に Info.plist の値を文字列として扱う。
        // 先に明示 UA を渡しておく (CFBundleVersion が数値型だと `-[__NSCFNumber length]` で落ちうる)。
        config.httpAdditionalHeaders = [
            "User-Agent": cozyBrewUserAgent(),
        ]
        return URLSession(configuration: config)
    }()

    /// HTTP リクエスト用 User-Agent 文字列を組み立てる
    private static func cozyBrewUserAgent() -> String {
        let bundle = Bundle.main
        let name = (bundle.object(forInfoDictionaryKey: "CFBundleDisplayName") as? String)
            ?? (bundle.object(forInfoDictionaryKey: "CFBundleName") as? String)
            ?? "S2J Cozy Brew"
        let version = stringBundleValue("CFBundleShortVersionString") ?? "0"
        let build = stringBundleValue("CFBundleVersion") ?? "0"
        return "\(name)/\(version) (build \(build); macOS) CozyBrew"
    }

    /// Info.plist の値を安全に文字列化する
    private static func stringBundleValue(_ key: String) -> String? {
        guard let raw = bundle.object(forInfoDictionaryKey: key) else { return nil }
        if let string = raw as? String {
            let trimmed = string.trimmingCharacters(in: .whitespacesAndNewlines)
            return trimmed.isEmpty ? nil : trimmed
        }
        if let number = raw as? NSNumber {
            return number.stringValue
        }
        return String(describing: raw)
    }

    /// メインバンドル（アプリ本体）を参照する
    private static var bundle: Bundle {
        .main
    }

    /// カタログ取得時のエラー種別
    public enum FetchError: Error, LocalizedError {
        ///  HTTP レスポンスを解釈できない
        case invalidResponse
        /// HTTP ステータスが 2xx 以外
        case httpStatus(Int)

        /// ユーザー向け説明文
        public var errorDescription: String? {
            switch self {
            case .invalidResponse:
                "Invalid response from formulae.brew.sh"
            case let .httpStatus(code):
                "formulae.brew.sh returned HTTP \(code)"
            }
        }
    }

    /// Formula カタログ JSON をダウンロードする
    public static func fetchFormulaCatalogData() async throws -> Data {
        try await fetchCatalogData(from: formulaCatalogURL)
    }

    /// Cask カタログ JSON をダウンロードする
    public static func fetchCaskCatalogData() async throws -> Data {
        try await fetchCatalogData(from: caskCatalogURL)
    }

    /// 指定 URL からカタログ JSON を取得し HTTP 成否を検証する
    private static func fetchCatalogData(from url: URL) async throws -> Data {
        let (data, response) = try await session.data(from: url)
        guard let http = response as? HTTPURLResponse else {
            throw FetchError.invalidResponse
        }
        guard (200 ... 299).contains(http.statusCode) else {
            throw FetchError.httpStatus(http.statusCode)
        }
        return data
    }
}
