-- GitLab-MR-style review: file list left, side-by-side diff right, against the merge-base with the default branch.
local function mr_base()
  -- origin/HEAD points at the remote default branch (main/master/develop); fall back to local main
  local ref = vim.fn.systemlist("git rev-parse --abbrev-ref origin/HEAD")[1]
  if vim.v.shell_error ~= 0 or not ref or ref == "" then
    return "main"
  end
  return ref
end

return {
  {
    "sindrets/diffview.nvim",
    cmd = { "DiffviewOpen", "DiffviewFileHistory" },
    keys = {
      {
        "<leader>gm",
        function()
          if next(require("diffview.lib").views) then
            vim.cmd("DiffviewClose")
          else
            vim.cmd("DiffviewOpen " .. mr_base() .. "...HEAD")
          end
        end,
        desc = "Diff ala MR vs branch utama (toggle)",
      },
      { "<leader>gM", "<cmd>DiffviewFileHistory %<cr>", desc = "Riwayat commit berkas ini (diffview)" },
    },
    opts = {},
  },
}
