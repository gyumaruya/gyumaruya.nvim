# Neovim IDE空間 ペイン管理設計ドキュメント

## 概要

VSCode風のIDE空間を実現するため、各ペインが互いに干渉せず独立して安定動作するように設計。  
本ドキュメントはペイン管理ロジックのリファクタリング・整理の基盤資料として作成。

---

## 1. ペインの種類

| ペイン名 | filetype | buftype | 識別方法 | 用途 |
|----------|----------|---------|----------|------|
| **NeoTree** | `neo-tree` | `nofile` | `filetype == 'neo-tree'` | ファイルツリー表示 |
| **Copilot Chat** | `copilot-chat` | `nofile` | `filetype == 'copilot-chat'` | AI会話インターフェース |
| **Terminal (ToggleTerm)** | `toggleterm` | `terminal` | `filetype == 'toggleterm'` または `buftype == 'terminal'` | ターミナルエミュレータ |
| **Copilot CLI** | - | `terminal` | `vim.b.copilot_cli == true` | Copilot CLIターミナル |
| **ファイル編集** | 各種 | `''` (空) | 上記いずれにも該当しない | コード・テキスト編集 |

### 特殊ペインのfiletype一覧

```lua
SPECIAL_FILETYPES = {
  'neo-tree',
  'copilot-chat',
  'toggleterm',
  'TelescopePrompt',
  'lazy',
  'mason',
  'help',
  'qf',
  'quickfix',
}
```

### 特殊ペインのbuftype一覧

```lua
SPECIAL_BUFTYPES = {
  'terminal',
  'nofile',
  'nowrite',
  'prompt',
}
```

---

## 2. 各ペインの機能的制約

| ペイン | winfixwidth | winfixheight | winfixbuf | 編集可否 | bufhidden |
|--------|:-----------:|:------------:|:---------:|:--------:|:---------:|
| **NeoTree** | ✅ | ✅ | ✅ | ❌ | - |
| **Copilot Chat** | ✅ | ✅ | ✅ | 入力のみ | `hide` |
| **Terminal** | ✅ | ✅ | ✅ | ❌ | - |
| **Copilot CLI** | - | - | ❌ | ❌ | `hide` |
| **ファイル編集** | ❌ | ❌ | ❌ | ✅ | - |

### 制約の目的

- **winfixwidth / winfixheight**: ウィンドウサイズの自動調整を防止
- **winfixbuf**: バッファ乗っ取りを防止（`:edit` や `:buffer` で別バッファが開かれない）
- **bufhidden = 'hide'**: ウィンドウ閉じても内容を保持

---

## 3. 各ペインの許容される位置

```
┌─────────────────────────────────────────────────────────────┐
│                         タブライン                           │
├──────────┬────────────────────────────────────┬─────────────┤
│          │                                    │             │
│ NeoTree  │           ファイル編集              │ Copilot     │
│ (左端    │           (中央領域)                │ Chat        │
│  固定)   │                                    │ (右端固定)  │
│          │                                    │             │
├──────────┴────────────────────────────────────┴─────────────┤
│                    Terminal (下部固定)                       │
└─────────────────────────────────────────────────────────────┘
```

| ペイン | 許容位置 | 幅/高さ | 優先度 |
|--------|----------|---------|--------|
| **NeoTree** | 左端のみ | 固定 30列 | 最高（左端確保） |
| **Copilot Chat** | 右端のみ | 固定 50列 | 高（右端確保） |
| **Terminal** | 下部のみ | 固定 15行 | 高（下部確保） |
| **ファイル編集** | 中央領域 | 可変 | 通常 |

### 位置の強制

- NeoTree: `window.position = 'left'`
- Copilot Chat: `window.position = 'right'`
- Terminal: `direction = 'horizontal'`（下部に配置）

---

## 4. ペイン間の干渉ルール

### 基本原則

**各ペインは基本的に独立動作**し、他のペインの状態に影響を与えない。

### 干渉ルール詳細

