import AppKit

/// 最前面・全 Space・他アプリ切替でも消えないフローティングパネル。
/// 仕様書 4.3 の要件をそのまま実装する。
final class FloatingPanel: NSPanel {

    init(contentRect: NSRect) {
        super.init(
            contentRect: contentRect,
            styleMask: [.titled, .closable, .resizable, .nonactivatingPanel, .fullSizeContentView],
            backing: .buffered,
            defer: false
        )

        // 常に他アプリの上に浮かべる
        isFloatingPanel = true
        level = .floating

        // 全 Space・フルスクリーンアプリの上にも表示
        collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary]

        // 他アプリへ切り替えても消えない
        hidesOnDeactivate = false

        // タイトルバーを透過させて薄い見た目に
        titlebarAppearsTransparent = true
        titleVisibility = .hidden

        // タイトルバー以外（背景）をドラッグして移動できるようにする
        isMovableByWindowBackground = true

        // ミニマイズボタンは出さない（styleMask に含めていない）
        standardWindowButton(.miniaturizeButton)?.isHidden = true
        standardWindowButton(.zoomButton)?.isHidden = true

        // 閉じても破棄せず、再表示できるようにする（破棄は AppDelegate 側の delegate で制御）
        isReleasedWhenClosed = false
    }

    // nonactivatingPanel でもキーウィンドウになりテキスト入力できるようにする
    override var canBecomeKey: Bool { true }
    override var canBecomeMain: Bool { true }
}
