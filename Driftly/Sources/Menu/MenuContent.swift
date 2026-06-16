import SwiftUI

/// メニューバーアイコンのドロップダウン内容（仕様 5.9）。
struct MenuContent: View {
    var body: some View {
        Button("メモを表示／隠す") {
            PanelController.shared.toggle()
        }

        Divider()

        // macOS 14+ は SettingsLink を使うのが必須。13 はフォールバック。
        if #available(macOS 14.0, *) {
            SettingsLink {
                Text("設定…")
            }
            .keyboardShortcut(",", modifiers: .command)
        } else {
            Button("設定…") {
                AppActions.openSettings()
            }
            .keyboardShortcut(",", modifiers: .command)
        }

        Button("メモをクリア") {
            AppActions.confirmClear()
        }

        Button("Driftly について") {
            AppActions.about()
        }

        Divider()

        Button("終了") {
            NSApp.terminate(nil)
        }
        .keyboardShortcut("q", modifiers: .command)
    }
}
