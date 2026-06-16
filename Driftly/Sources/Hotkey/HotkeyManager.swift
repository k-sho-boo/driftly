import KeyboardShortcuts

extension KeyboardShortcuts.Name {
    /// メモ表示／非表示トグル用のグローバルショートカット（既定 ⌥⌘Space）
    static let toggleMemo = Self(
        "toggleMemo",
        default: .init(.space, modifiers: [.option, .command])
    )
}

/// グローバルショートカットとアクションを結線する。
/// KeyboardShortcuts は Carbon ベースのためアクセシビリティ／Input Monitoring 権限は不要。
enum HotkeyManager {
    static func register() {
        KeyboardShortcuts.onKeyUp(for: .toggleMemo) {
            // コールバックはメインスレッドで発火するが、@MainActor 隔離を明示する
            Task { @MainActor in
                PanelController.shared.toggle()
            }
        }
    }
}
