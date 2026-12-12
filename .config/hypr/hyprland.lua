---@module 'hl'
-- Hyprland config (cleaned up from hyprconf2lua output)

--------------------------------------------------------------------------------
-- MONITORS
--------------------------------------------------------------------------------

local monitors = {
	{ output = "DP-1", mode = "2560x1440@165", position = "6000x0" },
	-- { output = "DP-2", mode = "2560x1440@180", position = "0x0", disabled = true }, -- position = "0x0"
	{ output = "DP-2", mode = "2560x1440@180", position = "0x0" }, -- position = "0x0"
	{ output = "DP-3", mode = "3440x1440@144", position = "2560x0" },
	{ output = "HDMI-A-1", mode = "3840x2160@144", disabled = true }, -- position = "2560x2160"
}

for _, m in ipairs(monitors) do
	m.scale = m.scale or 1
	m.transform = m.transform or 0
	hl.monitor(m)
end

--------------------------------------------------------------------------------
-- PROGRAMS
--------------------------------------------------------------------------------

local terminal = "kitty"
local fileManager = "nautilus"
local menu = "rofi -show drun"
local gnomeSchema = "org.gnome.desktop.interface"
local home = os.getenv("HOME")

--------------------------------------------------------------------------------
-- ENVIRONMENT VARIABLES
--------------------------------------------------------------------------------

local cursorTheme = "catppuccin-mocha-dark-cursors"

local env = {
	-- Cursor
	{ "HYPRCURSOR_THEME", cursorTheme },
	{ "HYPRCURSOR_SIZE", 24 },
	{ "XCURSOR_THEME", cursorTheme },
	{ "XCURSOR_SIZE", 24 },
	-- NVIDIA
	{ "LIBVA_DRIVER_NAME", "nvidia" },
	{ "GBM_BACKEND", "nvidia-drm" },
	{ "__GLX_VENDOR_LIBRARY_NAME", "nvidia" },
	{ "NVD_BACKEND", "direct" },
	{ "MOZ_DISABLE_RDD_SANDBOX", 1 },
	-- Wayland / toolkits
	{ "XDG_SESSION_TYPE", "wayland" },
	{ "QT_QPA_PLATFORM", "wayland" },
	{ "ELECTRON_OZONE_PLATFORM_HINT", "auto" },
	{ "TERM", "kitty" },
	-- Input method (values kept exactly as before, including the literal quotes)
	{ "GTK_IM_MODULE", "'ibus'" },
	{ "QT_IM_MODULE", "'ibus'" },
	{ "GLFW_IM_MODULE", "'ibus'" },
	{ "XMODIFIERS", "'@im=ibus'" },
	-- Misc
	{ "PICO_SDK_PATH", home .. "/Repositories/pico-sdk" },
	-- { "SDL_JOYSTICK_HIDAPI_GAMECUBE", 0 },
}

for _, e in ipairs(env) do
	hl.env(e[1], e[2])
end

--------------------------------------------------------------------------------
-- LOOK, FEEL & INPUT
--------------------------------------------------------------------------------

hl.window_rule({ name = "suppress-maximize-events", match = { class = ".*" }, suppress_event = "maximize" })

hl.config({
	general = {
		gaps_in = 3,
		gaps_out = 6,
		border_size = 2,
		resize_on_border = true,
		extend_border_grab_area = 25,
		allow_tearing = true,
		layout = "dwindle",
		col = {
			active_border = { colors = { "rgb(cba6f7)", "rgb(f5c2e7)" }, angle = 45 },
			inactive_border = "rgb(313244)",
		},
	},

	decoration = {
		rounding = 7,
		active_opacity = 1.0,
		inactive_opacity = 1.0,
		blur = {
			enabled = false,
			size = 3,
			passes = 1,
			vibrancy = 0.1696,
		},
	},

	animations = { enabled = true },
	dwindle = { preserve_split = true },
	master = { new_status = "master" },

	cursor = {
		hide_on_key_press = true,
		default_monitor = "DP-3",
	},

	misc = {
		focus_on_activate = false,
		force_default_wallpaper = -1, -- 0 or 1 disables the anime mascot wallpapers
		enable_swallow = true,
		swallow_regex = "^(kitty)$",
		vrr = 2,
		initial_workspace_tracking = 2,
	},

	render = {
		direct_scanout = 0,
		new_render_scheduling = true,
	},

	input = {
		kb_layout = "us",
		kb_variant = "altgr-intl",
		follow_mouse = 1,
		force_no_accel = true,
		sensitivity = 0, -- -1.0 to 1.0, 0 = no modification
		repeat_delay = 250,
		touchpad = { natural_scroll = false },
	},

	debug = { disable_logs = false },
})

--------------------------------------------------------------------------------
-- KEYBINDINGS
--------------------------------------------------------------------------------

