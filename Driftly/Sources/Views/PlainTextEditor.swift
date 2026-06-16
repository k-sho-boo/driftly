import SwiftUI
import AppKit

extension Notification.Name {
    /// パネル表示時にテキストエリアへフォーカスし、カーソルを末尾へ移動させる通知
    static let driftlyFocusEditor = Notification.Name("driftlyFocusEditor")
    /// コピー要求（選択範囲があればそこだけ、なければ全文）
    static let driftlyCopyRequest = Notification.Name("driftlyCopyRequest")
}

/// Enter=改行を厳守するプレーンテキストエディタ。
/// MenuBarExtra アプリではメインメニューが効かないことがあるため、
/// 標準の編集ショートカット（⌘A/⌘C/⌘V/⌘X/⌘Z）もここで明示的に処理する。
final class DriftlyTextView: NSTextView {
    var onSave: (() -> Void)?
    /// コピー実行後に呼ばれる（UI フィードバック・自動非表示用）
    var onAfterCopy: (() -> Void)?

    /// 選択範囲があればそこだけ、なければ全文をコピーする。
    func performCopy() {
        if selectedRange().length > 0 {
            copy(nil)
        } else {
            let pb = NSPasteboard.general
            pb.clearContents()
            pb.setString(string, forType: .string)
        }
        onAfterCopy?()
    }

    override func performKeyEquivalent(with event: NSEvent) -> Bool {
        let flags = event.modifierFlags.intersection(.deviceIndependentFlagsMask)
        let chars = event.charactersIgnoringModifiers?.lowercased()

        if flags == .command {
            // ⌘⮐ / テンキー Enter → 選択範囲（なければ全文）をコピー
            if event.keyCode == 36 || event.keyCode == 76 {
                performCopy()
                return true
            }
            switch chars {
            case "s": onSave?(); return true
            case "a": selectAll(nil); return true
            case "c": copy(nil); return true
            case "v": paste(nil); return true
            case "x": cut(nil); return true
            case "z": undoManager?.undo(); return true
            default: break
            }
        } else if flags == [.command, .shift] {
            if chars == "z" {
                undoManager?.redo()
                return true
            }
        }
        return super.performKeyEquivalent(with: event)
    }
}

/// NSTextView を SwiftUI から扱うためのラッパ。
/// プログラムからのフォーカス制御・カーソル末尾移動のため TextEditor ではなく自前実装にしている。
struct PlainTextEditor: NSViewRepresentable {
    @Binding var text: String
    var fontSize: CGFloat
    var onSave: () -> Void
    var onAfterCopy: () -> Void

    func makeCoordinator() -> Coordinator { Coordinator(self) }

    func makeNSView(context: Context) -> NSScrollView {
        let textView = DriftlyTextView()
        textView.delegate = context.coordinator
        textView.isRichText = false
        textView.allowsUndo = true
        textView.font = NSFont.monospacedSystemFont(ofSize: fontSize, weight: .regular)
        textView.textContainerInset = NSSize(width: 8, height: 8)
        textView.isVerticallyResizable = true
        textView.isHorizontallyResizable = false
        textView.autoresizingMask = [.width]
        textView.textContainer?.widthTracksTextView = true
        textView.drawsBackground = false
        textView.string = text
        textView.onSave = onSave
        textView.onAfterCopy = onAfterCopy

        let scroll = NSScrollView()
        scroll.documentView = textView
        scroll.hasVerticalScroller = true
        scroll.drawsBackground = false
        scroll.borderType = .noBorder
        scroll.autohidesScrollers = true

        context.coordinator.textView = textView
        return scroll
    }

    func updateNSView(_ nsView: NSScrollView, context: Context) {
        context.coordinator.parent = self
        guard let tv = nsView.documentView as? DriftlyTextView else { return }
        if tv.string != text {
            tv.string = text
        }
        tv.font = NSFont.monospacedSystemFont(ofSize: fontSize, weight: .regular)
        tv.onSave = onSave
        tv.onAfterCopy = onAfterCopy
    }

    final class Coordinator: NSObject, NSTextViewDelegate {
        var parent: PlainTextEditor
        weak var textView: DriftlyTextView?
        private var focusObserver: NSObjectProtocol?
        private var copyObserver: NSObjectProtocol?

        init(_ parent: PlainTextEditor) {
            self.parent = parent
            super.init()

            focusObserver = NotificationCenter.default.addObserver(
                forName: .driftlyFocusEditor, object: nil, queue: .main
            ) { [weak self] _ in
                guard let tv = self?.textView else { return }
                tv.window?.makeFirstResponder(tv)
                let length = (tv.string as NSString).length
                tv.setSelectedRange(NSRange(location: length, length: 0))
                tv.scrollRangeToVisible(NSRange(location: length, length: 0))
            }

            copyObserver = NotificationCenter.default.addObserver(
                forName: .driftlyCopyRequest, object: nil, queue: .main
            ) { [weak self] _ in
                self?.textView?.performCopy()
            }
        }

        func textDidChange(_ notification: Notification) {
            guard let tv = notification.object as? NSTextView else { return }
            parent.text = tv.string
        }

        deinit {
            if let o = focusObserver { NotificationCenter.default.removeObserver(o) }
            if let o = copyObserver { NotificationCenter.default.removeObserver(o) }
        }
    }
}
