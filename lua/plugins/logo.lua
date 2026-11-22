-- Dashboard comes from the ui.alpha extra (lazyvim.json); this only swaps the banner.
-- ponytail: copying the whole extra here broke once snacks_picker started adding buttons
-- before our opts ran, so keep this an override, not a fork.
local logo = [[
███╗   ███╗██████╗ ██████╗ ██╗███████╗███████╗███████╗
████╗ ████║██╔══██╗██╔══██╗██║╚══███╔╝╚══███╔╝╚══███╔╝
██╔████╔██║██████╔╝██████╔╝██║  ███╔╝   ███╔╝   ███╔╝
██║╚██╔╝██║██╔══██╗██╔══██╗██║ ███╔╝   ███╔╝   ███╔╝
██║ ╚═╝ ██║██║  ██║██║  ██║██║███████╗███████╗███████╗
╚═╝     ╚═╝╚═╝  ╚═╝╚═╝  ╚═╝╚═╝╚══════╝╚══════╝╚══════╝


                   [ @mrzld0 ]
]]

return {
  "goolord/alpha-nvim",
  opts = function(_, dashboard)
    dashboard.section.header.val = vim.split(logo, "\n")
  end,
}
