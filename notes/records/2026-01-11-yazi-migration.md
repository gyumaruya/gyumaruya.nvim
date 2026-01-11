````markdown
# 2026-01-11 Neo-tree → Yazi 移行（左側常時表示）

**日時**: 2026年1月11日  
**変更タイプ**: プラグイン移行 / キーマップ更新 / 表示調整

---

## 変更概要

Neo-tree を無効化し、Yazi を Neovim から扱うための `yazi.nvim` を導入。左側に常時表示したい要望に合わせて、Yaziのフローティングウィンドウを左端に固定する表示調整を追加し、キーマップを移行しました。

---

## 詳細

### 変更ファイル

- `lua/kickstart/plugins/yazi.lua`
- `lua/kickstart/plugins/neo-tree.lua`（プラグイン無効化）

### 主な変更内容

1. **プラグイン移行**
   - Neo-tree を無効化（`enabled = false`）
   - `mikavilpas/yazi.nvim` を導入

2. **左側固定表示**
   - `before_opening_window` フックでフローティングウィンドウを左端に固定
   - 幅を30、画面全高相当で表示
   - 枠線を `rounded` に設定

3. **自動起動**
   - `VimEnter` で引数なし・ディレクトリ起動時に `Yazi cwd` を自動実行

4. **キーマップ移行**
   - `\\` → `:Yazi toggle`（以前のNeo-treeトグルに相当）
   - `<leader>-` → 現在ファイル位置でYaziを開く
   - `<leader>cw` → 作業ディレクトリでYaziを開く

### 設定抜粋

- [lua/kickstart/plugins/yazi.lua](../../lua/kickstart/plugins/yazi.lua)
  - `hooks.before_opening_window` で左端固定（`relative='editor'`, `anchor='NW'`, `col=0`, `row=0`, `width=30`）
  - `floating_window_scaling_factor = 1.0`
  - `yazi_floating_window_border = 'rounded'`

---

## 注意点 / 制約

- Yaziはフローティングウィンドウで動作するため、従来のサイドバー型ツリー（Neo-tree）とは挙動が異なります。
- ファイル選択時の振る舞いによってはウィンドウが閉じる場合があります。必要に応じて `\\` で再表示できます。

---

## 動作確認

1. Neovimを再起動 → 左端にYaziが表示される（ディレクトリ起動/引数なし時）
2. `\\` でYaziの再表示・トグルが可能
3. `<leader>-` / `<leader>cw` で想定どおりに開く

---

## 関連ファイル / 参照

- [lua/kickstart/plugins/yazi.lua](../../lua/kickstart/plugins/yazi.lua)
- [lua/kickstart/plugins/neo-tree.lua](../../lua/kickstart/plugins/neo-tree.lua)
- [yazi.nvim GitHub](https://github.com/mikavilpas/yazi.nvim)

---

## 今後への影響

- 左側固定表示により、プロジェクトナビゲーションの一貫性を維持
- ツリー型の常時表示と完全一致するUIではないため、必要ならツリー型プラグインの併用を検討（例: Neo-treeの再有効化や`oil.nvim`等）

---

**記録作成日**: 2026年1月11日

````