# 2026-01-11 Copilot Chat 右ペイン導入 & ウィンドウ管理

**日時**: 2026-01-11  
**変更タイプ**: 新機能追加 / ウィンドウレイアウト改善

---

## 変更概要

GitHub Copilot Chat を Neovim に導入し、右側ペインに常時表示する設定を実装しました。
同時に、Neo-tree / Copilot Chat / エディタペインの間のウィンドウ管理を改善し、意図しないファイルの侵食や消失を防ぎました。

---

## 実装内容

### 1. Copilot + Copilot Chat プラグイン追加（init.lua）

**Copilot 本体**
- `zbirenbaum/copilot.lua` を `event = 'InsertEnter'` でロード
- サジェスション機能のみ有効、パネルは無効化

**Copilot Chat**
- `CopilotC-Nvim/CopilotChat.nvim` を `lazy = false` で即座にロード
- 右側に縦分割（幅50）で常時表示
- `VimEnter` 後に自動オープン（`vim.g.copilot_chat_autostart` で制御可能）

```lua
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
    -- ウィンドウ幅固定
    vim.api.nvim_create_autocmd('FileType', {
      pattern = 'copilot-chat',
      callback = function(ev)
        local w = vim.fn.bufwinid(ev.buf)
        if w > 0 then vim.api.nvim_win_set_option(w, 'winfixwidth', true) end
      end,
    })
    -- VimEnter で自動オープン
    vim.api.nvim_create_autocmd('VimEnter', {
      once = true,
      callback = function()
        if vim.g.copilot_chat_autostart ~= false then
          vim.schedule(function()
            local target_win = nil
            for _, w in ipairs(vim.api.nvim_list_wins()) do
              local ft = vim.api.nvim_buf_get_option(vim.api.nvim_win_get_buf(w), 'filetype')
              if ft ~= 'copilot-chat' and ft ~= 'neo-tree' then
                target_win = w
                break
              end
            end
            if target_win then vim.api.nvim_set_current_win(target_win) end
            pcall(require('CopilotChat').open)
            if target_win and vim.api.nvim_win_is_valid(target_win) then
              vim.api.nvim_set_current_win(target_win)
            end
          end)
        end
      end,
    })
    -- キーマップ
    vim.keymap.set('n', '<leader>co', '<Cmd>CopilotChatToggle<CR>', { desc = 'Copilot Chat' })
    vim.keymap.set('n', '<leader>cB', function()
      require('CopilotChat').ask('このバッファについて説明', { selection = require('CopilotChat.select').buffer })
    end, { desc = 'Copilot: バッファ質問' })
    vim.keymap.set('v', '<leader>cv', function()
      require('CopilotChat').ask('この選択について説明', { selection = require('CopilotChat.select').visual })
    end, { desc = 'Copilot: 選択質問' })
  end,
},
```

### 2. Neo-tree ダブルクリック処理の改善（neo-tree.lua）

ダブルクリック時に以下の処理を追加：
- 実ファイル/ディレクトリが存在する場合のみ開く
- メッセージノードや空白クリックでは何もしない
- **Copilot Chat / Neo-tree 以外のウィンドウへフォーカスを移してから開く**（ファイルが Copilot Chat ペインで開かれるのを防止）

```lua
['<2-LeftMouse>'] = function(state)
  local node = state.tree:get_node()
  if not node or not node.path or node.type == 'message' then
    return
  end

  -- Copilot Chat や Neo-tree 以外のウィンドウを選んでおく
  for _, w in ipairs(vim.api.nvim_list_wins()) do
    local buf = vim.api.nvim_win_get_buf(w)
    if vim.api.nvim_buf_is_valid(buf) then
      local ft = vim.api.nvim_buf_get_option(buf, 'filetype')
      if ft ~= 'copilot-chat' and ft ~= 'neo-tree' then
        vim.api.nvim_set_current_win(w)
        break
      end
    end
  end

  require('neo-tree.sources.filesystem.commands').open(state)
end,
```

---

## ウィンドウレイアウト管理の考え方

### 問題点（解決前）
- Copilot Chat ペインにフォーカスがあると、他の操作（Telescope等）でファイルが Copilot ペインに載る
- Neo-tree でダブルクリック後、Copilot ペインが消える、または Copilot に侵食される
- 空白クリックで謎のメッセージノード（lazy-lock.json_hidden_message等）が表示される

### 解決策
1. **Copilot Chat を `winfixwidth` で固定** → 幅が勝手に変わらない
2. **自動オープン時に target_win を選定** → Neo-tree/Copilot Chat 以外のウィンドウを使用
3. **Neo-tree ダブルクリック時に事前フォーカス移動** → ファイルが正しいウィンドウで開く
4. **ダブルクリックの入力検証** → 実ノードのみ処理、メッセージ/空白は無視

---

## 使い方

### 初期化
```bash
# 初回プラグイン同期
nvim +"Lazy! sync" +qa

# Copilot 認証（初回のみ）
nvim
# Neovim内で
:Copilot auth
# → GitHub ログイン後、確認
:Copilot status
```

### キーマップ
| キー | 機能 |
|------|------|
| `<leader>co` | Copilot Chat ペイン開閉 |
| `<leader>cB` | 現バッファを文脈に質問 |
| `v` + `<leader>cv` | 選択範囲を文脈に質問 |

### オプション
**自動起動の無効化:**
```lua
vim.g.copilot_chat_autostart = false
```

---

## 修正ファイル

| ファイル | 変更内容 |
|---------|---------|
| `init.lua` | Copilot + Copilot Chat プラグイン追加、ウィンドウ管理の初期化 |
| `lua/kickstart/plugins/neo-tree.lua` | ダブルクリック処理を改善（ウィンドウ選択、入力検証） |

---

## 期待される動作

✓ Neovim 起動時に右側に Copilot Chat ペインが自動表示  
✓ Copilot Chat ペインの幅が固定（50）される  
✓ Neo-tree からのファイルオープンが常に正しいウィンドウで実行される  
✓ 空白クリックやメッセージノードクリックでファイルが開かない  
✓ Copilot ペイン内でダブルクリックしても消えない  

---

## 今後への課題

- Telescope との連携（バッファピッカーで選択 → 質問）は複雑だったため一旦未実装
- Copilot Agents のような自律実行機能は Neovim では標準未提供

---

## 関連リンク
- [CopilotChat.nvim](https://github.com/CopilotC-Nvim/CopilotChat.nvim)
- [copilot.lua](https://github.com/zbirenbaum/copilot.lua)
- [Neo-tree.nvim](https://github.com/nvim-neo-tree/neo-tree.nvim)

---

**記録作成日**: 2026-01-11
