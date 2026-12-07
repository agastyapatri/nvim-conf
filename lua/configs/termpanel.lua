-- VSCode-style terminal panel on top of toggleterm.
-- One panel window shows one terminal at a time; the others keep running in the background.
-- The winbar lists every terminal (click to switch, `+` for a new one).
-- Names follow the foreground process (zsh, nvim, node…) unless renamed.
local Terminal = require("toggleterm.terminal").Terminal
local M = { terms = {}, active = nil }

local function index_of(term)
	for i, t in ipairs(M.terms) do
		if t == term then return i end
	end
end

-- ── names ────────────────────────────────────────────────────────────
local function read(path)
	local f = io.open(path)
	if not f then return end
	local s = f:read("*l")
	f:close()
	return s
end

-- Rename wins; otherwise whatever owns the terminal's foreground (nvim, node, python…), which is
-- the shell itself while it sits at the prompt. Going by the foreground process group (tpgid in
-- /proc/<pid>/stat) rather than the shell's children ignores the short-lived helpers zsh spawns
-- while you type (prompt, autosuggestions), which used to make the name flicker.
-- Reads /proc directly: nvim_get_proc() would spawn `ps` on every redraw.
local function name_of(term)
	if term.display_name then return term.display_name end
	local ok, pid = pcall(vim.fn.jobpid, term.job_id)
	if not ok or not pid or pid <= 0 then return "shell" end
	-- fields after "(comm)": state ppid pgrp session tty_nr tpgid; comm may contain ")" so anchor on the last one
	local stat = read(("/proc/%d/stat"):format(pid))
	local fg = stat and tonumber(stat:match(".*%)%s+%S+%s+%-?%d+%s+%-?%d+%s+%-?%d+%s+%-?%d+%s+(%-?%d+)"))
	local fg_name = fg and fg > 0 and fg ~= pid and read(("/proc/%d/comm"):format(fg))
	return fg_name or read(("/proc/%d/comm"):format(pid)) or "shell"
end

-- ── the tab strip ────────────────────────────────────────────────────
function _G.TermPanelBar()
	local out = {}
	for i, t in ipairs(M.terms) do
		local hl = t == M.active and "%#TermPanelActive#" or "%#TermPanelInactive#"
		local name = name_of(t):gsub("%%", "%%%%")
		out[#out + 1] = ("%s%%%d@v:lua.TermPanelClick@ %d:%s %%X"):format(hl, i, i, name)
	end
	return table.concat(out) .. "%#TermPanelInactive#%=%0@v:lua.TermPanelClick@ + %X"
end

-- ── core ─────────────────────────────────────────────────────────────

-- Land in terminal (insert) mode once the switch has settled. If we're switching away from a
-- terminal that's in terminal mode, Neovim leaves that mode *after* we return: toggleterm's close()
-- runs `stopinsert!`, and when a shell `exit`s the dead buffer's terminal mode ends a moment later.
-- No timer reliably beats that, so wait for the actual mode change, then enter insert mode.
local function enter_terminal_mode(term)
	local function go()
		if term.window and vim.api.nvim_get_current_win() == term.window and vim.api.nvim_get_mode().mode ~= "t" then
			vim.cmd("startinsert")
		end
	end
	if vim.api.nvim_get_mode().mode ~= "t" then return vim.schedule(go) end
	local id = vim.api.nvim_create_autocmd("ModeChanged", {
		pattern = "t:*",
		once = true,
		callback = function() vim.schedule(go) end,
	})
	-- If no mode change comes (e.g. we stayed in the same terminal), don't leave the hook armed.
	vim.defer_fn(function() pcall(vim.api.nvim_del_autocmd, id) end, 500)
end

local function show(term)
	if M.active and M.active ~= term and M.active:is_open() then M.active:close() end
	M.active = term
	if term:is_open() then
		term:focus()
	else
		term:open()
	end
	enter_terminal_mode(term)
end

function M.new()
	local term = Terminal:new({
		close_on_exit = false, -- handled in M.kill so a neighbour can take its place
		on_open = function(t) vim.wo[t.window].winbar = "%{%v:lua.TermPanelBar()%}" end,
		on_exit = function(t) vim.schedule(function() M.kill(t) end) end,
	})
	table.insert(M.terms, term)
	show(term)
end

function M.kill(term)
	local i = term and index_of(term)
	if not i then return end -- already removed (kill → shutdown → on_exit → kill)
	local was_open = term:is_open()
	table.remove(M.terms, i)
	if M.active == term then M.active = nil end
	term:shutdown()
	local neighbour = M.terms[math.min(i, #M.terms)]
	if neighbour then
		M.active = M.active or neighbour
		if was_open then show(neighbour) end
	end
end

function M.toggle()
	if M.active and M.active:is_open() then return M.active:close() end
	if M.active then
		show(M.active)
	else
		M.new()
	end
end

function M.cycle(step)
	if #M.terms == 0 then return M.new() end
	local i = (index_of(M.active) or 1) - 1 + step
	show(M.terms[i % #M.terms + 1])
end

function M.go_to(n)
	if M.terms[n] then show(M.terms[n]) end
end

function M.rename()
	if not M.active then return end
	vim.ui.input({ prompt = "Terminal name: ", default = M.active.display_name }, function(name)
		if name == nil then return end
		M.active.display_name = name ~= "" and name or nil -- empty = back to the auto name
		vim.cmd("redrawstatus!")
	end)
end

function M.pick()
	if #M.terms == 0 then return M.new() end
	vim.ui.select(M.terms, {
		prompt = "Terminal: ",
		format_item = function(t) return index_of(t) .. ": " .. name_of(t) end,
	}, function(t)
		if t then show(t) end
	end)
end

function _G.TermPanelClick(i)
	if i == 0 then
		M.new()
	elseif M.terms[i] then
		show(M.terms[i])
	end
end

-- Auto-names change as processes start and stop, but winbars don't redraw on terminal output.
vim.uv.new_timer():start(1000, 1000, vim.schedule_wrap(function()
	if M.active and M.active:is_open() then vim.cmd("redrawstatus!") end
end))

-- ── highlights & keys ────────────────────────────────────────────────
local function set_hl()
	vim.api.nvim_set_hl(0, "TermPanelActive", { link = "TabLineSel", default = true })
	vim.api.nvim_set_hl(0, "TermPanelInactive", { link = "TabLine", default = true })
end
set_hl()
vim.api.nvim_create_autocmd("ColorScheme", { callback = set_hl })

local map = vim.keymap.set
map({ "n", "t" }, "<C-\\>", M.toggle, { desc = "Toggle terminal panel" })
map("t", "<A-n>", M.new, { desc = "New terminal" })
map("t", "<A-j>", function() M.cycle(1) end, { desc = "Next terminal" })
map("t", "<A-k>", function() M.cycle(-1) end, { desc = "Prev terminal" })
map("t", "<A-x>", function() M.kill(M.active) end, { desc = "Kill terminal" })
map("t", "<A-r>", M.rename, { desc = "Rename terminal" })
map("t", "<A-p>", M.pick, { desc = "Pick terminal" })
for n = 1, 9 do
	map("t", "<A-" .. n .. ">", function() M.go_to(n) end, { desc = "Terminal " .. n })
end
map("n", "<leader>tn", M.new, { desc = "New terminal" })
map("n", "<leader>tp", M.pick, { desc = "Pick terminal" })

return M
