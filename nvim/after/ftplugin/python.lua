local map = vim.keymap.set
local opts = { buffer = 0, noremap = true, silent = true }

local tabwidth = 4
vim.opt_local.expandtab = true
vim.opt_local.tabstop = tabwidth
vim.opt_local.softtabstop = tabwidth
vim.opt_local.shiftwidth = tabwidth

-- " F6: 仮想環境の Python で実行（venv 下を想定）
map("n", "<F6>", ':w<CR>:!./venv/bin/python " % "<CR>', opts)

vim.api.nvim_create_user_command("Marimo", function()
  local file = vim.fn.expand("%:p")
  if file == "" or not file:match("%.py$") then
    vim.notify("Python ファイルで実行してください", vim.log.levels.WARN)
    return
  end
  vim.cmd("write")
  vim.system({ "marimo", "edit", "--watch", file }, { detach = true })
  vim.notify("marimo を起動しました: " .. vim.fn.fnamemodify(file, ":t"))
end, { desc = "Open current file in marimo (--watch)" })

vim.keymap.set("n", "<leader>mm", "<cmd>Marimo<CR>", { desc = "marimo: open current file" })
