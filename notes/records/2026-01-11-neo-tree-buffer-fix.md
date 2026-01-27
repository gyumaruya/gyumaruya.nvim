# 2026-01-11 Neo-tree バッファ幅の修正 & Terminal統合機能補足

## 概要
Bufferlineのタブにある✕ボタンを押すと、Neo-treeが全画面に広がってしまう問題を修正しました。
また、同時に実装されたTerminal統合機能の追加実装を記録します。

## 問題内容

### Neo-tree幅の問題
- Bufferlineのバッファクローズボタンを押すとNeo-treeだけが残り、全画面に広がってしまう
- 複数のバッファが開いている場合でも、タブを閉じると他のバッファが表示されず、Neo-treeが広がっていた
- Neo-treeのウィンドウ幅が30に固定されていなかった

## 修正内容

### 1. Bufferlineの`close_command`カスタマイズ（init.lua）
バッファを閉じる際の動作を改善：
- 削除対象のバッファが現在のバッファの場合、別のリストされたバッファを探す
- 別のバッファがあれば、そこに切り替えてから削除
- 別のバッファがない場合のみ新しい空バッファ（enew）を作成
- 削除後、Neo-treeのウィンドウ幅を常に30に維持

```lua
close_command = function(bufnum)
  local normal_buffers = vim.tbl_filter(function(buf)
    if not vim.api.nvim_buf_is_valid(buf) then
      return false
    end
    local ft = vim.api.nvim_buf_get_option(buf, 'filetype')
    return vim.api.nvim_buf_get_option(buf, 'buflisted') and ft ~= 'neo-tree'
  end, vim.api.nvim_list_bufs())
  
  if vim.api.nvim_get_current_buf() == bufnum then
    local next_buf = nil
    for _, buf in ipairs(normal_buffers) do
      if buf ~= bufnum then
        next_buf = buf
        break
      end
    end
    
    if next_buf then
      vim.api.nvim_set_current_buf(next_buf)
    else
      vim.cmd 'enew'
    end
  end
  
  vim.cmd('bdelete! ' .. bufnum)
  
  -- Neo-treeの幅を維持
  vim.schedule(function()
    for _, win in ipairs(vim.api.nvim_list_wins()) do
      local buf = vim.api.nvim_win_get_buf(win)
      if vim.api.nvim_buf_is_valid(buf) then
        local ft = vim.api.nvim_buf_get_option(buf, 'filetype')
        if ft == 'neo-tree' then
          vim.api.nvim_win_set_width(win, 30)
        end
      end
    end
  end)
end
```

### 2. Bufferlineの`offsets`に`separator`を追加（init.lua）
Neo-treeとの境界を明確にする区切り線を表示

### 3. Neo-treeのオートコマンド追加（neo-tree.lua）
`BufEnter`と`WinEnter`イベント時にNeo-treeのウィンドウ幅を常に30に固定：
```lua
vim.api.nvim_create_autocmd({ 'BufEnter', 'WinEnter' }, {
  callback = function()
    local winid = vim.api.nvim_get_current_win()
    local bufnr = vim.api.nvim_win_get_buf(winid)
    if vim.api.nvim_buf_is_valid(bufnr) then
      local ft = vim.api.nvim_buf_get_option(bufnr, 'filetype')
      if ft == 'neo-tree' then
        vim.api.nvim_win_set_width(winid, 30)
      end
    end
  end,
})
```

## 修正ファイル

| ファイル | 変更内容 |
|---------|---------|
| `init.lua` | Bufferlineの`close_command`と`offsets`設定を改善 |
| `lua/kickstart/plugins/neo-tree.lua` | Neo-treeのウィンドウ幅固定オートコマンドを追加 |

## 期待される動作

✓ Bufferlineのタブ✕ボタンで複数バッファ間を切り替え可能  
✓ 最後のバッファを閉じる場合は新しい空バッファが作成される  
✓ Neo-treeは常に左端に幅30で固定される  
✓ ファイル操作時にレイアウトが崩れない  

## 関連リンク
- [Bufferline.nvim](https://github.com/akinsho/bufferline.nvim)
- [Neo-tree.nvim](https://github.com/nvim-neo-tree/neo-tree.nvim)

---

## 同時実装: Terminal統合機能の追加

同じコミットでは、Neovim内TerminalからのNeoVim入れ子起動を防止し、既存セッションで開く機能も実装されました。

### README.md - 入れ子起動防止の説明追加

```bashrc
# === Neovim内端末から既存セッションで開く ===
# Neovim内ターミナルで `nvim` コマンドを禁止（入れ子起動防止）
function nvim() {
  if [[ -n "$NVIM" ]]; then
    # $NVIM が設定されている = Neovim内ターミナルから実行
    echo "Already in Neovim. Use :edit <file> or :cd <dir> directly in Vim."
    return 1
  else
    # 通常のシェルから実行
    command nvim "$@"
  fi
}
```

### lua/custom/nvim_here_wrapper.lua - Lua実装

Neovim内TerminalからのnvimコマンドをLuaで横取りして既存セッションで開く実装：
- `$NVIM`環境変数の有無で、Terminal内かどうかを判定
- ディレクトリなら`:cd`で移動
- ファイルなら`nvr`を使って既存セッションで編集

### lua/custom/terminal_edit.lua - Terminal内:Editコマンド

Terminalペイン内で`:edit`コマンドを使用した場合、別ウィンドウで開くようにリダイレクト：
```lua
vim.api.nvim_buf_create_user_command(0, 'Edit', function(opts)
  vim.cmd('wincmd p')  -- 別ウィンドウに移動
  vim.cmd('edit ' .. table.concat(opts.fargs, ' '))
end, { nargs = '+' })
```

### scripts/nvim-here.sh - シェル版スクリプト

バッシュで実装されたVersion：
```bash
if [[ -d "$path" ]]; then
  # ディレクトリなら :cd
  abs_path=$(cd "$path" && pwd)
  nvr --servername "$NVIM" --remote-expr "execute('cd ' . fnameescape('$abs_path'))"
else
  # ファイルなら :edit
  abs_path=$(cd "$(dirname "$path")" && pwd)/$(basename "$path")
  nvr --servername "$NVIM" --remote-expr "execute('edit ' . fnameescape('$abs_path'))"
fi
```

### lua/kickstart/plugins/lint.lua - 軽微な修正

末尾の不要なカンマを削除（構文修正）

## 修正ファイル一覧

| ファイル | 変更内容 |
|---------|---------|
| `README.md` | 入れ子起動防止の説明を追加 |
| `init.lua` | Bufferlineの`close_command`と`offsets`設定を改善 |
| `lua/custom/nvim_here_wrapper.lua` | **新規作成** - Lua版nvimラッパー |
| `lua/custom/terminal_edit.lua` | **新規作成** - Terminal内:Editリダイレクト |
| `lua/kickstart/plugins/lint.lua` | 末尾カンマの削除（構文修正） |
| `lua/kickstart/plugins/neo-tree.lua` | Neo-treeのウィンドウ幅固定オートコマンドを追加 |
| `scripts/nvim-here.sh` | **新規作成** - シェル版スクリプト |