local mainMod = "SUPER"

-- bind("SHIFT", "Q", action) -> "SUPER + SHIFT + Q"; mods = nil -> "SUPER + Q"
local function bind(mods, key, action, opts)
	local combo = mainMod .. (mods and (" + " .. mods) or "") .. " + " .. key
	hl.bind(combo, action, opts)
end

local exec = hl.dsp.exec_cmd

-- Core
bind(nil, "Q", exec(terminal))
bind(nil, "C", hl.dsp.window.close())
bind(nil, "M", hl.dsp.exit())
bind(nil, "E", exec(fileManager))
bind(nil, "V", hl.dsp.window.float())
bind(nil, "F", hl.dsp.window.fullscreen())
bind(nil, "D", exec(menu))
bind(nil, "P", hl.dsp.window.pin())
bind("SHIFT", "V", exec(terminal .. " --class clipse -e clipse"))

-- Own applications
bind("SHIFT", "Q", exec("firefox"))
bind("SHIFT", "W", exec("killall gjs && hyprpanel"))
bind(nil, "W", exec(home .. "/scripts/wallpaper_toggle.sh"))
bind("ALT", "L", exec("hyprlock"))

-- Screenshots (window / region)
bind("CTRL", "S", exec("hyprshot -m window --raw --freeze | gradia"))
bind("SHIFT", "S", exec("hyprshot -m region -z --raw --freeze | gradia"))

-- Move focus (arrows + vim keys)
for dir, keys in pairs({
	left = { "left", "h" },
	right = { "right", "l" },
	up = { "up", "k" },
	down = { "down", "j" },
}) do
	for _, key in ipairs(keys) do
		bind(nil, key, hl.dsp.focus({ direction = dir }))
	end
end

-- Workspaces 1-10:
--   SUPER + n          switch to workspace
--   SUPER + SHIFT + n  move window and follow
--   SUPER + CTRL + n   move window silently
for ws = 1, 10 do
	local key = tostring(ws % 10)
	bind(nil, key, hl.dsp.focus({ workspace = ws }))
	bind("SHIFT", key, hl.dsp.window.move({ workspace = ws }))
	bind("CTRL", key, hl.dsp.window.move({ workspace = ws, follow = false }))
end

-- Special workspaces (scratchpads)
for key, name in pairs({ X = "magic", Z = "tmp" }) do
	bind(nil, key, hl.dsp.workspace.toggle_special(name))
	bind("SHIFT", key, hl.dsp.window.move({ workspace = "special:" .. name }))
end

-- Scroll through existing workspaces
bind(nil, "mouse_down", hl.dsp.focus({ workspace = "e+1" }))
bind(nil, "mouse_up", hl.dsp.focus({ workspace = "e-1" }))

-- Move current workspace to the monitor on the left/right
-- (converter flagged movecurrentworkspacetomonitor for review; verify if it misbehaves)
bind("SHIFT", "h", hl.dsp.workspace.move({ monitor = "l" }))
bind("SHIFT", "l", hl.dsp.workspace.move({ monitor = "r" }))

-- Move/resize windows with LMB/RMB drag
bind(nil, "mouse:272", hl.dsp.window.drag(), { mouse = true })
bind(nil, "mouse:273", hl.dsp.window.resize(), { mouse = true })

-- Media keys (work while locked)
for key, cmd in pairs({
	XF86AudioLowerVolume = "wayle audio output-volume -2",
	XF86AudioRaiseVolume = "wayle audio output-volume +2",
	XF86AudioPlay = "playerctl play-pause",
	XF86AudioPrev = "playerctl previous",
	XF86AudioNext = "playerctl next",
}) do
	hl.bind(key, exec(cmd), { locked = true })
end

--------------------------------------------------------------------------------
-- WINDOW RULES
--------------------------------------------------------------------------------

local function rule(match, props)
	props.match = match
	hl.window_rule(props)
end

-- Tearing for FFXIV
rule({ title = "^(FINAL FANTASY XIV)$" }, { immediate = true })

-- Steam (unanchored "steam" also matches steam_app_* windows, as before)
rule({ class = "steam" }, { float = true, workspace = "4 silent" })
rule({ title = "Steam- News" }, { float = true, workspace = "4 silent" })
rule({ title = "^(Steam)$" }, { size = "1600 900", center = true })
rule({ title = "^(Friends List)$" }, { size = "500 800" })

-- Plain floats
for _, title in ipairs({
	"^(nwg-look)$",
	"^(FF Logs Uploader)$",
	"^(Docker Desktop)$",
	"^(Lan Mouse)$",
}) do
	rule({ title = title }, { float = true })
end

