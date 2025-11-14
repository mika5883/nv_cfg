return {
  "iamcco/markdown-preview.nvim",
  cmd = { "MarkdownPreviewToggle", "MarkdownPreview", "MarkdownPreviewStop" },
  ft = { "markdown" },
  build = function(plugin)
    if vim.fn.executable("npx") == 1 then
      vim.cmd("!cd " .. plugin.dir .. " && cd app && npx --yes yarn install")
    else
      vim.fn["mkdp#util#install"]()
    end
  end,
  init = function()
    vim.g.mkdp_filetypes = { "markdown" }
  end,
  keys = {
    { "<C-s>", "<Plug>MarkdownPreview", desc = "Start Markdown Preview" },
    { "<M-s>", "<Plug>MarkdownPreviewStop", desc = "Stop Markdown Preview" },
    { "<C-p>", "<Plug>MarkdownPreviewToggle", desc = "Toggle Markdown Preview" },
  },
}

