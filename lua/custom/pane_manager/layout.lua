-- ペインレイアウト定義
-- 各ペインの許容位置と制約を定義

local M = {}

---@class LayoutConstraint
---@field position string 許容位置（'left', 'right', 'bottom', 'center'）
---@field width number|nil 固定幅（nilなら可変）
---@field height number|nil 固定高さ（nilなら可変）
---@field winfixwidth boolean 幅固定フラグ
---@field winfixheight boolean 高さ固定フラグ
---@field winfixbuf boolean バッファ固定フラグ

---@type table<string, LayoutConstraint>
M.constraints = {
  neotree = {
    position = 'left',
    width = 30,
    height = nil,
    winfixwidth = true,
    winfixheight = true,
    winfixbuf = true,
  },
  copilot_chat = {
    position = 'right',
    width = 50,
    height = nil,
    winfixwidth = true,
    winfixheight = true,
    winfixbuf = true,
  },
  terminal = {
    position = 'bottom',
    width = nil,
    height = 15,
    winfixwidth = true,
    winfixheight = true,
    winfixbuf = true,
  },
  file = {
    position = 'center',
    width = nil,
    height = nil,
    winfixwidth = false,
    winfixheight = false,
    winfixbuf = false,
  },
}

---ペインの制約を取得
---@param pane_type string
---@return LayoutConstraint|nil
function M.get_constraint(pane_type)
  return M.constraints[pane_type]
end

---ウィンドウに制約を適用
---@param win number
---@param pane_type string
function M.apply_constraint(win, pane_type)
  if not vim.api.nvim_win_is_valid(win) then
    return
  end
  
  local constraint = M.constraints[pane_type]
  if not constraint then
    return
  end
  
  vim.wo[win].winfixwidth = constraint.winfixwidth
  vim.wo[win].winfixheight = constraint.winfixheight
  pcall(function()
    vim.wo[win].winfixbuf = constraint.winfixbuf
  end)
  
  if constraint.width then
    vim.api.nvim_win_set_width(win, constraint.width)
  end
  if constraint.height then
    vim.api.nvim_win_set_height(win, constraint.height)
  end
end

---ウィンドウのバッファ固定を解除
---@param win number
function M.unlock_buffer(win)
  if not vim.api.nvim_win_is_valid(win) then
    return
  end
  pcall(function()
    vim.wo[win].winfixbuf = false
  end)
end

---ウィンドウのバッファ固定を設定
---@param win number
function M.lock_buffer(win)
  if not vim.api.nvim_win_is_valid(win) then
    return
  end
  pcall(function()
    vim.wo[win].winfixbuf = true
  end)
end

---ウィンドウがwinfixbufかどうか
---@param win number
---@return boolean
function M.is_winfixbuf(win)
  if not vim.api.nvim_win_is_valid(win) then
    return false
  end
  local ok, val = pcall(function()
    return vim.wo[win].winfixbuf
  end)
  return ok and val
end

---winfixbufを一時的に解除してバッファを設定（E1513/Invalid argument防止）
---@param win number
---@param buf number
---@return boolean success
function M.safe_set_buf(win, buf)
  if not vim.api.nvim_win_is_valid(win) or not vim.api.nvim_buf_is_valid(buf) then
    return false
  end
  
  -- 現在のwinfixbuf状態を保存
  local was_winfixbuf = M.is_winfixbuf(win)
  
  -- winfixbufを一時的に解除
  if was_winfixbuf then
    M.unlock_buffer(win)
  end
  
  -- バッファを設定
  local ok = pcall(vim.api.nvim_win_set_buf, win, buf)
  
  -- 元の状態に復元（通常ファイルウィンドウの場合はロックしない）
  -- was_winfixbufがtrueの場合のみ復元（特殊ペインの場合）
  -- 注: 呼び出し側でapply_constraintを使って適切に制約を再適用することを想定
  
  return ok
end

---全ペインの幅・高さ制約を再適用（レイアウト再計算）
---新しいペインが追加されたときに呼び出して、既存ペインの幅を維持する
function M.rebalance_all()
  local state = require('custom.pane_manager.state')
  
  -- 画面幅を取得
  local total_width = vim.o.columns
  
  -- 各ペインの目標幅
  local neotree_target = M.constraints.neotree.width or 30
  local copilot_target = M.constraints.copilot_chat.width or 50
  
  -- ペインの存在を確認
  local neotree_state = state.get('neotree')
  local copilot_state = state.get('copilot_chat')
  local neotree_exists = neotree_state and neotree_state.win and vim.api.nvim_win_is_valid(neotree_state.win)
  local copilot_exists = copilot_state and copilot_state.win and vim.api.nvim_win_is_valid(copilot_state.win)
  
  -- 最小ファイルウィンドウ幅（少なくとも10列は確保）
  local min_file_width = 10
  -- 区切り線の幅（各ペインごとに1列）
  local separator_count = (neotree_exists and 1 or 0) + (copilot_exists and 1 or 0)
  
  -- 使用可能な幅から必要な幅を計算
  local required_width = 0
  if neotree_exists then required_width = required_width + neotree_target end
  if copilot_exists then required_width = required_width + copilot_target end
  required_width = required_width + min_file_width + separator_count
  
  -- 画面幅が足りない場合、Copilot Chatの幅を縮小してNeo-treeを優先
  local actual_copilot_width = copilot_target
  if copilot_exists and required_width > total_width then
    -- Neo-treeの幅を優先して確保
    local available_for_copilot = total_width - (neotree_exists and neotree_target or 0) - min_file_width - separator_count
    actual_copilot_width = math.max(20, available_for_copilot)  -- 最小20列
  end
  
  -- Copilot Chatを先に設定（縮小された幅で）
  if copilot_exists then
    vim.api.nvim_win_set_width(copilot_state.win, actual_copilot_width)
    vim.wo[copilot_state.win].winfixwidth = true
  end
  
  -- Terminalの制約を適用
  local terminal_state = state.get('terminal')
  if terminal_state and terminal_state.win and vim.api.nvim_win_is_valid(terminal_state.win) then
    M.apply_constraint(terminal_state.win, 'terminal')
  end
  
  -- Neo-treeの幅を最後に適用（優先的に確保）
  if neotree_exists then
    vim.api.nvim_win_set_width(neotree_state.win, neotree_target)
    vim.wo[neotree_state.win].winfixwidth = true
    vim.wo[neotree_state.win].winfixheight = true
    pcall(function()
      vim.wo[neotree_state.win].winfixbuf = true
    end)
  end
end

return M
