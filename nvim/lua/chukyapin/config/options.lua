-- Basic settings
vim.opt.number = true
vim.opt.relativenumber = true
vim.opt.title = true
vim.opt.cursorline = true
vim.opt.wrap = false
vim.opt.scrolloff = 100
vim.opt.sidescrolloff = 8
vim.opt.fileencodings = "utf-8,sjis"

--  Indentation settings
vim.opt.tabstop = 2 -- Tab width
vim.opt.shiftwidth = 0 -- Indentation width
vim.opt.softtabstop = 2 -- Soft tab stop
vim.opt.expandtab = true
vim.opt.smartindent = true -- Smart auto-indenting

-- Search settings
vim.opt.ignorecase = true -- Ignore case in search patterns
vim.opt.smartcase = true -- Case-sensitive search if uppercase letters are used

-- Visual settings
vim.opt.termguicolors = true -- Enable true color support
vim.opt.signcolumn = "yes" -- Always show the sign column
vim.opt.showmatch = true -- Highlight matching parentheses
vim.opt.matchtime = 2
vim.opt.cmdheight = 0 -- Hide command line when not in use
vim.opt.completeopt = "menuone,noinsert,noselect" -- Completion options
vim.opt.pumheight = 10 -- Height of the popup menu
vim.opt.pumblend = 10 -- Transparency of the popup menu
vim.opt.winborder = "rounded" -- Rounded window borders
vim.opt.laststatus = 3
-- 0（不透明）〜 100（完全透明）で指定（15〜30 程度が見やすい
vim.opt.pumblend = 40
vim.opt.winblend = 40

-- File handling settings
vim.opt.writebackup = false -- Disable backup files
vim.opt.swapfile = false -- Disable swap files
vim.opt.undofile = true -- Enable undo files
vim.opt.undodir = vim.fn.expand("~/.cache/nvim/undodir") -- Undo directory
vim.opt.updatetime = 300 -- Faster completion
vim.opt.timeoutlen = 500 -- Key tiimeout duration
vim.opt.ttimeoutlen = 0 -- Key code timeout
vim.opt.exrc = true -- Load a trusted .nvim.lua from the current directory

-- Behavior settings
vim.opt.iskeyword:append("-") -- Treat dash as part of word
vim.opt.path:append("**") -- Include subdirectories in search
vim.opt.wildignore:append({ "*/node_modules/*" }) -- Ignore node_modules
vim.opt.mouse = "" -- Disable mouse support
vim.opt.clipboard:append("unnamedplus") -- Use system clipboard

-- Cursor settings
vim.opt.guicursor =
  "n-v-c:block,i-ci-ve:ver25,r-cr:hor20,o:hor50,a:blinkwait700-blinkoff400-blinkon250-Cursor/lCursor,sm:block-blinkwait175-blinkoff150-blinkon175"

-- Folding settings
vim.opt.foldmethod = "expr" -- Use expression for folding
vim.opt.foldexpr = "v:lua.vim.treesitter.foldexpr()" -- Use treesitter for folding
vim.opt.foldlevel = 99 -- Start with all folds open

-- Split behavior
vim.opt.splitbelow = true -- Horizontal splits go below
vim.opt.splitright = true -- Vertical splits go right
vim.opt.inccommand = "split"

-- Key mappings
vim.g.mapleader = " " -- Set leader key to space
vim.g.maplocalleader = "," -- Set local leader key (NEW)

-- Built-in netrw
vim.g.netrw_keepdir = 0 -- Keep the current directory and the browsing directory synced
vim.g.netrw_localcopydircmd = "cp -r" -- Enable recursive copy of directories

-- Command-line completion
vim.opt.wildmode = "longest:full,full"
vim.opt.wildignore:append({ "*.o", "*.obj", "*.pyc", "*.class", "*.jar" })

-- Diff view
vim.opt.fillchars:append("diff:╱")

-- For floating cmdline and messages
require("vim._core.ui2").enable({
  enable = true,
  msg = {
    targets = {
      [""] = "msg",
      empty = "cmd",
      bufwrite = "msg",
      confirm = "cmd",
      emsg = "pager",
      echo = "msg",
      echomsg = "msg",
      echoerr = "pager",
      completion = "cmd",
      list_cmd = "pager",
      lua_error = "pager",
      lua_print = "msg",
      progress = "pager",
      rpc_error = "pager",
      quickfix = "msg",
      search_cmd = "cmd",
      search_count = "cmd",
      shell_cmd = "pager",
      shell_err = "pager",
      shell_out = "pager",
      shell_ret = "msg",
      undo = "msg",
      verbose = "pager",
      wildlist = "cmd",
      wmsg = "msg",
      typed_cmd = "cmd",
    },
    cmd = { height = 0.5 },
    dialog = { height = 0.5 },
    msg = { height = 0.3, timeout = 5000 },
    pager = { height = 0.5 },
  },
})
