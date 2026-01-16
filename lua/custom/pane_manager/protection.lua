-- ペイン乗っ取り防止・修復ロジック
-- バッファ乗っ取りの検出と修復を担当
-- 状態遷移の整合性とトランザクション対応

local state = require('custom.pane_manager.state')
local layout = require('custom.pane_manager.layout')
local registry = require('custom.pane_manager.registry')

local M = {}

-- 修復処理中フラグ（再帰防止）
M._restoring = false
-- ウィンドウ作成中フラグ（分割ループ防止）
M._creating = false
-- 分割済みフラグ（1回だけ分割を許可）
M._split_done = false
-- 修復スキップカウンタ（連続修復の抑制）
M._restore_skip_count = 0
-- 最後の修復時刻
M._last_restore_time = 0
-- 修復クールダウン（ms）
M._restore_cooldown = 50

---内部状態をリセット（テストやデバッグ用）
---@param force boolean|nil 強制的にリセット（処理中でもリセット）
function M.reset_state(force)
  if force or (not M._restoring and not M._creating) then
    M._split_done = false
    M._restore_skip_count = 0
    M._last_restore_time = 0
  end
end

---修復処理が実行可能かチェック
---@return boolean
local function can_restore()
  if M._restoring or M._creating then
    return false
  end
  
  -- クールダウン中は修復スキップ
  local now = vim.loop.now()
  if now - M._last_restore_time < M._restore_cooldown then
    M._restore_skip_count = M._restore_skip_count + 1
    -- 連続スキップが多すぎる場合は強制実行
    if M._restore_skip_count < 5 then
      return false
    end
  end
  
  return true
end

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

---編集可能ウィンドウを探す（No Name含む）
---@return number|nil 編集可能ウィンドウID、なければnil
local function find_editable_window()
  local neotree_win = registry.get_neotree_win()
  local copilot_win = registry.get_copilot_chat_win()
  local term_win = registry.get_terminal_win()
  
  for _, win in ipairs(vim.api.nvim_tabpage_list_wins(0)) do
    if vim.api.nvim_win_is_valid(win) then
      -- 特殊ペインは除外
      if win ~= neotree_win and win ~= copilot_win and win ~= term_win then
        local buf = vim.api.nvim_win_get_buf(win)
        if vim.api.nvim_buf_is_valid(buf) then
          local ft = vim.bo[buf].filetype
          local bt = vim.bo[buf].buftype
          -- 特殊filetype/buftypeは除外（ただしNo Name等の空バッファは許可）
          if not registry.is_special_filetype(ft) and (bt == '' or bt == 'acwrite') then
            -- winfixbufを解除して再利用可能にする
            pcall(function()
              vim.wo[win].winfixbuf = false
              vim.wo[win].winfixwidth = false
              vim.wo[win].winfixheight = false
            end)
            return win
          end
        end
      end
    end
  end
  
  return nil
end

---編集用ウィンドウが存在するかチェック（除外するウィンドウIDを指定可能）
---@param exclude_win number|nil 除外するウィンドウID（閉じようとしているウィンドウ）
---@return boolean
local function has_editable_window(exclude_win)
  local neotree_win = registry.get_neotree_win()
  local copilot_win = registry.get_copilot_chat_win()
  local term_win = registry.get_terminal_win()
  
  for _, win in ipairs(vim.api.nvim_tabpage_list_wins(0)) do
    -- 除外対象のウィンドウはスキップ
    if win ~= exclude_win and vim.api.nvim_win_is_valid(win) then
      -- 特殊ペインは除外
      if win ~= neotree_win and win ~= copilot_win and win ~= term_win then
        local buf = vim.api.nvim_win_get_buf(win)
        if vim.api.nvim_buf_is_valid(buf) then
          local ft = vim.bo[buf].filetype
          local bt = vim.bo[buf].buftype
          -- 特殊filetype/buftypeは除外（ただしNo Name等の空バッファは許可）
          if not registry.is_special_filetype(ft) and (bt == '' or bt == 'acwrite') then
            return true
          end
        end
      end
    end
  end
  
  return false
end

---閉じられたウィンドウが編集用ウィンドウだったかをバッファから判定
---@param buf number|nil バッファID
---@return boolean
local function was_editable_buffer(buf)
  if not buf or not vim.api.nvim_buf_is_valid(buf) then
    -- バッファが無効または不明な場合は、編集用ウィンドウだった可能性があるとみなす
    return true
  end
  
  local ft = vim.bo[buf].filetype
  local bt = vim.bo[buf].buftype
  
  -- 特殊なfiletype/buftypeは編集用ではない
  if registry.is_special_filetype(ft) then
    return false
  end
  if bt ~= '' and bt ~= 'acwrite' then
    return false
  end
  
  return true
