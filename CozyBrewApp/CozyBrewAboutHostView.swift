import CozyBrewUIComponents
import S2JAboutWindow
import SwiftUI

/// S2J `AboutView` を Cozy Brew のリソース・L10n で構成するホストビュー。
struct CozyBrewAboutHostView: View {
    var body: some View {
        AboutView(
            content: CozyBrewAbout.markdown,
            appName: CozyBrewL10n.navigationTitle,
            headerOptions: AboutHeaderOptions(
                style: .classicHorizontal,
                showBuildNumber: true,
                primaryLinkTitle: CozyBrewAbout.primaryLinkTitle,
                primaryLinkURL: CozyBrewAbout.primaryLinkURL
            ),
            licenseResourceName: CozyBrewAbout.licenseResourceName,
            acknowledgementsResourceName: CozyBrewAbout.acknowledgementsResourceName,
            resourceBundle: .main
        )
    }
}
