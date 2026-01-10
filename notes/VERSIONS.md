# プラグインバージョン履歴

## 概要

各プラグインのハッシュとインストール日を記録します。
`lazy-lock.json` から自動生成される情報であり、設定の変更点追跡に活用します。

---

## 2026年1月10日（初版記録）

**記録時刻**: 2026-01-10

**Neovim環境**:
- OS: macOS
- Neovimバージョン確認方法: `:checkhealth` で確認

**設定の特徴**:
- Kickstart.nvimの標準構成に基づいた初期セットアップ
- Nerd Fontは未使用（`vim.g.have_nerd_font = false`）
- Tokyo Night カラースキームを使用
- LSP統合により Python, Lua等の言語対応準備完了

### インストール済みプラグイン一覧

| プラグイン | ハッシュ | ブランチ | 役割 |
|----------|--------|--------|------|
| LuaSnip | 5a1e39223db9a0498024a77b8441169d260c8c25 | master | スニペットエンジン |
| blink.cmp | b19413d214068f316c78978b08264ed1c41830ec | main | 自動補完エンジン |
| conform.nvim | 8314f4c9e205e7f30b62147069729f9a1227d8bf | master | コード整形 |
| fidget.nvim | 64463022a1f2ff1318ab22a2ea4125ed9313a483 | main | LSPステータス表示 |
| gitsigns.nvim | 42d6aed4e94e0f0bbced16bbdcc42f57673bd75e | main | Git変更マーク |
| guess-indent.nvim | 84a4987ff36798c2fc1169cbaff67960aed9776f | main | インデント自動検出 |
| lazy.nvim | 306a05526ada86a7b30af95c5cc81ffba93fef97 | main | プラグインマネージャー |
| lazydev.nvim | 5231c62aa83c2f8dc8e7ba957aa77098cda1257d | main | Lua開発支援 |
| mason-lspconfig.nvim | e5f73a9e3d271d449685f1059eb1868f4ba276f6 | main | Mason × LSP統合 |
| mason-tool-installer.nvim | 517ef5994ef9d6b738322664d5fdd948f0fdeb46 | main | Mason自動インストール |
| mason.nvim | 44d1e90e1f66e077268191e3ee9d2ac97cc18e65 | main | LSP/ツールマネージャー |
| mini.nvim | a0ae5a65507d009a22b245cb0e9e347690a5f94e | main | UI小機能集 |
| nvim-lspconfig | 92ee7d42320edfbb81f3cad851314ab197fa324a | master | LSP設定 |
| nvim-treesitter | 2ba5ec184609a96b513bf4c53a20512d64e27f39 | main | シンタックスハイライト |
| plenary.nvim | b9fd5226c2f76c951fc8ed5923d85e4de065e509 | master | Lua汎用ライブラリ |
| telescope-fzf-native.nvim | 6fea601bd2b694c6f2ae08a6c6fab14930c60e2c | main | Telescope高速検索 |
| telescope-ui-select.nvim | 6e51d7da30bd139a6950adf2a47fda6df9fa06d2 | master | Telescope UI改善 |
| telescope.nvim | 3333a52ff548ba0a68af6d8da1e54f9cd96e9179 | master | ファイル検索・ナビゲート |
| todo-comments.nvim | 31e3c38ce9b29781e4422fc0322eb0a21f4e8668 | main | TODOコメントハイライト |
| tokyonight.nvim | 5da1b76e64daf4c5d410f06bcb6b9cb640da7dfd | main | カラースキーム（Tokyo Night） |
| which-key.nvim | 3aab2147e74890957785941f0c1ad87d0a44c15a | main | キーマップヘルプ |

### 未有効化プラグイン（オプション）

以下のプラグインは `lua/kickstart/plugins/` に定義されていますが、現在 `init.lua` で有効化されていません：

| ファイル | プラグイン | 説明 |
|---------|----------|------|
| autopairs.lua | windwp/nvim-autopairs | 括弧自動補完 |
| debug.lua | mfussenegger/nvim-dap | デバッガー機能 |
| gitsigns.lua | gitsigns推奨キーマップ | （本体はインストール済み） |
| indent_line.lua | lukas-reineke/indent-blankline.nvim | インデント表示 |
| lint.lua | mfussenegger/nvim-lint | コード検査（linting） |
| neo-tree.lua | nvim-neo-tree/neo-tree.nvim | ファイルツリー |

**有効化方法**: `init.lua` の末尾付近にある以下の行をアンコメント：

```lua
-- require 'kickstart.plugins.debug',
-- require 'kickstart.plugins.indent_line',
-- require 'kickstart.plugins.lint',
-- require 'kickstart.plugins.autopairs',
-- require 'kickstart.plugins.neo-tree',
-- require 'kickstart.plugins.gitsigns',
```

---

## 重要な設定スナップショット

### init.lua の重要項目

```lua
-- リーダーキー設定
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

### LSP設定

```lua
-- 有効化言語サーバー:
local servers = {
  lua_ls = {
    settings = {
      Lua = {
        completion = { callSnippet = 'Replace' },
      },
    },
  },
}

-- インストール対象ツール:
local ensure_installed = {
  'stylua',  -- Lua整形ツール
}
```

### キーマッププリフィックス

- `<leader>` = スペースキー（全機能への玄関）
- `gr` = LSP関連（Go to/Rename）
- `<leader>s` = Search（検索・ナビゲート）
- `<leader>h` = Hunk/Help（Git・ヘルプ）
- `<C-h/j/k/l>` = ウィンドウ移動

---

## 今後の更新方針

このファイルは以下の場合に更新します：

1. **新しいプラグインを追加した時**
   - プラグイン名
   - ハッシュ
   - 役割・説明
   - 有効化キーマップ（あれば）

2. **既存プラグインを削除した時**
   - 削除理由
   - 代替プラグイン（あれば）

3. **プラグインを大幅にアップデートした時**
   - 新しいハッシュ
   - 主な変更点
   - 設定への影響

4. **設定を大きく変更した時**
   - 変更項目
   - 変更理由
   - 参考資料

### 記録フォーマット例

```markdown
## YYYY年M月D日（更新時刻）

**変更内容**: [簡潔に何を変更したか]

**プラグイン追加の場合**:
| 名称 | ハッシュ | ブランチ | 理由 |

**プラグイン削除の場合**:
- [削除したプラグイン]: [理由]

**設定変更の場合**:
- [項目]: [変更前] → [変更後]（[理由]）

**関連ノート**:
- [notes/records/INDEX.md](records/INDEX.md) で関連する記録を検索
```

---

## クイックリファレンス

### ハッシュ確認方法

```bash
# lazy-lock.json から直接確認
cat ~/.config/kickstart/lazy-lock.json | jq '.["プラグイン名"]'

# Neovim内から確認
:Lazy  # (U キーで詳細表示)
```

### プラグイン更新確認

```bash
# 更新可能なプラグインを表示
:Lazy

# 更新実行
:Lazy update

# 更新後、lazy-lock.json のハッシュが自動更新される
```

---

**初版作成日**: 2026年1月10日
