-- LaTeX: vimtex (from LazyVim extra lang.tex) + zathura on Hyprland (Wayland), LaTeX-Workshop-like flow.
-- Modes (same idea as markdown):
--   default      .tex with conceal (\alpha -> α, \textbf -> bold)
--   <leader>mp   compile-on-save + PDF tiled right at A4-page width (terminal left); again = close
--   <leader>mf   PDF maximized (small laptop); again = close
--   \lv          forward search: jump PDF to cursor position; Ctrl+click in PDF = back to nvim
--   <leader>um   toggle conceal (raw source)
-- Windows are driven through hyprctl: JSON queries + `hyprctl eval` with the Hyprland 0.57 hl.* Lua API.
-- ponytail: Hyprland only. The X11/xdotool version was replaced 2026-11-17 (Cinnamon -> Hyprland).
-- macOS: <leader>mp and <leader>mf open output/<name>.pdf in Skim; no window tiling and no toggle.

-- match the project Makefile: build artifacts live in ./output
local LATEXMK = {
  out_dir = "output",
  aux_dir = "output",
  options = { "-synctex=1", "-interaction=nonstopmode", "-file-line-error", "-verbose" },
}

local function toggle_conceal()
  vim.wo.conceallevel = vim.wo.conceallevel == 0 and 2 or 0
end

if vim.fn.has("mac") == 1 then
  -- Without a local LaTeX install the PDF is built on the server and synced here.
  local function open_skim()
    if vim.g.vimtex_compiler_enabled == 1 and vim.fn.eval("b:vimtex.compiler.is_running() ? 1 : 0") == 0 then
      vim.cmd("VimtexCompile")
    end
    local pdf = vim.fn.eval("b:vimtex.root . '/output/' . b:vimtex.name . '.pdf'")
    if vim.fn.filereadable(pdf) == 0 then
      vim.notify("LaTeX preview: PDF belum ada: " .. pdf, vim.log.levels.WARN)
      return
    end
    vim.system({ "open", "-a", "Skim", pdf }, { text = true }, function(res)
      if res.code ~= 0 then
        vim.schedule(function()
          vim.notify("LaTeX preview: " .. vim.trim(res.stderr), vim.log.levels.ERROR)
        end)
      end
    end)
  end

  return {
    {
      "lervag/vimtex",
      init = function()
        vim.g.vimtex_view_method = "skim"
        vim.g.vimtex_view_automatic = 0
        vim.g.vimtex_compiler_enabled = vim.fn.executable("latexmk")
        vim.g.vimtex_compiler_latexmk = LATEXMK
        vim.g.vimtex_quickfix_open_on_warning = 0
      end,
      keys = {
        { "<leader>mp", open_skim, ft = "tex", desc = "LaTeX Preview (Skim)" },
        { "<leader>mf", open_skim, ft = "tex", desc = "LaTeX Preview (Skim)" },
        { "<leader>um", toggle_conceal, ft = "tex", desc = "Toggle LaTeX conceal (raw)" },
      },
    },
  }
end

