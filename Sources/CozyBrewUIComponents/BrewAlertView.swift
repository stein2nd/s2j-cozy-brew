import SwiftUI

/// エラー表示ビュー
public struct BrewAlertView: View {
    let title: String
    let message: String
    let rawLog: String?
    let onDismiss: () -> Void

    /// エラー表示のタイトル・メッセージと閉じる処理を受け取る
    public init(
        title: String,
        message: String,
        rawLog: String? = nil,
        onDismiss: @escaping () -> Void
    ) {
        self.title = title
        self.message = message
        self.rawLog = rawLog
        self.onDismiss = onDismiss
    }

    /// 画面のレイアウトと子ビューを組み立てる
    public var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Image(systemName: "exclamationmark.triangle.fill")
                    .foregroundColor(.red)
                    .font(.title2)

                Text(title)
                    .font(.headline)

                Spacer()

                Button(action: onDismiss) {
                    Image(systemName: "xmark.circle.fill")
                        .foregroundColor(.secondary)
                }
                .buttonStyle(.plain)
            }

            Text(message)
                .font(.body)

            if let rawLog, !rawLog.isEmpty {
                DisclosureGroup("Show Raw Log") {
                    ScrollView {
                        Text(rawLog)
                            .font(.system(.body, design: .monospaced))
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .padding()
                            .background(Color(NSColor.textBackgroundColor))
                            .cornerRadius(8)
                    }
                    .frame(maxHeight: 200)
                }
            }

            HStack {
                Spacer()
                Button(CozyBrewL10n.actionOK, action: onDismiss)
                    .accessibilityLabel(CozyBrewL10n.actionOK)
                    .buttonStyle(.borderedProminent)
            }
        }
        .padding()
        .frame(minWidth: 400)
    }
}
