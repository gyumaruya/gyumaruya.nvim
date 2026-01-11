# Kickstart.nvim 設定ノート

## 概要

このフォルダは、Kickstart.nvim の設定に関する参考資料と変更履歴を管理しています。
体系的なWikiではなく、流動的に記録が溜まっていくノートのような役割を担います。

### 最近の主要変更

- スクロール滑らか化とフリッカー防止（2026-01-11）
   - マウスホイールを1行刻みに再マップ（normal/visual/insert）
   - `lazyredraw`/`synmaxcol`/`updatetime` の調整による描画負荷軽減
   - `nvim-scrollbar` と `nvim-hlslens` の連携で検索ハイライトをスクロールバーに表示

- TerminalタブUIの安定化（2026-01-11）
   - アクティブタブクリック時の再オープンを防止（分割増殖抑止）
   - 終了時に次の生存セッションへ自動切替
   - 1つのウィンドウで複数セッションを運用（winbarクリックで切替）

### 要件・推奨事項（更新）

- Nerd Font（推奨）: Terminalタブのwinbarでアイコン表示が可能になります
- 依存CLIの追加はありません（ripgrep/fd など既存要件を継続）
 - 追加プラグイン（Neovim内）: `nvim-scrollbar`, `nvim-hlslens`（Lazy経由で管理）

### フォルダ構成

```
notes/
├── README.md                  # このファイル（ノート全体のインデックス）
├── config-reference.md        # 設定構造・プラグイン・キーマップの詳細ガイド
├── VERSIONS.md                # プラグインバージョン一覧・スナップショット
│
└── records/                   # 変更記録フォルダ（日付順）
    ├── INDEX.md              # 記録一覧
    ├── 2026-01-10-docs-restructure.md
    ├── 2026-01-15-plugin-add-neo-tree.md  （例）
    └── ...（新しい記録を追加）
```

### 各ファイルの役割

| ファイル | 説明 | 更新頻度 |
|---------|------|--------|
| [config-reference.md](config-reference.md) | 現在の設定構造・プラグイン・キーマップの詳細ガイド | 低（構造が大きく変わった時のみ） |
| [VERSIONS.md](VERSIONS.md) | インストール済みプラグインのバージョン（ハッシュ）記録 | 低（大型アップデート時のみ） |
| [records/INDEX.md](records/INDEX.md) | 変更記録の一覧 | 高（記録追加時に更新） |
| records/YYYY-MM-DD-*.md | 個別の変更記録ファイル | 日付順に追加 |

### 使い方

1. **初めて設定を理解したい時**
   → [config-reference.md](config-reference.md) を読む

2. **特定の時点でのプラグインバージョンを確認したい時**
   → [VERSIONS.md](VERSIONS.md) を確認

3. **過去の変更内容や理由を調べたい時**
   → [records/INDEX.md](records/INDEX.md) から該当ファイルを探す

4. **新しい変更を記録する時**
   → `records/` に新しいファイルを作成し、[records/INDEX.md](records/INDEX.md) を更新

   例: [2026-01-11-terminal-tabs-guard.md](records/2026-01-11-terminal-tabs-guard.md)
   例: [2026-01-11-scroll-smoothing-and-flicker-fix.md](records/2026-01-11-scroll-smoothing-and-flicker-fix.md)

---

## クイックリファレンス

### よく使うコマンド

```bash
# Lazy プラグイン管理画面を開く
nvim +Lazy

# ヘルスチェック（環境確認）
nvim +checkhealth
```

### よく使うキーマップ

| キー | 機能 |
|------|------|
| `<leader>sh` | ヘルプ検索 |
| `<leader>sf` | ファイル検索 |
| `<leader>h*` | Git操作（`*`は s/r/p/b など） |
| `gr*` | LSP操作（`*`は n/r/d など） |

詳細は [config-reference.md](config-reference.md) を参照。

---

## Copilot Chat（右ペイン）

- **導入:** `CopilotC-Nvim/CopilotChat.nvim` + `zbirenbaum/copilot.lua`
- **初期表示:** 右側縦分割で自動オープン（幅50）。起動後に元のウィンドウへフォーカス復帰。
- **自動起動の無効化:** `vim.g.copilot_chat_autostart = false` を設定。
- **キーマップ:**
  - `<leader>co`: チャットペイン開閉
  - `<leader>cB`: 現バッファを文脈に質問
  - `v` 選択後 `<leader>cv`: 選択範囲を文脈に質問
  - `<leader>cb`: Telescopeでバッファ選択 → 質問
- **認証:** `:Copilot auth` → GitHub認証後 `:Copilot status` で確認

### よく使うコマンド（追加）

```bash
nvim +"Lazy! sync" +qa        # 初回プラグイン同期（非対話）
nvim +Copilot                 # Copilot起動（必要に応じて）
```

## ノート作成日

2026年1月10日（初版作成）
