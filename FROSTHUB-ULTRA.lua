--[[
	FROSTHUB ULTRA — rewrite
	executor: precisa de getgenv (Drawing p/ anel de FOV e radar)
	F1 menu · F2 aimbot · F3 esp · F4 freecam · F5 speed · F6 pulo
	F7 fly · F8 noclip · F9 fullbright · F10 radar
	segura MouseButton2 p/ mirar · config ao vivo em getgenv().FrostHub
	injeta fechado · F1 (ou o botao ❄) abre e fecha
	kill: ALTO-DESTRUIÇÃO na sidebar (2 cliques) ou getgenv().FrostHub_Unload()
	reinjetar o script mata a instancia anterior automaticamente
]]

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local Lighting = game:GetService("Lighting")
local CoreGui = game:GetService("CoreGui")
local ContextActionService = game:GetService("ContextActionService")
local SoundService = game:GetService("SoundService")
local TeleportService = game:GetService("TeleportService")
local HttpService = game:GetService("HttpService")
local Workspace = workspace

local LocalPlayer = Players.LocalPlayer
local Camera = workspace.CurrentCamera
local HAS_DRAWING = Drawing ~= nil

local CLICK_VOLUME = 0.7
for _, child in ipairs(SoundService:GetChildren()) do
	if child:IsA("Sound") and child.Name == "FrostHubClick" then
		child:Destroy()
	end
end
local click_sound = Instance.new("Sound")
click_sound.Name = "FrostHubClick"
click_sound.SoundId = "rbxassetid://6895079853"
click_sound.Volume = CLICK_VOLUME
click_sound.PlaybackSpeed = 1.05
click_sound.Parent = SoundService

local function play_click(volume)
	pcall(function()
		local cfg = nil
		local getter = getgenv
		if type(getter) == "function" then
			cfg = getter().FrostHub
		end
		if cfg and cfg.UI.ClickMuted then
			return
		end
		click_sound.Volume = volume or (cfg and cfg.UI.ClickVolume) or CLICK_VOLUME
		click_sound.TimePosition = 0
		click_sound:Play()
	end)
end

-- ====================== CONFIG ======================
local Config = {
	Version = "V3.1",
	News = "config salva, fly novo, ESP box/tracer, radar com zoom e perfis",
	UpdateUrl = "https://raw.githubusercontent.com/vhchego/FROSTHUB-ULTRA/main/FROSTHUB-ULTRA.lua",
	TeamCheck = true,
	Aimbot = {
		Enabled = false,
		AimKey = Enum.UserInputType.MouseButton2,
		FOV = 140,
		Smoothness = 0,
		TargetMode = "Head",
		ShowFOV = true,
		FOVColor = Color3.fromRGB(155, 232, 255),
		VisibleCheck = true,
	},
	Hitbox = {
		Enabled = false,
		ExpandFactor = 1.2,
		HoldOnly = false,
		Parts = {
			Head = true,
			Torso = true,
			Arms = false,
			Legs = false,
		},
	},
	ESP = {
		Enabled = false,
		ShowName = true,
		ShowDistance = true,
		ShowHealth = true,
		ShowBox = false,
		ShowTracer = false,
		ShowSkeleton = false,
		ShowHealthBar = true,
		TeamColor = false,
		TextColor = Color3.fromRGB(234, 244, 255),
		Font = Enum.Font.GothamBold,
		TextSize = 12,
		HighlightEnabled = true,
		HighlightColor = Color3.fromRGB(253, 164, 175),
		HighlightTransparency = 0.55,
	},
	Speed = {
		WalkEnabled = false,
		WalkSpeed = 55,
		JumpEnabled = false,
		JumpForce = 200,
	},
	Movement = {
		AntiRagdoll = false,
		AntiFall = false,
	},
	Fly = {
		FlyEnabled = false,
		FlySpeed = 120,
		VerticalSpeed = 80,
		NoClipEnabled = false,
	},
	Visual = { FullBrightEnabled = false },
	FreeCam = {
		Enabled = false,
		Speed = 50,
		SpeedStep = 10,
		MinSpeed = 10,
		MaxSpeed = 300,
		Sensitivity = 0.5,
	},
	Radar = {
		Enabled = false,
		Range = 250,
		FrostFilter = false,
		RotateWithCamera = false,
		ShowHeight = true,
	},
	Profile = {
		Mode = "Off",
		AutoByPlace = true,
	},
	HUD = {
		Enabled = false,
		RegionX = 16,
		RegionY = 16,
		PingX = 16,
		PingY = 52,
		FpsX = 16,
		FpsY = 88,
	},
	UI = {
		MenuKey = Enum.KeyCode.F1,
		AimbotKey = Enum.KeyCode.F2,
		ESPKey = Enum.KeyCode.F3,
		FreeCamKey = Enum.KeyCode.F4,
		WalkKey = Enum.KeyCode.F5,
		JumpKey = Enum.KeyCode.F6,
		FlyKey = Enum.KeyCode.F7,
		NoClipKey = Enum.KeyCode.F8,
		FullBrightKey = Enum.KeyCode.F9,
		RadarKey = Enum.KeyCode.F10,
		MenuEnabled = false,
		AccentColor = Color3.fromRGB(155, 232, 255),
		Accent2Color = Color3.fromRGB(94, 234, 212),
		BlueColor = Color3.fromRGB(96, 165, 250),
		VioletColor = Color3.fromRGB(167, 139, 250),
		RoseColor = Color3.fromRGB(253, 164, 175),
		BackgroundColor = Color3.fromRGB(5, 8, 15),
		SectionColor = Color3.fromRGB(8, 17, 32),
		PanelColor = Color3.fromRGB(10, 20, 36),
		ControlColor = Color3.fromRGB(13, 25, 44),
		BorderColor = Color3.fromRGB(155, 232, 255),
		TextColor = Color3.fromRGB(234, 244, 255),
		SubTextColor = Color3.fromRGB(143, 163, 189),
		AccentTextColor = Color3.fromRGB(4, 20, 31),
		WindowWidth = 380,
		WindowHeight = 520,
		MinWidth = 380,
		MinHeight = 460,
		Scale = 1,
		Opacity = 1,
		ClickVolume = 0.7,
		ClickMuted = false,
		Theme = "Ice",
	},
}

local env = getgenv or function() return _G end
env().FrostHub = Config

-- injetou de novo? mata a instancia anterior antes de criar qualquer coisa
do
	local prev = env().FrostHub_Unload
	if type(prev) == "function" then
		pcall(prev)
	end
	env().FrostHub_Unload = nil
end

-- ====================== CONFIG PERSISTENCIA ======================
local CONFIG_FILE = "FrostHubConfig.cfg"
local CONFIG_SKIP_TOP = {
	Version = true,
	News = true,
	UpdateUrl = true,
	HUD = true,
}

local CONFIG_LIMITS = {
	["Aimbot.FOV"] = { 20, 400 },
	["Aimbot.Smoothness"] = { 0, 0.95 },
	["Hitbox.ExpandFactor"] = { 1, 3 },
	["ESP.TextSize"] = { 8, 24 },
	["ESP.HighlightTransparency"] = { 0, 1 },
	["Speed.WalkSpeed"] = { 1, 1000 },
	["Speed.JumpForce"] = { 10, 1000 },
	["Fly.FlySpeed"] = { 10, 400 },
	["Fly.VerticalSpeed"] = { 10, 400 },
	["FreeCam.Speed"] = { 10, 300 },
	["FreeCam.Sensitivity"] = { 0.05, 2 },
	["Radar.Range"] = { 80, 600 },
	["UI.Scale"] = { 0.75, 1.5 },
	["UI.Opacity"] = { 0.6, 1 },
	["UI.ClickVolume"] = { 0, 1 },
	["UI.WindowWidth"] = { 320, 2000 },
	["UI.WindowHeight"] = { 360, 1600 },
}

local function read_file(name)
	local read = env().readfile
	if type(read) ~= "function" then
		read = readfile
	end
	if type(read) ~= "function" then
		return nil
	end
	local ok, content = pcall(read, name)
	if ok and type(content) == "string" then
		return content
	end
	return nil
end

local function write_file(name, content)
	local write = env().writefile
	if type(write) ~= "function" then
		write = writefile
	end
	if type(write) ~= "function" then
		return false
	end
	return pcall(write, name, content)
end

local function http_get(url)
	local ok, body = pcall(function()
		return game:HttpGet(url)
	end)
	if ok and type(body) == "string" then
		return body
	end
	return nil
end

local function encode_config_value(value)
	local kind = typeof(value)
	if kind == "boolean" then
		return value and "1" or "0"
	elseif kind == "number" then
		if value ~= value or value == math.huge or value == -math.huge then
			return nil
		end
		return string.format("%.6g", value)
	elseif kind == "string" then
		if string.find(value, "\n", 1, true) then
			return nil
		end
		return value
	elseif kind == "Color3" then
		return string.format(
			"rgb(%d,%d,%d)",
			math.floor(value.R * 255 + 0.5),
			math.floor(value.G * 255 + 0.5),
			math.floor(value.B * 255 + 0.5)
		)
	elseif kind == "EnumItem" then
		local name = string.match(tostring(value), "%.([%w_]+)$")
		if name then
			return "enum:" .. name
		end
	end
	return nil
end

local function decode_config_value(raw, default)
	local kind = typeof(default)
	if kind == "boolean" then
		if raw == "1" then
			return true
		elseif raw == "0" then
			return false
		end
	elseif kind == "number" then
		local number = tonumber(raw)
		if number and number == number and number ~= math.huge and number ~= -math.huge then
			return number
		end
	elseif kind == "string" then
		return raw
	elseif kind == "Color3" then
		local r, g, b = string.match(raw, "^rgb%((%d+),(%d+),(%d+)%)$")
		if r then
			return Color3.fromRGB(tonumber(r), tonumber(g), tonumber(b))
		end
	elseif kind == "EnumItem" then
		local name = string.match(raw, "^enum:([%w_]+)$")
		if name then
			local ok, item = pcall(function()
				return default.EnumType[name]
			end)
			if ok and item then
				return item
			end
		end
	end
	return nil
end

local function config_collect(out, tbl, prefix)
	local keys = {}
	for key in pairs(tbl) do
		table.insert(keys, key)
	end
	table.sort(keys, function(a, b)
		return tostring(a) < tostring(b)
	end)
	for _, key in ipairs(keys) do
		local value = tbl[key]
		local path = prefix .. tostring(key)
		if type(value) == "table" then
			if not CONFIG_SKIP_TOP[path] then
				config_collect(out, value, path .. ".")
			end
		elseif path ~= "UI.MenuEnabled" then
			local encoded = encode_config_value(value)
			if encoded then
				table.insert(out, path .. "=" .. encoded)
			end
		end
	end
end

