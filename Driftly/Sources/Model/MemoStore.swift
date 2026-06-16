import AppKit
import SwiftUI
import UniformTypeIdentifiers

/// 本文の保持（デバウンス自動保存／復元）、クリップボードへのコピー、ファイル書き出しを担う。
final class MemoStore: ObservableObject {
    static let shared = MemoStore()

    /// 編集中の本文。変更のたびにデバウンス保存する。
    @Published var text: String {
        didSet { scheduleSave() }
    }

    private var debounceWork: DispatchWorkItem?

    private init() {
        self.text = UserDefaults.standard.string(forKey: SettingsKeys.memoTextKey) ?? ""
    }

    // MARK: - 永続化（仕様 5.8）

    /// 入力停止 0.5 秒後に保存する
    private func scheduleSave() {
        debounceWork?.cancel()
        let snapshot = text
        let work = DispatchWorkItem {
            UserDefaults.standard.set(snapshot, forKey: SettingsKeys.memoTextKey)
        }
        debounceWork = work
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5, execute: work)
    }

    /// 即時保存（終了時などに利用可能）
    func flush() {
        debounceWork?.cancel()
        UserDefaults.standard.set(text, forKey: SettingsKeys.memoTextKey)
    }

    /// 本文をクリアする
    func clear() {
        text = ""
        flush()
    }

    // MARK: - 名前を付けて保存（仕様 5.7）

    @MainActor
    func saveToFile() {
        let panel = NSSavePanel()

        let fmt = DateFormatter()
        fmt.dateFormat = "yyyyMMdd-HHmmss"
        panel.nameFieldStringValue = "memo-\(fmt.string(from: Date())).md"

        // .md / .txt を選択可能にする
        var types: [UTType] = [.plainText]
        if let md = UTType(filenameExtension: "md") {
            types.insert(md, at: 0)
        }
        panel.allowedContentTypes = types
        panel.canCreateDirectories = true

        let contents = text
        NSApp.activate(ignoringOtherApps: true)

        let writeIfNeeded: (NSApplication.ModalResponse) -> Void = { response in
            guard response == .OK, let url = panel.url else { return }
            try? contents.write(to: url, atomically: true, encoding: .utf8)
        }

        if let window = PanelController.shared.window {
            panel.beginSheetModal(for: window, completionHandler: writeIfNeeded)
        } else {
            writeIfNeeded(panel.runModal())
        }
    }
}
