# 2026-01-11 Copilot Chat ペイン フォーカス保護の再設計

## 背景
- Copilot Chat ペイン（右側）にファイルが誤って表示される事象があり、過去に `BufEnter` 自動コマンドで強制的に通常ウィンドウへ移動する保護を入れていました。
- しかしこの保護はペイン自体へのフォーカスも妨げてしまい、チャットペインにフォーカスできない副作用が発生。
- さらに `BufNew` を用いた保護に切り替えた際、内部バッファ生成（Neo-tree / nui.nvim）が巻き込まれ、エラーが発生。

## 変更点
- `init.lua` の Copilot Chat 保護ロジックを再設計。
  - `FileType=copilot-chat` 発生時に、該当ウィンドウへ `copilot_chat_window=true` をウィンドウ変数として付与し、`winfixwidth` を維持。
  - `BufWinEnter` で「そのウィンドウに通常バッファが表示された場合のみ」中央の通常ウィンドウへフォーカスを移動。
- API 呼び出しの修正：`vim.api.get_current_win()` は存在しないため、当該ロジックから排除（`BufWinEnter` 移行により不要化）。

## 理由
- `BufEnter` は「フォーカスできない」副作用が大きいため不採用。
- `BufNew` はプラグイン内部の一時バッファ生成に干渉するため不採用。
- `BufWinEnter` は「ウィンドウにバッファが実際に表示されたタイミング」を捉えられるため、最小限の介入で目的（誤表示の抑止）を達成できる。
- ウィンドウ変数でチャットペインを識別し、チャット以外のファイルタイプが表示された時だけ保護を発動することで、チャットペインへのフォーカス自体は許可。

## 実装要約
- Copilot Chat の `FileType` で
  - `winfixwidth=true` を設定
  - `vim.api.nvim_win_set_var(win, 'copilot_chat_window', true)` でタグ付け
- `BufWinEnter` で
  - 現ウィンドウがチャットペイン（`copilot_chat_window=true`）かつ表示バッファの `filetype` が `copilot-chat` 以外なら、
  - Neo-tree/Copilot Chat 以外の通常ウィンドウを探索して `vim.api.nvim_set_current_win(w)` でフォーカス移動

## エラー修正
- `vim.api.get_current_win()` 呼び出しによる `nil` 参照エラーを除去（API名誤り）。
- `BufNew` 配下でのバッファ生成干渉を廃止。

## 結果
- Copilot Chat ペインへのフォーカスが可能。
- ファイルを開いた際、誤ってチャットペインに表示されても即座に中央ペインへ誘導される。
- Neo-tree の操作時に発生していた `nui.nvim` 経由のエラーは解消。

## 確認方法
1. Neovim 再起動。
2. 右ペイン（Copilot Chat）にフォーカスできることを確認（`<C-w>` 操作など）。
3. Neo-tree からファイルを開くと、中央ペインで開くことを確認。
4. もし一瞬でもチャットペインにファイルが乗る場合は、遅延制御（`vim.schedule()` の追加等）の検討余地あり。

## 付記
- 既存のキー操作（`<leader>co`, `<leader>cs`, `<leader>cB`, `<leader>cv`）は従来通り動作。
- 必要であれば `notes/INDEX.md` へのリンク追記を行います。
