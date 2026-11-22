-- File: lua/plugins/golangci-lint.lua
-- Purpose: Configure nvim-lint to work with golangci-lint v2.x and run it automatically for Go files.
-- Requires:
--   - mfussenegger/nvim-lint
--   - mason-org/mason.nvim (optional but recommended)

return {
  -- Ensure golangci-lint binary is installed via Mason
  {
    "mason-org/mason.nvim",
    opts = function(_, opts)
      opts = opts or {}
      opts.ensure_installed = opts.ensure_installed or {}
      local tools = { "golangci-lint" }

      -- avoid duplicates
      local existing = {}
      for _, t in ipairs(opts.ensure_installed) do
        existing[t] = true
      end
      for _, t in ipairs(tools) do
        if not existing[t] then
          table.insert(opts.ensure_installed, t)
        end
      end

      return opts
    end,
  },

  -- nvim-lint + golangci-lint v2 configuration
  {
    "mfussenegger/nvim-lint",
    event = { "BufReadPost", "BufNewFile" },
    config = function()
      local lint = require("lint")

      -- enable golangci-lint for Go-related filetypes
      lint.linters_by_ft = vim.tbl_extend("force", lint.linters_by_ft or {}, {
        go = { "golangcilint" },
        gomod = { "golangcilint" },
        gowork = { "golangcilint" },
      })

      -- adapt built-in golangcilint linter for golangci-lint v2.x
      local gci = lint.linters.golangcilint
      if not gci then
        return
      end

      -- nvim-lint expects JSON on stdout; v2 uses output.json.path flag
      gci.args = {
        "run",
        "--output.json.path=stdout",
        "--issues-exit-code=0",
        "--show-stats=false",
        function()
          -- run in the directory of the current file so golangci-lint
          -- can resolve go.mod and config correctly
          return vim.fn.fnamemodify(vim.api.nvim_buf_get_name(0), ":h")
        end,
      }

      gci.ignore_exitcode = true
      gci.stdin = false
      gci.stream = "stdout"
      gci.append_fname = false

      -- basic autocmds to trigger linting
      vim.api.nvim_create_autocmd({ "BufWritePost", "InsertLeave" }, {
        group = vim.api.nvim_create_augroup("NvimLintGo", { clear = true }),
        callback = function(args)
          local bufnr = args.buf
          local ft = vim.bo[bufnr].filetype

          -- only lint real files
          if ft == "" or vim.api.nvim_buf_get_name(bufnr) == "" then
            return
          end

          -- try_lint uses linters_by_ft mapping above
          lint.try_lint()
        end,
      })
    end,
  },
}
