import SwiftUI
import KeyboardShortcuts

/// 設定画面。起動用グローバルショートカットの変更・既定透明度・フォントサイズ・コピー後動作。
struct SettingsView: View {
    @AppStorage(SettingsKeys.alphaKey) private var alpha = SettingsKeys.defaultAlpha
    @AppStorage(SettingsKeys.fontSizeKey) private var fontSize = SettingsKeys.defaultFontSize
    @AppStorage(SettingsKeys.hideAfterCopyKey) private var hideAfterCopy = false

    var body: some View {
        Form {
            Section("ショートカット") {
                KeyboardShortcuts.Recorder("メモを表示／隠す:", name: .toggleMemo)
                Text("どのアプリからでもこのキーでメモを最前面に呼び出せます。")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            Section("表示") {
                HStack {
                    Text("既定の透明度")
                    Slider(value: $alpha, in: 0.3...1.0)
                    Text(String(format: "%.0f%%", alpha * 100))
                        .monospacedDigit()
                        .frame(width: 44, alignment: .trailing)
                }
                .onChange(of: alpha) { newValue in
                    PanelController.shared.setAlpha(newValue)
                }

                HStack {
                    Text("フォントサイズ")
                    Slider(value: $fontSize, in: 10...24, step: 1)
                    Text("\(Int(fontSize))pt")
                        .monospacedDigit()
                        .frame(width: 44, alignment: .trailing)
                }
            }

            Section("動作") {
                Toggle("コピー後にウィンドウを隠す", isOn: $hideAfterCopy)
            }
        }
        .formStyle(.grouped)
        .frame(width: 440)
        .fixedSize(horizontal: false, vertical: true)
    }
}
