-- ペイン乗っ取り防止・修復ロジック
-- バッファ乗っ取りの検出と修復を担当

local state = require('custom.pane_manager.state')
local layout = require('custom.pane_manager.layout')
local registry = require('custom.pane_manager.registry')

local M = {}

-- 修復処理中フラグ（再帰防止）
M._restoring = false
-- ウィンドウ作成中フラグ（分割ループ防止）
M._creating = false

-- 前方宣言
local move_hijacker_to_file_window

---ウィンドウが乗っ取られているかチェック
---@param pane_type string
---@return boolean, number|nil 乗っ取られているか, 乗っ取ったバッファ
function M.is_hijacked(pane_type)
  local pane_state = state.get(pane_type)
  if not pane_state or not pane_state.win then
    return false, nil
  end
  
  if not vim.api.nvim_win_is_valid(pane_state.win) then
    return false, nil
  end
  
  local current_buf = vim.api.nvim_win_get_buf(pane_state.win)
  if not vim.api.nvim_buf_is_valid(current_buf) then
    return false, nil
  end
  
  -- 期待されるペインタイプと異なるバッファが表示されている
  local current_pane_type = registry.identify_pane_type(current_buf)
  if current_pane_type ~= pane_type then
    return true, current_buf
  end
  
  return false, nil
end

---新しいファイルウィンドウを中央に作成（最小限の分割）
---@return number|nil 作成されたウィンドウID、失敗時はnil
local function create_new_file_window()
  -- 作成中フラグをチェック（再帰防止）
  if M._creating then
    return nil
  end
  M._creating = true
  
  local neotree_win = registry.get_neotree_win()
  local copilot_win = registry.get_copilot_chat_win()
  local term_win = registry.get_terminal_win()
  
  local original_win = vim.api.nvim_get_current_win()
  local new_win = nil
  
  -- 分割の基準となる最適なウィンドウを見つける
  local ok, err = pcall(function()
    -- 優先順位：
    -- 1. NeoTreeがあれば、その右側に分割（中央領域）
    -- 2. Copilot Chatがあれば、その左側に分割（中央領域）
    -- 3. Terminalがあれば、その上に分割
    -- 4. 何もなければ新規作成
    
    if neotree_win and vim.api.nvim_win_is_valid(neotree_win) then
      -- NeoTreeの右に中央ペインを作成
      vim.api.nvim_set_current_win(neotree_win)
      -- rightbelow: NeoTreeの右側に、vsplit: 垂直分割
      vim.cmd('rightbelow vsplit')
    elseif copilot_win and vim.api.nvim_win_is_valid(copilot_win) then
      -- Copilot Chatの左に中央ペインを作成
      vim.api.nvim_set_current_win(copilot_win)
      -- leftabove: Copilotの左側に、vsplit: 垂直分割
      vim.cmd('leftabove vsplit')
    elseif term_win and vim.api.nvim_win_is_valid(term_win) then
      -- Terminalの上に中央ペインを作成
      vim.api.nvim_set_current_win(term_win)
      -- aboveleft: Terminalの上に、split: 水平分割
      vim.cmd('aboveleft split')
    else
      -- 何もない場合は通常の分割
      vim.cmd('enew')
    end
    
    new_win = vim.api.nvim_get_current_win()
  end)
  
  M._creating = false
  
  if not ok then
    vim.notify('Failed to create file window: ' .. tostring(err), vim.log.levels.ERROR)
    -- 元のウィンドウに戻る
    if vim.api.nvim_win_is_valid(original_win) then
      vim.api.nvim_set_current_win(original_win)
    end
    return nil
  end
  
  -- 新しいウィンドウが作成されたか確認
  if new_win == neotree_win or new_win == copilot_win or new_win == term_win then
    vim.notify('Failed to create new file window', vim.log.levels.ERROR)
    return nil
  end
  
  -- 新しいウィンドウがwinfixbufでないことを保証
  pcall(function() 
    vim.wo[new_win].winfixbuf = false 
    vim.wo[new_win].winfixwidth = false
    vim.wo[new_win].winfixheight = false
  end)
  
  return new_win
