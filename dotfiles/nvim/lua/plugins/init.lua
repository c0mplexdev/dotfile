return {
  {
    "nvim-tree/nvim-tree.lua",
    opts = function(_, opts)
      opts.view = opts.view or {}
      opts.view.width = { min = 30, max = -1, padding = 1 }
    end,
  },

  {
    "stevearc/conform.nvim",
    -- event = 'BufWritePre', -- uncomment for format on save
    opts = require "configs.conform",
  },

  {
    "neovim/nvim-lspconfig",
    config = function()
      require "configs.lspconfig"
    end,
  },

  {
    "mrcjkb/rustaceanvim",
    version = "^6", -- Recommended
    lazy = false,  -- This plugin is already lazy
  },

  -- Telescope override (multi-select + open all selected on Enter)
  {
    "nvim-telescope/telescope.nvim",
    dependencies = {
      "nvim-lua/plenary.nvim",
      "nvim-telescope/telescope-live-grep-args.nvim",
    },
    opts = require "configs.telescope",
  },

  -- test new blink
  -- { import = "nvchad.blink.lazyspec" },
}
