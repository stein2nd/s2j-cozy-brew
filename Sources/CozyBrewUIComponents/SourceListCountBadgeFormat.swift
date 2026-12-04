import Foundation

/// S2J Source List サイドバーの件数バッジ用（大きい値は `478K` / `1.2M` などに丸める）。
enum SourceListCountBadgeFormat {
    private static let compactThreshold = 10000

    static func string(for count: Int) -> String {
        guard count >= 0 else { return "0" }
        if count < compactThreshold {
            return count.formatted()
        }
        if count < 1_000_000 {
            return "\(count / 1000)K"
        }
        let millionTenths = (count * 10) / 1_000_000
        let wholeMillions = millionTenths / 10
        let tenth = millionTenths % 10
        if tenth == 0 || wholeMillions >= 10 {
            return "\(wholeMillions)M"
        }
        return "\(wholeMillions).\(tenth)M"
    }
}
