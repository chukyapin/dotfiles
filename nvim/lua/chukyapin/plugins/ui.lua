local icons = Chukyapin.icons
local lualine_utils = require("chukyapin.utils.lualine")
local lazygit_utils = require("chukyapin.utils.lazygit")
local glow = require("undo-glow")
local map = vim.keymap.set

require("tokyonight").setup({
  transparent = true,
  styles = {
    sidebars = "transparent",
    floats = "transparent",
  },
})
vim.cmd.colorscheme("tokyonight")

require("mini.icons").setup()
require("mini.icons").mock_nvim_web_devicons()

-- Custom tabline setup
require("chukyapin.utils.tabline").setup()
vim.o.showtabline = 1
vim.o.tabline = "%!v:lua.require('chukyapin.utils.tabline').render()"

require("snacks").setup({
  indent = { enabled = true },
  scroll = { enabled = false },
  dashboard = {
    sections = {
      { section = "header" },
      {
        pane = 2,
        section = "terminal",
        cmd = "colorscript -e square",
        height = 6,
        padding = 2,
      },
      { section = "keys", gap = 3, padding = 3 },
      {
        pane = 2,
        icon = " ",
        desc = "Browse Repo",
        padding = 2,
        key = "b",
        action = function()
          Snacks.gitbrowse()
        end,
      },
      function()
        local in_git = Snacks.git.get_root() ~= nil
        local cmds = {
          {
            title = "Open Issuse",
            cmd = "gh issue list -L 3",
            key = "i",
            action = function()
              vim.fn.jobstart("gh issue list --web", { detach = true })
            end,
            icon = " ",
            height = 5,
          },
          {
            icon = " ",
            title = "Open PRs",
            cmd = "gh pr list -L 3",
            key = "P",
            action = function()
              vim.fn.jobstart("gh pr list --web", { detach = true })
            end,
            height = 5,
          },
          {
            icon = " ",
            title = "Git Status",
            cmd = "git --no-pager diff --stat -B -M -C",
            height = 7,
          },
        }
        return vim.tbl_map(function(cmd)
          return vim.tbl_extend("force", {
            pane = 2,
            section = "terminal",
            enabled = in_git,
            padding = 2,
            ttl = 5 * 60,
            indent = 3,
          }, cmd)
        end, cmds)
      end,
    },
  },

  picker = {
    enabled = true,
    sources = {
      files = { hidden = true },
      grep = { hidden = true },
    },
    layouts = {
      default = { layout = { width = 0.9, height = 0.9 } },
    },
  },
  notifier = { enabled = true },
  statuscolumn = { enabled = true },
  words = { enabled = true },
  lazygit = {
    enabled = true,
    configure = true, -- auto-sets nvim-remote preset & syncs theme
    config = {
      -- Open files selected in lazygit in the pane it was launched from,
      -- instead of the nvim-remote preset's new tab. See utils/lazygit.lua.
      os = {
        edit = lazygit_utils.edit_command(),
        editAtLine = lazygit_utils.edit_command({ at_line = true }),
      },
    },
    theme = {
      activeBorderColor = { fg = "WarningMsg", bold = true },
    },
  },
})

-- require("tiny-cmdline").setup({
--   position = {
--     y = "20%",
--   },
-- })