| 操作 | 影響範囲 | 説明 |
|------|----------|------|
| NeoTreeでファイル選択 | ファイル編集ペイン | ファイルを「ファイル編集」ペインで開く |
| Copilot Chatトグル | Copilot Chatのみ | 開閉が他ペインに影響しない |
| Terminalタブ切替 | Terminalのみ | ターミナル間切替、他ペイン不変 |
| ファイル編集ペインで`:edit` | ファイル編集のみ | バッファ切替は該当ペインのみ |

### バッファ乗っ取り防止

特殊ペインに別バッファが開かれた場合の修復処理:

1. **検出**: `BufWinEnter`イベントで監視
2. **修復**: 
   - 乗っ取ったバッファをファイル編集ペインに移動
   - 元のバッファを特殊ペインに復元
   - `winfixbuf`を再設定

```lua
-- 修復の流れ
function restore_hijacked_windows()
  -- Copilot Chatウィンドウの修復
  if copilot_chat_win に別バッファが表示されている then
    1. 乗っ取りバッファをファイルウィンドウに移動
    2. Copilot Chatバッファを復元
    3. lock_window()でwinfixbuf再設定
  end
  
  -- Terminalウィンドウの修復も同様
end
```

---

## 5. ペイン状態管理のためのグローバル変数

### 現在使用中のグローバル変数

| 変数名 | 型 | 用途 |
|--------|-----|------|
| `vim.g.copilot_chat_win` | number (winid) | Copilot Chatウィンドウの識別 |
| `vim.g.copilot_chat_bufnr` | number (bufnr) | Copilot Chatバッファの識別 |
| `vim.g.toggleterm_win` | number (winid) | ToggleTermウィンドウの識別 |

### 推奨される状態管理テーブル設計

```lua
-- ペイン状態の一元管理テーブル
M.pane_state = {
  -- NeoTreeペイン
  neotree = {
    win = nil,       -- ウィンドウID (nil = 非表示)
    width = 30,      -- 固定幅
    visible = false, -- 表示状態
  },
  
  -- Copilot Chatペイン
  copilot_chat = {
    win = nil,
    buf = nil,
    width = 50,
    visible = false,
  },
  
  -- Terminalペイン
  terminal = {
    win = nil,
    height = 15,
    visible = false,
    current_tab = 1,   -- 現在のターミナルタブ
    tab_count = 1,     -- ターミナルタブ数
    tabs = {},         -- 各タブの Terminal オブジェクト
    alive = {},        -- 各タブの生存状態
  },
  
  -- ファイル編集ペイン（複数可）
  file_windows = {},   -- ファイル編集用ウィンドウIDのリスト
}

-- ペイン定義テーブル
M.PANE_DEFS = {
  neotree = {
    filetype = 'neo-tree',
    position = 'left',
    width = 30,
    winfixbuf = true,
    winfixwidth = true,
    winfixheight = true,
  },
  copilot_chat = {
    filetype = 'copilot-chat',
    position = 'right',
    width = 50,
    winfixbuf = true,
    winfixwidth = true,
    winfixheight = true,
    bufhidden = 'hide',
  },
  terminal = {
    filetype = 'toggleterm',
    buftype = 'terminal',
    position = 'bottom',
    height = 15,
    winfixbuf = true,
    winfixwidth = true,
    winfixheight = true,
  },
}
```

### ペイン状態の更新関数

```lua
-- ペイン状態を更新
function M.update_pane_state(pane_type, updates)
  if M.pane_state[pane_type] then
    for key, value in pairs(updates) do
      M.pane_state[pane_type][key] = value
    end
  end
end

-- ペインの状態を取得
function M.get_pane_state(pane_type)
  return M.pane_state[pane_type]
end

-- すべてのペイン状態をリフレッシュ
function M.refresh_all_pane_states()
  -- 各ペインの実際のウィンドウ状態を取得して更新
  M.pane_state.neotree.win = M.get_neotree_win()
  M.pane_state.neotree.visible = M.pane_state.neotree.win ~= nil
  
  M.pane_state.copilot_chat.win = M.get_copilot_chat_win()
  M.pane_state.copilot_chat.visible = M.pane_state.copilot_chat.win ~= nil
  
  M.pane_state.terminal.win = M.get_terminal_win()
  M.pane_state.terminal.visible = M.pane_state.terminal.win ~= nil
end
```

---

## 6. 典型的な状態遷移例

