# 2026-01-11 グローバル終了ボタン追加

**日時**: 2026年1月11日  
**変更タイプ**: UI機能追加

---

## 変更概要

全体ペイン右上に`:qa`相当の動作をする閉じるボタンを追加。マウスクリックでNeovim全体を終了できる機能を実装しました。

---

## 詳細

### 1. Winbar閉じるボタンの実装

#### 変更ファイル
- `init.lua`

#### 概要
各バッファのwinbar右上に閉じるボタンを配置。クリックすると`:qa`（全バッファを閉じてNeovim終了）を実行します。

#### 主な機能

1. **ビジュアル表示**
   - アイコン: `󰅙` (Nerd Font有効時) / `✕` (フォールバック)
   - 配置: winbarの右端
   - スタイル: ErrorMsgハイライト（赤色で目立つ）
   - サイズ: 前後にスペースを追加して視認性向上

2. **動作**
   - マウス左クリック: `:qa` 実行（全終了）
   - 未保存の変更がある場合: `confirm`オプションにより保存確認ダイアログが表示

3. **除外バッファ**
   以下の特殊バッファではボタンを非表示:
   - neo-tree
   - TelescopePrompt
   - lazy
   - mason
   - help

#### 実装コード

```lua
-- [[ グローバルなクローズボタン（右上） ]]
-- winbarに全体を閉じるボタンを設定
vim.api.nvim_create_autocmd({ 'BufEnter', 'BufWinEnter' }, {
  pattern = '*',
  callback = function()
    -- neo-tree、telescope、特殊バッファは除外
    local ft = vim.bo.filetype
    if ft == 'neo-tree' or ft == 'TelescopePrompt' or ft == 'lazy' or ft == 'mason' or ft == 'help' then
      return
    end
    
    local close_icon = vim.g.have_nerd_font and '󰅙' or '✕'
    -- パディングを追加してボタンを大きく、少し左側に配置
    vim.wo.winbar = '%=%#ErrorMsg#%' .. vim.fn.line('w$') .. '@QuitAllClick@  ' .. close_icon .. ' %X%* '
  end,
})

-- クリックハンドラーを定義
vim.cmd [[
  function! QuitAllClick(minwid, clicks, button, mods)
    if a:button ==# 'l'
      qa
    endif
  endfunction
]]
```

#### Winbar構文説明
- `%=`: 以降を右寄せ
- `%#ErrorMsg#`: ErrorMsgハイライトグループを適用
- `%<line>@<handler>@`: クリック可能領域の開始
- `%X`: クリック可能領域の終了
- `%*`: ハイライトリセット

---

## 影響範囲

### 変更ファイル
| ファイル | 変更内容 |
|---------|---------|
| `init.lua` | autocmd追加（winbar設定）、VimScript関数追加（クリックハンドラー） |

### 関連設定
- `vim.o.confirm = true` - 未保存変更時の確認ダイアログを有効化（既存設定）

---

## 使用方法

### 基本操作
1. 通常のバッファで右上に赤い閉じるボタンが表示される
2. ボタンをクリックするとNeovim全体が終了
3. 未保存の変更がある場合は保存確認が表示される

### 位置調整の経緯
- 初期実装: 最右端（小さい）
- 調整1: スペース追加で大きく、左寄りに
- 調整2: 右端のマージン削減（バランス調整）

---

## 技術的背景

### Winbarとは
- Neovim 0.8+で導入されたウィンドウ固有のステータスライン
- 各ウィンドウの上部に表示
- bufferlineの下に配置される

### クリック可能領域の実装
- `@handler@...%X`構文でクリック領域を定義
- VimScript関数でイベントハンドリング
- `minwid`, `clicks`, `button`, `mods`引数でクリック情報を取得

---

## 参考リンク

- [Neovim Winbar Documentation](https://neovim.io/doc/user/options.html#'winbar')
- [Vim Statusline Documentation](https://neovim.io/doc/user/options.html#'statusline')

---

## 備考

- マウス操作を主とするユーザー向けの利便性機能
- キーボード操作派は従来の`:qa`コマンドも引き続き利用可能
- 特殊バッファでは非表示にすることで、誤操作を防止
