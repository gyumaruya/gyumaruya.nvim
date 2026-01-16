-- ペイン登録・検索
-- ペインの登録、検索、識別を担当
-- 状態一貫性チェックと整合性保証を強化

local state = require('custom.pane_manager.state')
local layout = require('custom.pane_manager.layout')

local M = {}

-- キャッシュ（パフォーマンス最適化）
local _cache = {
  file_window = nil,
  file_window_version = -1,
}

---バッファからペインタイプを識別
---@param buf number
---@return string|nil
function M.identify_pane_type(buf)
  if not vim.api.nvim_buf_is_valid(buf) then
    return nil
  end
  
  local ft = vim.bo[buf].filetype
  local bt = vim.bo[buf].buftype
  
  -- filetypeで識別
  local pane_type = state.FILETYPE_TO_PANE[ft]
  if pane_type then
    return pane_type
  end
  
  -- buftypeで識別（terminalは特別処理）
  if bt == 'terminal' then
    -- Copilot CLIターミナルは除外
    if vim.b[buf].copilot_cli then
      return nil
    end
    return state.PANE_TYPES.TERMINAL
  end
  
  -- 通常バッファならファイルペイン
  if bt == '' and not M.is_special_filetype(ft) then
    return state.PANE_TYPES.FILE
  end
  
  return nil
end

---特殊filetypeかどうか
---@param ft string
---@return boolean
function M.is_special_filetype(ft)
  for _, special in ipairs(state.SPECIAL_FILETYPES) do
    if ft == special then
      return true
    end
  end
  return false
end

---特殊buftypeかどうか
---@param bt string
---@return boolean
function M.is_special_buftype(bt)
  for _, special in ipairs(state.SPECIAL_BUFTYPES) do
    if bt == special then
      return true
    end
  end
  return false
end

---ウィンドウが特殊ペインかどうか
---@param win number
---@return boolean
function M.is_special_window(win)
  if not vim.api.nvim_win_is_valid(win) then
    return true
  end
  local buf = vim.api.nvim_win_get_buf(win)
  if not vim.api.nvim_buf_is_valid(buf) then
    return true
  end
  local ft = vim.bo[buf].filetype
  local bt = vim.bo[buf].buftype
  
  return M.is_special_filetype(ft) or M.is_special_buftype(bt)
end

---ウィンドウがファイル編集用かどうか
---winfixbuf=falseかつ特殊ペインでないウィンドウを探す
---@param win number
---@return boolean
function M.is_file_window(win)
  if not vim.api.nvim_win_is_valid(win) then
    return false
  end
  
  -- winfixbufが設定されているウィンドウは除外
  if layout.is_winfixbuf(win) then
    return false
  end
  
  local buf = vim.api.nvim_win_get_buf(win)
  if not vim.api.nvim_buf_is_valid(buf) then
    return false
  end
  
  -- 特殊filetype/buftypeは除外
  local ft = vim.bo[buf].filetype
  local bt = vim.bo[buf].buftype
  
  if M.is_special_filetype(ft) then
    return false
  end
  
  -- terminal, nofile, prompt等は除外
  if bt == 'terminal' or bt == 'nofile' or bt == 'prompt' then
    return false
  end
  
  -- それ以外は編集可能ウィンドウ
  return true
end

---ペインタイプでウィンドウを検索
---@param pane_type string
---@return number|nil
function M.find_window(pane_type)
  -- まず状態テーブルから取得
  local pane_state = state.get(pane_type)
  if pane_state and pane_state.win and vim.api.nvim_win_is_valid(pane_state.win) then
    return pane_state.win
  end
  
  -- 状態テーブルになければ検索
  for _, win in ipairs(vim.api.nvim_tabpage_list_wins(0)) do
    local buf = vim.api.nvim_win_get_buf(win)
    local found_type = M.identify_pane_type(buf)
    if found_type == pane_type then
      return win
    end
  end
  
  return nil