### 6.1 起動時の初期化シーケンス

```
VimEnter
  ├─→ [遅延 10ms] NeoTree表示
  │     └─→ winfixwidth/winfixheight/winfixbuf設定
  │
  └─→ [遅延 50ms] Terminal表示
        └─→ Terminal 1 作成
              └─→ winfixwidth/winfixheight/winfixbuf設定
              └─→ winbar設定
```

### 6.2 NeoTreeからファイルを開く

```
NeoTreeでファイル選択 (<CR>)
  │
  ├─→ ファイル編集ウィンドウ存在？
  │     ├─→ YES: そのウィンドウにフォーカス
  │     │         └─→ :edit {filepath}
  │     │
  │     └─→ NO: 新規ウィンドウ作成
  │              ├─→ NeoTreeの右側に :vsplit
  │              └─→ :edit {filepath}
  │
  └─→ NeoTreeウィンドウは変更なし
```

### 6.3 Copilot Chatトグル

```
<leader>co 押下
  │
  ├─→ Copilot Chat表示中？
  │     ├─→ YES: chat.toggle() で閉じる
  │     │         └─→ pane_state.copilot_chat.visible = false
  │     │
  │     └─→ NO: chat.toggle() で開く
  │              ├─→ 右端に垂直分割で配置
  │              ├─→ winfixwidth/winfixheight/winfixbuf設定
  │              └─→ pane_state.copilot_chat.visible = true
```

### 6.4 ターミナルタブ追加

```
[+ New] ボタンクリック
  │
  ├─→ 現在のターミナルを閉じる (close)
  │
  ├─→ terminal_count++
  │
  ├─→ create_terminal(terminal_count)
  │     ├─→ Terminal:new() で新規作成
  │     └─→ on_open/on_exit コールバック設定
  │
  ├─→ term:open()
  │     └─→ winfixbuf設定
  │
  └─→ winbar更新 (redrawstatus)
```

### 6.5 ターミナルタブ切替

```
<C-n> または タブクリック
  │
  ├─→ 現在と同じタブ？
  │     └─→ YES: 何もしない (ウィンドウ再フォーカスのみ)
  │
  ├─→ 現在のターミナルを閉じる (close)
  │
  ├─→ 新しいターミナルを開く (open)
  │     └─→ 既存なら再表示、なければ create_terminal()
  │
  └─→ current_terminal = id
```

### 6.6 バッファ乗っ取り検出・修復

```
BufWinEnter イベント発生
  │
  └─→ vim.schedule で遅延実行
        │
        └─→ restore_hijacked_windows()
              │
              ├─→ Copilot Chatウィンドウをチェック
              │     ├─→ 現在のバッファが copilot-chat じゃない？
              │     │     ├─→ 乗っ取りバッファをファイルウィンドウに移動
              │     │     ├─→ Copilot Chatバッファを復元
              │     │     └─→ lock_window() で再保護
              │     │
              │     └─→ copilot-chat なら OK
              │
              └─→ Terminalウィンドウをチェック
                    └─→ 同様の修復処理
```

### 6.7 winfixbufウィンドウからバッファを開こうとした場合

```
winfixbufウィンドウで :buffer コマンド実行
  │
  ├─→ E1513 エラー発生を防ぐため事前チェック
  │
  └─→ safe_open_buffer() を使用
        │
        ├─→ 現在のウィンドウが winfixbuf？
        │     ├─→ NO: 通常通り開く
        │     │
        │     └─→ YES: ファイルウィンドウを取得/作成
        │              ├─→ get_or_create_file_win()
        │              ├─→ そのウィンドウにフォーカス
        │              └─→ バッファを開く
```

---

## 7. リファクタリングの方針

### 現状の課題

1. **状態の分散**: ペイン状態がグローバル変数とローカル変数に分散
2. **ロジックの重複**: ウィンドウ保護ロジックが複数箇所に存在
3. **autocmdの分散**: 各プラグインファイルとinit.luaに分散

### 推奨するリファクタリング

1. **状態の一元化**
   - すべてのペイン状態を `window_manager.lua` の `M.pane_state` で管理
   - グローバル変数への依存を削減