end

---WinClosedイベントのセットアップ（編集用ウィンドウが全て閉じられたら_split_doneをリセット）
local function setup_winclosed_autocmd()
  vim.api.nvim_create_autocmd('WinClosed', {
    group = vim.api.nvim_create_augroup('ProtectionSplitReset', { clear = true }),
    callback = function(args)
      -- 処理中は無視（再帰防止）
      if M._creating or M._restoring then
        return
      end
      
      -- 分割していない場合はリセット不要
      if not M._split_done then
        return
      end
      
      -- 閉じられたウィンドウのIDを取得
      local closed_win = tonumber(args.match)
      if not closed_win then
        return
      end
      
      -- WinClosed発火時点でバッファ情報を取得（この時点ではまだ取得可能な場合がある）
      local closed_buf = nil
      pcall(function()
        closed_buf = vim.api.nvim_win_get_buf(closed_win)
      end)
      
      -- 閉じられたウィンドウが編集用でなければリセット不要
      if not was_editable_buffer(closed_buf) then
        return
      end
      
      -- vim.scheduleでウィンドウリストが確定した後にチェック
      -- この時点では closed_win は既にリストから除外されている
      vim.schedule(function()
        -- 処理中フラグを再チェック（schedule中に状態が変わる可能性）
        if M._creating or M._restoring then
          return
        end
        
        -- 編集用ウィンドウが残っていなければリセット
        -- exclude_win=nil: vim.schedule後はclosed_winは既に無効なので除外不要
        if not has_editable_window(nil) then
          M._split_done = false
        end
      end)
    end,
  })
end

-- autocmd をセットアップ
setup_winclosed_autocmd()

---編集ウィンドウがなければ_split_doneをリセット（テスト用、手動呼び出し用）
---@return boolean リセットされたか
function M.check_and_reset_split_done()
  if not M._split_done then
    return false
  end
  if M._creating or M._restoring then
    return false
  end
  if not has_editable_window(nil) then
    M._split_done = false
    return true
  end
  return false
end

---ファイル編集用ウィンドウを取得または作成
---既存の編集可能ウィンドウがあればそれを使い、なければ1回だけ分割で作成
---@return number|nil, boolean ウィンドウID（失敗時nil）, 新規作成されたか
function M.get_or_create_file_win()
  -- 作成中に再帰呼び出しされた場合は即座にnil
  if M._creating then
    return nil, false
  end
  
  -- まず既存の編集可能ウィンドウを探す
  local existing_win = find_editable_window()
  if existing_win then
    -- 既存ウィンドウがある場合、_split_doneの状態に関わらず使用可能
    return existing_win, false
  end
  
  -- 既存ウィンドウがなく、まだ分割していない場合のみ1回だけ分割
  if not M._split_done then
    M._creating = true
    -- _split_done を先にセット（分割開始を記録）
    M._split_done = true
    
    local new_win = nil
    local ok = pcall(function()
      -- 現在のウィンドウを保存
      local current_win = vim.api.nvim_get_current_win()
      
      -- vsplit + enew で新しいウィンドウを作成
      vim.cmd('vsplit')
      vim.cmd('enew')
      
      new_win = vim.api.nvim_get_current_win()
      
      -- 元のウィンドウに戻る
      vim.api.nvim_set_current_win(current_win)
    end)
    
    M._creating = false
    
    if ok and new_win and vim.api.nvim_win_is_valid(new_win) then
      return new_win, true
    else
      -- 分割失敗時は_split_doneをリセットして次回再試行可能に
      M._split_done = false
      return nil, false
    end
  end
  
  -- 分割済みの場合はnil（無限ループ防止）
  return nil, false
end

