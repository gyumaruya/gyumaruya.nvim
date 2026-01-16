--[[

=====================================================================
==================== 続ける前にこれを読んでください ====================
=====================================================================
========                                    .-----.          ========
========         .----------------------.   | === |          ========
========         |.-""""""""""""""""""-.|   |-----|          ========
========         ||                    ||   | === |          ========
========         ||   KICKSTART.NVIM   ||   |-----|          ========
========         ||                    ||   | === |          ========
========         ||                    ||   |-----|          ========
========         ||:Tutor              ||   |:::::|          ========
========         |'-..................-'|   |____o|          ========
========         `"")----------------(""`   ___________      ========
========        /::::::::::|  |::::::::::\  \ no mouse \     ========
========       /:::========|  |==hjkl==:::\  \ required \    ========
========      '""""""""""""'  '""""""""""""'  '""""""""""'   ========
========                                                     ========
=====================================================================
=====================================================================

Kickstartとは？

  Kickstart.nvim はディストリビューションでは*ありません*。

  Kickstart.nvim は、あなた自身の設定の出発点です。
    目標は、コードを上から下まで1行ずつ読んで、設定が何をしているかを理解し、
    自分のニーズに合わせて修正できるようになることです。

    それができたら、探索、設定、調整を始めて、Neovimを自分のものにしましょう！
    しばらくKickstartをそのまま使い続けるか、すぐにモジュール化するかは
    あなた次第です！

    Luaについて何も知らない場合は、ガイドを読むことをお勧めします。
    例えば以下のガイドは10〜15分で読めます：
      - https://learnxinyminutes.com/docs/lua/

    Luaについて少し理解したら、Neovim が Lua をどう統合しているかの
    リファレンスとして `:help lua-guide` を使えます。
    - :help lua-guide
    - (HTML版): https://neovim.io/doc/user/lua-guide.html

Kickstart ガイド:

  TODO: 最初にすべきことは、Neovim で `:Tutor` コマンドを実行することです。

    これが何を意味するかわからない場合は、以下のように入力してください：
      - <escape key>
      - :
      - Tutor
      - <enter key>

    (Neovimの基本をすでに知っている場合は、このステップをスキップできます。)

  それが完了したら、このinit.luaの残りの部分を**読みながら**作業を続けてください。

  次に、`:help` を実行して**読んでください**。
    これにより、組み込みヘルプドキュメントの読み方、ナビゲート方法、
    検索方法に関する基本情報を含むヘルプウィンドウが開きます。

    これは、行き詰まったり混乱したりしたときに最初に見るべき場所です。
    これは私のお気に入りのNeovim機能の1つです。

    最も重要なことは、「<space>sh」というキーマップで[h]elp ドキュメントを
    [s]earchできることです。正確に何を探しているかわからないときに非常に便利です。

  このinit.lua全体に `:help X` というコメントを残してあります。
    これらは、関連する設定、プラグイン、またはKickstartで使用される
    Neovim機能に関する詳細情報をどこで見つけるかのヒントです。

   注意: このような行を探してください

    ファイル全体にわたって、あなた（読者）が何が起こっているかを理解するのを
    助けるためのものです。何をしているかわかったら削除しても構いませんが、
    Neovim設定でいくつかの異なる構造に初めて遭遇したときのガイドとして
    役立つはずです。

kickstartのインストール中にエラーが発生した場合は、`:checkhealth` を実行してください。

あなたのNeovimの旅を楽しんでください。
- TJ

P.S. これも完了したら削除できます。今やこれはあなたの設定です！ :)
--]]

-- リーダーキーを <space> に設定
-- 参照: `:help mapleader`
--  注意: プラグインがロードされる前に設定する必要があります（そうしないと間違ったリーダーキーが使われます）
vim.g.mapleader = ' '
vim.g.maplocalleader = ' '

-- ターミナルでNerd Fontをインストールして選択している場合はtrueに設定
vim.g.have_nerd_font = true

-- [[ オプション設定 ]]
-- 参照: `:help vim.o`
-- 注意: これらのオプションは好きなように変更できます！
--  その他のオプションについては `:help option-list` を参照してください

-- 行番号をデフォルトで表示
vim.o.number = true
-- 相対行番号を追加することもできます。ジャンプに役立ちます。
--  気に入るか試してみてください！
-- vim.o.relativenumber = true

-- マウスモードを有効化（例：分割のリサイズなどに便利）
vim.o.mouse = 'a'

-- スクロール設定（マウスホイール時のスクロール行数）
vim.o.scroll = 1 -- 1行ずつスクロール（最も滑らか）
vim.o.scrolloff = 10

-- 画面フリッカー対策
vim.o.lazyredraw = true -- 実行中のマクロの再描画を遅延
vim.o.synmaxcol = 200 -- シンタックスハイライトの最大列数（長い行でのスローダウン防止）
vim.o.updatetime = 100 -- キャッシュ更新間隔
-- マウスホイールで1行ずつスクロール（最も滑らか）
vim.keymap.set('n', '<ScrollWheelUp>', '<C-y>', { noremap = true })
vim.keymap.set('n', '<ScrollWheelDown>', '<C-e>', { noremap = true })
vim.keymap.set('v', '<ScrollWheelUp>', '<C-y>', { noremap = true })
vim.keymap.set('v', '<ScrollWheelDown>', '<C-e>', { noremap = true })
vim.keymap.set('i', '<ScrollWheelUp>', '<C-o><C-y>', { noremap = true })
vim.keymap.set('i', '<ScrollWheelDown>', '<C-o><C-e>', { noremap = true })

-- スクロール時の更新頻度を上げる
-- vim.o.updatetime = 100

-- OSとNeovim間でクリップボードを同期
--  `UiEnter`の後に設定をスケジュールします（起動時間が増加する可能性があるため）
--  OSのクリップボードを独立させたい場合はこのオプションを削除してください
--  参照: `:help 'clipboard'`
vim.schedule(function()
  vim.o.clipboard = 'unnamedplus'
end)

-- 折り返しインデントを有効化
vim.o.breakindent = true

-- アンドゥ履歴を保存
vim.o.undofile = true

-- 検索語に\Cまたは1つ以上の大文字が含まれていない限り、大文字小文字を区別しない
vim.o.ignorecase = true
vim.o.smartcase = true

-- サインカラムをデフォルトで表示
vim.o.signcolumn = 'yes'

-- 更新時間を短縮
vim.o.updatetime = 250

-- マップされたシーケンスの待機時間を短縮
vim.o.timeoutlen = 300

-- 新しい分割の開き方を設定
vim.o.splitright = true
vim.o.splitbelow = true

-- エディタで特定の空白文字を表示する方法を設定
--  参照: `:help 'list'`
--  および `:help 'listchars'`
--
--  listcharsは `vim.o` ではなく `vim.opt` を使って設定されています
--  `vim.o` に非常に似ていますが、テーブルと便利にやり取りするためのインターフェイスを提供します
--   参照: `:help lua-options`
--   および `:help lua-options-guide`
vim.o.list = true
vim.opt.listchars = { tab = '» ', trail = '·', nbsp = '␣' }

-- 入力しながらライブで置換をプレビュー
vim.o.inccommand = 'split'

-- カーソルがある行を表示
vim.o.cursorline = true

-- カーソルの上下に保持する最小画面行数
vim.o.scrolloff = 10

-- バッファに未保存の変更があるために失敗する操作（`:q` など）を実行しようとした場合、
-- 現在のファイルを保存するかどうかを尋ねるダイアログを表示
-- 参照: `:help 'confirm'`
vim.o.confirm = true

-- [[ グローバルなクローズボタン（右上） ]]
-- winbarに全体を閉じるボタンを設定
vim.api.nvim_create_autocmd('BufEnter', {
  pattern = '*',
  callback = function()
    -- 特殊バッファ、popup、telescope は除外
    local ft = vim.bo.filetype
    local buftype = vim.bo.buftype
    if ft == 'neo-tree' or ft == 'TelescopePrompt' or ft == 'lazy' or ft == 'mason' or ft == 'help' 
       or ft == 'toggleterm' or ft == 'lazygit' or buftype == 'nofile' or buftype == 'nowrite' then
      return
    end
    
    local close_icon = vim.g.have_nerd_font and '󰅙' or '✕'
    -- パディングを追加してボタンを大きく、少し左側に配置
    vim.wo.winbar = '%=%#ErrorMsg#%' .. vim.fn.line('w$') .. '@QuitAllClick@  ' .. close_icon .. ' %X%* '
  end,
})

-- クリックハンドラーを定義
vim.cmd [[
  function! QuitAllClick(minwid, clicks, button, mods)
    if a:button ==# 'l'
      qa
    endif
  endfunction
]]

-- [[ 基本的なキーマップ ]]
--  参照: `:help vim.keymap.set()`

-- ノーマルモードで <Esc> を押したときに検索ハイライトをクリア
--  参照: `:help hlsearch`
vim.keymap.set('n', '<Esc>', '<cmd>nohlsearch<CR>')

-- 診断キーマップ
vim.keymap.set('n', '<leader>q', vim.diagnostic.setloclist, { desc = '[Q]uickfixリストを開く' })

