# 2026-01-11 Neovim内Terminal からの nvim 呼び出し対応

**日時**: 2026-01-11  
**変更タイプ**: ユーティリティ追加 / 端末連携

---

## 変更概要

Neovim内のTerminalから `nvim` コマンドを呼び出した場合の挙動を改善しました。入れ子Neovim起動を禁止し、代わりに Terminal内で `:Edit <file>` コマンドで別ウィンドウ（ファイルペイン）でファイルを開けるようにしました。

---

## 詳細

### 背景
- VS Code の `code` コマンドのような挙動を実現したい
- Neovim内のTerminalで `nvim <path>` を実行すると新しいNeovimプロセスが起動してしまう問題があった
- Terminal の `winfixbuf` 設定によりレイアウトが崩れてしまう問題もあった

### 試行錯誤のプロセス
1. **スクリプト版 (nvim-here.sh)**
   - シンプルな bash スクリプトで `nvr --remote-expr` でVim側で `:edit` を実行させる試み
   - `fnameescape()` とのクォート処理が複雑になり、シェル実行時エラーが多発
   - 最終的に動作不安定なため廃止

2. **--remote-tab 版**
   - 新タブでファイルを開く実装
   - Terminal ペインが隠れてしまい要件を満たさない

3. **--remote-expr 版**
   - Vim側で複雑な処理（`wincmd p`など）を実行させる試み
   - パイプ処理が expression では機能せず失敗

4. **最終版：入れ子起動禁止 + Terminal内カスタムコマンド**
   - Neovim内では `nvim` コマンド自体を禁止
   - Terminal内で `:Edit <file>` コマンドを使用してファイルペインで開く

### 最終実装

#### 1. .zshrc への関数追加
```bash
function nvim() {
  if [[ -n "$NVIM" ]]; then
    # Neovim内ターミナルから実行
    echo "Already in Neovim. Use :edit <file> or :cd <dir> directly in Vim."
    return 1
  else
    # 通常のシェルから実行
    command nvim "$@"
  fi
}
```

#### 2. Terminal内での `:Edit` コマンド実装
ファイル: [lua/custom/terminal_edit.lua](../../lua/custom/terminal_edit.lua)

- `TermOpen` 時に Terminal バッファ内で `:Edit` カスタムコマンドを定義
- `:Edit <file>` で `wincmd p`（前のウィンドウへ移動）してから `:edit` を実行
- これにより Terminal ペインの `winfixbuf` を回避できる

#### 3. init.lua への読み込み追加
```lua
require 'custom.terminal_edit'
```

---

## 使い方

### 通常のシェルから
```bash
# 普通に nvim を起動
nvim /path/to/file
```

### Neovim内のTerminalから
```bash
# nvim コマンドは禁止される
$ nvim file.txt
# → Already in Neovim. Use :edit <file> or :cd <dir> directly in Vim.

# 代わりに以下のコマンドを使用
:Edit /path/to/file      # ファイルペインで開く
:cd /path/to/dir         # ディレクトリ移動
:edit /path/to/file      # Terminal内で直接編集（要：ウィンドウ移動）
```

---

## 関連ファイル

- [lua/custom/terminal_edit.lua](../../lua/custom/terminal_edit.lua) - Terminal内 `:Edit` コマンド実装
- [scripts/nvim-here.sh](../../scripts/nvim-here.sh) - 未使用（参考用）
- [.zshrc]($HOME/.zshrc) - Neovim内での `nvim` 関数（禁止処理）

---

## 今後への影響

- Neovim内での誤った入れ子起動が完全に防止される
- `:Edit` コマンドで安全に別ウィンドウでファイルを開ける
- Terminal ペインのレイアウト崩れが解決される

### 拡張可能性
- `.bashrc` へも同様の関数を追加可能
- `:Cd` コマンド（ディレクトリ移動）も実装可能
- 引数検証やエラーハンドリングを強化可能

---

**記録作成日**: 2026-01-11
