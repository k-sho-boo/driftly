import SwiftUI

/// メモ本文＋下部ツールバー（透明度スライダ・コピーボタン）。
struct MemoView: View {
    @ObservedObject private var store = MemoStore.shared

    @AppStorage(SettingsKeys.alphaKey) private var alpha = SettingsKeys.defaultAlpha
    @AppStorage(SettingsKeys.fontSizeKey) private var fontSize = SettingsKeys.defaultFontSize
    @AppStorage(SettingsKeys.hideAfterCopyKey) private var hideAfterCopy = false

    @State private var copied = false

    var body: some View {
        VStack(spacing: 0) {
            // 本文エリア（リサイズで伸縮）。上部はタイトルバーのボタンを避ける。
            PlainTextEditor(
                text: $store.text,
                fontSize: CGFloat(fontSize),
                onSave: { store.saveToFile() },
                onAfterCopy: handleAfterCopy
            )
            .padding(.top, 24)

            Divider()

            // 下部ツールバー
            HStack(spacing: 10) {
                Image(systemName: "circle.lefthalf.filled")
                    .foregroundStyle(.secondary)
                Slider(value: $alpha, in: 0.3...1.0)
                    .frame(width: 110)

                Spacer(minLength: 8)

                Button(action: requestCopy) {
                    Text(copied ? "コピーしました" : "コピー")
                        .frame(minWidth: 92)
                }
                .keyboardShortcut(.return, modifiers: .command)

                Text("⌘⮐")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            .padding(.horizontal, 10)
            .padding(.vertical, 8)
        }
        .frame(minWidth: 280, minHeight: 180)
        .background {
            // macOS 14+ では @Environment(\.openSettings) を AppKit 側へ橋渡しする
            if #available(macOS 14.0, *) {
                SettingsBridge()
            }
        }
        .onAppear { PanelController.shared.setAlpha(alpha) }
        .onChange(of: alpha) { newValue in
            PanelController.shared.setAlpha(newValue)
        }
    }

    /// コピー要求（選択範囲があればそこだけ、なければ全文）をテキストビューへ送る
    private func requestCopy() {
        NotificationCenter.default.post(name: .driftlyCopyRequest, object: nil)
    }

    /// コピー完了後のフィードバック。設定により自動で隠す。
    private func handleAfterCopy() {
        withAnimation { copied = true }

        if hideAfterCopy {
            PanelController.shared.hide()
        }

        DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
            withAnimation { copied = false }
        }
    }
}

/// macOS 14+ の openSettings アクションを共有ホルダ経由で AppKit から呼べるようにする橋渡しビュー。
@available(macOS 14.0, *)
private struct SettingsBridge: View {
    @Environment(\.openSettings) private var openSettings

    var body: some View {
        Color.clear
            .onAppear {
                SettingsOpener.shared.open = { openSettings() }
            }
    }
}