2. **ロジックの集約**
   - ウィンドウ保護ロジックを `window_manager.lua` に集約
   - 各プラグインはイベント発火のみ

3. **autocmdの整理**
   - すべてのペイン関連autocmdを `WindowManager` グループで管理
   - プラグイン固有のautocmdは最小限に

### ファイル構成案

```
lua/custom/
├── window_manager.lua      # ペイン管理の中核（状態管理・保護ロジック）
├── pane_defs.lua           # ペイン定義テーブル（設定値のみ）
├── terminal_manager.lua    # ターミナル固有ロジック（タブ管理など）
├── terminal_edit.lua       # ターミナル内編集リダイレクト
├── nvim_here_wrapper.lua   # nvim-remoteラッパー
└── plugins/
    ├── copilot_chat.lua    # Copilot Chatプラグイン設定
    └── init.lua            # カスタムプラグイン初期化
```

---

## 8. 参考: 関連ファイル

- `/lua/custom/window_manager.lua` - ペイン管理の中核
- `/lua/kickstart/plugins/neo-tree.lua` - NeoTree設定
- `/lua/custom/plugins/copilot_chat.lua` - Copilot Chat設定
- `/init.lua` - ToggleTerm設定、autocmd定義

---

---

## 9. バグ修正: NeoTreeファイル選択時の分割バグ・ターミナルペイン乗っ取りバグ

### 9.1 問題の概要

| バグ | 症状 | 根本原因 |
|------|------|----------|
| **NeoTree分割バグ** | NeoTreeでファイルを選択するとNeoTree内で分割されるか、ターミナルペイン内で開かれる | デフォルトの`open`アクションがNeoTreeまたは隣接ウィンドウで直接`edit`を実行 |
| **ターミナル乗っ取りバグ** | ファイルを開く際にターミナルペインが乗っ取られてファイルが表示される | `winfixbuf`未設定、または特殊ウィンドウへの誤った遷移 |

### 9.2 ファイルバッファの表示先決定ロジック

NeoTreeでファイルを選択した際の表示先決定フローは以下の通り:

```lua
-- neo-tree.lua の <CR> マッピング
NeoTreeでファイル選択 (<CR> or <2-LeftMouse>)
  │
  ├─→ ディレクトリか？
  │     └─→ YES: toggle_node()でフォルダ展開/折りたたみ (終了)
  │
  └─→ ファイルの場合:
        │
        ├─→ pane_manager.get_file_win() でファイルウィンドウを検索
        │
        ├─→ ファイルウィンドウが存在？
        │     ├─→ YES: そのウィンドウにフォーカス → :edit {filepath}
        │     │
        │     └─→ NO: ファイルウィンドウを作成
        │              ├─→ wincmd l でNeoTreeの右に移動
        │              ├─→ 移動先が特殊ウィンドウ？
        │              │     └─→ YES: vsplit で新規ウィンドウ作成
        │              └─→ :edit {filepath}
```

**表示先決定の優先順位:**

1. 既存のファイル編集ウィンドウ（`winfixbuf=false` かつ通常buftype）
2. NeoTreeの右側に新規`vsplit`

### 9.3 ファイルウィンドウの検索ロジック (`registry.find_file_window`)

```lua
function M.find_file_window()
  for _, win in ipairs(vim.api.nvim_tabpage_list_wins(0)) do
    -- 1. バッファのfiletype/buftypeが「通常ファイル」か確認
    -- 2. winfixbuf=false のウィンドウを優先的に返す
    if is_file_window(win) and not is_winfixbuf(win) then
      return win
    end
  end
  return candidates[1] -- winfixbufでもファイルウィンドウなら返す
end
```

### 9.4 autocmdの役割

| autocmd | イベント | 目的 |
|---------|----------|------|
| `FileType neo-tree` | ペイン作成時 | NeoTreeウィンドウにwinfixwidth/winfixheight/winfixbuf設定 |
| `FileType copilot-chat` | ペイン作成時 | Copilot Chatウィンドウの保護設定、状態登録 |
| `FileType toggleterm` | ペイン作成時 | ターミナルウィンドウの保護設定、状態登録 |
| `BufWinEnter` | バッファ表示時 | 乗っ取り検出・修復処理を実行 |
| `WinEnter` | ウィンドウ移動時 | 乗っ取りチェック（念のため二重チェック） |
| `WinClosed` | ウィンドウ閉じ時 | 状態テーブルのクリーンアップ |

