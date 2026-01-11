-- yazi.nvim: Neovim で Yazi をフローティングウィンドウで使うためのプラグイン
-- https://github.com/mikavilpas/yazi.nvim

return {
  "mikavilpas/yazi.nvim",
  version = "*",
  dependencies = {
    { "nvim-lua/plenary.nvim", lazy = true },
  },
  lazy = false,
  keys = {
    { "\\", "<cmd>Yazi toggle<cr>", desc = "Yazi toggle", silent = true, mode = { "n", "v" } },
    { "<leader>-", "<cmd>Yazi<cr>", desc = "Yazi at current file", mode = { "n", "v" } },
    { "<leader>cw", "<cmd>Yazi cwd<cr>", desc = "Yazi at cwd" },
  },
  ---@type YaziConfig | {}
  opts = {
    -- 左側に常時表示したい要求に近づけるため、フローティングを左端に固定
    floating_window_scaling_factor = 1.0,
    yazi_floating_window_border = "rounded",
    keymaps = {
      show_help = "<f1>",
    },
    hooks = {
      -- ウィンドウ生成直前に位置・サイズを調整して左端に固定表示
      before_opening_window = function(winopts)
        winopts.relative = "editor"
        winopts.anchor = "NW"
        winopts.row = 0
        winopts.col = 0
        winopts.width = 30
        winopts.height = vim.o.lines - vim.o.cmdheight
      end,
    },
  },
  -- Neovim起動時に、ファイル未指定やディレクトリで起動した場合はYaziを開く
  init = function()
    vim.api.nvim_create_autocmd("VimEnter", {
      callback = function()
        if vim.fn.argc() == 0 or vim.fn.isdirectory(vim.fn.argv(0)) == 1 then
          vim.cmd("Yazi cwd")
        end
      end,
    })
  end,
}
