vim.cmd.packadd("markdown-preview.nvim")
vim.cmd.packadd("markdown-toc.nvim")
vim.opt_local.conceallevel = 2

if not vim.g.loaded_mtoc_setup then
  vim.g.loaded_mtoc_setup = true
  require("mtoc").setup({
    headings = {
      -- 目次(!<-- toc -->)より上にある見出し(H1タイトルなど)を目次に含めない場合はfalse
      before_toc = false,
    },
    toc_list = {
      -- リストの記号("-"または"*"、番号付きにする場合は"1.")
      markers = "-",
      item_formatter = function(item_info)
        local prefix = item_info.indent .. item_info.marker .. " "
        return prefix .. "[[#" .. item_info.name .. "]]"
      end,
    },
    auto_update = {
      -- ファイル保存時に既存の目次を自動更新する
      enabled = true,
    },
  })
end

local map = vim.keymap.set
local opts = { buffer = 0, silent = true }

-- Preview
map("n", "<C-p>", "<cmd>MarkdownPreviewToggle<CR>", opts)
map("n", "<space>w", "<cmd>noautocmd w<CR>", opts)

-- Daily note
map("n", "<space>dn", "<cmd>LspToday<CR>", opts)

-- Toc
map("n", "<leader>mt", "<cmd>Mtoc<CR>", opts)
map("n", "<leader>t", "<cmd> lua vim.lsp.buf.document_symbol()<CR>")

local function feed(keys)
  local termcodes = vim.api.nvim_replace_termcodes(keys, true, false, true)
  vim.api.nvim_feedkeys(termcodes, "m", false)
end

map("n", "<space>b", function()
  feed("saiW*")
end, opts)

map("n", "<space>@", function()
  feed("saiW`")
end, opts)

-- IME自動切り替え(バッファローカルに設定)
local IME_JP = "com.google.inputmethod.Japanese.base"
local IME_EN = "com.google.inputmethod.Japanese.Roman"
local macism = vim.fn.exepath("macism") ~= "" and "macism" or "/opt/homebrew/bin/macism"

local function ime_on()
  vim.fn.jobstart({ macism, IME_JP }, { detach = true })
end

local function ime_off()
  vim.fn.jobstart({ macism, IME_EN }, { detach = true })
end

local group = vim.api.nvim_create_augroup("MarkdownIME", { clear = false })
vim.api.nvim_clear_autocmds({ group = group, buffer = 0 })

vim.api.nvim_create_autocmd("InsertEnter", {
  group = group,
  buffer = 0,
  callback = ime_on,
})

vim.api.nvim_create_autocmd("InsertLeave", {
  group = group,
  buffer = 0,
  callback = ime_off,
})

-- Treesitter を使って見出し（セクション）単位で折りたたむ設定
vim.wo.foldmethod = "expr"
vim.wo.foldexpr = "v:lua.vim.treesitter.foldexpr()"

-- ファイルを開いた直後はすべての見出しを開いた状態にする（勝手に閉じないようにする）
vim.wo.foldlevel = 99

-- ノーマルモードで Tab を押したとき、折りたたみ可能な行なら開閉する
vim.keymap.set("n", "<Tab>", function()
  if vim.fn.foldlevel(".") > 0 then
    return "za"
  end
  return "<Tab>"
end, { buffer = true, expr = true, silent = true })

-- 1. 折りたたみ行の右側を埋めるハイフン（---）を空白にしてスッキリさせる
vim.opt_local.fillchars:append({ fold = " " })

-- 2. 折りたたみ時のテキストフォーマットを定義
function _G.markdown_foldtext()
  -- 折りたたまれた最初の行（見出し行）を取得し、タブをスペースに変換
  local line = vim.fn.getline(vim.v.foldstart):gsub("\t", string.rep(" ", vim.bo.tabstop))
  -- 折りたたまれている合計行数を計算
  local line_count = vim.v.foldend - vim.v.foldstart + 1

  return string.format("▶ %s     %d lines", line, line_count)
end

vim.opt_local.foldtext = "v:lua.markdown_foldtext()"