### 9.5 カスタムコマンドラップの役割

NeoTreeの`<CR>`マッピングはデフォルトの`open`アクションを上書きし、以下を実行:

```lua
['<CR>'] = function(state)
  -- 1. ノード取得・バリデーション
  local node = state.tree:get_node()
  if not node or node.type == 'directory' then
    -- ディレクトリはデフォルト動作
    return require('neo-tree.sources.filesystem.commands').toggle_node(state)
  end
  
  -- 2. ファイルウィンドウを取得（pane_managerに委譲）
  local wm = require('custom.pane_manager')
  local file_win = wm.get_file_win()
  
  -- 3. ファイルウィンドウにフォーカス → edit
  if file_win then
    vim.api.nvim_set_current_win(file_win)
  else
    -- 4. なければNeoTree右に作成
    vim.cmd('wincmd l')
    if wm.is_special_window(vim.api.nvim_get_current_win()) then
      vim.cmd('vsplit')
    end
  end
  vim.cmd('edit ' .. vim.fn.fnameescape(node.path))
end
```

### 9.6 ペインごとの保護方針

| ペイン | 保護設定 | 乗っ取り時の修復 |
|--------|----------|------------------|
| **NeoTree** | `winfixwidth=true`, `winfixheight=true`, `winfixbuf=true`, 幅30固定 | 乗っ取りバッファをファイルウィンドウに移動 |
| **Copilot Chat** | `winfixwidth=true`, `winfixheight=true`, `winfixbuf=true`, `bufhidden=hide` | 乗っ取りバッファをファイルウィンドウに移動 → Copilot Chatバッファ復元 |
| **Terminal** | `winfixwidth=true`, `winfixheight=true`, `winfixbuf=true`, 高さ15固定 | 乗っ取りバッファをファイルウィンドウに移動 |
| **ファイル編集** | なし（自由） | - |

### 9.7 乗っ取り修復フロー (`protection.restore_all`)

```lua
function M.restore_all()
  if M._restoring then return end  -- 再帰防止
  M._restoring = true
  
  vim.schedule(function()
    -- 1. Copilot Chat乗っ取りチェック
    if is_hijacked(COPILOT_CHAT) then
      move_hijacker_to_file_window(hijacker_buf)
      restore_copilot_chat_buffer()
      reapply_winfixbuf()
    end
    
    -- 2. Terminal乗っ取りチェック
    if is_hijacked(TERMINAL) then
      move_hijacker_to_file_window(hijacker_buf)
    end
    
    -- 3. NeoTree乗っ取りチェック
    if is_hijacked(NEOTREE) then
      move_hijacker_to_file_window(hijacker_buf)
    end
    
    M._restoring = false
  end)
end
```

### 9.8 pane_managerモジュール構成

```
lua/custom/pane_manager/
├── init.lua           # エントリポイント、後方互換性エイリアス、setup関数
├── state.lua          # ペイン状態管理テーブル、定数定義
├── layout.lua         # レイアウト制約定義、winfixbuf操作
├── registry.lua       # ペイン登録・検索、filetype/buftype識別
└── protection.lua     # 乗っ取り検出・修復ロジック
```

### 9.9 キーとなる関数一覧

| 関数 | モジュール | 用途 |
|------|------------|------|
| `get_file_win()` | registry | ファイル編集用ウィンドウを取得 |
| `is_special_window(win)` | registry | 特殊ペイン（NeoTree/Chat/Terminal）かどうか |
| `identify_pane_type(buf)` | registry | バッファからペインタイプを識別 |
| `apply_constraint(win, pane_type)` | layout | winfixwidth/height/bufを設定 |
| `is_winfixbuf(win)` | layout | winfixbufが設定されているか |
| `restore_all()` | protection | 全ペインの乗っ取りチェック・修復 |
| `get_or_create_file_win()` | protection | ファイルウィンドウを取得/作成 |
| `safe_open_buffer(buf_or_path)` | protection | winfixbufウィンドウからも安全にバッファを開く |

