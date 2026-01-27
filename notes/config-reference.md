# Kickstart.nvim 設定リファレンス

## このドキュメントについて

このドキュメントは、Kickstart.nvimリポジトリの設定構造と各ファイルの役割を日本語で解説しています。
Neovim初心者向けに、設定マップと各種設定の相互関係を明記しています。

---

## リポジトリ全体の構造

```
~/.config/kickstart/
├── init.lua                      # メイン設定ファイル（最重要）
├── lazy-lock.json                # プラグインバージョン管理
├── README.md                      # プロジェクト説明
├── notes/                         # 設定ノート群
│   ├── README.md                 # ノート全体のインデックス
│   ├── config-reference.md       # このファイル
│   ├── VERSIONS.md               # プラグインバージョン
│   └── records/                  # 変更記録フォルダ
├── doc/                           # Kickstart公式ドキュメント
├── lua/
│   ├── kickstart/                # 公式提供のプラグイン設定
│   │   ├── health.lua            # ヘルスチェック機能
│   │   └── plugins/              # 個別プラグイン設定（オプション）
│   │       ├── autopairs.lua     # 括弧自動補完
│   │       ├── debug.lua         # デバッガー設定
│   │       ├── gitsigns.lua      # Git統合（推奨キーマップ付き）
│   │       ├── indent_line.lua   # インデント表示
│   │       ├── lint.lua          # コード検査
│   │       └── neo-tree.lua      # ファイルツリー
│   └── custom/
│       └── plugins/
│           └── init.lua          # ユーザー独自プラグイン追加用
└── scripts/
    └── check-dependencies.sh     # 依存関係チェック
```

---

## 各ファイルの役割と関係

### 1. init.lua（メイン設定ファイル）

**位置**: `~/.config/kickstart/init.lua`

**概要**: Neovim起動時に最初に読み込まれる最重要ファイルです。
全体の設定と、ほぼすべてのプラグインの基本設定が含まれています。

**主な内容**:

| セクション | 説明 | 行番号（概略） |
|----------|------|--------------|
| Vim オプション設定 | 行番号表示、クリップボード、インデント等 | 100-160 |
| キーマップ | 基本的な移動やコマンド | 170-230 |
| オートコマンド | イベント発生時の自動処理 | 240-280 |
| lazy.nvimセットアップ | プラグインマネージャーの初期化 | 290-320 |
| プラグイン定義 | 各プラグインの設定一覧 | 320-1000 |

**重要な設定値**:

```lua
vim.g.mapleader = ' '          # リーダーキー（スペースキー）の設定
vim.g.have_nerd_font = false   # Nerd Font使用判定（false=未使用）
```

**キーマップの中心（プリフィックス）**:
- `<leader>` = スペースキー（各種機能のスタート）
- `<C-h/j/k/l>` = ウィンドウ移動
- `gr` で始まるマップ = LSP機能（コード定義ジャンプなど）
- `<leader>s` で始まるマップ = 検索機能（Telescope）
- `<leader>h` で始まるマップ = Git機能（Gitsigns）

---

### 2. lazy-lock.json（プラグインバージョン管理）

**位置**: `~/.config/kickstart/lazy-lock.json`

**概要**: インストールされているプラグインのバージョン（コミットハッシュ）を管理します。
Gitの `package-lock.json` のような役割です。

**記載情報**:

```json
{
  "プラグイン名": { "branch": "ブランチ", "commit": "コミットハッシュ" },
  "LuaSnip": { "branch": "master", "commit": "5a1e..." },
  "blink.cmp": { "branch": "main", "commit": "b194..." }
}
```

**用途**:
- プラグインのバージョン固定
- 複数マシン間での設定の一貫性維持
- `:Lazy update` コマンド実行時に参照

---

### 3. lua/kickstart/ フォルダ（公式プラグイン設定）

公式が提供するプラグイン設定ファイル群です。
`init.lua` からコメントをアンコメント（`--` を削除）すると有効になります。

#### 3.1 health.lua（ヘルスチェック）

**位置**: `lua/kickstart/health.lua`

**概要**: Neovim環境のセットアップ状況を確認する機能です。

**確認項目**:
- Neovimバージョン（0.10以上が必須）
- 外部ツール（git, make, unzip, rg）のインストール状態

