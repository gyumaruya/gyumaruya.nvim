-- ペイン状態管理テーブル
-- グローバルな状態を一元管理し、整合性を保つ
-- トランザクション的な操作とバージョニングで状態遷移の整合性を保証

local M = {}

---@class PaneState
---@field win number|nil ウィンドウID
---@field buf number|nil バッファID
---@field visible boolean 表示中かどうか
---@field locked boolean 固定状態かどうか
---@field version number 状態バージョン（変更追跡用）
---@field last_valid_at number|nil 最後に有効だった時刻

---@class PaneManagerState
---@field neotree PaneState
---@field copilot_chat PaneState
---@field terminal PaneState
---@field file PaneState

-- グローバルバージョン（全体の変更追跡）
M._global_version = 0

-- トランザクション中フラグ
M._in_transaction = false

-- トランザクション中の変更をバッファリング
M._pending_updates = {}

---@type PaneManagerState
M.panes = {
  neotree = { win = nil, buf = nil, visible = false, locked = false, version = 0, last_valid_at = nil },
  copilot_chat = { win = nil, buf = nil, visible = false, locked = false, version = 0, last_valid_at = nil },
  terminal = { win = nil, buf = nil, visible = false, locked = false, version = 0, last_valid_at = nil },
  file = { win = nil, buf = nil, visible = false, locked = false, version = 0, last_valid_at = nil },
}

-- ペインタイプの定義
M.PANE_TYPES = {
  NEOTREE = 'neotree',
  COPILOT_CHAT = 'copilot_chat',
  TERMINAL = 'terminal',
  FILE = 'file',
}

-- filetypeとペインタイプのマッピング
M.FILETYPE_TO_PANE = {
  ['neo-tree'] = M.PANE_TYPES.NEOTREE,
  ['copilot-chat'] = M.PANE_TYPES.COPILOT_CHAT,
  ['toggleterm'] = M.PANE_TYPES.TERMINAL,
}

-- buftypeとペインタイプのマッピング
M.BUFTYPE_TO_PANE = {
  ['terminal'] = M.PANE_TYPES.TERMINAL,
}

-- 特殊ペイン（ファイル編集以外）のfiletypeリスト
M.SPECIAL_FILETYPES = {
  'neo-tree',
  'copilot-chat',
  'toggleterm',
  'TelescopePrompt',
  'lazy',
  'mason',
  'help',
  'qf',
  'quickfix',
  'lazygit',
}

-- 特殊ペイン（ファイル編集以外）のbuftypeリスト
M.SPECIAL_BUFTYPES = {
  'terminal',
  'nofile',
  'nowrite',
  'prompt',
}

---トランザクション開始
---複数のペイン操作をアトミックに行う
function M.begin_transaction()
  if M._in_transaction then
    return false -- 既にトランザクション中
  end
  M._in_transaction = true
  M._pending_updates = {}
  return true
end

---トランザクションコミット
---バッファリングした変更を一括適用
function M.commit_transaction()
  if not M._in_transaction then
    return false
  end
  
  -- バッファリングした変更を適用
  for pane_type, updates in pairs(M._pending_updates) do
    for key, value in pairs(updates) do
      M.panes[pane_type][key] = value
    end
    M.panes[pane_type].version = M.panes[pane_type].version + 1
  end
  
  M._global_version = M._global_version + 1
  M._in_transaction = false
  M._pending_updates = {}
  return true
end

---トランザクションロールバック
function M.rollback_transaction()
  M._in_transaction = false
  M._pending_updates = {}
end

---ペイン状態を更新
---@param pane_type string
---@param updates table
function M.update(pane_type, updates)
  if not M.panes[pane_type] then
    return
  end
  
  -- トランザクション中ならバッファリング
  if M._in_transaction then
    M._pending_updates[pane_type] = M._pending_updates[pane_type] or {}
    for key, value in pairs(updates) do
      M._pending_updates[pane_type][key] = value
    end
    return
  end
  
  -- 即時適用
  for key, value in pairs(updates) do
    M.panes[pane_type][key] = value
  end
  M.panes[pane_type].version = M.panes[pane_type].version + 1
  M._global_version = M._global_version + 1
end

---ペイン状態を取得
---@param pane_type string
---@return PaneState|nil
function M.get(pane_type)
  return M.panes[pane_type]
end

---ペインのウィンドウが有効かチェック
---@param pane_type string
---@return boolean
function M.is_valid(pane_type)
  local state = M.panes[pane_type]
  if not state or not state.win then
    return false
  end
  return vim.api.nvim_win_is_valid(state.win)
end

---ペインのバッファが有効かチェック
---@param pane_type string
---@return boolean
function M.is_buf_valid(pane_type)
  local state = M.panes[pane_type]
  if not state or not state.buf then
    return false
  end
  return vim.api.nvim_buf_is_valid(state.buf)
end

---全ペイン状態をリセット（無効なウィンドウをクリア）
---@param force boolean|nil 強制クリーンアップ（トランザクション中でも実行）
function M.cleanup(force)
  -- トランザクション中は通常スキップ
  if M._in_transaction and not force then
    return
  end
  
  local changed = false
  for pane_type, pane_state in pairs(M.panes) do
    if pane_state.win and not vim.api.nvim_win_is_valid(pane_state.win) then
      pane_state.win = nil
      pane_state.visible = false
      pane_state.version = pane_state.version + 1
      changed = true
    end
    if pane_state.buf and not vim.api.nvim_buf_is_valid(pane_state.buf) then
      pane_state.buf = nil
      pane_state.version = pane_state.version + 1
      changed = true
    end
  end
  
  if changed then
    M._global_version = M._global_version + 1
  end
end

---ペインの状態を完全リセット（再作成前に呼ぶ）
---@param pane_type string
function M.reset_pane(pane_type)
  if not M.panes[pane_type] then
    return
  end
  
  M.panes[pane_type] = {
    win = nil,
    buf = nil,
    visible = false,
    locked = false,
    version = M.panes[pane_type].version + 1,
    last_valid_at = nil,
  }
  M._global_version = M._global_version + 1
end

---グローバルバージョンを取得（変更検出用）
---@return number
function M.get_global_version()
  return M._global_version
end

---ペインバージョンを取得
---@param pane_type string
---@return number
function M.get_pane_version(pane_type)
  local pane_state = M.panes[pane_type]
  return pane_state and pane_state.version or 0
end

---全ペイン状態のスナップショットを取得
---@return table
function M.snapshot()
  local snap = {}
  for pane_type, pane_state in pairs(M.panes) do
    snap[pane_type] = {
      win = pane_state.win,
      buf = pane_state.buf,
      visible = pane_state.visible,
      locked = pane_state.locked,
      version = pane_state.version,
    }
  end
  snap._global_version = M._global_version
  return snap
end

---スナップショットからペインが変更されたかチェック
---@param snapshot table
---@param pane_type string|nil 特定ペインのみチェック（nilなら全体）
---@return boolean
function M.has_changed_since(snapshot, pane_type)
  if not snapshot then
    return true
  end
  
  if pane_type then
    local old_version = snapshot[pane_type] and snapshot[pane_type].version or 0
    local new_version = M.panes[pane_type] and M.panes[pane_type].version or 0
    return old_version ~= new_version
  end
  
  return snapshot._global_version ~= M._global_version
end

return M