-- 組み込みターミナルでターミナルモードを終了するためのショートカット
-- もう少し見つけやすくしています。そうしないと、通常は <C-\><C-n> を押す必要があり、
-- 少し経験がないと誰も推測できません
--
-- 注意: これはすべてのターミナルエミュレータ/tmux/などで機能するわけではありません
-- 独自のマッピングを試すか、<C-\><C-n> を使ってターミナルモードを終了してください
vim.keymap.set('t', '<Esc><Esc>', '<C-\\><C-n>', { desc = 'ターミナルモードを終了' })

-- ヒント: ノーマルモードで矢印キーを無効にする
-- vim.keymap.set('n', '<left>', '<cmd>echo "Use h to move!!"<CR>')
-- vim.keymap.set('n', '<right>', '<cmd>echo "Use l to move!!"<CR>')
-- vim.keymap.set('n', '<up>', '<cmd>echo "Use k to move!!"<CR>')
-- vim.keymap.set('n', '<down>', '<cmd>echo "Use j to move!!"<CR>')

-- 分割ナビゲーションを簡単にするキーバインド
--  CTRL+<hjkl> を使ってウィンドウ間を切り替え
--
--  すべてのウィンドウコマンドのリストについては `:help wincmd` を参照
vim.keymap.set('n', '<C-h>', '<C-w><C-h>', { desc = '左のウィンドウにフォーカスを移動' })
vim.keymap.set('n', '<C-l>', '<C-w><C-l>', { desc = '右のウィンドウにフォーカスを移動' })
vim.keymap.set('n', '<C-j>', '<C-w><C-j>', { desc = '下のウィンドウにフォーカスを移動' })
vim.keymap.set('n', '<C-k>', '<C-w><C-k>', { desc = '上のウィンドウにフォーカスを移動' })

-- 注意: 一部のターミナルではキーマップが衝突したり、異なるキーコードを送信できない場合があります
-- vim.keymap.set("n", "<C-S-h>", "<C-w>H", { desc = "ウィンドウを左に移動" })
-- vim.keymap.set("n", "<C-S-l>", "<C-w>L", { desc = "ウィンドウを右に移動" })
-- vim.keymap.set("n", "<C-S-j>", "<C-w>J", { desc = "ウィンドウを下に移動" })
-- vim.keymap.set("n", "<C-S-k>", "<C-w>K", { desc = "ウィンドウを上に移動" })

-- [[ 基本的なオートコマンド ]]
--  参照: `:help lua-guide-autocommands`

-- テキストをヤンク（コピー）するときにハイライト
--  ノーマルモードで `yap` で試してみてください
--  参照: `:help vim.hl.on_yank()`
vim.api.nvim_create_autocmd('TextYankPost', {
  desc = 'テキストをヤンク（コピー）するときにハイライト',
  group = vim.api.nvim_create_augroup('kickstart-highlight-yank', { clear = true }),
  callback = function()
    vim.hl.on_yank()
  end,
})

-- [[ `lazy.nvim` プラグインマネージャーをインストール ]]
--    詳細は `:help lazy.nvim.txt` または https://github.com/folke/lazy.nvim を参照
local lazypath = vim.fn.stdpath 'data' .. '/lazy/lazy.nvim'
if not (vim.uv or vim.loop).fs_stat(lazypath) then
  local lazyrepo = 'https://github.com/folke/lazy.nvim.git'
  -- lazy-lock.jsonのコミットハッシュに固定（個人用リポジトリのため、予測可能な動作を優先）
  local lazyhash = '306a05526ada86a7b30af95c5cc81ffba93fef97' -- lazy-lock.jsonから
  local out = vim.fn.system { 'git', 'clone', '--filter=blob:none', '--branch=stable', lazyrepo, lazypath }
  if vim.v.shell_error ~= 0 then
    error('Error cloning lazy.nvim:\n' .. out)
  end
  -- 特定のコミットにチェックアウト
  vim.fn.system { 'git', '-C', lazypath, 'checkout', lazyhash }
  if vim.v.shell_error ~= 0 then
    vim.notify('Warning: Failed to checkout lazy.nvim to specific commit', vim.log.levels.WARN)
  end
end

---@type vim.Option
local rtp = vim.opt.rtp
rtp:prepend(lazypath)

-- [[ ターミナルペイン高速化設定 ]]
vim.api.nvim_create_autocmd('TermOpen', {
  callback = function()
    vim.bo.syntax = ''
    if pcall(require, 'nvim-treesitter') then pcall(vim.treesitter.stop) end
    pcall(vim.cmd, 'LspStop')
    vim.wo.number = false
    vim.wo.relativenumber = false
    vim.wo.signcolumn = 'no'
    vim.wo.cursorline = false
    vim.wo.foldenable = false
    vim.bo.scrollback = 5000
  end,
})