end

---ファイル編集用ウィンドウを取得（中央の通常編集ペインを優先）
---winfixbuf=falseを優先し、なければwinfixbuf=trueでも通常バッファならunlock可能として返す
---@param include_winfixbuf boolean|nil winfixbuf=trueのウィンドウも候補に含めるか（default: false）
---@return number|nil
function M.find_file_window(include_winfixbuf)
  local candidates_unlocked = {}  -- winfixbuf=false
  local candidates_locked = {}    -- winfixbuf=true but normal buffer
  local neotree_win = M.get_neotree_win()
  local copilot_win = M.get_copilot_chat_win()
  local term_win = M.get_terminal_win()
  
  for _, win in ipairs(vim.api.nvim_tabpage_list_wins(0)) do
    repeat
      if not vim.api.nvim_win_is_valid(win) then
        break
      end
      
      -- 特殊ペイン自身のみ除外（同じ列や右側のウィンドウは除外しない）
      if win == neotree_win or win == copilot_win or win == term_win then
        break
      end
      
      local buf = vim.api.nvim_win_get_buf(win)
      if not vim.api.nvim_buf_is_valid(buf) then
        break
      end
      
      local ft = vim.bo[buf].filetype
      local bt = vim.bo[buf].buftype
      
      -- 特殊filetypeは除外
      if M.is_special_filetype(ft) then
        break
      end
      
      -- terminal, nofile, prompt, nowrite等は除外
      if bt ~= '' and bt ~= 'acwrite' then
        break
      end
      
      -- winfixbufの状態で分類
      if layout.is_winfixbuf(win) then
        table.insert(candidates_locked, win)
      else
        table.insert(candidates_unlocked, win)
      end
    until true
  end
  
  -- winfixbuf=falseを優先
  if candidates_unlocked[1] then
    return candidates_unlocked[1]
  end
  
  -- include_winfixbufがtrueなら、winfixbuf=trueでも返す（呼び出し側でunlockする）
  if include_winfixbuf and candidates_locked[1] then
    return candidates_locked[1]
  end
  
  return nil
end

---ペインを登録（状態テーブルを更新）
---@param pane_type string
---@param win number
---@param buf number|nil
---@param opts table|nil オプション（skip_constraint: 制約適用をスキップ）
function M.register(pane_type, win, buf, opts)
  opts = opts or {}
  
  if not vim.api.nvim_win_is_valid(win) then
    return false
  end
  
  buf = buf or vim.api.nvim_win_get_buf(win)
  
  -- 既存の状態と比較して本当に変更が必要か確認
  local current = state.get(pane_type)
  if current and current.win == win and current.buf == buf and current.visible then
    -- 既に同じ状態なら制約だけ再適用
    if not opts.skip_constraint then
      layout.apply_constraint(win, pane_type)
    end
    return true
  end
  
  -- 古いウィンドウがあれば先にクリーンアップ
  if current and current.win and current.win ~= win then
    if vim.api.nvim_win_is_valid(current.win) then
      -- 古いウィンドウのロックを解除
      layout.unlock_buffer(current.win)
    end
  end
  
  state.update(pane_type, {
    win = win,
    buf = buf,
    visible = true,
    locked = true,
    last_valid_at = vim.loop.now(),
  })
  
  -- レイアウト制約を適用
  if not opts.skip_constraint then
    layout.apply_constraint(win, pane_type)
  end
  
  -- 新しいペインが追加されたら全ペインのレイアウトを再計算
  -- （既存ペインの幅を維持するため、vim.scheduleで遅延実行）
  vim.schedule(function()
    layout.rebalance_all()
  end)
  
  -- キャッシュ無効化
  _cache.file_window_version = -1
  
  return true
end

