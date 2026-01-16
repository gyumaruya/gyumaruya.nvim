# ウィンドウ/バッファ管理 あるべき姿・単体テストケース

## 1. あるべき姿（設計原則）
- 特殊ペイン（Copilot/Neo-tree/Terminal）は独立し、他バッファで乗っ取られない
- 分割は最大1回のみ許可、無限分割ループを防止
- No Nameウィンドウは編集用として再利用可能
- 編集用ウィンドウがなければ1回だけ分割、以降はnil返却
- autocmdやrestore_allの多重発火・再帰を防止
- クラッシュやE1513エラーを防止

## 2. テストケース一覧

### カテゴリA: ペイン識別
- A1: identify_pane_type(neotree_buf) → 'neotree'
- A2: identify_pane_type(copilot_buf) → 'copilot_chat'
- A3: identify_pane_type(terminal_buf) → 'terminal'
- A4: identify_pane_type(normal_file_buf) → 'file'
- A5: identify_pane_type(copilot_cli_buf) → nil
- A6: is_special_filetype('lazy') → true
- A7: is_special_buftype('prompt') → true

### カテゴリB: ファイルウィンドウ検出
- B1: 通常ウィンドウが1つ存在 → それを返す
- B2: winfixbuf=false/true混在 → falseを優先
- B3: 特殊ペインのみ存在 → nil返却
- B4: No Nameウィンドウのみ → それを返す
- B5: include_winfixbuf=true指定 → lockedでも返す

### カテゴリC: 分割ループ防止
- C1: get_or_create_file_win()を2回連続呼び出し → 2回目は既存を返す（分割0回）
- C2: _creating=true中に再帰呼び出し → 即座にnil返却
- C3: _split_done=true後に呼び出し → 分割せず既存を探す
- C4: 全編集ウィンドウ閉じ→再呼び出し → _split_doneリセット、分割1回許可
- C5: Neo-tree→Terminal→Neo-tree再選択 → 分割は最初の1回のみ

### カテゴリD: 乗っ取り検出・修復
- D1: Copilot Chatウィンドウにファイルが表示 → is_hijacked()=true
- D2: restore_copilot_chat()実行 → 元バッファ復元、ファイルは編集ウィンドウへ
- D3: Terminalウィンドウにファイルが表示 → 修復実行
- D4: Neo-treeウィンドウにファイルが表示 → 修復実行
- D5: _restoring=true中のrestore_all() → 何もしない（再帰防止）

### カテゴリE: Neo-tree操作
- E1: ファイル選択(<CR>)→編集ウィンドウあり → そこで開く
- E2: ファイル選択→編集ウィンドウなし → 1回だけvsplit→そこで開く
- E3: ダブルクリック(<2-LeftMouse>) → E1/E2と同じ動作
- E4: ディレクトリ選択 → toggle_node()のみ
- E5: Terminal選択中にファイル選択 → Terminalを避けて編集ウィンドウで開く

### カテゴリF: safe_open_buffer()
- F1: 通常ウィンドウで:edit → その場で開く
- F2: winfixbufウィンドウで:edit → 編集ウィンドウに移動して開く
- F3: バッファ番号指定 → nvim_set_current_buf()で開く
- F4: 無効なパス指定 → エラー通知、false返却

### カテゴリG: クラッシュ・エラー防止
- G1: 無効なウィンドウIDにapply_constraint() → エラーなしで終了
- G2: 無効なバッファでidentify_pane_type() → nil返却
- G3: restore_all()中にエラー発生 → pcallでキャッチ、_restoringリセット
- G4: Neovim 0.9未満でwinfixbuf未対応 → pcallで安全にスキップ

### カテゴリH: 制約適用
- H1: apply_constraint(win, 'neotree') → 幅30、全fix=true
- H2: apply_constraint(win, 'file') → 全fix=false
- H3: lock_buffer(win)→is_winfixbuf(win) → true
- H4: unlock_buffer(win)→is_winfixbuf(win) → false

---

## 3. シナリオテスト
- S1: 起動→Neo-tree開く→ファイル選択 → Neo-tree幅30維持、ファイルは中央で開く
- S2: Copilot Chat開く→Neo-treeでファイル選択 → Copilot無影響、ファイルは中央
- S3: 全編集ウィンドウ閉じ→Neo-treeでファイル選択 → 1回だけvsplit
- S4: bufferlineタブ×で閉じる → Neo-tree幅維持、別バッファに切替
- S5: :buffer XをTerminalウィンドウで実行 → E1513またはリダイレクト