-- [[ プラグインを設定してインストール ]]
--
--  プラグインの現在のステータスを確認するには、以下を実行します
--    :Lazy
--
--  このメニューで `?` を押すとヘルプが表示されます。`:q` でウィンドウを閉じます
--
--  プラグインを更新するには以下を実行します
--    :Lazy update
--
-- 注意: ここでプラグインをインストールします
require('lazy').setup({
  -- 注意: プラグインはリンクで追加できます（githubリポジトリの場合: 'owner/repo' リンク）
  'NMAC427/guess-indent.nvim', -- tabstopとshiftwidthを自動検出

  -- 注意: プラグインはテーブルを使っても追加できます
  -- 最初の引数がリンクで、以下のキーを使って
  -- プラグインの動作/読み込み/などを設定できます
  --
  -- `opts = {}` を使うと、プラグインの `setup()` 関数にオプションを自動的に渡し、プラグインを強制的に読み込みます
  --

  -- または、設定を完全に制御するには `config = function() ... end` を使います
  -- `setup` を明示的に呼び出したい場合は、次を使います：
  --    {
  --        'lewis6991/gitsigns.nvim',
  --        config = function()
  --            require('gitsigns').setup({
  --                -- ここにgitsignsの設定
  --            })
  --        end,
  --    }
  --
  -- これは、`gitsigns.nvim` に設定オプションを渡すより高度な例です
  --
  -- 設定キーが何をするかを理解するには `:help gitsigns` を参照
  { -- ガターにgit関連のサインを追加し、変更を管理するユーティリティを提供
    'lewis6991/gitsigns.nvim',
    opts = {
      signs = {
        add = { text = '+' },
        change = { text = '~' },
        delete = { text = '_' },
        topdelete = { text = '‾' },
        changedelete = { text = '~' },
      },
    },
  },

  {
    'kdheepak/lazygit.nvim',
    cmd = { 'LazyGit', 'LazyGitCurrentFile', 'LazyGitFilter', 'LazyGitFilterCurrentFile' },
    dependencies = { 'nvim-lua/plenary.nvim' },
    keys = {
      { '<leader>gg', '<cmd>LazyGit<CR>', desc = '[G]it UI (LazyGit)' },
    },
    config = function()
      vim.g.lazygit_use_neovim_remote = true
    end,
  },

  -- 注意: プラグインは読み込まれたときにLuaコードを実行するように設定することもできます
  --
  -- これは、設定をグループ化したり、起動時にすぐに読み込む必要のないプラグインの
  -- 遅延読み込みを処理したりするのに非常に便利です
  --
  -- 例えば、以下の設定では次を使用します：
  --  event = 'VimEnter'
  --
  -- which-keyは、すべてのUI要素が読み込まれる前に読み込まれます。イベントは
  -- 通常のオートコマンドイベントです（`:help autocmd-events`）
  --
  -- そして、`opts` キー（推奨）を使用するため、設定は
  -- プラグインが `require(MODULE).setup(opts)` として読み込まれた後に実行されます

  { -- 保留中のキーバインドを表示する便利なプラグイン
    'folke/which-key.nvim',
    event = 'VimEnter', -- 読み込みイベントを 'VimEnter' に設定
    opts = {
      -- キーを押してからwhich-keyを開くまでの遅延（ミリ秒）
      -- この設定は vim.o.timeoutlen とは独立しています
      delay = 500, -- マウス操作の誤認識を避けるため遅延を増加
      icons = {
        -- Nerd Fontを使っている場合はアイコンマッピングをtrueに設定
        mappings = vim.g.have_nerd_font,
        -- Nerd Fontを使用している場合: icons.keysを空のテーブルに設定すると
        -- which-key.nvimで定義されたデフォルトのNerd Fontアイコンが使用されます
        -- そうでない場合は文字列テーブルを定義します
        keys = vim.g.have_nerd_font and {} or {
          Up = '<Up> ',
          Down = '<Down> ',
          Left = '<Left> ',
          Right = '<Right> ',
          C = '<C-…> ',
          M = '<M-…> ',
          D = '<D-…> ',
          S = '<S-…> ',
          CR = '<CR> ',
          Esc = '<Esc> ',
          ScrollWheelDown = '<ScrollWheelDown> ',
          ScrollWheelUp = '<ScrollWheelUp> ',
          NL = '<NL> ',
          BS = '<BS> ',
          Space = '<Space> ',
          Tab = '<Tab> ',
          F1 = '<F1>',
          F2 = '<F2>',
          F3 = '<F3>',
          F4 = '<F4>',
          F5 = '<F5>',
          F6 = '<F6>',
          F7 = '<F7>',
          F8 = '<F8>',
          F9 = '<F9>',
          F10 = '<F10>',
          F11 = '<F11>',
          F12 = '<F12>',
        },
      },

      -- 既存のキーチェーンをドキュメント化
      spec = {
        { '<leader>s', group = '[S]earch' },
        { '<leader>t', group = '[T]oggle' },
        { '<leader>h', group = 'Git [H]unk', mode = { 'n', 'v' } },
      },
    },
  },

  -- 注意: プラグインは依存関係を指定できます
  --
  -- 依存関係も適切なプラグイン仕様です - トップレベルのプラグインで
  -- 行うことは何でも、依存関係でも行えます
  --
  -- 特定のプラグインの依存関係を指定するには `dependencies` キーを使用します

  { -- Fuzzy Finder（ファイル、lspなど）
    'nvim-telescope/telescope.nvim',
    event = 'VimEnter',
    dependencies = {
      'nvim-lua/plenary.nvim',
      { -- エラーが発生した場合は、インストール手順についてtelescope-fzf-nativeのREADMEを参照
        'nvim-telescope/telescope-fzf-native.nvim',

        -- `build` は、プラグインがインストール/更新されたときに実行されるコマンドです
        -- これはそのときだけ実行され、Neovimが起動するたびには実行されません
        build = 'make',

        -- `cond` は、このプラグインをインストールして読み込むかどうかを
        -- 決定するために使用される条件です
        cond = function()
          return vim.fn.executable 'make' == 1
        end,
      },
      { 'nvim-telescope/telescope-ui-select.nvim' },

      -- きれいなアイコンを取得するのに便利ですが、Nerd Fontが必要です
      { 'nvim-tree/nvim-web-devicons', enabled = vim.g.have_nerd_font },
    },
    config = function()
      -- Telescopeは、ファジーファインダーで、多くの異なるものを
      -- ファジー検索できます！単なる「ファイルファインダー」ではなく、
      -- Neovim、ワークスペース、LSPなどのさまざまな側面を検索できます！
      --
      -- Telescopeを使用する最も簡単な方法は、次のようなことから始めることです：
      --  :Telescope help_tags
      --
      -- このコマンドを実行すると、ウィンドウが開き、
      -- プロンプトウィンドウに入力できるようになります。`help_tags` オプションのリストと
      -- 対応するヘルプのプレビューが表示されます
      --
      -- Telescope内で使用する2つの重要なキーマップ：
      --  - 挿入モード: <c-/>
      --  - ノーマルモード: ?
      --
      -- これにより、現在のTelescopeピッカーのすべてのキーマップを表示する
      -- ウィンドウが開きます。Telescopeができることと、実際にそれを行う方法を
      -- 発見するのに非常に便利です！

      -- [[ Telescopeを設定 ]]
      -- 参照: `:help telescope` および `:help telescope.setup()`
      require('telescope').setup {
        -- デフォルトのマッピング/更新/などをここに配置できます
        --  探している情報はすべて `:help telescope.setup()` にあります
        --
        -- defaults = {
        --   mappings = {
        --     i = { ['<c-enter>'] = 'to_fuzzy_refine' },
        --   },
        -- },
        -- pickers = {}
        extensions = {
          ['ui-select'] = {
            require('telescope.themes').get_dropdown(),
          },
        },
      }

      -- Telescope拡張機能がインストールされている場合は有効化
      pcall(require('telescope').load_extension, 'fzf')
      pcall(require('telescope').load_extension, 'ui-select')

      -- 参照: `:help telescope.builtin`
      local builtin = require 'telescope.builtin'
      vim.keymap.set('n', '<leader>sh', builtin.help_tags, { desc = '[H]elpを[S]earch' })
      vim.keymap.set('n', '<leader>sk', builtin.keymaps, { desc = '[K]eymapsを[S]earch' })
      vim.keymap.set('n', '<leader>sf', builtin.find_files, { desc = '[F]ilesを[S]earch' })
      vim.keymap.set('n', '<leader>ss', builtin.builtin, { desc = 'Telescopeを[S]elect [S]earch' })
      vim.keymap.set('n', '<leader>sw', builtin.grep_string, { desc = '現在の[W]ordを[S]earch' })
      vim.keymap.set('n', '<leader>sg', builtin.live_grep, { desc = '[G]repで[S]earch' })
      vim.keymap.set('n', '<leader>sd', builtin.diagnostics, { desc = '[D]iagnosticsを[S]earch' })
      vim.keymap.set('n', '<leader>sr', builtin.resume, { desc = '検索を[R]esume [S]earch' })
      vim.keymap.set('n', '<leader>s.', builtin.oldfiles, { desc = '最近のファイルを[S]earch ("." で繰り返し)' })
      vim.keymap.set('n', '<leader><leader>', builtin.buffers, { desc = '[ ] 既存のバッファを検索' })

      -- デフォルトの動作とテーマをオーバーライドする少し高度な例
      vim.keymap.set('n', '<leader>/', function()
        -- Telescopeに追加の設定を渡して、テーマ、レイアウトなどを変更できます
        builtin.current_buffer_fuzzy_find(require('telescope.themes').get_dropdown {
          winblend = 10,
          previewer = false,
        })
      end, { desc = '[/] 現在のバッファでファジー検索' })

      -- 追加の設定オプションを渡すこともできます
      --  特定のキーについては `:help telescope.builtin.live_grep()` を参照
      vim.keymap.set('n', '<leader>s/', function()
        builtin.live_grep {
          grep_open_files = true,
          prompt_title = 'Live Grep in Open Files',
        }
      end, { desc = '開いているファイルで[/] [S]earch' })

      -- Neovim設定ファイルを検索するためのショートカット
      vim.keymap.set('n', '<leader>sn', function()
        builtin.find_files { cwd = vim.fn.stdpath 'config' }
      end, { desc = '[N]eovimファイルを[S]earch' })
    end,
  },

    -- GitHub Copilot
    {
      'zbirenbaum/copilot.lua',
      event = 'InsertEnter',
      cmd = 'Copilot',
      opts = { suggestion = { enabled = true }, panel = { enabled = false } },
    },

    -- Copilot Chat（右側ペイン）
    {
      'CopilotC-Nvim/CopilotChat.nvim',
      dependencies = { 'zbirenbaum/copilot.lua', 'nvim-lua/plenary.nvim' },
      lazy = false,
      opts = {
        window = { layout = 'vertical', width = 50, position = 'right' },
      },
      config = function(_, opts)
        require('CopilotChat').setup(opts)
        local wm = require('custom.pane_manager')

        -- Copilot Chat ウィンドウの保護
        vim.api.nvim_create_autocmd('FileType', {
          pattern = 'copilot-chat',
          callback = function(ev)
            local win = vim.fn.bufwinid(ev.buf)
            if win > 0 then
              wm.lock_window(win, true)
              vim.g.copilot_chat_win = win
            end
            vim.bo[ev.buf].bufhidden = 'hide'
            vim.g.copilot_chat_bufnr = ev.buf
          end,
        })

        -- Copilot Chat ウィンドウの乗っ取り検出・修復
        local function restore_copilot_chat_window()
          if vim.g.copilot_chat_restore_busy then
            return
          end
          vim.g.copilot_chat_restore_busy = true

          vim.schedule(function()
            pcall(function()
              local chat_win = vim.g.copilot_chat_win
              local chat_buf = vim.g.copilot_chat_bufnr
              
              if not chat_win or not vim.api.nvim_win_is_valid(chat_win) then
                vim.g.copilot_chat_restore_busy = false
                return
              end
              
              local current_buf = vim.api.nvim_win_get_buf(chat_win)
              local current_ft = vim.bo[current_buf].filetype
              
              -- Copilot Chatウィンドウに別のバッファが表示されている場合
              if current_ft ~= 'copilot-chat' then
                -- 乗っ取ったバッファをファイルウィンドウに移動（既存ウィンドウのみ検索、新規作成しない）
                local file_win = wm.get_file_win()
                if not file_win or not vim.api.nvim_win_is_valid(file_win) then
                  -- 既存ファイルウィンドウが見つからない場合は何もしない（分割を防ぐ）
                  vim.g.copilot_chat_restore_busy = false
                  return
                end
                
                wm.unlock_window_buf(file_win)
                vim.api.nvim_win_set_buf(file_win, current_buf)
                vim.api.nvim_set_current_win(file_win)
                
                -- Copilot Chatバッファを復元
                if chat_buf and vim.api.nvim_buf_is_valid(chat_buf) then
                  wm.unlock_window_buf(chat_win)
                  vim.api.nvim_win_set_buf(chat_win, chat_buf)
                  wm.lock_window(chat_win, true)
                end
              end
            end)
            vim.g.copilot_chat_restore_busy = false
          end)
        end

        vim.api.nvim_create_autocmd('BufWinEnter', {
          group = vim.api.nvim_create_augroup('copilot-chat-protect', { clear = true }),
          callback = restore_copilot_chat_window,
        })
        vim.api.nvim_create_autocmd('WinEnter', {
          group = vim.api.nvim_create_augroup('copilot-chat-protect-winenter', { clear = true }),
          callback = restore_copilot_chat_window,
        })

        -- VimEnter で自動オープン
        vim.api.nvim_create_autocmd('VimEnter', {
          once = true,
          callback = function()
            if vim.g.copilot_chat_autostart ~= false then
              vim.schedule(function()
                -- Neo-treeやCopilot Chat以外のウィンドウを選んでから開く
                local file_win = wm.get_file_win()
                if file_win then vim.api.nvim_set_current_win(file_win) end

                pcall(require('CopilotChat').open)

                -- フォーカスを元に戻す
                if file_win and vim.api.nvim_win_is_valid(file_win) then
                  vim.api.nvim_set_current_win(file_win)
                end
              end)
            end
          end,
        })

        -- キーマップ
        vim.keymap.set('n', '<leader>co', '<Cmd>CopilotChatToggle<CR>', { desc = 'Copilot Chat' })
        vim.keymap.set('n', '<leader>cs', function()
          -- ファイルウィンドウを探す
          local target_win = wm.get_file_win()

          if not target_win then
            vim.notify('Copilot CLI: 通常のファイルペインが見つかりません', vim.log.levels.WARN)
            return
          end

          vim.api.nvim_set_current_win(target_win)

          -- 対象ウィンドウでCopilot CLIをターミナルとして起動
          vim.cmd('terminal copilot')
          local term_buf = vim.api.nvim_get_current_buf()
          vim.b.copilot_cli = true
          vim.bo[term_buf].bufhidden = 'hide'
          wm.unlock_window_buf(target_win)
          pcall(vim.api.nvim_win_set_var, target_win, 'copilot_cli_window', true)
          vim.g.copilot_cli_win = target_win

          -- Copilot CLIターミナル終了時のクリーンアップ
          vim.api.nvim_create_autocmd('TermClose', {
            buffer = term_buf,
            once = true,
            callback = function()
              vim.schedule(function()
                -- グローバル変数をクリア
                if vim.g.copilot_cli_win == target_win then
                  vim.g.copilot_cli_win = nil
                end
              end)
            end,
          })
        end, { desc = 'Copilot CLI' })
        vim.keymap.set('n', '<leader>cB', function()
          require('CopilotChat').ask('このバッファについて説明', { selection = require('CopilotChat.select').buffer })
        end, { desc = 'Copilot: バッファ質問' })
        vim.keymap.set('v', '<leader>cv', function()
          require('CopilotChat').ask('この選択について説明', { selection = require('CopilotChat.select').visual })
        end, { desc = 'Copilot: 選択質問' })
      end,
    },

  -- LSPプラグイン
  {
    -- `lazydev` は、Neovim設定、ランタイム、プラグイン用のLua LSPを設定します
    -- Neovim APIの補完、注釈、シグネチャに使用されます
    'folke/lazydev.nvim',
    ft = 'lua',
    opts = {
      library = {
        -- `vim.uv` という単語が見つかったときにluvit型を読み込む
        { path = '${3rd}/luv/library', words = { 'vim%.uv' } },
      },
    },
  },
  {
    -- メインLSP設定
    'neovim/nvim-lspconfig',
    dependencies = {
      -- Neovim用のstdpathにLSPと関連ツールを自動的にインストール
      -- Masonはその依存関係の前に読み込む必要があるため、ここで設定する必要があります
      -- 注意: `opts = {}` は `require('mason').setup({})` を呼び出すのと同じです
      { 'mason-org/mason.nvim', opts = {} },
      'mason-org/mason-lspconfig.nvim',
      'WhoIsSethDaniel/mason-tool-installer.nvim',

      -- LSPの便利なステータス更新
      { 'j-hui/fidget.nvim', opts = {} },

      -- blink.cmpによって提供される追加機能を許可
      'saghen/blink.cmp',
    },
    config = function()
      -- 補足: **LSPとは？**
      --
      -- LSPは、おそらく聞いたことがある頭字語ですが、それが何であるかを理解していないかもしれません
      --
      -- LSPはLanguage Server Protocolの略です。エディタと言語ツールが
      -- 標準化された方法で通信するのを助けるプロトコルです
      --
      -- 一般的に、特定の言語を理解するために構築されたツールである「サーバー」があります
      -- （`gopls`、`lua_ls`、`rust_analyzer` など）。これらのLanguage Server
      -- （LSPサーバーと呼ばれることもありますが、ATM Machineのようなものです）は、
      -- 「クライアント」と通信するスタンドアロンプロセスです - この場合、Neovim！
      --
      -- LSPは次のような機能をNeovimに提供します：
      --  - 定義へ移動
      --  - 参照を検索
      --  - 自動補完
      --  - シンボル検索
      --  - その他！
      --
      -- したがって、Language Serverは、Neovimとは別にインストールする必要がある外部ツールです
      -- これが `mason` と関連プラグインが登場する理由です
      --
      -- lsp対treesitterについて疑問に思っている場合は、素晴らしく
      -- エレガントに構成されたヘルプセクション `:help lsp-vs-treesitter` を確認してください

      --  この関数は、LSPが特定のバッファにアタッチされたときに実行されます
      --    つまり、lspに関連付けられた新しいファイルが開かれるたびに
      --    （例えば、`main.rs` を開くと `rust_analyzer` に関連付けられます）
      --    この関数が実行されて現在のバッファを設定します
      vim.api.nvim_create_autocmd('LspAttach', {
        group = vim.api.nvim_create_augroup('kickstart-lsp-attach', { clear = true }),
        callback = function(event)
          -- 注意: Luaは実際のプログラミング言語であり、そのため、繰り返しを避けるために
          -- 小さなヘルパーやユーティリティ関数を定義することができます
          --
          -- この場合、LSP関連項目に特化したマッピングをより簡単に定義できる
          -- 関数を作成します。毎回モード、バッファ、説明を設定します
          local map = function(keys, func, desc, mode)
            mode = mode or 'n'
            vim.keymap.set(mode, keys, func, { buffer = event.buf, desc = 'LSP: ' .. desc })
          end

          -- カーソル下の変数をリネーム
          --  ほとんどのLanguage Serverは、ファイル間でのリネームなどをサポートしています
          map('grn', vim.lsp.buf.rename, '[R]e[n]ame')

          -- コードアクションを実行します。通常、これを有効にするには
          -- カーソルがエラーまたはLSPからの提案の上にある必要があります
          map('gra', vim.lsp.buf.code_action, 'Code [A]ctionへ[G]oto', { 'n', 'x' })

          -- カーソル下の単語の参照を検索
          map('grr', require('telescope.builtin').lsp_references, '[R]eferencesへ[G]oto')

          -- カーソル下の単語の実装にジャンプ
          --  言語に実際の実装なしで型を宣言する方法がある場合に便利です
          map('gri', require('telescope.builtin').lsp_implementations, '[I]mplementationへ[G]oto')

          -- カーソル下の単語の定義にジャンプ
          --  これは、変数が最初に宣言された場所、または関数が定義された場所などです
          --  戻るには、<C-t> を押します
          map('grd', require('telescope.builtin').lsp_definitions, '[D]efinitionへ[G]oto')

          -- 警告: これはGoto Definitionではなく、Goto Declarationです
          --  例えば、Cではヘッダーに移動します
          map('grD', vim.lsp.buf.declaration, '[D]eclarationへ[G]oto')

          -- 現在のドキュメント内のすべてのシンボルをファジー検索
          --  シンボルは、変数、関数、型などです
          map('gO', require('telescope.builtin').lsp_document_symbols, 'ドキュメントシンボルを開く')

          -- 現在のワークスペース内のすべてのシンボルをファジー検索
          --  ドキュメントシンボルに似ていますが、プロジェクト全体を検索します
          map('gW', require('telescope.builtin').lsp_dynamic_workspace_symbols, 'ワークスペースシンボルを開く')

          -- カーソル下の単語の型にジャンプ
          --  変数の型が何かわからず、その*型*の定義を見たい場合に便利です
          --  *定義*された場所ではありません
          map('grt', require('telescope.builtin').lsp_type_definitions, '[T]ype Definitionへ[G]oto')

          -- この関数は、neovim nightly（バージョン0.11）とstable（バージョン0.10）の違いを解決します
          ---@param client vim.lsp.Client
          ---@param method vim.lsp.protocol.Method
          ---@param bufnr? integer 一部のlspは特定のファイルでのみメソッドをサポート
          ---@return boolean
          local function client_supports_method(client, method, bufnr)
            if vim.fn.has 'nvim-0.11' == 1 then
              return client:supports_method(method, bufnr)
            else
              return client.supports_method(method, { bufnr = bufnr })
            end
          end

          -- 以下の2つのオートコマンドは、カーソルが少しの間そこに留まっているときに
          -- カーソル下の単語の参照をハイライトするために使用されます
          --    これがいつ実行されるかについては `:help CursorHold` を参照してください
          --
          -- カーソルを移動すると、ハイライトがクリアされます（2番目のオートコマンド）
          local client = vim.lsp.get_client_by_id(event.data.client_id)
          if client and client_supports_method(client, vim.lsp.protocol.Methods.textDocument_documentHighlight, event.buf) then
            local highlight_augroup = vim.api.nvim_create_augroup('kickstart-lsp-highlight', { clear = false })
            vim.api.nvim_create_autocmd({ 'CursorHold', 'CursorHoldI' }, {
              buffer = event.buf,
              group = highlight_augroup,
              callback = vim.lsp.buf.document_highlight,
            })

            vim.api.nvim_create_autocmd({ 'CursorMoved', 'CursorMovedI' }, {
              buffer = event.buf,
              group = highlight_augroup,
              callback = vim.lsp.buf.clear_references,
            })

            vim.api.nvim_create_autocmd('LspDetach', {
              group = vim.api.nvim_create_augroup('kickstart-lsp-detach', { clear = true }),
              callback = function(event2)
                vim.lsp.buf.clear_references()
                vim.api.nvim_clear_autocmds { group = 'kickstart-lsp-highlight', buffer = event2.buf }
              end,
            })
          end

          -- 以下のコードは、Language Serverがサポートしている場合、
          -- コード内のインレイヒントを切り替えるキーマップを作成します
          --
          -- これは、コードの一部を置き換えるため、望ましくない場合があります
          if client and client_supports_method(client, vim.lsp.protocol.Methods.textDocument_inlayHint, event.buf) then
            map('<leader>th', function()
              vim.lsp.inlay_hint.enable(not vim.lsp.inlay_hint.is_enabled { bufnr = event.buf })
            end, 'Inlay [H]intsを[T]oggle')
          end
        end,
      })

      -- 診断設定
      -- :help vim.diagnostic.Opts を参照してください
      vim.diagnostic.config {
        severity_sort = true,
        float = { border = 'rounded', source = 'if_many' },
        underline = { severity = vim.diagnostic.severity.ERROR },
        signs = vim.g.have_nerd_font and {
          text = {
            [vim.diagnostic.severity.ERROR] = '󰅚 ',
            [vim.diagnostic.severity.WARN] = '󰀪 ',
            [vim.diagnostic.severity.INFO] = '󰋽 ',
            [vim.diagnostic.severity.HINT] = '󰌶 ',
          },
        } or {},
        virtual_text = {
          source = 'if_many',
          spacing = 2,
          format = function(diagnostic)
            local diagnostic_message = {
              [vim.diagnostic.severity.ERROR] = diagnostic.message,
              [vim.diagnostic.severity.WARN] = diagnostic.message,
              [vim.diagnostic.severity.INFO] = diagnostic.message,
              [vim.diagnostic.severity.HINT] = diagnostic.message,
            }
            return diagnostic_message[diagnostic.severity]
          end,
        },
      }

      -- LSPサーバーとクライアントは、サポートしている機能をお互いに伝えることができます
      --  デフォルトでは、NeovimはLSP仕様のすべてをサポートしているわけではありません
      --  blink.cmp、luasnipなどを追加すると、Neovimは *より多くの* 機能を持つようになります
      --  そこで、blink.cmpで新しい機能を作成し、それをサーバーにブロードキャストします
      local capabilities = require('blink.cmp').get_lsp_capabilities()

      -- 以下のLanguage Serverを有効にします
      --  ここで必要なLSPを自由に追加/削除してください。自動的にインストールされます
      --
      --  以下のテーブルに追加のオーバーライド設定を追加します。利用可能なキーは次のとおりです:
      --  - cmd (table): サーバーを起動するために使用されるデフォルトコマンドをオーバーライドします
      --  - filetypes (table): サーバーに関連付けられたデフォルトのファイルタイプリストをオーバーライドします
      --  - capabilities (table): capabilities内のフィールドをオーバーライドします。特定のLSP機能を無効にするために使用できます
      --  - settings (table): サーバーの初期化時に渡されるデフォルト設定をオーバーライドします
      --        例えば、`lua_ls`のオプションを確認するには: https://luals.github.io/wiki/settings/
      local servers = {
        -- clangd = {},
        -- gopls = {},
        -- pyright = {},
        -- rust_analyzer = {},
        -- ... など。事前設定されたすべてのLSPのリストについては `:help lspconfig-all` を参照してください
        --
        -- 一部の言語（typescriptなど）には、便利な言語プラグイン全体があります:
        --    https://github.com/pmizio/typescript-tools.nvim
        --
        -- しかし、多くのセットアップでは、LSP（`ts_ls`）で十分に動作します
        -- ts_ls = {},
        --

        lua_ls = {
          -- cmd = { ... },
          -- filetypes = { ... },
          -- capabilities = {},
          settings = {
            Lua = {
              completion = {
                callSnippet = 'Replace',
              },
              -- 以下を切り替えて、Lua_LSのうるさい `missing-fields` 警告を無視できます
              -- diagnostics = { disable = { 'missing-fields' } },
            },
          },
        },
      }

      -- 上記のサーバーとツールがインストールされていることを確認します
      --
      -- インストールされているツールの現在のステータスを確認したり、
      -- 手動で他のツールをインストールしたりするには、次を実行できます
      --    :Mason
      --
      -- このメニューで `g?` を押すとヘルプが表示されます
      --
      -- `mason` は以前にセットアップする必要がありました: オプションを設定するには
      -- 上記の `nvim-lspconfig` の `dependencies` テーブルを参照してください
      --
      -- Neovim内から使用できるように、Masonにインストールさせたい
      -- 他のツールをここに追加できます
      local ensure_installed = vim.tbl_keys(servers or {})
      vim.list_extend(ensure_installed, {
        'stylua', -- Luaコードをフォーマットするために使用されます
      })
      require('mason-tool-installer').setup { ensure_installed = ensure_installed }

      require('mason-lspconfig').setup {
        ensure_installed = {}, -- 明示的に空のテーブルに設定（Kickstartはmason-tool-installer経由でインストールを設定します）
        automatic_installation = false,
        handlers = {
          function(server_name)
            local server = servers[server_name] or {}
            -- これは、上記のサーバー設定で明示的に渡された値のみをオーバーライドします
            -- LSPの特定の機能を無効にする場合に便利です
            -- （例えば、ts_lsのフォーマットをオフにする）
            server.capabilities = vim.tbl_deep_extend('force', {}, capabilities, server.capabilities or {})
            require('lspconfig')[server_name].setup(server)
          end,
        },
      }
    end,
  },

  { -- 自動フォーマット
    'stevearc/conform.nvim',
    event = { 'BufWritePre' },
    cmd = { 'ConformInfo' },
    keys = {
      {
        '<leader>f',
        function()
          require('conform').format { async = true, lsp_format = 'fallback' }
        end,
        mode = '',
        desc = 'バッファを[F]ormat',
      },
    },
    opts = {
      notify_on_error = false,
      format_on_save = function(bufnr)
        -- 標準化されたコーディングスタイルがない言語については
        -- "format_on_save lsp_fallback" を無効にします。ここに追加の
        -- 言語を追加するか、無効にしたものを再度有効にできます
        local disable_filetypes = { c = true, cpp = true }
        if disable_filetypes[vim.bo[bufnr].filetype] then
          return nil
        else
          return {
            timeout_ms = 500,
            lsp_format = 'fallback',
          }
        end
      end,
      formatters_by_ft = {
        lua = { 'stylua' },
        -- Conformは複数のフォーマッターを順次実行することもできます
        -- python = { "isort", "black" },
        --
        -- 'stop_after_first' を使用して、リストから最初に利用可能なフォーマッターを実行できます
        -- javascript = { "prettierd", "prettier", stop_after_first = true },
      },
    },
  },

  { -- 自動補完
    'saghen/blink.cmp',
    event = 'VimEnter',
    version = '1.*',
    dependencies = {
      -- スニペットエンジン
      {
        'L3MON4D3/LuaSnip',
        version = '2.*',
        build = (function()
          -- スニペットで正規表現サポートのためにビルドステップが必要です
          -- このステップは多くのWindows環境でサポートされていません
          -- Windowsで再度有効にするには、以下の条件を削除してください
          if vim.fn.has 'win32' == 1 or vim.fn.executable 'make' == 0 then
            return
          end
          return 'make install_jsregexp'
        end)(),
        dependencies = {
          -- `friendly-snippets` には様々な事前作成されたスニペットが含まれています
          --    個々の言語/フレームワーク/プラグインスニペットについてはREADMEを参照してください:
          --    https://github.com/rafamadriz/friendly-snippets
          -- {
          --   'rafamadriz/friendly-snippets',
          --   config = function()
          --     require('luasnip.loaders.from_vscode').lazy_load()
          --   end,
          -- },
        },
        opts = {},
      },
      'folke/lazydev.nvim',
    },
    --- @module 'blink.cmp'
    --- @type blink.cmp.Config
    opts = {
      keymap = {
        -- 'default'（推奨）組み込み補完に似たマッピング
        --   <c-y> で補完を受け入れます（[y]es）
        --    LSPがサポートしている場合は自動インポートされます
        --    LSPがスニペットを送信した場合はスニペットを展開します
        -- 'super-tab' タブで受け入れ
        -- 'enter' エンターで受け入れ
        -- 'none' マッピングなし
        --
        -- 'default'プリセットが推奨される理由を理解するには、
        -- `:help ins-completion` を読む必要があります
        --
        -- いいえ、でも真剣に。`:help ins-completion` を読んでください、本当に良い内容です！
        --
        -- すべてのプリセットには次のマッピングがあります:
        -- <tab>/<s-tab>: スニペット展開の右/左に移動
        -- <c-space>: メニューを開く、または既に開いている場合はドキュメントを開く
        -- <c-n>/<c-p> または <up>/<down>: 次/前の項目を選択
        -- <c-e>: メニューを非表示
        -- <c-k>: シグネチャヘルプを切り替え
        --
        -- 独自のキーマップを定義するには :h blink-cmp-config-keymap を参照してください
        preset = 'default',

        -- より高度なLuasnipキーマップ（選択ノード、展開など）については以下を参照してください:
        --    https://github.com/L3MON4D3/LuaSnip?tab=readme-ov-file#keymaps
      },

      appearance = {
        -- 'mono'（デフォルト）'Nerd Font Mono'の場合、または 'normal' で'Nerd Font'の場合
        -- アイコンが揃うように間隔を調整します
        nerd_font_variant = 'mono',
      },

      completion = {
        -- デフォルトでは、`<c-space>` を押してドキュメントを表示できます
        -- オプションで、`auto_show = true` に設定すると、遅延後にドキュメントが表示されます
        documentation = { auto_show = false, auto_show_delay_ms = 500 },
      },

      sources = {
        default = { 'lsp', 'path', 'snippets', 'lazydev' },
        providers = {
          lazydev = { module = 'lazydev.integrations.blink', score_offset = 100 },
        },
      },

      snippets = { preset = 'luasnip' },

      -- Blink.cmpには、オプションで推奨されるrust fuzzy matcherが含まれており、
      -- 有効にすると事前ビルドされたバイナリを自動的にダウンロードします
      --
      -- デフォルトでは、代わりにLua実装を使用しますが、
      -- `'prefer_rust_with_warning'` 経由でrust実装を有効にすることもできます
      --
      -- 詳細については :h blink-cmp-config-fuzzy を参照してください
      fuzzy = { implementation = 'lua' },

      -- 関数の引数を入力している間、シグネチャヘルプウィンドウを表示します
      signature = { enabled = true },
    },
  },

  { -- タブバー（複数ファイルの表示・切り替え）
    'akinsho/bufferline.nvim',
    version = '*',
    dependencies = 'nvim-tree/nvim-web-devicons',
    event = 'VimEnter',
    opts = {
      options = {
        mode = 'buffers',
        -- Nerd Fontを使っている場合
        indicator = vim.g.have_nerd_font and { style = 'icon' } or { style = 'underline' },
        buffer_close_icon = vim.g.have_nerd_font and '󰅖' or '✕',
        modified_icon = vim.g.have_nerd_font and '●' or '●',
        close_icon = vim.g.have_nerd_font and '󰅙' or '✕',
        left_trunc_marker = vim.g.have_nerd_font and '󰅪' or '<',
        right_trunc_marker = vim.g.have_nerd_font and '󰅫' or '>',
        max_name_length = 18,
        max_prefix_length = 15,
        tab_size = 18,
        diagnostics = 'nvim_lsp',
        diagnostics_indicator = function(count, level)
          local icon = level:match 'error' and ' ' or ' '
          return ' ' .. icon .. count
        end,
        separator_style = 'slant',
        enforce_regular_tabs = false,
        always_show_bufferline = true,
        hover = {
          enabled = true,
          delay = 200,
          reveal = { 'close' },
        },
        -- バッファを閉じる際の動作をカスタマイズ
        close_command = function(bufnum)
          -- 通常バッファの数を数える（neo-tree以外）
          local normal_buffers = vim.tbl_filter(function(buf)
            if not vim.api.nvim_buf_is_valid(buf) then
              return false
            end
            local ft = vim.api.nvim_buf_get_option(buf, 'filetype')
            return vim.api.nvim_buf_get_option(buf, 'buflisted') and ft ~= 'neo-tree'
          end, vim.api.nvim_list_bufs())
          
          -- 削除するバッファが現在のバッファの場合、次のバッファに移動
          if vim.api.nvim_get_current_buf() == bufnum then
            local next_buf = nil
            -- 別のリストされたバッファを探す
            for _, buf in ipairs(normal_buffers) do
              if buf ~= bufnum then
                next_buf = buf
                break
              end
            end
            
            if next_buf then
              -- 別のバッファがある場合はそこに切り替え
              vim.api.nvim_set_current_buf(next_buf)
            else
              -- 別のバッファがない場合のみ新しい空バッファを作成
              vim.cmd 'enew'
            end
          end
          
          -- 元のバッファを削除
          vim.cmd('bdelete! ' .. bufnum)
          
          -- neo-treeの幅を維持
          vim.schedule(function()
            for _, win in ipairs(vim.api.nvim_list_wins()) do
              local buf = vim.api.nvim_win_get_buf(win)
              if vim.api.nvim_buf_is_valid(buf) then
                local ft = vim.api.nvim_buf_get_option(buf, 'filetype')
                if ft == 'neo-tree' then
                  vim.api.nvim_win_set_width(win, 30)
                end
              end
            end
          end)
        end,
        offsets = {
          {
            filetype = 'neo-tree',
            text = 'Neo-tree',
            highlight = 'Directory',
            text_align = 'left',
            separator = true, -- neo-treeとの境界に区切り線を表示
          },
        },
      },
    },
    config = function(_, opts)
      local wm = require('custom.pane_manager')
      
      -- bufferlineのon_clickをラップしてwinfixbuf保護を追加
      opts.options.left_mouse_command = function(bufnum)
        local current_win = vim.api.nvim_get_current_win()
        local registry = require('custom.pane_manager.registry')
        
        -- Copilotペイン上からのクリックは無視（分割を防止）
        local copilot_win = registry.get_copilot_chat_win()
        if copilot_win and current_win == copilot_win then
          return
        end
        
        -- 先に編集可能なファイルウィンドウを取得/作成して移動
        local target_win = wm.get_or_create_file_win()
        vim.api.nvim_set_current_win(target_win)
        -- バッファを開く
        if vim.api.nvim_buf_is_valid(bufnum) then
          vim.api.nvim_set_current_buf(bufnum)
        end
      end
      
      require('bufferline').setup(opts)
      
      -- バッファを閉じた後にneo-treeのレイアウトを保持する
      vim.api.nvim_create_autocmd('BufDelete', {
        callback = function()
          vim.schedule(function()
            -- neo-treeウィンドウの幅を維持
            for _, win in ipairs(vim.api.nvim_list_wins()) do
              local buf = vim.api.nvim_win_get_buf(win)
              local ft = vim.api.nvim_buf_get_option(buf, 'filetype')
              if ft == 'neo-tree' then
                vim.api.nvim_win_set_width(win, 30)
              end
            end
          end)
        end,
      })
      
      -- バッファ切り替えのキーマップ
      vim.keymap.set('n', '<leader>bp', '<Cmd>BufferLineMovePrev<CR>', { desc = 'バッファを左に移動' })
      vim.keymap.set('n', '<leader>bn', '<Cmd>BufferLineMoveNext<CR>', { desc = 'バッファを右に移動' })
      vim.keymap.set('n', '<leader>bc', '<Cmd>bdelete<CR>', { desc = 'バッファを閉じる' })
      -- タブ番号でダイレクトアクセス（winfixbufペインから実行時はファイルウィンドウに移動）
      for i = 1, 9 do
        vim.keymap.set('n', '<leader>' .. i, function()
          local current_win = vim.api.nvim_get_current_win()
          local copilot_win = require('custom.pane_manager.registry').get_copilot_chat_win()
          -- Copilotペイン上からは分割を防止
          if copilot_win and current_win == copilot_win then
            return
          end
          local target_win = wm.get_or_create_file_win()
          vim.api.nvim_set_current_win(target_win)
          require('bufferline').go_to_buffer(i, true)
        end, { desc = 'バッファ ' .. i .. ' に移動' })
      end
      
      -- マウスクリックやコマンドでのバッファ選択時もファイルウィンドウで開く
      -- これはleft_mouse_commandで処理できなかった場合のフォールバック
      -- 注意: pane_manager.setup_window_protection()の処理と重複しないよう、
      --       ここでは「既存ファイルウィンドウへの移動のみ」を行い、新規作成はしない
      vim.api.nvim_create_autocmd('BufWinEnter', {
        group = vim.api.nvim_create_augroup('BufferlineWinfixbufProtection', { clear = true }),
        callback = function(ev)
          vim.schedule(function()
            -- pane_managerが作成中なら何もしない
            local protection = require('custom.pane_manager.protection')
            if protection._creating or protection._restoring then
              return
            end
            
            local buf = ev.buf
            if not vim.api.nvim_buf_is_valid(buf) then return end
            local bt = vim.bo[buf].buftype
            local ft = vim.bo[buf].filetype
            -- 通常ファイルバッファのみ対象
            if bt ~= '' or ft == 'neo-tree' or ft == 'copilot-chat' or ft == 'toggleterm' then
              return
            end
            local win = vim.fn.bufwinid(buf)
            if win < 0 or not vim.api.nvim_win_is_valid(win) then return end
            -- winfixbufウィンドウに開かれた場合、既存のファイルウィンドウに移動（新規作成はしない）
            if wm.is_winfixbuf_window(win) then
              local registry = require('custom.pane_manager.registry')
              local existing_file_win = registry.find_file_window(false)
              if existing_file_win and vim.api.nvim_win_is_valid(existing_file_win) then
                local filepath = vim.api.nvim_buf_get_name(buf)
                vim.api.nvim_set_current_win(existing_file_win)
                if filepath and filepath ~= '' then
                  vim.cmd('edit ' .. vim.fn.fnameescape(filepath))
                elseif vim.api.nvim_buf_is_valid(buf) then
                  vim.api.nvim_set_current_buf(buf)
                end
              end
              -- 既存ウィンドウがなければ、left_mouse_commandかrestore_allが処理する
            end
          end)
        end,
      })
    end,
  },

  { -- 別のカラースキームに簡単に変更できます
    -- 以下のカラースキームプラグインの名前を変更してから、
    -- configのコマンドをそのカラースキームの名前に変更してください
    --
    -- インストール済みのカラースキームを確認したい場合は、`:Telescope colorscheme` を使用できます
    'folke/tokyonight.nvim',
    priority = 1000, -- これを他のすべてのstartプラグインより前にロードしてください
    config = function()
      ---@diagnostic disable-next-line: missing-fields
      require('tokyonight').setup {
        styles = {
          comments = { italic = false }, -- コメントのイタリックを無効にします
        },
      }

      -- ここでカラースキームをロードします
      -- 他の多くのテーマと同様に、これには異なるスタイルがあり、
      -- 'tokyonight-storm'、'tokyonight-moon'、または 'tokyonight-day' などの
      -- 他のものをロードできます
      vim.cmd.colorscheme 'tokyonight-night'
    end,
  },

  -- コメント内のtodo、notesなどをハイライト
  { 'folke/todo-comments.nvim', event = 'VimEnter', dependencies = { 'nvim-lua/plenary.nvim' }, opts = { signs = false } },

  { -- 様々な小さな独立したプラグイン/モジュールのコレクション
    'echasnovski/mini.nvim',
    config = function()
      -- より良いAround/Insideテキストオブジェクト
      --
      -- 例:
      --  - va)  - [V]isuallyで[A]roundの[)]parenを選択
      --  - yinq - [N]extの[Q]uoteの[I]nsideを[Y]ank
      --  - ci'  - [']quoteの[I]nsideを[C]hange
      require('mini.ai').setup { n_lines = 500 }

      -- 囲み文字（括弧、引用符など）を追加/削除/置換
      --
      -- - saiw) - [I]nner [W]ordに[)]Parenを[S]urround [A]dd
      -- - sd'   - [']quotesを[S]urround [D]elete
      -- - sr)'  - [)]を[']に[S]urround [R]eplace
      require('mini.surround').setup()

      -- シンプルで簡単なステータスライン
      --  これが気に入らない場合は、このsetup呼び出しを削除して、
      --  他のステータスラインプラグインを試すことができます
      local statusline = require 'mini.statusline'
      -- Nerd Fontがある場合は use_icons を true に設定してください
      statusline.setup { use_icons = vim.g.have_nerd_font }

      -- デフォルトの動作をオーバーライドすることで、
      -- ステータスラインのセクションを設定できます。例えば、ここでは
      -- カーソル位置のセクションを LINE:COLUMN に設定します
      ---@diagnostic disable-next-line: duplicate-set-field
      statusline.section_location = function()
        return '%2l:%-2v'
      end

      -- ... そしてさらに多くの機能があります！
      --  チェックしてください: https://github.com/echasnovski/mini.nvim
    end,
  },

  { -- ターミナル管理プラグイン
    'akinsho/toggleterm.nvim',
    version = '*',
    config = function()
      local wm = require('custom.pane_manager')
      require('toggleterm').setup {
        size = 15,
        open_mapping = nil, -- 手動で制御
        hide_numbers = false,
        shade_terminals = true,
        shading_factor = 2,
        start_in_insert = true,
        insert_mappings = true,
        persist_size = true,
        direction = 'horizontal',
        close_on_exit = false, -- 個別管理: 1つの終了が他に影響しないようにする
        shell = vim.o.shell,
      }
      
      local toggleterm = require('toggleterm')
      local Terminal = require('toggleterm.terminal').Terminal
      local current_terminal = 1
      local terminal_count = 1
      local terms = {}
      local alive = {}
      local term_winid = nil

      local function ensure_term_window()
        if term_winid and vim.api.nvim_win_is_valid(term_winid) then
          vim.api.nvim_set_current_win(term_winid)
          return true
        end
        return false
      end

      -- 前方宣言: on_exit内から参照されるため
      local switch_terminal

      local function create_terminal(id)
        if terms[id] then
          return terms[id]
        end
        terms[id] = Terminal:new({
          id = id,
          direction = 'horizontal',
          on_open = function(t)
            alive[id] = true
            current_terminal = id
            term_winid = vim.api.nvim_get_current_win()
            vim.g.toggleterm_win = term_winid
            -- ToggleTerm管理下のターミナルにwinbarを設定
            vim.wo.winbar = "%{%v:lua.TerminalWinbar()%}"
            -- ウィンドウを固定
            wm.lock_window(term_winid, true)
            vim.cmd 'startinsert'
            vim.cmd 'redrawstatus'
          end,
          on_exit = function(t, job, exit_code, _)
            vim.schedule(function()
              alive[id] = false
              -- 終了したターミナルのバッファを削除（他ターミナルに影響しない）
              if t.bufnr and vim.api.nvim_buf_is_valid(t.bufnr) then
                vim.api.nvim_buf_delete(t.bufnr, { force = true })
              end
              terms[id] = nil  -- termsから削除して再作成可能にする
              if current_terminal == id then
                -- 次の生存ターミナルを探す
                local found_next = false
                for offset = 1, terminal_count do
                  local next_id = ((id - 1 + offset) % terminal_count) + 1
                  if alive[next_id] and terms[next_id] then
                    -- 次の生存ターミナルを同一ウィンドウで開く
                    ensure_term_window()
                    terms[next_id]:open()
                    current_terminal = next_id
                    found_next = true
                    break
                  end
                end
                if not found_next then
                  -- 全ターミナルが終了した場合、新規作成
                  local term = create_terminal(1)
                  ensure_term_window()
                  term:open()
                  current_terminal = 1
                end
              end
              vim.cmd 'redrawstatus'
            end)
          end,
        })
        return terms[id]
      end
      
      -- ターミナルを切り替える関数（前のを閉じて新しいのを開く）
      local function switch_terminal(id)
        -- 既にアクティブなターミナルをクリックした場合は何もしない（ウィンドウだけ再フォーカス）
        if current_terminal == id then
          ensure_term_window()
          return
        end
        if current_terminal ~= id and terms[current_terminal] and alive[current_terminal] then
          terms[current_terminal]:close()
        end
        local term = create_terminal(id)
        ensure_term_window()
        term:open()
        current_terminal = id
        alive[id] = true
      end
      
      -- 複数ターミナルのキーマップ
      vim.keymap.set('n', '<leader>t1', function() switch_terminal(1) end, { desc = 'ターミナル 1' })
      vim.keymap.set('n', '<leader>t2', function() switch_terminal(2) end, { desc = 'ターミナル 2' })
      vim.keymap.set('n', '<leader>t3', function() switch_terminal(3) end, { desc = 'ターミナル 3' })
      
      -- ターミナルモード内でのタブ切り替え
      vim.keymap.set('t', '<C-n>', function()
        local next_term = (current_terminal % terminal_count) + 1
        switch_terminal(next_term)
      end, { desc = '次のターミナルへ' })
      
      vim.keymap.set('t', '<C-p>', function()
        local prev_term = ((current_terminal - 2) % terminal_count) + 1
        switch_terminal(prev_term)
      end, { desc = '前のターミナルへ' })
      
      -- マウスホイールでターミナルタブを切り替え（ターミナルモード内）
      vim.keymap.set('t', '<ScrollWheelUp>', function()
        local prev_term = ((current_terminal - 2) % terminal_count) + 1
        switch_terminal(prev_term)
      end, { noremap = true, silent = true })
      
      vim.keymap.set('t', '<ScrollWheelDown>', function()
        local next_term = (current_terminal % terminal_count) + 1
        switch_terminal(next_term)
      end, { noremap = true, silent = true })

      -- ターミナルバッファを編集可能にする
      local term_group = vim.api.nvim_create_augroup('terminal-mode', { clear = true })
      vim.api.nvim_create_autocmd('TermEnter', {
        group = term_group,
        callback = function()
          vim.bo.modifiable = true
          vim.cmd 'startinsert'
        end,
      })

      -- ターミナルバッファから挿入モードを抜けないようにする
      vim.api.nvim_create_autocmd('InsertLeave', {
        group = term_group,
        pattern = 'term://*',
        callback = function()
          vim.schedule(function()
            if vim.bo.buftype == 'terminal' then
              vim.bo.modifiable = true
              vim.cmd 'startinsert'
            end
          end)
        end,
      })

      -- ターミナルを起動時に自動で開く（最初のターミナルのみ表示）
      vim.api.nvim_create_autocmd('VimEnter', {
        callback = function()
          vim.defer_fn(function()
            local term = create_terminal(1)
            term:open()
          end, 50)
        end,
      })

      -- クリック可能なTerminalボタン付きのwinbarを設定（動的 + 追加ボタン）
      function _G.AddTerminal(minwid, clicks, button, mod)
        -- 現在のターミナルを閉じてから新規ターミナルを開く（常に1ウィンドウ）
        if current_terminal ~= nil and terms[current_terminal] and alive[current_terminal] then
          terms[current_terminal]:close()
        end
        terminal_count = terminal_count + 1
        local term = create_terminal(terminal_count)
        ensure_term_window()
        term:open()
        current_terminal = terminal_count
        alive[current_terminal] = true
        vim.cmd 'redrawstatus'
      end

      function _G.TerminalWinbar()
        local parts = {}
        local add_label = (vim.g.have_nerd_font and "   New ") or " [+ New] "
        for id = 1, terminal_count do
          -- 動的クリックハンドラの登録
          local fname = "SwitchTerm" .. id
          if _G[fname] == nil then
            _G[fname] = function(minwid, clicks, button, mod)
              switch_terminal(id)
            end
          end
          local label = "Terminal " .. id
          if id == current_terminal then
            table.insert(parts, "%#TabLineSel#%@v:lua." .. fname .. "@ " .. label .. " %X%#TabLine#")
          else
            table.insert(parts, "%#TabLine#%@v:lua." .. fname .. "@ " .. label .. " %X")
          end
        end
        -- 追加ボタン（強調表示で視認性アップ）
        table.insert(parts, "%#Search#%@v:lua.AddTerminal@" .. add_label .. "%X%#TabLine#")
        return table.concat(parts, "  ")
      end

      -- ToggleTermターミナルウィンドウにのみwinbarを再設定（ウィンドウ切り替え時）
      local function set_terminal_winbar()
        local buf = vim.api.nvim_get_current_buf()
        local bt = vim.bo[buf].buftype
        if bt ~= 'terminal' then
          return
        end
        -- Copilot CLIターミナルは除外
        if vim.b[buf].copilot_cli then
          return
        end
        -- ToggleTerm管理下のターミナルかどうかをチェック
        local is_managed = false
        for _, t in pairs(terms) do
          if t.bufnr == buf then
            is_managed = true
            break
          end
        end
        if is_managed then
          vim.wo.winbar = "%{%v:lua.TerminalWinbar()%}"
          term_winid = vim.api.nvim_get_current_win()
          vim.g.toggleterm_win = term_winid
          wm.lock_window(term_winid, true)
        end
      end
      vim.api.nvim_create_autocmd({ 'WinEnter', 'BufWinEnter', 'BufEnter' }, {
        callback = set_terminal_winbar,
      })
    end,
  },

  { -- 検索ハイライト強化
    'kevinhwang91/nvim-hlslens',
    event = 'VimEnter',
    config = function()
      require('hlslens').setup()

      -- 検索時のキーマップ
      vim.keymap.set('n', 'n', [[<Cmd>execute('normal! ' . v:count1 . 'n')<CR><Cmd>lua require('hlslens').start()<CR>]], { noremap = true, silent = true })
      vim.keymap.set('n', 'N', [[<Cmd>execute('normal! ' . v:count1 . 'N')<CR><Cmd>lua require('hlslens').start()<CR>]], { noremap = true, silent = true })
      vim.keymap.set('n', '*', [[*<Cmd>lua require('hlslens').start()<CR>]], { noremap = true, silent = true })
      vim.keymap.set('n', '#', [[#<Cmd>lua require('hlslens').start()<CR>]], { noremap = true, silent = true })
      vim.keymap.set('n', 'g*', [[g*<Cmd>lua require('hlslens').start()<CR>]], { noremap = true, silent = true })
      vim.keymap.set('n', 'g#', [[g#<Cmd>lua require('hlslens').start()<CR>]], { noremap = true, silent = true })
    end,
  },

  { -- スクロールバー（右側表示）
    'petertriho/nvim-scrollbar',
    event = 'VimEnter',
    dependencies = { 'kevinhwang91/nvim-hlslens' },
    config = function()
      require('scrollbar').setup {
        set_highlights = true,
        handlers = {
          cursor = true,
          diagnostic = true,
          gitsigns = true,
          handle = true,
          search = true,
        },
      }
      require('scrollbar.handlers.search').setup()
    end,
  },
  { -- コードのハイライト、編集、ナビゲート
    'nvim-treesitter/nvim-treesitter',
    lazy = false, -- nvim-treesitterはlazy-loadingをサポートしていません
    build = ':TSUpdate',
    -- [[ Treesitterを設定 ]] `:help nvim-treesitter` を参照してください
    config = function()
      -- パーサーのインストール（非同期）
      require('nvim-treesitter').install { 'bash', 'c', 'diff', 'html', 'lua', 'luadoc', 'markdown', 'markdown_inline', 'query', 'vim', 'vimdoc' }

      -- ハイライトとインデントを有効化（FileType autocmdで設定）
      vim.api.nvim_create_autocmd('FileType', {
        callback = function()
          -- treesitterが対応している場合にハイライトを有効化
          pcall(vim.treesitter.start)
        end,
      })

      -- インデント設定（rubyを除外）
      vim.api.nvim_create_autocmd('FileType', {
        pattern = '*',
        callback = function(args)
          local ft = args.match
          if ft ~= 'ruby' then
            vim.bo.indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
          end
        end,
      })
    end,
    -- nvim-treesitterとやり取りするために使用できる追加のnvim-treesitterモジュールがあります
    -- いくつか探索して、興味のあるものを見てください:
    --
    --    - インクリメンタル選択: 含まれています、`:help nvim-treesitter-incremental-selection-mod` を参照してください
    --    - 現在のコンテキストを表示: https://github.com/nvim-treesitter/nvim-treesitter-context
    --    - Treesitter + textobjects: https://github.com/nvim-treesitter/nvim-treesitter-textobjects
  },

  -- 以下のコメントは、init.luaをコピー＆ペーストしただけでなく、
  -- kickstartリポジトリをダウンロードした場合にのみ機能します。
  -- これらのファイルが必要な場合は、リポジトリにありますので、
  -- ダウンロードして正しい場所に配置してください。

  -- 注意: Neovimの旅の次のステップ: Kickstart用の追加プラグインを追加/設定する
  --
  --  以下は、Kickstartリポジトリに含めたプラグインの例です。
  --  以下の行のコメントを外して有効にしてください（nvimを再起動する必要があります）。
  --
  require 'kickstart.plugins.debug',
  require 'kickstart.plugins.indent_line',
  require 'kickstart.plugins.lint',
  require 'kickstart.plugins.autopairs',
  require 'kickstart.plugins.neo-tree',
  require 'kickstart.plugins.gitsigns', -- gitsigns推奨キーマップを追加

  -- 注意: 以下のimportは、`lua/custom/plugins/*.lua` から独自のプラグイン、設定などを自動的に追加できます
  --    これが設定をモジュール化する最も簡単な方法です。
  --
  --  以下の行のコメントを外して、`lua/custom/plugins/*.lua` にプラグインを追加して始めましょう。
  -- { import = 'custom.plugins' },
  --
  -- ロード、ソース、例の追加情報については `:help lazy.nvim-🔌-plugin-spec` を参照してください
  -- またはtelescopeを使用してください！
  -- ノーマルモードで `<space>sh` と入力してから `lazy.nvim-plugin` と書いてください
  -- `<space>sr` で同じウィンドウを続けることができ、最後のtelescope検索を再開します
}, {
  ui = {
    -- Nerd Fontを使用している場合: iconsを空のテーブルに設定すると、
    -- デフォルトのlazy.nvimで定義されたNerd Fontアイコンが使用されます。
    -- そうでない場合は、unicodeアイコンテーブルを定義します
    icons = vim.g.have_nerd_font and {} or {
      cmd = '⌘',
      config = '🛠',
      event = '📅',
      ft = '📂',
      init = '⚙',
      keys = '🗝',
      plugin = '🔌',
      runtime = '💻',
      require = '🌙',
      source = '📄',
      start = '🚀',
      task = '📌',
      lazy = '💤 ',
    },
  },
})

-- Load custom Terminal edit handler
require 'custom.terminal_edit'

-- Load pane manager for IDE-style pane management
-- 旧window_managerはpane_managerに移行（後方互換性あり）
require('custom.pane_manager').setup()

-- この下の行は `modeline` と呼ばれています。`:help modeline` を参照してください
-- vim: ts=2 sts=2 sw=2 et