local function config_apply_line(line)
	local path, raw = string.match(line, "^([%w_%.]+)=(.*)$")
	if not path or raw == nil then
		return
	end
	local parts = {}
	for part in string.gmatch(path, "[^%.]+") do
		table.insert(parts, part)
	end
	if #parts == 0 then
		return
	end
	local node = Config
	for index = 1, #parts - 1 do
		local next_node = node[parts[index]]
		if type(next_node) ~= "table" then
			return
		end
		node = next_node
	end
	local key = parts[#parts]
	local current = node[key]
	if current == nil then
		return
	end
	local value = decode_config_value(raw, current)
	if value == nil then
		return
	end
	local limits = CONFIG_LIMITS[path]
	if limits and type(value) == "number" then
		value = math.clamp(value, limits[1], limits[2])
	end
	if typeof(value) == typeof(current) then
		node[key] = value
	end
end

local function load_config()
	local content = read_file(CONFIG_FILE)
	if not content then
		return false
	end
	for line in string.gmatch(content, "[^\r\n]+") do
		config_apply_line(line)
	end
	if Config.Aimbot.TargetMode ~= "Head" and Config.Aimbot.TargetMode ~= "Torso" and Config.Aimbot.TargetMode ~= "Random" then
		Config.Aimbot.TargetMode = "Head"
	end
	if Config.Profile.Mode ~= "Off" and Config.Profile.Mode ~= "Legit" and Config.Profile.Mode ~= "Rage" then
		Config.Profile.Mode = "Off"
	end
	if Config.UI.Theme ~= "Ice" and Config.UI.Theme ~= "Violet" and Config.UI.Theme ~= "Rose" then
		Config.UI.Theme = "Ice"
	end
	Config.UI.WindowWidth = math.max(Config.UI.WindowWidth, Config.UI.MinWidth)
	Config.UI.WindowHeight = math.max(Config.UI.WindowHeight, Config.UI.MinHeight)
	return true
end

local function save_config()
	local lines = {}
	config_collect(lines, Config, "")
	write_file(CONFIG_FILE, table.concat(lines, "\n") .. "\n")
end

local config_save_token = 0
local function mark_config_dirty()
	config_save_token = config_save_token + 1
	local token = config_save_token
	task.delay(0.5, function()
		if token == config_save_token then
			save_config()
		end
	end)
end

load_config()

-- ====================== PERFIS ======================
local PROFILE_FILE = "FrostHubProfiles.cfg"

local PROFILE_PRESETS = {
	Legit = {
		Aimbot = { Enabled = true, Smoothness = 0.7, FOV = 80, TargetMode = "Torso", ShowFOV = false, VisibleCheck = true },
		ESP = { Enabled = false, ShowBox = false, ShowTracer = false },
		Hitbox = { Enabled = false, HoldOnly = true },
		Speed = { WalkEnabled = false, WalkSpeed = 24 },
		Fly = { FlyEnabled = false, NoClipEnabled = false },
		Radar = { Enabled = false },
		Visual = { FullBrightEnabled = false },
	},
	Rage = {
		Aimbot = { Enabled = true, Smoothness = 0, FOV = 220, TargetMode = "Head", ShowFOV = true, VisibleCheck = false },
		ESP = { Enabled = true, ShowBox = true, ShowTracer = true },
		Hitbox = { Enabled = true, HoldOnly = false, ExpandFactor = 1.4 },
		Speed = { WalkEnabled = true, WalkSpeed = 80 },
		Fly = { FlyEnabled = false, NoClipEnabled = false },
		Radar = { Enabled = false },
		Visual = { FullBrightEnabled = false },
	},
}

local place_profiles = {}

local function load_place_profiles()
	place_profiles = {}
	local content = read_file(PROFILE_FILE)
	if not content then
		return
	end
	for line in string.gmatch(content, "[^\r\n]+") do
		local id, mode = string.match(line, "^(%d+)=(%a+)$")
		if id and (mode == "Off" or mode == "Legit" or mode == "Rage") then
			place_profiles[id] = mode
		end
	end
end

local function save_place_profiles()
	local ids = {}
	for id in pairs(place_profiles) do
		table.insert(ids, id)
	end
	table.sort(ids)
	local lines = {}
	for _, id in ipairs(ids) do
		table.insert(lines, id .. "=" .. place_profiles[id])
	end
	write_file(PROFILE_FILE, table.concat(lines, "\n") .. (#lines > 0 and "\n" or ""))
end

local function save_place_profile(mode)
	place_profiles[tostring(game.PlaceId)] = mode
	save_place_profiles()
end

load_place_profiles()

-- ====================== HUD PERSISTENCIA ======================
local HUD_FILE = "FrostHubHUD.cfg"

local function hud_read_file()
	local read = env().readfile
	if type(read) ~= "function" then
		read = readfile
	end
	if type(read) ~= "function" then
		return nil
	end
	local ok, content = pcall(read, HUD_FILE)
	if ok and type(content) == "string" then
		return content
	end
	return nil
end

local function hud_write_file(content)
	local write = env().writefile
	if type(write) ~= "function" then
		write = writefile
	end
	if type(write) ~= "function" then
		return false
	end
	local ok = pcall(write, HUD_FILE, content)
	return ok
end

local HUD_KEY_MAP = {
	regx = "RegionX",
	regy = "RegionY",
	pingx = "PingX",
	pingy = "PingY",
	fpsx = "FpsX",
	fpsy = "FpsY",
	regionx = "RegionX",
	regiony = "RegionY",
}

local function apply_hud_state(raw)
	if type(raw) ~= "string" then
		return false
	end
	local parsed = false
	for key, value in string.gmatch(raw, "([%a_]+)=(%-?%d+%.?%d*)") do
		local lower = string.lower(key)
		if lower == "enabled" then
			Config.HUD.Enabled = value == "1"
			parsed = true
		else
			local prop = HUD_KEY_MAP[lower]
			if prop then
				Config.HUD[prop] = tonumber(value) or Config.HUD[prop]
				parsed = true
			end
		end
	end
	return parsed
end

local function load_hud_state()
	if apply_hud_state(hud_read_file()) then
		return
	end
	-- arquivo indisponivel (ou vazio): usa o cache da sessao, que sobrevive a reinjecao
	apply_hud_state(env().FrostHub_HUD_State)
end

local function hud_state_payload()
	return string.format(
		"enabled=%d\nregx=%d\nregy=%d\npingx=%d\npingy=%d\nfpsx=%d\nfpsy=%d\n",
		Config.HUD.Enabled and 1 or 0,
		math.floor(Config.HUD.RegionX),
		math.floor(Config.HUD.RegionY),
		math.floor(Config.HUD.PingX),
		math.floor(Config.HUD.PingY),
		math.floor(Config.HUD.FpsX),
		math.floor(Config.HUD.FpsY)
	)
end

local function save_hud_state()
	local payload = hud_state_payload()
	env().FrostHub_HUD_State = payload
	hud_write_file(payload)
end

load_hud_state()

local KeyBinds = {
	{ id = "Menu", label = "Menu", key = "MenuKey" },
	{ id = "Aimbot", label = "Aimbot", key = "AimbotKey" },
	{ id = "ESP", label = "ESP", key = "ESPKey" },
	{ id = "Radar", label = "Radar", key = "RadarKey" },
	{ id = "FreeCam", label = "Free Cam", key = "FreeCamKey" },
	{ id = "Walk", label = "WalkSpeed", key = "WalkKey" },
	{ id = "Jump", label = "Pulo", key = "JumpKey" },
	{ id = "Fly", label = "Fly", key = "FlyKey" },
	{ id = "NoClip", label = "NoClip", key = "NoClipKey" },
	{ id = "FullBright", label = "Full Bright", key = "FullBrightKey" },
}

local DEFAULT_KEYS = {
	MenuKey = Enum.KeyCode.F1,
	AimbotKey = Enum.KeyCode.F2,
	ESPKey = Enum.KeyCode.F3,
	FreeCamKey = Enum.KeyCode.F4,
	WalkKey = Enum.KeyCode.F5,
	JumpKey = Enum.KeyCode.F6,
	FlyKey = Enum.KeyCode.F7,
	NoClipKey = Enum.KeyCode.F8,
	FullBrightKey = Enum.KeyCode.F9,
	RadarKey = Enum.KeyCode.F10,
}

local function sanitize_keybinds()
	local used = {}
	for _, bind in ipairs(KeyBinds) do
		local key = Config.UI[bind.key]
		if typeof(key) ~= "EnumItem" or key.EnumType ~= Enum.KeyCode or used[key.Name] then
			Config.UI[bind.key] = DEFAULT_KEYS[bind.key]
			key = Config.UI[bind.key]
		end
		used[key.Name] = true
	end
end
sanitize_keybinds()

-- ====================== ESTADO ======================
local unload_flag = false
local holding_aim = false
local space_held = false
local WALK_FALLBACK_SPEED = 16
local default_walkspeed = nil
local walk_speed_dirty = false
local original_lighting = nil
local fov_circle = nil
local esp_clock = 0
local loop_errors = 0
local loop_notified = {}

local esp_data = {}
local hitbox_cache = {}
local noclip_saved = {}

local fly_gyro = nil
local fly_vel = nil

local freecam_state = {
	active = false,
	rot_x = 0,
	rot_y = 0,
	cframe = CFrame.new(),
	saved_type = nil,
	anchored_root = nil,
}

local ui = {
	screen = nil,
	frame = nil,
	conns = {},
	toggle_visuals = {},
	keybind_refresh = {},
	rebinding = nil,
	rebind_button = nil,
	closing = false,
	reopen_after_close = false,
	canvas = nil,
	canvas_scale = nil,
	pill_hint = nil,
	refresh_info = nil,
	last_tab = "Aimbot",
}

-- ====================== STATS (regiao, ping, fps) ======================
local stats = {
	fps = 0,
	ping = 0,
	region = "--",
}

local stats_conn = nil
local stats_frames = 0
local stats_elapsed = 0
local stats_ping_clock = 0

local function read_ping_ms()
	local ok, value = pcall(function()
		return game:GetService("Stats").Network.ServerStatsItem["Data Ping"]:GetValue()
	end)
	if ok and type(value) == "number" and value > 0 then
		return math.clamp(math.floor(value + 0.5), 1, 9999)
	end
	local ok2, ping = pcall(function()
		return LocalPlayer:GetNetworkPing()
	end)
	if ok2 and type(ping) == "number" and ping > 0 then
		local ms = ping
		if ms < 1 then
			ms = ms * 1000
		end
		return math.clamp(math.floor(ms + 0.5), 1, 9999)
	end
	if ok and type(value) == "number" then
		return math.max(0, math.floor(value + 0.5))
	end
	return 0
end

local function sanitize_region(value)
	if type(value) ~= "string" then
		return nil
	end
	local trimmed = string.match(value, "^%s*(.-)%s*$") or value
	if trimmed == "" then
		return nil
	end
	local upper = string.upper(trimmed)
	if upper == "UNKNOWN" or upper == "NONE" or upper == "N/A" or upper == "NA" or upper == "??" or upper == "--" then
		return nil
	end
	if string.match(upper, "^%a%a%a?$") then
		return upper
	end
	return nil
end

local function try_region_api()
	local ok, code = pcall(function()
		return game:GetService("LocalizationService"):GetCountryRegionForPlayerAsync(LocalPlayer)
	end)
	if ok then
		return sanitize_region(code)
	end
	return nil
end

local function try_region_locale()
	local ok, service = pcall(function()
		return game:GetService("LocalizationService")
	end)
	if not ok or not service then
		return nil
	end
	for _, prop in ipairs({ "SystemLocaleId", "RobloxLocaleId" }) do
		local ok2, locale = pcall(function()
			return service[prop]
		end)
		if ok2 and type(locale) == "string" and locale ~= "" then
			local short = string.match(locale, "[-_](%a%a%a?)$") or string.match(locale, "^(%a%a)")
			local valid = sanitize_region(short)
			if valid then
				return valid
			end
		end
	end
	return nil
end

local function resolve_region()
	local fallback = try_region_locale()
	if fallback then
		stats.region = fallback
	end
	local code = try_region_api()
	if code then
		stats.region = code
		return
	end
	-- join instavel: tenta mais algumas vezes antes de aceitar o locale
	for _ = 1, 4 do
		task.wait(1)
		code = try_region_api()
		if code then
			stats.region = code
			return
		end
	end
	-- locale pode nao refletir o pais do servidor; se a API responder depois, corrige
	for _ = 1, 6 do
		task.wait(5)
		code = try_region_api()
		if code then
			stats.region = code
			return
		end
	end
	if not fallback then
		stats.region = "--"
	end
end

local function start_stats()
	stats.fps = 60
	stats.ping = read_ping_ms()
	task.spawn(resolve_region)
	stats_conn = RunService.RenderStepped:Connect(function(dt)
		stats_frames = stats_frames + 1
		stats_elapsed = stats_elapsed + dt
		if stats_elapsed >= 0.5 then
			stats.fps = math.floor(stats_frames / stats_elapsed + 0.5)
			stats_frames = 0
			stats_elapsed = 0
			stats_ping_clock = stats_ping_clock + 0.5
			if stats_ping_clock >= 1 then
				stats_ping_clock = 0
				stats.ping = read_ping_ms()
			end
		end
	end)
end

local open_menu
local unload
local set_hud_enabled
local create_indicator
local create_hud

local CURSOR_BIND = "FrostHubCursor"
local cursor_lock = false
local cursor_saved_behavior = nil
local cursor_saved_icon = nil

local input_lock = {
	locked = false,
	frozen = false,
	humanoid = nil,
	walk = nil,
	jump_power = nil,
	jump_height = nil,
}

local function release_cursor()
	if cursor_lock then
		return
	end
	cursor_lock = true
	cursor_saved_behavior = UserInputService.MouseBehavior
	cursor_saved_icon = UserInputService.MouseIconEnabled
	UserInputService.MouseBehavior = Enum.MouseBehavior.Default
	UserInputService.MouseIconEnabled = true
end

local function restore_cursor()
	if not cursor_lock then
		return
	end
	cursor_lock = false
	UserInputService.MouseBehavior = cursor_saved_behavior or Enum.MouseBehavior.Default
	UserInputService.MouseIconEnabled = cursor_saved_icon == true
	cursor_saved_behavior = nil
	cursor_saved_icon = nil
end

local function apply_character_lock(char)
	if not input_lock.locked or not char then
		return
	end
	local hum = char:FindFirstChildOfClass("Humanoid")
	if not hum then
		return
	end
	input_lock.humanoid = hum
	input_lock.frozen = true
	if hum.WalkSpeed > 0 then
		input_lock.walk = hum.WalkSpeed
	elseif not input_lock.walk or input_lock.walk <= 0 then
		input_lock.walk = 16
	end
	if hum.UseJumpPower then
		if hum.JumpPower > 0 then
			input_lock.jump_power = hum.JumpPower
		elseif not input_lock.jump_power or input_lock.jump_power <= 0 then
			input_lock.jump_power = 50
		end
	else
		if hum.JumpHeight > 0 then
			input_lock.jump_height = hum.JumpHeight
		elseif not input_lock.jump_height or input_lock.jump_height <= 0 then
			input_lock.jump_height = 7.2
		end
	end
	hum.WalkSpeed = 0
	if hum.UseJumpPower then
		hum.JumpPower = 0
	else
		hum.JumpHeight = 0
	end
end

local function lock_game_input()
	if input_lock.locked then
		return
	end
	input_lock.locked = true
	holding_aim = false

	apply_character_lock(LocalPlayer.Character)

	local keys = {}
	for _, key in ipairs(Enum.KeyCode:GetEnumItems()) do
		if key ~= Enum.KeyCode.Unknown then
			table.insert(keys, key)
		end
	end
	pcall(function()
		ContextActionService:BindActionAtPriority("FrostHubInputLock", function()
			return Enum.ContextActionResult.Sink
		end, false, 3000, table.unpack(keys))
	end)
end

local function unlock_game_input()
	input_lock.locked = false

	if input_lock.frozen then
		local char = LocalPlayer.Character
		local hum = char and char:FindFirstChildOfClass("Humanoid")
		if not (hum and hum.Parent) then
			hum = input_lock.humanoid
		end
		if hum and hum.Parent then
			local walk = input_lock.walk
			if not walk or walk <= 0 then
				walk = 16
			end
			hum.WalkSpeed = walk
			if hum.UseJumpPower then
				local jump_power = input_lock.jump_power
				if not jump_power or jump_power <= 0 then
					jump_power = 50
				end
				hum.JumpPower = jump_power
			else
				local jump_height = input_lock.jump_height
				if not jump_height or jump_height <= 0 then
					jump_height = 7.2
				end
				hum.JumpHeight = jump_height
			end
		end
	end
	input_lock.frozen = false
	input_lock.humanoid = nil
	input_lock.walk = nil
	input_lock.jump_power = nil
	input_lock.jump_height = nil

	-- solta sempre, mesmo que o estado tenha se perdido no caminho
	pcall(function()
		ContextActionService:UnbindAction("FrostHubInputLock")
	end)
end

local function enforce_menu_lock()
	if unload_flag then
		return
	end
	if not input_lock.locked then
		return
	end
	if not (ui.screen and ui.screen.Enabled) then
		unlock_game_input()
		return
	end
	UserInputService.MouseBehavior = Enum.MouseBehavior.Default
	UserInputService.MouseIconEnabled = true
	local char = LocalPlayer.Character
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	if not (hum and hum.Parent) then
		hum = input_lock.humanoid
	end
	if hum and hum.Parent then
		hum.WalkSpeed = 0
		if hum.UseJumpPower then
			hum.JumpPower = 0
		else
			hum.JumpHeight = 0
		end
	end
end

local runtime_conns = {}
local input_conns = {}

local radar = {
	active = false,
	objects = {},
	dots = {},
	labels = {},
	center = Vector2.zero,
	dir_line = nil,
	zoom_text = nil,
	status_text = nil,
	viewport_conn = nil,
}
local RADAR_HALF = 95

-- ====================== HELPERS ======================
local function add_corner(parent, radius)
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, radius)
	corner.Parent = parent
	return corner
end

local function add_stroke(parent, color, thickness, transparency)
	local stroke = Instance.new("UIStroke")
	stroke.Color = color
	stroke.Thickness = thickness or 1
	stroke.Transparency = transparency or 0
	stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	stroke.LineJoinMode = Enum.LineJoinMode.Round
	stroke.Parent = parent
	return stroke
end

local function add_gradient(parent, stops, rotation)
	local keypoints = {}
	for _, stop in ipairs(stops) do
		table.insert(keypoints, ColorSequenceKeypoint.new(stop[1], stop[2]))
	end
	local gradient = Instance.new("UIGradient")
	gradient.Color = ColorSequence.new(keypoints)
	gradient.Rotation = rotation or 0
	gradient.Parent = parent
	return gradient
end

local function get_ui_parent()
	local ok, hui = pcall(function()
		return gethui and gethui()
	end)
	if ok and hui then
		return hui
	end
	return CoreGui
end

local function protect_gui(gui)
	if not gui then
		return
	end
	if syn and type(syn.protect_gui) == "function" then
		pcall(syn.protect_gui, gui)
	end
end

-- ====================== TOAST / AVISOS ======================
local toast_state = { gui = nil, frame = nil, token = 0 }

local function show_toast(text, color, duration)
	if text == nil or text == "" then
		return
	end
	local parent = get_ui_parent()
	if not parent then
		return
	end
	if not toast_state.gui or not toast_state.gui.Parent then
		local screen = Instance.new("ScreenGui")
		screen.Name = "FrostHubToast"
		screen.ResetOnSpawn = false
		screen.IgnoreGuiInset = true
		screen.DisplayOrder = 10003
		screen.Parent = parent
		protect_gui(screen)
		toast_state.gui = screen
	end
	toast_state.token = toast_state.token + 1
	local token = toast_state.token
	if toast_state.frame then
		toast_state.frame:Destroy()
	end
	local frame = Instance.new("Frame")
	frame.AnchorPoint = Vector2.new(0.5, 1)
	frame.Position = UDim2.new(0.5, 0, 1, -26)
	frame.Size = UDim2.new(0, 340, 0, 34)
	frame.BackgroundColor3 = Config.UI.PanelColor
	frame.BackgroundTransparency = 1
	frame.BorderSizePixel = 0
	frame.Parent = toast_state.gui
	add_corner(frame, 10)
	local stroke = add_stroke(frame, color or Config.UI.AccentColor, 1, 1)
	local label = Instance.new("TextLabel")
	label.Size = UDim2.new(1, -20, 1, 0)
	label.Position = UDim2.new(0, 10, 0, 0)
	label.BackgroundTransparency = 1
	label.Text = text
	label.TextColor3 = Config.UI.TextColor
	label.TextTransparency = 1
	label.TextTruncate = Enum.TextTruncate.AtEnd
	label.Font = Enum.Font.Gotham
	label.TextSize = 11
	label.TextXAlignment = Enum.TextXAlignment.Center
	label.Parent = frame
	toast_state.frame = frame
	TweenService:Create(frame, TweenInfo.new(0.16), { BackgroundTransparency = 0.06 }):Play()
	TweenService:Create(stroke, TweenInfo.new(0.16), { Transparency = 0.35 }):Play()
	TweenService:Create(label, TweenInfo.new(0.16), { TextTransparency = 0 }):Play()
	task.delay(duration or 2.6, function()
		if token ~= toast_state.token or not frame.Parent then
			return
		end
		TweenService:Create(frame, TweenInfo.new(0.24), { BackgroundTransparency = 1 }):Play()
		TweenService:Create(stroke, TweenInfo.new(0.24), { Transparency = 1 }):Play()
		TweenService:Create(label, TweenInfo.new(0.24), { TextTransparency = 1 }):Play()
		task.delay(0.3, function()
			if frame.Parent then
				frame:Destroy()
			end
			if toast_state.frame == frame then
				toast_state.frame = nil
			end
		end)
	end)
end

local function guard_loop(name, fn)
	local ok, err = pcall(fn)
	if not ok then
		loop_errors = loop_errors + 1
		if not loop_notified[name] then
			loop_notified[name] = true
			show_toast("⚠ erro em " .. name .. ": " .. tostring(err), Config.UI.RoseColor, 4)
		end
	end
	return ok
end

local THEME_PRESETS = {
	Ice = {
		accent = { 155, 232, 255 },
		accent2 = { 94, 234, 212 },
		blue = { 96, 165, 250 },
		violet = { 167, 139, 250 },
		rose = { 253, 164, 175 },
	},
	Violet = {
		accent = { 167, 139, 250 },
		accent2 = { 129, 140, 248 },
		blue = { 96, 165, 250 },
		violet = { 196, 181, 253 },
		rose = { 244, 114, 182 },
	},
	Rose = {
		accent = { 253, 164, 175 },
		accent2 = { 244, 114, 182 },
		blue = { 167, 139, 250 },
		violet = { 196, 181, 253 },
		rose = { 253, 164, 175 },
	},
}

local function apply_theme(name)
	local theme = THEME_PRESETS[name]
	if not theme then
		return
	end
	Config.UI.Theme = name
	Config.UI.AccentColor = Color3.fromRGB(table.unpack(theme.accent))
	Config.UI.Accent2Color = Color3.fromRGB(table.unpack(theme.accent2))
	Config.UI.BlueColor = Color3.fromRGB(table.unpack(theme.blue))
	Config.UI.VioletColor = Color3.fromRGB(table.unpack(theme.violet))
	Config.UI.RoseColor = Color3.fromRGB(table.unpack(theme.rose))
	Config.UI.BorderColor = Config.UI.AccentColor
	Config.Aimbot.FOVColor = Config.UI.AccentColor
end

-- fade suave de qualquer arvore de GUI: transparencias atuais -> 100%
local function fade_out_tree(root, duration, on_done)
	local info = TweenInfo.new(duration, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
	local function tween_props(obj, props)
		TweenService:Create(obj, info, props):Play()
	end
	local function collect(obj)
		if obj:IsA("GuiObject") then
			local props = {}
			if obj.BackgroundTransparency < 1 then
				props.BackgroundTransparency = 1
			end
			if obj:IsA("TextLabel") or obj:IsA("TextButton") or obj:IsA("TextBox") then
				if obj.TextTransparency < 1 then
					props.TextTransparency = 1
				end
				if obj.TextStrokeTransparency < 1 then
					props.TextStrokeTransparency = 1
				end
			end
			if obj:IsA("ImageLabel") or obj:IsA("ImageButton") then
				if obj.ImageTransparency < 1 then
					props.ImageTransparency = 1
				end
			end
			if next(props) then
				tween_props(obj, props)
			end
		elseif obj:IsA("UIStroke") then
			if obj.Transparency < 1 then
				tween_props(obj, { Transparency = 1 })
			end
		end
	end
	if root then
		collect(root)
		for _, obj in ipairs(root:GetDescendants()) do
			collect(obj)
		end
	end
	if on_done then
		task.delay(duration + 0.03, function()
			pcall(on_done)
		end)
	end
end

local function refresh_toggle(id)
	local fn = ui.toggle_visuals[id]
	if fn then
		pcall(fn)
	end
end

local function is_enemy(player)
	if player == LocalPlayer then
		return false
	end
	local char = player.Character
	if not char then
		return false
	end
	local hum = char:FindFirstChildOfClass("Humanoid")
	if not hum or hum.Health <= 0 then
		return false
	end
	if Config.TeamCheck and LocalPlayer.Team ~= nil and player.Team == LocalPlayer.Team then
		return false
	end
	return true
end

local function is_visible(target_part)
	if not target_part or not target_part.Parent then
		return false
	end
	local cam = workspace.CurrentCamera
	if not cam then
		return false
	end
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	local ignore = { target_part.Parent }
	if LocalPlayer.Character then
		table.insert(ignore, LocalPlayer.Character)
	end
	params.FilterDescendantsInstances = ignore
	params.IgnoreWater = true
	local start_pos = cam.CFrame.Position
	local hit = Workspace:Raycast(start_pos, target_part.Position - start_pos, params)
	return hit == nil
end

local function walk_base_speed()
	local base = default_walkspeed
	if (not base or base <= 0) and input_lock.walk and input_lock.walk > 0 then
		base = input_lock.walk
	end
	if not base or base <= 0 then
		base = WALK_FALLBACK_SPEED
	end
	-- valor capturado enquanto o hub ja estava aplicando a velocidade alta
	if base > 100 then
		base = WALK_FALLBACK_SPEED
	end
	return base
end

local function restore_walk_speed()
	if not (Config.Speed.WalkEnabled or walk_speed_dirty or default_walkspeed) then
		return
	end
	local char = LocalPlayer.Character
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	if not (hum and hum.Parent) then
		hum = input_lock.humanoid
	end
	if not (hum and hum.Parent) then
		return
	end
	local base = walk_base_speed()
	pcall(function()
		hum.WalkSpeed = base
	end)
	walk_speed_dirty = false
end

-- ====================== MOVIMENTO ======================
local function set_walk_enabled(state)
	Config.Speed.WalkEnabled = state
	local char = LocalPlayer.Character
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	local locked = input_lock.locked

	if state then
		if default_walkspeed == nil or default_walkspeed <= 0 then
			local candidate = nil
			if locked and input_lock.walk and input_lock.walk > 0 then
				candidate = input_lock.walk
			elseif hum and hum.WalkSpeed > 0 then
				candidate = hum.WalkSpeed
			end
			if candidate and candidate > 0 and candidate <= 100 then
				default_walkspeed = candidate
			else
				default_walkspeed = WALK_FALLBACK_SPEED
			end
		end
		if locked then
			-- o unlock devolve o valor salvo: com o hub ligado, devolve a velocidade do hub
			if input_lock.walk ~= nil then
				input_lock.walk = Config.Speed.WalkSpeed
			end
		elseif hum then
			hum.WalkSpeed = Config.Speed.WalkSpeed
		end
		walk_speed_dirty = true
	else
		local base = walk_base_speed()
		if hum then
			hum.WalkSpeed = base
		end
		if locked and input_lock.walk ~= nil then
			input_lock.walk = base
		end
		default_walkspeed = nil
		walk_speed_dirty = false
	end
	refresh_toggle("Walk")
end

local function set_jump_enabled(state)
	Config.Speed.JumpEnabled = state
	refresh_toggle("Jump")
end

-- ====================== HITBOX ======================
local HITBOX_GROUPS = {
	{ key = "Head", names = { "Head" } },
	{ key = "Torso", names = { "UpperTorso", "LowerTorso", "Torso" } },
	{
		key = "Arms",
		names = { "LeftUpperArm", "LeftLowerArm", "LeftHand", "RightUpperArm", "RightLowerArm", "RightHand", "Left Arm", "Right Arm" },
	},
	{
		key = "Legs",
		names = { "LeftUpperLeg", "LeftLowerLeg", "LeftFoot", "RightUpperLeg", "RightLowerLeg", "RightFoot", "Left Leg", "Right Leg" },
	},
}

local function hitbox_should_expand()
	if not Config.Hitbox.Enabled then
		return false
	end
	if Config.Hitbox.HoldOnly and not UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton1) then
		return false
	end
	return true
end

local function expand_character(char)
	if not char or not char.Parent then
		return
	end
	local cache = hitbox_cache[char]
	if not cache then
		cache = { parts = {} }
		hitbox_cache[char] = cache
	end
	local expanded_any = false
	for _, group in ipairs(HITBOX_GROUPS) do
		if Config.Hitbox.Parts[group.key] then
			for _, name in ipairs(group.names) do
				local part = char:FindFirstChild(name)
				if part and part:IsA("BasePart") then
					if not cache.parts[part] then
						cache.parts[part] = part.Size
					end
					part.Size = cache.parts[part] * Config.Hitbox.ExpandFactor
					expanded_any = true
				end
			end
		end
	end
	local head = char:FindFirstChild("Head")
	if head and expanded_any and not cache.tag then
		local billboard = Instance.new("BillboardGui")
		billboard.Name = "FrostHubHitboxTag"
		billboard.Size = UDim2.fromOffset(40, 16)
		billboard.StudsOffset = Vector3.new(0, 2.3, 0)
		billboard.AlwaysOnTop = true
		billboard.Adornee = head
		billboard.Parent = head
		local label = Instance.new("TextLabel")
		label.Size = UDim2.fromScale(1, 1)
		label.BackgroundTransparency = 1
		label.Text = "▣"
		label.TextColor3 = Config.UI.AccentColor
		label.TextStrokeTransparency = 0.35
		label.Font = Enum.Font.GothamBold
		label.TextSize = 12
		label.Parent = billboard
		cache.tag = billboard
	end
end

local function restore_character(char)
	local cache = hitbox_cache[char]
	if not cache then
		return
	end
	for part, size in pairs(cache.parts or {}) do
		if part.Parent then
			part.Size = size
		end
	end
	if cache.tag then
		cache.tag:Destroy()
	end
	hitbox_cache[char] = nil
end

local function restore_all_hitboxes()
	local chars = {}
	for char in pairs(hitbox_cache) do
		table.insert(chars, char)
	end
	for _, char in ipairs(chars) do
		restore_character(char)
	end
	hitbox_cache = {}
end
-- ====================== ESP ======================
local function cleanup_player_esp(player)
	local data = esp_data[player]
	if not data then
		return
	end
	if data.highlight then
		data.highlight:Destroy()
	end
	if data.billboard then
		data.billboard:Destroy()
	end
	if data.health_bar then
		data.health_bar:Destroy()
	end
	if data.box then
		pcall(function()
			data.box:Remove()
		end)
	end
	if data.tracer then
		pcall(function()
			data.tracer:Remove()
		end)
	end
	if data.skeleton then
		for _, entry in ipairs(data.skeleton) do
			pcall(function()
				entry.line:Remove()
			end)
		end
		data.skeleton = nil
	end
	esp_data[player] = nil
end

local function esp_color(player)
	if Config.ESP.TeamColor and LocalPlayer.Team ~= nil and player.Team == LocalPlayer.Team then
		return Config.UI.Accent2Color
	end
	return Config.ESP.HighlightColor
end

local function set_esp_enabled(state)
	Config.ESP.Enabled = state
	if not state then
		local list = {}
		for player in pairs(esp_data) do
			table.insert(list, player)
		end
		for _, player in ipairs(list) do
			cleanup_player_esp(player)
		end
		esp_data = {}
	end
	refresh_toggle("ESP")
end

local function update_esp()
	if not Config.ESP.Enabled then
		return
	end
	local local_char = LocalPlayer.Character
	local local_root = local_char and local_char:FindFirstChild("HumanoidRootPart")

	for _, player in ipairs(Players:GetPlayers()) do
		if player == LocalPlayer or not is_enemy(player) then
			if esp_data[player] then
				cleanup_player_esp(player)
			end
			continue
		end

		local char = player.Character
		local head = char and char:FindFirstChild("Head")
		local hum = char and char:FindFirstChildOfClass("Humanoid")
		local root = char and char:FindFirstChild("HumanoidRootPart")
		if not char or not head or not hum or not root then
			if esp_data[player] then
				cleanup_player_esp(player)
			end
			continue
		end

		local data = esp_data[player]
		if not data then
			data = {}
			esp_data[player] = data
		end

		if Config.ESP.HighlightEnabled then
			if not data.highlight or not data.highlight.Parent then
				local highlight = Instance.new("Highlight")
				highlight.OutlineColor = Color3.new(1, 1, 1)
				highlight.Parent = char
				data.highlight = highlight
			end
			data.highlight.FillColor = esp_color(player)
			data.highlight.FillTransparency = Config.ESP.HighlightTransparency
			data.highlight.Enabled = true
			if data.highlight.Parent ~= char then
				data.highlight.Parent = char
			end
		elseif data.highlight then
			data.highlight:Destroy()
			data.highlight = nil
		end

		if not data.billboard or not data.billboard.Parent then
			local billboard = Instance.new("BillboardGui")
			billboard.Name = "FrostHubESP"
			billboard.Size = UDim2.new(0, 180, 0, 28)
			billboard.StudsOffset = Vector3.new(0, 1.4, 0)
			billboard.AlwaysOnTop = true
			billboard.Adornee = head
			billboard.Parent = head
			local label = Instance.new("TextLabel")
			label.Size = UDim2.new(1, 0, 1, 0)
			label.BackgroundTransparency = 1
			label.TextScaled = false
			label.TextWrapped = false
			label.TextStrokeTransparency = 0
			label.Font = Config.ESP.Font
			label.Parent = billboard
			data.billboard = billboard
			data.label = label
		else
			if data.billboard.Adornee ~= head then
				data.billboard.Adornee = head
			end
			data.billboard.Parent = head
		end

		local label = data.label
		if label then
			local parts = {}
			if Config.ESP.ShowName then
				table.insert(parts, player.Name)
			end
			if Config.ESP.ShowHealth then
				local frac = math.clamp(hum.Health / math.max(hum.MaxHealth, 1), 0, 1)
				table.insert(parts, math.floor(frac * 100) .. "%")
			end
			if Config.ESP.ShowDistance and local_root then
				table.insert(parts, math.floor((root.Position - local_root.Position).Magnitude) .. "m")
			end
			local text = table.concat(parts, " | ")
			if label.Text ~= text then
				label.Text = text
			end
			label.TextSize = Config.ESP.TextSize
			label.TextColor3 = Config.ESP.TextColor
			label.Font = Config.ESP.Font
		end

		if Config.ESP.ShowHealthBar then
			if not data.health_bar or not data.health_bar.Parent then
				local billboard = Instance.new("BillboardGui")
				billboard.Name = "FrostHubHealthBar"
				billboard.Size = UDim2.fromOffset(110, 5)
				billboard.StudsOffset = Vector3.new(0, 1.02, 0)
				billboard.AlwaysOnTop = true
				billboard.Adornee = head
				billboard.Parent = head
				local bg = Instance.new("Frame")
				bg.Size = UDim2.fromScale(1, 1)
				bg.BackgroundColor3 = Color3.fromRGB(6, 12, 22)
				bg.BackgroundTransparency = 0.25
				bg.BorderSizePixel = 0
				bg.Parent = billboard
				add_corner(bg, 2)
				local fill = Instance.new("Frame")
				fill.Size = UDim2.fromScale(1, 1)
				fill.BorderSizePixel = 0
				fill.Parent = bg
				add_corner(fill, 2)
				data.health_bar = billboard
				data.health_fill = fill
			else
				if data.health_bar.Adornee ~= head then
					data.health_bar.Adornee = head
				end
				data.health_bar.Parent = head
			end
			if data.health_fill then
				local frac = math.clamp(hum.Health / math.max(hum.MaxHealth, 1), 0, 1)
				data.health_fill.Size = UDim2.fromScale(frac, 1)
				data.health_fill.BackgroundColor3 = Color3.fromRGB(
					math.floor(253 + (94 - 253) * frac),
					math.floor(164 + (234 - 164) * frac),
					math.floor(175 + (212 - 175) * frac)
				)
			end
		elseif data.health_bar then
			data.health_bar:Destroy()
			data.health_bar = nil
			data.health_fill = nil
		end

	end

	-- limpa entradas de quem saiu, morreu ou nao e mais inimigo
	local stale = nil
	for player in pairs(esp_data) do
		if player == LocalPlayer or not player.Parent or not is_enemy(player) then
			stale = stale or {}
			table.insert(stale, player)
		end
	end
	if stale then
		for _, player in ipairs(stale) do
			cleanup_player_esp(player)
		end
	end
end

-- ====================== ESP DESENHO (por frame) ======================
local SKELETON_BONES = {
	{ "Head", "UpperTorso" },
	{ "UpperTorso", "LowerTorso" },
	{ "UpperTorso", "LeftUpperArm" },
	{ "LeftUpperArm", "LeftLowerArm" },
	{ "LeftLowerArm", "LeftHand" },
	{ "UpperTorso", "RightUpperArm" },
	{ "RightUpperArm", "RightLowerArm" },
	{ "RightLowerArm", "RightHand" },
	{ "LowerTorso", "LeftUpperLeg" },
	{ "LeftUpperLeg", "LeftLowerLeg" },
	{ "LeftLowerLeg", "LeftFoot" },
	{ "LowerTorso", "RightUpperLeg" },
	{ "RightUpperLeg", "RightLowerLeg" },
	{ "RightLowerLeg", "RightFoot" },
	{ "Torso", "Head" },
	{ "Torso", "Left Arm" },
	{ "Torso", "Right Arm" },
	{ "Torso", "Left Leg" },
	{ "Torso", "Right Leg" },
}

local function build_skeleton(data, char)
	if data.skeleton then
		for _, entry in ipairs(data.skeleton) do
			pcall(function()
				entry.line:Remove()
			end)
		end
	end
	data.skeleton = {}
	data.skeleton_char = char
	for _, bone in ipairs(SKELETON_BONES) do
		local part_a = char:FindFirstChild(bone[1])
		local part_b = char:FindFirstChild(bone[2])
		if part_a and part_b and part_a:IsA("BasePart") and part_b:IsA("BasePart") then
			local line = Drawing.new("Line")
			line.Thickness = 1
			line.Transparency = 0.15
			line.Visible = false
			table.insert(data.skeleton, { line = line, a = part_a, b = part_b })
		end
	end
end

local function update_esp_drawings()
	if not (Config.ESP.Enabled and HAS_DRAWING) then
		return
	end
	local cam = workspace.CurrentCamera
	if not cam then
		return
	end
	local viewport = cam.ViewportSize
	for player, data in pairs(esp_data) do
		local char = player.Character
		local head = char and char:FindFirstChild("Head")
		local root = char and char:FindFirstChild("HumanoidRootPart")
		if not (char and head and root) then
			if data.box then
				data.box.Visible = false
			end
			if data.tracer then
				data.tracer.Visible = false
			end
			if data.skeleton then
				for _, entry in ipairs(data.skeleton) do
					entry.line.Visible = false
				end
			end
			continue
		end
		local color = esp_color(player)

		if Config.ESP.ShowBox and cam then
			local cf, size = char:GetBoundingBox()
			local top = cf.Position + Vector3.new(0, size.Y / 2, 0)
			local bottom = cf.Position - Vector3.new(0, size.Y / 2, 0)
			local top_screen, top_on = cam:WorldToViewportPoint(top)
			local bottom_screen, bottom_on = cam:WorldToViewportPoint(bottom)
			if top_on and bottom_on then
				local height = math.max(math.abs(bottom_screen.Y - top_screen.Y), 6)
				local width = math.max(height * 0.58, 4)
				if not data.box then
					local box = Drawing.new("Square")
					box.Thickness = 1
					box.Filled = false
					data.box = box
				end
				data.box.Size = Vector2.new(width, height)
				data.box.Position = Vector2.new(top_screen.X - width / 2, top_screen.Y)
				data.box.Color = color
				data.box.Visible = true
			elseif data.box then
				data.box.Visible = false
			end
		elseif data.box then
			data.box.Visible = false
		end

		if Config.ESP.ShowTracer then
			local head_screen, head_on = cam:WorldToViewportPoint(head.Position)
			if head_on then
				if not data.tracer then
					local tracer = Drawing.new("Line")
					tracer.Thickness = 1
					tracer.Transparency = 0.65
					data.tracer = tracer
				end
				data.tracer.From = Vector2.new(viewport.X / 2, viewport.Y)
				data.tracer.To = Vector2.new(head_screen.X, head_screen.Y)
				data.tracer.Color = color
				data.tracer.Visible = true
			elseif data.tracer then
				data.tracer.Visible = false
			end
		elseif data.tracer then
			data.tracer.Visible = false
		end

		if Config.ESP.ShowSkeleton then
			if data.skeleton_char ~= char or not data.skeleton then
				build_skeleton(data, char)
			end
			for _, entry in ipairs(data.skeleton) do
				local point_a, on_a = cam:WorldToViewportPoint(entry.a.Position)
				local point_b, on_b = cam:WorldToViewportPoint(entry.b.Position)
				if on_a and on_b then
					entry.line.From = Vector2.new(point_a.X, point_a.Y)
					entry.line.To = Vector2.new(point_b.X, point_b.Y)
					entry.line.Color = color
					entry.line.Visible = true
				else
					entry.line.Visible = false
				end
			end
		elseif data.skeleton then
			for _, entry in ipairs(data.skeleton) do
				entry.line.Visible = false
			end
		end
	end
end

-- ====================== FLY ======================
local fly_attach = nil

local function start_fly()
	if fly_gyro then
		return
	end
	local char = LocalPlayer.Character
	local root = char and char:FindFirstChild("HumanoidRootPart")
	if not root then
		return
	end
	local hum = char:FindFirstChildOfClass("Humanoid")
	if hum then
		hum.PlatformStand = true
	end
	local attach = Instance.new("Attachment")
	attach.Name = "FrostHubFly"
	attach.Parent = root
	local align = Instance.new("AlignOrientation")
	align.Mode = Enum.OrientationAlignmentMode.OneAttachment
	align.Attachment0 = attach
	align.RigidityEnabled = false
	align.Responsiveness = 80
	align.MaxTorque = 100000
	align.CFrame = root.CFrame
	align.Parent = root
	local linear = Instance.new("LinearVelocity")
	linear.Attachment0 = attach
	linear.MaxForce = 100000
	linear.VectorVelocity = Vector3.zero
	linear.Parent = root
	fly_attach = attach
	fly_gyro = align
	fly_vel = linear
end

local function stop_fly()
	if fly_gyro then
		fly_gyro:Destroy()
		fly_gyro = nil
	end
	if fly_vel then
		fly_vel:Destroy()
		fly_vel = nil
	end
	if fly_attach then
		fly_attach:Destroy()
		fly_attach = nil
	end
	local char = LocalPlayer.Character
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	if hum and not hum.Sit then
		hum.PlatformStand = false
	end
end

local function set_fly_enabled(state)
	Config.Fly.FlyEnabled = state
	if state then
		start_fly()
	else
		stop_fly()
	end
	refresh_toggle("Fly")
end

local function update_fly()
	if not Config.Fly.FlyEnabled then
		if fly_gyro then
			stop_fly()
		end
		return
	end
	local char = LocalPlayer.Character
	local root = char and char:FindFirstChild("HumanoidRootPart")
	if not root then
		return
	end
	if not fly_gyro or not fly_vel or not fly_attach or fly_gyro.Parent ~= root then
		stop_fly()
		start_fly()
		return
	end
	local cam = workspace.CurrentCamera
	if not cam then
		return
	end
	fly_gyro.CFrame = cam.CFrame

	local look = cam.CFrame.LookVector
	local flat_look = Vector3.new(look.X, 0, look.Z)
	if flat_look.Magnitude < 0.01 then
		flat_look = Vector3.new(0, 0, -1)
	end
	flat_look = flat_look.Unit
	local right = cam.CFrame.RightVector
	local flat_right = Vector3.new(right.X, 0, right.Z)
	if flat_right.Magnitude < 0.01 then
		flat_right = Vector3.new(1, 0, 0)
	end
	flat_right = flat_right.Unit

	local dir = Vector3.zero
	if UserInputService:IsKeyDown(Enum.KeyCode.W) then
		dir += flat_look
	end
	if UserInputService:IsKeyDown(Enum.KeyCode.S) then
		dir -= flat_look
	end
	if UserInputService:IsKeyDown(Enum.KeyCode.A) then
		dir -= flat_right
	end
	if UserInputService:IsKeyDown(Enum.KeyCode.D) then
		dir += flat_right
	end
	if dir.Magnitude > 0 then
		dir = dir.Unit * Config.Fly.FlySpeed
	end

	local vertical = 0
	if UserInputService:IsKeyDown(Enum.KeyCode.Space) then
		vertical += Config.Fly.VerticalSpeed
	end
	if UserInputService:IsKeyDown(Enum.KeyCode.LeftShift) then
		vertical -= Config.Fly.VerticalSpeed
	end
	if input_lock.locked then
		-- menu aberto: para de voar sem despencar
		dir = Vector3.zero
		vertical = 0
	end

	fly_vel.VectorVelocity = Vector3.new(dir.X, vertical, dir.Z)
end

-- ====================== NOCLIP ======================
local function stop_noclip()
	for part in pairs(noclip_saved) do
		if part.Parent then
			part.CanCollide = true
		end
	end
	noclip_saved = {}
end

local function set_noclip_enabled(state)
	Config.Fly.NoClipEnabled = state
	if not state then
		stop_noclip()
	end
	refresh_toggle("NoClip")
end

-- ====================== FULL BRIGHT ======================
local function apply_fullbright()
	if not original_lighting then
		original_lighting = {
			Brightness = Lighting.Brightness,
			FogEnd = Lighting.FogEnd,
			FogStart = Lighting.FogStart,
			ClockTime = Lighting.ClockTime,
			OutdoorAmbient = Lighting.OutdoorAmbient,
		}
	end
	Lighting.Brightness = 2
	Lighting.FogEnd = 1e7
	Lighting.FogStart = 1e7
	Lighting.ClockTime = 14
	Lighting.OutdoorAmbient = Color3.new(1, 1, 1)
	for _, child in ipairs(Lighting:GetChildren()) do
		if child:IsA("Atmosphere") then
			child:Destroy()
		end
	end
end

local function restore_lighting()
	if not original_lighting then
		return
	end
	for prop, value in pairs(original_lighting) do
		pcall(function()
			Lighting[prop] = value
		end)
	end
	original_lighting = nil
end

local function set_fullbright_enabled(state)
	Config.Visual.FullBrightEnabled = state
	if state then
		apply_fullbright()
	else
		restore_lighting()
	end
	refresh_toggle("FullBright")
end

-- ====================== FREECAM ======================
local function enable_freecam()
	if freecam_state.active then
		return
	end
	local cam = workspace.CurrentCamera
	if not cam then
		return
	end
	freecam_state.active = true
	Config.FreeCam.Enabled = true
	freecam_state.saved_type = cam.CameraType
	cam.CameraType = Enum.CameraType.Scriptable
	freecam_state.cframe = cam.CFrame
	local look = cam.CFrame.LookVector
	freecam_state.rot_y = math.deg(math.asin(math.clamp(look.Y, -1, 1)))
	freecam_state.rot_x = math.deg(math.atan2(-look.X, -look.Z))
	UserInputService.MouseBehavior = Enum.MouseBehavior.LockCenter
	local char = LocalPlayer.Character
	local root = char and char:FindFirstChild("HumanoidRootPart")
	if root then
		freecam_state.anchored_root = root
		root.Anchored = true
	end
	refresh_toggle("FreeCam")
end

local function disable_freecam()
	if not freecam_state.active then
		return
	end
	freecam_state.active = false
	Config.FreeCam.Enabled = false
	if freecam_state.anchored_root then
		if freecam_state.anchored_root.Parent then
			freecam_state.anchored_root.Anchored = false
		end
		freecam_state.anchored_root = nil
	end
	UserInputService.MouseBehavior = Enum.MouseBehavior.Default
	local cam = workspace.CurrentCamera
	if cam then
		cam.CameraType = freecam_state.saved_type or Enum.CameraType.Custom
	end
	refresh_toggle("FreeCam")
end

local function toggle_freecam()
	if freecam_state.active then
		disable_freecam()
	else
		enable_freecam()
	end
end

local function update_freecam(dt)
	if not freecam_state.active then
		return
	end
	local cam = workspace.CurrentCamera
	if not cam then
		return
	end
	if cam.CameraType ~= Enum.CameraType.Scriptable then
		cam.CameraType = Enum.CameraType.Scriptable
	end
	if UserInputService.MouseBehavior ~= Enum.MouseBehavior.LockCenter then
		UserInputService.MouseBehavior = Enum.MouseBehavior.LockCenter
	end
	local move = Vector3.zero
	local cf = freecam_state.cframe
	if UserInputService:IsKeyDown(Enum.KeyCode.W) then
		move += cf.LookVector
	end
	if UserInputService:IsKeyDown(Enum.KeyCode.S) then
		move -= cf.LookVector
	end
	if UserInputService:IsKeyDown(Enum.KeyCode.A) then
		move -= cf.RightVector
	end
	if UserInputService:IsKeyDown(Enum.KeyCode.D) then
		move += cf.RightVector
	end
	if UserInputService:IsKeyDown(Enum.KeyCode.Space) then
		move += Vector3.new(0, 1, 0)
	end
	if UserInputService:IsKeyDown(Enum.KeyCode.LeftShift) then
		move -= Vector3.new(0, 1, 0)
	end
	if move.Magnitude > 0 then
		move = move.Unit
	end
	cf = cf + move * Config.FreeCam.Speed * dt
	local rot = CFrame.fromEulerAnglesYXZ(math.rad(freecam_state.rot_y), math.rad(freecam_state.rot_x), 0)
	freecam_state.cframe = CFrame.new(cf.Position) * rot
	cam.CFrame = freecam_state.cframe
end
-- ====================== AIMBOT ======================
local AIM_BIND = "FrostHubAim"

local aim_target_player = nil
local aim_target_time = 0
local aim_target_part = nil
local aim_target_mode = nil

local AIM_RANDOM_PARTS = {
	"UpperTorso",
	"LowerTorso",
	"Torso",
	"LeftUpperArm",
	"RightUpperArm",
	"LeftUpperLeg",
	"RightUpperLeg",
	"Left Arm",
	"Right Arm",
	"Left Leg",
	"Right Leg",
}

local function first_body_part(char, names)
	if not char then
		return nil
	end
	for _, name in ipairs(names) do
		local part = char:FindFirstChild(name)
		if part and part:IsA("BasePart") then
			return part
		end
	end
	return nil
end

local function scan_aim_part(char)
	local mode = Config.Aimbot.TargetMode
	if mode == "Torso" or mode == "Random" then
		return first_body_part(char, { "UpperTorso", "Torso", "LowerTorso", "HumanoidRootPart", "Head" })
	end
	return first_body_part(char, { "Head", "HumanoidRootPart" })
end

local function lock_aim_part(char)
	local mode = Config.Aimbot.TargetMode
	if mode == "Torso" then
		return first_body_part(char, { "UpperTorso", "Torso", "LowerTorso", "HumanoidRootPart", "Head" })
	elseif mode == "Random" then
		local available = {}
		for _, name in ipairs(AIM_RANDOM_PARTS) do
			local part = char and char:FindFirstChild(name)
			if part and part:IsA("BasePart") then
				table.insert(available, part)
			end
		end
		if #available > 0 then
			return available[math.random(1, #available)]
		end
		return first_body_part(char, { "UpperTorso", "Torso", "HumanoidRootPart", "Head" })
	end
	return first_body_part(char, { "Head", "HumanoidRootPart" })
end

local function aim_fov_radius(cam)
	local height = cam and cam.ViewportSize.Y or 1080
	return math.max(Config.Aimbot.FOV * (height / 1080), 8)
end

local function pick_aim_target(cam, center)
	local now = os.clock()
	local mode = Config.Aimbot.TargetMode
	local fov = aim_fov_radius(cam)

	local cur_anchor = nil
	local cur_dist = math.huge
	if aim_target_player and (now - aim_target_time) < 0.6 and is_enemy(aim_target_player) then
		local char = aim_target_player.Character
		local anchor = char and scan_aim_part(char)
		if anchor then
			local screen, on_screen = cam:WorldToViewportPoint(anchor.Position)
			if on_screen then
				local dist = (Vector2.new(screen.X, screen.Y) - center).Magnitude
				if dist <= fov * 1.35 then
					if not Config.Aimbot.VisibleCheck or is_visible(anchor) then
						cur_anchor = anchor
						cur_dist = dist
					end
				end
			end
		end
	end
	if not cur_anchor then
		aim_target_player = nil
		aim_target_part = nil
		aim_target_mode = nil
	end

	local best_player = nil
	local best_dist = math.huge
	for _, player in ipairs(Players:GetPlayers()) do
		if is_enemy(player) then
			local char = player.Character
			local anchor = char and scan_aim_part(char)
			if anchor then
				local screen, on_screen = cam:WorldToViewportPoint(anchor.Position)
				if on_screen then
					local dist = (Vector2.new(screen.X, screen.Y) - center).Magnitude
					if dist <= fov and dist < best_dist then
						if not Config.Aimbot.VisibleCheck or is_visible(anchor) then
							best_player = player
							best_dist = dist
						end
					end
				end
			end
		end
	end

	-- histerese: segura o alvo atual a menos que outro esteja 30% mais centralizado
	if cur_anchor then
		if not best_player or best_player == aim_target_player or best_dist > cur_dist * 0.7 then
			best_player = aim_target_player
		end
	end

	if not best_player then
		return nil
	end

	local char = best_player.Character
	if not char then
		return nil
	end

	-- troca de alvo (ou de modo): sorteia/atualiza o ponto de mira
	if best_player ~= aim_target_player or aim_target_mode ~= mode then
		aim_target_player = best_player
		aim_target_mode = mode
		aim_target_part = lock_aim_part(char)
	elseif not aim_target_part or not aim_target_part:IsDescendantOf(char) then
		aim_target_part = lock_aim_part(char)
	end

	aim_target_time = now
	return aim_target_part
end

local function aim_frame(dt)
	if unload_flag then
		return
	end
	if input_lock.locked or freecam_state.active then
		return
	end
	if not Config.Aimbot.Enabled or not holding_aim then
		return
	end
	local cam = workspace.CurrentCamera
	if not cam then
		return
	end
	local center = Vector2.new(cam.ViewportSize.X / 2, cam.ViewportSize.Y / 2)
	local target = pick_aim_target(cam, center)
	if not target then
		return
	end
	local aim_point = target.Position
	if (aim_point - cam.CFrame.Position).Magnitude < 0.05 then
		return
	end
	local goal = CFrame.lookAt(cam.CFrame.Position, aim_point)
	local smooth = math.clamp(Config.Aimbot.Smoothness, 0, 0.95)
	if smooth <= 0.01 then
		cam.CFrame = goal
		return
	end
	-- suavidade por tempo: mesmo ajuste em 60, 144 ou 240 fps
	local step = dt or 0.016
	local rate = math.max(0.6, 26 * (1 - smooth) * (1 - smooth))
	local alpha = 1 - math.exp(-step * rate)
	-- teto de giro (graus/segundo) para nao dar flick de 180
	local max_step = math.rad(40 + (1 - smooth) * 720) * step
	local angle = math.acos(math.clamp(cam.CFrame.LookVector:Dot(goal.LookVector), -1, 1))
	if angle > max_step and angle > 0.0001 then
		alpha = math.clamp(math.max(alpha, max_step / angle), 0, 1)
	end
	cam.CFrame = cam.CFrame:Lerp(goal, alpha)
end

local function update_fov_ring()
	if not HAS_DRAWING then
		return
	end
	if Config.Aimbot.Enabled and Config.Aimbot.ShowFOV and not freecam_state.active then
		if not fov_circle then
			fov_circle = Drawing.new("Circle")
			fov_circle.Thickness = 2
			fov_circle.Filled = false
			fov_circle.Transparency = 1
			pcall(function()
				fov_circle.NumSides = 64
			end)
		end
		local cam = workspace.CurrentCamera
		if not cam then
			return
		end
		fov_circle.Position = Vector2.new(cam.ViewportSize.X / 2, cam.ViewportSize.Y / 2)
		fov_circle.Radius = aim_fov_radius(cam)
		fov_circle.Color = Config.Aimbot.FOVColor
		fov_circle.Visible = true
	elseif fov_circle then
		fov_circle.Visible = false
	end
end

-- ====================== RADAR ======================
local function radar_clear()
	for _, obj in pairs(radar.objects) do
		pcall(function()
			obj:Remove()
		end)
	end
	for _, dot in pairs(radar.dots) do
		pcall(function()
			dot:Remove()
		end)
	end
	for _, label in pairs(radar.labels) do
		pcall(function()
			label:Remove()
		end)
	end
	radar.objects = {}
	radar.dots = {}
	radar.labels = {}
	radar.dir_line = nil
	radar.zoom_text = nil
	radar.status_text = nil
end

local function radar_build()
	radar_clear()
	if not HAS_DRAWING then
		return
	end
	local cam = workspace.CurrentCamera
	if not cam then
		return
	end
	local vp = cam.ViewportSize
	local half = RADAR_HALF
	local cx = vp.X - 220 + half
	local cy = vp.Y / 2
	radar.center = Vector2.new(cx, cy)

	local bg = Drawing.new("Quad")
	bg.PointA = Vector2.new(cx - half, cy - half)
	bg.PointB = Vector2.new(cx + half, cy - half)
	bg.PointC = Vector2.new(cx + half, cy + half)
	bg.PointD = Vector2.new(cx - half, cy + half)
	bg.Thickness = 1
	bg.Filled = true
	bg.Color = Color3.fromRGB(5, 8, 15)
	bg.Transparency = 0.85
	bg.Visible = true
	table.insert(radar.objects, bg)

	local function border(x1, y1, x2, y2)
		local line = Drawing.new("Line")
		line.From = Vector2.new(cx + x1, cy + y1)
		line.To = Vector2.new(cx + x2, cy + y2)
		line.Thickness = 2
		line.Color = Color3.fromRGB(155, 232, 255)
		line.Transparency = 1
		line.Visible = true
		table.insert(radar.objects, line)
	end
	border(-half, -half, half, -half)
	border(half, -half, half, half)
	border(half, half, -half, half)
	border(-half, half, -half, -half)

	for i = 1, 3 do
		local off = -half + (half * 2) * (i / 4)
		local vline = Drawing.new("Line")
		vline.From = Vector2.new(cx + off, cy - half)
		vline.To = Vector2.new(cx + off, cy + half)
		vline.Thickness = 1
		vline.Color = Color3.fromRGB(24, 52, 86)
		vline.Transparency = 0.5
		vline.Visible = true
		table.insert(radar.objects, vline)
		local hline = Drawing.new("Line")
		hline.From = Vector2.new(cx - half, cy + off)
		hline.To = Vector2.new(cx + half, cy + off)
		hline.Thickness = 1
		hline.Color = Color3.fromRGB(24, 52, 86)
		hline.Transparency = 0.5
		hline.Visible = true
		table.insert(radar.objects, hline)
	end

	local function mark(text, dx, dy, color)
		local label = Drawing.new("Text")
		label.Text = text
		label.Size = 12
		label.Center = true
		label.Outline = true
		label.OutlineColor = Color3.new(0, 0, 0)
		label.Color = color
		label.Position = Vector2.new(cx + dx, cy + dy)
		label.Visible = true
		table.insert(radar.objects, label)
	end
	mark("N", 0, -half + 14, Color3.fromRGB(155, 232, 255))
	mark("S", 0, half - 14, Color3.fromRGB(253, 164, 175))
	mark("L", half - 12, 0, Color3.fromRGB(143, 163, 189))
	mark("O", -half + 12, 0, Color3.fromRGB(143, 163, 189))

	local center_dot = Drawing.new("Circle")
	center_dot.Radius = 5
	center_dot.Position = radar.center
	center_dot.Filled = true
	center_dot.Color = Color3.fromRGB(94, 234, 212)
	center_dot.Visible = true
	table.insert(radar.objects, center_dot)

	local dir_line = Drawing.new("Line")
	dir_line.From = radar.center
	dir_line.To = radar.center
	dir_line.Thickness = 2
	dir_line.Color = Color3.new(1, 1, 1)
	dir_line.Transparency = 0.6
	dir_line.Visible = true
	table.insert(radar.objects, dir_line)
	radar.dir_line = dir_line

	local status = Drawing.new("Text")
	status.Size = 12
	status.Center = false
	status.Outline = true
	status.OutlineColor = Color3.new(0, 0, 0)
	status.Position = Vector2.new(cx - half + 8, cy + half - 24)
	status.Text = "FILTRO: OFF"
	status.Color = Color3.fromRGB(143, 163, 189)
	status.Visible = true
	table.insert(radar.objects, status)
	radar.status_text = status

	local zoom = Drawing.new("Text")
	zoom.Size = 12
	zoom.Center = false
	zoom.Outline = true
	zoom.OutlineColor = Color3.new(0, 0, 0)
	zoom.Position = Vector2.new(cx - half + 8, cy - half + 8)
	zoom.Text = math.floor(Config.Radar.Range) .. "m"
	zoom.Color = Color3.fromRGB(96, 165, 250)
	zoom.Visible = true
	table.insert(radar.objects, zoom)
	radar.zoom_text = zoom
end

local function radar_update()
	if not radar.active then
		return
	end
	local cam = workspace.CurrentCamera
	local char = LocalPlayer.Character
	local root = char and char:FindFirstChild("HumanoidRootPart")
	if not cam or not root then
		return
	end

	if radar.zoom_text then
		radar.zoom_text.Text = math.floor(Config.Radar.Range) .. "m"
	end
	if radar.status_text then
		local on = Config.Radar.FrostFilter
		radar.status_text.Text = on and "FILTRO: ON" or "FILTRO: OFF"
		radar.status_text.Color = on and Color3.fromRGB(94, 234, 212) or Color3.fromRGB(143, 163, 189)
	end

	local cx = radar.center.X
	local cy = radar.center.Y
	local half = RADAR_HALF
	local range = math.max(Config.Radar.Range, 10)
	local scale = half / range
	local origin = root.Position

	local look = cam.CFrame.LookVector
	local fwd = Vector3.new(look.X, 0, look.Z)
	if fwd.Magnitude < 0.01 then
		fwd = Vector3.new(0, 0, -1)
	end
	fwd = fwd.Unit
	local right = fwd:Cross(Vector3.new(0, 1, 0))
	local rotate = Config.Radar.RotateWithCamera

	if radar.dir_line then
		radar.dir_line.From = radar.center
		if rotate then
			radar.dir_line.To = Vector2.new(cx, cy - half)
		else
			-- norte fixo: -Z do mundo aponta pra cima
			radar.dir_line.To = Vector2.new(cx + fwd.X * half, cy + fwd.Z * half)
		end
	end

	local seen = {}
	for _, player in ipairs(Players:GetPlayers()) do
		if player == LocalPlayer then
			continue
		end
		local pchar = player.Character
		local hum = pchar and pchar:FindFirstChildOfClass("Humanoid")
		local part = pchar and (pchar:FindFirstChild("Head") or pchar:FindFirstChild("HumanoidRootPart"))
		if not hum or hum.Health <= 0 or not part then
			continue
		end
		local same_team = LocalPlayer.Team ~= nil and player.Team == LocalPlayer.Team
		if Config.Radar.FrostFilter and same_team then
			continue
		end
		local rel = part.Position - origin
		local flat = Vector3.new(rel.X, 0, rel.Z)
		local dist = flat.Magnitude
		if dist > range then
			continue
		end
		local sx, sy
		if rotate then
			sx = rel.X * right.X + rel.Z * right.Z
			sy = rel.X * fwd.X + rel.Z * fwd.Z
		else
			-- norte fixo: leste a direita, norte pra cima
			sx = rel.X
			sy = -rel.Z
		end
		local px = cx + sx * scale
		local py = cy - sy * scale
		if math.abs(px - cx) > half or math.abs(py - cy) > half then
			continue
		end
		local color = same_team and Color3.fromRGB(94, 234, 212) or Color3.fromRGB(253, 164, 175)

		local dot = radar.dots[player]
		if not dot then
			dot = Drawing.new("Circle")
			dot.Radius = 4
			dot.Filled = true
			dot.Visible = true
			radar.dots[player] = dot
		end
		dot.Position = Vector2.new(px, py)
		dot.Color = color
		dot.Visible = true

		local label = radar.labels[player]
		if not label then
			label = Drawing.new("Text")
			label.Size = 10
			label.Center = true
			label.Outline = true
			label.OutlineColor = Color3.new(0, 0, 0)
			label.Visible = true
			radar.labels[player] = label
		end
		local hp = math.floor(math.clamp(hum.Health / math.max(hum.MaxHealth, 1), 0, 1) * 100)
		local height_note = ""
		if Config.Radar.ShowHeight then
			local dy = math.floor(part.Position.Y - origin.Y)
			if dy >= 6 then
				height_note = " ↑" .. math.abs(dy)
			elseif dy <= -6 then
				height_note = " ↓" .. math.abs(dy)
			end
		end
		label.Text = string.format("%s | %d%% | %dm%s", player.Name, hp, math.floor(dist), height_note)
		label.Color = color
		label.Position = Vector2.new(px, py - 15)
		label.Visible = true

		seen[player] = true
	end

	for player, dot in pairs(radar.dots) do
		if not seen[player] then
			dot.Visible = false
		end
	end
	for player, label in pairs(radar.labels) do
		if not seen[player] then
			label.Visible = false
		end
	end
end

local function radar_start()
	if radar.active then
		return
	end
	if not HAS_DRAWING then
		return
	end
	radar.active = true
	Config.Radar.Enabled = true
	radar_build()
	local cam = workspace.CurrentCamera
	if cam and not radar.viewport_conn then
		radar.viewport_conn = cam:GetPropertyChangedSignal("ViewportSize"):Connect(radar_build)
	end
	refresh_toggle("Radar")
end

local function radar_stop()
	if not radar.active then
		return
	end
	radar.active = false
	Config.Radar.Enabled = false
	if radar.viewport_conn then
		radar.viewport_conn:Disconnect()
		radar.viewport_conn = nil
	end
	radar_clear()
	refresh_toggle("Radar")
end

-- ====================== APLICAR ESTADO / PERFIL ======================
local function apply_runtime_flags()
	if Config.ESP.Enabled then
		set_esp_enabled(true)
	else
		set_esp_enabled(false)
	end
	if Config.Speed.WalkEnabled then
		set_walk_enabled(true)
	else
		restore_walk_speed()
	end
	set_jump_enabled(Config.Speed.JumpEnabled)
	if Config.Fly.FlyEnabled then
		set_fly_enabled(true)
	elseif fly_gyro then
		set_fly_enabled(false)
	end
	if Config.Fly.NoClipEnabled then
		set_noclip_enabled(true)
	else
		set_noclip_enabled(false)
	end
	set_fullbright_enabled(Config.Visual.FullBrightEnabled)
	if Config.Radar.Enabled then
		radar_start()
	else
		radar_stop()
	end
	if not Config.Hitbox.Enabled then
		restore_all_hitboxes()
	end
	refresh_toggle("Aimbot")
	refresh_toggle("AimbotFOV")
	refresh_toggle("ESP")
	refresh_toggle("Walk")
	refresh_toggle("Jump")
	refresh_toggle("Fly")
	refresh_toggle("NoClip")
	refresh_toggle("FullBright")
	refresh_toggle("Radar")
	refresh_toggle("RadarFilter")
	refresh_toggle("HUD")
	if ui.refresh_info then
		ui.refresh_info()
	end
end

local function apply_profile(mode)
	Config.Profile.Mode = mode
	local preset = PROFILE_PRESETS[mode]
	if preset then
		for section, values in pairs(preset) do
			local target = Config[section]
			if type(target) == "table" then
				for key, value in pairs(values) do
					target[key] = value
				end
			end
		end
	end
	if Config.Profile.AutoByPlace then
		save_place_profile(mode)
	end
	apply_runtime_flags()
	mark_config_dirty()
end

local function profile_for_place()
	if not Config.Profile.AutoByPlace then
		return nil
	end
	return place_profiles[tostring(game.PlaceId)]
end

local function apply_loaded_state()
	if Config.ESP.Enabled then
		set_esp_enabled(true)
	end
	if Config.Speed.WalkEnabled then
		set_walk_enabled(true)
	else
		restore_walk_speed()
	end
	if Config.Speed.JumpEnabled then
		set_jump_enabled(true)
	end
	if Config.Fly.FlyEnabled then
		set_fly_enabled(true)
	end
	if Config.Fly.NoClipEnabled then
		set_noclip_enabled(true)
	end
	if Config.Visual.FullBrightEnabled then
		set_fullbright_enabled(true)
	end
	if Config.Radar.Enabled then
		radar_start()
	end
end

local function version_number(text)
	local major, minor = string.match(text or "", "V(%d+)%.(%d+)")
	if not major then
		return nil
	end
	return tonumber(major) * 100 + tonumber(minor)
end

local function check_update()
	task.wait(2)
	local body = http_get(Config.UpdateUrl)
	if not body then
		return
	end
	local remote = string.match(body, 'Version%s*=%s*"([^"]+)"')
	if not remote then
		return
	end
	if (version_number(remote) or 0) > (version_number(Config.Version) or 0) then
		show_toast("⬆ " .. remote .. " disponível no repo", Config.UI.Accent2Color, 6)
	end
end
-- ====================== CICLO DE VIDA ======================
local function hook_player(player)
	player.CharacterRemoving:Connect(function(char)
		cleanup_player_esp(player)
		restore_character(char)
	end)
end

local function on_player_removing(player)
	if player == LocalPlayer then
		return
	end
	cleanup_player_esp(player)
	local dot = radar.dots[player]
	if dot then
		pcall(function()
			dot:Remove()
		end)
		radar.dots[player] = nil
	end
	local label = radar.labels[player]
	if label then
		pcall(function()
			label:Remove()
		end)
		radar.labels[player] = nil
	end
end

local function on_character_added(char)
	if unload_flag then
		return
	end
	task.wait(0.1)
	if unload_flag or not char or not char.Parent then
		return
	end
	if Config.Speed.WalkEnabled then
		local hum = char:FindFirstChildOfClass("Humanoid")
		if hum then
			if default_walkspeed == nil or default_walkspeed <= 0 then
				local current = hum.WalkSpeed
				if current > 0 and current <= 100 then
					default_walkspeed = current
				end
			end
			if not default_walkspeed or default_walkspeed <= 0 then
				default_walkspeed = WALK_FALLBACK_SPEED
			end
			hum.WalkSpeed = Config.Speed.WalkSpeed
			walk_speed_dirty = true
		end
	end
	if Config.Fly.FlyEnabled then
		stop_fly()
		start_fly()
	end
	if Config.Fly.NoClipEnabled then
		stop_noclip()
	end
	if freecam_state.active then
		local root = char:FindFirstChild("HumanoidRootPart")
		if root then
			freecam_state.anchored_root = root
			root.Anchored = true
		end
	end
	apply_character_lock(char)
end

local function on_camera_changed()
	Camera = workspace.CurrentCamera
	if not Camera then
		return
	end
	if radar.active then
		if radar.viewport_conn then
			radar.viewport_conn:Disconnect()
		end
		radar.viewport_conn = Camera:GetPropertyChangedSignal("ViewportSize"):Connect(radar_build)
		radar_build()
	end
end

-- ====================== UI ======================
local function ui_track(conn)
	table.insert(ui.conns, conn)
	return conn
end

local function ui_cleanup()
	for _, conn in ipairs(ui.conns) do
		pcall(function()
			conn:Disconnect()
		end)
	end
	ui.conns = {}
	if ui.menu_tweens then
		for _, tween in ipairs(ui.menu_tweens) do
			pcall(function()
				tween:Cancel()
			end)
		end
		ui.menu_tweens = nil
	end
	if ui.screen then
		ui.screen:Destroy()
		ui.screen = nil
	end
	ui.frame = nil
	ui.toggle_visuals = {}
	ui.keybind_refresh = {}
	ui.rebinding = nil
	ui.rebind_button = nil
	ui.play_intro = nil
	ui.close_menu = nil
	ui.closing = false
	ui.reopen_after_close = false
	ui.canvas = nil
	ui.canvas_scale = nil
	ui.refresh_info = nil
	ui.tooltip = nil
end

local function create_menu()
	ui_cleanup()

	local menu_tweens = {}
	ui.menu_tweens = menu_tweens

	local function deco_tween(obj, info, props)
		local tween = TweenService:Create(obj, info, props)
		table.insert(menu_tweens, tween)
		tween:Play()
		return tween
	end

	local screen = Instance.new("ScreenGui")
	screen.Name = "FrostHubMenu"
	screen.ResetOnSpawn = false
	screen.IgnoreGuiInset = true
	screen.DisplayOrder = 9999
	screen.Parent = get_ui_parent()
	protect_gui(screen)
	ui.screen = screen

	local blocker = Instance.new("TextButton")
	blocker.Name = "InputBlocker"
	blocker.Size = UDim2.fromScale(1, 1)
	blocker.BackgroundTransparency = 1
	blocker.Text = ""
	blocker.AutoButtonColor = false
	blocker.Active = true
	blocker.Parent = screen

	-- canvas agrupa tudo: fade de fechar/abrir custa 1 tween, nao um por filho
	local canvas = Instance.new("CanvasGroup")
	canvas.Name = "Canvas"
	canvas.Size = UDim2.fromScale(1, 1)
	canvas.BackgroundTransparency = 1
	canvas.BorderSizePixel = 0
	canvas.GroupTransparency = 1 - math.clamp(Config.UI.Opacity, 0, 1)
	canvas.Parent = screen
	ui.canvas = canvas

	local canvas_scale = Instance.new("UIScale")
	canvas_scale.Scale = math.clamp(Config.UI.Scale, 0.75, 1.5)
	canvas_scale.Parent = canvas
	ui.canvas_scale = canvas_scale

	local frame = Instance.new("Frame")
	frame.Name = "Main"
	frame.Size = UDim2.new(0, Config.UI.WindowWidth, 0, Config.UI.WindowHeight)
	frame.AnchorPoint = Vector2.new(0.5, 0.5)
	frame.Position = UDim2.fromScale(0.5, 0.5)
	frame.BackgroundColor3 = Config.UI.BackgroundColor
	frame.BorderSizePixel = 0
	frame.ClipsDescendants = true
	frame.Active = true
	frame.Parent = canvas
	ui.frame = frame
	add_corner(frame, 18)
	local frame_aura = add_stroke(frame, Config.UI.AccentColor, 7, 0.9)
	add_stroke(frame, Config.UI.BorderColor, 1.5, 0.6)
	local frame_runner = add_stroke(frame, Color3.new(1, 1, 1), 2, 0)
	frame_runner.LineJoinMode = Enum.LineJoinMode.Round
	local frame_runner_gradient = Instance.new("UIGradient")
	frame_runner_gradient.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Config.UI.AccentColor),
		ColorSequenceKeypoint.new(0.5, Config.UI.Accent2Color),
		ColorSequenceKeypoint.new(1, Config.UI.AccentColor),
	})
	frame_runner_gradient.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 1),
		NumberSequenceKeypoint.new(0.16, 0),
		NumberSequenceKeypoint.new(0.34, 1),
		NumberSequenceKeypoint.new(1, 1),
	})
	frame_runner_gradient.Parent = frame_runner
	deco_tween(frame_runner_gradient, TweenInfo.new(2.6, Enum.EasingStyle.Linear, Enum.EasingDirection.Out, -1), {
		Rotation = 360,
	})
	deco_tween(frame_aura, TweenInfo.new(2.8, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true), {
		Transparency = 0.78,
	})
	local rest_position = frame.Position

	local window_scale = Instance.new("UIScale")
	window_scale.Parent = frame

	ui.close_menu = function()
		if ui.closing then
			return
		end
		ui.closing = true
		Config.UI.MenuEnabled = false
		TweenService:Create(canvas, TweenInfo.new(0.22, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
			GroupTransparency = 1,
		}):Play()
		TweenService:Create(frame, TweenInfo.new(0.22, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
			Position = frame.Position + UDim2.fromOffset(0, 10),
		}):Play()
		TweenService:Create(window_scale, TweenInfo.new(0.22, Enum.EasingStyle.Quint, Enum.EasingDirection.In), {
			Scale = 0.94,
		}):Play()
		task.delay(0.25, function()
			if unload_flag then
				return
			end
			if screen and screen.Parent then
				screen.Enabled = false
				canvas.GroupTransparency = 1 - math.clamp(Config.UI.Opacity, 0, 1)
				frame.Position = rest_position
				window_scale.Scale = 1
			end
			ui.closing = false
			if ui.reopen_after_close then
				ui.reopen_after_close = false
				open_menu()
			else
				unlock_game_input()
				restore_cursor()
			end
		end)
	end

	-- backdrop: aurora, estrelas e neve (site: blobs, grain e #snow)
	local backdrop = Instance.new("Frame")
	backdrop.Name = "Backdrop"
	backdrop.Size = UDim2.fromScale(1, 1)
	backdrop.BackgroundTransparency = 1
	backdrop.BorderSizePixel = 0
	backdrop.ClipsDescendants = true
	backdrop.Parent = frame

	local function aurora(color, start_pos, size, rotation, drift, duration, delay)
		local blob = Instance.new("Frame")
		blob.Size = UDim2.fromOffset(size.X, size.Y)
		blob.Position = start_pos
		blob.Rotation = rotation
		blob.BackgroundColor3 = color
		blob.BorderSizePixel = 0
		blob.Parent = backdrop
		add_corner(blob, math.floor(size.Y / 2))
		local gradient = Instance.new("UIGradient")
		gradient.Color = ColorSequence.new(color)
		gradient.Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 1),
			NumberSequenceKeypoint.new(0.5, 0.8),
			NumberSequenceKeypoint.new(1, 1),
		})
		gradient.Rotation = 90
		gradient.Parent = blob
		deco_tween(blob, TweenInfo.new(duration, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true, delay), {
			Position = start_pos + drift,
		})
	end

	aurora(Config.UI.AccentColor, UDim2.fromOffset(-100, -60), Vector2.new(300, 150), -22, UDim2.fromOffset(55, 28), 38, 0)
	aurora(Config.UI.VioletColor, UDim2.fromOffset(200, 60), Vector2.new(260, 150), 60, UDim2.fromOffset(-45, 40), 46, 0.7)
	aurora(Config.UI.Accent2Color, UDim2.fromOffset(30, 300), Vector2.new(320, 150), 12, UDim2.fromOffset(35, -45), 34, 1.3)

	local star_rng = Random.new(1402)
	for _ = 1, 26 do
		local star = Instance.new("Frame")
		star.Size = UDim2.fromOffset(2, 2)
		star.Position = UDim2.fromOffset(
			star_rng:NextNumber(4, Config.UI.WindowWidth - 4),
			star_rng:NextNumber(4, Config.UI.WindowHeight - 4)
		)
		star.BackgroundColor3 = Config.UI.TextColor
		star.BackgroundTransparency = star_rng:NextNumber(0.7, 0.93)
		star.BorderSizePixel = 0
		star.Parent = backdrop
		add_corner(star, 1)
	end

	local snow_rng = Random.new(9081)
	for _ = 1, 16 do
		local flake = Instance.new("TextLabel")
		flake.Size = UDim2.fromOffset(16, 16)
		flake.BackgroundTransparency = 1
		flake.Text = "❄"
		flake.Font = Enum.Font.Gotham
		flake.TextSize = snow_rng:NextInteger(9, 14)
		flake.TextColor3 = Config.UI.AccentColor
		flake.TextTransparency = snow_rng:NextNumber(0.35, 0.75)
		flake.Parent = backdrop
		local start_x = snow_rng:NextNumber(-10, Config.UI.WindowWidth + 10)
		flake.Position = UDim2.fromOffset(start_x, -18)
		deco_tween(flake, TweenInfo.new(snow_rng:NextNumber(9, 17), Enum.EasingStyle.Linear, Enum.EasingDirection.Out, -1, false, snow_rng:NextNumber(0, 14)), {
			Position = UDim2.fromOffset(start_x + snow_rng:NextNumber(-36, 36), Config.UI.WindowHeight + 24),
			Rotation = snow_rng:NextNumber(-120, 120),
		})
	end

	-- barra superior: nav sticky translucida do site
	local title = Instance.new("Frame")
	title.Name = "TitleBar"
	title.Size = UDim2.new(1, 0, 0, 46)
	title.BackgroundColor3 = Config.UI.SectionColor
	title.BackgroundTransparency = 0.2
	title.BorderSizePixel = 0
	title.ClipsDescendants = true
	title.Parent = frame
	add_corner(title, 18)

	local title_line = Instance.new("Frame")
	title_line.Size = UDim2.new(1, 0, 0, 1)
	title_line.Position = UDim2.new(0, 0, 1, -1)
	title_line.BackgroundColor3 = Color3.new(1, 1, 1)
	title_line.BackgroundTransparency = 0.82
	title_line.BorderSizePixel = 0
	title_line.Parent = title
	add_gradient(title_line, {
		{ 0, Config.UI.AccentColor },
		{ 0.5, Config.UI.Accent2Color },
		{ 1, Config.UI.VioletColor },
	}, 0)

	local title_text = Instance.new("TextLabel")
	title_text.Size = UDim2.new(1, -108, 1, 0)
	title_text.Position = UDim2.new(0, 14, 0, 0)
	title_text.BackgroundTransparency = 1
	title_text.Text = "❄️ FROSTHUB ULTRA " .. Config.Version
	title_text.TextColor3 = Color3.new(1, 1, 1)
	title_text.Font = Enum.Font.GothamBold
	title_text.TextSize = 17
	title_text.TextXAlignment = Enum.TextXAlignment.Left
	title_text.TextTruncate = Enum.TextTruncate.AtEnd
	title_text.Parent = title
	add_gradient(title_text, {
		{ 0, Color3.fromRGB(242, 251, 255) },
		{ 0.28, Color3.fromRGB(191, 238, 255) },
		{ 0.5, Config.UI.AccentColor },
		{ 0.74, Config.UI.BlueColor },
		{ 1, Config.UI.VioletColor },
	}, 10)

	local function sweep_title()
		local shine = Instance.new("Frame")
		shine.Size = UDim2.fromOffset(90, 90)
		shine.Position = UDim2.new(0, -140, 0.5, -45)
		shine.Rotation = 18
		shine.BackgroundColor3 = Color3.new(1, 1, 1)
		shine.BackgroundTransparency = 0
		shine.BorderSizePixel = 0
		shine.ZIndex = 3
		shine.Parent = title
		local shine_gradient = Instance.new("UIGradient")
		shine_gradient.Color = ColorSequence.new(Color3.new(1, 1, 1))
		shine_gradient.Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 1),
			NumberSequenceKeypoint.new(0.5, 0.86),
			NumberSequenceKeypoint.new(1, 1),
		})
		shine_gradient.Parent = shine
		TweenService:Create(shine, TweenInfo.new(0.7, Enum.EasingStyle.Quint, Enum.EasingDirection.Out, 0, false, 0.08), {
			Position = UDim2.new(1, 60, 0.5, -45),
		}):Play()
		task.delay(1.0, function()
			if shine.Parent then
				shine:Destroy()
			end
		end)
	end

	-- pulse dot da nav
	local pulse_dot = Instance.new("Frame")
	pulse_dot.Size = UDim2.fromOffset(6, 6)
	pulse_dot.Position = UDim2.new(1, -112, 0.5, -3)
	pulse_dot.BackgroundColor3 = Config.UI.Accent2Color
	pulse_dot.BorderSizePixel = 0
	pulse_dot.Parent = title
	add_corner(pulse_dot, 3)

	local pulse_ring = Instance.new("Frame")
	pulse_ring.Size = UDim2.fromOffset(6, 6)
	pulse_ring.Position = UDim2.new(1, -112, 0.5, -3)
	pulse_ring.BackgroundTransparency = 1
	pulse_ring.BorderSizePixel = 0
	pulse_ring.Parent = title
	add_corner(pulse_ring, 3)
	local pulse_stroke = add_stroke(pulse_ring, Config.UI.Accent2Color, 1, 0.2)
	deco_tween(pulse_ring, TweenInfo.new(2.2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out, -1, false), {
		Size = UDim2.fromOffset(16, 16),
		Position = UDim2.new(1, -117, 0.5, -8),
	})
	deco_tween(pulse_stroke, TweenInfo.new(2.2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out, -1, false), {
		Transparency = 1,
	})

	local close = Instance.new("TextButton")
	close.Size = UDim2.new(0, 28, 0, 28)
	close.Position = UDim2.new(1, -36, 0.5, -14)
	close.BackgroundColor3 = Config.UI.ControlColor
	close.Text = "X"
	close.TextColor3 = Config.UI.SubTextColor
	close.Font = Enum.Font.GothamBold
	close.TextSize = 13
	close.AutoButtonColor = false
	close.Parent = title
	add_corner(close, 9)
	add_stroke(close, Config.UI.BorderColor, 1, 0.9)
	close.MouseButton1Click:Connect(function()
		play_click()
		if ui.close_menu then
			ui.close_menu()
		end
	end)
	close.MouseEnter:Connect(function()
		TweenService:Create(close, TweenInfo.new(0.2), {
			BackgroundColor3 = Config.UI.RoseColor,
			TextColor3 = Config.UI.AccentTextColor,
			Rotation = 90,
		}):Play()
	end)
	close.MouseLeave:Connect(function()
		TweenService:Create(close, TweenInfo.new(0.2), {
			BackgroundColor3 = Config.UI.ControlColor,
			TextColor3 = Config.UI.SubTextColor,
			Rotation = 0,
		}):Play()
	end)

	local minimize = Instance.new("TextButton")
	minimize.Size = UDim2.new(0, 28, 0, 28)
	minimize.Position = UDim2.new(1, -70, 0.5, -14)
	minimize.BackgroundColor3 = Config.UI.ControlColor
	minimize.Text = "_"
	minimize.TextColor3 = Config.UI.SubTextColor
	minimize.Font = Enum.Font.GothamBold
	minimize.TextSize = 13
	minimize.AutoButtonColor = false
	minimize.Parent = title
	add_corner(minimize, 9)
	add_stroke(minimize, Config.UI.BorderColor, 1, 0.9)
	minimize.MouseButton1Click:Connect(function()
		play_click()
		if ui.close_menu then
			ui.close_menu()
		end
	end)
	minimize.MouseEnter:Connect(function()
		TweenService:Create(minimize, TweenInfo.new(0.2), {
			BackgroundColor3 = Color3.fromRGB(22, 40, 64),
			TextColor3 = Config.UI.TextColor,
		}):Play()
	end)
	minimize.MouseLeave:Connect(function()
		TweenService:Create(minimize, TweenInfo.new(0.2), {
			BackgroundColor3 = Config.UI.ControlColor,
			TextColor3 = Config.UI.SubTextColor,
		}):Play()
	end)

	local drag_start = nil
	local drag_origin = nil
	local function clamp_frame_on_screen()
		local view = workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize or Vector2.new(1280, 720)
		local scale = math.clamp(Config.UI.Scale, 0.75, 1.5)
		local size = Vector2.new(Config.UI.WindowWidth, Config.UI.WindowHeight) * scale
		local abs = frame.AbsolutePosition
		local center = Vector2.new(abs.X + frame.AbsoluteSize.X / 2, abs.Y + frame.AbsoluteSize.Y / 2)
		local min_x = size.X / 2 + 2
		local min_y = size.Y / 2 + 2
		local target_x = math.clamp(center.X, min_x, math.max(min_x, view.X - size.X / 2 - 2))
		local target_y = math.clamp(center.Y, min_y, math.max(min_y, view.Y - size.Y / 2 - 2))
		if target_x ~= center.X or target_y ~= center.Y then
			frame.Position = frame.Position + UDim2.fromOffset((target_x - center.X) / scale, (target_y - center.Y) / scale)
		end
	end
	ui_track(title.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 then
			drag_start = input.Position
			drag_origin = frame.Position
		end
	end))
	ui_track(UserInputService.InputChanged:Connect(function(input)
		if drag_start and input.UserInputType == Enum.UserInputType.MouseMovement then
			local scale = math.clamp(Config.UI.Scale, 0.75, 1.5)
			local delta = (input.Position - drag_start) / scale
			frame.Position = UDim2.new(
				drag_origin.X.Scale,
				drag_origin.X.Offset + delta.X,
				drag_origin.Y.Scale,
				drag_origin.Y.Offset + delta.Y
			)
			clamp_frame_on_screen()
		end
	end))
	ui_track(UserInputService.InputEnded:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 then
			if drag_start then
				rest_position = frame.Position
			end
			drag_start = nil
		end
	end))

	local tab_bar = Instance.new("Frame")
	tab_bar.Name = "Sidebar"
	tab_bar.Size = UDim2.new(0, 140, 1, -64)
	tab_bar.Position = UDim2.new(0, 12, 0, 52)
	tab_bar.BackgroundColor3 = Config.UI.SectionColor
	tab_bar.BackgroundTransparency = 0.35
	tab_bar.BorderSizePixel = 0
	tab_bar.Parent = frame
	add_corner(tab_bar, 12)
	add_stroke(tab_bar, Config.UI.BorderColor, 1, 0.9)

	-- cartao de perfil: avatar em circulo com borda girando + nome + regiao/ping/fps
	local profile_card = Instance.new("Frame")
	profile_card.Name = "Profile"
	profile_card.Size = UDim2.fromOffset(128, 48)
	profile_card.Position = UDim2.new(0, 18, 0, 60)
	profile_card.BackgroundColor3 = Config.UI.PanelColor
	profile_card.BackgroundTransparency = 0.08
	profile_card.BorderSizePixel = 0
	profile_card.Parent = frame
	add_corner(profile_card, 11)
	add_stroke(profile_card, Config.UI.BorderColor, 1, 0.85)
	local profile_runner = add_stroke(profile_card, Color3.new(1, 1, 1), 1.5, 0)
	profile_runner.LineJoinMode = Enum.LineJoinMode.Round
	local profile_runner_gradient = Instance.new("UIGradient")
	profile_runner_gradient.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Config.UI.AccentColor),
		ColorSequenceKeypoint.new(0.5, Config.UI.Accent2Color),
		ColorSequenceKeypoint.new(1, Config.UI.AccentColor),
	})
	profile_runner_gradient.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 1),
		NumberSequenceKeypoint.new(0.16, 0),
		NumberSequenceKeypoint.new(0.34, 1),
		NumberSequenceKeypoint.new(1, 1),
	})
	profile_runner_gradient.Parent = profile_runner
	deco_tween(profile_runner_gradient, TweenInfo.new(3.4, Enum.EasingStyle.Linear, Enum.EasingDirection.Out, -1), {
		Rotation = 360,
	})

	local profile_avatar = Instance.new("Frame")
	profile_avatar.Size = UDim2.fromOffset(36, 36)
	profile_avatar.Position = UDim2.new(0, 6, 0.5, -18)
	profile_avatar.BackgroundColor3 = Config.UI.ControlColor
	profile_avatar.BorderSizePixel = 0
	profile_avatar.Parent = profile_card
	add_corner(profile_avatar, 18)
	add_gradient(profile_avatar, {
		{ 0, Config.UI.AccentColor },
		{ 1, Config.UI.Accent2Color },
	}, 120)

	local profile_avatar_image = Instance.new("ImageLabel")
	profile_avatar_image.Size = UDim2.fromScale(1, 1)
	profile_avatar_image.BackgroundTransparency = 1
	profile_avatar_image.Image = ""
	profile_avatar_image.ScaleType = Enum.ScaleType.Crop
	profile_avatar_image.Parent = profile_avatar
	add_corner(profile_avatar_image, 18)

	local profile_ring = add_stroke(profile_avatar, Color3.new(1, 1, 1), 1.5, 0.1)
	local profile_ring_gradient = Instance.new("UIGradient")
	profile_ring_gradient.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.new(1, 1, 1)),
		ColorSequenceKeypoint.new(0.35, Config.UI.AccentColor),
		ColorSequenceKeypoint.new(1, Color3.new(1, 1, 1)),
	})
	profile_ring_gradient.Parent = profile_ring
	deco_tween(profile_ring_gradient, TweenInfo.new(2.6, Enum.EasingStyle.Linear, Enum.EasingDirection.Out, -1), {
		Rotation = 360,
	})

	local profile_name = Instance.new("TextLabel")
	profile_name.Size = UDim2.new(1, -52, 0, 13)
	profile_name.Position = UDim2.new(0, 48, 0, 6)
	profile_name.BackgroundTransparency = 1
	profile_name.Text = LocalPlayer.Name
	profile_name.TextColor3 = Config.UI.TextColor
	profile_name.Font = Enum.Font.GothamBold
	profile_name.TextSize = 11
	profile_name.TextXAlignment = Enum.TextXAlignment.Left
	profile_name.TextTruncate = Enum.TextTruncate.AtEnd
	profile_name.Parent = profile_card

	local profile_stats = Instance.new("TextLabel")
	profile_stats.Size = UDim2.new(1, -52, 0, 11)
	profile_stats.Position = UDim2.new(0, 48, 0, 21)
	profile_stats.BackgroundTransparency = 1
	profile_stats.Text = "--"
	profile_stats.TextColor3 = Config.UI.AccentColor
	profile_stats.Font = Enum.Font.Code
	profile_stats.TextSize = 8
	profile_stats.TextXAlignment = Enum.TextXAlignment.Left
	profile_stats.TextTruncate = Enum.TextTruncate.AtEnd
	profile_stats.Parent = profile_card

	local function refresh_profile()
		if not profile_card.Parent then
			return
		end
		profile_stats.Text = string.format("%s %dms %dfps", stats.region, stats.ping, stats.fps)
	end
	refresh_profile()
	local profile_clock = 0
	ui_track(RunService.RenderStepped:Connect(function(dt)
		profile_clock = profile_clock + dt
		if profile_clock >= 0.4 then
			profile_clock = 0
			refresh_profile()
		end
	end))

	task.spawn(function()
		local ok, image = pcall(function()
			return Players:GetUserThumbnailAsync(LocalPlayer.UserId, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size150x150)
		end)
		if ok and type(image) == "string" and profile_avatar_image.Parent then
			profile_avatar_image.Image = image
		end
	end)

	local side_padding = Instance.new("UIPadding")
	side_padding.PaddingTop = UDim.new(0, 62)
	side_padding.PaddingLeft = UDim.new(0, 6)
	side_padding.PaddingRight = UDim.new(0, 6)
	side_padding.Parent = tab_bar

	local side_list = Instance.new("UIListLayout")
	side_list.Padding = UDim.new(0, 4)
	side_list.SortOrder = Enum.SortOrder.LayoutOrder
	side_list.Parent = tab_bar

	local side_status = Instance.new("TextLabel")
	side_status.Size = UDim2.new(0, 128, 0, 14)
	side_status.Position = UDim2.new(0, 18, 1, -64)
	side_status.BackgroundTransparency = 1
	side_status.RichText = true
	side_status.Text = "<font color=\"#5eead4\">●</font>  FROST ONLINE"
	side_status.TextColor3 = Config.UI.SubTextColor
	side_status.Font = Enum.Font.Code
	side_status.TextSize = 8
	side_status.TextXAlignment = Enum.TextXAlignment.Left
	side_status.TextTransparency = 0.25
	side_status.Parent = frame

	local kill = Instance.new("TextButton")
	kill.Size = UDim2.new(0, 128, 0, 34)
	kill.Position = UDim2.new(0, 18, 1, -46)
	kill.BackgroundTransparency = 1
	kill.Text = ""
	kill.AutoButtonColor = false
	kill.Parent = frame
	add_corner(kill, 10)

	local kill_bg = Instance.new("Frame")
	kill_bg.Size = UDim2.fromScale(1, 1)
	kill_bg.BackgroundColor3 = Color3.new(1, 1, 1)
	kill_bg.BorderSizePixel = 0
	kill_bg.Parent = kill
	add_corner(kill_bg, 10)
	add_gradient(kill_bg, {
		{ 0, Color3.fromRGB(96, 16, 32) },
		{ 0.45, Color3.fromRGB(168, 28, 56) },
		{ 1, Color3.fromRGB(112, 16, 38) },
	}, 90)

	local kill_sheen = Instance.new("Frame")
	kill_sheen.Size = UDim2.fromScale(1, 1)
	kill_sheen.BackgroundColor3 = Color3.new(1, 1, 1)
	kill_sheen.BackgroundTransparency = 1
	kill_sheen.BorderSizePixel = 0
	kill_sheen.Parent = kill
	add_corner(kill_sheen, 10)

	local kill_label = Instance.new("TextLabel")
	kill_label.Size = UDim2.new(1, -12, 1, 0)
	kill_label.Position = UDim2.new(0, 6, 0, 0)
	kill_label.BackgroundTransparency = 1
	kill_label.Text = "⚠️ ALTO-DESTRUIÇÃO"
	kill_label.TextColor3 = Config.UI.RoseColor
	kill_label.Font = Enum.Font.GothamBold
	kill_label.TextScaled = true
	kill_label.Parent = kill
	local kill_label_size = Instance.new("UITextSizeConstraint")
	kill_label_size.MinTextSize = 8
	kill_label_size.MaxTextSize = 11
	kill_label_size.Parent = kill_label

	local kill_stroke = add_stroke(kill, Config.UI.RoseColor, 1, 0.55)
	local kill_scale = Instance.new("UIScale")
	kill_scale.Parent = kill

	local kill_armed = false
	local kill_token = 0

	local function kill_reset()
		kill_armed = false
		kill_label.Text = "⚠️ ALTO-DESTRUIÇÃO"
		kill_label.TextColor3 = Config.UI.RoseColor
		kill_stroke.Transparency = 0.55
		TweenService:Create(kill_sheen, TweenInfo.new(0.16, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
			BackgroundTransparency = 1,
		}):Play()
		TweenService:Create(kill_scale, TweenInfo.new(0.16, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
			Scale = 1,
		}):Play()
	end

	kill.MouseButton1Click:Connect(function()
		play_click()
		if not kill_armed then
			kill_armed = true
			kill_token = kill_token + 1
			local token = kill_token
			kill_label.Text = "⚠️ CONFIRMAR"
			kill_label.TextColor3 = Color3.new(1, 1, 1)
			kill_stroke.Transparency = 0
			TweenService:Create(kill_sheen, TweenInfo.new(0.12, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
				BackgroundTransparency = 0.84,
			}):Play()
			TweenService:Create(kill_scale, TweenInfo.new(0.12, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
				Scale = 1.04,
			}):Play()
			task.delay(2.5, function()
				if token ~= kill_token or not kill.Parent then
					return
				end
				kill_reset()
			end)
		else
			kill_armed = false
			kill_token = kill_token + 1
			unload()
		end
	end)
	kill.MouseEnter:Connect(function()
		TweenService:Create(kill_label, TweenInfo.new(0.18), {
			TextColor3 = kill_armed and Color3.new(1, 1, 1) or Color3.fromRGB(255, 208, 218),
		}):Play()
		TweenService:Create(kill_stroke, TweenInfo.new(0.18), { Transparency = kill_armed and 0 or 0.22 }):Play()
		TweenService:Create(kill_scale, TweenInfo.new(0.18), {
			Scale = kill_armed and 1.04 or 1.02,
		}):Play()
	end)
	kill.MouseLeave:Connect(function()
		TweenService:Create(kill_label, TweenInfo.new(0.18), {
			TextColor3 = kill_armed and Color3.new(1, 1, 1) or Config.UI.RoseColor,
		}):Play()
		TweenService:Create(kill_stroke, TweenInfo.new(0.18), { Transparency = kill_armed and 0 or 0.55 }):Play()
		TweenService:Create(kill_scale, TweenInfo.new(0.18), {
			Scale = kill_armed and 1.04 or 1,
		}):Play()
	end)

	local content = Instance.new("ScrollingFrame")
	content.Size = UDim2.new(1, -170, 1, -70)
	content.Position = UDim2.new(0, 158, 0, 52)
	content.BackgroundTransparency = 1
	content.BorderSizePixel = 0
	content.ScrollBarThickness = 4
	content.ScrollBarImageColor3 = Config.UI.AccentColor
	content.ScrollBarImageTransparency = 0.35
	content.CanvasSize = UDim2.new(0, 0, 0, 1200)
	content.Parent = frame

	local scroll_track = Instance.new("Frame")
	scroll_track.Size = UDim2.new(1, -170, 0, 2)
	scroll_track.Position = UDim2.new(0, 158, 1, -14)
	scroll_track.BackgroundColor3 = Config.UI.ControlColor
	scroll_track.BackgroundTransparency = 0.4
	scroll_track.BorderSizePixel = 0
	scroll_track.Parent = frame
	add_corner(scroll_track, 1)

	local scroll_line = Instance.new("Frame")
	scroll_line.Size = UDim2.new(1, 0, 1, 0)
	scroll_line.BackgroundColor3 = Color3.new(1, 1, 1)
	scroll_line.BorderSizePixel = 0
	scroll_line.Parent = scroll_track
	add_corner(scroll_line, 1)
	add_gradient(scroll_line, {
		{ 0, Config.UI.AccentColor },
		{ 0.6, Config.UI.Accent2Color },
		{ 1, Config.UI.VioletColor },
	}, 0)

	local function update_scroll_progress()
		local canvas_h = content.AbsoluteCanvasSize.Y
		local window_h = content.AbsoluteWindowSize.Y
		if canvas_h <= window_h or canvas_h <= 0 then
			scroll_track.BackgroundTransparency = 1
			scroll_line.Size = UDim2.new(1, 0, 1, 0)
			scroll_line.Position = UDim2.new(0, 0, 0, 0)
			return
		end
		scroll_track.BackgroundTransparency = 0.4
		local visible = math.clamp(window_h / canvas_h, 0.08, 1)
		local ratio = math.clamp(content.CanvasPosition.Y / (canvas_h - window_h), 0, 1)
		scroll_line.Size = UDim2.new(visible, 0, 1, 0)
		scroll_line.Position = UDim2.new(ratio * (1 - visible), 0, 0, 0)
	end
	update_scroll_progress()
	ui_track(content:GetPropertyChangedSignal("CanvasPosition"):Connect(update_scroll_progress))
	ui_track(content:GetPropertyChangedSignal("AbsoluteCanvasSize"):Connect(update_scroll_progress))
	ui_track(content:GetPropertyChangedSignal("AbsoluteWindowSize"):Connect(update_scroll_progress))

	local page_rows = {}
	local intro_collect = nil

	local function collect_row(row)
		if intro_collect then
			table.insert(intro_collect, {
				row = row,
				target = row.Position,
				transparency = row.BackgroundTransparency,
			})
		end
		return row
	end

	local function animate_page(page)
		local list = page_rows[page]
		if not list then
			return
		end
		for index, entry in ipairs(list) do
			local row = entry.row
			if row.Parent then
				row.Position = entry.target + UDim2.new(0, 0, 0, 9)
				row.BackgroundTransparency = 1
				local text_objects = {}
				for _, descendant in ipairs(row:GetDescendants()) do
					if descendant:IsA("TextLabel") or descendant:IsA("TextButton") then
						descendant.TextTransparency = 1
						table.insert(text_objects, descendant)
					end
				end
				local info = TweenInfo.new(0.32, Enum.EasingStyle.Quint, Enum.EasingDirection.Out, 0, false, index * 0.03)
				TweenService:Create(row, info, {
					Position = entry.target,
					BackgroundTransparency = entry.transparency,
				}):Play()
				for _, text_object in ipairs(text_objects) do
					TweenService:Create(text_object, info, { TextTransparency = 0 }):Play()
				end
			end
		end
	end

	local function page_height(page)
		local max_bottom = 300
		local list = page_rows[page] or {}
		for _, entry in ipairs(list) do
			local bottom = entry.target.Y.Offset + entry.row.Size.Y.Offset
			if bottom > max_bottom then
				max_bottom = bottom
			end
		end
		return max_bottom + 12
	end

	local tab_names = { "Aimbot", "ESP", "Speed", "Fly", "Visual", "Radar", "Servidor", "Teclas", "Info" }
	local tab_icons = { "🎯", "👁️", "⚡", "🕊️", "☀️", "🗺️", "🌐", "⌨️", "❄️" }
	local pages = {}
	local tab_buttons = {}
	local current_tab = pages[ui.last_tab] and ui.last_tab or "Aimbot"
	for _, name in ipairs(tab_names) do
		if name == ui.last_tab then
			current_tab = name
		end
	end

	for index, name in ipairs(tab_names) do
		local holder = Instance.new("TextButton")
		holder.Size = UDim2.new(1, 0, 0, 30)
		holder.BackgroundTransparency = 1
		holder.Text = ""
		holder.AutoButtonColor = false
		holder.LayoutOrder = index
		holder.Parent = tab_bar

		local skin = Instance.new("Frame")
		skin.Size = UDim2.fromScale(1, 1)
		skin.BackgroundColor3 = Config.UI.PanelColor
		skin.BackgroundTransparency = 0.35
		skin.BorderSizePixel = 0
		skin.Parent = holder
		add_corner(skin, 10)
		local tab_stroke = add_stroke(skin, Config.UI.BorderColor, 1, 0.9)
		local tab_gradient = add_gradient(skin, {
			{ 0, Config.UI.AccentColor },
			{ 1, Config.UI.Accent2Color },
		}, 0)
		tab_gradient.Enabled = false

		local label = Instance.new("TextLabel")
		label.Size = UDim2.new(1, -16, 1, 0)
		label.Position = UDim2.new(0, 12, 0, 0)
		label.BackgroundTransparency = 1
		label.Text = tab_icons[index] .. "  " .. name
		label.TextColor3 = Config.UI.SubTextColor
		label.Font = Enum.Font.GothamSemibold
		label.TextSize = 11
		label.TextXAlignment = Enum.TextXAlignment.Left
		label.Parent = skin

		local function apply(active)
			tab_gradient.Enabled = active
			TweenService:Create(skin, TweenInfo.new(0.14, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
				BackgroundColor3 = active and Color3.new(1, 1, 1) or Config.UI.PanelColor,
				BackgroundTransparency = active and 0 or 0.35,
			}):Play()
			TweenService:Create(label, TweenInfo.new(0.14), {
				TextColor3 = active and Config.UI.AccentTextColor or Config.UI.SubTextColor,
			}):Play()
			TweenService:Create(tab_stroke, TweenInfo.new(0.14), {
				Transparency = active and 0.35 or 0.9,
			}):Play()
		end
		apply(name == current_tab)

		holder.MouseEnter:Connect(function()
			if current_tab ~= name then
				TweenService:Create(skin, TweenInfo.new(0.18), {
					BackgroundColor3 = Color3.fromRGB(14, 30, 52),
					BackgroundTransparency = 0.15,
				}):Play()
				TweenService:Create(tab_stroke, TweenInfo.new(0.18), { Transparency = 0.65 }):Play()
				TweenService:Create(label, TweenInfo.new(0.18), { TextColor3 = Config.UI.TextColor }):Play()
			end
		end)
		holder.MouseLeave:Connect(function()
			if current_tab ~= name then
				TweenService:Create(skin, TweenInfo.new(0.18), {
					BackgroundColor3 = Config.UI.PanelColor,
					BackgroundTransparency = 0.35,
				}):Play()
				TweenService:Create(tab_stroke, TweenInfo.new(0.18), { Transparency = 0.9 }):Play()
				TweenService:Create(label, TweenInfo.new(0.18), { TextColor3 = Config.UI.SubTextColor }):Play()
			end
		end)

		local page = Instance.new("Frame")
		page.Size = UDim2.new(1, 0, 0, 1100)
		page.BackgroundTransparency = 1
		page.BorderSizePixel = 0
		page.Visible = (name == current_tab)
		page.Parent = content
		pages[name] = page

		tab_buttons[name] = { label = label, skin = skin, stroke = tab_stroke, apply = apply }

		holder.MouseButton1Click:Connect(function()
			if current_tab == name then
				return
			end
			play_click()
			current_tab = name
			ui.last_tab = name
			for other, data in pairs(tab_buttons) do
				data.apply(other == name)
			end
			for other, other_page in pairs(pages) do
				other_page.Visible = (other == name)
			end
			content.CanvasSize = UDim2.new(0, 0, 0, page_height(page))
			content.CanvasPosition = Vector2.zero
			update_scroll_progress()
			animate_page(page)
		end)
	end

	for index, name in ipairs(tab_names) do
		local data = tab_buttons[name]
		if data then
			local active = (name == current_tab)
			data.label.TextTransparency = 1
			data.skin.BackgroundTransparency = 1
			data.stroke.Transparency = 1
			local info = TweenInfo.new(0.35, Enum.EasingStyle.Quad, Enum.EasingDirection.Out, 0, false, 0.12 + index * 0.025)
			TweenService:Create(data.label, info, { TextTransparency = 0 }):Play()
			TweenService:Create(data.skin, info, { BackgroundTransparency = active and 0 or 0.35 }):Play()
			TweenService:Create(data.stroke, info, { Transparency = active and 0.35 or 0.9 }):Play()
		end
	end

	local function create_chip(parent, text, y)
		local chip = Instance.new("TextLabel")
		chip.RichText = true
		chip.Text = "<font color=\"#5eead4\">•</font> " .. text
		chip.Font = Enum.Font.Code
		chip.TextSize = 10
		chip.TextColor3 = Config.UI.SubTextColor
		chip.BackgroundColor3 = Config.UI.PanelColor
		chip.BackgroundTransparency = 0.25
		chip.BorderSizePixel = 0
		chip.AutomaticSize = Enum.AutomaticSize.X
		chip.Size = UDim2.new(0, 0, 0, 22)
		chip.Position = UDim2.new(0, 4, 0, y or 4)
		chip.TextXAlignment = Enum.TextXAlignment.Left
		chip.Parent = parent
		add_corner(chip, 11)
		add_stroke(chip, Config.UI.BorderColor, 1, 0.9)
		local padding = Instance.new("UIPadding")
		padding.PaddingLeft = UDim.new(0, 9)
		padding.PaddingRight = UDim.new(0, 12)
		padding.Parent = chip
		return collect_row(chip)
	end

	local function create_toggle(parent, y, text, tbl, key, callback, id)
		local row_frame = Instance.new("Frame")
		row_frame.Size = UDim2.new(1, -8, 0, 34)
		row_frame.Position = UDim2.new(0, 4, 0, y)
		row_frame.BackgroundColor3 = Config.UI.PanelColor
		row_frame.BackgroundTransparency = 0.15
		row_frame.BorderSizePixel = 0
		row_frame.Parent = parent
		add_corner(row_frame, 10)
		local row_stroke = add_stroke(row_frame, Config.UI.BorderColor, 1, 0.9)

		local label = Instance.new("TextLabel")
		label.Size = UDim2.new(1, -80, 1, 0)
		label.Position = UDim2.new(0, 12, 0, 0)
		label.BackgroundTransparency = 1
		label.RichText = true
		label.Text = text .. ": " .. (tbl[key] and "<font color=\"#5eead4\">ON</font>" or "<font color=\"#8fa3bd\">OFF</font>")
		label.TextColor3 = Config.UI.TextColor
		label.Font = Enum.Font.Gotham
		label.TextSize = 12
		label.TextXAlignment = Enum.TextXAlignment.Left
		label.Parent = row_frame

		local switch = Instance.new("Frame")
		switch.Size = UDim2.new(0, 44, 0, 22)
		switch.Position = UDim2.new(1, -56, 0.5, -11)
		switch.BackgroundColor3 = tbl[key] and Color3.new(1, 1, 1) or Config.UI.ControlColor
		switch.BorderSizePixel = 0
		switch.Parent = row_frame
		add_corner(switch, 11)
		local switch_gradient = add_gradient(switch, {
			{ 0, Config.UI.AccentColor },
			{ 1, Config.UI.Accent2Color },
		}, 0)
		switch_gradient.Enabled = tbl[key]

		local knob = Instance.new("Frame")
		knob.Size = UDim2.new(0, 18, 0, 18)
		knob.Position = tbl[key] and UDim2.new(0, 24, 0.5, -9) or UDim2.new(0, 2, 0.5, -9)
		knob.BackgroundColor3 = Config.UI.TextColor
		knob.BorderSizePixel = 0
		knob.Parent = switch
		add_corner(knob, 9)
		add_stroke(knob, Color3.new(0, 0, 0), 1, 0.7)

		local function refresh()
			local on = tbl[key]
			label.Text = text .. ": " .. (on and "<font color=\"#5eead4\">ON</font>" or "<font color=\"#8fa3bd\">OFF</font>")
			switch.BackgroundColor3 = on and Color3.new(1, 1, 1) or Config.UI.ControlColor
			switch_gradient.Enabled = on
			TweenService:Create(knob, TweenInfo.new(0.15), {
				Position = on and UDim2.new(0, 24, 0.5, -9) or UDim2.new(0, 2, 0.5, -9),
			}):Play()
		end

		local overlay = Instance.new("TextButton")
		overlay.Size = UDim2.new(1, 0, 1, 0)
		overlay.BackgroundTransparency = 1
		overlay.Text = ""
		overlay.AutoButtonColor = false
		overlay.Parent = row_frame

		local base_position = row_frame.Position
		overlay.MouseButton1Click:Connect(function()
			play_click()
			tbl[key] = not tbl[key]
			refresh()
			row_stroke.Transparency = 0.35
			TweenService:Create(row_stroke, TweenInfo.new(0.4), { Transparency = 0.9 }):Play()
			if callback then
				callback(tbl[key])
			end
			mark_config_dirty()
		end)
		overlay.MouseEnter:Connect(function()
			TweenService:Create(row_frame, TweenInfo.new(0.18), {
				Position = base_position - UDim2.new(0, 0, 0, 1),
				BackgroundTransparency = 0.05,
			}):Play()
			TweenService:Create(row_stroke, TweenInfo.new(0.18), { Transparency = 0.7 }):Play()
		end)
		overlay.MouseLeave:Connect(function()
			TweenService:Create(row_frame, TweenInfo.new(0.18), {
				Position = base_position,
				BackgroundTransparency = 0.15,
			}):Play()
			TweenService:Create(row_stroke, TweenInfo.new(0.18), { Transparency = 0.9 }):Play()
		end)

		if id then
			ui.toggle_visuals[id] = refresh
		end
		return collect_row(row_frame)
	end

	local function create_slider(parent, y, text, tbl, key, min, max, step, callback)
		local row_frame = Instance.new("Frame")
		row_frame.Size = UDim2.new(1, -8, 0, 58)
		row_frame.Position = UDim2.new(0, 4, 0, y)
		row_frame.BackgroundColor3 = Config.UI.PanelColor
		row_frame.BackgroundTransparency = 0.15
		row_frame.BorderSizePixel = 0
		row_frame.Parent = parent
		add_corner(row_frame, 10)
		local row_stroke = add_stroke(row_frame, Config.UI.BorderColor, 1, 0.9)

		local label = Instance.new("TextLabel")
		label.Size = UDim2.new(1, -110, 0, 18)
		label.Position = UDim2.new(0, 12, 0, 6)
		label.BackgroundTransparency = 1
		label.Text = text
		label.TextColor3 = Config.UI.TextColor
		label.Font = Enum.Font.Gotham
		label.TextSize = 12
		label.TextXAlignment = Enum.TextXAlignment.Left
		label.Parent = row_frame

		local function format_value(value)
			if value ~= math.floor(value) then
				if max - min <= 2 then
					return string.format("%.2f", value)
				end
				return string.format("%.1f", value)
			end
			return tostring(math.floor(value))
		end

		local value_label = Instance.new("TextLabel")
		value_label.Size = UDim2.new(0, 86, 0, 18)
		value_label.Position = UDim2.new(1, -98, 0, 6)
		value_label.BackgroundTransparency = 1
		value_label.Text = format_value(tbl[key])
		value_label.TextColor3 = Config.UI.AccentColor
		value_label.Font = Enum.Font.Code
		value_label.TextSize = 11
		value_label.TextXAlignment = Enum.TextXAlignment.Right
		value_label.Parent = row_frame

		local bar = Instance.new("Frame")
		bar.Size = UDim2.new(1, -24, 0, 6)
		bar.Position = UDim2.new(0, 12, 0, 34)
		bar.BackgroundColor3 = Config.UI.ControlColor
		bar.BorderSizePixel = 0
		bar.Parent = row_frame
		add_corner(bar, 3)

		local fill = Instance.new("Frame")
		fill.BackgroundColor3 = Color3.new(1, 1, 1)
		fill.BorderSizePixel = 0
		fill.Parent = bar
		add_corner(fill, 3)
		add_gradient(fill, {
			{ 0, Config.UI.AccentColor },
			{ 1, Config.UI.Accent2Color },
		}, 0)

		local knob = Instance.new("Frame")
		knob.Size = UDim2.new(0, 14, 0, 14)
		knob.Position = UDim2.new(0, 0, 0.5, -7)
		knob.BackgroundColor3 = Config.UI.TextColor
		knob.BorderSizePixel = 0
		knob.ZIndex = 2
		knob.Parent = bar
		add_corner(knob, 7)
		add_stroke(knob, Config.UI.AccentColor, 2, 0.25)

		local function set_visual(value)
			local ratio = math.clamp((value - min) / (max - min), 0, 1)
			fill.Size = UDim2.new(ratio, 0, 1, 0)
			knob.Position = UDim2.new(ratio, -7, 0.5, -7)
			value_label.Text = format_value(value)
		end
		set_visual(tbl[key])

		local dragging = false
		local function apply(input_x)
			local ratio = math.clamp((input_x - bar.AbsolutePosition.X) / math.max(bar.AbsoluteSize.X, 1), 0, 1)
			local raw = min + (max - min) * ratio
			local value = math.clamp(math.floor(raw / step + 0.5) * step, min, max)
			tbl[key] = value
			set_visual(value)
			if callback then
				callback(value)
			end
			mark_config_dirty()
		end

		local hit = Instance.new("TextButton")
		hit.Size = UDim2.new(1, -24, 0, 24)
		hit.Position = UDim2.new(0, 12, 0, 24)
		hit.BackgroundTransparency = 1
		hit.Text = ""
		hit.AutoButtonColor = false
		hit.Parent = row_frame
		hit.MouseButton1Down:Connect(function(x)
			play_click()
			dragging = true
			apply(x)
		end)
		ui_track(UserInputService.InputChanged:Connect(function(input)
			if dragging and input.UserInputType == Enum.UserInputType.MouseMovement then
				apply(input.Position.X)
			end
		end))
		ui_track(UserInputService.InputEnded:Connect(function(input)
			if input.UserInputType == Enum.UserInputType.MouseButton1 then
				dragging = false
			end
		end))

		local base_position = row_frame.Position
		hit.MouseEnter:Connect(function()
			TweenService:Create(row_frame, TweenInfo.new(0.18), {
				Position = base_position - UDim2.new(0, 0, 0, 1),
				BackgroundTransparency = 0.05,
			}):Play()
			TweenService:Create(row_stroke, TweenInfo.new(0.18), { Transparency = 0.7 }):Play()
		end)
		hit.MouseLeave:Connect(function()
			TweenService:Create(row_frame, TweenInfo.new(0.18), {
				Position = base_position,
				BackgroundTransparency = 0.15,
			}):Play()
			TweenService:Create(row_stroke, TweenInfo.new(0.18), { Transparency = 0.9 }):Play()
		end)

		return collect_row(row_frame)
	end

	local function create_mode_selector(parent, y, title, tbl, key, options, callback)
		local row_frame = Instance.new("Frame")
		row_frame.Size = UDim2.new(1, -8, 0, 88)
		row_frame.Position = UDim2.new(0, 4, 0, y)
		row_frame.BackgroundColor3 = Config.UI.PanelColor
		row_frame.BackgroundTransparency = 0.15
		row_frame.BorderSizePixel = 0
		row_frame.Parent = parent
		add_corner(row_frame, 10)
		local row_stroke = add_stroke(row_frame, Config.UI.BorderColor, 1, 0.9)

		local label = Instance.new("TextLabel")
		label.Size = UDim2.new(1, -24, 0, 16)
		label.Position = UDim2.new(0, 12, 0, 6)
		label.BackgroundTransparency = 1
		label.Text = title
		label.TextColor3 = Config.UI.TextColor
		label.Font = Enum.Font.Gotham
		label.TextSize = 12
		label.TextXAlignment = Enum.TextXAlignment.Left
		label.Parent = row_frame

		local bar = Instance.new("Frame")
		bar.Size = UDim2.new(1, -24, 0, 26)
		bar.Position = UDim2.new(0, 12, 0, 28)
		bar.BackgroundTransparency = 1
		bar.Parent = row_frame

		local hint = Instance.new("TextLabel")
		hint.Size = UDim2.new(1, -24, 0, 26)
		hint.Position = UDim2.new(0, 12, 0, 58)
		hint.BackgroundTransparency = 1
		hint.RichText = true
		hint.TextWrapped = true
		hint.Text = ""
		hint.TextColor3 = Config.UI.SubTextColor
		hint.Font = Enum.Font.Code
		hint.TextSize = 9
		hint.TextXAlignment = Enum.TextXAlignment.Left
		hint.TextYAlignment = Enum.TextYAlignment.Top
		hint.Parent = row_frame

		local buttons = {}

		local function refresh()
			local current = tbl[key]
			for _, data in ipairs(buttons) do
				local active = data.value == current
				data.gradient.Enabled = active
				TweenService:Create(data.button, TweenInfo.new(0.14), {
					BackgroundColor3 = active and Color3.new(1, 1, 1) or Config.UI.ControlColor,
					BackgroundTransparency = active and 0.05 or 0.35,
				}):Play()
				TweenService:Create(data.label, TweenInfo.new(0.14), {
					TextColor3 = active and Config.UI.AccentTextColor or Config.UI.SubTextColor,
				}):Play()
				TweenService:Create(data.stroke, TweenInfo.new(0.14), {
					Transparency = active and 0.4 or 0.88,
				}):Play()
			end
			local active_option = nil
			for _, option in ipairs(options) do
				if option.value == current then
					active_option = option
					break
				end
			end
			if active_option and active_option.hint then
				hint.Text = active_option.hint
				hint.TextColor3 = active_option.hint_color or Config.UI.SubTextColor
			else
				hint.Text = ""
			end
		end

		local count = math.max(#options, 1)
		local gap = 4
		for index, option in ipairs(options) do
			local button = Instance.new("TextButton")
			button.Size = UDim2.new(1 / count, -(gap * (count - 1)) / count, 1, 0)
			button.Position = UDim2.new((index - 1) / count, (gap * (index - 1)) / count, 0, 0)
			button.BackgroundColor3 = Config.UI.ControlColor
			button.BackgroundTransparency = 0.35
			button.Text = ""
			button.AutoButtonColor = false
			button.Parent = bar
			add_corner(button, 8)
			local stroke = add_stroke(button, Config.UI.BorderColor, 1, 0.88)
			local gradient = add_gradient(button, {
				{ 0, Config.UI.AccentColor },
				{ 1, Config.UI.Accent2Color },
			}, 0)
			gradient.Enabled = false

			local text = Instance.new("TextLabel")
			text.Size = UDim2.fromScale(1, 1)
			text.BackgroundTransparency = 1
			text.Text = option.label
			text.TextColor3 = Config.UI.SubTextColor
			text.Font = Enum.Font.GothamSemibold
			text.TextSize = 9
			text.TextXAlignment = Enum.TextXAlignment.Center
			text.Parent = button

			button.MouseButton1Click:Connect(function()
				if tbl[key] == option.value then
					return
				end
				play_click()
				tbl[key] = option.value
				refresh()
				row_stroke.Transparency = 0.35
				TweenService:Create(row_stroke, TweenInfo.new(0.4), { Transparency = 0.9 }):Play()
				if callback then
					callback(option.value)
				end
				mark_config_dirty()
			end)
			button.MouseEnter:Connect(function()
				if tbl[key] ~= option.value then
					TweenService:Create(button, TweenInfo.new(0.16), {
						BackgroundColor3 = Color3.fromRGB(14, 30, 52),
						BackgroundTransparency = 0.12,
					}):Play()
					TweenService:Create(text, TweenInfo.new(0.16), { TextColor3 = Config.UI.TextColor }):Play()
				end
			end)
			button.MouseLeave:Connect(function()
				if tbl[key] ~= option.value then
					TweenService:Create(button, TweenInfo.new(0.16), {
						BackgroundColor3 = Config.UI.ControlColor,
						BackgroundTransparency = 0.35,
					}):Play()
					TweenService:Create(text, TweenInfo.new(0.16), { TextColor3 = Config.UI.SubTextColor }):Play()
				end
			end)

			table.insert(buttons, {
				value = option.value,
				button = button,
				label = text,
				stroke = stroke,
				gradient = gradient,
			})
		end

		refresh()
		return collect_row(row_frame)
	end

	local function create_keybind_row(parent, y, bind)
		local row_frame = Instance.new("Frame")
		row_frame.Size = UDim2.new(1, -8, 0, 34)
		row_frame.Position = UDim2.new(0, 4, 0, y)
		row_frame.BackgroundColor3 = Config.UI.PanelColor
		row_frame.BackgroundTransparency = 0.15
		row_frame.BorderSizePixel = 0
		row_frame.Parent = parent
		add_corner(row_frame, 10)
		local row_stroke = add_stroke(row_frame, Config.UI.BorderColor, 1, 0.9)

		local label = Instance.new("TextLabel")
		label.Size = UDim2.new(1, -116, 1, 0)
		label.Position = UDim2.new(0, 12, 0, 0)
		label.BackgroundTransparency = 1
		label.Text = bind.label
		label.TextColor3 = Config.UI.TextColor
		label.Font = Enum.Font.Gotham
		label.TextSize = 12
		label.TextXAlignment = Enum.TextXAlignment.Left
		label.Parent = row_frame

		local key_button = Instance.new("TextButton")
		key_button.Size = UDim2.new(0, 90, 0, 24)
		key_button.Position = UDim2.new(1, -102, 0.5, -12)
		key_button.BackgroundColor3 = Config.UI.ControlColor
		key_button.Text = Config.UI[bind.key].Name
		key_button.TextColor3 = Config.UI.AccentColor
		key_button.Font = Enum.Font.Code
		key_button.TextSize = 11
		key_button.AutoButtonColor = false
		key_button.Parent = row_frame
		add_corner(key_button, 7)
		add_stroke(key_button, Config.UI.BorderColor, 1, 0.85)
		ui.keybind_refresh[bind.key] = function()
			key_button.Text = Config.UI[bind.key].Name
		end
		key_button.MouseButton1Click:Connect(function()
			if ui.rebinding then
				return
			end
			play_click()
			ui.rebinding = bind.key
			ui.rebind_button = key_button
			key_button.Text = "..."
			key_button.BackgroundColor3 = Config.UI.AccentColor
			key_button.TextColor3 = Config.UI.AccentTextColor
		end)

		local base_position = row_frame.Position
		key_button.MouseEnter:Connect(function()
			TweenService:Create(row_frame, TweenInfo.new(0.18), {
				Position = base_position - UDim2.new(0, 0, 0, 1),
				BackgroundTransparency = 0.05,
			}):Play()
			TweenService:Create(row_stroke, TweenInfo.new(0.18), { Transparency = 0.7 }):Play()
		end)
		key_button.MouseLeave:Connect(function()
			TweenService:Create(row_frame, TweenInfo.new(0.18), {
				Position = base_position,
				BackgroundTransparency = 0.15,
			}):Play()
			TweenService:Create(row_stroke, TweenInfo.new(0.18), { Transparency = 0.9 }):Play()
		end)

		return collect_row(row_frame)
	end

	local tooltip = Instance.new("TextLabel")
	tooltip.Size = UDim2.new(1, -178, 0, 14)
	tooltip.Position = UDim2.new(0, 158, 1, -32)
	tooltip.BackgroundTransparency = 1
	tooltip.Text = ""
	tooltip.TextColor3 = Config.UI.SubTextColor
	tooltip.TextTransparency = 1
	tooltip.Font = Enum.Font.Code
	tooltip.TextSize = 9
	tooltip.TextXAlignment = Enum.TextXAlignment.Left
	tooltip.TextTruncate = Enum.TextTruncate.AtEnd
	tooltip.Parent = frame
	ui.tooltip = tooltip

	local tooltip_token = 0
	local function show_tip(text)
		tooltip_token = tooltip_token + 1
		tooltip.Text = text
		tooltip.TextTransparency = 0
	end
	local function hide_tip()
		tooltip_token = tooltip_token + 1
		local token = tooltip_token
		task.delay(0.15, function()
			if token == tooltip_token and tooltip.Parent then
				tooltip.TextTransparency = 0.55
			end
		end)
	end
	local function attach_tip(row, text)
		if not text or not row then
			return
		end
		row.MouseEnter:Connect(function()
			show_tip(text)
		end)
		row.MouseLeave:Connect(hide_tip)
		for _, obj in ipairs(row:GetDescendants()) do
			if obj:IsA("GuiButton") then
				obj.MouseEnter:Connect(function()
					show_tip(text)
				end)
				obj.MouseLeave:Connect(hide_tip)
			end
		end
	end

	local function create_action_row(parent, y, text, callback, opts)
		opts = opts or {}
		local row_frame = Instance.new("Frame")
		row_frame.Size = UDim2.new(1, -8, 0, 34)
		row_frame.Position = UDim2.new(0, 4, 0, y)
		row_frame.BackgroundColor3 = Config.UI.PanelColor
		row_frame.BackgroundTransparency = 0.15
		row_frame.BorderSizePixel = 0
		row_frame.Parent = parent
		add_corner(row_frame, 10)
		local row_stroke = add_stroke(row_frame, Config.UI.BorderColor, 1, 0.9)

		local label = Instance.new("TextLabel")
		label.Size = UDim2.new(1, -40, 1, 0)
		label.Position = UDim2.new(0, 12, 0, 0)
		label.BackgroundTransparency = 1
		label.Text = text
		label.TextColor3 = opts.danger and Config.UI.RoseColor or Config.UI.TextColor
		label.Font = Enum.Font.Gotham
		label.TextSize = 12
		label.TextXAlignment = Enum.TextXAlignment.Left
		label.TextTruncate = Enum.TextTruncate.AtEnd
		label.Parent = row_frame

		local arrow = Instance.new("TextLabel")
		arrow.Size = UDim2.fromOffset(20, 20)
		arrow.Position = UDim2.new(1, -28, 0.5, -10)
		arrow.BackgroundTransparency = 1
		arrow.Text = "›"
		arrow.TextColor3 = Config.UI.SubTextColor
		arrow.Font = Enum.Font.GothamBold
		arrow.TextSize = 16
		arrow.Parent = row_frame

		local hit = Instance.new("TextButton")
		hit.Size = UDim2.new(1, 0, 1, 0)
		hit.BackgroundTransparency = 1
		hit.Text = ""
		hit.AutoButtonColor = false
		hit.Parent = row_frame

		local armed = false
		local arm_token = 0
		hit.MouseButton1Click:Connect(function()
			play_click()
			if opts.confirm and not armed then
				armed = true
				arm_token = arm_token + 1
				local token = arm_token
				label.Text = "confirmar?"
				label.TextColor3 = Color3.new(1, 1, 1)
				row_stroke.Color = Config.UI.RoseColor
				row_stroke.Transparency = 0.15
				task.delay(3, function()
					if token ~= arm_token or not row_frame.Parent then
						return
					end
					armed = false
					label.Text = text
					label.TextColor3 = opts.danger and Config.UI.RoseColor or Config.UI.TextColor
					row_stroke.Color = Config.UI.BorderColor
					row_stroke.Transparency = 0.9
				end)
				return
			end
			armed = false
			if callback then
				callback()
			end
		end)
		hit.MouseEnter:Connect(function()
			TweenService:Create(row_frame, TweenInfo.new(0.18), {
				BackgroundTransparency = 0.05,
			}):Play()
			TweenService:Create(row_stroke, TweenInfo.new(0.18), { Transparency = 0.7 }):Play()
			TweenService:Create(arrow, TweenInfo.new(0.18), { TextColor3 = Config.UI.AccentColor }):Play()
		end)
		hit.MouseLeave:Connect(function()
			TweenService:Create(row_frame, TweenInfo.new(0.18), {
				BackgroundTransparency = 0.15,
			}):Play()
			TweenService:Create(row_stroke, TweenInfo.new(0.18), { Transparency = 0.9 }):Play()
			TweenService:Create(arrow, TweenInfo.new(0.18), { TextColor3 = Config.UI.SubTextColor }):Play()
		end)

		return collect_row(row_frame)
	end

	local function build_page(page, specs)
		page_rows[page] = {}
		intro_collect = page_rows[page]
		local y = 6
		for _, spec in ipairs(specs) do
			local row
			if spec.kind == "chip" then
				row = create_chip(page, spec.text, y)
				y = y + 30
			elseif spec.kind == "toggle" then
				row = create_toggle(page, y, spec.text, spec.tbl, spec.key, spec.callback, spec.id)
				y = y + 40
			elseif spec.kind == "slider" then
				row = create_slider(page, y, spec.text, spec.tbl, spec.key, spec.min, spec.max, spec.step, spec.callback)
				y = y + 64
			elseif spec.kind == "mode" then
				row = create_mode_selector(page, y, spec.title, spec.tbl, spec.key, spec.options, spec.callback)
				y = y + 94
			elseif spec.kind == "keybind" then
				row = create_keybind_row(page, y, spec.bind)
				y = y + 38
			elseif spec.kind == "action" then
				row = create_action_row(page, y, spec.text, spec.callback, spec)
				y = y + 40
			end
			if row then
				attach_tip(row, spec.tip)
			end
		end
		intro_collect = nil
	end

	-- ===== ABA AIMBOT =====
	local aim_page = pages["Aimbot"]
	build_page(aim_page, {
		{ kind = "chip", text = "AIMBOT" },
		{ kind = "toggle", text = "🎯 Aimbot", tbl = Config.Aimbot, key = "Enabled", id = "Aimbot", tip = "Trava a mira no alvo mais central do FOV enquanto segura o botão direito." },
		{ kind = "slider", text = "⭕ FOV", tbl = Config.Aimbot, key = "FOV", min = 50, max = 400, step = 5, tip = "Raio em pixels de 1080p: escala sozinho em 1440p/4K." },
		{ kind = "slider", text = "🎯 Suavidade", tbl = Config.Aimbot, key = "Smoothness", min = 0, max = 1, step = 0.05, tip = "Agora independe de FPS: mesmo ajuste em 60, 144 ou 240." },
		{ kind = "mode", title = "🎯 Ponto de mira", tbl = Config.Aimbot, key = "TargetMode", options = {
			{
				value = "Head",
				label = "CABEÇA",
				hint = "❗ Aumente a Suavidade: cabeça é o ponto mais escancarado.",
				hint_color = Config.UI.RoseColor,
			},
			{
				value = "Torso",
				label = "TORSO",
				hint = "Peito/torso: menos óbvio que a cabeça.",
				hint_color = Config.UI.SubTextColor,
			},
			{
				value = "Random",
				label = "ALEATÓRIO",
				hint = "Sorteia torso, braço ou perna a cada alvo.",
				hint_color = Config.UI.SubTextColor,
			},
		} },
		{ kind = "toggle", text = "⭕ Mostrar FOV", tbl = Config.Aimbot, key = "ShowFOV", id = "AimbotFOV", tip = "O anel é o visual mais escancarado: use só enquanto ajusta." },
		{ kind = "toggle", text = "👁️ Visível apenas", tbl = Config.Aimbot, key = "VisibleCheck", tip = "Só trava em alvo sem parede no caminho." },
		{ kind = "toggle", text = "🛡️ Team Check", tbl = Config, key = "TeamCheck" },
		{ kind = "toggle", text = "📦 Hitbox Expander", tbl = Config.Hitbox, key = "Enabled", callback = function(state)
			if not state then
				restore_all_hitboxes()
			end
		end, tip = "Só visual no cliente: em jogo validado no servidor o dano não muda." },
		{ kind = "slider", text = "Fator Hitbox", tbl = Config.Hitbox, key = "ExpandFactor", min = 1, max = 3, step = 0.1, callback = function()
			restore_all_hitboxes()
		end },
		{ kind = "toggle", text = "🖱️ Só ao atacar", tbl = Config.Hitbox, key = "HoldOnly", callback = function()
			restore_all_hitboxes()
		end, tip = "Expande só enquanto o botão esquerdo está pressionado." },
		{ kind = "toggle", text = "🎯 Cabeça", tbl = Config.Hitbox.Parts, key = "Head", callback = function()
			restore_all_hitboxes()
		end },
		{ kind = "toggle", text = "🎯 Torso", tbl = Config.Hitbox.Parts, key = "Torso", callback = function()
			restore_all_hitboxes()
		end },
		{ kind = "toggle", text = "💪 Braços", tbl = Config.Hitbox.Parts, key = "Arms", callback = function()
			restore_all_hitboxes()
		end },
		{ kind = "toggle", text = "🦵 Pernas", tbl = Config.Hitbox.Parts, key = "Legs", callback = function()
			restore_all_hitboxes()
		end },
	})

	-- ===== ABA ESP =====
	local esp_page = pages["ESP"]
	build_page(esp_page, {
		{ kind = "chip", text = "ESP" },
		{ kind = "toggle", text = "👁️ ESP", tbl = Config.ESP, key = "Enabled", callback = function(state)
			set_esp_enabled(state)
		end, id = "ESP", tip = "Atualiza a 10 Hz e limpa sozinho quem morreu ou saiu." },
		{ kind = "toggle", text = "✨ Highlight", tbl = Config.ESP, key = "HighlightEnabled" },
		{ kind = "toggle", text = "📛 Nome", tbl = Config.ESP, key = "ShowName" },
		{ kind = "toggle", text = "📏 Distância", tbl = Config.ESP, key = "ShowDistance" },
		{ kind = "toggle", text = "❤️ Vida em %", tbl = Config.ESP, key = "ShowHealth" },
		{ kind = "toggle", text = "▢ Caixa (box)", tbl = Config.ESP, key = "ShowBox" },
		{ kind = "toggle", text = "〰️ Linha (tracer)", tbl = Config.ESP, key = "ShowTracer" },
		{ kind = "toggle", text = "🦴 Esqueleto", tbl = Config.ESP, key = "ShowSkeleton", tip = "Linhas nos ossos. Atualiza por frame, custa um pouco mais." },
		{ kind = "toggle", text = "📊 Barra de vida", tbl = Config.ESP, key = "ShowHealthBar" },
		{ kind = "toggle", text = "🎨 Cor por time", tbl = Config.ESP, key = "TeamColor", tip = "Aliado em turquesa, inimigo na cor do highlight." },
	})

	-- ===== ABA SPEED =====
	local speed_page = pages["Speed"]
	build_page(speed_page, {
		{ kind = "chip", text = "MOVIMENTO" },
		{ kind = "toggle", text = "⚡ WalkSpeed", tbl = Config.Speed, key = "WalkEnabled", callback = function(state)
			set_walk_enabled(state)
		end, id = "Walk", tip = "Desligar devolve a velocidade original, com o menu aberto ou não." },
		{ kind = "slider", text = "Velocidade", tbl = Config.Speed, key = "WalkSpeed", min = 1, max = 1000, step = 1 },
		{ kind = "toggle", text = "🦘 Pulo Explosivo", tbl = Config.Speed, key = "JumpEnabled", callback = function(state)
			set_jump_enabled(state)
		end, id = "Jump" },
		{ kind = "slider", text = "Força do Pulo", tbl = Config.Speed, key = "JumpForce", min = 10, max = 1000, step = 10 },
		{ kind = "toggle", text = "🧍 Anti-Ragdoll", tbl = Config.Movement, key = "AntiRagdoll", tip = "Tenta levantar de quedas/knockdown. O servidor pode reaplicar." },
		{ kind = "toggle", text = "🪂 Anti-Fall", tbl = Config.Movement, key = "AntiFall", tip = "Limita a queda a -220 studs/s. Não é voo." },
	})

	-- ===== ABA FLY =====
	local fly_page = pages["Fly"]
	build_page(fly_page, {
		{ kind = "chip", text = "FLY & NOCLIP" },
		{ kind = "toggle", text = "🕊️ Fly", tbl = Config.Fly, key = "FlyEnabled", callback = function(state)
			set_fly_enabled(state)
		end, id = "Fly", tip = "AlignOrientation + LinearVelocity: W/A/S/D no plano, Space sobe, Shift desce." },
		{ kind = "slider", text = "Velocidade Fly", tbl = Config.Fly, key = "FlySpeed", min = 10, max = 300, step = 5 },
		{ kind = "slider", text = "Velocidade vertical", tbl = Config.Fly, key = "VerticalSpeed", min = 10, max = 300, step = 5 },
		{ kind = "toggle", text = "🚪 NoClip", tbl = Config.Fly, key = "NoClipEnabled", callback = function(state)
			set_noclip_enabled(state)
		end, id = "NoClip" },
	})

	-- ===== ABA VISUAL =====
	local visual_page = pages["Visual"]
	build_page(visual_page, {
		{ kind = "chip", text = "VISUAL" },
		{ kind = "toggle", text = "☀️ Full Bright", tbl = Config.Visual, key = "FullBrightEnabled", callback = function(state)
			set_fullbright_enabled(state)
		end, id = "FullBright" },
		{ kind = "toggle", text = "📊 HUD Região/Ping/FPS", tbl = Config.HUD, key = "Enabled", callback = function(state)
			set_hud_enabled(state)
		end, id = "HUD" },
		{ kind = "chip", text = "PERFIL" },
		{ kind = "mode", title = "🎚️ Perfil de config", tbl = Config.Profile, key = "Mode", options = {
			{ value = "Off", label = "OFF", hint = "Usa exatamente o que você configurou.", hint_color = Config.UI.SubTextColor },
			{ value = "Legit", label = "LEGIT", hint = "Mira suave, FOV baixo, sem ESP, speed 24.", hint_color = Config.UI.SubTextColor },
			{ value = "Rage", label = "RAGE", hint = "Lock total, ESP box/tracer, hitbox 1.4x, speed 80.", hint_color = Config.UI.SubTextColor },
		}, callback = function(mode)
			apply_profile(mode)
			if ui.screen then
				task.defer(function()
					if unload_flag or not ui.screen then
						return
					end
					create_menu()
				end)
			end
		end },
		{ kind = "toggle", text = "📌 Auto por jogo", tbl = Config.Profile, key = "AutoByPlace", tip = "Salva o perfil escolhido por PlaceId em FrostHubProfiles.cfg." },
		{ kind = "chip", text = "INTERFACE" },
		{ kind = "slider", text = "Escala da UI", tbl = Config.UI, key = "Scale", min = 0.75, max = 1.5, step = 0.05, callback = function(value)
			if ui.canvas_scale then
				ui.canvas_scale.Scale = value
			end
		end },
		{ kind = "slider", text = "Opacidade", tbl = Config.UI, key = "Opacity", min = 0.6, max = 1, step = 0.05, callback = function(value)
			if ui.canvas then
				ui.canvas.GroupTransparency = 1 - value
			end
		end },
		{ kind = "mode", title = "❄️ Tema", tbl = Config.UI, key = "Theme", options = {
			{ value = "Ice", label = "ICE", hint = "Azul gelo + turquesa (padrão froztgames).", hint_color = Config.UI.SubTextColor },
			{ value = "Violet", label = "VIOLET", hint = "Lavanda + índigo.", hint_color = Config.UI.SubTextColor },
			{ value = "Rose", label = "ROSE", hint = "Rosa + violeta.", hint_color = Config.UI.SubTextColor },
		}, callback = function(name)
			apply_theme(name)
			mark_config_dirty()
			if ui.screen then
				task.defer(function()
					if unload_flag or not ui.screen then
						return
					end
					create_menu()
					create_indicator()
					create_hud()
				end)
			end
		end },
		{ kind = "slider", text = "Volume do clique", tbl = Config.UI, key = "ClickVolume", min = 0, max = 1, step = 0.05 },
		{ kind = "toggle", text = "🔇 Mudo", tbl = Config.UI, key = "ClickMuted" },
		{ kind = "action", text = "🔊 Testar som", callback = function()
			play_click(Config.UI.ClickVolume)
		end },
	})

	-- ===== ABA RADAR =====
	local radar_page = pages["Radar"]
	build_page(radar_page, {
		{ kind = "chip", text = "RADAR" },
		{ kind = "toggle", text = "🗺️ Radar Tático", tbl = Config.Radar, key = "Enabled", callback = function(state)
			if state then
				radar_start()
			else
				radar_stop()
			end
		end, id = "Radar" },
		{ kind = "slider", text = "Alcance", tbl = Config.Radar, key = "Range", min = 80, max = 600, step = 10 },
		{ kind = "action", text = "🔍 Zoom perto · 120m", callback = function()
			Config.Radar.Range = 120
			mark_config_dirty()
			show_toast("radar: 120m")
		end },
		{ kind = "action", text = "🔍 Zoom médio · 250m", callback = function()
			Config.Radar.Range = 250
			mark_config_dirty()
			show_toast("radar: 250m")
		end },
		{ kind = "action", text = "🔍 Zoom longe · 450m", callback = function()
			Config.Radar.Range = 450
			mark_config_dirty()
			show_toast("radar: 450m")
		end },
		{ kind = "toggle", text = "❄️ Filtro Gelado", tbl = Config.Radar, key = "FrostFilter", id = "RadarFilter" },
		{ kind = "toggle", text = "🔄 Girar com a câmera", tbl = Config.Radar, key = "RotateWithCamera", tip = "Desligado = norte fixo. Ligado = topo do radar é onde você olha." },
		{ kind = "toggle", text = "↕️ Diferença de altura", tbl = Config.Radar, key = "ShowHeight", tip = "Mostra ↑/↓ e os studs de diferença no nome." },
	})

	-- ===== ABA SERVIDOR =====
	local function copy_text(text, label)
		local setter = env().setclipboard or setclipboard or toclipboard
		local ok = false
		if type(setter) == "function" then
			ok = pcall(setter, text)
		end
		if ok then
			show_toast("📋 copiado: " .. (label or "ok"), Config.UI.Accent2Color)
		else
			show_toast("executor sem clipboard", Config.UI.RoseColor)
		end
	end

	local function join_server(job_id)
		local ok = pcall(function()
			TeleportService:TeleportToPlaceInstance(game.PlaceId, job_id, LocalPlayer)
		end)
		if ok then
			show_toast("teleportando...", Config.UI.Accent2Color)
		else
			show_toast("falha ao teleportar", Config.UI.RoseColor)
		end
	end

	local function rejoin()
		if game.JobId == nil or game.JobId == "" then
			show_toast("sem JobId neste servidor", Config.UI.RoseColor)
			return
		end
		join_server(game.JobId)
	end

	local function server_hop()
		local body = http_get("https://games.roblox.com/v1/games/" .. tostring(game.PlaceId) .. "/servers/Public?sortOrder=Asc&limit=100")
		if not body then
			show_toast("HttpGet indisponível", Config.UI.RoseColor)
			return
		end
		local ok, data = pcall(function()
			return HttpService:JSONDecode(body)
		end)
		if not ok or type(data) ~= "table" or type(data.data) ~= "table" then
			show_toast("API de servidores falhou", Config.UI.RoseColor)
			return
		end
		local candidates = {}
		for _, server in ipairs(data.data) do
			if type(server) == "table" and server.id and server.id ~= game.JobId then
				if (server.playing or 0) < (server.maxPlayers or 0) then
					table.insert(candidates, server.id)
				end
			end
		end
		if #candidates == 0 then
			show_toast("nenhum servidor com vaga", Config.UI.RoseColor)
			return
		end
		join_server(candidates[math.random(1, #candidates)])
	end

	local server_page = pages["Servidor"]
	local server_specs = {
		{ kind = "chip", text = "SERVIDOR" },
		{ kind = "action", text = "📋 Copiar JobId", callback = function()
			copy_text(game.JobId, "JobId")
		end },
		{ kind = "action", text = "📋 Copiar PlaceId", callback = function()
			copy_text(tostring(game.PlaceId), "PlaceId")
		end },
		{ kind = "action", text = "👥 Copiar lista de jogadores", callback = function()
			local names = {}
			for _, player in ipairs(Players:GetPlayers()) do
				table.insert(names, player.Name)
			end
			copy_text(table.concat(names, "\n"), #names .. " jogadores")
		end },
		{ kind = "action", text = "🔁 Rejoin", callback = rejoin, confirm = true, danger = true, tip = "Teleporta para o mesmo servidor. 2 cliques." },
		{ kind = "action", text = "🌐 Server hop", callback = server_hop, confirm = true, danger = true, tip = "Escolhe um servidor público com vaga. 2 cliques." },
		{ kind = "chip", text = "JOGADORES" },
	}
	local listed = 0
	for _, player in ipairs(Players:GetPlayers()) do
		if listed >= 14 then
			break
		end
		listed = listed + 1
		table.insert(server_specs, {
			kind = "action",
			text = "📋 " .. player.Name .. (player == LocalPlayer and " (você)" or ""),
			callback = function()
				copy_text(player.Name, player.Name)
			end,
		})
	end
	build_page(server_page, server_specs)

	-- ===== ABA TECLAS =====
	local keys_page = pages["Teclas"]
	local key_specs = { { kind = "chip", text = "TECLAS" } }
	for _, bind in ipairs(KeyBinds) do
		table.insert(key_specs, { kind = "keybind", bind = bind })
	end
	table.insert(key_specs, { kind = "action", text = "↺ Resetar teclas", callback = function()
		for _, bind in ipairs(KeyBinds) do
			Config.UI[bind.key] = DEFAULT_KEYS[bind.key]
			local refresh = ui.keybind_refresh[bind.key]
			if refresh then
				refresh()
			end
		end
		if ui.pill_hint then
			ui.pill_hint.Text = Config.UI.MenuKey.Name .. " abre/fecha"
		end
		if ui.refresh_info then
			ui.refresh_info()
		end
		mark_config_dirty()
		show_toast("teclas restauradas", Config.UI.Accent2Color)
	end, tip = "Volta F1–F10 e salva." })
	build_page(keys_page, key_specs)

	-- ===== ABA INFO =====
	local info_page = pages["Info"]
	page_rows[info_page] = {}
	intro_collect = page_rows[info_page]
	local info_title = Instance.new("TextLabel")
	info_title.Size = UDim2.new(1, -16, 0, 30)
	info_title.Position = UDim2.new(0, 8, 0, 6)
	info_title.BackgroundTransparency = 1
	info_title.Text = "❄️ FROSTHUB ULTRA " .. Config.Version
	info_title.TextColor3 = Color3.new(1, 1, 1)
	info_title.Font = Enum.Font.GothamBold
	info_title.TextSize = 16
	info_title.TextXAlignment = Enum.TextXAlignment.Left
	info_title.TextTruncate = Enum.TextTruncate.AtEnd
	info_title.Parent = info_page
	add_gradient(info_title, {
		{ 0, Color3.fromRGB(242, 251, 255) },
		{ 0.28, Color3.fromRGB(191, 238, 255) },
		{ 0.5, Config.UI.AccentColor },
		{ 0.74, Config.UI.BlueColor },
		{ 1, Config.UI.VioletColor },
	}, 10)
	collect_row(info_title)

	local info = Instance.new("TextLabel")
	info.Size = UDim2.new(1, -16, 0, 420)
	info.Position = UDim2.new(0, 8, 0, 42)
	info.BackgroundTransparency = 1
	info.Font = Enum.Font.Code
	info.TextSize = 11
	info.TextColor3 = Config.UI.SubTextColor
	info.TextXAlignment = Enum.TextXAlignment.Left
	info.TextYAlignment = Enum.TextYAlignment.Top
	info.TextWrapped = true
	info.Parent = info_page

	local function onoff(value)
		return value and "ON" or "OFF"
	end

	local function build_info_text()
		if not info.Parent then
			return
		end
		local mode_label = Config.Aimbot.TargetMode == "Head" and "CABEÇA"
			or (Config.Aimbot.TargetMode == "Torso" and "TORSO" or "ALEATÓRIO")
		local lines = {
			"❄️ FROSTHUB ULTRA " .. Config.Version,
			"froztgames.web.app",
			"",
			"ATALHOS (reconfiguráveis em Teclas)",
		}
		for _, bind in ipairs(KeyBinds) do
			table.insert(lines, string.format("[%s] %s", Config.UI[bind.key].Name, bind.label))
		end
		table.insert(lines, "[Botão direito] Aimbot (hold)")
		table.insert(lines, "")
		table.insert(lines, "AIMBOT")
		table.insert(lines, string.format(
			"Ponto: %s · FOV %d · suavidade %.2f · wall %s",
			mode_label,
			Config.Aimbot.FOV,
			Config.Aimbot.Smoothness,
			onoff(Config.Aimbot.VisibleCheck)
		))
		table.insert(lines, "Suavidade por tempo: igual em 60, 144 e 240 fps.")
		table.insert(lines, "")
		table.insert(lines, "MOVIMENTO")
		table.insert(lines, string.format(
			"WalkSpeed %s (%d) · Pulo %s (%d)",
			onoff(Config.Speed.WalkEnabled),
			Config.Speed.WalkSpeed,
			onoff(Config.Speed.JumpEnabled),
			Config.Speed.JumpForce
		))
		table.insert(lines, string.format(
			"Fly %s (%d/%d) · NoClip %s",
			onoff(Config.Fly.FlyEnabled),
			Config.Fly.FlySpeed,
			Config.Fly.VerticalSpeed,
			onoff(Config.Fly.NoClipEnabled)
		))
		table.insert(lines, string.format(
			"Anti-Ragdoll %s · Anti-Fall %s",
			onoff(Config.Movement.AntiRagdoll),
			onoff(Config.Movement.AntiFall)
		))
		table.insert(lines, "")
		table.insert(lines, "ESP · RADAR")
		table.insert(lines, string.format(
			"ESP %s · box %s · tracer %s · barra %s",
			onoff(Config.ESP.Enabled),
			onoff(Config.ESP.ShowBox),
			onoff(Config.ESP.ShowTracer),
			onoff(Config.ESP.ShowHealthBar)
		))
		table.insert(lines, string.format(
			"Radar %s · %dm · altura %s · gira com a câmera %s",
			onoff(Config.Radar.Enabled),
			math.floor(Config.Radar.Range),
			onoff(Config.Radar.ShowHeight),
			onoff(Config.Radar.RotateWithCamera)
		))
		table.insert(lines, "")
		table.insert(lines, "PERFIL · CONFIG")
		table.insert(lines, string.format(
			"Perfil: %s · auto por jogo %s",
			Config.Profile.Mode,
			onoff(Config.Profile.AutoByPlace)
		))
		table.insert(lines, string.format(
			"Tema %s · escala %d%% · opacidade %d%%",
			Config.UI.Theme,
			math.floor(Config.UI.Scale * 100 + 0.5),
			math.floor(Config.UI.Opacity * 100 + 0.5)
		))
		table.insert(lines, "Config salva em FrostHubConfig.cfg.")
		table.insert(lines, "Teclas, cores, tamanhos e módulos persistem.")
		table.insert(lines, "")
		table.insert(lines, "HITBOX")
		table.insert(lines, "Expansão é só no cliente. Em jogo com validação")
		table.insert(lines, "no servidor o dano não muda.")
		table.insert(lines, "")
		table.insert(lines, "config ao vivo: getgenv().FrostHub")
		table.insert(lines, "kill: ALTO-DESTRUIÇÃO na sidebar (2 cliques)")
		table.insert(lines, "unload: getgenv().FrostHub_Unload()")
		info.Text = table.concat(lines, "\n")
		info.Size = UDim2.new(1, -16, 0, math.max(340, #lines * 15 + 20))
	end
	build_info_text()
	ui.refresh_info = build_info_text
	collect_row(info)
	intro_collect = nil

	for index = 1, 3 do
		local dot = Instance.new("Frame")
		dot.Size = UDim2.fromOffset(2, 2)
		dot.Position = UDim2.new(1, -8 - index * 4, 1, -8 - index * 4)
		dot.BackgroundColor3 = Config.UI.BorderColor
		dot.BackgroundTransparency = 0.5
		dot.BorderSizePixel = 0
		dot.Parent = frame
		add_corner(dot, 1)
	end

	local resize = Instance.new("TextButton")
	resize.Size = UDim2.new(0, 22, 0, 22)
	resize.Position = UDim2.new(1, 0, 1, 0)
	resize.AnchorPoint = Vector2.new(1, 1)
	resize.BackgroundTransparency = 1
	resize.Text = ""
	resize.AutoButtonColor = false
	resize.Parent = frame

	local resize_start = nil
	local resize_origin = nil
	local resized = false
	resize.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 then
			local scale = math.clamp(Config.UI.Scale, 0.75, 1.5)
			resize_start = input.Position
			resize_origin = frame.AbsoluteSize / scale
		end
	end)
	ui_track(UserInputService.InputChanged:Connect(function(input)
		if resize_start and input.UserInputType == Enum.UserInputType.MouseMovement then
			local scale = math.clamp(Config.UI.Scale, 0.75, 1.5)
			local delta = (input.Position - resize_start) / scale
			local view = workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize or Vector2.new(1280, 720)
			local max_w = math.max(Config.UI.MinWidth, view.X / scale - 16)
			local max_h = math.max(Config.UI.MinHeight, view.Y / scale - 16)
			local w = math.clamp(math.max(Config.UI.MinWidth, resize_origin.X + delta.X), Config.UI.MinWidth, max_w)
			local h = math.clamp(math.max(Config.UI.MinHeight, resize_origin.Y + delta.Y), Config.UI.MinHeight, max_h)
			local old_w = Config.UI.WindowWidth
			local old_h = Config.UI.WindowHeight
			frame.Size = UDim2.new(0, w, 0, h)
			-- ancora no centro: compensa para o canto superior esquerdo ficar parado
			frame.Position = frame.Position + UDim2.fromOffset((w - old_w) / 2, (h - old_h) / 2)
			Config.UI.WindowWidth = w
			Config.UI.WindowHeight = h
			resized = true
			clamp_frame_on_screen()
		end
	end))
	ui_track(UserInputService.InputEnded:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 then
			resize_start = nil
			if resized then
				resized = false
				mark_config_dirty()
			end
		end
	end))

	local function play_intro()
		frame.Position = rest_position + UDim2.new(0, 0, 0, 12)
		window_scale.Scale = 0.965
		TweenService:Create(window_scale, TweenInfo.new(0.42, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {
			Scale = 1,
		}):Play()
		TweenService:Create(frame, TweenInfo.new(0.42, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {
			Position = rest_position,
		}):Play()
		content.CanvasSize = UDim2.new(0, 0, 0, page_height(pages[current_tab]))
		update_scroll_progress()
		animate_page(pages[current_tab])
		sweep_title()
	end
	ui.play_intro = play_intro

	screen.Enabled = Config.UI.MenuEnabled
	if Config.UI.MenuEnabled then
		release_cursor()
		lock_game_input()
		play_intro()
	else
		unlock_game_input()
		restore_cursor()
	end
end

open_menu = function()
	if unload_flag then
		return
	end
	if ui.closing then
		ui.reopen_after_close = true
		return
	end
	Config.UI.MenuEnabled = true
	if ui.screen then
		ui.screen.Enabled = true
		release_cursor()
		lock_game_input()
		if ui.play_intro then
			ui.play_intro()
		end
	else
		create_menu()
	end
end

-- ====================== INDICADOR ======================
local indicator = { gui = nil, conns = {}, tweens = {} }

create_indicator = function()
	for _, conn in ipairs(indicator.conns) do
		pcall(function()
			conn:Disconnect()
		end)
	end
	indicator.conns = {}
	for _, tween in ipairs(indicator.tweens) do
		pcall(function()
			tween:Cancel()
		end)
	end
	indicator.tweens = {}
	if indicator.gui then
		indicator.gui:Destroy()
		indicator.gui = nil
	end

	local screen = Instance.new("ScreenGui")
	screen.Name = "FrostHubIndicator"
	screen.ResetOnSpawn = false
	screen.IgnoreGuiInset = true
	-- acima do painel (9999) e do loading (10000): o pill nunca fica coberto
	screen.DisplayOrder = 10001
	screen.Parent = get_ui_parent()
	protect_gui(screen)
	indicator.gui = screen

	local function track(conn)
		table.insert(indicator.conns, conn)
		return conn
	end

	local function ind_tween(obj, info, props)
		local tween = TweenService:Create(obj, info, props)
		table.insert(indicator.tweens, tween)
		if #indicator.tweens > 120 then
			local keep = {}
			for _, tw in ipairs(indicator.tweens) do
				if tw.PlaybackState == Enum.PlaybackState.Playing then
					table.insert(keep, tw)
				end
			end
			indicator.tweens = keep
		end
		tween:Play()
		return tween
	end

	local pill = Instance.new("Frame")
	pill.Name = "Pill"
	pill.AnchorPoint = Vector2.new(1, 1)
	pill.Position = UDim2.new(1, -18, 1, -18)
	pill.Size = UDim2.fromOffset(172, 50)
	pill.BackgroundColor3 = Color3.fromRGB(6, 12, 24)
	pill.BackgroundTransparency = 0.04
	pill.BorderSizePixel = 0
	pill.Parent = screen
	add_corner(pill, 15)

	local bg = add_gradient(pill, {
		{ 0, Color3.fromRGB(10, 24, 44) },
		{ 0.55, Color3.fromRGB(6, 14, 28) },
		{ 1, Color3.fromRGB(4, 8, 18) },
	}, 8)
	bg.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0.04),
		NumberSequenceKeypoint.new(1, 0.34),
	})

	local aura = add_stroke(pill, Config.UI.AccentColor, 7, 0.9)
	local glow = add_stroke(pill, Config.UI.AccentColor, 4, 0.85)
	local runner = add_stroke(pill, Color3.new(1, 1, 1), 2, 0)
	runner.LineJoinMode = Enum.LineJoinMode.Round
	local runner_gradient = Instance.new("UIGradient")
	runner_gradient.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Config.UI.AccentColor),
		ColorSequenceKeypoint.new(1, Config.UI.Accent2Color),
	})
	runner_gradient.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 1),
		NumberSequenceKeypoint.new(0.16, 0),
		NumberSequenceKeypoint.new(0.34, 1),
		NumberSequenceKeypoint.new(1, 1),
	})
	runner_gradient.Parent = runner

	-- mascara para o brilho nao vazar das bordas
	local mask = Instance.new("Frame")
	mask.Name = "ShineMask"
	mask.Size = UDim2.fromScale(1, 1)
	mask.BackgroundTransparency = 1
	mask.BorderSizePixel = 0
	mask.ClipsDescendants = true
	mask.ZIndex = 2
	mask.Parent = pill
	add_corner(mask, 15)

	local shine = Instance.new("Frame")
	shine.Size = UDim2.new(0, 46, 1, 40)
	shine.Position = UDim2.new(0, -80, 0, -20)
	shine.Rotation = 16
	shine.BackgroundColor3 = Color3.new(1, 1, 1)
	shine.BorderSizePixel = 0
	shine.ZIndex = 2
	shine.Parent = mask
	local shine_gradient = add_gradient(shine, {
		{ 0, Config.UI.AccentColor },
		{ 0.5, Color3.new(1, 1, 1) },
		{ 1, Config.UI.AccentColor },
	}, 0)
	shine_gradient.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 1),
		NumberSequenceKeypoint.new(0.5, 0.86),
		NumberSequenceKeypoint.new(1, 1),
	})

	local badge = Instance.new("Frame")
	badge.Size = UDim2.fromOffset(34, 34)
	badge.Position = UDim2.new(0, 9, 0.5, -17)
	badge.BackgroundColor3 = Color3.new(1, 1, 1)
	badge.BorderSizePixel = 0
	badge.ZIndex = 3
	badge.Parent = pill
	add_corner(badge, 11)
	local badge_gradient = add_gradient(badge, {
		{ 0, Config.UI.AccentColor },
		{ 1, Config.UI.Accent2Color },
	}, 130)
	add_stroke(badge, Color3.new(1, 1, 1), 1, 0.55)

	local icon = Instance.new("TextLabel")
	icon.Size = UDim2.fromScale(1, 1)
	icon.BackgroundTransparency = 1
	icon.Text = "❄"
	icon.TextColor3 = Config.UI.AccentTextColor
	icon.Font = Enum.Font.GothamBold
	icon.TextSize = 18
	icon.ZIndex = 3
	icon.Parent = badge

	local title = Instance.new("TextLabel")
	title.Size = UDim2.new(1, -56, 0, 15)
	title.Position = UDim2.new(0, 52, 0, 10)
	title.BackgroundTransparency = 1
	title.Text = "FROSTHUB " .. Config.Version
	title.TextColor3 = Config.UI.TextColor
	title.Font = Enum.Font.GothamBold
	title.TextSize = 11
	title.TextXAlignment = Enum.TextXAlignment.Left
	title.ZIndex = 3
	title.Parent = pill

	local hint = Instance.new("TextLabel")
	hint.Size = UDim2.new(1, -56, 0, 12)
	hint.Position = UDim2.new(0, 52, 0, 25)
	hint.BackgroundTransparency = 1
	hint.Text = Config.UI.MenuKey.Name .. " abre/fecha"
	hint.TextColor3 = Config.UI.SubTextColor
	hint.Font = Enum.Font.Gotham
	hint.TextSize = 8
	hint.TextXAlignment = Enum.TextXAlignment.Left
	hint.ZIndex = 3
	hint.Parent = pill
	ui.pill_hint = hint

	local scale = Instance.new("UIScale")
	scale.Parent = pill

	local button = Instance.new("TextButton")
	button.Name = "Hit"
	button.Size = UDim2.fromScale(1, 1)
	button.BackgroundTransparency = 1
	button.Text = ""
	button.AutoButtonColor = false
	button.ZIndex = 6
	button.Parent = pill

	-- contorno azul girando + brilho pulsando + shimmer
	ind_tween(runner_gradient, TweenInfo.new(2.2, Enum.EasingStyle.Linear, Enum.EasingDirection.Out, -1), {
		Rotation = 360,
	})
	ind_tween(aura, TweenInfo.new(2.4, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true), {
		Transparency = 0.78,
	})
	ind_tween(bg, TweenInfo.new(16, Enum.EasingStyle.Linear, Enum.EasingDirection.Out, -1), {
		Rotation = 368,
	})
	ind_tween(badge_gradient, TweenInfo.new(7, Enum.EasingStyle.Linear, Enum.EasingDirection.Out, -1), {
		Rotation = 490,
	})
	ind_tween(icon, TweenInfo.new(11, Enum.EasingStyle.Linear, Enum.EasingDirection.Out, -1), {
		Rotation = 360,
	})
	ind_tween(shine, TweenInfo.new(2.6, Enum.EasingStyle.Quad, Enum.EasingDirection.InOut, -1, false, 1.1), {
		Position = UDim2.new(1, 40, 0, -20),
	})

	local function clamp_pill()
		local view = workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize or Vector2.new(1280, 720)
		local size = pill.AbsoluteSize
		local pos = pill.Position
		local max_x = -6
		local max_y = -6
		local min_x = math.min(size.X + 6 - view.X, max_x)
		local min_y = math.min(size.Y + 6 - view.Y, max_y)
		pill.Position = UDim2.new(
			1,
			math.clamp(pos.X.Offset, min_x, max_x),
			1,
			math.clamp(pos.Y.Offset, min_y, max_y)
		)
	end

	local hovered = false
	local dragging = false
	local moved = false
	local drag_start = nil
	local drag_origin = nil

	local function set_scale(value, speed)
		ind_tween(scale, TweenInfo.new(speed or 0.16, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
			Scale = value,
		})
	end

	track(button.MouseEnter:Connect(function()
		hovered = true
		if not dragging then
			set_scale(1.04, 0.16)
		end
		ind_tween(glow, TweenInfo.new(0.16), { Transparency = 0.55, Thickness = 5 })
	end))
	track(button.MouseLeave:Connect(function()
		hovered = false
		if not dragging then
			set_scale(1, 0.2)
		end
		ind_tween(glow, TweenInfo.new(0.2), { Transparency = 0.85, Thickness = 4 })
	end))

	track(button.InputBegan:Connect(function(input)
		if input.UserInputType ~= Enum.UserInputType.MouseButton1 and input.UserInputType ~= Enum.UserInputType.Touch then
			return
		end
		dragging = true
		moved = false
		drag_start = input.Position
		drag_origin = pill.Position
		set_scale(0.98, 0.1)
		play_click()
	end))

	track(UserInputService.InputChanged:Connect(function(input)
		if not dragging then
			return
		end
		if input.UserInputType ~= Enum.UserInputType.MouseMovement and input.UserInputType ~= Enum.UserInputType.Touch then
			return
		end
		local delta = input.Position - drag_start
		if delta.Magnitude > 3 then
			moved = true
		end
		pill.Position = UDim2.new(
			drag_origin.X.Scale,
			drag_origin.X.Offset + delta.X,
			drag_origin.Y.Scale,
			drag_origin.Y.Offset + delta.Y
		)
		clamp_pill()
	end))

	track(UserInputService.InputEnded:Connect(function(input)
		if not dragging then
			return
		end
		if input.UserInputType ~= Enum.UserInputType.MouseButton1 and input.UserInputType ~= Enum.UserInputType.Touch then
			return
		end
		dragging = false
		clamp_pill()
		set_scale(hovered and 1.04 or 1, 0.16)
		if not moved then
			if Config.UI.MenuEnabled then
				if ui.close_menu then
					ui.close_menu()
				end
			else
				open_menu()
			end
		end
	end))
