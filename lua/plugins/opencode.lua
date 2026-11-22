-- OpenCode 2 in nvim, mirroring LazyVim's ai.claudecode extra (<leader>a… = Claude, <leader>o… = OpenCode).
--   Claude  (claudecode.nvim)        OpenCode (opencode.nvim, main branch = OpenCode v2)
--   <leader>ac  toggle terminal      <leader>oc
--   <leader>af  focus terminal       <leader>of
--   <leader>ar  resume (pick)        (pick sessions inside the TUI: ctrl+p)
--   <leader>aC  continue last        <leader>oC
--   <leader>ab  add current buffer   <leader>ob  ask box prefilled with @buffer
--   <leader>as  send selection (v)   <leader>os  ask box prefilled with @this
--   <leader>aa  accept diff          <leader>oa  (= `da` in opencode's diff tab)
--   <leader>ad  deny diff            <leader>od  (= `dr`)
--   extras:                          <leader>oo ask, <leader>ox select menu, go{motion} ask about range
-- v2 has no "append to TUI input without sending": prompt() always submits, so add-context keys open ask().

-- OpenCode 2 runs a background service; the TUI attaches to it and opencode.nvim discovers it.
local cmd = "opencode"
local term_opts = { win = { position = "right", width = 0.30, enter = false } } -- = claudecode split_width_percentage

local function term()
  return require("snacks.terminal").get(cmd, vim.tbl_extend("force", term_opts, { create = false }))
end

return {
  {
    "nickjvandyke/opencode.nvim",
    dependencies = { "folke/snacks.nvim" },
    init = function()
      ---@type opencode.Opts
      vim.g.opencode_opts = {
        server = {
          start = function()
            require("snacks.terminal").open(cmd, term_opts)
          end,
        },
      }
    end,
    keys = {
      { "<leader>o", "", desc = "+opencode", mode = { "n", "x" } },
      { "<leader>oc", function() require("snacks.terminal").toggle(cmd, term_opts) end, desc = "Toggle OpenCode" },
      {
        "<leader>of",
        function()
          local t = term() or require("snacks.terminal").open(cmd, term_opts)
          t:show():focus()
        end,
        desc = "Focus OpenCode",
      },
      {
        "<leader>oC",
        function() require("snacks.terminal").open(cmd .. " --continue", term_opts) end,
        desc = "Continue OpenCode",
      },
      { "<leader>ob", function() require("opencode").ask("@buffer ") end, desc = "Ask about current buffer" },
      { "<leader>os", function() require("opencode").ask("@this ") end, mode = "x", desc = "Ask about selection" },
      { "<leader>oa", "da", remap = true, desc = "Accept diff" },
      { "<leader>od", "dr", remap = true, desc = "Deny diff" },
      { "<leader>oo", function() require("opencode").ask("@this: ") end, mode = { "n", "x" }, desc = "Ask OpenCode" },
      { "<leader>ox", function() require("opencode").select() end, mode = { "n", "x" }, desc = "OpenCode menu" },
      {
        "go",
        function() return require("opencode").operator("@this ...") end, -- trailing "..." = open ask() first
        mode = { "n", "x" },
        expr = true,
        desc = "Ask OpenCode about range",
      },
    },
  },
}
