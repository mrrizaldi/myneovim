# AGENTS.md

This file provides guidance to Codex (claude.ai/code) when working with code in this repository.

Personal Neovim config built on the LazyVim starter. Neovim 0.12 (binary at `~/Downloads/nvim-linux-x86_64/bin/nvim`, aliased as `nvim`), running under Hyprland (Wayland), often inside tmux. Git repo, remote `github.com/mrrizaldi/myneovim` (public).

## Commands

No build or test suite. Checks:

```sh
~/.local/share/nvim/mason/bin/stylua lua/            # format (stylua.toml: 2 spaces, 120 cols)
nvim --headless "+Lazy! sync" +qa                     # install/update plugins, refresh lazy-lock.json
nvim --headless +qa                                   # smoke test: startup errors print to stderr
nvim --headless "+checkhealth" "+w! /tmp/h.txt" +qa   # health report to a file
```

Use the full binary path in non-interactive shells, because the `nvim` alias only exists in interactive zsh. lua_ls (through neoconf/neodev, configured in `.neoconf.json`) handles Lua diagnostics in the editor.

## Architecture

- `init.lua` → `lua/config/lazy.lua` bootstraps lazy.nvim, imports `lazyvim.plugins`, then `{ import = "plugins" }`. **Every file in `lua/plugins/` is auto-loaded** as a lazy.nvim spec, and its spec is merged over LazyVim's own spec for the same plugin.
- `defaults.lazy = false`: custom plugins load at startup unless the spec sets `ft`/`keys`/`event`.
- LazyVim extras (lang.go, lang.tex, lang.markdown, lang.typescript, ai.claudecode, dap, and others) are turned on in `lazyvim.json`, not in Lua. Toggle them with `:LazyExtras`. Most of the files in `lua/plugins/` override extras rather than add new plugins:
  - `latex.lua` overrides vimtex from `lang.tex`
  - `markdown.lua` turns off markdown-preview.nvim and adjusts render-markdown from `lang.markdown`
  - `opencode.lua` copies the `ai.claudecode` key layout (`<leader>a…` for Codex, `<leader>o…` for OpenCode)
- `lua/config/{options,keymaps,autocmds}.lua` add to LazyVim's defaults. Keymaps usually go in the `keys` table of the plugin spec, not in `keymaps.lua`.
- `example.lua` is the starter's reference file and is turned off (`if true then return {} end`). Leave it alone.

### Spec override conventions

- Lists such as `ensure_installed` must be extended inside an `opts = function(_, opts)` hook. Plain `opts` tables deep-merge and **replace** lists (see `golint.lua`).
- Mason's package name is `mason-org/mason.nvim`, not `williamboman/`.

### Non-obvious pieces

- **`latex.lua`**: on macOS it returns early with a small spec that opens the PDF in Skim. The rest is a Hyprland-only LaTeX preview. vimtex (`zathura_simple`) compiles into `output/`. The window layout is controlled through `hyprctl -j` queries plus `hyprctl eval` using the Hyprland 0.57 `hl.*` Lua API. Details:
  - `hypr_sig()` searches for the live Hyprland instance because tmux keeps a stale `HYPRLAND_INSTANCE_SIGNATURE`.
  - The terminal window is found by walking `/proc/<pid>/stat` up from nvim, or from the tmux client pid.
  - The zathura window is matched by **absolute PDF path** (its title), because every project builds `output/main.pdf`.
  - Dwindle split options are changed temporarily before zathura opens, and are restored on map, on timeout, or on `VimLeavePre`.
- **`cheatsheet.lua`**: `<leader>h` opens a tabbed Snacks popup. Tab 1 is `SHORTCUTS.md`. The other tabs are built from live keymaps when the popup opens.
- **`flutter.lua`**: hardcodes `flutter_path`. It also calls `vim.lsp.document_color.enable` (nvim 0.12 API), which applies globally to every LSP.

## Conventions

- **Changing or adding a keymap means updating `SHORTCUTS.md` too.** It is the user's curated cheatsheet, and it appears as tab 1 of `<leader>h`.
- `SHORTCUTS.md`, the UI strings (`desc`, notifications), and the cheatsheet labels are in **Indonesian**. Keep them that way. Code comments are in English.
- Markdown spellcheck is turned off on purpose in `autocmds.lua`, because the text is Indonesian.
- `ponytail:` comments mark intentional simplifications. Keep them.
