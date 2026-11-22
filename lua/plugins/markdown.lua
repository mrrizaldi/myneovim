-- Markdown: render in-nvim (render-markdown), override LazyVim extra defaults
return {
  -- browser preview replaced by in-nvim render below
  { "iamcco/markdown-preview.nvim", enabled = false },
  {
    "MeanderingProgrammer/render-markdown.nvim",
    opts = function(_, opts)
      -- LazyVim sets icons = {} -> raw "#" stays visible. Restore icons so hashes get hidden.
      opts.heading = vim.tbl_extend("force", opts.heading or {}, {
        icons = { "󰲡 ", "󰲣 ", "󰲥 ", "󰲧 ", "󰲩 ", "󰲫 " },
        position = "inline",
        width = "full",
      })
      opts.checkbox = { enabled = true }
      opts.pipe_table = { preset = "round" }
    end,
    keys = {
      { "<leader>mp", "<cmd>RenderMarkdown preview<cr>", ft = "markdown", desc = "Markdown Preview (split)" },
    },
  },
}
