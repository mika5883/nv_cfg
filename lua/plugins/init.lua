return {
  -- File Tree
  { 
    "nvim-neo-tree/neo-tree.nvim", 
    branch = "v3.x",
    dependencies = { 
      "nvim-lua/plenary.nvim", 
      "MunifTanjim/nui.nvim", 
      "nvim-tree/nvim-web-devicons"
    } 
  },

  -- LSP
  { "neovim/nvim-lspconfig" },

  -- Autocompletion
  { "saghen/blink.cmp", version = '1.*' },

  -- Treesitter
  { "nvim-treesitter/nvim-treesitter", branch="master", lazy=false, build = ":TSUpdate", 
    opts = function(_, opts)
    opts.highlight = opts.highlight or {}
    if type(opts.ensure_installed) == "table" then
      vim.list_extend(opts.ensure_installed, { "bibtex", "latex" })
    end
    if type(opts.highlight.disable) == "table" then
      vim.list_extend(opts.highlight.disable, { "latex" })
    else
      opts.highlight.disable = { "latex" }
    end
  end,
    },

  -- Fuzzy Finder
  { "nvim-telescope/telescope.nvim", dependencies = { "nvim-lua/plenary.nvim" } },

  -- File Explorer (buffer style)
  { "stevearc/oil.nvim" },

  -- Formatting
  { "nvimtools/none-ls.nvim" },

  -- Dashboard (updated repo)
  { "nvimdev/dashboard-nvim" },

  -- Theme 
  {
    "folke/tokyonight.nvim",
    lazy = false,
    priority = 1000,
    opts = {},
  },

  -- Harpoon
  {"ThePrimeagen/harpoon"},

  -- MarkDown Preview
  {
    -- Install markdown preview, use npx if available.
    "iamcco/markdown-preview.nvim",
}
}