---乗っ取ったバッファをファイルウィンドウに移動（既存ウィンドウのみ、新規作成しない）
---@param hijacker_buf number
---@return boolean 成功したか
move_hijacker_to_file_window = function(hijacker_buf)
  if not vim.api.nvim_buf_is_valid(hijacker_buf) then
    return false
  end
  
  -- 既存のファイルウィンドウのみ使用（新規作成しない）
  local file_win = registry.find_file_window(true)
  
  if file_win and vim.api.nvim_win_is_valid(file_win) then
    -- winfixbufを一時的に解除してバッファを設定（E1513防止）
    if not layout.safe_set_buf(file_win, hijacker_buf) then
      return false
    end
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
  
  -- 乗っ取ったバッファをファイルウィンドウに移動（既存ウィンドウがある場合のみ）
  if hijacker_buf then
    local existing_file_win = registry.find_file_window(true)
    if existing_file_win then
      move_hijacker_to_file_window(hijacker_buf)
    end
  end
  
  -- Copilot Chatバッファを復元
  if chat_buf and vim.api.nvim_buf_is_valid(chat_buf) and
     chat_win and vim.api.nvim_win_is_valid(chat_win) then
    -- winfixbufを一時的に解除してバッファを設定（E1513防止）
    layout.safe_set_buf(chat_win, chat_buf)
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
---@param opts table|nil オプション（force: クールダウン無視, sync: 同期実行）
function M.restore_all(opts)
  opts = opts or {}
  
  -- 修復可能かチェック（forceなら無視）
  if not opts.force and not can_restore() then
    return
  end
  
  M._restoring = true
  M._last_restore_time = vim.loop.now()
  M._restore_skip_count = 0
  
  local do_restore = function()
    -- トランザクション開始（複数ペイン操作をアトミックに）
    state.begin_transaction()
    
    local ok, err = pcall(function()
      -- まず整合性チェック
      registry.validate_and_repair_all()
      
      -- 乗っ取り修復
      M.restore_copilot_chat()
      M.restore_terminal()
      M.restore_neotree()
      
      -- 全ペインのレイアウトを再計算（幅維持）
      layout.rebalance_all()
    end)
    
    if ok then
      state.commit_transaction()
    else
      state.rollback_transaction()
      vim.notify('Pane restore failed: ' .. tostring(err), vim.log.levels.DEBUG)
    end
    
    M._restoring = false
  end
  
  if opts.sync then
    do_restore()
  else
    vim.schedule(do_restore)
  end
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
  
  -- winfixbufを一時的に解除してバッファを設定（E1513防止）
  local was_winfixbuf = layout.is_winfixbuf(target_win)
  if was_winfixbuf then
    layout.unlock_buffer(target_win)
  end
  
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

---特殊ペインを安全に再作成
---既存のウィンドウ/バッファをクリーンアップしてから新規作成
---@param pane_type string
---@param create_fn function 新しいペインを作成する関数（win, bufを返す）
---@return number|nil, number|nil 新しいwin, buf
function M.safe_recreate_pane(pane_type, create_fn)
  if M._creating then
    return nil, nil
  end
  
  M._creating = true
  
  -- トランザクション開始
  state.begin_transaction()
  
  local new_win, new_buf = nil, nil
  local ok, err = pcall(function()
    -- 既存ペインをクリーンアップ
    local current = state.get(pane_type)
    if current then
      -- 古いウィンドウを閉じる（存在する場合）
      if current.win and vim.api.nvim_win_is_valid(current.win) then
        -- winfixbufを解除してから閉じる
        layout.unlock_buffer(current.win)
        pcall(vim.api.nvim_win_close, current.win, true)
      end
    end
    
    -- 状態をリセット
    state.reset_pane(pane_type)
    
    -- 新しいペインを作成
    new_win, new_buf = create_fn()
    
    -- 作成成功時は登録
    if new_win and vim.api.nvim_win_is_valid(new_win) then
      registry.register(pane_type, new_win, new_buf)
    end
  end)
  
  M._creating = false
  
  if ok then
    state.commit_transaction()
    return new_win, new_buf
  else
    state.rollback_transaction()
    vim.notify('Failed to recreate pane: ' .. tostring(err), vim.log.levels.ERROR)
    return nil, nil
  end
end

---ペインのウィンドウを閉じる（状態も更新）
---@param pane_type string
---@return boolean 成功したか
function M.close_pane(pane_type)
  local pane_state = state.get(pane_type)
  if not pane_state or not pane_state.win then
    return true -- 既に閉じている
  end
  
  local win = pane_state.win
  
  -- トランザクション開始
  state.begin_transaction()
  
  local ok = pcall(function()
    if vim.api.nvim_win_is_valid(win) then
      layout.unlock_buffer(win)
      vim.api.nvim_win_close(win, true)
    end
    registry.unregister(pane_type, { keep_buf = true })
  end)
  
  if ok then
    state.commit_transaction()
    return true
  else
    state.rollback_transaction()
    return false
  end
end

return M
