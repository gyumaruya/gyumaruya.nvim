# 2026-01-11 Bufferline タブバー追加・マークダウンリント修正・Neo-tree配置調整

**日時**: 2026年1月11日  
**変更タイプ**: プラグイン追加 / システム設定 / 設定微調整

---

## 変更概要

複数ファイルをタブのように管理できるbufferline.nvimプラグインを追加。同時にマークダウンリントの依存関係を解決し、Neo-treeのパネルと調和するよう配置を最適化しました。

---

## 詳細

### 1. Bufferline.nvim プラグインの追加

#### 変更ファイル
- `init.lua`

#### 概要
複数ファイルを開く際、Neovim上部に**タブバー**を表示。クリック、キーボードショートカット両方で操作可能。

#### 主な機能

1. **ビジュアル表示**
   - 開いているバッファをタブのように表示
   - アイコン、ファイルタイプ色分け（Nerd Font対応）
   - LSPの診断情報をバッジで表示

2. **操作方法**
   - **マウスクリック**: タブをクリックして切り替え
   - **キーボード操作**:
     - `<leader>bp` - バッファを左に移動
     - `<leader>bn` - バッファを右に移動
     - `<leader>bc` - バッファを閉じる
     - `<leader>1`～`<leader>9` - 指定番号のバッファに移動

3. **スタイル設定**
   ```lua
   separator_style = 'slant'      -- タブ間の仕切りをスラッシュ形状
   max_name_length = 18            -- ファイル名表示の最大文字数
   always_show_bufferline = true   -- ウィンドウ1つでも常に表示
   diagnostics = 'nvim_lsp'        -- LSP診断情報を表示
   ```

#### 依存関係
- `nvim-tree/nvim-web-devicons` - アイコン表示用（既存）

### 2. Markdownlint のインストール

#### 問題
Neo-treeでファイルを開く際に以下のエラーが発生：
```
Error running markdownlint: ENOENT: no such file or directory
```

#### 原因
`lint.lua`で`markdownlint`を使用するよう設定されているが、システムにインストールされていない

#### 解決方法
```bash
brew install markdownlint-cli
```

Homebrew経由でmarkdownlint-cliをシステムにインストール。
- バージョン: 0.47.0
- インストール場所: `/opt/homebrew/bin/markdownlint`

#### インストール時の依存関係
- Node.js (v25.2.1)
- その他のNode.js依存パッケージ

### 3. Neo-tree と Bufferline の配置調整

#### 問題
左側のNeo-treeパネルとタブバーが視覚的に同じ位置に配置されており、デザイン的に不自然

#### 解決方法
Bufferlineの`offsets`設定を追加：

```lua
offsets = {
  {
    filetype = 'neo-tree',
    text = 'Neo-tree',
    highlight = 'Directory',
    text_align = 'left',
  },
},
```

#### 効果
- Neo-treeウィンドウが開いている際、タブバーがその右側に配置される
- 視覚的に整列され、操作領域が明確になる
- Neo-treeを閉じるとタブバーが画面左端に戻る

---

## 変更ファイル

| ファイル | 変更内容 |
|---------|---------|
| `init.lua` | Bufferline.nvimプラグイン追加・offsets設定追加 |
| システム | `markdownlint-cli`をbrew経由でインストール |

---

## 動作確認済み事項

1. ✅ Neovim起動時にタブバーが表示される
2. ✅ 複数ファイルを開くとそれぞれがタブで表示される
3. ✅ タブのクリックで切り替えられる
4. ✅ キーボードショートカットでバッファ操作が可能
5. ✅ Neo-treeとタブバーの配置が調和している
6. ✅ Neo-treeでファイルを開くときmarkdownlintエラーが出ない

---

## ユーザーの操作方法

### タブバーの基本操作

```
[Neo-tree] [file1.lua] [file2.md] [file3.txt]
           ↑ クリックで切り替え

または

<leader>1 → file1.lua に移動
<leader>2 → file2.md に移動
```

### 複数ファイルの開き方

1. **Telescope** (推奨): `<leader>sf` でファイル検索
2. **Neo-tree**: パネルからファイルをクリック
3. **コマンド**: `:e filename` でファイル編集

---

## 今後への影響

- **開発効率の向上**: 複数ファイル間の切り替えがスムーズに
- **画面利用**: タブバーが1行使用される（常時表示）
- **視認性**: アイコンと色分けで現在のファイルタイプが一目瞭然
- **LSP統合**: エラー・警告がタブに表示されるため問題の所在が把握しやすい

---

## 参考リンク

- [Bufferline.nvim](https://github.com/akinsho/bufferline.nvim)
- [markdownlint-cli](https://github.com/igorshubovych/markdownlint-cli)
- [Kickstart.nvim](https://github.com/nvim-lua/kickstart.nvim)

---

**記録作成日**: 2026年1月11日
