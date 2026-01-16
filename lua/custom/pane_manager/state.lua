-- ペイン状態管理テーブル
-- グローバルな状態を一元管理し、整合性を保つ

local M = {}

---@class PaneState
---@field win number|nil ウィンドウID
---@field buf number|nil バッファID
---@field visible boolean 表示中かどうか
---@field locked boolean 固定状態かどうか

---@class PaneManagerState
---@field neotree PaneState
---@field copilot_chat PaneState
---@field terminal PaneState
---@field file PaneState

---@type PaneManagerState
M.panes = {
  neotree = { win = nil, buf = nil, visible = false, locked = false },
  copilot_chat = { win = nil, buf = nil, visible = false, locked = false },
  terminal = { win = nil, buf = nil, visible = false, locked = false },
  file = { win = nil, buf = nil, visible = false, locked = false },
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

---ペイン状態を更新
---@param pane_type string
---@param updates table
function M.update(pane_type, updates)
  if not M.panes[pane_type] then
    return
  end
  for key, value in pairs(updates) do
    M.panes[pane_type][key] = value
  end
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
function M.cleanup()
  for pane_type, state in pairs(M.panes) do
    if state.win and not vim.api.nvim_win_is_valid(state.win) then
      state.win = nil
      state.visible = false
    end
    if state.buf and not vim.api.nvim_buf_is_valid(state.buf) then
      state.buf = nil
    end
  end
end

return M
