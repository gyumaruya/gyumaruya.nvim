-- Pane Manager: IDE空間のペイン管理
-- VSCode風のレイアウトを実現し、各ペインの独立性を保証
--
-- レイアウト:
--   [NeoTree (左端)] [ファイル編集 (中央)] [Copilot Chat (右端)]
--                    [Terminal (下部)]
--
-- 各ペインは許容された位置でのみ表示され、他ペインを乗っ取らない

local state = require('custom.pane_manager.state')
local layout = require('custom.pane_manager.layout')
local registry = require('custom.pane_manager.registry')
local protection = require('custom.pane_manager.protection')

local M = {}

-- サブモジュールをエクスポート
M.state = state
M.layout = layout
M.registry = registry
M.protection = protection

-- 便利関数をトップレベルにエクスポート（後方互換性）
M.PANE_TYPES = state.PANE_TYPES
M.SPECIAL_FILETYPES = state.SPECIAL_FILETYPES
M.SPECIAL_BUFTYPES = state.SPECIAL_BUFTYPES

-- registry関数
M.is_special_window = registry.is_special_window
M.is_file_window = registry.is_file_window
M.get_neotree_win = registry.get_neotree_win
M.get_copilot_chat_win = registry.get_copilot_chat_win
M.get_terminal_win = registry.get_terminal_win
M.get_file_win = registry.get_file_win

-- layout関数
M.lock_window = layout.apply_constraint
M.unlock_window_buf = layout.unlock_buffer
M.is_winfixbuf_window = layout.is_winfixbuf

-- protection関数
M.get_or_create_file_win = protection.get_or_create_file_win
M.safe_open_buffer = protection.safe_open_buffer
M.ensure_editable_window = protection.ensure_editable_window
M.open_file_in_file_window = protection.open_file_in_file_window
M.restore_hijacked_windows = protection.restore_all

---ペインを登録
---@param pane_type string
---@param win number
---@param buf number|nil
function M.register_pane(pane_type, win, buf)
  registry.register(pane_type, win, buf)
end

---autocmd用のウィンドウ保護を設定
function M.setup_window_protection()
  local group = vim.api.nvim_create_augroup('PaneManager', { clear = true })
  
  -- NeoTreeウィンドウの保護
  vim.api.nvim_create_autocmd('FileType', {
    group = group,
    pattern = 'neo-tree',
    callback = function(ev)
      local win = vim.fn.bufwinid(ev.buf)
      if win > 0 then
        registry.register(state.PANE_TYPES.NEOTREE, win, ev.buf)
      end
    end,
  })
  
  -- Copilot Chatウィンドウの保護
  vim.api.nvim_create_autocmd('FileType', {
    group = group,
    pattern = 'copilot-chat',
    callback = function(ev)
      local win = vim.fn.bufwinid(ev.buf)
      if win > 0 then
        registry.register(state.PANE_TYPES.COPILOT_CHAT, win, ev.buf)
        -- グローバル変数も更新（他プラグインとの互換性）
        vim.g.copilot_chat_win = win
        vim.g.copilot_chat_bufnr = ev.buf
      end
      vim.bo[ev.buf].bufhidden = 'hide'
    end,
  })
  
  -- ToggleTermウィンドウの保護
  vim.api.nvim_create_autocmd('FileType', {
    group = group,
    pattern = 'toggleterm',
    callback = function(ev)
      local win = vim.fn.bufwinid(ev.buf)
      if win > 0 then
        registry.register(state.PANE_TYPES.TERMINAL, win, ev.buf)
        -- グローバル変数も更新（他プラグインとの互換性）
        vim.g.toggleterm_win = win
      end
    end,
  })
  
  -- バッファ乗っ取り検出・修復
  vim.api.nvim_create_autocmd('BufWinEnter', {
    group = group,
    callback = function()
      protection.restore_all()
    end,
  })
  
  -- ウィンドウ移動時も乗っ取りチェック
  vim.api.nvim_create_autocmd('WinEnter', {
    group = group,
    callback = function()
      protection.restore_all()
    end,
  })
  
  -- 状態テーブルのクリーンアップ
  vim.api.nvim_create_autocmd('WinClosed', {
    group = group,
    callback = function()
      vim.schedule(function()
        state.cleanup()
      end)
    end,
  })
end

---初期化
function M.setup()
  M.setup_window_protection()
end

-- 旧window_managerとの完全互換性のためのエイリアス
-- （既存コードが動作するように）
M.WIN_TYPES = {
  NEOTREE = 'neo-tree',
  COPILOT_CHAT = 'copilot-chat',
  TERMINAL = 'terminal',
  FILE = 'file',
}

---ウィンドウを固定化（後方互換性）
---@param win number
---@param lock_buf boolean|nil
function M.lock_window(win, lock_buf)
  if not vim.api.nvim_win_is_valid(win) then
    return
  end
  vim.wo[win].winfixwidth = true
  vim.wo[win].winfixheight = true
  if lock_buf then
    pcall(function() vim.wo[win].winfixbuf = true end)
  end
end

---バッファを安全に設定（後方互換性）
---@param win number
---@param buf number
---@return boolean
function M.safe_set_buffer(win, buf)
  if not vim.api.nvim_win_is_valid(win) or not vim.api.nvim_buf_is_valid(buf) then
    return false
  end
  layout.unlock_buffer(win)
  vim.api.nvim_win_set_buf(win, buf)
  return true
end

---現在のウィンドウが特殊ペインなら、ファイルウィンドウにフォーカスを移す
---@return number|nil
function M.focus_file_window()
  local current_win = vim.api.nvim_get_current_win()
  if not registry.is_special_window(current_win) then
    return current_win
  end
  
  local file_win = registry.get_file_win()
  if file_win then
    vim.api.nvim_set_current_win(file_win)
    return file_win
  end
  return nil
end

return M
