-- Copilot Chat プラグイン設定
-- 右側固定ペインでウィンドウレイアウト保護

return {
  'CopilotC-Nvim/CopilotChat.nvim',
  dependencies = { 'zbirenbaum/copilot.lua', 'nvim-lua/plenary.nvim' },
  lazy = false,  -- 即座に読み込み（初期表示を保証）
  opts = {
    window = {
      layout = 'vertical',
      width = 50,
      position = 'right',
      relative = 'editor',
    },
  },
  config = function(_, opts)
    local chat = require('CopilotChat')
    chat.setup(opts)

    -- Copilot Chat ウィンドウが閉じられないようにする
    vim.api.nvim_create_autocmd('FileType', {
      pattern = 'copilot-chat',
      once = false,
      callback = function(ev)
        local buf = ev.buf
        local win = vim.fn.bufwinid(buf)
        if win > 0 then
          vim.api.nvim_win_set_option(win, 'winfixwidth', true)
          vim.api.nvim_win_set_option(win, 'winfixheight', true)
          
          vim.keymap.set('n', 'q', function()
            chat.toggle()
          end, { buffer = buf, silent = true, desc = 'Close Copilot Chat' })
        end
      end,
    })

    -- BufEnter: Copilot Chat ペイン内でのバッファ変更を防止
    vim.api.nvim_create_autocmd('BufEnter', {
      group = vim.api.nvim_create_augroup('copilot-chat-protect', { clear = true }),
      callback = function()
        local current_win = vim.api.nvim_get_current_win()
        local current_buf = vim.api.nvim_win_get_buf(current_win)
        
        if not vim.api.nvim_buf_is_valid(current_buf) then
          return
        end

        local ft = vim.api.nvim_buf_get_option(current_buf, 'filetype')
        
        -- 現在のウィンドウが copilot-chat ウィンドウの場合、前のウィンドウへ移動
        if ft == 'copilot-chat' then
          for _, win in ipairs(vim.api.nvim_list_wins()) do
            if win ~= current_win then
              local buf = vim.api.nvim_win_get_buf(win)
              if vim.api.nvim_buf_is_valid(buf) then
                local win_ft = vim.api.nvim_buf_get_option(buf, 'filetype')
                if win_ft ~= 'copilot-chat' then
                  vim.api.nvim_set_current_win(win)
                  return
                end
              end
            end
          end
        end
      end,
    })

    -- キーマップ
    vim.keymap.set('n', '<leader>co', function()
      chat.toggle()
    end, { desc = 'Copilot Chatを開閉' })

    vim.keymap.set('n', '<leader>cB', function()
      chat.ask('このバッファについて説明', {
        selection = require('CopilotChat.select').buffer,
      })
    end, { desc = 'Copilot Chat: 現バッファを質問' })

    vim.keymap.set('v', '<leader>cv', function()
      chat.ask('この選択について説明', {
        selection = require('CopilotChat.select').visual,
      })
    end, { desc = 'Copilot Chat: 選択範囲を質問' })

    -- Telescope と連携
    vim.keymap.set('n', '<leader>cb', function()
      local pickers = require('telescope.pickers')
      local finders = require('telescope.finders')
      local conf = require('telescope.config').values
      local actions = require('telescope.actions')
      local action_state = require('telescope.actions.state')

      local bufs = vim.fn.getbufinfo({ buflisted = 1 })
      pickers.new({}, {
        prompt_title = 'Copilot Chat: バッファ選択',
        finder = finders.new_table {
          results = bufs,
          entry_maker = function(buf)
            local name = buf.name ~= '' and vim.fn.fnamemodify(buf.name, ':t') or '[No Name]'
            return {
              value = buf.bufnr,
              display = name,
              ordinal = name .. ' ' .. buf.bufnr,
            }
          end,
        },
        sorter = conf.generic_sorter({}),
        attach_mappings = function(prompt_bufnr, _)
          actions.select_default:replace(function()
            actions.close(prompt_bufnr)
            local entry = action_state.get_selected_entry()
            if entry and entry.value then
              local bufnr = entry.value
              
              local found_win = nil
              for _, win in ipairs(vim.api.nvim_list_wins()) do
                local buf = vim.api.nvim_win_get_buf(win)
                if vim.api.nvim_buf_is_valid(buf) then
                  local ft = vim.api.nvim_buf_get_option(buf, 'filetype')
                  if ft ~= 'copilot-chat' then
                    found_win = win
                    break
                  end
                end
              end
              
              if found_win then
                vim.api.nvim_set_current_win(found_win)
              end
              
              local lines = vim.api.nvim_buf_get_lines(bufnr, 0, -1, false)
              local content = table.concat(lines, '\n')
              local bufname = vim.fn.fnamemodify(vim.api.nvim_buf_get_name(bufnr), ':t')
              local prompt = string.format('ファイル `%s` について説明:\n\n```\n%s\n```', bufname, content)
              
              vim.schedule(function()
                chat.ask(prompt)
              end)
            end
          end)
          return true
        end,
      }):find()
    end, { desc = 'Copilot Chat: バッファ選択→質問' })
  end,
  init = function()
    -- VimEnter 後に自動オープン
    vim.api.nvim_create_autocmd('VimEnter', {
      once = true,
      callback = function()
        if vim.g.copilot_chat_autostart ~= false then
          vim.schedule(function()
            local chat = require('CopilotChat')
            pcall(chat.open)
            -- 前のウィンドウへ
            for _, win in ipairs(vim.api.nvim_list_wins()) do
              local buf = vim.api.nvim_win_get_buf(win)
              if vim.api.nvim_buf_is_valid(buf) then
                local ft = vim.api.nvim_buf_get_option(buf, 'filetype')
                if ft ~= 'copilot-chat' then
                  vim.api.nvim_set_current_win(win)
                  break
                end
              end
            end
          end)
        end
      end,
    })
  end,
}