end

---ファイル編集用ウィンドウを取得または作成
---winfixbufでない通常ウィンドウを優先、なければwinfixbufでも通常バッファならunlockして再利用
---@return number|nil, boolean ウィンドウID（失敗時nil）, 新規作成されたか
function M.get_or_create_file_win()
  -- 作成中に再帰呼び出しされた場合は既存ウィンドウのみ返す（分割しない）
  if M._creating then
    local file_win = registry.find_file_window(false)
    return file_win, false
  end
  
  -- まず既存のファイルウィンドウを探す（winfixbuf=falseを優先）
  local file_win = registry.find_file_window(false)
  if file_win then
    return file_win, false
  end
  
  -- winfixbuf=trueでも通常バッファのウィンドウを探す
  local locked_win = registry.find_file_window(true)
  if locked_win then
    -- winfixbufをunlockして再利用
    layout.unlock_buffer(locked_win)
    pcall(function()
      vim.wo[locked_win].winfixwidth = false
      vim.wo[locked_win].winfixheight = false
    end)
    return locked_win, false
  end
  
  -- 見つからない場合は新規ウィンドウを1回だけ作成
  local new_win = create_new_file_window()
  if new_win then
    return new_win, true
  end
  
  -- 作成失敗
  return nil, false
end

---乗っ取ったバッファをファイルウィンドウに移動
---@param hijacker_buf number
---@return boolean 成功したか
move_hijacker_to_file_window = function(hijacker_buf)
  if not vim.api.nvim_buf_is_valid(hijacker_buf) then
    return false
  end
  
  -- ファイルウィンドウを取得または作成（統一されたロジックを使用）
  local file_win = M.get_or_create_file_win()
  
  if file_win and vim.api.nvim_win_is_valid(file_win) then
    layout.unlock_buffer(file_win)
    vim.api.nvim_win_set_buf(file_win, hijacker_buf)
    vim.api.nvim_set_current_win(file_win)
    return true
  end
  
  return false
end

---Copilot Chatペインの乗っ取りを修復
---@return boolean 修復が行われたか
function M.restore_copilot_chat()
  local hijacked, hijacker_buf = M.is_hijacked(state.PANE_TYPES.COPILOT_CHAT)
  if not hijacked then
    return false
  end
  
  local pane_state = state.get(state.PANE_TYPES.COPILOT_CHAT)
  local chat_win = pane_state.win
  local chat_buf = pane_state.buf
  
  -- 乗っ取ったバッファをファイルウィンドウに移動
  if hijacker_buf then
    move_hijacker_to_file_window(hijacker_buf)
  end
  
  -- Copilot Chatバッファを復元
  if chat_buf and vim.api.nvim_buf_is_valid(chat_buf) and
     chat_win and vim.api.nvim_win_is_valid(chat_win) then
    layout.unlock_buffer(chat_win)
    vim.api.nvim_win_set_buf(chat_win, chat_buf)
    layout.apply_constraint(chat_win, state.PANE_TYPES.COPILOT_CHAT)
  end
  
  return true
end

---Terminalペインの乗っ取りを修復
---@return boolean 修復が行われたか
function M.restore_terminal()
  local hijacked, hijacker_buf = M.is_hijacked(state.PANE_TYPES.TERMINAL)
  if not hijacked then
    return false
  end
  
  local pane_state = state.get(state.PANE_TYPES.TERMINAL)
  local term_win = pane_state.win
  
  -- 乗っ取ったバッファをファイルウィンドウに移動
  if hijacker_buf and term_win and term_win ~= registry.get_file_win() then
    move_hijacker_to_file_window(hijacker_buf)
  end
  
  return true
end

