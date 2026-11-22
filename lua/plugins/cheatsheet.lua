-- <leader>h: tabbed popup of every keymap that is live right now (like Super+H in Hyprland).
-- Tab 1 = curated SHORTCUTS.md; other tabs are harvested at open time, so they never go stale.
-- Keys: <Tab>/<S-Tab> or 1-5 switch tab, / search, q or <Esc> close. ␣ in the list = Space key.
-- ponytail: groups with <2 entries fold into "~ Lainnya" so tabs aren't a wall of one-line sections.

local SHEET = vim.fn.stdpath("config") .. "/SHORTCUTS.md"

local function esc(s)
  return (s:gsub("|", "\\|"):gsub("\n", " "))
end

local function first_token(s)
  return s:match("^<[^>]+>") or s:sub(1, 1)
end

local function leader_rest(lhs)
  local leader = vim.g.mapleader or "\\"
  if leader == " " and lhs:sub(1, 7) == "<Space>" then
    return lhs:sub(8)
  end
  if lhs:sub(1, #leader) == leader then
    return lhs:sub(#leader + 1)
  end
end

local function shown(s)
  return (s:gsub(" ", "␣"))
end

local function wk_groups()
  local names = {}
  for _, m in ipairs(vim.api.nvim_get_keymap("n")) do
    if m.desc and m.desc:sub(1, 1) == "+" then
      names[vim.keycode(m.lhs)] = m.desc:sub(2)
    end
  end
  local ok, cfg = pcall(require, "which-key.config")
  if ok then
    for _, m in ipairs(cfg.mappings or {}) do
      if m.group and m.lhs and m.desc then
        names[vim.keycode(m.lhs)] = m.desc
      end
    end
  end
  return names
end

local function collect(mode, buf)
  local seen, out = {}, {}
  local function add(map, local_buf)
    local lhs = map.lhs
    if not map.desc or map.desc == "" or map.desc:sub(1, 1) == "+" or lhs:match("^<Plug>") or lhs:match("^<SNR>") then
      return
    end
    seen[lhs] = { lhs = lhs, desc = map.desc .. (local_buf and "  · buffer ini" or "") }
  end
  for _, m in ipairs(vim.api.nvim_get_keymap(mode)) do
    add(m, false)
  end
  for _, m in ipairs(vim.api.nvim_buf_get_keymap(buf, mode)) do
    add(m, true)
  end
  for _, m in pairs(seen) do
    out[#out + 1] = m
  end
  table.sort(out, function(a, b)
    return a.lhs:lower() < b.lhs:lower()
  end)
  return out
end

local function sections(lines, order, groups)
  for _, key in ipairs(order) do
    local g = groups[key]
    lines[#lines + 1] = "## " .. g.title
    lines[#lines + 1] = ""
    lines[#lines + 1] = "| Tombol | Fungsi |"
    lines[#lines + 1] = "|---|---|"
    for _, m in ipairs(g.items) do
      lines[#lines + 1] = ("| `%s` | %s |"):format(esc(shown(m.shown)), esc(m.desc))
    end
    lines[#lines + 1] = ""
  end
end

local function grouped(maps, key_of, title_of)
  local groups, order = {}, {}
  for _, m in ipairs(maps) do
    local key, shown = key_of(m)
    if key then
      if not groups[key] then
        groups[key] = { title = title_of(key), items = {} }
        order[#order + 1] = key
      end
      table.insert(groups[key].items, { shown = shown, desc = m.desc })
    end
  end
  local rest = { title = "~ Lainnya", items = {} }
  for i = #order, 1, -1 do
    if #groups[order[i]].items < 2 and order[i] ~= "" then
      vim.list_extend(rest.items, groups[order[i]].items)
      groups[order[i]] = nil
      table.remove(order, i)
    end
  end
  if #rest.items > 0 then
    table.sort(rest.items, function(a, b)
      return a.shown:lower() < b.shown:lower()
    end)
    groups["~"] = rest
    order[#order + 1] = "~"
  end
  table.sort(order, function(a, b)
    return groups[a].title:lower() < groups[b].title:lower()
  end)
  return order, groups
end

local function tab_custom()
  if vim.fn.filereadable(SHEET) == 0 then
    return { "# Custom", "", SHEET .. " tidak ada." }
  end
  return vim.fn.readfile(SHEET)
end

local function tab_leader(buf)
  local names = wk_groups()
  local order, groups = grouped(collect("n", buf), function(m)
    local rest = leader_rest(m.lhs)
    if not rest or rest == "" then
      return
    end
    local tok = first_token(rest)
    local key = rest == tok and "" or tok
    return key, "Spasi " .. rest
  end, function(key)
    if key == "" then
      return "Langsung (satu tombol)"
    end
    local name = names[vim.keycode("<leader>" .. key)]
    return ("Spasi %s  →  %s"):format(key, name and ("+" .. name) or "lainnya")
  end)
  local lines = { "# Spasi (leader) — mode normal", "" }
  sections(lines, order, groups)
  return lines
end

local function tab_normal(buf)
  local names = wk_groups()
  local order, groups = grouped(collect("n", buf), function(m)
    if leader_rest(m.lhs) then
      return
    end
    local tok = first_token(m.lhs)
    if tok:match("^<[Cc]%-") then
      return "Ctrl", m.lhs
    elseif tok:match("^<[MmAa]%-") then
      return "Alt", m.lhs
    elseif tok:match("^<") then
      return "Tombol khusus", m.lhs
    end
    return tok, m.lhs
  end, function(key)
    local name = names[vim.keycode(key)]
    if #key == 1 then
      return ("%s  →  %s"):format(key, name and ("+" .. name) or "lainnya")
    end
    return key
  end)
  local lines = { "# Mode normal (tanpa Spasi)", "" }
  sections(lines, order, groups)
  return lines
end

local function tab_modes(buf)
  local lines = { "# Mode lain", "" }
  for _, mode in ipairs({
    { "x", "Visual (v / V / Ctrl+v)" },
    { "o", "Operator-pending (sesudah d / y / c …)" },
    { "i", "Insert" },
    { "t", "Terminal" },
    { "c", "Command-line (:)" },
  }) do
    local maps = collect(mode[1], buf)
    if #maps > 0 then
      for _, m in ipairs(maps) do
        local rest = leader_rest(m.lhs)
        m.shown = rest and ("Spasi " .. rest) or m.lhs
      end
      sections(lines, { 1 }, { { title = mode[2], items = maps } })
    end
  end
  return lines
end

local function tab_picker()
  local ok, cfg = pcall(function()
    return require("snacks.picker.config").get().win
  end)
  local lines = {
    "# Picker (Spasi s g grep, Spasi f f files, Spasi s k keymaps, …)",
    "",
    "Berlaku di semua picker Snacks. Kolom Mode: i = sambil mengetik, n = sesudah Esc.",
    "",
  }
  if not ok then
    lines[#lines + 1] = "Snacks picker tidak termuat."
    return lines
  end
  for _, part in ipairs({ { "input", "Di kotak ketik (input)" }, { "list", "Di daftar hasil (list)" } }) do
    local items = {}
    for lhs, v in pairs(cfg[part[1]].keys or {}) do
      if v then
        local action = type(v) == "string" and v or v.desc or (type(v[1]) == "string" and v[1]) or "fungsi"
        local mode = type(v) == "table" and v.mode or "n"
        mode = type(mode) == "table" and table.concat(mode, ",") or mode
        items[#items + 1] = { lhs = lhs, action = action:gsub("_", " "), mode = mode }
      end
    end
    table.sort(items, function(a, b)
      return a.action < b.action
    end)
    lines[#lines + 1] = "## " .. part[2]
    lines[#lines + 1] = ""
    lines[#lines + 1] = "| Tombol | Aksi | Mode |"
    lines[#lines + 1] = "|---|---|---|"
    for _, it in ipairs(items) do
      lines[#lines + 1] = ("| `%s` | %s | %s |"):format(esc(shown(it.lhs)), esc(it.action), it.mode)
    end
    lines[#lines + 1] = ""
  end
  return lines
end

local TABS = {
  { "Custom", tab_custom },
  { "Spasi", tab_leader },
  { "Normal", tab_normal },
  { "Mode lain", tab_modes },
  { "Picker", tab_picker },
}

local function open()
  local src = vim.api.nvim_get_current_buf()
  local current = 1
  local win

  local function show(i)
    current = (i - 1) % #TABS + 1
    local bar = {}
    for n, t in ipairs(TABS) do
      bar[#bar + 1] = n == current and ("[%d %s]"):format(n, t[1]) or ("%d %s"):format(n, t[1])
    end
    local buf = win.buf
    vim.bo[buf].modifiable = true
    vim.api.nvim_buf_set_lines(buf, 0, -1, false, TABS[current][2](src))
    vim.bo[buf].modifiable = false
    vim.api.nvim_win_set_cursor(win.win, { 1, 0 })
    win:set_title(table.concat(bar, "  "), "center")
  end

  local keys = {
    q = "close",
    ["<Esc>"] = "close",
    ["<Tab>"] = function() show(current + 1) end,
    ["<S-Tab>"] = function() show(current - 1) end,
  }
  for n = 1, #TABS do
    keys[tostring(n)] = function() show(n) end
  end

  win = Snacks.win({
    width = 0.85,
    height = 0.85,
    border = "rounded",
    title = " ",
    title_pos = "center",
    footer = " Tab / 1-5 ganti tab · / cari · q tutup ",
    footer_pos = "center",
    bo = { filetype = "markdown", buftype = "nofile" },
    wo = { wrap = false, spell = false, conceallevel = 2, cursorline = true },
    keys = keys,
  })
  show(1)
end

return {
  {
    "folke/snacks.nvim",
    keys = {
      { "<leader>h", open, desc = "Cheatsheet (semua shortcut)" },
    },
  },
}
