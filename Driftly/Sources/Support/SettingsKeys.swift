import Foundation

/// 設定値の UserDefaults キーと既定値を一元管理する。
/// SwiftUI 側は @AppStorage で同じキーを参照する。
enum SettingsKeys {
    static let alphaKey = "settings.alpha"
    static let fontSizeKey = "settings.fontSize"
    static let hideAfterCopyKey = "settings.hideAfterCopy"
    static let memoTextKey = "memo.text"

    static let defaultAlpha = 1.0
    static let defaultFontSize = 14.0

    /// 透明度（0.3〜1.0）。未設定時は既定値。
    static var alpha: Double {
        get {
            let v = UserDefaults.standard.object(forKey: alphaKey) as? Double ?? defaultAlpha
            return min(max(v, 0.3), 1.0)
        }
        set { UserDefaults.standard.set(newValue, forKey: alphaKey) }
    }
}
