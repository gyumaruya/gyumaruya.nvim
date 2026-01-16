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
          -- ファイルを開く：必ずファイルウィンドウで開く
          ['<CR>'] = function(state)
            local node = state.tree:get_node()
            if not node or not node.path or node.type == 'message' then
              return
            end
            if node.type == 'directory' then
              require('neo-tree.sources.filesystem.commands').toggle_node(state)
              return
            end
            
            -- pane_managerを使ってファイルウィンドウを取得/作成
            local wm = require('custom.pane_manager')
            local target_win = wm.get_or_create_file_win()
            if not target_win then
              vim.notify('Cannot open file: no editable window available', vim.log.levels.ERROR)
              return
            end
            vim.api.nvim_set_current_win(target_win)
            local ok, err = pcall(function()
              vim.cmd('edit ' .. vim.fn.fnameescape(node.path))
            end)
            if not ok then
              vim.notify('Failed to open file: ' .. tostring(err), vim.log.levels.ERROR)
            end
          end,
          -- ダブルクリック時も同様
          ['<2-LeftMouse>'] = function(state)
            local node = state.tree:get_node()
            if not node or not node.path or node.type == 'message' then
              return
            end
            if node.type == 'directory' then
              require('neo-tree.sources.filesystem.commands').toggle_node(state)
              return
            end
            
            -- pane_managerを使ってファイルウィンドウを取得/作成
            local wm = require('custom.pane_manager')
            local target_win = wm.get_or_create_file_win()
            if not target_win then
              vim.notify('Cannot open file: no editable window available', vim.log.levels.ERROR)
              return
            end
            vim.api.nvim_set_current_win(target_win)
            local ok, err = pcall(function()
              vim.cmd('edit ' .. vim.fn.fnameescape(node.path))
            end)
            if not ok then
              vim.notify('Failed to open file: ' .. tostring(err), vim.log.levels.ERROR)
            end
          end,
          ['\\'] = 'close_window',
        },
      },
    },
  },
  config = function(_, opts)
    require('neo-tree').setup(opts)
    
    -- neo-treeウィンドウのサイズを常に固定
    vim.api.nvim_create_autocmd('FileType', {
      pattern = 'neo-tree',
      callback = function()
        local win = vim.api.nvim_get_current_win()
        vim.wo[win].winfixwidth = true
        vim.wo[win].winfixheight = true
        pcall(function() vim.wo[win].winfixbuf = true end)
        vim.api.nvim_win_set_width(win, 30)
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