**使い方**: Neovim内で `:checkhealth` コマンドを実行

---

#### 3.2 plugins/ フォルダ（オプショナルプラグイン）

各プラグインは **個別のLuaファイル** として分かれています。

##### autopairs.lua（括弧自動補完）

```lua
# 役割: 括弧を入力すると自動的に閉じ括弧を挿入
# 有効化: init.luaで require 'kickstart.plugins.autopairs' を追加
# 依存: windwp/nvim-autopairs プラグイン
```

**キーマップ**: 特になし（自動動作）

---

##### gitsigns.lua（Git機能統合 - 推奨）

```lua
# 役割: Git変更をガター（左側の番号欄）に表示 + Git操作キーマップ
# init.luaでの状態: 基本設定は既に含まれている（行300付近）
# 本ファイルの用途: さらに詳細なキーマップを追加
```

**このファイルで追加されるキーマップ**:

| キー | 機能 | 説明 |
|------|------|------|
| `]c` | 次のGit変更へ移動 | ファイル内の変更箇所をナビゲート |
| `[c` | 前のGit変更へ移動 | ファイル内の変更箇所をナビゲート |
| `<leader>hs` | ハンク（変更単位）をステージ | Git add の部分実行 |
| `<leader>hr` | ハンクをリセット | Git reset の部分実行 |
| `<leader>hS` | バッファ全体をステージ | ファイル全体をGit add |
| `<leader>hp` | ハンク内容をプレビュー | 変更内容を確認 |
| `<leader>hb` | 行のblameを表示 | 誰がいつ変更したかを表示 |

**有効化**: init.luaで `require 'kickstart.plugins.gitsigns'` を追加

---

##### neo-tree.lua（ファイルツリー表示）

```lua
# 役割: VSCodeのファイルエクスプローラーのようなファイルツリー表示
# プラグイン: nvim-neo-tree/neo-tree.nvim
# 依存: plenary.nvim, nvim-web-devicons, nui.nvim
```

**キーマップ**:

| キー | 機能 | 説明 |
|------|------|------|
| `\` (バックスラッシュ) | NeoTree開く/閉じる | ファイルツリーをトグル表示 |

**有効化**: init.luaで `require 'kickstart.plugins.neo-tree'` を追加

---

##### indent_line.lua（インデント表示）

```lua
# 役割: インデントレベルを視覚的に表示（細い線で表示）
# プラグイン: lukas-reineke/indent-blankline.nvim
```

**有効化**: init.luaで `require 'kickstart.plugins.indent_line'` を追加

---

##### lint.lua（コード検査）

```lua
# 役割: ファイル保存時や編集中にコード問題を検出
# プラグイン: mfussenegger/nvim-lint
# 例: Pythonの文法エラー、JavaScriptの警告など
```

**有効化**: init.luaで `require 'kickstart.plugins.lint'` を追加

---

##### debug.lua（デバッガー）

```lua
# 役割: ブレークポイント設定、ステップ実行などのデバッグ機能
# プラグイン: mfussenegger/nvim-dap
# 必要: 言語ごとのデバッグアダプターをMasonで別途インストール
```

**有効化**: init.luaで `require 'kickstart.plugins.debug'` を追加

---

### 4. lua/custom/plugins/ フォルダ（ユーザー独自設定）

**位置**: `lua/custom/plugins/init.lua`

**概要**: ユーザーが独自にプラグインを追加するための場所です。
Kickstartが更新されても、この領域は変更されません。

**現在の状態**: 空（`return {}`）

**使い方の例**:

```lua
-- ユーザー独自プラグインを追加する場合
return {
  {
    'プラグイン名',
    opts = { /* 設定 */ },
    keys = { /* キーマップ */ },
  },
}
```

**有効化方法**: init.luaで以下の行をアンコメント
```lua
{ import = 'custom.plugins' },
```

---

## init.lua 内の設定構成図

```
init.lua
├── 1. vim.o（オプション設定）
│   ├── number（行番号表示）
│   ├── mouse（マウス有効化）
│   ├── clipboard（クリップボード同期）
│   └── ... その他の基本設定
│
├── 2. vim.keymap.set（基本キーマップ）
│   ├── <Esc>（ハイライト解除）
│   ├── <C-h/j/k/l>（ウィンドウ移動）
│   └── ...
│
├── 3. vim.api.nvim_create_autocmd（自動処理）
│   └── TextYankPost（テキストコピー時のハイライト）
│
└── 4. lazy.nvim によるプラグイン設定
    ├── which-key（キーマップヘルプ表示）
    ├── telescope（ファイル検索）
    ├── LSP関連（言語サーバー）
    │   ├── nvim-lspconfig
    │   ├── mason（LSPマネージャー）
    │   └── blink.cmp（自動補完）
    ├── conform.nvim（コード整形）
    ├── tokyonight.nvim（カラースキーム）
    ├── todo-comments.nvim（TODOハイライト）
    ├── mini.nvim（ステータスライン等）
    └── nvim-treesitter（シンタックスハイライト）
