-- Copilot Chat プラグイン設定
-- 右側固定ペインでウィンドウレイアウト保護
-- 注意: メインの設定はinit.lua内に移動済み。このファイルは後方互換性のために残す

return {
  'CopilotC-Nvim/CopilotChat.nvim',
  dependencies = { 'zbirenbaum/copilot.lua', 'nvim-lua/plenary.nvim' },
  enabled = false,  -- init.luaで設定済みのため無効化
}

