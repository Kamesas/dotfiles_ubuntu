local wezterm = require("wezterm")
local config = wezterm.config_builder()

config.font = wezterm.font("FiraCode Nerd Font", { weight = "Medium" })
config.font_size = 14
config.warn_about_missing_glyphs = false
config.default_cursor_style = "BlinkingBlock"
config.cursor_blink_rate = 800
config.audible_bell = "Disabled"
config.bold_brightens_ansi_colors = true

config.colors = {
	foreground = "#d3d7cf",
	background = "#000000",
	cursor_bg = "#ffffff",
	cursor_fg = "#000000",
	selection_bg = "#b5d5ff",
	selection_fg = "#000000",
	ansi = {
		"#000000", "#cc0000", "#4e9a06", "#c4a000",
		"#3465a4", "#75507b", "#06989a", "#d3d7cf",
	},
	brights = {
		"#555753", "#ef2929", "#8ae234", "#fce94f",
		"#729fcf", "#ad7fa8", "#34e2e2", "#eeeeec",
	},
}

local theme_file = wezterm.home_dir .. "/.local/state/theme/wezterm.lua"
wezterm.add_to_config_reload_watch_list(theme_file)
local has_theme, theme_colors = pcall(dofile, theme_file)
if has_theme then
	config.colors = theme_colors
end

-- Written by transparency-toggle.
local opacity_path = wezterm.home_dir .. "/.local/state/theme/opacity.conf"
wezterm.add_to_config_reload_watch_list(opacity_path)
local opacity_file = io.open(opacity_path)
local saved_opacity = opacity_file and tonumber(opacity_file:read("*a"):match("[%d.]+"))
config.window_background_opacity = saved_opacity or 0.95
config.enable_tab_bar = false
config.window_decorations = "NONE"
config.window_padding = { left = 0, right = 0, top = 0, bottom = 0 }

-- Without this, zooming the font (Ctrl+=/Ctrl+-) resizes the OS window itself
-- to keep the same row/column count — fights Sway's one-time floating-size
-- rule for this dropdown, since Sway only applies that rule when the window
-- is first created, not on every resize after.
config.adjust_window_size_when_changing_font_size = false

-- WezTerm itself runs with WAYLAND_DISPLAY empty (XWayland mode; see the
-- wezterm-dropdown launcher). Programs inside still need the real Wayland
-- socket for wl-copy/wl-paste, so restore it from the launcher's hand-off.
local real_wayland = os.getenv("DROPDOWN_WAYLAND_DISPLAY")
if real_wayland and real_wayland ~= "" then
	config.set_environment_variables = { WAYLAND_DISPLAY = real_wayland }
end

-- Attach to the persistent dropdown tmux session
config.default_prog = { "tmux", "new-session", "-As", "dropdown" }

-- Default Ctrl+=/Ctrl+- zoom by ~10% per step, growing coarser each press.
-- These instead step by a fixed 0.5pt, so every press changes size by the
-- same small amount.
local FONT_STEP = 0.5
local FONT_MIN = 6
local FONT_MAX = 36

local function step_font_size(window, delta)
	local overrides = window:get_config_overrides() or {}
	local size = overrides.font_size or config.font_size
	overrides.font_size = math.max(math.min(size + delta, FONT_MAX), FONT_MIN)
	window:set_config_overrides(overrides)
end

local function reset_font_size(window)
	local overrides = window:get_config_overrides() or {}
	overrides.font_size = config.font_size
	window:set_config_overrides(overrides)
end

wezterm.on("gui-startup", function()
	local tab, pane, window = wezterm.mux.spawn_window({})
	-- Sway sizes the dropdown itself via for_window; maximizing here would fight that.
	if not os.getenv("SWAYSOCK") then
		window:gui_window():maximize()
	end
end)

