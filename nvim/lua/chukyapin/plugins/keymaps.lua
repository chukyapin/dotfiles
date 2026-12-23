local keymap = vim.keymap

local map = function(keymaps)
  for _, keymap_entry in ipairs(keymaps) do
    local lhs = keymap_entry[1]
    local rhs = keymap_entry[2]
    local mode = keymap_entry.mode or "n"
    local opts = {
      desc = keymap_entry.desc,
      silent = keymap_entry.silent ~= false,
      noremap = keymap_entry.noremap ~= false,
      expr = keymap_entry.expr,
      nowait = keymap_entry.nowait,
      buffer = keymap_entry.buffer,
    }
    keymap.set(mode, lhs, rhs, opts)
  end
end

-- Oil - File explorer
map({
  {
    "<leader>o",
    function()
      require("oil").open_float(nil, { preview = {} })
    end,
    desc = "Toggle file explorer",
  },
})

-- LSP
local Snacks = require("snacks")
map({
  -- { "gd", vim.lsp.buf.definition, desc = "Goto Definition" },
  -- {
  -- 	"gr",
  -- 	vim.lsp.buf.references,
  -- 	desc = "References",
  -- 	nowait = true,
  -- },
  {
    "gI",
    function()
      local clients = vim.lsp.get_clients({ bufnr = 0, name = "vtsls" })
      if #clients > 0 then
        local params = vim.lsp.util.make_position_params(0, "utf-16")
        clients[1]:request("workspace/executeCommand", {
          command = "typescript.goToSourceDefinition",
          arguments = { params.textDocument.uri, params.position },
        }, function(err, result)
          if err then
            vim.notify("goToSourceDefinition: " .. err.message, vim.log.levels.ERROR)
            return
          end
          if result and #result > 0 then
            vim.lsp.util.show_document(result[1], "utf-16", { focus = true })
          else
            vim.notify("No source definition found", vim.log.levels.INFO)
          end
        end, 0)
      else
        vim.lsp.buf.implementation()
      end
    end,
    desc = "Goto Source Definition / Implementation",
  },
  -- { "gy", vim.lsp.buf.type_definition, desc = "Goto T[y]pe Definition" },
  -- { "gD", vim.lsp.buf.declaration, desc = "Goto Declaration" },
  {
    "<C-y>d",
    function()
      Snacks.picker.lsp_definitions({ jump = { reuse_win = false } })
    end,
    desc = "LSP Goto Definition",
  },
  {
    "<C-y>ls",
    function()
      Snacks.picker.lsp_symbols({
        layout = "ivy",
      })
    end,
  },
  { "gD", Snacks.picker.lsp_declarations, desc = "LSP Goto Declaration" },
  { "gy", Snacks.picker.lsp_type_definitions, desc = "LSP Goto T[y]pe Definition" },
  { "gr", Snacks.picker.lsp_references, desc = "LSP Goto Definition" },
  { "K", vim.lsp.buf.hover, desc = "Hover" },
  { "gK", vim.lsp.buf.signature_help, desc = "Signature Help" },
  {
    "<C-k>",
    vim.lsp.buf.signature_help,
    desc = "Signature Help",
    mode = "i",
  },
  {
    "<C-j>",
    function()
      vim.diagnostic.jump({ count = 1, float = true })
    end,
    desc = "Jump to next diagnostic",
    mode = "n",
  },
  {
    "<leader>ca",
    vim.lsp.buf.code_action,
    desc = "Code Action",
    mode = { "n", "x" },
  },
  { "<lealer>cr", vim.lsp.buf.rename, desc = "Rename" },
  {
    "<leader>f",
    function()
      require("conform").format()
    end,
    desc = "Format code",
    mode = { "n", "x" },
  },
})