end

-- ====================== HUD (regiao/ping/fps na tela, 3 chips moveis) ======================
local hud = { gui = nil, chips = {}, conns = {}, tweens = {} }

local function hud_track(conn)
	table.insert(hud.conns, conn)
	return conn
end

local function hud_tween(obj, info, props)
	local tween = TweenService:Create(obj, info, props)
	table.insert(hud.tweens, tween)
	if #hud.tweens > 80 then
		local keep = {}
		for _, tw in ipairs(hud.tweens) do
			if tw.PlaybackState == Enum.PlaybackState.Playing then
				table.insert(keep, tw)
			end
		end
		hud.tweens = keep
	end
	tween:Play()
	return tween
end

local function hud_viewport()
	return workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize or Vector2.new(1280, 720)
end

local HUD_CHIP_GAP = 4

local function chip_size(chip)
	local size = chip.frame.AbsoluteSize
	if size.X <= 1 or size.Y <= 1 then
		size = Vector2.new(96, 28)
	end
	return size
end

local function hits_other(chip, x, y)
	local size = chip_size(chip)
	local gap = HUD_CHIP_GAP
	for _, other in ipairs(hud.chips) do
		if other ~= chip then
			local osize = chip_size(other)
			if x < other.x + osize.X + gap and x + size.X + gap > other.x
				and y < other.y + osize.Y + gap and y + size.Y + gap > other.y then
				return true
			end
		end
	end
	return false
