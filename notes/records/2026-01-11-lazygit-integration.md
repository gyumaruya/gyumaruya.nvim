# 2026-01-11 Lazygit 統合

**日時**: 2026年1月11日  
**変更タイプ**: Git ツール統合

---

## 変更概要

LazyGit（Git UI ツール）を Neovim 内から `<leader>gg` キーマップで起動できるように統合しました。

---

## 詳細

### 1. Lazygit プラグイン追加

#### 変更ファイル
- `init.lua`

#### 実装内容

```lua
{
  'kdheepak/lazygit.nvim',
  cmd = { 'LazyGit', 'LazyGitCurrentFile', 'LazyGitFilter', 'LazyGitFilterCurrentFile' },
  dependencies = { 'nvim-lua/plenary.nvim' },
  keys = {
    { '<leader>gg', '<cmd>LazyGit<CR>', desc = '[G]it UI (LazyGit)' },
  },
  config = function()
    vim.g.lazygit_use_neovim_remote = true
  end,
}
```

**主な設定**:
- **遅延読み込み**: `cmd` でコマンド実行時に自動ロード
- **キーマップ**: `<leader>gg` でワンキーで LazyGit 起動
- **Neovim リモート**: `vim.g.lazygit_use_neovim_remote = true` で Neovim との連携を有効化

### 2. ターミナルバッファの干渉排除

#### 変更ファイル
- `init.lua` (toggleterm 設定部分)

#### 問題と対策

**問題点**:
- LazyGit ウィンドウは toggleterm ではなく、外部プロセスとして動作
- toggleterm 設定の自動挿入モード復帰が LazyGit に干渉していた

**対策**:
- `TermEnter` と `InsertLeave` の自動コマンドを `filetype == 'toggleterm'` で限定
- LazyGit など外部プロセスには干渉しないようガード

```lua
-- TermEnter: toggleterm のみに限定
if vim.bo.filetype ~= 'toggleterm' then
  return
end

-- InsertLeave: toggleterm のみに限定
if vim.bo.filetype ~= 'toggleterm' then
  return
end
```

### 3. グローバル winbar 設定の改善

#### 変更ファイル
- `init.lua` (BufEnter autocmd)

#### 改善点

除外バッファタイプを拡張し、特殊なバッファには winbar を設定しないように改善:

```lua
local ft = vim.bo.filetype
local buftype = vim.bo.buftype
if ft == 'neo-tree' or ft == 'TelescopePrompt' or ft == 'lazy' or ft == 'mason' or ft == 'help' 
   or ft == 'toggleterm' or ft == 'lazygit' or buftype == 'nofile' or buftype == 'nowrite' then
  return
end
```

**除外対象**:
- `toggleterm`, `lazygit`: ターミナル系
- `nofile`, `nowrite`: Telescope popup など一時バッファ

---

## 動作確認

### 正常な動作
✅ `<leader>gg` キーマップで LazyGit が起動  
✅ LazyGit 内でキーボード入力・マウス操作が機能

### 検討事項
- Neo-tree ペイン内にボタンを配置する案は、クリックハンドラのコンテキスト問題で実装を断念
- キーマップのシンプルさと安定性を優先

---

## 関連ファイル

- [init.lua](init.lua#L335-L353) - Lazygit プラグイン設定
- [init.lua](init.lua#L1184-L1210) - toggleterm 干渉除外設定
- [init.lua](init.lua#L186-L206) - グローバル winbar 除外条件

