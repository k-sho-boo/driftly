# Driftly

ターミナル（Claude Code など）への長文入力を、誤送信せずに下書きするためのフローティング下書きメモアプリ（macOS 常駐ユーティリティ）。

グローバルショートカット一発でメモウィンドウが最前面に浮かび、書いた内容をワンキーでクリップボードへコピーできます。「Fuwari」のように、邪魔にならず常駐する使い心地を目指しています。

> **入力欄で改行しようとして Enter で誤送信してしまう**——そんなターミナル作業のストレスを、下書き専用の浮かぶメモで解消します。

## 主な機能

- 🪟 **メニューバー常駐**（Dock にアイコンを出さない `LSUIElement` アプリ）
- ⌨️ **グローバルショートカットで表示／非表示トグル**（既定 `⌥⌘Space`、設定で変更可）
- 📌 **最前面（floating）表示**：全 Space・フルスクリーンの別アプリの上にも表示、他アプリへ切り替えても消えない
- ✍️ **プレーンテキスト編集**：Enter は**常に改行**（送信されない）。等幅フォント
- 📋 **コピー**：「コピー」ボタン／`⌘⮐`（Cmd+Return）。**選択範囲があればそこだけ、なければ全文**をコピー
- 🌫️ **透明度調整**（0.3〜1.0、永続化）
- 📐 **サイズ・位置の記憶**（最小 280×180）
- 💾 **名前を付けて保存** `⌘S`（`.md` / `.txt`）
- 🔁 **本文の自動保持**（入力停止 0.5 秒後に自動保存、再起動後も復元）
- 🔒 **権限不要・通信なし**：アクセシビリティ／Input Monitoring 権限は不要。外部通信も一切行いません

## 動作環境

- macOS 13 Ventura 以降
- ビルド：Xcode 15 以降（確認環境：Xcode 26.5 / Swift 6.3）

---

## インストール（ビルド済みアプリを使う）

1. [Releases](../../releases) から最新の `Driftly-x.y.z.zip` をダウンロードして展開します。
2. `Driftly.app` を `アプリケーション` フォルダなどへ移動します。
3. **初回起動（Gatekeeper の解除）**：本アプリは個人開発向けで Apple の公証（notarization）を行っていないため、ダウンロード版はそのままでは開けません。次のいずれかで解除してください。

   **方法A：右クリックで開く**
   - Finder で `Driftly.app` を **右クリック →「開く」** を選び、ダイアログで「開く」を押す（以降は通常起動できます）。

   **方法B：ターミナルで隔離属性を外す**
   ```bash
   xattr -dr com.apple.quarantine /Applications/Driftly.app
   ```

4. 起動するとメニューバーに ✏️ アイコンが出ます（Dock には出ません）。

> 「壊れているため開けません」と表示される場合も、上記の方法B（quarantine 解除）で解決します。

---

## 使い方

1. どのアプリを使っていても `⌥⌘Space` でメモが最前面に出てフォーカスされます。
2. 自由に下書きします（**Enter は改行**、誤送信なし）。
3. `⌘⮐` または「コピー」ボタンでコピー（選択中ならその部分だけ）。
4. ターミナルの Claude Code に `⌘V` で貼り付け。
5. もう一度 `⌥⌘Space` でメモが隠れます（トグル）。

その他の操作：

| 操作 | 方法 |
|------|------|
| 設定を開く | メニューバーアイコン →「設定…」、または `⌘,` |
| 保存（.md/.txt） | メモがキーの状態で `⌘S` |
| メモをクリア | メニューバーアイコン →「メモをクリア」（確認あり） |
| 全選択／コピー／貼付／取消 | `⌘A` / `⌘C` / `⌘V` / `⌘Z` |

設定画面ではショートカットキーの変更、既定の透明度、フォントサイズ、「コピー後にウィンドウを隠す」を変更できます。

---

## ソースからビルドする

依存（[KeyboardShortcuts](https://github.com/sindresorhus/KeyboardShortcuts)）は Swift Package Manager で自動取得されます。

### Xcode から
1. `Driftly/Driftly.xcodeproj` を Xcode で開く
2. パッケージ解決の完了を待つ
3. スキーム `Driftly` を選び、Run（⌘R）

### コマンドラインから
```bash
git clone <このリポジトリのURL>
cd <リポジトリ名>
cd Driftly
xcodebuild -project Driftly.xcodeproj -scheme Driftly -configuration Release build
```

---

## リリースを作成する（メンテナー向け）

配布用 zip はスクリプト一発で作成できます。

```bash
# リポジトリルートで実行
./scripts/package-release.sh 1.0.0      # 引数はバージョン名（省略時は日付）
```

`dist/Driftly-1.0.0.zip` が生成されます。あとは GitHub の手順で配布します。

1. 変更をコミットして `git push`
2. バージョンタグを作成・push
   ```bash
   git tag v1.0.0
   git push origin v1.0.0
   ```
3. GitHub の **Releases → Draft a new release** でタグ `v1.0.0` を選択
4. 生成した `dist/Driftly-1.0.0.zip` を **Attach binaries** で添付して公開

> CI による自動ビルドは設定していません（手動アップロード運用）。

---

## プロジェクト構成

```
.
├── README.md
├── LICENSE                          # MIT
├── driftly-spec.md                  # 開発仕様書
├── scripts/
│   └── package-release.sh           # 配布用 zip 作成
└── Driftly/
    ├── Driftly.xcodeproj
    ├── Sources/
    │   ├── DriftlyApp.swift          # @main, MenuBarExtra + Settings
    │   ├── AppDelegate.swift         # .accessory 化・メインメニュー・ホットキー登録
    │   ├── Panel/
    │   │   ├── FloatingPanel.swift   # 最前面 NSPanel サブクラス
    │   │   └── PanelController.swift # 表示/非表示・位置記憶・透明度
    │   ├── Views/
    │   │   ├── MemoView.swift        # 本文＋ツールバー
    │   │   ├── SettingsView.swift    # ショートカット・透明度・フォント設定
    │   │   └── PlainTextEditor.swift # NSTextView ラッパ（Enter=改行厳守・編集ショートカット）
    │   ├── Model/
    │   │   └── MemoStore.swift       # 自動保存・ファイル書き出し
    │   ├── Hotkey/
    │   │   └── HotkeyManager.swift   # KeyboardShortcuts 結線
    │   ├── Menu/
    │   │   └── MenuContent.swift     # メニューバーメニュー
    │   └── Support/
    │       ├── AppActions.swift      # 設定/About/クリア・設定オープン橋渡し
    │       └── SettingsKeys.swift    # UserDefaults キー集約
    ├── Resources/Assets.xcassets
    └── Info.plist                    # LSUIElement = true
```

---

## プライバシー・権限

- **外部通信なし**：`URLSession` などの通信 API は未使用。アナリティクス／クラッシュレポートの類も含みません。
- **権限不要**：クリップボードへのコピーのみのため**アクセシビリティ権限は不要**。グローバルショートカットは Carbon `RegisterEventHotKey` ベースのため **Input Monitoring も不要**。
- データの保存先は `UserDefaults`（本文・設定）と、`⌘S` でユーザーが選んだローカルファイルのみ。

> 唯一、依存ライブラリ取得のため**ビルド時**に GitHub への通信が発生しますが、これは開発時のみで、配布された `.app` 自体は完全オフラインで動作します。

## 依存ライブラリ

- [KeyboardShortcuts](https://github.com/sindresorhus/KeyboardShortcuts)（MIT License）— グローバルショートカットの登録・変更 UI

## ライセンス

[MIT License](LICENSE) © Driftly contributors
