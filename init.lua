-- Bootstrap lazy.nvim if not installed
local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"
if not vim.loop.fs_stat(lazypath) then
  vim.fn.system({
    "git", "clone", "--filter=blob:none",
    "https://github.com/folke/lazy.nvim.git", lazypath
  })
end
vim.opt.rtp:prepend(lazypath)

-- Load plugins from lua/plugins
require("lazy").setup({
  spec = {
    { import = "plugins" },
  },
})
vim.cmd("colorscheme tokyonight")
--vim.opt.termguicolors = false
--vim.opt.background = "dark"
require'nvim-treesitter.configs'.setup {
  -- A list of parser names, or "all" (the listed parsers MUST always be installed)
  ensure_installed = { "c", "lua", "vim", "vimdoc", "query", "markdown", "markdown_inline" },

  -- Install parsers synchronously (only applied to `ensure_installed`)
  sync_install = false,

  -- Automatically install missing parsers when entering buffer
  -- Recommendation: set to false if you don't have `tree-sitter` CLI installed locally
  auto_install = true,

  -- List of parsers to ignore installing (or "all")
  ignore_install = { "javascript" },

  ---- If you need to change the installation directory of the parsers (see -> Advanced Setup)
  -- parser_install_dir = "/some/path/to/store/parsers", -- Remember to run vim.opt.runtimepath:append("/some/path/to/store/parsers")!

  highlight = {
    enable = true,

    -- NOTE: these are the names of the parsers and not the filetype. (for example if you want to
    -- disable highlighting for the `tex` filetype, you need to include `latex` in this list as this is
    -- the name of the parser)
    -- list of language that will be disabled
    disable = { "c", "rust" },
    -- Or use a function for more flexibility, e.g. to disable slow treesitter highlight for large files
    disable = function(lang, buf)
        local max_filesize = 100 * 1024 -- 100 KB
        local ok, stats = pcall(vim.loop.fs_stat, vim.api.nvim_buf_get_name(buf))
        if ok and stats and stats.size > max_filesize then
            return true
        end
    end,

    -- Setting this to true will run `:h syntax` and tree-sitter at the same time.
    -- Set this to `true` if you depend on 'syntax' being enabled (like for indentation).
    -- Using this option may slow down your editor, and you may see some duplicate highlights.
    -- Instead of true it can also be a list of languages
    additional_vim_regex_highlighting = false,
  },
}

-- --- Indentation settings ---
vim.opt.tabstop = 4        -- Number of spaces a tab counts for
vim.opt.shiftwidth = 4     -- Number of spaces to use for autoindent
vim.opt.expandtab = true   -- Use spaces instead of tabs
vim.opt.smartindent = true -- Automatically insert indents
vim.opt.autoindent = true  -- Copy indent from current line

local function kitty_padding(value)
  if vim.env.KITTY_LISTEN_ON == nil then
    return
  end

  vim.fn.jobstart({
    "kitty",
    "@",
    "--to",
    vim.env.KITTY_LISTEN_ON,
    "set-spacing",
    "padding=" .. value,
  }, { detach = true })
end

-- Enter Neovim → remove padding
vim.api.nvim_create_autocmd("VimEnter", {
  callback = function()
    kitty_padding(0)
  end,
})

-- Normal exit → restore padding
vim.api.nvim_create_autocmd("VimLeavePre", {
  callback = function()
    kitty_padding("default")
  end,
})

-- Ctrl+Z → restore padding (back to shell)
vim.api.nvim_create_autocmd("VimSuspend", {
  callback = function()
    kitty_padding("default")
  end,
})

-- fg → remove padding again
vim.api.nvim_create_autocmd("VimResume", {
  callback = function()
    kitty_padding(0)
  end,
})
