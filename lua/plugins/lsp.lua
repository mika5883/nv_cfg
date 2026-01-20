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
        ensure_installed = { "texlab", "pyright", "ts_ls", "clangd", "lua_ls" },
        automatic_installation = true,
      })
    end,
  },

  -- Autocompletion engine
  {
    "saghen/blink.cmp",
    version = "1.*",
    config = function()
      local cmp = require("blink.cmp")
      cmp.setup({
        completion = {
          documentation = { auto_show = false },
          menu = { border = "rounded" },
        },
        sources = {
          default = { "lsp", "path", "snippets", "buffer" },
        },
      })
      vim.g.blink_capabilities = cmp.get_lsp_capabilities()
    end,
  },

  -- LSP setup using the new nvim 0.11 API
  {
    "neovim/nvim-lspconfig",
    dependencies = { "williamboman/mason-lspconfig.nvim", "saghen/blink.cmp" },
    config = function()
      local servers = {
        texlab = {
          cmd = { "texlab" },
          root_patterns = { ".latexmkrc", "latexmkrc", "main.tex", "paper.tex", ".git" },
          settings = {
            texlab = {
              build = {
                executable = "latexmk",
                args = { "-lualatex", "-interaction=nonstopmode", "-synctex=1", "%f" },
                onSave = true,
              },
              forwardSearch = {
                executable = "zathura",
                args = { "--synctex-forward", "%l:1:%f", "%p" },
              },
              chktex = { onOpenAndSave = true },
              diagnosticsDelay = 300,
            },
          },
        },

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

      local function safe_root(fname, patterns)
        -- fname may be a buffer number
        if type(fname) == "number" then
          fname = vim.api.nvim_buf_get_name(fname)
        end

        -- Empty buffer (like :enew)
        if fname == nil or fname == "" then
          return nil
        end

        fname = vim.fs.normalize(fname)
        local root_path = vim.fs.find(patterns, { upward = true, path = vim.fs.dirname(fname) })[1]
        local root = root_path and vim.fs.dirname(root_path) or nil

        -- print("found root: ", root)
        -- Prevent attaching in HOME or /
        if root == vim.env.HOME or root == "/" then
          return nil
        end

        return root or vim.loop.cwd()
      end

      -- Global debug function
      _G.debug_safe_root = function()
        local fname = vim.api.nvim_buf_get_name(0)
        local root = safe_root(fname, servers.texlab.root_patterns)
        print("safe_root output for current buffer:", root)
      end

        for name, opts in pairs(servers) do
          (function(name, opts)
            -- Skip texlab for now
            if name ~= "texlab" then
              vim.lsp.config(name, {
                cmd = opts.cmd,
                root_dir = function(fname)
                  local root = safe_root(fname, opts.root_patterns)
                  -- print("LSP attaching:", name, "buffer:", fname, "root_dir:", root)
                  return root
                end,
                capabilities = vim.g.blink_capabilities,
                settings = opts.settings,
                -- on_attach = function(client, bufnr)
                --   print("LSP attached:", name, "to buffer", bufnr)
                -- end,
              })
              vim.lsp.enable(name)
              -- print("vim.lsp.enable called for:", name)
            end
          end)(name, opts)
        end

        -- Texlab autocmd: attach only once per buffer read
        vim.api.nvim_create_autocmd("BufReadPost", {
          pattern = "*.tex",
          callback = function()
            local client_id = vim.lsp.start({
              name = "texlab",
              cmd = { "texlab" },
              root_dir = function(fname)
                return safe_root(fname, servers.texlab.root_patterns) or vim.fs.dirname(fname)
              end,
              capabilities = vim.g.blink_capabilities,
              settings = servers.texlab.settings,
              on_attach = function(client, bufnr)
                print("Texlab attached to buffer", bufnr)
              end,
            })
            if client_id then
              vim.lsp.buf_attach_client(0, client_id)
            end
          end,
        })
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
      map("i", "<C-k>", vim.lsp.buf.signature_help, opts)
    end,
  },

  -- Optional signature help plugin (on-demand only)
  {
    "ray-x/lsp_signature.nvim",
    event = "VeryLazy",
    config = function()
      require("lsp_signature").setup({
        hint_enable = false,
        floating_window = false,
        toggle_key = "<C-k>",
      })
    end,
  },
}

