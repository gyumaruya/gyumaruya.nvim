# 設定変更記録 インデックス

## 概要

このフォルダは、Kickstart.nvim 設定の変更記録を管理します。
各ファイルは独立した記録として、LLMが効率的に参照できるように設計されています。

---

## 記録一覧

### 2026年1月

| 日付 | ファイル | タイプ | 内容 |
|------|--------|------|------|
| 2026-01-10 | [2026-01-10-docs-restructure.md](2026-01-10-docs-restructure.md) | 構成変更 | notes/ フォルダ構築・初期ドキュメント作成 |
| 2026-01-11 | [2026-01-11-neotree-sidebar.md](2026-01-11-neotree-sidebar.md) | 設定変更 | Neo-tree 左側常時表示設定 |
| 2026-01-11 | [2026-01-11-bufferline-and-fixes.md](2026-01-11-bufferline-and-fixes.md) | プラグイン追加・修正 | Bufferlineタブバー追加・マークダウンリント修正・配置調整 |
| 2026-01-11 | [2026-01-11-scroll-smoothing-and-flicker-fix.md](2026-01-11-scroll-smoothing-and-flicker-fix.md) | UI改善・設定 | スクロール1行刻み化・描画フリッカー防止・検索ハイライトをスクロールバーへ統合 |
| 2026-01-11 | [2026-01-11-terminal-tabs-guard.md](2026-01-11-terminal-tabs-guard.md) | バグ修正 | Terminalタブのアクティブクリック時の再オープン防止・分割増殖抑止 |
| 2026-01-11 | [2026-01-11-global-quit-button.md](2026-01-11-global-quit-button.md) | UI機能追加 | 右上に全体終了ボタン追加（winbarクリック操作） |
| 2026-01-11 | [2026-01-11-lazygit-integration.md](2026-01-11-lazygit-integration.md) | プラグイン追加 | Lazygit 統合・<leader>gg キーマップで起動 |
| 2026-01-11 | [2026-01-11-terminal-nvim-integration.md](2026-01-11-terminal-nvim-integration.md) | ユーティリティ追加 | Neovim内Terminal での nvim 呼び出し禁止・:Edit コマンド追加 |
| 2026-01-11 | [2026-01-11-neo-tree-buffer-fix.md](2026-01-11-neo-tree-buffer-fix.md) | バグ修正 | Bufferlineタブクローズ時のNeo-tree幅異常拡大を修正 |
| 2026-01-11 | [2026-01-11-copilot-chat-integration.md](2026-01-11-copilot-chat-integration.md) | プラグイン追加・ウィンドウ管理 | Copilot Chat 右ペイン導入・ウィンドウレイアウト保護・Neo-tree ダブルクリック改善 |
| 2026-01-11 | [2026-01-11-copilot-chat-focus-fix.md](2026-01-11-copilot-chat-focus-fix.md) | バグ修正・保護再設計 | Copilot Chat ペインのフォーカス保護を再設計（BufWinEnterで誤表示抑止） |
| 2026-01-11 | [2026-01-11-copilot-window-protection-redesign.md](2026-01-11-copilot-window-protection-redesign.md) | 包括的な再設計 | winfixbuf使用・ウィンドウ復元ロジック・CLI共存・Neo-tree Enter対応 |

---

## 記録ファイルの命名規則

```
YYYY-MM-DD-[変更内容を示す単語].md
```

**例**:
- `2026-01-10-docs-restructure.md` - ドキュメント構造の整理
- `2026-01-15-plugin-add-neo-tree.md` - neo-tree プラグイン追加
- `2026-01-20-keymap-update.md` - キーマップ更新

---

## 記録ファイルの構成

各ファイルは以下のセクションを持つことを推奨します：

```markdown
# YYYY-MM-DD [簡潔なタイトル]

**日時**: YYYY-MM-DD  
**変更タイプ**: [プラグイン追加 / 設定変更 / キーマップ更新 / etc.]

---

## 変更概要

[1〜2文での概要]

---

## 詳細

### [セクション1]
...

### [セクション2]
...

---

## 関連ファイル

- [参照先1](#)
- [参照先2](#)

---

## 今後への影響

- [影響1]
- [影響2]

---

**記録作成日**: YYYY-MM-DD
```

---

## クイックリンク

- 🔗 [notes/README.md](../README.md) - ノート全体のインデックス
- 🔗 [notes/config-reference.md](../config-reference.md) - 設定リファレンス
- 🔗 [notes/VERSIONS.md](../VERSIONS.md) - プラグインバージョン
- 🔗 [notes/records/](.) - 記録フォルダ（このページ）

---

**インデックス作成日**: 2026年1月10日
