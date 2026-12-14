return {
  "petertriho/nvim-scrollbar",
  event = "VeryLazy",
  opts = {
    providers = {
      search = true, -- v2では標準でオン。nvim-hlslensは不要
    },
    scrollbar = {
      thumb = {
        blend = 50,
        highlight = { bg = "gray" },
      },
    },
  },
}
