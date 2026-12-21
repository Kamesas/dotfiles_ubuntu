-- Config for the PowerShell dropdowns in sway.ahk (Alt+E, and Alt+W on machines
-- with no WSL), passed with --config-file. It loads the shared .wezterm.lua and
-- adds WezTerm's own tabs and panes, using the same letters as
-- ~/.config/tmux/tmux.reset.conf.
--
-- There is no tmux in these windows, so WezTerm handles the keys tmux handles
-- on Linux. Linux loads only the shared file, so nothing here can reach tmux.
--
-- Alt+W and Alt+E belong to sway.ahk and never reach WezTerm, so they are not
-- used below. Alt+Shift is Windows' keyboard-layout switch (three layouts are
-- installed and HKCU\Keyboard Layout\Toggle is unset), so it is avoided too.
local wezterm = require("wezterm")

local config = dofile(wezterm.home_dir .. "/.wezterm.lua")

-- WezTerm reloads only the file it was told to load. Watch the shared one too,
-- so editing it still refreshes this window.
wezterm.add_to_config_reload_watch_list(wezterm.home_dir .. "/.wezterm.lua")

config.default_prog = { "C:\\Program Files\\Git\\bin\\bash.exe", "-l" }

-- Start in the Windows home folder (the same idea as ~ in WSL).
config.default_cwd = wezterm.home_dir

-- Tab bar, always on screen. Set hide_tab_bar_if_only_one_tab to true to show
-- it only when there are two or more tabs.
config.enable_tab_bar = true
config.hide_tab_bar_if_only_one_tab = false
config.use_fancy_tab_bar = false
config.tab_max_width = 24

-- Kitty keyboard protocol, off. WezTerm 20240203 -- the last stable release --
-- mis-encodes shifted keys once an app asks for the protocol, and then uppercase
-- letters never arrive. Apps in this window ask for it; tmux in the WSL window
-- asks for xterm's modifyOtherKeys instead, so only this side is affected.
config.enable_kitty_keyboard = false

-- The shared config forwards Alt+<number> to tmux. Nothing to forward to here,
-- so drop those and give the keys to tab switching below. Its Ctrl+; is
-- replaced below too.
local keys = {}
for _, k in ipairs(config.keys) do
	local is_alt_number = k.mods == "ALT" and type(k.key) == "string" and k.key:match("^%d$")
	local is_ctrl_semicolon = k.mods == "CTRL" and k.key == ";"
	if not (is_alt_number or is_ctrl_semicolon) then
		table.insert(keys, k)
	end
end

local act = wezterm.action

local function bind(key, mods, action)
	table.insert(keys, { key = key, mods = mods, action = action })
end

-- Tabs = tmux windows. Alt+d and Alt+s are what tmux itself uses, no prefix.
bind("n", "ALT", act.SpawnTab("CurrentPaneDomain"))
bind("d", "ALT", act.ActivateTabRelative(1))
bind("s", "ALT", act.ActivateTabRelative(-1))
for i = 1, 9 do
	bind(tostring(i), "ALT", act.ActivateTab(i - 1))
end

-- Panes. tmux's split letters s and v are taken by the tab keys above, so the
-- splits sit on the two keys that draw the line they make.
bind("-", "ALT", act.SplitVertical({ domain = "CurrentPaneDomain" }))
bind("\\", "ALT", act.SplitHorizontal({ domain = "CurrentPaneDomain" }))

-- Leader keys, the same as the prefix keys in ~/.config/tmux/tmux.reset.conf.
-- tmux keys with no match in WezTerm are left out: detach, lock, sessions,
-- refresh, synchronize-panes, pane borders, floax, sessionx and tmux-fzf.
config.leader = { key = "Space", mods = "CTRL" }

-- A shifted key like " or R arrives with SHIFT on some layouts and without it
-- on others, so bind both.
local function bind_leader_shifted(key, action)
	bind(key, "LEADER", action)
	bind(key, "LEADER|SHIFT", action)
end

-- Tabs = tmux windows.
bind("n", "LEADER", act.SpawnTab("CurrentPaneDomain"))
bind("c", "LEADER|CTRL", act.SpawnCommandInNewTab({ cwd = wezterm.home_dir }))
bind("a", "LEADER|CTRL", act.ActivateLastTab)
bind("w", "LEADER", act.ShowTabNavigator)
bind("w", "LEADER|CTRL", act.ShowTabNavigator)
bind("f", "LEADER", act.ShowTabNavigator)
bind_leader_shifted('"', act.ShowTabNavigator)
bind("r", "LEADER", act.PromptInputLine({
	description = "Rename tab (empty = default name)",
	action = wezterm.action_callback(function(window, _, line)
		if line then
			window:active_tab():set_title(line)
		end
	end),
}))

