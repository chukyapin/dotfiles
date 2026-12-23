-- File explorer
require("oil").setup({
  columns = {
    "icon",
    -- { "permissions", highlight = "Type" },
    -- { "size", highlight = "String" },
    -- { "mtime", highlight = "Keyword" },
  },
  keymaps = {
    ["<C-m>"] = { "actions.select" },
    ["<C-i>"] = { "actions.parent" },
    ["q"] = { "actions.close" },
    ["|"] = { "actions.select", opts = { vertical = true } },
    ["_"] = { "actions.select", opts = { horizontal = true } },
    -- gd で詳細列（permissions / size / mtime）の表示を切り替え
    ["oi"] = {
      desc = "Toggle file detail view",
      callback = function()
        detail = not detail
        if detail then
          require("oil").set_columns({
            "icon",
            { "permissions", highlight = "Type" },
            { "size", highlight = "String" },
            { "mtime", highlight = "Keyword" },
          })
        else
          require("oil").set_columns({ "icon" })
        end
      end,
    },
  },
  view_options = {
    show_hidden = true,
  },
  float = {
    border = "rounded",
    win_options = {
      winblend = 0,
    },
    max_width = 200,
  },
  preview_win = {
    update_on_cursor_moved = true,
  },
  lsp_file_methods = {
    enabled = true,
    timeout_ms = 1000,
    autosave_changes = true,
  },
})

require("quicker").setup({})
require("bqf").setup({
  func_map = {
    send_to_quickfix_list = "<fn-o>",
    openc = "<CR>",
    open = "o",
    split = "_",
    vsplit = "|",
    tabc = "<Space>t",
  },
})

local function grep_to_qf(word)
  if not word or word == "" then
    return
  end
  vim.cmd("silent grep! " .. vim.fn.shellescape(word))
  if #vim.fn.getqflist() == 0 then
    vim.notify("No matches: " .. word, vim.log.levels.WARN)
    return
  end
  vim.cmd("botright copen")
end

vim.keymap.set("n", "<leader>sg", function()
  grep_to_qf(vim.fn.input("grep: "))
end, { desc = "Grep → quickfix (bqf)" })

vim.keymap.set("n", "<leader>sw", function()
  grep_to_qf(vim.fn.expand("<cword>"))
end, { desc = "Grep word → quickfix (bqf)" })

require("copilot").setup({
  suggestion = {
    auto_trigger = true,
    keymap = {
      accept = "<C-l>",
      accept_word = "<M-l>",
      accept_line = "<M-S-l>",
      next = "<M-]>",
      prev = "<M-[>",
      dismiss = "<C-]>",
    },
  },
  filetypes = {
    markdown = true,
    help = true,
  },
})

require("noice").setup({})

require("nvim-ts-autotag").setup({
  ft = { "html", "vue", "svelte", "tsx" },
  opts = {
    opts = {
      enable_cloe = false,
      enable_rename = true,
      enable_close_on_slash = true,
    },
  },
})