config.keys = {
	{ key = "Enter", mods = "ALT", action = wezterm.action.DisableDefaultAssignment },
	-- The dropdown is one window with tmux inside. Block WezTerm's own
	-- new-window / new-tab keys: extra windows stack invisibly behind the
	-- dropdown, and the tab bar is hidden so tabs would be invisible too.
	{ key = "n", mods = "CTRL|SHIFT", action = wezterm.action.DisableDefaultAssignment },
	{ key = "t", mods = "CTRL|SHIFT", action = wezterm.action.DisableDefaultAssignment },
	{ key = "Backspace", mods = "CTRL", action = wezterm.action.SendKey({ key = "w", mods = "CTRL" }) },
	{ key = "0", mods = "ALT", action = wezterm.action.SendKey({ key = "0", mods = "ALT" }) },
	{ key = "1", mods = "ALT", action = wezterm.action.SendKey({ key = "1", mods = "ALT" }) },
	{ key = "2", mods = "ALT", action = wezterm.action.SendKey({ key = "2", mods = "ALT" }) },
	{ key = "3", mods = "ALT", action = wezterm.action.SendKey({ key = "3", mods = "ALT" }) },
	{ key = "4", mods = "ALT", action = wezterm.action.SendKey({ key = "4", mods = "ALT" }) },
	{ key = "5", mods = "ALT", action = wezterm.action.SendKey({ key = "5", mods = "ALT" }) },
	{ key = "6", mods = "ALT", action = wezterm.action.SendKey({ key = "6", mods = "ALT" }) },
	{ key = "7", mods = "ALT", action = wezterm.action.SendKey({ key = "7", mods = "ALT" }) },
	{ key = "8", mods = "ALT", action = wezterm.action.SendKey({ key = "8", mods = "ALT" }) },
	{ key = "9", mods = "ALT", action = wezterm.action.SendKey({ key = "9", mods = "ALT" }) },
	-- Encode Ctrl+punctuation as CSI-u so tmux/nvim can bind <C-.> <C-,> <C-;>.
	-- Terminals send nothing useful for these by default; same trick as kitty.conf.
	{ key = ".", mods = "CTRL", action = wezterm.action.SendString("\x1b[46;5u") },
	{ key = ",", mods = "CTRL", action = wezterm.action.SendString("\x1b[44;5u") },
	{ key = ";", mods = "CTRL", action = wezterm.action.SendString("\x1b[59;5u") },
}

-- WezTerm's own keytable has separate default entries for the "shifted" and
-- "unshifted" forms of the same physical key (e.g. "=" and "+" both produce
-- IncreaseFontSize by default, each under both CTRL and CTRL|SHIFT mods).
-- Overriding just one form leaves the others still wired to the built-in
-- zoom, which is how a single Ctrl+0 press fell through to the default
-- ResetFontSize. Cover every form so none of them can fall through.
local increase_keys = { { key = "=", mods = "CTRL" }, { key = "=", mods = "CTRL|SHIFT" }, { key = "+", mods = "CTRL" }, { key = "+", mods = "CTRL|SHIFT" } }
local decrease_keys = { { key = "-", mods = "CTRL" }, { key = "-", mods = "CTRL|SHIFT" }, { key = "_", mods = "CTRL" }, { key = "_", mods = "CTRL|SHIFT" } }
local reset_keys = { { key = "0", mods = "CTRL" }, { key = "0", mods = "CTRL|SHIFT" }, { key = ")", mods = "CTRL" }, { key = ")", mods = "CTRL|SHIFT" } }

for _, k in ipairs(increase_keys) do
	table.insert(config.keys, {
		key = k.key,
		mods = k.mods,
		action = wezterm.action_callback(function(window, pane)
			step_font_size(window, FONT_STEP)
		end),
	})
end
for _, k in ipairs(decrease_keys) do
	table.insert(config.keys, {
		key = k.key,
		mods = k.mods,
		action = wezterm.action_callback(function(window, pane)
			step_font_size(window, -FONT_STEP)
		end),
	})
end
for _, k in ipairs(reset_keys) do
	table.insert(config.keys, {
		key = k.key,
		mods = k.mods,
		action = wezterm.action_callback(function(window, pane)
			reset_font_size(window)
		end),
	})
end

return config