-- Panes.
bind("s", "LEADER", act.SplitVertical({ domain = "CurrentPaneDomain" }))
bind("v", "LEADER", act.SplitHorizontal({ domain = "CurrentPaneDomain" }))
bind("h", "LEADER", act.ActivatePaneDirection("Left"))
bind("j", "LEADER", act.ActivatePaneDirection("Down"))
bind("k", "LEADER", act.ActivatePaneDirection("Up"))
bind("l", "LEADER", act.ActivatePaneDirection("Right"))
bind("z", "LEADER", act.TogglePaneZoomState)
bind("c", "LEADER", act.CloseCurrentPane({ confirm = false }))
bind("x", "LEADER", act.RotatePanes("Clockwise"))

-- Resize. Like tmux's `bind -r`, after one leader press the keys repeat on
-- their own, until a 1 second pause or any other key.
local resize_keys = {
	{ key = ",", action = act.AdjustPaneSize({ "Left", 20 }) },
	{ key = ".", action = act.AdjustPaneSize({ "Right", 20 }) },
	{ key = "-", action = act.AdjustPaneSize({ "Down", 7 }) },
	{ key = "=", action = act.AdjustPaneSize({ "Up", 7 }) },
}
config.key_tables = { resize_pane = resize_keys }
for _, k in ipairs(resize_keys) do
	bind(k.key, "LEADER", act.Multiple({
		k.action,
		act.ActivateKeyTable({ name = "resize_pane", one_shot = false, timeout_milliseconds = 1000, until_unknown = true }),
	}))
end

-- Other.
bind("u", "LEADER", act.ReloadConfiguration)
bind_leader_shifted(":", act.ActivateCommandPalette)
bind_leader_shifted("K", act.SendString("clear\r"))
bind("[", "LEADER", act.ActivateCopyMode)
-- tmux-thumbs: pick a word on screen (path, hash, URL) and copy it.
bind("Space", "LEADER", act.QuickSelect)

-- Ctrl+hjkl moves between panes, like vim-tmux-navigator under tmux. In a pane
-- that runs Neovim the key goes to Neovim instead. Neovim moves between its own
-- windows, and at the edge it runs `wezterm cli activate-pane-direction`.
--
-- On Windows the foreground process is the newest one in the pane. That can be
-- a language server Neovim started, so walk up the parents to find nvim.
local function is_nvim_pane(pane)
	local info = pane:get_foreground_process_info()
	-- Bounded, in case the chain never reaches wezterm-gui.
	for _ = 1, 10 do
		if not info then
			return false
		end
		local name = info.name:lower()
		if name:match("^nvim") then
			return true
		end
		if name:match("^wezterm") then
			return false
		end
		info = wezterm.procinfo.get_info_for_pid(info.ppid)
	end
	return false
end

local function move_or_send_to_nvim(key, direction)
	return wezterm.action_callback(function(window, pane)
		if is_nvim_pane(pane) then
			window:perform_action(act.SendKey({ key = key, mods = "CTRL" }), pane)
		else
			window:perform_action(act.ActivatePaneDirection(direction), pane)
		end
	end)
end

bind("h", "CTRL", move_or_send_to_nvim("h", "Left"))
bind("j", "CTRL", move_or_send_to_nvim("j", "Down"))
bind("k", "CTRL", move_or_send_to_nvim("k", "Up"))
bind("l", "CTRL", move_or_send_to_nvim("l", "Right"))

-- Ctrl+; as in tmux.conf: copy mode in a shell, and in Neovim the key itself
-- (it leaves ToggleTerm's terminal mode). Sent as CSI u, like the shared config.
bind(";", "CTRL", wezterm.action_callback(function(window, pane)
	if is_nvim_pane(pane) then
		window:perform_action(act.SendString("\x1b[59;5u"), pane)
	else
		window:perform_action(act.ActivateCopyMode, pane)
	end
end))

bind("z", "ALT", act.TogglePaneZoomState)
-- tmux's kill-pane does not ask either. Set confirm = true to be asked.
bind("c", "ALT", act.CloseCurrentPane({ confirm = false }))

bind("LeftArrow", "ALT", act.AdjustPaneSize({ "Left", 5 }))
bind("DownArrow", "ALT", act.AdjustPaneSize({ "Down", 3 }))
bind("UpArrow", "ALT", act.AdjustPaneSize({ "Up", 3 }))
bind("RightArrow", "ALT", act.AdjustPaneSize({ "Right", 5 }))

config.keys = keys

return config