---NeoTreeペインの乗っ取りを修復
---@return boolean 修復が行われたか
function M.restore_neotree()
  local hijacked, hijacker_buf = M.is_hijacked(state.PANE_TYPES.NEOTREE)
  if not hijacked then
    return false
  end
  
  local pane_state = state.get(state.PANE_TYPES.NEOTREE)
  local neotree_win = pane_state.win
  
  -- 乗っ取ったバッファをファイルウィンドウに移動
  if hijacker_buf and neotree_win then
    move_hijacker_to_file_window(hijacker_buf)
  end
  
  return true
end

---全ペインの乗っ取りをチェックして修復
function M.restore_all()
  -- 修復中または作成中なら何もしない（再帰・ループ防止）
  if M._restoring or M._creating then
    return
  end
  M._restoring = true
  
  vim.schedule(function()
    pcall(function()
      M.restore_copilot_chat()
      M.restore_terminal()
      M.restore_neotree()
    end)
    M._restoring = false
  end)
end

---winfixbufウィンドウからバッファを安全に開く
---@param buf_or_path number|string
---@return boolean
function M.safe_open_buffer(buf_or_path)
  local current_win = vim.api.nvim_get_current_win()
  
  -- 現在のウィンドウがwinfixbufでなければ通常処理
  if not layout.is_winfixbuf(current_win) then
    local ok, err = pcall(function()
      if type(buf_or_path) == 'number' then
        vim.api.nvim_set_current_buf(buf_or_path)
      elseif type(buf_or_path) == 'string' and buf_or_path ~= '' then
        vim.cmd('edit ' .. vim.fn.fnameescape(buf_or_path))
      end
    end)
    if not ok then
      vim.notify('Failed to open buffer: ' .. tostring(err), vim.log.levels.ERROR)
      return false
    end
    return true
  end
  
  -- winfixbufウィンドウの場合、ファイルウィンドウに移動してから開く
  local target_win = M.get_or_create_file_win()
  if not target_win then
    vim.notify('Cannot open file: no editable window available', vim.log.levels.ERROR)
    return false
  end
  
  vim.api.nvim_set_current_win(target_win)
  
  local ok, err = pcall(function()
    if type(buf_or_path) == 'number' then
      if vim.api.nvim_buf_is_valid(buf_or_path) then
        vim.api.nvim_set_current_buf(buf_or_path)
      end
    elseif type(buf_or_path) == 'string' and buf_or_path ~= '' then
      vim.cmd('edit ' .. vim.fn.fnameescape(buf_or_path))
    end
  end)
  
  if not ok then
    vim.notify('Failed to open buffer: ' .. tostring(err), vim.log.levels.ERROR)
    return false
  end
  
  return true
end

---現在のウィンドウがwinfixbufまたは特殊ペインなら適切なウィンドウに移動
---@return number|nil
function M.ensure_editable_window()
  local current_win = vim.api.nvim_get_current_win()
  
  -- winfixbufか特殊ウィンドウなら移動
  if layout.is_winfixbuf(current_win) or registry.is_special_window(current_win) then
    local target_win = M.get_or_create_file_win()
    if target_win then
      vim.api.nvim_set_current_win(target_win)
      return target_win
    end
    vim.notify('Cannot find or create editable window', vim.log.levels.ERROR)
    return nil
  end
  return current_win
end

---ファイルを適切なウィンドウで開く
---@param filepath string|nil
---@return number|nil
function M.open_file_in_file_window(filepath)
  local target_win = registry.get_file_win()
  
  if not target_win then
    target_win = M.get_or_create_file_win()
  end
  
  if not target_win then
    vim.notify('Cannot find or create editable window', vim.log.levels.ERROR)
    return nil
  end
  
  vim.api.nvim_set_current_win(target_win)
  
  if filepath then
    local ok, err = pcall(function()
      vim.cmd('edit ' .. vim.fn.fnameescape(filepath))
    end)
    if not ok then
      vim.notify('Failed to open file: ' .. tostring(err), vim.log.levels.ERROR)
    end
  end
  
  return target_win
end

return M
