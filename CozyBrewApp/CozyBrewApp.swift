import AppKit
import CozyBrewCore
import CozyBrewService
import CozyBrewUIComponents
import S2JAboutWindow
import SwiftUI

/// macOS 起動時の前面表示と、Dock 再クリック時のウィンドウ復帰を担当する。
class AppDelegate: NSObject, NSApplicationDelegate {
    /// 2 プロセス目は既存インスタンスを前面化して即終了する (`LSMultipleInstancesProhibited` の保険)。
    func applicationWillFinishLaunching(_: Notification) {
        _ = SingleInstanceLaunchGuard.terminateIfAnotherInstanceIsRunning()
    }

    /// 起動直後にアプリをアクティブにし、メインウィンドウを前面へ出す。
    func applicationDidFinishLaunching(_: Notification) {
        // アプリ起動時にウィンドウを前面に表示
        NSApplication.shared.setActivationPolicy(.regular)
        NSApplication.shared.activate(ignoringOtherApps: true)

        // 少し遅延させてウィンドウを確実に前面に表示
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
            if let window = NSApplication.shared.windows.first {
                window.makeKeyAndOrderFront(nil)
                window.orderFrontRegardless()
            }
        }
    }

    /// Dock アイコンクリックでウィンドウが隠れているとき、再表示する。
    func applicationShouldHandleReopen(_ sender: NSApplication, hasVisibleWindows flag: Bool) -> Bool {
        // Dockアイコンをクリックしたときにウィンドウを表示
        if !flag {
            for window in sender.windows {
                window.makeKeyAndOrderFront(nil)
            }
        }
        return true
    }
}

/// Cozy Brew のエントリポイント。メイン・環境情報・About・設定の各シーンを定義する。
@main
struct CozyBrewApp: App {
    @NSApplicationDelegateAdaptor(AppDelegate.self) var appDelegate
    @StateObject private var manager = BrewManager()
    @Environment(\.openWindow) private var openWindow

    var body: some Scene {
        Window(CozyBrewL10n.navigationTitle, id: "main-window") {
            ContentView(manager: manager)
                .frame(minWidth: 800, minHeight: 600)
        }
        .defaultSize(width: 800, height: 600)
        .windowStyle(.automatic)
        .commands {
            CommandGroup(replacing: .newItem) {}
            CommandGroup(replacing: .appInfo) {
                Button(CozyBrewL10n.menuAbout) {
                    openWindow(id: "about-cozy-brew")
                }
            }
            CommandGroup(after: .appInfo) {
                Button(CozyBrewL10n.menuHomebrewEnvironment) {
                    NotificationCenter.default.post(name: .cozyBrewNavigateToEnvironment, object: nil)
                }
                .keyboardShortcut("e", modifiers: [.command, .shift])
            }
        }

        Window("About", id: "about-cozy-brew") {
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
            .frame(minWidth: 480, minHeight: 480)
        }
        .defaultSize(width: 480, height: 520)

        Settings {
            CozyBrewSettingsView(manager: manager) {
                NotificationCenter.default.post(name: .cozyBrewNavigateToEnvironment, object: nil)
            }
        }
    }
}

/// Homebrew が未導入・未検出のときに、案内と自動インストールを表示する画面。
struct BrewNotAvailableView: View {
    @ObservedObject var manager: BrewManager
    @State private var isInstalling = false
    @State private var installLog = ""
    @State private var showInstallError = false
    @State private var installError: String?

    var body: some View {
        VStack(spacing: 24) {
            Image(systemName: "exclamationmark.triangle.fill")
                .font(.system(size: 64))
                .foregroundColor(.orange)

            Text(CozyBrewL10n.brewNotFoundTitle)
                .font(.title)
                .fontWeight(.bold)
                .accessibilityAddTraits(.isHeader)

            Text(CozyBrewL10n.brewNotFoundMessage)
                .multilineTextAlignment(.center)
                .foregroundColor(.secondary)
                .padding(.horizontal)

            VStack(alignment: .leading, spacing: 12) {
                Text(CozyBrewL10n.brewInstallInstructionsTitle)
                    .font(.headline)

                Text("1. Open Terminal")
                Text("2. Run the installation command:")
                    .padding(.top, 4)

                Text("/bin/bash -c \"$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)\"")
                    .font(.system(.body, design: .monospaced))
                    .padding()
                    .background(Color(NSColor.textBackgroundColor))
                    .cornerRadius(8)
                    .textSelection(.enabled)
            }
            .padding()
            .frame(maxWidth: 500)

            if isInstalling {
                InstallProgressView(
                    title: "Installing Homebrew...",
                    logOutput: installLog,
                    isCancellable: false
                )
                .frame(maxWidth: 500, maxHeight: 300)
            } else {
                Button(CozyBrewL10n.brewInstallAutoButton) {
                    Task {
                        await installHomebrew()
                    }
                }
                .buttonStyle(.borderedProminent)
                .controlSize(.large)
                .accessibilityLabel(CozyBrewL10n.brewInstallAutoButton)
            }

            if showInstallError, let error = installError {
                Text(error)
                    .font(.caption)
                    .foregroundColor(.red)
                    .padding()
                    .frame(maxWidth: 500)
                    .background(Color.red.opacity(0.1))
                    .cornerRadius(8)
            }
        }
        .padding()
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    /// 公式インストーラを実行し、成功時は brew の再検出と一覧の再読み込みを試みる。
    private func installHomebrew() async {
        isInstalling = true
        installError = nil
        showInstallError = false
        installLog = ""

        do {
            let result = try await BrewInstaller.install { @Sendable logLine in
                Task { @MainActor in
                    installLog += logLine + "\n"
                }
            }

            if result.isSuccess {
                // インストール成功 - 再検出して再初期化
                // 注: 実際のアプリでは再起動を推奨する場合がある
                if BrewBinaryLocator.locate() != nil {
                    // Manager を再初期化 (実際の実装では再起動が必要な場合がある)
                    // ここでは簡易的に再検出のみ行う
                    await manager.refreshInstalledPackages()
                }
            } else {
                installError = result.errorMessage
                showInstallError = true
            }
        } catch {
            installError = error.localizedDescription
            showInstallError = true
        }

        isInstalling = false
    }
}
