#!/bin/bash
# 依存パッケージのインストール状況とバージョンを確認するスクリプト

echo "## 依存パッケージチェック"
echo ""
echo "| ツール | インストール状況 | バージョン |"
echo "| :--- | :---: | :--- |"

# Git
if command -v git &> /dev/null; then
    version=$(git --version | head -1)
    echo "| git | ✅ | $version |"
else
    echo "| git | ❌ | - |"
fi

# Make
if command -v make &> /dev/null; then
    version=$(make --version | head -1)
    echo "| make | ✅ | $version |"
else
    echo "| make | ❌ | - |"
fi

# Unzip
if command -v unzip &> /dev/null; then
    version=$(unzip -v | head -1 | awk '{print $2}')
    echo "| unzip | ✅ | UnZip $version |"
else
    echo "| unzip | ❌ | - |"
fi

# GCC/Clang
if command -v gcc &> /dev/null; then
    version=$(gcc --version | head -1)
    echo "| gcc | ✅ | $version |"
elif command -v clang &> /dev/null; then
    version=$(clang --version | head -1)
    echo "| clang | ✅ | $version |"
else
    echo "| C Compiler | ❌ | - |"
fi

# Ripgrep
if command -v rg &> /dev/null; then
    version=$(rg --version | head -1)
    echo "| ripgrep | ✅ | $version |"
else
    echo "| ripgrep | ❌ | - |"
fi

# fd-find
if command -v fd &> /dev/null; then
    version=$(fd --version)
    echo "| fd | ✅ | $version |"
elif command -v fdfind &> /dev/null; then
    version=$(fdfind --version)
    echo "| fd-find | ✅ | $version |"
else
    echo "| fd-find | ❌ | - |"
fi

# Clipboard tools
clip_tool=""
if command -v pbcopy &> /dev/null; then
    clip_tool="pbcopy/pbpaste (macOS built-in)"
elif command -v xclip &> /dev/null; then
    version=$(xclip -version 2>&1 | head -1)
    clip_tool="xclip $version"
elif command -v xsel &> /dev/null; then
    version=$(xsel --version 2>&1 | head -1)
    clip_tool="xsel $version"
elif command -v win32yank.exe &> /dev/null; then
    clip_tool="win32yank"
fi

if [ -n "$clip_tool" ]; then
    echo "| Clipboard tool | ✅ | $clip_tool |"
else
    echo "| Clipboard tool | ❌ | - |"
fi

# npm
if command -v npm &> /dev/null; then
    version=$(npm --version)
    echo "| npm | ✅ | v$version |"
else
    echo "| npm | ⚠️ | (TypeScript開発時に必要) |"
fi

# go
if command -v go &> /dev/null; then
    version=$(go version | awk '{print $3}')
    echo "| go | ✅ | $version |"
else
    echo "| go | ⚠️ | (Go開発時に必要) |"
fi

# tree-sitter CLI
if command -v tree-sitter &> /dev/null; then
    version=$(tree-sitter --version)
    echo "| tree-sitter CLI | ✅ | $version |"
else
    echo "| tree-sitter CLI | ❌ | - |"
fi

# Neovim
if command -v nvim &> /dev/null; then
    version=$(nvim --version | head -1)
    echo "| Neovim | ✅ | $version |"
else
    echo "| Neovim | ❌ | - |"
fi

echo ""
echo "**実行環境:** $(uname -s) $(uname -m)"
echo "**日付:** $(date '+%Y年%m月%d日')"
