# 2026-01-11 Copilot Chat ウィンドウ保護の完全再設計

## 背景
前回の記録（[2026-01-11-copilot-chat-focus-fix.md](2026-01-11-copilot-chat-focus-fix.md)）で `BufWinEnter` を用いた保護に切り替えましたが、以下の問題が発生：
- Copilot Chat ペインへのフォーカスができなくなる（過度な保護）
- Neo-tree 操作時に `nui.nvim` 経由のエラー（`vim.api.get_current_win()` API名誤り）

これらの問題を根本的に解決し、より堅牢な保護機構を実装しました。

## 変更概要
1. **Copilot Chat ウィンドウの明示的な管理**
   - `winfixbuf=true` でウィンドウをバッファに固定
   - グローバル変数 `vim.g.copilot_chat_win` でウィンドウを追跡
   - `bufhidden='hide'` でバッファを保持

2. **ウィンドウ復元ロジックの実装**
   - Copilot Chat バッファが他のウィンドウに表示された場合、自動的に元の専用ウィンドウへ戻す
   - 通常のファイルバッファが Copilot Chat ウィンドウに表示された場合、ファイルペインへリダイレクト
   - 再帰呼び出しを防ぐ `copilot_chat_restore_busy` フラグ

3. **Copilot CLI との共存**
   - `copilot_cli_window` 変数でCLIウィンドウを識別
   - Neo-tree の `<CR>` と `<2-LeftMouse>` で CLI ウィンドウを除外

4. **Neo-tree ファイル開き動作の改善**
   - `<CR>` (Enter) キーで同じロジック適用（一貫性）
   - ウィンドウ選択時に CLI ウィンドウを除外
   - フォールバック: CLI ウィンドウが唯一のターゲットの場合は利用

## 実装詳細

### init.lua の変更

#### 1. FileType autocmd の拡張
```lua
vim.api.nvim_create_autocmd('FileType', {
  pattern = 'copilot-chat',
  callback = function(ev)
    local w = vim.fn.bufwinid(ev.buf)
    if w > 0 then
      vim.api.nvim_win_set_option(w, 'winfixwidth', true)
      pcall(vim.api.nvim_win_set_option, w, 'winfixbuf', true)  -- NEW
      pcall(vim.api.nvim_win_set_var, w, 'copilot_chat_window', true)
      vim.g.copilot_chat_win = w  -- NEW: グローバル追跡
    end
    vim.bo[ev.buf].bufhidden = 'hide'  -- NEW
    vim.g.copilot_chat_bufnr = ev.buf  -- NEW: バッファ追跡
  end,
})
```

#### 2. 包括的な restore_copilot_chat_window() 関数
- **目的**: Copilot Chat バッファとウィンドウの対応を常に維持
- **動作**:
  1. Copilot Chat ウィンドウを特定（既知のウィンドウ or 全ウィンドウを走査）
  2. そのウィンドウに表示されているバッファの filetype を確認
  3. `copilot-chat` 以外の場合、バッファを通常ウィンドウへ移動
  4. Copilot Chat バッファを元の専用ウィンドウへ復元
- **イベント**: `BufWinEnter` と `WinEnter` の両方で発火

#### 3. Copilot CLI キーマップの拡張
- ターゲットウィンドウ選択時に `copilot_cli_window` を除外
- CLI 起動後、そのウィンドウに `copilot_cli_window=true` を付与
- `winfixbuf=false` でウィンドウを解放（CLI バッファを表示可能に）
- `bufhidden='hide'` で CLI バッファを保持

### neo-tree.lua の変更

#### 1. `<CR>` (Enter) キーマッピングの追加
```lua
['<CR>'] = function(state)
  local node = state.tree:get_node()
  if not node or not node.path or node.type == 'message' then
    return
  end

  local function is_file_window(win)
    -- filetype, buftype, copilot_cli_window をチェック
    -- ...
  end

  local target_win = nil
  for _, w in ipairs(vim.api.nvim_tabpage_list_wins(0)) do
    if is_file_window(w) then
      target_win = w
      break
    end
  end
  if not target_win and vim.g.copilot_cli_win then
    target_win = vim.g.copilot_cli_win
  end

  if target_win then
    vim.api.nvim_set_current_win(target_win)
  end

  require('neo-tree.sources.filesystem.commands').open(state)
end,
```

#### 2. `<2-LeftMouse>` の改善
- 同じ `is_file_window()` ロジックに統一
- CLI ウィンドウのチェックを追加
- フォールバック処理（CLI ウィンドウが唯一のターゲット）

## 技術的な詳細

### winfixbuf の活用
- Neovim の `winfixbuf` オプション（`:help winfixbuf`）を使用
- ウィンドウを特定のバッファに固定（通常はターミナル等で使用）
- Copilot Chat ウィンドウに適用することで、他のバッファの侵入を防ぐ

### 再帰呼び出し防止
- `vim.g.copilot_chat_restore_busy` フラグでガード
- `BufWinEnter` と `WinEnter` が相互に発火する可能性があるため

### ウィンドウ識別の多層アプローチ
1. グローバル変数 `vim.g.copilot_chat_win` による追跡
2. ウィンドウ変数 `copilot_chat_window` による識別
3. バッファの `filetype='copilot-chat'` によるフォールバック

### エラーハンドリング
- すべての API 呼び出しを `pcall()` でラップ
- 外部関数全体を `pcall(function() ... end)` で包含

## 結果

### 解決した問題
- ✅ Copilot Chat ペインへのフォーカスが可能
- ✅ ファイルが Copilot Chat ウィンドウに誤表示されない
- ✅ Copilot Chat バッファが他ウィンドウに移動しても自動復元
- ✅ Neo-tree 操作時のエラーが解消
- ✅ Copilot CLI ウィンドウと通常ファイルウィンドウを区別

### 動作確認項目
1. **基本動作**
   - Copilot Chat ペインへのフォーカス（`<C-w>` 等）
   - Neo-tree からファイルを開くとファイルペインで表示
   - `<leader>cs` で Copilot CLI が正しいペインで起動

2. **エッジケース**
   - Copilot Chat バッファを `:buffer` で他ウィンドウに開いた場合 → 自動的に専用ウィンドウへ復元
   - ファイルバッファが何らかの理由で Copilot Chat ウィンドウに表示 → 即座にファイルペインへ移動
   - Neo-tree で Enter/ダブルクリック → CLI ウィンドウを避けてファイルペインへ（CLI が唯一のターゲットの場合を除く）

## 今後の改善可能性
- `:wincmd` 系のコマンド実行後にも保護が働くか確認
- `:split` や `:vsplit` でのウィンドウ分割時の挙動を検証
- 複数タブページでの動作確認

## 関連ファイル
- [init.lua](../../init.lua) - Copilot Chat 設定（~540-720行）
- [lua/kickstart/plugins/neo-tree.lua](../../lua/kickstart/plugins/neo-tree.lua) - Neo-tree カスタムマッピング

## 関連記録
- [2026-01-11-copilot-chat-integration.md](2026-01-11-copilot-chat-integration.md) - 初回統合
- [2026-01-11-copilot-chat-focus-fix.md](2026-01-11-copilot-chat-focus-fix.md) - BufWinEnter 移行（今回で置き換え）

---

**記録作成日**: 2026年1月11日
