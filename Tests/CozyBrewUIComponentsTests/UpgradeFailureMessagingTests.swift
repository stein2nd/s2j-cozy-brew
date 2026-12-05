import CozyBrewService
import CozyBrewUIComponents
import XCTest

final class UpgradeFailureMessagingTests: XCTestCase {
    func testCaskEmptyUpgradeFailureMentionsAppManagement() {
        let message = CozyBrewL10n.upgradeFailure(from: "", packageType: .cask)
        XCTAssertTrue(message.contains(CozyBrewL10n.upgradeCaskAppManagementGuidance))
        XCTAssertTrue(message.contains(CozyBrewL10n.upgradeCaskBlockedIntro))
    }

    func testCaskUpgradeFailureMessageMentionsAdminAndPassword() {
        let message = CozyBrewL10n.upgradeFailure(
            from: "sudo: a password is required",
            packageType: .formula
        )
        XCTAssertTrue(message.contains(CozyBrewL10n.upgradeFailureAdminMayRequire))
        XCTAssertTrue(message.contains(CozyBrewL10n.upgradeFailurePasswordRetry))
    }

    func testCaskFailureInterpretationProducesNonEmptyFriendlyMessage() {
        let stderr = "Error: Download failed: Need sudo or terminal"
        XCTAssertTrue(
            BrewCaskTerminalFallback.suggestsTerminalFallback(
                stderr: stderr,
                packageType: .cask
            )
        )
        let friendly = CozyBrewL10n.upgradeFailure(from: stderr, packageType: .cask)
        XCTAssertFalse(friendly.isEmpty)
    }
}
