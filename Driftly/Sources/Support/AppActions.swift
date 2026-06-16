import AppKit

/// macOS 14+ の openSettings アクションを SwiftUI 側から受け取って保持するホルダ。
/// AppKit（メニュー／Cmd+,）からの設定オープンに使う。
final class SettingsOpener {
    static let shared = SettingsOpener()
    var open: (() -> Void)?
    private init() {}
}

/// メニュー／メインメニューから呼ばれる共通アクション。
enum AppActions {

    /// 設定ウィンドウを開く。
    /// macOS 14+ では showSettingsWindow: が使用禁止（SettingsLink 必須）のため、
    /// SwiftUI から橋渡しされた openSettings を優先して使う。
    static func openSettings() {
        NSApp.activate(ignoringOtherApps: true)
        if let open = SettingsOpener.shared.open {
            open()
            return
        }
        // フォールバック（macOS 13 など）
        if NSApp.sendAction(Selector(("showSettingsWindow:")), to: nil, from: nil) { return }
        NSApp.sendAction(Selector(("showPreferencesWindow:")), to: nil, from: nil)
    }

    /// このアプリについて
    static func about() {
        NSApp.activate(ignoringOtherApps: true)
        NSApp.orderFrontStandardAboutPanel(nil)
    }

    /// 確認ダイアログ付きで本文をクリア（仕様 5.8）
    static func confirmClear() {
        NSApp.activate(ignoringOtherApps: true)
        let alert = NSAlert()
        alert.messageText = "メモをクリアしますか？"
        alert.informativeText = "現在の下書きが削除されます。この操作は取り消せません。"
        alert.alertStyle = .warning
        alert.addButton(withTitle: "クリア")
        alert.addButton(withTitle: "キャンセル")
        if alert.runModal() == .alertFirstButtonReturn {
            MemoStore.shared.clear()
        }
    }
}
