return {
  "OXY2DEV/markview.nvim",
  ft = { "markdown" },
  config = function()
    local markview = require("markview")
    local presets = require("markview.presets")

    markview.setup({
      markdown = {
        headings = presets.headings.glow,
        code_blocks = { enable = true },
        tables = { enable = true },
      },
    })

  end,
}

