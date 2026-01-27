-- Neovim内Terminal で nvim を既存セッションで開くラッパー
-- ~/.config/nvim/init.lua で以下を呼び出す:
-- require('custom.nvim_here_wrapper')

local function setup()
  -- nvim コマンドをLuaで横取り
  local function nvim_here(args)
    -- $NVIM が未設定ならシステムのnvimを実行
    if os.getenv('NVIM') == nil or os.getenv('NVIM') == '' then
      os.execute('nvim ' .. table.concat(args, ' '))
      return
    end

    -- $NVIM が設定されている = Neovim内Terminal
    local path = args[1] or '.'
    local is_dir = vim.fn.isdirectory(path) == 1

    if is_dir then
      -- ディレクトリなら :cd
      local abs_path = vim.fn.fnamemodify(path, ':p')
      vim.fn.system({
        'nvr',
        '--servername', os.getenv('NVIM'),
        '--remote-send',
        ":cd " .. abs_path .. "<CR>"
      })
    else
      -- ファイルなら nvr が :edit を実行
      vim.fn.system({
        'nvr',
        '--servername', os.getenv('NVIM'),
        path
      })
    end
  end

  return {
    nvim_here = nvim_here
  }
end

return setup()