end

local function apply_chip(chip, x, y)
	local view = hud_viewport()
	local size = chip_size(chip)
	chip.x = math.clamp(x, 4, math.max(4, view.X - size.X - 4))
	chip.y = math.clamp(y, 4, math.max(4, view.Y - size.Y - 4))
	chip.frame.Position = UDim2.fromOffset(chip.x, chip.y)
	Config.HUD[chip.prefix .. "X"] = math.floor(chip.x)
	Config.HUD[chip.prefix .. "Y"] = math.floor(chip.y)
end

local function clamp_chip(chip, persist)
	apply_chip(chip, chip.x, chip.y)
	if persist then
		save_hud_state()
	end
end

set_hud_enabled = function(state)
	Config.HUD.Enabled = state == true
	if hud.gui then
		hud.gui.Enabled = Config.HUD.Enabled
	end
	if Config.HUD.Enabled then
		for _, chip in ipairs(hud.chips) do
			clamp_chip(chip, false)
		end
	end
	save_hud_state()
end

create_hud = function()
	for _, conn in ipairs(hud.conns) do
		pcall(function()
			conn:Disconnect()
		end)
	end
	hud.conns = {}
	for _, tween in ipairs(hud.tweens) do
		pcall(function()
			tween:Cancel()
		end)
	end
	hud.tweens = {}
	hud.chips = {}
	if hud.gui then
		hud.gui:Destroy()
		hud.gui = nil
	end

	local screen = Instance.new("ScreenGui")
	screen.Name = "FrostHubHUD"
	screen.ResetOnSpawn = false
	screen.IgnoreGuiInset = true
	screen.DisplayOrder = 10000 -- acima do painel: da pra arrastar cada chip com o menu aberto
	screen.Enabled = Config.HUD.Enabled
	screen.Parent = get_ui_parent()
	protect_gui(screen)
	hud.gui = screen

	local defs = {
		{ prefix = "Region", caption = "REG", color = Config.UI.Accent2Color },
		{ prefix = "Ping", caption = "PING", color = Config.UI.AccentColor },
		{ prefix = "Fps", caption = "FPS", color = Color3.new(1, 1, 1) },
	}

	for _, def in ipairs(defs) do
		local chip = {
			prefix = def.prefix,
			x = Config.HUD[def.prefix .. "X"] or 16,
			y = Config.HUD[def.prefix .. "Y"] or 16,
		}

		local frame = Instance.new("Frame")
		frame.Name = "Hud" .. def.prefix
		frame.Size = UDim2.fromOffset(96, 28)
		frame.Position = UDim2.fromOffset(chip.x, chip.y)
		frame.BackgroundColor3 = Color3.fromRGB(6, 12, 24)
		frame.BackgroundTransparency = 0.06
		frame.BorderSizePixel = 0
		frame.Parent = screen
		add_corner(frame, 9)
		chip.frame = frame

		local bg = add_gradient(frame, {
			{ 0, Color3.fromRGB(10, 24, 44) },
			{ 0.55, Color3.fromRGB(6, 14, 28) },
			{ 1, Color3.fromRGB(4, 8, 18) },
		}, 8)
		bg.Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0.04),
			NumberSequenceKeypoint.new(1, 0.3),
		})

		add_stroke(frame, Config.UI.AccentColor, 3, 0.88)
		local runner = add_stroke(frame, Color3.new(1, 1, 1), 1.2, 0)
		runner.LineJoinMode = Enum.LineJoinMode.Round
		local runner_gradient = Instance.new("UIGradient")
		runner_gradient.Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Config.UI.AccentColor),
			ColorSequenceKeypoint.new(0.5, Config.UI.Accent2Color),
			ColorSequenceKeypoint.new(1, Config.UI.AccentColor),
		})
		runner_gradient.Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 1),
			NumberSequenceKeypoint.new(0.16, 0),
			NumberSequenceKeypoint.new(0.34, 1),
			NumberSequenceKeypoint.new(1, 1),
		})
		runner_gradient.Parent = runner
		hud_tween(runner_gradient, TweenInfo.new(2.8, Enum.EasingStyle.Linear, Enum.EasingDirection.Out, -1), {
			Rotation = 360,
		})

		local caption = Instance.new("TextLabel")
		caption.Size = UDim2.new(0, 36, 1, 0)
		caption.Position = UDim2.new(0, 8, 0, 0)
		caption.BackgroundTransparency = 1
		caption.Text = def.caption
		caption.TextColor3 = Config.UI.SubTextColor
		caption.TextTransparency = 0.15
		caption.Font = Enum.Font.Code
		caption.TextSize = 7
		caption.TextXAlignment = Enum.TextXAlignment.Left
		caption.Parent = frame

		local value = Instance.new("TextLabel")
		value.Size = UDim2.new(1, -54, 1, 0)
		value.Position = UDim2.new(0, 46, 0, 0)
		value.BackgroundTransparency = 1
		value.Text = "--"
		value.TextColor3 = def.color
		value.Font = Enum.Font.GothamBold
		value.TextSize = 11
		value.TextXAlignment = Enum.TextXAlignment.Right
		value.Parent = frame
		chip.value = value

		local hit = Instance.new("TextButton")
		hit.Size = UDim2.fromScale(1, 1)
		hit.BackgroundTransparency = 1
		hit.Text = ""
		hit.AutoButtonColor = false
		hit.Parent = frame

		local dragging = false
		local drag_start = nil
		local drag_origin = nil
		hud_track(hit.InputBegan:Connect(function(input)
			if input.UserInputType ~= Enum.UserInputType.MouseButton1 and input.UserInputType ~= Enum.UserInputType.Touch then
				return
			end
			dragging = true
			drag_start = input.Position
			drag_origin = Vector2.new(chip.x, chip.y)
		end))
		hud_track(UserInputService.InputChanged:Connect(function(input)
			if not dragging then
				return
			end
			if input.UserInputType ~= Enum.UserInputType.MouseMovement and input.UserInputType ~= Enum.UserInputType.Touch then
				return
			end
			local delta = input.Position - drag_start
			local view = hud_viewport()
			local size = chip_size(chip)
			local nx = math.clamp(drag_origin.X + delta.X, 4, math.max(4, view.X - size.X - 4))
			local ny = math.clamp(drag_origin.Y + delta.Y, 4, math.max(4, view.Y - size.Y - 4))
			if not hits_other(chip, nx, ny) then
				apply_chip(chip, nx, ny)
			elseif not hits_other(chip, nx, chip.y) then
				apply_chip(chip, nx, chip.y)
			elseif not hits_other(chip, chip.x, ny) then
				apply_chip(chip, chip.x, ny)
			end
		end))
		hud_track(UserInputService.InputEnded:Connect(function(input)
			if not dragging then
				return
			end
			if input.UserInputType ~= Enum.UserInputType.MouseButton1 and input.UserInputType ~= Enum.UserInputType.Touch then
				return
			end
			dragging = false
			clamp_chip(chip, true)
		end))

		table.insert(hud.chips, chip)
		local guard = 0
		while hits_other(chip, chip.x, chip.y) and guard < 40 do
			chip.y = chip.y + chip_size(chip).Y + HUD_CHIP_GAP
			guard = guard + 1
		end
		if hits_other(chip, chip.x, chip.y) then
			-- config antigo com chips sobrepostos: acha o primeiro slot livre na tela
			local view = hud_viewport()
			local placed = false
			for row = 0, 24 do
				for col = 0, 16 do
					local gx = 8 + col * (96 + HUD_CHIP_GAP)
					local gy = 8 + row * (28 + HUD_CHIP_GAP)
					if gx + 96 <= view.X - 4 and gy + 28 <= view.Y - 4 and not hits_other(chip, gx, gy) then
						chip.x = gx
						chip.y = gy
						placed = true
						break
					end
				end
				if placed then
					break
				end
			end
		end
		clamp_chip(chip, false)
	end

	local function refresh_hud()
		if not (hud.gui and hud.gui.Parent) then
			return
		end
		local values = { stats.region, stats.ping .. "ms", tostring(stats.fps) }
		for index, chip in ipairs(hud.chips) do
			if chip.frame.Parent and values[index] then
				chip.value.Text = values[index]
			end
		end
	end
	refresh_hud()

	local hud_clock = 0
	hud_track(RunService.RenderStepped:Connect(function(dt)
		hud_clock = hud_clock + dt
		if hud_clock >= 0.25 then
			hud_clock = 0
			refresh_hud()
		end
	end))
	-- persiste o estado ja resolvido (posicoes carregadas e clampadas)
	pcall(save_hud_state)
