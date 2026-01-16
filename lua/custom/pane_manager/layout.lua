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
  
  -- 各ペインに制約を再適用（順序が重要: 左→右→下）
  local order = { 'neotree', 'copilot_chat', 'terminal' }
  
  for _, pane_type in ipairs(order) do
    local pane_state = state.get(pane_type)
    if pane_state and pane_state.win and vim.api.nvim_win_is_valid(pane_state.win) then
      M.apply_constraint(pane_state.win, pane_type)
    end
  end
end

return M
