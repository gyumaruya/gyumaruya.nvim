-- Neo-tree is a Neovim plugin to browse the file system
-- https://github.com/nvim-neo-tree/neo-tree.nvim

return {
  'nvim-neo-tree/neo-tree.nvim',
  version = '*',
  dependencies = {
    'nvim-lua/plenary.nvim',
    'nvim-tree/nvim-web-devicons', -- not strictly required, but recommended
    'MunifTanjim/nui.nvim',
  },
  lazy = false,
  keys = {
    { '\\', ':Neotree toggle<CR>', desc = 'NeoTree toggle', silent = true },
  },
  opts = {
    close_if_last_window = false, -- 最後のウィンドウでも閉じない
    popup_border_style = 'rounded',
    enable_git_status = true,
    enable_diagnostics = true,
    window = {
      position = 'left',
      width = 30,
      mapping_options = {
        noremap = true,
        nowait = true,
      },
    },
    filesystem = {
      follow_current_file = {
        enabled = true, -- 現在のファイルを自動的に表示
      },
      window = {
        mappings = {
          ['<CR>'] = function(state)
            local node = state.tree:get_node()
            if not node or not node.path or node.type == 'message' then
              return
            end

            local function is_file_window(win)
              local buf = vim.api.nvim_win_get_buf(win)
              if not vim.api.nvim_buf_is_valid(buf) then
                return false
              end
              local ft = vim.api.nvim_buf_get_option(buf, 'filetype')
              local bt = vim.api.nvim_buf_get_option(buf, 'buftype')
              local ok, is_cli = pcall(vim.api.nvim_win_get_var, win, 'copilot_cli_window')
              return ft ~= 'copilot-chat' and ft ~= 'neo-tree' and bt == '' and not (ok and is_cli)
            end

            local target_win = nil
            for _, w in ipairs(vim.api.nvim_tabpage_list_wins(0)) do
              if is_file_window(w) then
                target_win = w
                break
              end
            end
            if not target_win and vim.g.copilot_cli_win then
              target_win = vim.g.copilot_cli_win
            end

            if target_win then
              vim.api.nvim_set_current_win(target_win)
            end

            require('neo-tree.sources.filesystem.commands').open(state)
          end,
          -- ダブルクリック時、実ファイルがある場合のみ開く。Copilot Chat/Neo-tree以外のウィンドウへフォーカスを移してから開く
          ['<2-LeftMouse>'] = function(state)
            local node = state.tree:get_node()
            if not node or not node.path or node.type == 'message' then
              return
            end

            -- Copilot Chat や Neo-tree 以外のウィンドウを選んでおく
            local function is_file_window(win)
              local buf = vim.api.nvim_win_get_buf(win)
              if not vim.api.nvim_buf_is_valid(buf) then
                return false
              end
              local ft = vim.api.nvim_buf_get_option(buf, 'filetype')
              local bt = vim.api.nvim_buf_get_option(buf, 'buftype')
              local ok, is_cli = pcall(vim.api.nvim_win_get_var, win, 'copilot_cli_window')
              return ft ~= 'copilot-chat' and ft ~= 'neo-tree' and bt == '' and not (ok and is_cli)
            end

            local target_win = nil
            for _, w in ipairs(vim.api.nvim_tabpage_list_wins(0)) do
              if is_file_window(w) then
                target_win = w
                break
              end
            end
            if not target_win and vim.g.copilot_cli_win then
              target_win = vim.g.copilot_cli_win
            end
            if target_win then
              vim.api.nvim_set_current_win(target_win)
            end

            require('neo-tree.sources.filesystem.commands').open(state)
          end,
          ['\\'] = 'close_window',
        },
      },
    },
  },
config = function(_, opts)
    require('neo-tree').setup(opts)
    
    -- neo-treeウィンドウのサイズを常に固定
    vim.api.nvim_create_autocmd({ 'BufEnter', 'WinEnter' }, {
      callback = function()
        local winid = vim.api.nvim_get_current_win()
        local bufnr = vim.api.nvim_win_get_buf(winid)
        if vim.api.nvim_buf_is_valid(bufnr) then
          local ft = vim.api.nvim_buf_get_option(bufnr, 'filetype')
          if ft == 'neo-tree' then
            vim.api.nvim_win_set_width(winid, 30)
          end
        end
      end,
    })
  end,
  -- Neovim起動時に自動的にNeo-treeを開く
  init = function()
    vim.api.nvim_create_autocmd('VimEnter', {
      callback = function()
        -- 少し遅延させて他のプラグインの初期化を待つ
        vim.defer_fn(function()
          -- ディレクトリで開いた場合やファイル名なしで開いた場合のみ自動的に開く
          if vim.fn.argc() == 0 or vim.fn.isdirectory(vim.fn.argv(0)) == 1 then
            require('neo-tree.command').execute({ action = 'show' })
          end
        end, 10)
      end,
    })
  end,
}