for _, class in ipairs({
	"^(org.speedcrunch.speedcrunch)$",
	"^(org.kde.polkit-kde-authentication-agent-1)$",
	"^(Slippi Launcher)$",
	"^(Apprun)$",
	"^(rwing)$",
}) do
	rule({ class = class }, { float = true })
end

-- Floats with size / placement / workspace
rule({ class = "^(firefox)$" }, { float = true, workspace = "1 silent" })
rule({ class = "^(org.mozilla.Thunderbird)$" }, { float = true, workspace = "6 silent" })
rule({ class = "^(org.gnome.clocks)$" }, { float = true, size = "500 500" })
rule({ class = "(clipse)" }, { float = true, size = "622 652" })
rule({ title = "^(FF Logs)$" }, { float = true, size = "400 300", workspace = 4 })
rule({ class = "^(org.pulseaudio.pavucontrol)$" }, { float = true, size = "1300 800", center = true })
rule({ class = "^(be.alexandervanhee.gradia)$" }, { float = true, center = true })
rule({ class = "^(org.gnome.Nautilus)$" }, { float = true, size = "1500 1000" })
rule({ class = "^(Bitwarden)$" }, { float = true, size = "1500 1000", center = true })
rule({ class = "^(Docker Desktop)$" }, { size = "1600 900", center = true })
rule({ title = "^(Open Files)$" }, { center = true })
rule({ title = "^(Dolphin)$" }, { tile = true })

-- Default workspaces
for class, ws in pairs({
	["^(Godot)$"] = "2 silent",
	["^(discord)$"] = "3 silent",
	["^(vesktop)$"] = "3 silent",
	["^(XIVLauncher.Core)$"] = "4 silent",
	["^(REAPER)$"] = "4 silent",
	["^(steam_app_39210)$"] = 4,
	["^(ffxiv_dx11.exe)$"] = 4,
	["^(Spotify)$"] = "5 silent",
}) do
	rule({ class = class }, { workspace = ws })
end

rule({ class = "^(steam_app_2694490)$" }, { fullscreen = true })

-- REAPER popups: the converter dropped the actual property, so these rules
-- currently do nothing. Uncomment once the Lua name for no_initial_focus is confirmed.
-- rule({ class = "REAPER", title = "^(menu)$" }, { no_initial_focus = true })
-- rule({ class = "REAPER", title = "^$" }, { no_initial_focus = true })

--------------------------------------------------------------------------------
-- WORKSPACE RULES
--------------------------------------------------------------------------------

for ws, monitor in ipairs({ "DP-2", "DP-3", "DP-1", "DP-3", "DP-3", "DP-3" }) do
	hl.workspace_rule({ workspace = ws, monitor = monitor })
end

--------------------------------------------------------------------------------
-- AUTOSTART
--------------------------------------------------------------------------------

-- Wallpaper Engine IDs:
-- 1288514554 Red dress tree girl
-- 1682963130 Suburb Girl
-- 2249576063 Snowy Girl
-- 2872601786 Rainy Beach
-- 3251872199 Samurai Forest
local wallpaperId = "3251872199"

hl.on("hyprland.start", function()
	for _, cmd in ipairs({
		"systemctl --user import-environment HYPRLAND_INSTANCE_SIGNATURE",
		"dbus-update-activation-environment --systemd WAYLAND_DISPLAY XDG_CURRENT_DESKTOP",
		"/usr/lib/polkit-kde-authentication-agent-1",
		"hyprpaper",
		"wayle panel start",
		"clipse -listen",
		"sleep 3; linux-wallpaperengine --no-audio-processing --silent --screen-root DP-3 --fps 30 "
			.. wallpaperId
			.. " --screenshot "
			.. home
			.. "/.config/background.png",
		"sleep 1; magick convert ~/.config/background.png -flip ~/.config/background_flipped.png",
		"[workspace 2] " .. terminal,
		home .. '/scripts/hyprland.sh "firefox" "org.mozilla.Thunderbird"',
		"xrandr --output DP-3 --primary",
		"[workspace 1 silent; tile] firefox",
		"sleep 2; vesktop & spotify",
		"sleep 2; thunderbird & steam & bitwarden-desktop",
		"sleep 3; wpaperd",
		"sleep 2; ibus start --type wayland",
	}) do
		hl.exec_cmd(cmd)
	end
end)

-- Re-applied on every reload
hl.on("config.reloaded", function()
	for key, value in pairs({
		["gtk-theme"] = "'Breeze-Dark'",
		["icon-theme"] = "'breeze-dark'",
		["cursor-theme"] = "'" .. cursorTheme .. "'",
		["font-name"] = "'Open Sans 10'",
		["color-scheme"] = "'prefer-dark'",
	}) do
		hl.exec_cmd(("gsettings set %s %s %s"):format(gnomeSchema, key, value))
	end
end)