require("lualine").setup({
  options = {
    theme = "auto",
    globalstatus = true,
    disabled_filetypes = { statusline = { "dashboard", "alpha", "ministarter", "snacks_dashboard" } },
    refresh = {
      events = {
        "WinEnter",
        "BufEnter",
        "BufWritePost",
        "SessionLoadPost",
        "FileChangedShellPost",
        "VimResized",
        "Filetype",
        "CursorMoved",
        "CursorMovedI",
        "ModeChanged",
        -- Macro
        "RecordingEnter",
        "RecordingLeave",
      },
    },
  },
  sections = {
    lualine_a = { "mode" },
    lualine_b = { "branch" },

    lualine_c = {
      lualine_utils.root_dir(),
      { "filetype", icon_only = true, separator = "", padding = { left = 1, right = 0 } },
      {
        lualine_utils.pretty_path({
          length = 0,
          relative = "cwd",
          modified_hl = "MatchParen",
          directory_hl = "",
          filename_hl = "Bold",
          modified_sign = "",
          readonly_icon = " 󰌾 ",
        }),
      },
    },
    lualine_x = {
      lualine_utils.macro_recording(),
      {
        "diagnostics",
        symbols = {
          error = icons.diagnostics.Error,
          warn = icons.diagnostics.Warn,
          info = icons.diagnostics.Info,
          hint = icons.diagnostics.Hint,
        },
      },
      {
        "diff",
        symbols = {
          added = icons.git.added,
          modified = icons.git.modified,
          removed = icons.git.removed,
        },
        source = function()
          local gitsigns = vim.b.gitsigns_status_dict
          if gitsigns then
            return {
              added = gitsigns.added,
              modified = gitsigns.changed,
              removed = gitsigns.removed,
            }
          end
        end,
      },
    },
    lualine_y = {
      { "progress", separator = " ", padding = { left = 1, right = 1 } },
    },
    lualine_z = {
      { "location", padding = { left = 1, right = 1 } },
    },
  },
})

require("incline").setup({
  window = {
    margin = { vertical = 0, horizontal = 1 },
    zindex = 10,
  },
  hide = {
    cursorline = "smart",
  },
  render = function(props)
    local filename = vim.fn.fnamemodify(vim.api.nvim_buf_get_name(props.buf), ":t")
    if vim.bo[props.buf].modified then
      filename = "[+] " .. filename
    end

    local icon, hl = MiniIcons.get("file", filename)
    return { { icon, group = hl }, { " " }, { filename } }
  end,
})

require("codediff").setup({
  explorer = {
    width = 50,
    auto_open_on_cursor = true,
    view_mode = "tree", -- "list" or "tree"
    line_stats = {
      enabled = true,
    },
  },
  diff = {
    compact = true,
    compact_context_lines = 8,
    compact_sync_folds = true, -- open/close folds in both panes together
  },
  keymaps = {
    view = {},
  },
})

vim.diagnostic.config({
  underline = true,
  update_in_insert = false,
  virtual_text = {
    spacing = 4,
    source = "if_many",
    prefix = "●",
    format = function(diagnostic)
      return string.format("%s (%s: %s)", diagnostic.message, diagnostic.source, diagnostic.code)
    end,
  },
  severity_sort = true,
  signs = {
    text = {
      [vim.diagnostic.severity.ERROR] = icons.diagnostics.Error,
      [vim.diagnostic.severity.WARN] = icons.diagnostics.Warn,
      [vim.diagnostic.severity.HINT] = icons.diagnostics.Hint,
      [vim.diagnostic.severity.INFO] = icons.diagnostics.Info,
    },
  },
})

glow.setup({
  animation = {
    enabled = true,
    duration = 300,
    animation_type = "zoom",
    window_scoped = true,
  },
  highlenghts = {
    undo = { hl_color = { bg = "#693232" } },
    redo = { hl_color = { bg = "#2F4640" } },
    yank = { hl_color = { bg = "#7A683A" } },
    paste = { hl_color = { bg = "#325B5B" } },
    comment = { hl_color = { bg = "#7A5A3D" } },
  },
  priority = 2048 * 3,
})

map("n", "u", glow.undo, { desc = "Undo with highlight" })
map("n", "U", glow.redo, { desc = "Redo with highlight" })
map("n", "p", glow.paste_below, { desc = "Paste below with highlight" })
map("n", "P", glow.paste_above, { desc = "Paste above with highlight" })
map({ "n", "x" }, "gc", function()
  local pos = vim.fn.getpos(".")
  vim.schedule(function()
    vim.fn.setpos(".", pos)
  end)
  return glow.comment()
end, { expr = true, desc = "Toggle comment with highlight" })
map("o", "gc", glow.comment_textobject, { desc = "Comment textobject with highlight" })
map("n", "gcc", glow.comment_line, { expr = true, desc = "Toggle comment line with highlight" })
