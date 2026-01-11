-- Terminal ペイン内での :edit を別ウィンドウで開くようにリダイレクト
-- Terminal の winfixbuf 設定により Terminal ペイン内では直接編集できないため

local function setup_terminal_smart_edit()
  local group = vim.api.nvim_create_augroup('TerminalSmartEdit', { clear = true })
  
  -- TermOpen 時に Terminal ペイン内でのコマンド処理をセットアップ
  vim.api.nvim_create_autocmd('TermOpen', {
    group = group,
    callback = function()
      -- Terminal ペイン用カスタムコマンド
      vim.api.nvim_buf_create_user_command(0, 'Edit', function(opts)
        -- 別ウィンドウ（前のウィンドウ）に移動
        vim.cmd('wincmd p')
        -- ファイルを開く
        vim.cmd('edit ' .. table.concat(opts.fargs, ' '))
      end, { nargs = '+' })
      
      -- :edit を :Edit にマップ（簡易版）
      vim.keymap.set('t', '<leader>e', function()
        -- Prompt をユーザーに表示するなど処理
      end, { buffer = true, silent = true })
    end,
  })
end

setup_terminal_smart_edit()

