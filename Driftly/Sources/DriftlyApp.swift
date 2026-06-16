import SwiftUI

/// アプリ本体。メニューバー常駐（MenuBarExtra）と設定ウィンドウ（Settings）を定義する。
/// Dock 非表示は Info.plist の LSUIElement と AppDelegate の setActivationPolicy(.accessory) で実現する。
@main
struct DriftlyApp: App {
    // AppKit のライフサイクル（パネル生成・ショートカット登録・メインメニュー構築）を担う
    @NSApplicationDelegateAdaptor(AppDelegate.self) var appDelegate

    var body: some Scene {
        // メニューバーアイコン。常駐のエントリポイント。
        MenuBarExtra("Driftly", systemImage: "square.and.pencil") {
            MenuContent()
        }

        // 設定ウィンドウ（Cmd+, / メニューから開く）
        Settings {
            SettingsView()
        }
    }
}
