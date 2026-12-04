@testable import CozyBrewUIComponents
import XCTest

final class SourceListCountBadgeFormatTests: XCTestCase {
    func testBelowThresholdUsesLocaleGroupedDigits() {
        XCTAssertEqual(SourceListCountBadgeFormat.string(for: 0), "0")
        XCTAssertEqual(SourceListCountBadgeFormat.string(for: 292), "292")
        XCTAssertEqual(SourceListCountBadgeFormat.string(for: 9999), 9999.formatted())
    }

    func testLargeCountsUseCompactSuffix() {
        XCTAssertEqual(SourceListCountBadgeFormat.string(for: 10000), "10K")
        XCTAssertEqual(SourceListCountBadgeFormat.string(for: 478_078), "478K")
        XCTAssertEqual(SourceListCountBadgeFormat.string(for: 1_250_000), "1.2M")
        XCTAssertEqual(SourceListCountBadgeFormat.string(for: 12_000_000), "12M")
    }
}
