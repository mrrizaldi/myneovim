return {
  {
    "nvim-flutter/flutter-tools.nvim",
    dependencies = {
      "nvim-lua/plenary.nvim",
      "stevearc/dressing.nvim", -- optional for vim.ui.select
      "mfussenegger/nvim-dap",
      "nvim-telescope/telescope.nvim",
    },
    lazy = false,
    config = function()
      require("telescope").load_extension("flutter")
      -- nvim 0.12 built-in LSP document colors (replaces flutter-tools lsp.color); style is global for all LSPs
      vim.lsp.document_color.enable(true, nil, { style = "■" })

      require("flutter-tools").setup({
        ui = {
          -- The border type to use for all floating windows
          border = "rounded",
          -- Use native notifications (vim.notify)
          notification_style = "native",
        },
        decorations = {
          statusline = {
            -- Show app version in statusline
            app_version = true,
            -- Show device in statusline when running app
            device = true,
            -- Show project config in statusline
            project_config = true,
          },
        },
        debugger = {
          -- Enable debugger integration
          enabled = true,
          -- Set exception breakpoints
          exception_breakpoints = {},
          -- Evaluate to string in debug views
          evaluate_to_string_in_debug_views = true,
          -- Use nvim-dap for running with debugger
          run_via_dap = true,
        },
        flutter_path = "/home/mrrizaldi/dev/mobile/fluttter/bin",
        -- flutter_lookup_cmd = nil, -- example "dirname $(which flutter)" or "asdf where flutter"
        root_patterns = { ".git", "pubspec.yaml" },
        fvm = false, -- Use FVM if available
        widget_guides = {
          enabled = true, -- Show widget guides
        },
        closing_tags = {
          highlight = "ErrorMsg", -- highlight for closing tags
          prefix = ">", -- character for close tag
          enabled = true,
          priority = 10,
        },
        dev_log = {
          enabled = true,
          notify_errors = true,
          open_cmd = "15split",
          focus_on_open = true,
        },
        dev_tools = {
          autostart = false,
          auto_open_browser = false,
        },
        outline = {
          open_cmd = "30vnew",
          auto_open = false,
        },
        lsp = {
          settings = {
            showTodos = true,
            completeFunctionCalls = true,
            -- You might want to add your Flutter SDK path here if needed
            -- analysisExcludedFolders = {"<path-to-flutter-sdk-packages>"},
            renameFilesWithClasses = "prompt",
            enableSnippets = true,
            updateImportsOnRename = true,
          },
        },
      })
    end,
    -- Use these for the file types you want to trigger Flutter tools
    ft = { "dart" },
    keys = {
      -- You can add keybindings here if you want
      { "<leader>fl", "<cmd>Telescope flutter commands<cr>", desc = "Flutter Commands" },
    },
  },
}