```

---

## プラグイン相互関係図

### コア部分（LSP・補完）

```
nvim-lspconfig
├── 依存: mason.nvim（言語サーバーのインストール）
├── 依存: blink.cmp（補完エンジン）
│   └── 依存: LuaSnip（スニペットエンジン）
└── 設定: conform.nvim でコード整形
```

**流れ**: ファイルを開く → LSP起動 → blink.cmpが補完候補表示

---

### ナビゲーション・検索部分

```
telescope.nvim（ファイル検索）
├── 依存: plenary.nvim（Lua汎用ライブラリ）
├── 依存: telescope-fzf-native.nvim（高速検索）
└── 統合: LSP機能（定義ジャンプなど）
```

**キーマップ**: `<leader>s` + 文字（例: `<leader>sf` = ファイル検索）

---

### Git関連

```
gitsigns.nvim（init.luaで定義）
└── 追加設定: lua/kickstart/plugins/gitsigns.lua（詳細キーマップ）
```

**追加予定**: neo-tree.lua（ファイルツリー）

---

### UI・表示関連

```
tokyonight.nvim（カラースキーム）
│
mini.nvim
├── mini.ai（テキストオブジェクト改善）
├── mini.surround（括弧・引用符操作）
└── mini.statusline（ステータスライン）
│
which-key.nvim（キーマップヘルプ）
│
nvim-treesitter（シンタックスハイライト）
│
nvim-scrollbar（スクロールバー）
└── 統合: nvim-hlslens（検索ハイライト表示）
```

---

## キーマップ一覧（重要なものから順）

### リーダーキー関連（`<leader>` = スペースキー）

**検索・ナビゲーション** (`<leader>s`):
- `<leader>sh` = ヘルプ検索
- `<leader>sk` = キーマップ検索
- `<leader>sf` = ファイル検索
- `<leader>sw` = 単語検索
- `<leader>sg` = Grep検索
- `<leader>sd` = 診断情報検索
- `<leader>sr` = 前回の検索を再実行

**Git操作** (`<leader>h`):
- `<leader>hs` = ハンクステージ
- `<leader>hr` = ハンクリセット
- `<leader>hp` = ハンクプレビュー
- `<leader>hb` = Blame表示

**その他**:
- `<leader>f` = コード整形
- `<leader>q` = 診断情報をQuickfixリストに表示

### LSP関連（`gr` で始まる）

- `grn` = 変数をリネーム
- `gra` = コードアクション
- `grr` = 参照を検索
- `gri` = 実装を検索
- `grd` = 定義へジャンプ
- `grt` = 型定義へジャンプ
- `gO` = ドキュメント内のシンボル一覧
- `gW` = ワークスペース内のシンボル一覧

### ウィンドウ操作

- `<C-h>` = 左のウィンドウへ移動
- `<C-j>` = 下のウィンドウへ移動
- `<C-k>` = 上のウィンドウへ移動
- `<C-l>` = 右のウィンドウへ移動

### ファイル表示（オプション）

- `\` = NeoTree表示/非表示（neo-tree.luaを有効化した場合）

---

### スクロール関連（マウス）

- ノーマル: [ScrollWheelUp](../init.lua#L119) / [ScrollWheelDown](../init.lua#L120) → 1行スクロール（`<C-y>`/`<C-e>`）
- ビジュアル: [ScrollWheelUp](../init.lua#L121) / [ScrollWheelDown](../init.lua#L122) → 1行スクロール
- インサート: [ScrollWheelUp](../init.lua#L123) / [ScrollWheelDown](../init.lua#L124) → 1行スクロール（`<C-o>` 経由）

### 検索ハイライト（スクロールバー連携）

- セットアップ: [hlslens](../init.lua#L1226-L1234), [scrollbar + search handler](../init.lua#L1239-L1253)
  - `n`, `N`, `*`, `#`, `g*`, `g#` の移動で `hlslens` を開始
  - スクロールバーに検索ヒットが可視化されます

