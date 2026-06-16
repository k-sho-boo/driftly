import AppKit
import SwiftUI

/// パネルの表示／非表示・位置／サイズ記憶・透明度反映を司る。
@MainActor
final class PanelController: NSObject, NSWindowDelegate {
    static let shared = PanelController()

    private var panel: FloatingPanel?

    /// 外部（保存パネルの sheet 親など）から参照するための現在のウィンドウ
    var window: NSWindow? { panel }

    private override init() { super.init() }

    // MARK: - 表示制御

    /// 仕様 5.1: 表示中（かつキーウィンドウ）なら隠す。そうでなければ表示して最前面化。
    func toggle() {
        if let panel = panel, panel.isVisible, panel.isKeyWindow {
            hide()
        } else {
            show()
        }
    }

    func show() {
        let panel = ensurePanel()
        panel.alphaValue = CGFloat(SettingsKeys.alpha)
        panel.makeKeyAndOrderFront(nil)
        NSApp.activate(ignoringOtherApps: true)
        // テキストエリアへフォーカスし、カーソルを末尾へ。
        // 初回はホスティングビューの生成直後になるため次のランループで通知する。
        DispatchQueue.main.async {
            NotificationCenter.default.post(name: .driftlyFocusEditor, object: nil)
        }
    }

    func hide() {
        panel?.orderOut(nil)
    }

    /// 透明度を即時反映し永続化する
    func setAlpha(_ value: Double) {
        SettingsKeys.alpha = value
        panel?.alphaValue = CGFloat(value)
    }

    // MARK: - パネル生成

    private func ensurePanel() -> FloatingPanel {
        if let panel = panel { return panel }

        let p = FloatingPanel(contentRect: NSRect(x: 0, y: 0, width: 440, height: 320))
        p.minSize = NSSize(width: 280, height: 180)
        p.contentMinSize = NSSize(width: 280, height: 180)
        p.delegate = self

        // SwiftUI ビューを載せる
        let hosting = NSHostingView(rootView: MemoView())
        p.contentView = hosting

        // 前回の位置・サイズを復元。初回は画面中央。
        if !p.setFrameUsingName(Self.frameAutosaveName) {
            p.center()
        }
        p.setFrameAutosaveName(Self.frameAutosaveName)

        self.panel = p
        return p
    }

    private static let frameAutosaveName = "DriftlyPanelFrame"

    // MARK: - NSWindowDelegate

    /// 閉じるボタンでは破棄せず隠すだけにする（下書きを継続）
    func windowShouldClose(_ sender: NSWindow) -> Bool {
        hide()
        return false
    }
}
