#!/bin/bash
# Neovim 内端末から既存セッションで開く（nvr 活用版）

if [[ -z "$NVIM" ]]; then
  # Neovim 外：通常実行
  exec nvim "$@"
fi

# $NVIM が設定されている = Neovim 内ターミナル
path="${1:-.}"

if [[ -d "$path" ]]; then
  # ディレクトリなら :cd
  abs_path=$(cd "$path" && pwd)
  nvr --servername "$NVIM" --remote-expr "execute('cd ' . fnameescape('$abs_path'))"
else
  # ファイルなら :edit（Terminalペイン以外で開く）
  abs_path=$(cd "$(dirname "$path")" && pwd)/$(basename "$path")
  nvr --servername "$NVIM" --remote-expr "execute('edit ' . fnameescape('$abs_path'))"
fi



