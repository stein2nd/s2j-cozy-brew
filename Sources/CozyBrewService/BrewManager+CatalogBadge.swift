import Foundation

public extension BrewManager {
    /// サイドバー・バッジ用の Formulae カタログ件数（ページチップ合計と一致、未取得時は 0）
    var catalogFormulaeBadgeCount: Int {
        catalogPageBadgeTotal(hasCatalog: hasCatalogFormulae, countFor: catalogFormulaeCount(for:))
    }

    /// サイドバー・バッジ用の Casks カタログ件数（ページチップ合計と一致、未取得時は 0）
    var catalogCasksBadgeCount: Int {
        catalogPageBadgeTotal(hasCatalog: hasCatalogCasks, countFor: catalogCasksCount(for:))
    }

    internal func catalogPageBadgeTotal(
        hasCatalog: Bool,
        countFor: (CatalogPageRange) -> Int
    ) -> Int {
        guard hasCatalog else { return 0 }
        return CatalogPageRange.allCases.reduce(0) { $0 + countFor($1) }
    }
}