---ペインを解除（状態テーブルから削除）
---@param pane_type string
---@param opts table|nil オプション（keep_buf: バッファ情報を保持）
function M.unregister(pane_type, opts)
  opts = opts or {}
  
  local current = state.get(pane_type)
  if current and current.win and vim.api.nvim_win_is_valid(current.win) then
    layout.unlock_buffer(current.win)
  end
  
  local updates = {
    win = nil,
    visible = false,
    locked = false,
  }
  
  -- keep_bufがfalseならバッファもクリア
  if not opts.keep_buf then
    updates.buf = nil
  end
  
  state.update(pane_type, updates)
  
  -- キャッシュ無効化
  _cache.file_window_version = -1
end

---ペインの状態を検証（win/bufの整合性チェック）
---@param pane_type string
---@return boolean, string|nil 有効かどうか、無効な場合の理由
function M.validate_pane(pane_type)
  local pane_state = state.get(pane_type)
  if not pane_state then
    return false, 'unknown pane type'
  end
  
  -- visible=trueなのにwinがない
  if pane_state.visible and not pane_state.win then
    return false, 'visible but no window'
  end
  
  -- winがあるが無効
  if pane_state.win and not vim.api.nvim_win_is_valid(pane_state.win) then
    return false, 'invalid window'
  end
  
  -- bufがあるが無効
  if pane_state.buf and not vim.api.nvim_buf_is_valid(pane_state.buf) then
    return false, 'invalid buffer'
  end
  
  -- winとbufの対応チェック
  if pane_state.win and vim.api.nvim_win_is_valid(pane_state.win) then
    local actual_buf = vim.api.nvim_win_get_buf(pane_state.win)
    if pane_state.buf and pane_state.buf ~= actual_buf then
      -- 特殊ペインでバッファが異なる場合は乗っ取りの可能性
      local actual_type = M.identify_pane_type(actual_buf)
      if actual_type ~= pane_type then
        return false, 'buffer mismatch (possible hijack)'
      end
    end
  end
  
  return true, nil
end

---全ペインの整合性を検証して修復
---@return table 修復結果
function M.validate_and_repair_all()
  local results = {}
  
  for _, pane_type in pairs(state.PANE_TYPES) do
    local valid, reason = M.validate_pane(pane_type)
    results[pane_type] = { valid = valid, reason = reason }
    
    if not valid then
      -- 自動修復: 無効なwin/bufをクリア
      local pane_state = state.get(pane_type)
      if pane_state then
        if pane_state.win and not vim.api.nvim_win_is_valid(pane_state.win) then
          state.update(pane_type, { win = nil, visible = false })
        end
        if pane_state.buf and not vim.api.nvim_buf_is_valid(pane_state.buf) then
          state.update(pane_type, { buf = nil })
        end
      end
    end
  end
  
  return results
end

---NeoTreeウィンドウを取得
---@return number|nil
function M.get_neotree_win()
  return M.find_window(state.PANE_TYPES.NEOTREE)
end

---Copilot Chatウィンドウを取得
---@return number|nil
function M.get_copilot_chat_win()
  return M.find_window(state.PANE_TYPES.COPILOT_CHAT)
end

---Terminalウィンドウを取得
---@return number|nil
function M.get_terminal_win()
  return M.find_window(state.PANE_TYPES.TERMINAL)
end

---ファイルウィンドウを取得（キャッシュ付き）
---@return number|nil
function M.get_file_win()
  -- キャッシュが有効ならそれを返す
  local current_version = state.get_global_version()
  if _cache.file_window_version == current_version and _cache.file_window then
    if vim.api.nvim_win_is_valid(_cache.file_window) then
      return _cache.file_window
    end
  end
  
  -- 再検索
  local win = M.find_file_window()
  
  -- キャッシュ更新
  _cache.file_window = win
  _cache.file_window_version = current_version
  
  return win
end

---キャッシュをクリア
function M.clear_cache()
  _cache.file_window = nil
  _cache.file_window_version = -1
end

return M
