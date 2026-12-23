require("mason").setup()
require("mason-tool-installer").setup({
  ensure_installed = {
    "copilot-language-server",
    "emmet-ls",
    "eslint-lsp",
    "html-lsp",
    "tree-sitter-cli",
    "lua-language-server",
    "markdown-oxide",
    "selene",
    "shellcheck",
    "shfmt",
    "stylua",
    "tailwindcss-language-server",
    "oxlint",
    "oxfmt",
    "prettier",
    "prettierd",
    "vtsls",
    "rust-analyzer",
  },
  auto_update = false,
  run_on_start = true,
})

local capabilities = {
  workspace = {
    fileOperations = {
      didRename = true,
      willRename = true,
    },
    didChangeWatchfedFiles = {
      dynamicRegistration = true,
    },
  },
}

vim.lsp.config("*", {
  capabilities = require("blink.cmp").get_lsp_capabilities(capabilities),
})

vim.lsp.enable({
  "eslint",
  "emmet_ls",
  "oxlint",
  "lua_ls",
  "markdown_oxide",
  "html",
  "cssls",
  "vtsls",
  "tailwindcss",
  "glsl_analyzer",
  "rust_analyzer",
})
