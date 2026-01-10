# 2026-01-10 ドキュメント整理・notes フォルダ構築

**日時**: 2026-01-10  
**変更タイプ**: 設定・構成変更

---

## 変更概要

Kickstart.nvim の初期設定をドキュメント化し、今後の流動的な記録管理に対応した `notes/` フォルダ構造を構築しました。

---

## 詳細

### 新規作成

#### 1. notes/ ディレクトリ構築

**目的**: 設定ドキュメントと変更履歴を集中管理

**初期ファイル**:
- `config-reference.md` - 設定構造・プラグイン・キーマップの詳細ガイド
- `VERSIONS.md` - プラグインバージョン履歴とスナップショット
- `README.md` - ノート全体のインデックス

**特徴**: Wikiではなく、流動的に記録が溜まっていく形式

#### 2. フォルダ命名

- `docs/` ではなく `notes/` に決定
- 理由: 「流動的に記録が溜まっていく」というコンセプト

### 設定状態（確定）

#### Kickstart.nvim 標準構成

**プラグイン数**: 21個（インストール済み）

| プラグイン | ハッシュ | 役割 |
|----------|--------|------|
| LuaSnip | 5a1e39223db9a0498024a77b8441169d260c8c25 | スニペットエンジン |
| blink.cmp | b19413d214068f316c78978b08264ed1c41830ec | 自動補完エンジン |
| conform.nvim | 8314f4c9e205e7f30b62147069729f9a1227d8bf | コード整形 |
| fidget.nvim | 64463022a1f2ff1318ab22a2ea4125ed9313a483 | LSPステータス表示 |
| gitsigns.nvim | 42d6aed4e94e0f0bbced16bbdcc42f57673bd75e | Git変更マーク |
| guess-indent.nvim | 84a4987ff36798c2fc1169cbaff67960aed9776f | インデント自動検出 |
| lazy.nvim | 306a05526ada86a7b30af95c5cc81ffba93fef97 | プラグインマネージャー |
| lazydev.nvim | 5231c62aa83c2f8dc8e7ba957aa77098cda1257d | Lua開発支援 |
| mason-lspconfig.nvim | e5f73a9e3d271d449685f1059eb1868f4ba276f6 | Mason × LSP統合 |
| mason-tool-installer.nvim | 517ef5994ef9d6b738322664d5fdd948f0fdeb46 | Mason自動インストール |
| mason.nvim | 44d1e90e1f66e077268191e3ee9d2ac97cc18e65 | LSP/ツールマネージャー |
| mini.nvim | a0ae5a65507d009a22b245cb0e9e347690a5f94e | UI小機能集 |
| nvim-lspconfig | 92ee7d42320edfbb81f3cad851314ab197fa324a | LSP設定 |
| nvim-treesitter | 2ba5ec184609a96b513bf4c53a20512d64e27f39 | シンタックスハイライト |
| plenary.nvim | b9fd5226c2f76c951fc8ed5923d85e4de065e509 | Lua汎用ライブラリ |
| telescope-fzf-native.nvim | 6fea601bd2b694c6f2ae08a6c6fab14930c60e2c | Telescope高速検索 |
| telescope-ui-select.nvim | 6e51d7da30bd139a6950adf2a47fda6df9fa06d2 | Telescope UI改善 |
| telescope.nvim | 3333a52ff548ba0a68af6d8da1e54f9cd96e9179 | ファイル検索・ナビゲート |
| todo-comments.nvim | 31e3c38ce9b29781e4422fc0322eb0a21f4e8668 | TODOコメントハイライト |
| tokyonight.nvim | 5da1b76e64daf4c5d410f06bcb6b9cb640da7dfd | カラースキーム（Tokyo Night） |
| which-key.nvim | 3aab2147e74890957785941f0c1ad87d0a44c15a | キーマップヘルプ |

**オプショナルプラグイン**（未有効化）:
- autopairs.lua（括弧自動補完）
- debug.lua（デバッガー機能）
- gitsigns.lua（推奨キーマップ）
- indent_line.lua（インデント表示）
- lint.lua（コード検査）
- neo-tree.lua（ファイルツリー）

#### 重要な設定値

```lua
-- リーダーキー
vim.g.mapleader = ' '
vim.g.maplocalleader = ' '

-- Nerd Font未使用
vim.g.have_nerd_font = false

-- 基本オプション
vim.o.number = true              -- 行番号表示
vim.o.mouse = 'a'                -- マウス有効
vim.o.clipboard = 'unnamedplus'  -- クリップボード同期
vim.o.tabstop = 2                -- タブ幅
vim.o.shiftwidth = 2             -- インデント幅
```

#### キーマップ構成

| プリフィックス | 用途 | 例 |
|-------------|------|-----|
| `<leader>` | スペースキー（全機能への玄関） | `<leader>sf` (ファイル検索) |
| `gr` | LSP関連（Go to/Rename） | `grd` (定義へジャンプ) |
| `<leader>s` | 検索・ナビゲート | `<leader>sh` (ヘルプ検索) |
| `<leader>h` | Git操作・ヘルプ | `<leader>hs` (ハンクステージ) |
| `<C-h/j/k/l>` | ウィンドウ移動 | `<C-h>` (左へ移動) |

---

## 関連ファイル

- [notes/README.md](../README.md) - ノート全体のインデックス
- [notes/config-reference.md](../config-reference.md) - 設定詳細ガイド
- [notes/VERSIONS.md](../VERSIONS.md) - プラグインバージョン管理
- [init.lua](../../init.lua) - メイン設定ファイル

---

## 今後への影響

- ✅ ドキュメント体系が明確化
- ✅ 変更履歴が追跡可能
- ✅ LLMとの連携効率化（個別記録ファイルでコンテキスト節約）
- 📋 今後の設定変更は `notes/records/` に新しいファイルを追加

---

**記録作成日**: 2026年1月10日