---

---

## 10. バグ修正: Terminalペイン選択時の無限分割・E1513エラー

### 10.1 問題の概要

| 症状 | 再現手順 | 根本原因 |
|------|----------|----------|
| **無限分割** | Terminal選択中にNeoTreeでファイル選択 | ファイルウィンドウ探索失敗時、分割回数の上限がなかった |
| **E1513エラー** | winfixbufウィンドウで`:edit`実行 | `winfixbuf=true`設定済みウィンドウへの直接編集 |
| **Terminalペイン乗っ取り** | ファイルがTerminal内に表示される | 特殊ウィンドウの識別・保護が不完全 |

### 10.2 分割回数制御の実装

#### **`protection.lua` - `get_or_create_file_win()` (161-233行)**

```lua
function M.get_or_create_file_win()
  -- 1. 既存のファイルウィンドウを探す（winfixbuf=false優先）
  local file_win = registry.find_file_window()
  if file_win then return file_win, false end  -- 分割不要

  -- 2. NeoTree経由で分割する場合
  local neotree_win = registry.find_pane_window(state.PANE_TYPES.NEOTREE)
  if neotree_win then
    vim.api.nvim_set_current_win(neotree_win)
    vim.cmd('wincmd l')  -- 右隣へ移動
    local right_win = vim.api.nvim_get_current_win()
    
    -- NeoTree自身に戻った = 他ウィンドウなし → 1回だけ分割
    if right_win == neotree_win then
      vim.cmd('botright vsplit')  -- ⭐ 分割は最大1回のみ
      return vim.api.nvim_get_current_win(), true
    end
    
    -- 右隣がwinfixbuf=falseなら分割なしで使用
    if not layout.is_winfixbuf(right_win) then
      return right_win, false
    end
  end

  -- 3. Terminal/Copilot Chatがある場合はその付近に分割
  local terminal_win = registry.find_pane_window(state.PANE_TYPES.TERMINAL)
  if terminal_win then
    vim.api.nvim_set_current_win(terminal_win)
    vim.cmd('aboveleft vsplit')  -- Terminal上に1回だけ分割
    return vim.api.nvim_get_current_win(), true
  end

  -- 4. 最終手段: botright vsplit（分割は1回のみ）
  vim.cmd('botright vsplit')
  return vim.api.nvim_get_current_win(), true
end
```

**分割制御のポイント:**

| 条件 | 分割回数 | 動作 |
|------|:--------:|------|
| 既存ファイルウィンドウあり | **0回** | そのウィンドウを再利用 |
| NeoTree右隣が通常ウィンドウ | **0回** | 右隣を再利用 |
| NeoTree右隣なし | **1回** | `botright vsplit` |
| Terminalのみ存在 | **1回** | `aboveleft vsplit` |

### 10.3 E1513エラー防止: winfixbuf設定

#### **`layout.lua` - ペイン制約定義 (15-48行)**

```lua
M.constraints = {
  neotree = {
    position = 'left',
    width = 30,
    winfixwidth = true,
    winfixheight = true,
    winfixbuf = true,  -- ⭐ バッファ固定でE1513を発生させ、editをブロック
  },
  terminal = {
    position = 'bottom',
    height = 15,
    winfixwidth = true,
    winfixheight = true,
    winfixbuf = true,  -- ⭐ Terminal乗っ取り防止
  },
  copilot_chat = {
    position = 'right',
    width = 50,
    winfixwidth = true,
    winfixheight = true,
    winfixbuf = true,  -- ⭐ Chat乗っ取り防止
    bufhidden = 'hide',
  },
}
```

#### **制約適用関数 (50-76行)**

```lua
function M.apply_constraint(win, pane_type)
  local constraint = M.constraints[pane_type]
  if not constraint then return end
  
  local opts = { win = win }
  vim.api.nvim_set_option_value('winfixwidth', constraint.winfixwidth or false, opts)
  vim.api.nvim_set_option_value('winfixheight', constraint.winfixheight or false, opts)
  vim.api.nvim_set_option_value('winfixbuf', constraint.winfixbuf or false, opts)
  -- 幅/高さの強制
  if constraint.width then
    vim.api.nvim_win_set_width(win, constraint.width)
  end
end
```

