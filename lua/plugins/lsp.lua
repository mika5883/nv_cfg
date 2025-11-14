return {
  -- Mason: installer for language servers
  {
    "williamboman/mason.nvim",
    config = true,
  },

  -- Mason-LSP bridge
  {
    "williamboman/mason-lspconfig.nvim",
    dependencies = { "williamboman/mason.nvim" },
    config = function()
      require("mason-lspconfig").setup({
        ensure_installed = { "pyright", "ts_ls", "clangd", "lua_ls" },
        automatic_installation = true,
      })
    end,
  },

  -- Autocompletion engine
  {
    "saghen/blink.cmp",
    version = "1.*", -- prebuilt binary, fastest
    config = function()
      local cmp = require("blink.cmp")
      cmp.setup({
        completion = {
          documentation = { auto_show = false }, -- on-demand docs only
          menu = { border = "rounded" },
        },
        sources = {
          default = { "lsp", "path", "snippets", "buffer" },
        },
      })

      -- Expose LSP capabilities globally for later use
      vim.g.blink_capabilities = cmp.get_lsp_capabilities()
    end,
  },

  -- LSP setup using the new nvim 0.11 API
  {
    "neovim/nvim-lspconfig",
    dependencies = {
      "williamboman/mason-lspconfig.nvim",
      "saghen/blink.cmp",
    },
    config = function()
      -- LSP servers configuration
      local servers = {
        pyright = {
          cmd = { "pyright-langserver", "--stdio" },
          root_patterns = { "pyproject.toml", "setup.py", "setup.cfg", "requirements.txt" },
        },
        ts_ls = {
          cmd = { "typescript-language-server", "--stdio" },
          root_patterns = { "package.json", "tsconfig.json", ".git" },
        },
        clangd = {
          cmd = { "clangd" },
          root_patterns = { "compile_commands.json", ".git" },
        },
        lua_ls = {
          cmd = { "lua-language-server" },
          root_patterns = { ".git", ".editorconfig" },
          settings = {
            Lua = {
              diagnostics = { globals = { "vim" } },
              workspace = { checkThirdParty = false },
            },
          },
        },
      }

      for name, opts in pairs(servers) do
        vim.lsp.config(name, {
          cmd = opts.cmd,
          root_dir = vim.fs.dirname(vim.fs.find(opts.root_patterns, { upward = true })[1] or vim.loop.cwd()),
          capabilities = vim.g.blink_capabilities,
        })
        vim.lsp.enable(name)
      end

      -- Core LSP keymaps
      local map = vim.keymap.set
      local opts = { noremap = true, silent = true }

      map("n", "K", vim.lsp.buf.hover, opts)
      map("n", "gd", vim.lsp.buf.definition, opts)
      map("n", "gr", vim.lsp.buf.references, opts)
      map("n", "<leader>rn", vim.lsp.buf.rename, opts)
      map("n", "<leader>ca", vim.lsp.buf.code_action, opts)
      map("n", "[d", vim.diagnostic.goto_prev, opts)
      map("n", "]d", vim.diagnostic.goto_next, opts)

      -- On-demand signature help in insert mode
      map("i", "<C-k>", vim.lsp.buf.signature_help, opts)
    end,
  },

  -- Optional signature help plugin (on-demand only)
  {
    "ray-x/lsp_signature.nvim",
    event = "VeryLazy",
    config = function()
      require("lsp_signature").setup({
        hint_enable = false,      -- disable inline hints
        floating_window = false,  -- no automatic popup
        toggle_key = "<C-k>",     -- same as manual trigger
      })
    end,
  },
}