## 設定の有効化と無効化

### 方法1: プラグインをコメントアウト（完全削除）

init.luaの該当行をコメント（`--` を追加）または削除します。

例（gitsignsを無効化）:
```lua
-- { -- Adds git related signs to the gutter, as well as utilities for managing changes
--   'lewis6991/gitsigns.nvim',
--   opts = {
--     ...
--   },
-- },
```

### 方法2: オプショナルプラグインを有効化

init.luaの末尾付近にある以下の行をアンコメント:

```lua
-- require 'kickstart.plugins.debug',
-- require 'kickstart.plugins.indent_line',
-- require 'kickstart.plugins.lint',
-- require 'kickstart.plugins.autopairs',
-- require 'kickstart.plugins.neo-tree',
-- require 'kickstart.plugins.gitsigns', -- adds gitsigns recommend keymaps
```

その後、Neovimを再起動（またはヘルスチェック`:checkhealth` を実行）。

### 方法3: 独自プラグインを追加

1. `lua/custom/plugins/init.lua` を編集
2. プラグイン仕様を追加
3. init.luaで import を有効化:

```lua
{ import = 'custom.plugins' },
```

---

## 設定変更の流れ

```
1. init.lua を編集
         ↓
2. Neovim再起動（または :source $MYVIMRC）
         ↓
3. :Lazy コマンドでプラグイン状態を確認
         ↓
4. キーマップを確認（<leader>sk）
         ↓
5. 問題あれば :checkhealth で診断
```

---

## よくある設定変更例

### 1. カラースキーム変更

init.luaの以下の部分を変更:

```lua
-- 変更前:
'folke/tokyonight.nvim',

-- 例: Dracula に変更:
'dracula/vim',

-- その後、config内で:
vim.cmd.colorscheme 'dracula'
```

### 2. インデント幅変更

init.luaの vim.o セクションで:

```lua
vim.o.tabstop = 2     # タブ幅
vim.o.shiftwidth = 2  # インデント幅
```

### 3. 言語サーバーを追加

init.luaの `servers` テーブルに追加:

```lua
local servers = {
  lua_ls = { ... },  -- 既存
  pyright = {},      -- Python言語サーバー追加
  ts_ls = {},        # TypeScript言語サーバー追加
}
```

その後 `:Mason` でインストール。

---

## トラブルシューティング

### エラーが出ている場合

**対処法1**: `:checkhealth` コマンドで診断
```
Neovimバージョン、外部ツール、プラグインの状態を確認
```

**対処法2**: `:Lazy` でプラグイン状態確認
```
U = 更新可能
X = エラー
```

### キーマップが効かない

1. `<leader>sk` で登録されているキーマップを確認
2. キーバインディングが競合していないか確認
3. プラグインが正しく読み込まれているか `:Lazy` で確認

### LSP補完が出ない

1. `:Mason` でPython/JavaScript等の言語サーバーがインストール済みか確認
2. `:LspInfo` でLSPが起動しているか確認
3. `:checkhealth` で外部ツールをチェック

---

## リソース・参考資料

### Neovim公式ドキュメント
- `:help lua-guide` - Lua設定ガイド
- `:help lspconfig` - LSP設定
- `:help telescope.builtin` - Telescope機能一覧

### プラグイン公式リポジトリ
- [lazy.nvim](https://github.com/folke/lazy.nvim)
- [nvim-lspconfig](https://github.com/neovim/nvim-lspconfig)
- [telescope.nvim](https://github.com/nvim-telescope/telescope.nvim)
- [gitsigns.nvim](https://github.com/lewis6991/gitsigns.nvim)
- [neo-tree.nvim](https://github.com/nvim-neo-tree/neo-tree.nvim)

### Kickstart.nvim公式
- [GitHub - Kickstart.nvim](https://github.com/nvim-lua/kickstart.nvim)