### 10.4 乗っ取り検出・修復フロー

#### **`protection.lua` - `restore_all()` (143-157行)**

```lua
function M.restore_all()
  if M._restoring then return end  -- ⭐ 再帰防止フラグ
  M._restoring = true
  
  vim.schedule(function()
    pcall(function()
      -- 各特殊ペインの乗っ取りチェック・修復
      M.restore_hijacked_pane(state.PANE_TYPES.COPILOT_CHAT)
      M.restore_hijacked_pane(state.PANE_TYPES.TERMINAL)
      M.restore_hijacked_pane(state.PANE_TYPES.NEOTREE)
    end)
    M._restoring = false
  end)
end
```

#### **autocmd フック (`pane_manager/init.lua` 103-116行)**

```lua
vim.api.nvim_create_autocmd('BufWinEnter', {
  group = augroup,
  callback = function()
    protection.restore_all()  -- バッファ表示時に乗っ取りチェック
  end,
})

vim.api.nvim_create_autocmd('WinEnter', {
  group = augroup,
  callback = function()
    protection.restore_all()  -- ウィンドウ移動時も再チェック
  end,
})
```

### 10.5 Neo-tree カスタムコマンド: 安全なファイル選択

#### **`neo-tree.lua` - `<CR>` マッピング (36-51行)**

```lua
['<CR>'] = function(state)
  local node = state.tree:get_node()
  if not node then return end
  
  -- ディレクトリは標準動作
  if node.type == 'directory' then
    require('neo-tree.sources.filesystem.commands').toggle_node(state)
    return
  end
  
  -- ⭐ pane_managerで安全なウィンドウを取得（分割制御込み）
  local wm = require('custom.pane_manager')
  local target_win = wm.get_or_create_file_win()
  
  -- ⭐ 確実にファイルウィンドウで開く
  vim.api.nvim_set_current_win(target_win)
  vim.cmd('edit ' .. vim.fn.fnameescape(node.path))
end,
```

### 10.6 再発防止策

| 対策 | 実装箇所 | 効果 |
|------|----------|------|
| **分割上限（最大1回）** | `get_or_create_file_win()` | 無限分割を完全防止 |
| **winfixbuf設定** | `layout.constraints` | 特殊ペインへの直接編集をブロック |
| **再帰防止フラグ** | `protection._restoring` | restore_all()の二重実行防止 |
| **vim.schedule使用** | `restore_all()` | イベント処理の安全な遅延実行 |
| **pcall wrap** | `restore_all()` | エラー時も処理継続、フラグリセット保証 |
| **特殊ウィンドウ識別** | `registry.is_special_window()` | filetype/buftypeで確実に判別 |
| **autocmd二重チェック** | BufWinEnter + WinEnter | 漏れなく乗っ取りを検出 |

### 10.7 修正前後の動作比較

```
【修正前】
Terminal選択中 → NeoTreeでファイルクリック
  ↓
wincmd l → Terminal移動 → vsplit → 再度wincmd l → ... (無限ループ)
または
Terminal内でedit → E1513エラー

【修正後】
Terminal選択中 → NeoTreeでファイルクリック
  ↓
get_or_create_file_win()
  ├─→ 既存ファイルウィンドウ発見 → そこで開く (分割0回)
  └─→ 発見できず → botright vsplit 1回のみ → 新ウィンドウで開く
```

### 10.8 関連ファイル一覧

| ファイル | 役割 |
|----------|------|
| `lua/custom/pane_manager/protection.lua` | 分割制御・乗っ取り修復 |
| `lua/custom/pane_manager/layout.lua` | winfixbuf等の制約定義・適用 |
| `lua/custom/pane_manager/registry.lua` | ペイン検索・識別 |
| `lua/custom/pane_manager/init.lua` | autocmd設定・エントリポイント |
| `lua/kickstart/plugins/neo-tree.lua` | カスタム`<CR>`マッピング |

---

*作成日: 2026-01-11*  
*更新日: 2026-01-14*  
*目的: ペイン管理ロジックのリファクタリング準備*
