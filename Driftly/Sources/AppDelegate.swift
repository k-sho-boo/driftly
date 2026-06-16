import AppKit
import SwiftUI

/// アプリのライフサイクルを管理する。
/// - Dock 非表示（.accessory）
/// - グローバルショートカットの登録
/// - 編集系ショートカット（Cmd+C/V/X/A/Z）を効かせるためのメインメニュー構築
final class AppDelegate: NSObject, NSApplicationDelegate {

    func applicationDidFinishLaunching(_ notification: Notification) {
        // Dock にアイコンを出さず、メニューバー常駐にする（LSUIElement と併用）
        NSApp.setActivationPolicy(.accessory)

        // 編集ショートカット・About・終了・設定を有効化するための最小メインメニュー
        setupMainMenu()

        // グローバルショートカット（デフォルト ⌥⌘Space）を結線
        HotkeyManager.register()
    }

    /// 最小構成のメインメニュー。
    /// LSUIElement アプリではメニューバーは表示されないが、ここに登録した
    /// キーイコール（Cmd+C 等）はテキスト編集中に有効になる。
    private func setupMainMenu() {
        let mainMenu = NSMenu()

        // ── アプリメニュー ──────────────────────────────
        let appMenuItem = NSMenuItem()
        mainMenu.addItem(appMenuItem)
        let appMenu = NSMenu()
        appMenuItem.submenu = appMenu

        appMenu.addItem(withTitle: "Driftly について",
                        action: #selector(NSApplication.orderFrontStandardAboutPanel(_:)),
                        keyEquivalent: "")
        appMenu.addItem(.separator())

        let settingsItem = appMenu.addItem(withTitle: "設定…",
                                           action: #selector(openSettingsAction(_:)),
                                           keyEquivalent: ",")
        settingsItem.target = self

        appMenu.addItem(.separator())
        appMenu.addItem(withTitle: "Driftly を終了",
                        action: #selector(NSApplication.terminate(_:)),
                        keyEquivalent: "q")

        // ── 編集メニュー（Cmd+C/V/X/A/Z を効かせる）──────────
        let editMenuItem = NSMenuItem()
        mainMenu.addItem(editMenuItem)
        let editMenu = NSMenu(title: "編集")
        editMenuItem.submenu = editMenu

        editMenu.addItem(withTitle: "取り消す", action: Selector(("undo:")), keyEquivalent: "z")
        let redoItem = editMenu.addItem(withTitle: "やり直す", action: Selector(("redo:")), keyEquivalent: "z")
        redoItem.keyEquivalentModifierMask = [.command, .shift]
        editMenu.addItem(.separator())
        editMenu.addItem(withTitle: "カット", action: #selector(NSText.cut(_:)), keyEquivalent: "x")
        editMenu.addItem(withTitle: "コピー", action: #selector(NSText.copy(_:)), keyEquivalent: "c")
        editMenu.addItem(withTitle: "ペースト", action: #selector(NSText.paste(_:)), keyEquivalent: "v")
        editMenu.addItem(withTitle: "すべてを選択", action: #selector(NSText.selectAll(_:)), keyEquivalent: "a")

        NSApp.mainMenu = mainMenu
    }

    @objc private func openSettingsAction(_ sender: Any?) {
        AppActions.openSettings()
    }
}
