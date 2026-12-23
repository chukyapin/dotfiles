-- vim.pack.add を呼ぶ前に記述してください
vim.api.nvim_create_autocmd("PackChanged", {
  callback = function(ev)
    local name, kind = ev.data.spec.name, ev.data.kind
    if name == "markdown-preview.nvim" and (kind == "install" or kind == "update") then
      -- プラグインをロードしてからインストール関数を実行
      vim.cmd.packadd("markdown-preview.nvim")
      vim.fn["mkdp#util#install"]()
    end
  end,
})

-- Basic autocommmands
local augroup = vim.api.nvim_create_augroup("UserConfig", {})

-- Turn off paste mode when leaving insert
vim.api.nvim_create_autocmd("InsertLeave", {
  group = augroup,
  pattern = "*",
  command = "set nopaste",
})

-- Highlight the currnt line on only the active buffer
local cursorline_group = vim.api.nvim_create_augroup("CursorLine", { clear = true })
vim.api.nvim_create_autocmd({ "VimEnter", "WinEnter", "BufWinEnter" }, {
  group = cursorline_group,
  pattern = "*",
  command = "setlocal cursorline",
})
vim.api.nvim_create_autocmd("WinLeave", {
  group = cursorline_group,
  pattern = "*",
  command = "setlocal nocursorline",
})

-- Custom filetypes
vim.filetype.add({
  extension = {
    mjml = "html",
  },
})

-- Highlight ynak
vim.api.nvim_create_autocmd("TextYankPost", {
  desc = "Highlight when yanking (copying) text",
  callback = function()
    if vim.v.event.operator == "y" then
      require("undo-glow").yank()
    end
  end,
})
