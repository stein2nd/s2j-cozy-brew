import AppKit
import CozyBrewService
import CozyBrewUIComponents
import SwiftUI

/// brew の有無に応じてメイン UI か未導入案内を切り替え、起動時ウィンドウ配置を整えるルートビュー。
struct ContentView: View {
    @ObservedObject var manager: BrewManager

    var body: some View {
        Group {
            if manager.isBrewAvailable {
                MainWindowView(manager: manager)
            } else {
                BrewNotAvailableView(manager: manager)
            }
        }
        .onAppear {
            // ウィンドウサイズを設定し、前面に表示
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) {
                if let window = NSApplication.shared.windows.first {
                    window.setContentSize(NSSize(width: 1000, height: 700))
                    window.center()
                    window.makeKeyAndOrderFront(nil)
                    window.orderFrontRegardless()
                    NSApplication.shared.activate(ignoringOtherApps: true)
                }
            }
        }
    }
}