end

-- ====================== NOTIFICACAO ======================
local notification_gui = nil

local function show_notification()
	local screen = Instance.new("ScreenGui")
	screen.Name = "FrostHubWelcome"
	screen.ResetOnSpawn = false
	screen.IgnoreGuiInset = true
	screen.DisplayOrder = 9999
	screen.Parent = get_ui_parent()
	protect_gui(screen)
	notification_gui = screen

	local root = Instance.new("Frame")
	root.Size = UDim2.new(0, 306, 0, 70)
	root.Position = UDim2.new(1, -20, 0, 10)
	root.BackgroundTransparency = 1
	root.BorderSizePixel = 0
	root.Parent = screen

	local shadow = Instance.new("Frame")
	shadow.Size = UDim2.new(0, 300, 0, 64)
	shadow.Position = UDim2.new(0, 3, 0, 5)
	shadow.BackgroundColor3 = Color3.new(0, 0, 0)
	shadow.BackgroundTransparency = 0.5
	shadow.BorderSizePixel = 0
	shadow.Parent = root
	add_corner(shadow, 14)

	local frame = Instance.new("Frame")
	frame.Size = UDim2.new(0, 300, 0, 64)
	frame.BackgroundColor3 = Config.UI.PanelColor
	frame.BorderSizePixel = 0
	frame.ClipsDescendants = true
	frame.Parent = root
	add_corner(frame, 14)
	add_stroke(frame, Config.UI.BorderColor, 1, 0.55)

	local progress = Instance.new("Frame")
	progress.Size = UDim2.new(1, 0, 0, 2)
	progress.BackgroundColor3 = Color3.new(1, 1, 1)
	progress.BorderSizePixel = 0
	progress.Parent = frame
	add_gradient(progress, {
		{ 0, Config.UI.AccentColor },
		{ 0.6, Config.UI.Accent2Color },
		{ 1, Config.UI.VioletColor },
	}, 0)

	local icon_pill = Instance.new("Frame")
	icon_pill.Size = UDim2.fromOffset(36, 36)
	icon_pill.Position = UDim2.new(0, 10, 0.5, -18)
	icon_pill.BackgroundColor3 = Color3.new(1, 1, 1)
	icon_pill.BorderSizePixel = 0
	icon_pill.Parent = frame
	add_corner(icon_pill, 12)
	add_gradient(icon_pill, {
		{ 0, Config.UI.AccentColor },
		{ 1, Config.UI.Accent2Color },
	}, 120)

	local icon = Instance.new("TextLabel")
	icon.Size = UDim2.fromScale(1, 1)
	icon.BackgroundTransparency = 1
	icon.Text = "❄️"
	icon.TextColor3 = Config.UI.AccentTextColor
	icon.Font = Enum.Font.GothamBold
	icon.TextSize = 18
	icon.Parent = icon_pill

	local title = Instance.new("TextLabel")
	title.Size = UDim2.new(1, -58, 0, 20)
	title.Position = UDim2.new(0, 56, 0, 10)
	title.BackgroundTransparency = 1
	title.Text = "HUB PRONTO · " .. Config.Version
	title.TextColor3 = Config.UI.TextColor
	title.Font = Enum.Font.GothamBold
	title.TextSize = 15
	title.TextXAlignment = Enum.TextXAlignment.Left
	title.Parent = frame

	local msg = Instance.new("TextLabel")
	msg.Size = UDim2.new(1, -58, 0, 20)
	msg.Position = UDim2.new(0, 56, 0, 31)
	msg.BackgroundTransparency = 1
	msg.Text = Config.Version .. " · " .. Config.News
	msg.TextColor3 = Config.UI.SubTextColor
	msg.Font = Enum.Font.Gotham
	msg.TextSize = 10
	msg.TextTruncate = Enum.TextTruncate.AtEnd
	msg.TextXAlignment = Enum.TextXAlignment.Left
	msg.Parent = frame

	TweenService:Create(root, TweenInfo.new(0.45, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {
		Position = UDim2.new(1, -326, 0, 10),
	}):Play()
	TweenService:Create(progress, TweenInfo.new(5.0, Enum.EasingStyle.Linear), {
		Size = UDim2.new(0, 0, 0, 2),
	}):Play()

	task.spawn(function()
		task.wait(5.2)
		if not root.Parent then
			return
		end
		TweenService:Create(root, TweenInfo.new(0.3, Enum.EasingStyle.Quart, Enum.EasingDirection.In), {
			Position = UDim2.new(1, -20, 0, 10),
		}):Play()
		task.wait(0.35)
		screen:Destroy()
		if notification_gui == screen then
			notification_gui = nil
		end
	end)
end
-- ====================== LOADING ======================
local loading_gui = nil
local loading_tweens = nil

local function create_loading(build, reveal)
	if loading_gui then
		loading_gui:Destroy()
		loading_gui = nil
	end

	local screen = Instance.new("ScreenGui")
	screen.Name = "FrostHubLoading"
	screen.ResetOnSpawn = false
	screen.IgnoreGuiInset = true
	screen.DisplayOrder = 10002
	screen.Parent = get_ui_parent()
	protect_gui(screen)
	loading_gui = screen

	local loop_tweens = {}
	loading_tweens = loop_tweens

	local function loop_tween(obj, info, props)
		local tween = TweenService:Create(obj, info, props)
		table.insert(loop_tweens, tween)
		tween:Play()
		return tween
	end

	local root = Instance.new("Frame")
	root.Size = UDim2.fromScale(1, 1)
	root.BackgroundColor3 = Config.UI.BackgroundColor
	root.BorderSizePixel = 0
	root.Parent = screen

	local wash = Instance.new("UIGradient")
	wash.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.fromRGB(8, 14, 28)),
		ColorSequenceKeypoint.new(0.55, Config.UI.BackgroundColor),
		ColorSequenceKeypoint.new(1, Color3.fromRGB(10, 16, 36)),
	})
	wash.Rotation = 118
	wash.Parent = root

	local backdrop = Instance.new("Frame")
	backdrop.Size = UDim2.fromScale(1, 1)
	backdrop.BackgroundTransparency = 1
	backdrop.ClipsDescendants = true
	backdrop.Parent = root

	local function blob(color, pos, size, rotation, drift, duration, delay)
		local b = Instance.new("Frame")
		b.Size = UDim2.fromOffset(size.X, size.Y)
		b.Position = pos
		b.Rotation = rotation
		b.BackgroundColor3 = color
		b.BorderSizePixel = 0
		b.Parent = backdrop
		add_corner(b, math.floor(size.Y / 2))
		local g = Instance.new("UIGradient")
		g.Color = ColorSequence.new(color)
		g.Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 1),
			NumberSequenceKeypoint.new(0.5, 0.86),
			NumberSequenceKeypoint.new(1, 1),
		})
		g.Rotation = 90
		g.Parent = b
		loop_tween(b, TweenInfo.new(duration, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true, delay), {
			Position = pos + drift,
		})
	end

	local vp = workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize or Vector2.new(1280, 720)
	blob(Config.UI.AccentColor, UDim2.fromOffset(vp.X * 0.1 - 160, vp.Y * 0.18 - 80), Vector2.new(430, 200), -18, UDim2.fromOffset(90, 42), 30, 0)
	blob(Config.UI.VioletColor, UDim2.fromOffset(vp.X * 0.8 - 130, vp.Y * 0.6 - 60), Vector2.new(380, 190), 55, UDim2.fromOffset(-70, 55), 38, 0.6)
	blob(Config.UI.Accent2Color, UDim2.fromOffset(vp.X * 0.5 - 200, vp.Y * 0.88), Vector2.new(430, 200), 8, UDim2.fromOffset(50, -60), 26, 1.1)

	local star_rng = Random.new(2077)
	for _ = 1, 40 do
		local star = Instance.new("Frame")
		star.Size = UDim2.fromOffset(2, 2)
		star.Position = UDim2.new(star_rng:NextNumber(), 0, star_rng:NextNumber(), 0)
		star.BackgroundColor3 = Config.UI.TextColor
		star.BackgroundTransparency = star_rng:NextNumber(0.55, 0.95)
		star.BorderSizePixel = 0
		star.Parent = backdrop
		add_corner(star, 1)
		loop_tween(star, TweenInfo.new(star_rng:NextNumber(1.4, 3.2), Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true, star_rng:NextNumber(0, 2)), {
			BackgroundTransparency = 0.95,
		})
	end

	local snow_rng = Random.new(6180)
	for _ = 1, 12 do
		local flake = Instance.new("TextLabel")
		flake.Size = UDim2.fromOffset(16, 16)
		flake.BackgroundTransparency = 1
		flake.Text = "❄"
		flake.Font = Enum.Font.Gotham
		flake.TextSize = snow_rng:NextInteger(9, 14)
		flake.TextColor3 = Config.UI.AccentColor
		flake.TextTransparency = snow_rng:NextNumber(0.4, 0.8)
		flake.Parent = backdrop
		local start_x = snow_rng:NextNumber(-10, vp.X + 10)
		flake.Position = UDim2.fromOffset(start_x, -18)
		loop_tween(flake, TweenInfo.new(snow_rng:NextNumber(8, 15), Enum.EasingStyle.Linear, Enum.EasingDirection.Out, -1, false, snow_rng:NextNumber(0, 9)), {
			Position = UDim2.fromOffset(start_x + snow_rng:NextNumber(-40, 40), vp.Y + 26),
			Rotation = snow_rng:NextNumber(-120, 120),
		})
	end

	local center = Instance.new("Frame")
	center.Size = UDim2.fromOffset(340, 284)
	center.Position = UDim2.fromScale(0.5, 0.5)
	center.AnchorPoint = Vector2.new(0.5, 0.5)
	center.BackgroundTransparency = 1
	center.Parent = root

	local halo = Instance.new("Frame")
	halo.Size = UDim2.fromOffset(92, 92)
	halo.Position = UDim2.new(0.5, -46, 0, -14)
	halo.BackgroundTransparency = 1
	halo.BorderSizePixel = 0
	halo.Parent = center
	add_corner(halo, 46)
	local halo_stroke = add_stroke(halo, Config.UI.AccentColor, 1.5, 0.4)
	loop_tween(halo, TweenInfo.new(1.9, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true), {
		Size = UDim2.fromOffset(106, 106),
		Position = UDim2.new(0.5, -53, 0, -21),
	})
	loop_tween(halo_stroke, TweenInfo.new(1.9, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true), {
		Transparency = 0.75,
	})

	local logo = Instance.new("Frame")
	logo.Size = UDim2.fromOffset(64, 64)
	logo.Position = UDim2.new(0.5, -32, 0, -2)
	logo.BackgroundColor3 = Color3.new(1, 1, 1)
	logo.BorderSizePixel = 0
	logo.Parent = center
	add_corner(logo, 18)
	add_gradient(logo, {
		{ 0, Config.UI.AccentColor },
		{ 1, Config.UI.Accent2Color },
	}, 120)
	add_stroke(logo, Config.UI.BorderColor, 1, 0.4)

	local logo_text = Instance.new("TextLabel")
	logo_text.Size = UDim2.fromScale(1, 1)
	logo_text.BackgroundTransparency = 1
	logo_text.Text = "❄"
	logo_text.TextColor3 = Config.UI.AccentTextColor
	logo_text.Font = Enum.Font.GothamBold
	logo_text.TextSize = 30
	logo_text.Parent = logo

	local title = Instance.new("TextLabel")
	title.Size = UDim2.new(1, 0, 0, 46)
	title.Position = UDim2.new(0, 0, 0, 88)
	title.BackgroundTransparency = 1
	title.Text = "FROSTHUB"
	title.TextColor3 = Color3.new(1, 1, 1)
	title.Font = Enum.Font.GothamBold
	title.TextSize = 34
	title.TextTransparency = 1
	title.Parent = center
	add_gradient(title, {
		{ 0, Color3.fromRGB(242, 251, 255) },
		{ 0.28, Color3.fromRGB(191, 238, 255) },
		{ 0.5, Config.UI.AccentColor },
		{ 0.74, Config.UI.BlueColor },
		{ 1, Config.UI.VioletColor },
	}, 10)
	TweenService:Create(title, TweenInfo.new(0.55, Enum.EasingStyle.Quad, Enum.EasingDirection.Out, 0, false, 0.15), {
		TextTransparency = 0,
	}):Play()

	local subtitle = Instance.new("TextLabel")
	subtitle.Size = UDim2.new(1, 0, 0, 18)
	subtitle.Position = UDim2.new(0, 0, 0, 132)
	subtitle.BackgroundTransparency = 1
	subtitle.Text = "U L T R A  ·  " .. Config.Version
	subtitle.TextColor3 = Config.UI.AccentColor
	subtitle.Font = Enum.Font.Code
	subtitle.TextSize = 11
	subtitle.TextTransparency = 1
	subtitle.Parent = center
	TweenService:Create(subtitle, TweenInfo.new(0.55, Enum.EasingStyle.Quad, Enum.EasingDirection.Out, 0, false, 0.35), {
		TextTransparency = 0.15,
	}):Play()

	local bar = Instance.new("Frame")
	bar.Size = UDim2.fromOffset(220, 4)
	bar.Position = UDim2.new(0.5, -110, 0, 176)
	bar.BackgroundColor3 = Config.UI.ControlColor
	bar.BorderSizePixel = 0
	bar.Parent = center
	add_corner(bar, 2)

	local fill = Instance.new("Frame")
	fill.Size = UDim2.new(0, 0, 1, 0)
	fill.BackgroundColor3 = Color3.new(1, 1, 1)
	fill.BorderSizePixel = 0
	fill.Parent = bar
	add_corner(fill, 2)
	add_gradient(fill, {
		{ 0, Config.UI.AccentColor },
		{ 0.55, Config.UI.Accent2Color },
		{ 1, Config.UI.VioletColor },
	}, 0)

	local percent = Instance.new("TextLabel")
	percent.Size = UDim2.fromOffset(220, 14)
	percent.Position = UDim2.new(0.5, -110, 0, 186)
	percent.BackgroundTransparency = 1
	percent.Text = "0%"
	percent.TextColor3 = Config.UI.SubTextColor
	percent.Font = Enum.Font.Code
	percent.TextSize = 10
	percent.Parent = center

	local status = Instance.new("TextLabel")
	status.Size = UDim2.new(1, 0, 0, 16)
	status.Position = UDim2.new(0, 0, 0, 206)
	status.BackgroundTransparency = 1
	status.Text = "carregando modulos"
	status.TextColor3 = Config.UI.SubTextColor
	status.Font = Enum.Font.Code
	status.TextSize = 10
	status.TextTransparency = 0.15
	status.Parent = center

	local news = Instance.new("TextLabel")
	news.Size = UDim2.new(1, -24, 0, 16)
	news.Position = UDim2.new(0, 12, 0, 228)
	news.BackgroundTransparency = 1
	news.Text = Config.Version .. " · " .. Config.News
	news.TextColor3 = Config.UI.AccentColor
	news.Font = Enum.Font.Code
	news.TextSize = 9
	news.TextTransparency = 0.45
	news.TextTruncate = Enum.TextTruncate.AtEnd
	news.Parent = center

	local tagline = Instance.new("TextLabel")
	tagline.Size = UDim2.new(1, 0, 0, 14)
	tagline.Position = UDim2.new(0, 0, 0, 258)
	tagline.BackgroundTransparency = 1
	tagline.Text = "froztgames.web.app"
	tagline.TextColor3 = Config.UI.BorderColor
	tagline.Font = Enum.Font.Code
	tagline.TextSize = 9
	tagline.TextTransparency = 0.35
	tagline.Parent = center

	local fill_tween = TweenService:Create(fill, TweenInfo.new(2.3, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {
		Size = UDim2.new(1, 0, 1, 0),
	})
	fill_tween:Play()

	local built = false
	local function run_build()
		if built or unload_flag or not screen.Parent then
			return
		end
		built = true
		if build then
			build()
		end
	end
	task.delay(1.6, run_build)

	task.spawn(function()
		local stages = { "carregando modulos", "montando interface", "sincronizando sistema" }
		for index = 1, #stages do
			if unload_flag or not screen.Parent then
				return
			end
			status.Text = stages[index]
			task.wait(index == 1 and 0.7 or 0.65)
		end
	end)

	task.spawn(function()
		while fill_tween.PlaybackState == Enum.PlaybackState.Playing do
			if unload_flag or not screen.Parent then
				return
			end
			local width = bar.AbsoluteSize.X
			local ratio = width > 0 and (fill.AbsoluteSize.X / width) or 0
			percent.Text = string.format("%d%%", math.floor(math.clamp(ratio, 0, 1) * 100 + 0.5))
			task.wait(0.03)
		end
		percent.Text = "100%"
		status.Text = "pronto"
		task.wait(0.22)
		if unload_flag or not screen.Parent then
			return
		end
		run_build()
		if reveal then
			reveal()
		end
		fade_out_tree(root, 0.5, function()
			for _, tween in ipairs(loop_tweens) do
				pcall(function()
					tween:Cancel()
				end)
			end
			loading_tweens = nil
			if screen.Parent then
				screen:Destroy()
			end
			if loading_gui == screen then
				loading_gui = nil
			end
		end)
	end)
end

-- ====================== INPUT ======================
local function on_input_began(input, gpe)
	if ui.rebinding then
		if input.UserInputType == Enum.UserInputType.Keyboard then
			local ui_key = ui.rebinding
			local button = ui.rebind_button
			ui.rebinding = nil
			ui.rebind_button = nil
			local old_key = Config.UI[ui_key]
			local swapped_label = nil
			if input.KeyCode ~= Enum.KeyCode.Escape then
				for _, bind in ipairs(KeyBinds) do
					if bind.key ~= ui_key and Config.UI[bind.key] == input.KeyCode then
						Config.UI[bind.key] = old_key
						swapped_label = bind.label
						local refresh = ui.keybind_refresh[bind.key]
						if refresh then
							refresh()
						end
					end
				end
				Config.UI[ui_key] = input.KeyCode
			end
			if button then
				button.Text = Config.UI[ui_key].Name
				button.BackgroundColor3 = Config.UI.ControlColor
				button.TextColor3 = Config.UI.TextColor
			end
			if input.KeyCode ~= Enum.KeyCode.Escape then
				if ui.pill_hint then
					ui.pill_hint.Text = Config.UI.MenuKey.Name .. " abre/fecha"
				end
				if ui.refresh_info then
					ui.refresh_info()
				end
				mark_config_dirty()
				if swapped_label then
					show_toast("tecla trocada com " .. swapped_label, Config.UI.Accent2Color)
				else
					show_toast("tecla: " .. Config.UI[ui_key].Name)
				end
			end
		end
		return
	end

	if UserInputService:GetFocusedTextBox() then
		return
	end

	if input.KeyCode == Config.UI.MenuKey then
		if Config.UI.MenuEnabled then
			if ui.close_menu then
				ui.close_menu()
			else
				Config.UI.MenuEnabled = false
				unlock_game_input()
				restore_cursor()
			end
		else
			open_menu()
		end
		return
	end

	if input.UserInputType == Config.Aimbot.AimKey then
		if Config.UI.MenuEnabled and ui.screen and ui.screen.Enabled then
			holding_aim = false
		else
			holding_aim = not gpe
		end
	end

	local toggled = false
	if input.KeyCode == Config.UI.AimbotKey then
		Config.Aimbot.Enabled = not Config.Aimbot.Enabled
		Config.Aimbot.ShowFOV = Config.Aimbot.Enabled
		refresh_toggle("Aimbot")
		refresh_toggle("AimbotFOV")
		show_toast("🎯 Aimbot " .. (Config.Aimbot.Enabled and "ON" or "OFF"))
		toggled = true
	elseif input.KeyCode == Config.UI.ESPKey then
		set_esp_enabled(not Config.ESP.Enabled)
		show_toast("👁️ ESP " .. (Config.ESP.Enabled and "ON" or "OFF"))
		toggled = true
	elseif input.KeyCode == Config.UI.RadarKey then
		if radar.active then
			radar_stop()
		else
			radar_start()
		end
		show_toast("🗺️ Radar " .. (radar.active and "ON" or "OFF"))
		toggled = true
	elseif input.KeyCode == Config.UI.FreeCamKey then
		toggle_freecam()
		show_toast("🎥 FreeCam " .. (freecam_state.active and "ON" or "OFF"))
	elseif input.KeyCode == Config.UI.WalkKey then
		set_walk_enabled(not Config.Speed.WalkEnabled)
		show_toast("⚡ WalkSpeed " .. (Config.Speed.WalkEnabled and "ON" or "OFF"))
		toggled = true
	elseif input.KeyCode == Config.UI.JumpKey then
		set_jump_enabled(not Config.Speed.JumpEnabled)
		show_toast("🦘 Pulo " .. (Config.Speed.JumpEnabled and "ON" or "OFF"))
		toggled = true
	elseif input.KeyCode == Config.UI.FlyKey then
		set_fly_enabled(not Config.Fly.FlyEnabled)
		show_toast("🕊️ Fly " .. (Config.Fly.FlyEnabled and "ON" or "OFF"))
		toggled = true
	elseif input.KeyCode == Config.UI.NoClipKey then
		set_noclip_enabled(not Config.Fly.NoClipEnabled)
		show_toast("🚪 NoClip " .. (Config.Fly.NoClipEnabled and "ON" or "OFF"))
		toggled = true
	elseif input.KeyCode == Config.UI.FullBrightKey then
		set_fullbright_enabled(not Config.Visual.FullBrightEnabled)
		show_toast("☀️ FullBright " .. (Config.Visual.FullBrightEnabled and "ON" or "OFF"))
		toggled = true
	elseif input.KeyCode == Enum.KeyCode.Space then
		space_held = true
	end
	if toggled then
		mark_config_dirty()
		if ui.refresh_info then
			ui.refresh_info()
		end
	end
end

local function on_input_ended(input)
	if input.UserInputType == Config.Aimbot.AimKey then
		holding_aim = false
	end
	if input.KeyCode == Enum.KeyCode.Space then
		space_held = false
	end
end

local function on_input_changed(input)
	if not freecam_state.active then
		return
	end
	if input.UserInputType == Enum.UserInputType.MouseMovement then
		local delta = input.Delta * Config.FreeCam.Sensitivity
		freecam_state.rot_x = freecam_state.rot_x - delta.X
		freecam_state.rot_y = math.clamp(freecam_state.rot_y - delta.Y, -89, 89)
	elseif input.UserInputType == Enum.UserInputType.MouseWheel then
		local step = input.Position.Z > 0 and Config.FreeCam.SpeedStep or -Config.FreeCam.SpeedStep
		Config.FreeCam.Speed = math.clamp(Config.FreeCam.Speed + step, Config.FreeCam.MinSpeed, Config.FreeCam.MaxSpeed)
	end
end

-- ====================== LOOPS ======================
local function main_render(dt)
	if unload_flag then
		return
	end
	guard_loop("render", function()
		update_fov_ring()
		if input_lock.locked then
			holding_aim = false
		end
		esp_clock = esp_clock + dt
		if esp_clock >= 0.1 then
			esp_clock = 0
			update_esp()
		end
		update_esp_drawings()
		radar_update()
		update_freecam(dt)
	end)
end

local function main_heartbeat()
	if unload_flag then
		return
	end
	guard_loop("heartbeat", function()
		local char = LocalPlayer.Character
		local hum = char and char:FindFirstChildOfClass("Humanoid")
		local locked = input_lock.locked
		if hum and Config.Speed.WalkEnabled and not locked then
			if default_walkspeed == nil or default_walkspeed <= 0 then
				local current = hum.WalkSpeed
				if current > 0 and current <= 100 then
					default_walkspeed = current
				end
			end
			hum.WalkSpeed = Config.Speed.WalkSpeed
			walk_speed_dirty = true
		end
		if Config.Speed.JumpEnabled and space_held and not locked and hum and hum.Health > 0
			and not Config.Fly.FlyEnabled and not freecam_state.active then
			local root = char and char:FindFirstChild("HumanoidRootPart")
			if root then
				local vel = root.AssemblyLinearVelocity
				root.AssemblyLinearVelocity = Vector3.new(vel.X, Config.Speed.JumpForce, vel.Z)
			end
		end
		if Config.Movement.AntiFall and hum and hum.Health > 0
			and not Config.Fly.FlyEnabled and not freecam_state.active then
			local root = char and char:FindFirstChild("HumanoidRootPart")
			if root then
				local vel = root.AssemblyLinearVelocity
				if vel.Y < -220 then
					root.AssemblyLinearVelocity = Vector3.new(vel.X, -220, vel.Z)
				end
			end
		end
		if Config.Movement.AntiRagdoll and hum and hum.Health > 0 and not Config.Fly.FlyEnabled and not freecam_state.active and not hum.Sit then
			if hum.PlatformStand then
				hum.PlatformStand = false
			end
			local state = hum:GetState()
			if state == Enum.HumanoidStateType.FallingDown or state == Enum.HumanoidStateType.Physics then
				hum:ChangeState(Enum.HumanoidStateType.GettingUp)
			end
		end
		update_fly()
	end)
end

local function hitbox_loop()
	while not unload_flag do
		task.wait(0.25)
		guard_loop("hitbox", function()
			if not hitbox_should_expand() then
				if next(hitbox_cache) ~= nil then
					restore_all_hitboxes()
				end
				return
			end
			for _, player in ipairs(Players:GetPlayers()) do
				if is_enemy(player) and player.Character then
					expand_character(player.Character)
				end
			end
			for char in pairs(hitbox_cache) do
				if not char.Parent then
					hitbox_cache[char] = nil
				end
			end
		end)
	end
end

local function noclip_loop()
	while not unload_flag do
		task.wait(0.2)
		guard_loop("noclip", function()
			if not Config.Fly.NoClipEnabled then
				return
			end
			local char = LocalPlayer.Character
			if char then
				for _, part in ipairs(char:GetDescendants()) do
					if part:IsA("BasePart") and part.CanCollide then
						noclip_saved[part] = true
						part.CanCollide = false
					end
				end
			end
			for part in pairs(noclip_saved) do
				if not part.Parent then
					noclip_saved[part] = nil
				end
			end
		end)
	end
end

-- ====================== UNLOAD ======================
unload = function()
	if unload_flag then
		return
	end
	unload_flag = true
	-- invalida o save agendado: senão ele grava depois do teardown, com flags desligadas
	config_save_token = config_save_token + 1
	-- salva antes do teardown: os setters abaixo desligam flags de propósito,
	-- e a config não deve perder o que o usuário deixou ligado
	pcall(save_config)
	pcall(function()
		RunService:UnbindFromRenderStep(CURSOR_BIND)
	end)
	pcall(function()
		RunService:UnbindFromRenderStep(AIM_BIND)
	end)
	unlock_game_input()
	pcall(restore_walk_speed)
	restore_cursor()
	for _, conn in ipairs(runtime_conns) do
		pcall(function()
			conn:Disconnect()
		end)
	end
	runtime_conns = {}
	for _, conn in ipairs(input_conns) do
		pcall(function()
			conn:Disconnect()
		end)
	end
	input_conns = {}
	pcall(stop_fly)
	pcall(stop_noclip)
	pcall(restore_all_hitboxes)
	pcall(restore_lighting)
	pcall(disable_freecam)
	pcall(radar_stop)
	pcall(set_esp_enabled, false)
	pcall(ui_cleanup)
	if notification_gui then
		notification_gui:Destroy()
		notification_gui = nil
	end
	if loading_tweens then
		for _, tween in ipairs(loading_tweens) do
			pcall(function()
				tween:Cancel()
			end)
		end
		loading_tweens = nil
	end
	if loading_gui then
		loading_gui:Destroy()
		loading_gui = nil
	end
	for _, conn in ipairs(indicator.conns) do
		pcall(function()
			conn:Disconnect()
		end)
	end
	indicator.conns = {}
	for _, tween in ipairs(indicator.tweens) do
		pcall(function()
			tween:Cancel()
		end)
	end
	indicator.tweens = {}
	if indicator.gui then
		indicator.gui:Destroy()
		indicator.gui = nil
	end
	if stats_conn then
		pcall(function()
			stats_conn:Disconnect()
		end)
		stats_conn = nil
	end
	for _, conn in ipairs(hud.conns) do
		pcall(function()
			conn:Disconnect()
		end)
	end
	hud.conns = {}
	for _, tween in ipairs(hud.tweens) do
		pcall(function()
			tween:Cancel()
		end)
	end
	hud.tweens = {}
	if hud.gui then
		hud.gui:Destroy()
		hud.gui = nil
	end
	pcall(save_hud_state)
	if toast_state.gui then
		toast_state.gui:Destroy()
		toast_state.gui = nil
		toast_state.frame = nil
	end
	if fov_circle then
		pcall(function()
			fov_circle:Remove()
		end)
		fov_circle = nil
	end
	local sound = click_sound
	task.delay(0.6, function()
		if sound and sound.Parent then
			sound:Destroy()
		end
	end)
	if env().FrostHub_Unload == unload then
		env().FrostHub_Unload = nil
	end
end
env().FrostHub_Unload = unload

-- ====================== INIT ======================
pcall(function()
	RunService:UnbindFromRenderStep(CURSOR_BIND)
end)
RunService:BindToRenderStep(CURSOR_BIND, Enum.RenderPriority.Last.Value, enforce_menu_lock)

pcall(function()
	RunService:UnbindFromRenderStep(AIM_BIND)
end)
RunService:BindToRenderStep(AIM_BIND, Enum.RenderPriority.Camera.Value + 5, aim_frame)

start_stats()
create_indicator()
create_hud()

local auto_profile = profile_for_place()
if auto_profile then
	Config.Profile.Mode = auto_profile
end
if Config.Profile.Mode == "Legit" or Config.Profile.Mode == "Rage" then
	apply_profile(Config.Profile.Mode)
else
	apply_loaded_state()
end

task.spawn(check_update)

create_loading(function()
	if unload_flag then
		return
	end
	create_menu()
end, function()
	if unload_flag then
		return
	end
	if Config.UI.MenuEnabled then
		open_menu()
	end
	show_notification()
end)

runtime_conns[#runtime_conns + 1] = RunService.RenderStepped:Connect(main_render)
runtime_conns[#runtime_conns + 1] = RunService.Heartbeat:Connect(main_heartbeat)
runtime_conns[#runtime_conns + 1] = Workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(on_camera_changed)
runtime_conns[#runtime_conns + 1] = Players.PlayerRemoving:Connect(on_player_removing)
runtime_conns[#runtime_conns + 1] = Players.PlayerAdded:Connect(hook_player)
runtime_conns[#runtime_conns + 1] = LocalPlayer.CharacterAdded:Connect(on_character_added)

input_conns[#input_conns + 1] = UserInputService.InputBegan:Connect(on_input_began)
input_conns[#input_conns + 1] = UserInputService.InputEnded:Connect(on_input_ended)
input_conns[#input_conns + 1] = UserInputService.InputChanged:Connect(on_input_changed)

for _, player in ipairs(Players:GetPlayers()) do
	hook_player(player)
end

task.spawn(hitbox_loop)
task.spawn(noclip_loop)
