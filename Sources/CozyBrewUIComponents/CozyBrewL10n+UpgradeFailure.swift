import CozyBrewService

extension CozyBrewL10n {
    /// アップグレード失敗時の stderr を UI 向けメッセージに意訳する
    public static func upgradeFailure(from stderr: String, packageType: PackageType) -> String {
        let detail = stderr.trimmingCharacters(in: .whitespacesAndNewlines)
        let lower = detail.lowercased()

        if packageType == .cask, detail.isEmpty {
            return caskUpgradeBlockedOrPermissionHint(detail: nil)
        }

        let suggestsAppManagement = lower.contains("block")
            || lower.contains("prevent")
            || lower.contains("not authorized")
            || lower.contains("app management")

        let needsAdminHint = packageType == .cask
            || lower.contains("sudo")
            || lower.contains("password")
            || lower.contains("administrator")
            || suggestsAppManagement

        if needsAdminHint {
            if packageType == .cask, suggestsAppManagement || detail.isEmpty {
                return caskUpgradeBlockedOrPermissionHint(detail: detail.isEmpty ? nil : detail)
            }
            var message = upgradeFailureAdminMayRequire
            if packageType == .cask {
                message += upgradeFailureCaskApplicationsAuth
                message += upgradeFailureCaskAppManagement
            }
            message += upgradeFailurePasswordRetry
            if packageType == .cask,
               BrewCaskTerminalFallback.suggestsTerminalFallback(stderr: detail, packageType: .cask)
            {
                message += upgradeFailureTerminalHintCopyRun
            } else {
                message += upgradeFailureTerminalHintBrewCask
            }
            if !detail.isEmpty {
                message += "\n\n\(detail)"
            }
            return message
        }

        if detail.isEmpty {
            return upgradeFailureGeneric
        }
        return detail
    }

    private static func caskUpgradeBlockedOrPermissionHint(detail: String?) -> String {
        var message = """
        \(upgradeCaskBlockedIntro)

        \(upgradeCaskAppManagementGuidance)

        \(upgradeCaskBlockedTerminalAlternative)
        """
        if let detail, !detail.isEmpty {
            message += "\n\n\(detail)"
        }
        return message
    }
}
