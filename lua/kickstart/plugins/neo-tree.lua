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
    },
    filesystem = {
      commands = {
        cd_to_node = function(state)
          local node = state.tree:get_node()
          if not node or not node.path then
            return
          end

          local target = node.path
          if vim.fn.isdirectory(target) == 0 then
            target = vim.fn.fnamemodify(target, ':h')
          end

          vim.cmd.cd(target)
          vim.notify('cwd: ' .. target)
        end,
        context_menu = function(state)
          local node = state.tree:get_node()
          if not node or not node.path then
            return
          end

          local target = node.path
          if vim.fn.isdirectory(target) == 0 then
            target = vim.fn.fnamemodify(target, ':h')
          end
          local ok_menu, Menu = pcall(require, 'nui.menu')
          local ok_event, event = pcall(require, 'nui.utils.autocmd')
          if not ok_menu or not ok_event then
            vim.notify('nui.menu not available', vim.log.levels.ERROR)
            return
          end

          local mouse = vim.fn.getmousepos()
          local popup_options = {
            position = { row = mouse.screenrow, col = mouse.screencol },
            relative = 'editor',
            size = { width = 30, height = 4 },
            border = {
              style = 'rounded',
              text = { top = 'Neo-tree' },
            },
          }

          local fs_commands = require('neo-tree.sources.filesystem.commands')
          local menu = Menu(popup_options, {
            lines = {
              Menu.item('Open', { action = function()
                fs_commands.open(state)
              end }),
              Menu.item('CD to this directory', { action = function()
                vim.cmd.cd(target)
                vim.notify('cwd: ' .. target)
              end }),
              Menu.separator(''),
              Menu.item('Cancel', { action = function() end }),
            },
            keymap = {
              focus_next = { 'j', '<Down>' },
              focus_prev = { 'k', '<Up>' },
              close = { '<Esc>', 'q' },
              submit = { '<CR>', '<LeftRelease>' },
            },
            on_submit = function(item)
              if item and item.action then
                item.action()
              end
            end,
          })

          menu:mount()
          menu:on(event.event.BufLeave, function()
            menu:unmount()
          end)
        end,
      },
      follow_current_file = {
        enabled = true, -- 現在のファイルを自動的に表示
      },
      window = {
        mappings = {
          ['<S-RightMouse>'] = 'context_menu',
          ['\\'] = 'close_window',
        },
      },
    },
  },
  -- Neovim起動時に自動的にNeo-treeを開く
  init = function()
    vim.api.nvim_create_autocmd('VimEnter', {
      callback = function()
        -- ディレクトリで開いた場合やファイル名なしで開いた場合のみ自動的に開く
        if vim.fn.argc() == 0 or vim.fn.isdirectory(vim.fn.argv(0)) == 1 then
          require('neo-tree.command').execute({ action = 'show' })
        end
      end,
    })

  end,
}
