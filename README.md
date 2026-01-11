# kickstart.nvim

NeovimをVSCodeのようなIDEとして使用します。  

このプロジェクトは [kickstart.nvim](https://github.com/nvim-lua/kickstart.nvim) をフォークしたものです。
利用開始時点の状況でバージョンアップや日本語ローカライズと一部メンテナンスを加えています。

## ライセンス

このプロジェクトはMITライセンスの下で公開されています。詳細は [LICENSE.md](LICENSE.md) を参照してください。

**ベースプロジェクト:** [kickstart.nvim](https://github.com/nvim-lua/kickstart.nvim) (MIT License)

## 必要要件

- Neovim 0.11.0 以降

### 推奨（UI改善）

- Nerd Font（ターミナルタブのwinbarアイコン表示に対応）

## 動作確認済み環境

以下は開発者の環境で動作確認済みです。依存パッケージのチェックには `./scripts/check-dependencies.sh` を実行してください。

| ツール | インストール状況 | バージョン |
| :--- | :---: | :--- |
| git | ✅ | git version 2.51.1 |
| make | ✅ | GNU Make 3.81 |
| unzip | ✅ | UnZip 6.00 |
| gcc | ✅ | Apple clang version 17.0.0 (clang-1700.3.19.1) |
| ripgrep | ✅ | ripgrep 15.1.0 |
| fd | ✅ | fd 10.3.0 |
| Clipboard tool | ✅ | pbcopy/pbpaste (macOS built-in) |
| npm | ✅ | v11.6.0 |
| go | ⚠️ | (Go開発時に必要) |
| tree-sitter CLI | ✅ | tree-sitter 0.26.3 |
| Neovim | ✅ | NVIM v0.11.5 |
| markdownlint-cli | ✅ | v0.47.0 |

**実行環境:** macOS (Darwin arm64)  
**確認日:** 2026年01月10日

### 依存パッケージチェックスクリプト

```bash
./scripts/check-dependencies.sh
```

このスクリプトを実行すると、あなたの環境にインストールされている依存パッケージとそのバージョンを確認できます。

## 📚 設定ドキュメント

設定の詳細やカスタマイズ方法については、[notes/](notes/) フォルダの参考資料を参照してください：

- **[notes/README.md](notes/README.md)** - ノート全体のインデックス
- **[notes/config-reference.md](notes/config-reference.md)** - 設定構造・プラグイン・キーマップの詳細ガイド
- **[notes/VERSIONS.md](notes/VERSIONS.md)** - プラグインバージョン履歴とスナップショット
- **[notes/records/INDEX.md](notes/records/INDEX.md)** - 設定変更記録一覧

---

## 最近の変更（ハイライト）

- スクロール滑らか化・フリッカー防止（2026-01-11）
  - マウスホイールを1行刻みに再マップ（normal/visual/insert）
  - `lazyredraw`/`synmaxcol`/`updatetime` の調整
  - 検索ハイライトをスクロールバーに表示（`nvim-scrollbar` × `nvim-hlslens`）

- Terminalタブの安定化（2026-01-11）
  - アクティブタブクリック時に再オープンしないガードを追加（分割増殖防止）
  - 終了時に次の生存セッションへ自動切替
  - 1つのウィンドウで複数セッションを扱うVSCode風UI（winbarからクリック切替）


## はじめに

このNeovim設定の特徴:

* シンプル
* 単一ファイル構成
* 完全にドキュメント化されている

Neovimディストリビューションでは**ありません**。あなた自身の設定のスタート地点です。

## インストール

### Neovimのインストール

Kickstart.nvimは最新の['stable'](https://github.com/neovim/neovim/releases/tag/stable)版と
['nightly'](https://github.com/neovim/neovim/releases/tag/nightly)版**のみ**をサポートしています。
問題が発生した場合は、最新バージョンを使用していることを確認してください。

### 外部依存パッケージのインストール

必要なパッケージ:
- 基本ツール: `git`, `make`, `unzip`, Cコンパイラ (`gcc`)
- [ripgrep](https://github.com/BurntSushi/ripgrep#installation),
  [fd-find](https://github.com/sharkdp/fd#installation)
- クリップボードツール (xclip/xsel/win32yank など、プラットフォームに依存)
- [Nerd Font](https://www.nerdfonts.com/): オプション、各種アイコンを表示するために使用
  - インストール済みの場合は `init.lua` で `vim.g.have_nerd_font` を true に設定
- 絵文字フォント (Ubuntuのみ、絵文字が必要な場合) `sudo apt install fonts-noto-color-emoji`
- 言語別セットアップ:
  - TypeScriptを書く場合: `npm` が必要
  - Golangを書く場合: `go` が必要
  - など

> [!NOTE]
> WindowsとLinux固有の注意事項とクイックインストールスニペットは
> [インストールレシピ](#インストールレシピ) を参照してください

### Kickstartのインストール

> [!NOTE]
> 既存の設定がある場合は[バックアップ](#FAQ)してください

Neovimの設定ファイルは、OSによって以下のパスに配置されます:

| OS | パス |
| :- | :--- |
| Linux, MacOS | `$XDG_CONFIG_HOME/nvim`, `~/.config/nvim` |
| Windows (cmd)| `%localappdata%\nvim\` |
| Windows (powershell)| `$env:LOCALAPPDATA\nvim\` |

#### 推奨手順

このリポジトリを[フォーク](https://docs.github.com/ja/get-started/quickstart/fork-a-repo)して、
自分のコピーを作成してください。その後、OSに応じて以下のコマンドでフォークをクローンします。

> [!NOTE]
> フォークのURLは次のようになります:
> `https://github.com/<あなたのGitHubユーザー名>/kickstart.nvim.git`

フォークの `.gitignore` ファイルから `lazy-lock.json` を削除することをお勧めします。
このファイルはkickstartリポジトリではメンテナンスを容易にするために無視されていますが、
[バージョン管理で追跡することが推奨されています](https://lazy.folke.io/usage/lockfile)。

#### kickstart.nvimをクローン

> [!NOTE]
> 上記の推奨手順に従う場合（リポジトリをフォークした場合）、
> 以下のコマンドの `nvim-lua` を `<あなたのGitHubユーザー名>` に置き換えてください

<details><summary> LinuxとMac </summary>

```sh
git clone https://github.com/nvim-lua/kickstart.nvim.git "${XDG_CONFIG_HOME:-$HOME/.config}"/nvim
```

</details>

<details><summary> Windows </summary>

If you're using `cmd.exe`:

```
git clone https://github.com/nvim-lua/kickstart.nvim.git "%localappdata%\nvim"
```

If you're using `powershell.exe`

```
git clone https://github.com/nvim-lua/kickstart.nvim.git "${env:LOCALAPPDATA}\nvim"
```

</details>

### インストール後

Neovimを起動します:

```sh
nvim
```

以上です！Lazyがすべてのプラグインをインストールします。`:Lazy` コマンドで
現在のプラグインステータスを確認できます。`q` キーでウィンドウを閉じます。

#### ドキュメントを読む

設定フォルダ内の `init.lua` ファイルを読んで、Neovimの拡張と探索に関する
詳細情報を確認してください。人気のあるプラグインを追加する例も含まれています。

> [!NOTE]
> 特定のプラグインの詳細については、そのリポジトリのドキュメントを確認してください。


### はじめ方

[Neovimを始めるために必要な唯一のビデオ（英語）](https://youtu.be/m8C0Cq9Uv9o)

### よくある質問

* 既存のNeovim設定がある場合、どうすればいいですか？
  * バックアップしてから、関連するすべてのファイルを削除する必要があります。
  * これには既存の init.lua と `~/.local` 内のNeovimファイルが含まれます。
    `rm -rf ~/.local/share/nvim/` で削除できます。
* 既存の設定をkickstartと並行して保持できますか？
  * はい！[NVIM_APPNAME](https://neovim.io/doc/user/starting.html#%24NVIM_APPNAME)`=nvim-NAME`
    を使用して複数の設定を管理できます。例えば、kickstart設定を
    `~/.config/nvim-kickstart` にインストールしてエイリアスを作成できます：
    ```
    alias nvim-kickstart='NVIM_APPNAME="nvim-kickstart" nvim'
    ```
    `nvim-kickstart` エイリアスでNeovimを実行すると、代替設定ディレクトリと
    対応するローカルディレクトリ `~/.local/share/nvim-kickstart` が使用されます。
    このアプローチは試してみたい任意のNeovimディストリビューションに適用できます。
* この設定を「アンインストール」したい場合はどうしますか？
  * [lazy.nvim アンインストール](https://lazy.folke.io/usage#-uninstalling)情報を参照してください
* kickstart の `init.lua` が単一ファイルなのはなぜですか？複数ファイルに分割した方が良くないでしょうか？
  * kickstart の主な目的は、教育ツール兼リファレンス設定として機能することです。
    誰もが簡単に `git clone` してから自分の設定の基礎として使用できます。
    Neovim と Lua の学習が進むにつれて、`init.lua` を小さなパーツに分割することを
    検討してもよいでしょう。同じ機能を維持しながらこれを行う kickstart のフォークが
    ここで利用可能です：
    * [kickstart-modular.nvim](https://github.com/dam9000/kickstart-modular.nvim)
  * このトピックに関する議論はここで見つけることができます：
    * [Restructure the configuration](https://github.com/nvim-lua/kickstart.nvim/issues/218)
    * [Reorganize init.lua into a multi-file setup](https://github.com/nvim-lua/kickstart.nvim/pull/473)

### インストールレシピ

以下、OS固有のNeovimと依存パッケージのインストール手順です。

すべての依存パッケージをインストールした後、[Kickstartのインストール](#kickstartのインストール)手順に進んでください。

#### macOSインストール

<details><summary>macOS Homebrew</summary>

Homebrewをインストール済みの場合:

```bash
# 基本ツールと依存パッケージをインストール
brew install neovim git ripgrep fd unzip

# Nerd Font（オプション）
brew tap homebrew/cask-fonts
brew install --cask font-hack-nerd-font

# tree-sitter CLI（nvim-treesitter用）
brew install tree-sitter
```

Homebrewをインストール:

```bash
/bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
```
</details>

#### Windowsインストール

<details><summary>WindowsでMicrosoft C++ Build ToolsとCMakeを使用</summary>
インストールにはビルドツールのインストールと `telescope-fzf-native` の実行コマンドの更新が必要になる場合があります。

[詳細](https://github.com/nvim-telescope/telescope-fzf-native.nvim#installation)は `telescope-fzf-native` のドキュメントを参照してください。

必要なもの:

- WindowsにCMakeとMicrosoft C++ Build Toolsをインストール

```lua
{'nvim-telescope/telescope-fzf-native.nvim', build = 'cmake -S. -Bbuild -DCMAKE_BUILD_TYPE=Release && cmake --build build --config Release && cmake --install build --prefix build' }
```
</details>
<details><summary>Windowsでchocolateyを使用してgcc/makeをインストール</summary>
別の方法として、gccとmakeをインストールできます（設定変更不要）。
最も簡単な方法はchocoを使用することです:

1. [chocolatey](https://chocolatey.org/install)をインストール
   ページの指示に従うか、wingetを使用してください。
   cmdを**管理者権限**で実行:
```
winget install --accept-source-agreements chocolatey.chocolatey
```

2. chocoを使用してすべての必要パッケージをインストール。前のcmdを終了し、
   新しいcmdを**管理者権限**で開いて実行:
```
choco install -y neovim git ripgrep wget fd unzip gzip mingw make
```
</details>
<details><summary>WSL (Windows Subsystem for Linux)</summary>

```
wsl --install
wsl
sudo add-apt-repository ppa:neovim-ppa/unstable -y
sudo apt update
sudo apt install make gcc ripgrep unzip git xclip neovim
```
</details>

#### Linuxインストール
<details><summary>Ubuntu Install Steps</summary>

```
sudo add-apt-repository ppa:neovim-ppa/unstable -y
sudo apt update
sudo apt install make gcc ripgrep unzip git xclip neovim
```
</details>

<details><summary>Debianインストール手順</summary>

```
sudo apt update
sudo apt install make gcc ripgrep unzip git xclip curl

# Neovimをインストール
curl -LO https://github.com/neovim/neovim/releases/latest/download/nvim-linux-x86_64.tar.gz
sudo rm -rf /opt/nvim-linux-x86_64
sudo mkdir -p /opt/nvim-linux-x86_64
sudo chmod a+rX /opt/nvim-linux-x86_64
sudo tar -C /opt -xzf nvim-linux-x86_64.tar.gz

# /usr/local/bin で利用可能にする（ディストリビューションは /usr/bin にインストール）
sudo ln -sf /opt/nvim-linux-x86_64/bin/nvim /usr/local/bin/
```


## nvimの入れ子起動防止

~/.zshrcや~/.bashrcに以下の関数を追加することで、Neovim内のTerminalから
`nvim` コマンドを禁止し、入れ子起動を防止できます。

nvim-remoteはうまく動作しません.  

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