local PDF_ZOOM = 0.926 -- tile width = A4 page width at tile height * this (0.926 -> 865 px on the 27" 1440p); zathurarc adjust-open "width" fills it
local CHROME = 60 -- px of zathura statusbar + page padding
local PDF_CLASS = "org.pwmt.zathura"

local layout = "split"
local current -- { addr = zathura window address, path = absolute pdf path }
local term_fs -- terminal fullscreen state before the preview opened (0 none, 1 maximized, 2 fullscreen)
local view_pending = false

-- tmux keeps a stale HYPRLAND_INSTANCE_SIGNATURE after re-login: probe for the live instance once
local sig
local function hypr_sig()
  if sig then
    return sig
  end
  local cands = { vim.env.HYPRLAND_INSTANCE_SIGNATURE }
  local dir = (vim.env.XDG_RUNTIME_DIR or "") .. "/hypr"
  local ok, names = pcall(vim.fn.readdir, dir)
  if ok then
    table.sort(names, function(a, b)
      return (tonumber(a:match("_(%d+)_")) or 0) > (tonumber(b:match("_(%d+)_")) or 0)
    end)
    vim.list_extend(cands, names)
  end
  for _, s in ipairs(cands) do
    vim.fn.system({ "hyprctl", "-i", s, "version" })
    if vim.v.shell_error == 0 then
      sig = s
      return s
    end
  end
  vim.notify("LaTeX preview: Hyprland tidak terjangkau lewat hyprctl", vim.log.levels.ERROR)
end

local function hyprctl(...)
  local s = hypr_sig()
  return s and vim.fn.system({ "hyprctl", "-i", s, ... }) or ""
end

local function clients()
  local ok, list = pcall(vim.json.decode, hyprctl("-j", "clients"))
  return ok and list or {}
end

local function by_addr(addr)
  for _, c in ipairs(clients()) do
    if c.address == addr then
      return c
    end
  end
end

local function win(addr)
  return ('hl.get_window("address:%s")'):format(addr)
end

local function eval(code)
  local out = hyprctl("eval", code)
  if out:match("^error") then
    vim.notify("LaTeX preview: " .. out, vim.log.levels.ERROR)
  end
end

local function fullscreen(addr, mode, action)
  eval(("hl.dispatch(hl.dsp.window.fullscreen({ window = %s, mode = %q, action = %q }))"):format(win(addr), mode, action))
end

local function focus(addr)
  eval(("hl.dispatch(hl.dsp.focus({ window = %s }))"):format(win(addr)))
end

-- terminal = the Hyprland window whose process is an ancestor of nvim (through the tmux client when in tmux)
local function terminal()
  local pid = vim.fn.getpid()
  if vim.env.TMUX then
    pid = tonumber(vim.trim(vim.fn.system({ "tmux", "display-message", "-p", "#{client_pid}" }))) or pid
  end
  local chain = {}
  while pid and pid > 1 do
    chain[pid] = true
    local f = io.open("/proc/" .. pid .. "/stat")
    if not f then
      break
    end
    local stat = f:read("*l")
    f:close()
    pid = tonumber(stat:match("^%d+ %b() %S+ (%d+)"))
  end
  for _, c in ipairs(clients()) do
    if chain[c.pid] then
      return c
    end
  end
end

-- zathura titles its window with the absolute PDF path; every LaTeX project here builds output/main.pdf,
-- so matching the basename would grab another project's preview
local function find_pdf(path)
  for _, c in ipairs(clients()) do
    if c.class == PDF_CLASS and c.title == path then
      return c
    end
  end
end

local FS_MODE = { [1] = "maximized", [2] = "fullscreen" }

local function pdf_width(tile_h)
  return math.floor((tile_h - CHROME) / math.sqrt(2) * PDF_ZOOM)
end

local function get_opt(name)
  local ok, o = pcall(vim.json.decode, hyprctl("-j", "getoption", name))
  return ok and (o.float or o.int) or nil
end

-- Pre-size: before zathura spawns, make dwindle open it on the right at its final width (one animation,
-- no 50:50 flash). The global dwindle options are restored as soon as the window appears or the wait times out.
local saved_split
local function restore_split()
  if saved_split then
    eval(("hl.config({ dwindle = { default_split_ratio = %s, force_split = %d } })"):format(saved_split.ratio, saved_split.force))
    saved_split = nil
  end
end

local function presize(term)
  local ratio, force = get_opt("dwindle:default_split_ratio"), get_opt("dwindle:force_split")
  if saved_split or not (ratio and force) then
    return
  end
  saved_split = { ratio = ratio, force = force }
  local w = term.size[1]
  local r = 2 * (w - pdf_width(term.size[2])) / w
  eval(("hl.config({ dwindle = { default_split_ratio = %.4f, force_split = 2 } })"):format(r))
end

-- dwindle only resizes the left tile exactly, so size the terminal and let the PDF take the rest
local function split(pdf, term)
  local changed = false
  if pdf.fullscreen ~= 0 then
    fullscreen(pdf.address, FS_MODE[pdf.fullscreen] or "maximized", "unset")
    changed = true
  end
  if term.fullscreen ~= 0 then
    fullscreen(term.address, FS_MODE[term.fullscreen] or "fullscreen", "unset")
    changed = true
  end
  local function finish()
    pdf, term = by_addr(pdf.address), by_addr(term.address)
    if not (pdf and term) then
      return
    end
    if pdf.at[1] < term.at[1] then
      eval(("hl.dispatch(hl.dsp.window.swap({ window = %s, target = %s }))"):format(win(term.address), win(pdf.address)))
      pdf, term = by_addr(pdf.address), by_addr(term.address)
    end
    local term_w = pdf.size[1] + term.size[1] - pdf_width(pdf.size[2])
    if math.abs(term_w - term.size[1]) > 1 then
      eval(("hl.dispatch(hl.dsp.window.resize({ window = %s, x = %d, y = %d }))"):format(win(term.address), term_w, term.size[2]))
    end
    focus(term.address)
  end
  if changed then
    vim.defer_fn(finish, 150)
  else
    finish()
  end
end

local function apply_layout(path, tries)
  local pdf = find_pdf(path)
  if not pdf then -- zathura window not mapped yet; poll every 50 ms for ~5 s
    if (tries or 0) < 100 then
      vim.defer_fn(function() apply_layout(path, (tries or 0) + 1) end, 50)
    else
      restore_split()
    end
    return
  end
  restore_split()
  current = { addr = pdf.address, path = path }
  local term = terminal()
  if layout == "split" and term then
    split(pdf, term)
  else
    fullscreen(pdf.address, "maximized", "set")
    focus(pdf.address)
  end
end

local function pdf_path()
  return vim.fn.fnamemodify(vim.fn.eval("b:vimtex.viewer.out()"), ":p")
end

local function close()
  if current and by_addr(current.addr) then
    eval(("hl.dispatch(hl.dsp.window.close({ window = %s }))"):format(win(current.addr)))
  end
  current = nil
  vim.cmd("silent! VimtexStopAll")
  local term = terminal()
  if term then
    if term_fs and term_fs ~= 0 then
      fullscreen(term.address, FS_MODE[term_fs], "set")
    end
    focus(term.address)
  end
  term_fs = nil
end

-- start zathura; in split mode drop terminal fullscreen first so the PDF tiles beside it, pre-sized
local function view()
  if layout == "split" then
    local term = terminal()
    if term and term.fullscreen ~= 0 then
      fullscreen(term.address, FS_MODE[term.fullscreen] or "fullscreen", "unset")
      vim.wait(150)
      term = by_addr(term.address)
    end
    if term then
      presize(term)
    end
  end
  vim.cmd("VimtexView") -- opens zathura; VimtexEventView fires after
end

local function open(mode)
  layout = mode
  local path = pdf_path()
  -- preview of another project still open -> replace it instead of stacking a second one
  if current and current.path ~= path then
    close()
  end
  if term_fs == nil then
    local term = terminal()
    term_fs = term and term.fullscreen or 0
  end
  if vim.fn.eval("b:vimtex.compiler.is_running() ? 1 : 0") == 0 then
    vim.cmd("VimtexCompile") -- latexmk -pvc: rebuild on every save
  end
  if current and by_addr(current.addr) then
    apply_layout(path) -- same PDF already open: just switch layout
  elseif vim.fn.eval("filereadable(b:vimtex.viewer.out())") == 1 then
    view()
  else
    view_pending = true -- no PDF yet: open after first successful build
  end
end

-- same key again = close; other key while open = switch layout
local function toggle(mode)
  if current and by_addr(current.addr) and layout == mode then
    close()
  else
    open(mode)
  end
end

return {
  {
    "lervag/vimtex",
    init = function()
      -- zathura_simple: no xdotool (X11-only); zathura itself reuses the open instance over D-Bus
      vim.g.vimtex_view_method = "zathura_simple"
      vim.g.vimtex_compiler_latexmk = LATEXMK
      vim.g.vimtex_quickfix_open_on_warning = 0
      vim.g.vimtex_view_automatic = 0 -- open() decides when the viewer opens

      vim.api.nvim_create_autocmd("User", {
        pattern = "VimtexEventCompileSuccess",
        callback = function()
          if view_pending then
            view_pending = false
            view()
          end
        end,
      })

      local grp = vim.api.nvim_create_augroup("latex_layout", { clear = true })
      vim.api.nvim_create_autocmd("User", {
        group = grp,
        pattern = "VimtexEventView",
        callback = function()
          apply_layout(pdf_path())
        end,
      })
      vim.api.nvim_create_autocmd("VimLeavePre", { group = grp, callback = restore_split })
      -- Ctrl+click in zathura -> nvim jumps; bring terminal back to front
      vim.api.nvim_create_autocmd("User", {
        group = grp,
        pattern = "VimtexEventViewReverse",
        callback = function()
          local term = terminal()
          if term then
            focus(term.address)
          end
        end,
      })
    end,
    keys = {
      { "<leader>mp", function() toggle("split") end, ft = "tex", desc = "LaTeX Preview (split) toggle" },
      { "<leader>mf", function() toggle("full") end, ft = "tex", desc = "LaTeX Preview (fullscreen) toggle" },
      { "<leader>um", toggle_conceal, ft = "tex", desc = "Toggle LaTeX conceal (raw)" },
    },
  },
}