-- Snacks
map({
  { "<leader>cl", Snacks.picker.lsp_config, desc = "Lsp Info" },
  { "<leader>cR", Snacks.rename.rename_file, desc = "Rename File" },
  { "<C-y>f", Snacks.picker.files, desc = "Find files" },
  {
    "<C-y>p",
    function()
      Snacks.picker.pickers()
    end,
  },
  {
    "<C-y>s",
    function()
      Snacks.picker.smart()
    end,
  },
  { "<C-y>g", Snacks.picker.grep, desc = "Live grep" },
  {
    "<C-y>w",
    function()
      Snacks.picker.grep_word()
    end,
  },
  {
    "<C-y><Space>f",
    mode = { "n", "i" },
    function()
      local curdir = vim.bo.filetype == "oil" and require("oil").get_current_dir() or vim.fn.expand("%:p:h")
      Snacks.picker.files({
        dirs = { curdir },
        layout = "ivy",
      })
    end,
    silent = true,
  },
  { ";;", Snacks.picker.resume, desc = "Resume picker" },
  {
    -- "\\\\",
    "<C-y>b",
    function()
      Snacks.picker.buffers({
        confirm = function(picker, item)
          picker:close()
          if not item then
            return
          end
          -- If the buffer is already shown in a window (any tab),
          -- jump to that window instead of opening it here.
          vim.schedule(function()
            for _, tab in ipairs(vim.api.nvim_list_tabpages()) do
              for _, win in ipairs(vim.api.nvim_tabpage_list_wins(tab)) do
                if vim.api.nvim_win_get_buf(win) == item.buf then
                  vim.api.nvim_set_current_tabpage(tab)
                  vim.api.nvim_set_current_win(win)
                  return
                end
              end
            end
            vim.api.nvim_set_current_buf(item.buf)
          end)
        end,
      })
    end,
    desc = "List buffers",
  },
  -- { ";e", Snacks.picker.diagnostics, desc = "Diagnostics" },
  { "<C-y>e", Snacks.picker.diagnostics, desc = "Diagnostics" },
  { ";c", Snacks.picker.lsp_incoming_calls, desc = "LSP incoming calls" },
  { "<C-y>n", Snacks.picker.notifications, desc = "Notifications" },
  {
    "<localleader>g",
    function()
      require("chukyapin.utils.lazygit").open()
    end,
    desc = "Lazygit",
  },
  {
    "<localleader>b",
    function()
      Snacks.picker.git_branches({ layout = "select" })
    end,
    desc = "Branches",
  },
  {
    "<localleader>h",
    Snacks.picker.git_diff,
    desc = "Git Diff (Hunks)",
  },

  {
    "<localleader>s",
    function()
      Snacks.picker.git_status()
    end,
  },
  {
    "<localleader>l",
    function()
      Snacks.picker.git_log_line()
    end,
    silent = true,
  },
  {
    "<localleader>d",
    function()
      Snacks.picker.git_diff()
    end,
    silent = true,
  },
  {
    "<localleader>f",
    function()
      Snacks.picker.git_log_file()
    end,
    silent = true,
  },
  -- {
  --   "<localleader>e",
  --   mode = { "n", "i" },
  --   function()
  --     git_recent.picker({ max_commit_count = 30 })
  --   end,
  --   silent = true,
  -- },
  {
    "]]",
    function()
      Snacks.words.jump(vim.v.count1)
    end,
    desc = "Next Reference",
    mode = { "n", "t" },
  },
  {
    "[[",
    function()
      Snacks.words.jump(-vim.v.count1)
    end,
    desc = "Prev Reference",
    mode = { "n", "t" },
  },
})

-- Gitsigns
map({
  {
    "<leader>gb",
    function()
      require("gitsigns").blame_line()
    end,
    desc = "Blame current line",
  },
  {
    "<leader>gB",
    function()
      require("gitsigns").blame()
    end,
    desc = "Blame buffer",
  },
  {
    "<leader>go",
    function()
      local async = require("gitsigns.async")
      local cache = require("gitsigns.cache").cache

      async.run(function()
        local bufnr = vim.api.nvim_get_current_buf()
        local lnum = vim.api.nvim_win_get_cursor(0)[1]
        local bcache = cache[bufnr]
        if not bcache then
          return
        end

        bcache:get_blame(lnum)
        local blame = bcache.blame
        if not blame or not blame.entries or not blame.entries[lnum] then
          return
        end

        local info = blame.entries[lnum]
        local sha = info.commit.sha

        -- Check if uncommitted (sha is all zeros)
        if tonumber("0x" .. sha:sub(1, 8)) == 0 then
          vim.notify("Line not committed yet", vim.log.levels.WARN)
          return
        end

        vim.cmd.tabnew()
        require("gitsigns.actions.diffthis").show(bufnr, sha, info.filename)
        async.schedule()
        pcall(vim.api.nvim_win_set_cursor, 0, { info.orig_lnum or lnum, 0 })
      end)
    end,
    desc = "Open file from blamed commit",
  },
  {
    "<leader>gs",
    function()
      local gs = require("gitsigns")
      if #(gs.get_hunks() or {}) > 0 then
        gs.stage_buffer()
      else
        gs.reset_buffer_index()
      end
    end,
    desc = "Toggle stage buffer",
  },
  {
    "<leader>gh",
    function()
      require("gitsigns").stage_hunk()
    end,
    desc = "Toggle stage hunk",
  },
})

-- MiniDiff
map({
  {
    "<leader>gd",
    function()
      local MiniDiff = require("mini.diff")
      MiniDiff.toggle_overlay()
    end,
    desc = "Toggle MiniDiff overlay",
  },
})

-- CodeDiff
map({
  { "<leader>dv", "<cmd>CodeDiff<cr>", desc = "Toggle CodeDiff" },
  -- File history
  { "<leader>dh", "<cmd>CodeDiff history %<cr>", desc = "File history (current file)" },
  { "<leader>dH", "<cmd>CodeDiff history<cr>", desc = "File history (repo)" },
})

-- lasterisk
vim.keymap.set("n", "*", function()
  require("lasterisk").search()
end, { desc = "Search word (stay cursor)" })

vim.keymap.set({ "n", "x" }, "g*", function()
  require("lasterisk").search({ is_whole = false })
end, { desc = "Search partial (stay cursor)" })
