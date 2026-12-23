local env = (type(getgenv) == "function" and getgenv()) or _G

if type(env.VantaHubState) == "table" and type(env.VantaHubState.Cleanup) == "function" then
    pcall(env.VantaHubState.Cleanup)
end

local Players = game:GetService("Players")
local CoreGui = game:GetService("CoreGui")
local HttpService = game:GetService("HttpService")
local VirtualUser = game:GetService("VirtualUser")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local TeleportService = game:GetService("TeleportService")
local Lighting = game:GetService("Lighting")
local Workspace = game:GetService("Workspace")
local TweenService = game:GetService("TweenService")
local GuiService = game:GetService("GuiService")
local Stats = game:GetService("Stats")

local FOLDER_NAME = "VantaHub"
local PLACES_FOLDER = FOLDER_NAME .. "/places"
local CONFIG_PATH = FOLDER_NAME .. "/config.json"
local PLACE_PATH = PLACES_FOLDER .. "/" .. string.format("%.0f", game.PlaceId) .. ".json"

local MODE_ORDER = { "System", "Dark", "Light" }
local HOP_FILTER_ORDER = { "Best Ping", "Least Players", "Max Players", "Random" }

local FPS_MIN = 1
local FPS_MAX = 240
local FPS_DEFAULT = 0

local FOV_SLIDER_MIN = 50
local FOV_SLIDER_MAX = 120
local FOV_INPUT_MIN = 30
local FOV_INPUT_MAX = 150
local FOV_DEFAULT = 0

local ASPECT_SLIDER_MIN = 0.3
local ASPECT_SLIDER_MAX = 1.0
local ASPECT_INPUT_MIN = 0.1
local ASPECT_INPUT_MAX = 1.0
local ASPECT_DEFAULT = 0

local NO_RENDER_MODES = { "Off", "White Screen", "Black Screen", "No UI" }

local DEFAULT_CONFIG = {
    Theme = "System", ColorTheme = "Default", AntiAFK = true, FPSCap = 0, FOV = 0, AspectRatio = 0, AspectPercent = 0,
    NoRenderMode = "Off", ServerHopFilter = "Best Ping", MaxPing = 0, AutoRejoin = false, PerGameConfig = false, AutoExec = false, ScriptUrl = "",
    PerfShadows = false, PerfLighting = false, PerfEffects = false, PerfParticles = false, PerfExplosions = false, PerfLights = false, PerfWater = false,
    PerfGrass = false, PerfMaterials = false, PerfTextures = false, PerfClothing = false, PerfAccessories = false, PerfQuality = false,
    BackgroundLimit = false, BackgroundFPS = 15,
    CrossEnabled = false, CrossStyle = "Cross", CrossColor = "#39FF14", CrossLength = 7, CrossThickness = 2, CrossGap = 4, CrossDot = 3, CrossRotation = 0,
    CrossTransparency = 0, CrossOutline = true, CrossOutlineColor = "#000000", CrossImage = "", CrossImageSize = 32,
    CursorStyle = "Game", CursorColor = "#FFFFFF", CursorSize = 18, CursorImage = "",
    CCBrightness = 0, CCContrast = 0, CCSaturation = 0, CCTint = "#FFFFFF", BloomIntensity = 0, BloomSize = 24, BloomThreshold = 100,
    SunRays = 0, BlurSize = 0, DepthBlur = 0, DepthFocus = 40, SkyPreset = "Game", SkyId = "", TimeOverride = false, TimeValue = 14,
    FogMode = "Game", FogStart = 0, FogEnd = 1000, FogColor = "#C0C8D2", Fullbright = false, FullbrightLevel = 2, Exposure = 0, ShadowSoftness = 20, EnvDiffuse = -1, EnvSpecular = -1, AirDensity = 0, AirHaze = 0, AirGlare = 0, ColorShift = "#000000",
    PerfCustom = false, CustomFlags = {}, BindMode = "", Binds = {},
    ShowStatsHUD = false, HudFPS = true, HudPing = true, HudUptime = true, HudPlayers = true, HudMemory = false, ShowKeys = false,
    ShowClock = false, HudScale = 100, HudTransparency = 15, HudEdit = false, Layout = {},
    MenuScale = 100, Notifications = true, History = {}, Favorites = {},
}

local COLOR_THEMES = {
    {
        Name = "Default",
        DarkSwatch = Color3.fromRGB(58, 60, 68),
        LightSwatch = Color3.fromRGB(224, 226, 232),
        Dark = {
            Background = Color3.fromRGB(24, 24, 28),
            Surface = Color3.fromRGB(34, 35, 41),
            Button = Color3.fromRGB(45, 46, 54),
            Text = Color3.fromRGB(242, 243, 245),
            MutedText = Color3.fromRGB(168, 172, 182),
            Border = Color3.fromRGB(62, 64, 74),
            Icon = Color3.fromRGB(242, 243, 245),
            Accent = Color3.fromRGB(115, 130, 246),
            AccentText = Color3.fromRGB(255, 255, 255),
            SelectionBorder = Color3.fromRGB(242, 243, 245),
            DropdownBg = Color3.fromRGB(32, 33, 39),
            Track = Color3.fromRGB(54, 56, 66),
        },
        Light = {
            Background = Color3.fromRGB(240, 241, 244),
            Surface = Color3.fromRGB(250, 250, 252),
            Button = Color3.fromRGB(226, 228, 234),
            Text = Color3.fromRGB(20, 22, 26),
            MutedText = Color3.fromRGB(92, 96, 106),
            Border = Color3.fromRGB(196, 199, 208),
            Icon = Color3.fromRGB(24, 26, 30),
            Accent = Color3.fromRGB(79, 70, 229),
            AccentText = Color3.fromRGB(255, 255, 255),
            SelectionBorder = Color3.fromRGB(24, 26, 30),
            DropdownBg = Color3.fromRGB(252, 252, 254),
            Track = Color3.fromRGB(206, 209, 218),
        },
    },
    {
        Name = "Nebula Drift",
        DarkSwatch = Color3.fromRGB(118, 56, 214),
        LightSwatch = Color3.fromRGB(206, 184, 252),
        Dark = {
            Background = Color3.fromRGB(23, 20, 34),
            Surface = Color3.fromRGB(33, 29, 48),
            Button = Color3.fromRGB(46, 40, 66),
            Text = Color3.fromRGB(243, 240, 252),
            MutedText = Color3.fromRGB(174, 166, 198),
            Border = Color3.fromRGB(74, 62, 106),
            Icon = Color3.fromRGB(243, 240, 252),
            Accent = Color3.fromRGB(146, 92, 246),
            AccentText = Color3.fromRGB(255, 255, 255),
            SelectionBorder = Color3.fromRGB(224, 210, 255),
            DropdownBg = Color3.fromRGB(30, 26, 44),
            Track = Color3.fromRGB(58, 50, 84),
        },
        Light = {
            Background = Color3.fromRGB(242, 239, 250),
            Surface = Color3.fromRGB(251, 250, 255),
            Button = Color3.fromRGB(230, 224, 245),
            Text = Color3.fromRGB(26, 20, 40),
            MutedText = Color3.fromRGB(96, 88, 118),
            Border = Color3.fromRGB(198, 188, 224),
            Icon = Color3.fromRGB(32, 24, 48),
            Accent = Color3.fromRGB(118, 56, 214),
            AccentText = Color3.fromRGB(255, 255, 255),
            SelectionBorder = Color3.fromRGB(92, 42, 178),
            DropdownBg = Color3.fromRGB(253, 252, 255),
            Track = Color3.fromRGB(214, 206, 236),
        },
    },
    {
        Name = "Nitro Frost",
        DarkSwatch = Color3.fromRGB(22, 128, 196),
        LightSwatch = Color3.fromRGB(164, 224, 250),
        Dark = {
            Background = Color3.fromRGB(14, 26, 38),
            Surface = Color3.fromRGB(21, 38, 54),
            Button = Color3.fromRGB(30, 52, 74),
            Text = Color3.fromRGB(236, 246, 254),
            MutedText = Color3.fromRGB(156, 184, 206),
            Border = Color3.fromRGB(48, 78, 108),
            Icon = Color3.fromRGB(236, 246, 254),
            Accent = Color3.fromRGB(56, 178, 248),
            AccentText = Color3.fromRGB(12, 22, 34),
            SelectionBorder = Color3.fromRGB(210, 238, 255),
            DropdownBg = Color3.fromRGB(19, 34, 48),
            Track = Color3.fromRGB(38, 66, 92),
        },
        Light = {
            Background = Color3.fromRGB(236, 245, 252),
            Surface = Color3.fromRGB(249, 253, 255),
            Button = Color3.fromRGB(218, 234, 246),
            Text = Color3.fromRGB(16, 30, 44),
            MutedText = Color3.fromRGB(82, 106, 126),
            Border = Color3.fromRGB(182, 208, 228),
            Icon = Color3.fromRGB(20, 36, 52),
            Accent = Color3.fromRGB(18, 122, 192),
            AccentText = Color3.fromRGB(255, 255, 255),
            SelectionBorder = Color3.fromRGB(18, 112, 178),
            DropdownBg = Color3.fromRGB(251, 254, 255),
            Track = Color3.fromRGB(198, 220, 238),
        },
    },
    {
        Name = "Circuit Rush",
        DarkSwatch = Color3.fromRGB(18, 146, 98),
        LightSwatch = Color3.fromRGB(168, 234, 194),
        Dark = {
            Background = Color3.fromRGB(16, 28, 24),
            Surface = Color3.fromRGB(23, 40, 34),
            Button = Color3.fromRGB(32, 54, 46),
            Text = Color3.fromRGB(236, 248, 242),
            MutedText = Color3.fromRGB(158, 188, 174),
            Border = Color3.fromRGB(48, 82, 68),
            Icon = Color3.fromRGB(236, 248, 242),
            Accent = Color3.fromRGB(44, 196, 134),
            AccentText = Color3.fromRGB(12, 26, 20),
            SelectionBorder = Color3.fromRGB(206, 246, 226),
            DropdownBg = Color3.fromRGB(21, 36, 31),
            Track = Color3.fromRGB(40, 68, 56),
        },
        Light = {
            Background = Color3.fromRGB(237, 247, 242),
            Surface = Color3.fromRGB(249, 254, 251),
            Button = Color3.fromRGB(218, 238, 228),
            Text = Color3.fromRGB(16, 34, 26),
            MutedText = Color3.fromRGB(82, 112, 98),
            Border = Color3.fromRGB(182, 212, 196),
            Icon = Color3.fromRGB(20, 40, 30),
            Accent = Color3.fromRGB(18, 142, 94),
            AccentText = Color3.fromRGB(255, 255, 255),
            SelectionBorder = Color3.fromRGB(18, 130, 86),
            DropdownBg = Color3.fromRGB(251, 255, 253),
            Track = Color3.fromRGB(198, 224, 210),
        },
    },
    {
        Name = "Kinetic Energy",
        DarkSwatch = Color3.fromRGB(118, 148, 22),
        LightSwatch = Color3.fromRGB(210, 236, 152),
        Dark = {
            Background = Color3.fromRGB(26, 29, 16),
            Surface = Color3.fromRGB(36, 40, 22),
            Button = Color3.fromRGB(48, 54, 30),
            Text = Color3.fromRGB(244, 247, 234),
            MutedText = Color3.fromRGB(178, 186, 154),
            Border = Color3.fromRGB(72, 80, 44),
            Icon = Color3.fromRGB(244, 247, 234),
            Accent = Color3.fromRGB(154, 196, 38),
            AccentText = Color3.fromRGB(20, 24, 12),
            SelectionBorder = Color3.fromRGB(232, 244, 192),
            DropdownBg = Color3.fromRGB(33, 37, 20),
            Track = Color3.fromRGB(60, 68, 38),
        },
        Light = {
            Background = Color3.fromRGB(244, 247, 236),
            Surface = Color3.fromRGB(252, 254, 248),
            Button = Color3.fromRGB(230, 236, 214),
            Text = Color3.fromRGB(28, 32, 16),
            MutedText = Color3.fromRGB(98, 106, 78),
            Border = Color3.fromRGB(198, 208, 174),
            Icon = Color3.fromRGB(32, 38, 18),
            Accent = Color3.fromRGB(108, 138, 18),
            AccentText = Color3.fromRGB(255, 255, 255),
            SelectionBorder = Color3.fromRGB(98, 126, 16),
            DropdownBg = Color3.fromRGB(253, 255, 250),
            Track = Color3.fromRGB(214, 222, 194),
        },
    },
    {
        Name = "Inferno Blast",
        DarkSwatch = Color3.fromRGB(186, 42, 42),
        LightSwatch = Color3.fromRGB(252, 194, 188),
        Dark = {
            Background = Color3.fromRGB(32, 18, 20),
            Surface = Color3.fromRGB(44, 25, 28),
            Button = Color3.fromRGB(60, 34, 38),
            Text = Color3.fromRGB(250, 238, 240),
            MutedText = Color3.fromRGB(196, 164, 168),
            Border = Color3.fromRGB(92, 52, 58),
            Icon = Color3.fromRGB(250, 238, 240),
            Accent = Color3.fromRGB(234, 76, 76),
            AccentText = Color3.fromRGB(255, 255, 255),
            SelectionBorder = Color3.fromRGB(255, 212, 214),
            DropdownBg = Color3.fromRGB(40, 23, 26),
            Track = Color3.fromRGB(76, 42, 48),
        },
        Light = {
            Background = Color3.fromRGB(250, 240, 240),
            Surface = Color3.fromRGB(255, 250, 250),
            Button = Color3.fromRGB(242, 222, 222),
            Text = Color3.fromRGB(38, 18, 20),
            MutedText = Color3.fromRGB(118, 86, 90),
            Border = Color3.fromRGB(220, 188, 190),
            Icon = Color3.fromRGB(44, 20, 22),
            Accent = Color3.fromRGB(188, 42, 46),
            AccentText = Color3.fromRGB(255, 255, 255),
            SelectionBorder = Color3.fromRGB(172, 36, 40),
            DropdownBg = Color3.fromRGB(255, 252, 252),
            Track = Color3.fromRGB(232, 206, 208),
        },
    },
    {
        Name = "Hyper Plum",
        DarkSwatch = Color3.fromRGB(184, 38, 114),
        LightSwatch = Color3.fromRGB(248, 192, 220),
        Dark = {
            Background = Color3.fromRGB(31, 18, 27),
            Surface = Color3.fromRGB(44, 25, 38),
            Button = Color3.fromRGB(58, 34, 50),
            Text = Color3.fromRGB(250, 238, 246),
            MutedText = Color3.fromRGB(196, 164, 184),
            Border = Color3.fromRGB(88, 52, 76),
            Icon = Color3.fromRGB(250, 238, 246),
            Accent = Color3.fromRGB(232, 72, 152),
            AccentText = Color3.fromRGB(255, 255, 255),
            SelectionBorder = Color3.fromRGB(255, 212, 234),
            DropdownBg = Color3.fromRGB(39, 23, 34),
            Track = Color3.fromRGB(74, 42, 64),
        },
        Light = {
            Background = Color3.fromRGB(250, 240, 246),
            Surface = Color3.fromRGB(255, 250, 253),
            Button = Color3.fromRGB(242, 222, 234),
            Text = Color3.fromRGB(38, 18, 30),
            MutedText = Color3.fromRGB(118, 86, 106),
            Border = Color3.fromRGB(220, 188, 208),
            Icon = Color3.fromRGB(44, 20, 34),
            Accent = Color3.fromRGB(184, 38, 114),
            AccentText = Color3.fromRGB(255, 255, 255),
            SelectionBorder = Color3.fromRGB(168, 32, 102),
            DropdownBg = Color3.fromRGB(255, 252, 254),
            Track = Color3.fromRGB(232, 206, 222),
        },
    },
    {
        Name = "Quantum Pulse",
        DarkSwatch = Color3.fromRGB(148, 44, 168),
        LightSwatch = Color3.fromRGB(238, 190, 248),
        Dark = {
            Background = Color3.fromRGB(28, 18, 32),
            Surface = Color3.fromRGB(40, 26, 46),
            Button = Color3.fromRGB(54, 36, 62),
            Text = Color3.fromRGB(248, 238, 252),
            MutedText = Color3.fromRGB(188, 164, 198),
            Border = Color3.fromRGB(82, 54, 94),
            Icon = Color3.fromRGB(248, 238, 252),
            Accent = Color3.fromRGB(196, 82, 220),
            AccentText = Color3.fromRGB(255, 255, 255),
            SelectionBorder = Color3.fromRGB(244, 212, 252),
            DropdownBg = Color3.fromRGB(36, 24, 41),
            Track = Color3.fromRGB(68, 44, 78),
        },
        Light = {
            Background = Color3.fromRGB(248, 240, 250),
            Surface = Color3.fromRGB(254, 250, 255),
            Button = Color3.fromRGB(236, 222, 242),
            Text = Color3.fromRGB(34, 18, 38),
            MutedText = Color3.fromRGB(112, 86, 118),
            Border = Color3.fromRGB(214, 188, 222),
            Icon = Color3.fromRGB(40, 20, 44),
            Accent = Color3.fromRGB(148, 44, 168),
            AccentText = Color3.fromRGB(255, 255, 255),
            SelectionBorder = Color3.fromRGB(134, 38, 152),
            DropdownBg = Color3.fromRGB(255, 252, 255),
            Track = Color3.fromRGB(224, 206, 232),
        },
    },
    {
        Name = "Cosmic Dust",
        DarkSwatch = Color3.fromRGB(112, 68, 224),
        LightSwatch = Color3.fromRGB(194, 182, 252),
        Dark = {
            Background = Color3.fromRGB(21, 22, 36),
            Surface = Color3.fromRGB(30, 32, 50),
            Button = Color3.fromRGB(42, 44, 68),
            Text = Color3.fromRGB(240, 242, 254),
            MutedText = Color3.fromRGB(164, 170, 204),
            Border = Color3.fromRGB(64, 68, 104),
            Icon = Color3.fromRGB(240, 242, 254),
            Accent = Color3.fromRGB(132, 96, 248),
            AccentText = Color3.fromRGB(255, 255, 255),
            SelectionBorder = Color3.fromRGB(218, 214, 255),
            DropdownBg = Color3.fromRGB(27, 29, 45),
            Track = Color3.fromRGB(54, 58, 88),
        },
        Light = {
            Background = Color3.fromRGB(240, 241, 252),
            Surface = Color3.fromRGB(250, 251, 255),
            Button = Color3.fromRGB(224, 226, 246),
            Text = Color3.fromRGB(20, 22, 40),
            MutedText = Color3.fromRGB(88, 92, 124),
            Border = Color3.fromRGB(190, 194, 226),
            Icon = Color3.fromRGB(24, 26, 48),
            Accent = Color3.fromRGB(102, 62, 216),
            AccentText = Color3.fromRGB(255, 255, 255),
            SelectionBorder = Color3.fromRGB(88, 52, 192),
            DropdownBg = Color3.fromRGB(252, 253, 255),
            Track = Color3.fromRGB(208, 212, 238),
        },
    },
}

local COLOR_THEME_MAP = {}
for _, item in ipairs(COLOR_THEMES) do
    COLOR_THEME_MAP[item.Name] = item
end

local KNOWN_TAB_NAMES = {
    "GameSettingsTab",
    "SettingsTab",
    "PlayersTab",
    "CapturesTab",
    "ReportAbuseTab",
    "RecordTab",
    "Settings",
    "People",
}

local function safeIsFolder(path)
    if type(isfolder) ~= "function" then return false end
    local ok, res = pcall(isfolder, path)
    return ok and res == true
end

local function safeMakeFolder(path)
    if type(makefolder) ~= "function" then return false end
    if safeIsFolder(path) then return true end
    local ok = pcall(makefolder, path)
    return ok
end

local function safeIsFile(path)
    if type(isfile) ~= "function" then return false end
    local ok, res = pcall(isfile, path)
    return ok and res == true
end

local function safeReadFile(path)
    if type(readfile) ~= "function" then return nil end
    if not safeIsFile(path) then return nil end
    local ok, res = pcall(readfile, path)
    if ok and type(res) == "string" then return res end
    return nil
end

local function safeWriteFile(path, content)
    if type(writefile) ~= "function" then return false end
    safeMakeFolder(FOLDER_NAME)
    safeMakeFolder(PLACES_FOLDER)
    local ok = pcall(writefile, path, content)
    return ok
end

local function copyToClipboard(text)
    local clipFn = (type(setclipboard) == "function" and setclipboard)
        or (type(toclipboard) == "function" and toclipboard)
        or (type(syn) == "table" and type(syn.write_clipboard) == "function" and syn.write_clipboard)
    if clipFn then
        local ok = pcall(clipFn, tostring(text))
        return ok
    end
    return false
end

local function isValidMode(value)
    return value == "System" or value == "Dark" or value == "Light"
end

local function isValidHopFilter(value)
    for _, f in ipairs(HOP_FILTER_ORDER) do
        if f == value then return true end
    end
    return false
end

local function isValidNoRenderMode(value)
    for _, m in ipairs(NO_RENDER_MODES) do
        if m == value then return true end
    end
    return false
end

local function sanitizeFPSCap(value)
    if type(value) ~= "number" or value ~= value or math.abs(value) == math.huge then
        return FPS_DEFAULT
    end
    if value < FPS_MIN then
        return FPS_DEFAULT
    end
    return math.clamp(math.floor(value + 0.5), FPS_MIN, FPS_MAX)
end

local function sanitizeFOV(value)
    if type(value) ~= "number" or value ~= value or math.abs(value) == math.huge then
        return FOV_DEFAULT
    end
    if value < FOV_INPUT_MIN then
        return FOV_DEFAULT
    end
    return math.clamp(math.floor(value + 0.5), FOV_INPUT_MIN, FOV_INPUT_MAX)
end

local function sanitizeAspectRatio(value)
    if type(value) ~= "number" or value ~= value or math.abs(value) == math.huge then
        return ASPECT_DEFAULT
    end
    if value < ASPECT_INPUT_MIN then
        return ASPECT_DEFAULT
    end
    return math.clamp(math.floor(value * 100 + 0.5) / 100, ASPECT_INPUT_MIN, ASPECT_INPUT_MAX)
end

local config
local destroyed = false
local isApplyingTheme = false
local connections = {}
local weakMeta = { __mode = "k" }
local originalColors = setmetatable({}, weakMeta)
local watchedThemeObjects = setmetatable({}, weakMeta)
local boundContainers = setmetatable({}, weakMeta)
local trackedTopbarObjects = setmetatable({}, weakMeta)
local trackedRobloxGuiObjects = setmetatable({}, weakMeta)
local customControlledObjects = setmetatable({}, weakMeta)
local customRoleMap = setmetatable({}, weakMeta)
local iconTintParts = setmetatable({}, weakMeta)
local uiAnchors = {}
local themeWatchers = {}
local originalTabLayouts = {}
local originalGridCellSize = nil
local gridLayoutRef = nil
local listLayoutRef = nil
local originalSortOrder = nil
local vantaTab = nil
local vantaTitleLabel = nil
local vantaPage = nil
local applyTheme = nil
local restoreNativePage = nil
local refreshCustomUIState
local setNoRenderMode

local ui = { Refresh = {} }
local V = {}

local activeSliderDrag = nil
local lastSliderDragTick = 0

local function resolveSystemTheme()
    local ok, result = pcall(function()
        local themeService = game:GetService("SystemThemeService")
        if themeService and type(themeService.GetSystemTheme) == "function" then
            return themeService:GetSystemTheme()
        end
        return nil
    end)

    if ok and result ~= nil then
        local lowered = tostring(result):lower()
        if lowered:find("light") then
            return "Light"
        elseif lowered:find("dark") then
            return "Dark"
        end
    end

    return "Dark"
end

local function getActivePalette()
    local resolvedMode = config.Theme
    if resolvedMode == "System" then
        resolvedMode = resolveSystemTheme()
    end
    if resolvedMode ~= "Light" then
        resolvedMode = "Dark"
    end
    local themeDef = COLOR_THEME_MAP[config.ColorTheme] or COLOR_THEMES[1]
    return themeDef[resolvedMode] or COLOR_THEMES[1].Dark, resolvedMode
end

local function isNearWhite(c)
    return c.R >= 0.7 and c.G >= 0.7 and c.B >= 0.7
end

local function isNeutralColor(c)
    local maxC = math.max(c.R, c.G, c.B)
    local minC = math.min(c.R, c.G, c.B)
    return (maxC - minC) <= 0.16
end

local function isDarkNeutral(c)
    return isNeutralColor(c) and c.R <= 0.42 and c.G <= 0.42 and c.B <= 0.42
end

local function isAvatarOrViewport(obj)
    if obj:IsA("ViewportFrame") or obj:FindFirstAncestorWhichIsA("ViewportFrame") then
        return true
    end
    if obj:IsA("ImageLabel") or obj:IsA("ImageButton") then
        local lowered = tostring(obj.Image):lower()
        if lowered:find("rbxthumb://") ~= nil or lowered:find("avatar") ~= nil then
            return true
        end
    end
    return false
end

local function isBadgeOrStatus(obj)
    local current = obj
    while current do
        local name = current.Name:lower()
        if name:find("badge") or name:find("notification") or name:find("notice") or (name:find("mic") and name:find("level")) then
            return true
        end
        current = current.Parent
    end
    return false
end

local function snapshotOriginalColors(obj)
    if originalColors[obj] ~= nil then return end
    local entry = {}
    local hasData = false

    if obj:IsA("Frame") or obj:IsA("ScrollingFrame") or obj:IsA("CanvasGroup") then
        entry.BackgroundColor3 = obj.BackgroundColor3
        hasData = true
    end
    if obj:IsA("TextLabel") or obj:IsA("TextButton") or obj:IsA("TextBox") then
        entry.TextColor3 = obj.TextColor3
        entry.BackgroundColor3 = obj.BackgroundColor3
        hasData = true
    end
    if obj:IsA("ImageLabel") or obj:IsA("ImageButton") then
        entry.BackgroundColor3 = obj.BackgroundColor3
        entry.ImageColor3 = obj.ImageColor3
        hasData = true
    end
    if obj:IsA("ScrollingFrame") then
        entry.ScrollBarImageColor3 = obj.ScrollBarImageColor3
    end
    if obj:IsA("UIStroke") then
        entry.Color = obj.Color
        hasData = true
    end
    if hasData then
        originalColors[obj] = entry
    end
end

local appliedColors = setmetatable({}, { __mode = "k" })
local function disconnectAll(list)
    for _, conn in ipairs(list) do
        pcall(function() conn:Disconnect() end)
    end
    table.clear(list)
end

local function trackConnection(conn, bucket)
    if conn then
        table.insert(bucket or connections, conn)
    end
    return conn
end

local function own(obj, role)
    uiAnchors[obj] = true
    customControlledObjects[obj] = true
    if role then
        customRoleMap[obj] = role
    end
    return obj
end

local function make(className, props, parent, role)
    local obj = Instance.new(className)
    if obj:IsA("GuiObject") then
        obj.BorderSizePixel = 0
    end
    for key, value in pairs(props) do
        obj[key] = value
    end
    own(obj, role)
    obj.Parent = parent
    return obj
end

local function corner(parent, radius)
    return make("UICorner", { CornerRadius = radius or UDim.new(0, 8) }, parent)
end

local function stroke(parent, role)
    return make("UIStroke", { Thickness = 1, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, parent, role)
end

local function addFeedback(button, bucket)
    local hovering = false
    local function animate(level)
        if destroyed or not button.Parent then return end
        local goal
        if button.BackgroundTransparency < 0.99 then
            goal = { BackgroundTransparency = level * 0.3 }
        else
            goal = { TextTransparency = level * 0.4 }
        end
        TweenService:Create(button, TweenInfo.new(0.12, Enum.EasingStyle.Quad), goal):Play()
    end
    trackConnection(button.MouseEnter:Connect(function()
        hovering = true
        animate(0.5)
    end), bucket)
    trackConnection(button.MouseLeave:Connect(function()
        hovering = false
        animate(0)
    end), bucket)
    trackConnection(button.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            animate(1)
        end
    end), bucket)
    trackConnection(button.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            animate(hovering and 0.5 or 0)
        end
    end), bucket)
end

local function readJson(path)
    local raw = safeReadFile(path)
    if not raw then return nil end
    local ok, decoded = pcall(function() return HttpService:JSONDecode(raw) end)
    if ok and type(decoded) == "table" then return decoded end
    return nil
end

local function writeJson(path, data)
    local ok, encoded = pcall(function() return HttpService:JSONEncode(data) end)
    if ok then
        safeWriteFile(path, encoded)
    end
end

local function deepCopy(value)
    if type(value) ~= "table" then return value end
    local copy = {}
    for key, item in pairs(value) do
        copy[key] = deepCopy(item)
    end
    return copy
end

local function mergeKnown(target, source)
    if not source then return target end
    for key in pairs(DEFAULT_CONFIG) do
        if source[key] ~= nil then
            target[key] = deepCopy(source[key])
        end
    end
    return target
end

local RANGES = {
    CrossLength = { 2, 40 }, CrossThickness = { 1, 10 }, CrossGap = { 0, 30 }, CrossDot = { 1, 16 }, CrossImageSize = { 8, 128 },
    CursorSize = { 8, 64 }, HudScale = { 60, 160 }, HudTransparency = { 0, 90 }, MenuScale = { 80, 120 },
    BackgroundFPS = { 5, 60 },
}

local function sanitizeConfig(cfg)
    for key, default in pairs(DEFAULT_CONFIG) do
        if type(cfg[key]) ~= type(default) then cfg[key] = deepCopy(default) end
    end
    for key, range in pairs(RANGES) do
        cfg[key] = math.clamp(cfg[key], range[1], range[2])
    end
    if not isValidMode(cfg.Theme) then cfg.Theme = DEFAULT_CONFIG.Theme end
    if not COLOR_THEME_MAP[cfg.ColorTheme] then cfg.ColorTheme = DEFAULT_CONFIG.ColorTheme end
    if not isValidNoRenderMode(cfg.NoRenderMode) then cfg.NoRenderMode = DEFAULT_CONFIG.NoRenderMode end
    if not isValidHopFilter(cfg.ServerHopFilter) then cfg.ServerHopFilter = DEFAULT_CONFIG.ServerHopFilter end
    cfg.FPSCap = sanitizeFPSCap(cfg.FPSCap)
    cfg.FOV = sanitizeFOV(cfg.FOV)
    cfg.AspectRatio = sanitizeAspectRatio(cfg.AspectRatio)
    cfg.AspectPercent = math.floor(cfg.AspectRatio * 100 + 0.5)
    cfg.HudEdit = false
    local binds = {}
    for _, bind in ipairs(cfg.Binds) do
        if type(bind) == "table" and type(bind.action) == "string" and type(bind.id) == "number" then
            bind.x = math.clamp(tonumber(bind.x) or 0.5, 0, 0.95)
            bind.y = math.clamp(tonumber(bind.y) or 0.5, 0, 0.95)
            bind.size = math.clamp(tonumber(bind.size) or 56, 36, 110)
            bind.value = tostring(bind.value or "")
            bind.key = tostring(bind.key or "None")
            table.insert(binds, bind)
        end
    end
    cfg.Binds = binds
    return cfg
end

local function migrate(cfg, stored)
    if not stored or stored.PerfShadows ~= nil then return end
    local old = stored.PerformancePreset
    if old == true then old = "Medium" elseif old == "Light" then old = "Low" end
    if type(old) == "string" then V.presetFlags(cfg, old) end
end

local function loadConfig()
    local stored = readJson(CONFIG_PATH)
    local cfg = mergeKnown(deepCopy(DEFAULT_CONFIG), stored)
    migrate(cfg, stored)
    if cfg.PerGameConfig == true then
        local place = readJson(PLACE_PATH)
        mergeKnown(cfg, place)
        migrate(cfg, place)
        cfg.PerGameConfig = true
    end
    sanitizeConfig(cfg)
    if not stored then
        writeJson(CONFIG_PATH, cfg)
    end
    return cfg
end

local function saveConfig()
    local data = V.persisted()
    if data.PerGameConfig then
        local shared = sanitizeConfig(mergeKnown(deepCopy(DEFAULT_CONFIG), readJson(CONFIG_PATH) or data))
        shared.PerGameConfig = true
        shared.AutoExec = data.AutoExec
        writeJson(CONFIG_PATH, shared)
        data.PerGameConfig = nil
        writeJson(PLACE_PATH, data)
    else
        writeJson(CONFIG_PATH, data)
    end
end


local fpsState = { Modified = false, Original = nil }
if type(getfpscap) == "function" then
    local ok, value = pcall(getfpscap)
    if ok and type(value) == "number" then fpsState.Original = value end
end

local function callFPSCap(value)
    local fn = (type(setfpscap) == "function" and setfpscap)
        or (type(set_fps_cap) == "function" and set_fps_cap)
    if fn then pcall(fn, value) end
end

local function applyFPSCap()
    if config.FPSCap >= FPS_MIN then
        fpsState.Modified = true
        callFPSCap(config.FPSCap)
    elseif fpsState.Modified then
        callFPSCap(0)
    end
end

local antiAfk = { Token = 0, Connection = nil, Disabled = {} }

local function setAntiAFKEnabled(enabled)
    antiAfk.Token = antiAfk.Token + 1
    local token = antiAfk.Token
    if antiAfk.Connection then
        pcall(function() antiAfk.Connection:Disconnect() end)
        antiAfk.Connection = nil
    end
    for _, conn in ipairs(antiAfk.Disabled) do
        pcall(function() conn:Enable() end)
    end
    table.clear(antiAfk.Disabled)
    if not enabled then return end

    task.spawn(function()
        while not Players.LocalPlayer do
            if destroyed or token ~= antiAfk.Token then return end
            task.wait(0.1)
        end
        if destroyed or token ~= antiAfk.Token then return end
        local idled = Players.LocalPlayer.Idled
        if type(getconnections) == "function" then
            local ok, list = pcall(getconnections, idled)
            if ok and type(list) == "table" then
                for _, conn in ipairs(list) do
                    if pcall(function() conn:Disable() end) then
                        table.insert(antiAfk.Disabled, conn)
                    end
                end
            end
        end
        if #antiAfk.Disabled == 0 then
            antiAfk.Connection = idled:Connect(function()
                pcall(function()
                    VirtualUser:CaptureController()
                    VirtualUser:ClickButton2(Vector2.new(0, 0))
                end)
            end)
        end
    end)
end

local fov = { Originals = {}, CameraConn = nil, CurrentConn = nil, RenderConn = nil, Setting = false }

local function enforceCameraFOV()
    local cam = Workspace.CurrentCamera
    local goal = config.FOV
    if destroyed or fov.Setting or not cam or goal < FOV_INPUT_MIN then return end
    if fov.Originals[cam] == nil then
        fov.Originals[cam] = cam.FieldOfView
    end
    if math.abs(cam.FieldOfView - goal) > 0.001 then
        fov.Setting = true
        pcall(function() cam.FieldOfView = goal end)
        fov.Setting = false
    end
end

local function stopFOVLock()
    for _, key in ipairs({ "CameraConn", "CurrentConn", "RenderConn" }) do
        if fov[key] then
            fov[key]:Disconnect()
            fov[key] = nil
        end
    end
    for cam, value in pairs(fov.Originals) do
        pcall(function() cam.FieldOfView = value end)
    end
    table.clear(fov.Originals)
end

local function bindCameraFOVSignal()
    if fov.CameraConn then
        fov.CameraConn:Disconnect()
        fov.CameraConn = nil
    end
    local cam = Workspace.CurrentCamera
    if not cam then return end
    enforceCameraFOV()
    fov.CameraConn = cam:GetPropertyChangedSignal("FieldOfView"):Connect(enforceCameraFOV)
end

local function updateFOVLock()
    if destroyed then return end
    if config.FOV < FOV_INPUT_MIN then
        stopFOVLock()
        return
    end
    bindCameraFOVSignal()
    if not fov.CurrentConn then
        fov.CurrentConn = Workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(bindCameraFOVSignal)
    end
    if not fov.RenderConn then
        fov.RenderConn = RunService.RenderStepped:Connect(enforceCameraFOV)
    end
end

local aspect = { Bound = false, Cameras = {} }

local function scaleCameraY(cam, targetLength)
    local cf = cam.CFrame
    local length = cf.YVector.Magnitude
    if length < 0.0001 or math.abs(length - targetLength) < 0.0001 then return end
    cam.CFrame = cf * CFrame.new(0, 0, 0, 1, 0, 0, 0, targetLength / length, 0, 0, 0, 1)
end

local function unbindAspectRatio()
    if aspect.Bound then
        aspect.Bound = false
        pcall(function() RunService:UnbindFromRenderStep("VantaAspectRatio") end)
    end
    for cam in pairs(aspect.Cameras) do
        pcall(scaleCameraY, cam, 1)
    end
    table.clear(aspect.Cameras)
end

local function updateAspectRatioLock()
    if destroyed then return end
    if config.AspectRatio < ASPECT_INPUT_MIN then
        unbindAspectRatio()
        return
    end
    if aspect.Bound then return end
    aspect.Bound = true
    pcall(function() RunService:UnbindFromRenderStep("VantaAspectRatio") end)
    RunService:BindToRenderStep("VantaAspectRatio", Enum.RenderPriority.Camera.Value + 1, function()
        local cam = Workspace.CurrentCamera
        if destroyed or not cam or config.AspectRatio < ASPECT_INPUT_MIN then return end
        aspect.Cameras[cam] = true
        scaleCameraY(cam, config.AspectRatio)
    end)
end

local function isAnyClass(obj, classes)
    for _, className in ipairs(classes) do
        if obj:IsA(className) then return true end
    end
    return false
end

local noRender = { Token = 0, Overlay = nil, Exit = nil, Connections = {}, Hidden = {}, RenderingOff = false }

local function set3dRendering(enabled)
    if enabled and not noRender.RenderingOff then return end
    if pcall(function() RunService:Set3dRenderingEnabled(enabled) end) then
        noRender.RenderingOff = not enabled
    end
end

local function createScreenGui(name, order)
    local gui = Instance.new("ScreenGui")
    gui.Name = name
    gui.IgnoreGuiInset = true
    gui.ResetOnSpawn = false
    gui.DisplayOrder = order
    gui.Parent = CoreGui
    return gui
end

local function styleExitButton()
    local exit = noRender.Exit
    if not exit then return end
    local palette = getActivePalette()
    exit.Button.BackgroundColor3 = palette.Surface
    exit.Button.TextColor3 = palette.Text
    exit.Stroke.Color = palette.Accent
end

local function getNoRenderOverlay()
    if not (noRender.Overlay and noRender.Overlay.Gui and noRender.Overlay.Gui.Parent) then
        local gui = createScreenGui("VantaNoRenderOverlay", -1)
        local frame = make("Frame", { Size = UDim2.new(1, 0, 1, 0), Visible = false }, gui)
        noRender.Overlay = { Gui = gui, Frame = frame }
    end
    return noRender.Overlay
end

local function getExitButton()
    if not (noRender.Exit and noRender.Exit.Gui.Parent) then
        local gui = createScreenGui("VantaNoRenderExit", 10)
        local button = make("TextButton", {
            AnchorPoint = Vector2.new(0.5, 0),
            Position = UDim2.new(0.5, 0, 0, 12),
            Size = UDim2.new(0, 170, 0, 34),
            Text = "Disable No Render",
            Font = Enum.Font.GothamSemibold,
            TextSize = 13,
            AutoButtonColor = false,
        }, gui)
        corner(button)
        noRender.Exit = { Gui = gui, Button = button, Stroke = stroke(button) }
        addFeedback(button)
        trackConnection(button.Activated:Connect(function()
            if V.Hidden then
                V.setHidden(false)
                return
            end
            setNoRenderMode("Off")
            saveConfig()
            refreshCustomUIState()
        end))
    end
    return noRender.Exit
end

local function hideGui(child)
    if child:IsA("ScreenGui") and child.Name ~= "RobloxGui" and child.Name ~= "TouchGui" and child.Name:sub(1, 5) ~= "Vanta" and noRender.Hidden[child] == nil then
        noRender.Hidden[child] = child.Enabled
        pcall(function() child.Enabled = false end)
    end
end

local function restoreHiddenGuis()
    for gui, enabled in pairs(noRender.Hidden) do
        pcall(function() gui.Enabled = enabled end)
    end
    table.clear(noRender.Hidden)
end

local function hideContainer(container)
    trackConnection(container.ChildAdded:Connect(hideGui), noRender.Connections)
    for _, child in ipairs(container:GetChildren()) do
        hideGui(child)
    end
end

local function applyNoRenderMode(mode)
    noRender.Token = noRender.Token + 1
    local token = noRender.Token
    disconnectAll(noRender.Connections)
    restoreHiddenGuis()

    local blank = mode == "White Screen" or mode == "Black Screen"
    if blank then
        local overlay = getNoRenderOverlay()
        overlay.Frame.BackgroundColor3 = mode == "White Screen" and Color3.new(1, 1, 1) or Color3.new(0, 0, 0)
        overlay.Frame.Visible = true
    elseif noRender.Overlay then
        noRender.Overlay.Frame.Visible = false
    end
    set3dRendering(not blank)

    if mode == "Off" then
        if noRender.Exit then noRender.Exit.Gui.Enabled = false end
        return
    end
    getExitButton().Gui.Enabled = true
    styleExitButton()

    if mode == "No UI" then
        hideContainer(CoreGui)
        task.spawn(function()
            while not Players.LocalPlayer do
                if destroyed or token ~= noRender.Token then return end
                task.wait(0.1)
            end
            local playerGui = Players.LocalPlayer:FindFirstChildOfClass("PlayerGui")
            while not playerGui do
                if destroyed or token ~= noRender.Token then return end
                task.wait(0.1)
                playerGui = Players.LocalPlayer:FindFirstChildOfClass("PlayerGui")
            end
            if destroyed or token ~= noRender.Token then return end
            hideContainer(playerGui)
        end)
    end
end

setNoRenderMode = function(mode)
    if not isValidNoRenderMode(mode) then mode = "Off" end
    config.NoRenderMode = mode
    applyNoRenderMode(mode)
end

local function getPing()
    local ok, value = pcall(function()
        return Stats.Network.ServerStatsItem["Data Ping"]:GetValue()
    end)
    if not ok or type(value) ~= "number" then
        ok, value = pcall(function()
            return Players.LocalPlayer:GetNetworkPing() * 2000
        end)
    end
    if ok and type(value) == "number" then
        return tostring(math.floor(value + 0.5)) .. " ms"
    end
    return "N/A"
end

local function getUptime()
    local total = math.floor(Workspace.DistributedGameTime)
    return string.format("%02d:%02d:%02d", math.floor(total / 3600), math.floor(total / 60) % 60, total % 60)
end

local function getPlayerCount()
    return tostring(#Players:GetPlayers()) .. "/" .. tostring(Players.MaxPlayers)
end

local serverCache = {}
local rateLimitedUntil = 0

local function httpFetch(url)
    local reqFunc = (type(request) == "function" and request)
        or (type(http_request) == "function" and http_request)
        or (type(syn) == "table" and type(syn.request) == "function" and syn.request)
        or (type(http) == "table" and type(http.request) == "function" and http.request)
    if reqFunc then
        local ok, res = pcall(reqFunc, { Url = url, Method = "GET" })
        if ok and type(res) == "table" then
            local status = tonumber(res.StatusCode) or tonumber(res.Status)
            if status == 429 then return nil, 429 end
            if type(res.Body) == "string" and #res.Body > 0 and (not status or status < 400) then
                return res.Body, status
            end
        end
    end
    local ok, body = pcall(function() return game:HttpGet(url) end)
    if ok and type(body) == "string" and #body > 0 then return body, 200 end
    if not ok and tostring(body):find("429") then return nil, 429 end
    return nil, nil
end

local function fetchServerList(sortOrder)
    local cached = serverCache[sortOrder]
    if cached and os.clock() - cached.Time < 20 then return cached.List end
    if os.clock() < rateLimitedUntil then
        return cached and cached.List, "Rate Limited"
    end

    local list, cursor, failure, succeeded = {}, nil, nil, false
    for page = 1, 5 do
        local url = "https://games.roblox.com/v1/games/" .. tostring(game.PlaceId) .. "/servers/Public?sortOrder=" .. sortOrder .. "&limit=100"
        if cursor then
            url = url .. "&cursor=" .. HttpService:UrlEncode(cursor)
        end
        local body, status = httpFetch(url)
        if status == 429 then
            rateLimitedUntil = os.clock() + 10
            failure = "Rate Limited"
            break
        end
        local ok, decoded = pcall(function() return HttpService:JSONDecode(body) end)
        if not ok or type(decoded) ~= "table" or type(decoded.data) ~= "table" then
            failure = "Error"
            break
        end
        succeeded = true
        for _, server in ipairs(decoded.data) do
            if type(server) == "table" and type(server.id) == "string" and server.id ~= game.JobId then
                local playing = tonumber(server.playing) or 0
                local maxPlayers = tonumber(server.maxPlayers) or 0
                if playing < maxPlayers then
                    table.insert(list, { id = server.id, playing = playing, maxPlayers = maxPlayers, ping = tonumber(server.ping) or math.huge })
                end
            end
        end
        cursor = decoded.nextPageCursor
        if type(cursor) ~= "string" or #list >= 25 or destroyed then break end
        if page < 5 then task.wait(0.35) end
    end

    if succeeded then
        serverCache[sortOrder] = { Time = os.clock(), List = list }
        return list, failure
    end
    return cached and cached.List, failure
end

local function getFilteredServers(filterName)
    local list, failure = fetchServerList(filterName == "Max Players" and "Desc" or "Asc")
    if not list then return {}, failure or "Error" end
    local result = {}
    for _, server in ipairs(list) do
        if config.MaxPing == 0 or server.ping <= config.MaxPing then
            table.insert(result, server)
        end
    end
    if filterName == "Best Ping" then
        table.sort(result, function(a, b) return a.ping < b.ping end)
    elseif filterName == "Least Players" then
        table.sort(result, function(a, b) return a.playing < b.playing end)
    elseif filterName == "Max Players" then
        table.sort(result, function(a, b) return a.playing > b.playing end)
    else
        for i = #result, 2, -1 do
            local j = math.random(1, i)
            result[i], result[j] = result[j], result[i]
        end
    end
    return result, failure
end

local pendingTeleports = {}
local lastTeleportFailure = -math.huge

local function flashButton(button, text, defaultText)
    if not button or not button.Parent then return end
    button.Text = text
    task.delay(1.5, function()
        if not destroyed and button.Parent and button.Text == text then
            button.Text = defaultText
        end
    end)
end

local function finishTeleport(key, message)
    local pending = pendingTeleports[key]
    if not pending then return end
    pendingTeleports[key] = nil
    flashButton(pending.Button, message, pending.Default)
end

local function runTeleport(key, button, defaultText, busyText, action)
    if pendingTeleports[key] then return end
    local pending = { Button = button, Default = defaultText }
    pendingTeleports[key] = pending
    button.Text = busyText
    task.spawn(function()
        local ok, result = pcall(action)
        if destroyed or pendingTeleports[key] ~= pending then return end
        if not ok or result then
            finishTeleport(key, ok and result or "Failed")
            return
        end
        task.delay(20, function()
            if pendingTeleports[key] == pending then
                finishTeleport(key, "Failed")
            end
        end)
    end)
end

local autoRejoin = { Active = false }

local function triggerAutoRejoin()
    if destroyed or not config.AutoRejoin or autoRejoin.Active then return end
    if next(pendingTeleports) ~= nil or os.clock() - lastTeleportFailure < 5 then return end
    local okType, errorType = pcall(function() return GuiService:GetErrorType() end)
    if okType and tostring(errorType):find("Teleport") then return end
    autoRejoin.Active = true
    task.spawn(function()
        for attempt = 1, 10 do
            task.wait(attempt == 1 and 2 or math.min(attempt * 5, 30))
            if destroyed or not config.AutoRejoin then break end
            local ok = false
            if attempt <= 2 and #game.JobId > 0 then
                ok = pcall(function()
                    TeleportService:TeleportToPlaceInstance(game.PlaceId, game.JobId, Players.LocalPlayer)
                end)
            end
            if not ok then
                pcall(function() TeleportService:Teleport(game.PlaceId, Players.LocalPlayer) end)
            end
        end
        autoRejoin.Active = false
    end)
end

local function startTeleportMonitoring()
    trackConnection(TeleportService.TeleportInitFailed:Connect(function(player)
        if player ~= Players.LocalPlayer then return end
        lastTeleportFailure = os.clock()
        for key in pairs(pendingTeleports) do
            finishTeleport(key, "Failed")
        end
    end))
    trackConnection(GuiService.ErrorMessageChanged:Connect(function()
        local ok, message = pcall(function() return GuiService:GetErrorMessage() end)
        if ok and type(message) == "string" and #message > 0 then
            triggerAutoRejoin()
        end
    end))
    local hooked = false
    local function hookPrompt(promptGui)
        task.spawn(function()
            local overlay = promptGui:WaitForChild("promptOverlay", 30)
            if destroyed or hooked or not overlay then return end
            hooked = true
            trackConnection(overlay.ChildAdded:Connect(function(child)
                if child.Name == "ErrorPrompt" then
                    triggerAutoRejoin()
                end
            end))
        end)
    end
    local existing = CoreGui:FindFirstChild("RobloxPromptGui")
    if existing then hookPrompt(existing) end
    trackConnection(CoreGui.ChildAdded:Connect(function(child)
        if child.Name == "RobloxPromptGui" then hookPrompt(child) end
    end))
end
do
local PERF_FLAGS = { "PerfShadows", "PerfLighting", "PerfEffects", "PerfParticles", "PerfExplosions", "PerfLights", "PerfWater", "PerfGrass", "PerfMaterials", "PerfTextures", "PerfClothing", "PerfAccessories", "PerfQuality" }
local PRESETS = {
    Off = 0,
    Low = 3,
    Medium = 7,
    Potato = 13,
}
local PARTICLES = { "ParticleEmitter", "Smoke", "Fire", "Sparkles", "Trail", "Beam" }
local POSTS = { "BloomEffect", "BlurEffect", "ColorCorrectionEffect", "DepthOfFieldEffect", "SunRaysEffect" }
local perf = { Token = 0, Saved = {}, Connections = {}, Quality = nil, Busy = false, Dirty = false }
local visual = { Saved = {}, Objects = {} }

function V.presetFlags(cfg, name)
    local count = PRESETS[name]
    if not count then return end
    for index, key in ipairs(PERF_FLAGS) do
        cfg[key] = index <= count
    end
end

function V.presetName()
    if config.PerfCustom then return "Custom" end
    for _, name in ipairs({ "Off", "Low", "Medium", "Potato" }) do
        local same = true
        for index, key in ipairs(PERF_FLAGS) do
            if config[key] ~= (index <= PRESETS[name]) then same = false break end
        end
        if same then return name end
    end
    return "Custom"
end

function V.selectPreset(name)
    if name == "Custom" then
        if next(config.CustomFlags) == nil then
            for _, key in ipairs(PERF_FLAGS) do
                config.CustomFlags[key] = config[key]
            end
        end
        config.PerfCustom = true
        for _, key in ipairs(PERF_FLAGS) do
            config[key] = config.CustomFlags[key] == true
        end
    else
        config.PerfCustom = false
        V.presetFlags(config, name)
    end
    V.refreshPerf()
end

function V.saveCustom()
    for _, key in ipairs(PERF_FLAGS) do
        config.CustomFlags[key] = config[key]
    end
    V.refreshPerf()
end

local function perfSet(obj, prop, value)
    local ok, current = pcall(function() return obj[prop] end)
    if not ok or current == value then return end
    if not pcall(function() obj[prop] = value end) then return end
    local store = perf.Saved[obj]
    if not store then
        store = {}
        perf.Saved[obj] = store
    end
    if store[prop] == nil then store[prop] = current end
end

local function restoreObject(obj)
    local store = perf.Saved[obj]
    if not store then return end
    for prop, value in pairs(store) do
        pcall(function() obj[prop] = value end)
    end
    perf.Saved[obj] = nil
end

local function ownCharacter(obj)
    local character = Players.LocalPlayer and Players.LocalPlayer.Character
    return character ~= nil and obj:IsDescendantOf(character)
end

local function process(obj)
    if obj.Name:sub(1, 5) == "Vanta" then return end
    if config.PerfEffects and isAnyClass(obj, POSTS) then
        perfSet(obj, "Enabled", false)
    end
    if config.PerfParticles and isAnyClass(obj, PARTICLES) then
        perfSet(obj, "Enabled", false)
    end
    if config.PerfExplosions and obj:IsA("Explosion") then
        perfSet(obj, "Visible", false)
    end
    if config.PerfLights and obj:IsA("Light") then
        perfSet(obj, "Enabled", false)
    end
    if obj:IsA("BasePart") and not obj:IsA("Terrain") then
        if config.PerfShadows then perfSet(obj, "CastShadow", false) end
        if config.PerfMaterials then
            perfSet(obj, "Material", Enum.Material.SmoothPlastic)
            perfSet(obj, "Reflectance", 0)
        end
        if config.PerfTextures and obj:IsA("MeshPart") then perfSet(obj, "TextureID", "") end
        if config.PerfAccessories and obj.Parent and obj.Parent:IsA("Accessory") and not ownCharacter(obj) then
            perfSet(obj, "Transparency", 1)
        end
    end
    if config.PerfTextures then
        if obj:IsA("Decal") then
            perfSet(obj, "Transparency", 1)
        elseif obj:IsA("SpecialMesh") then
            perfSet(obj, "TextureId", "")
        elseif obj:IsA("SurfaceAppearance") then
            perfSet(obj, "Parent", nil)
        end
    end
    if config.PerfClothing then
        if obj:IsA("Shirt") then
            perfSet(obj, "ShirtTemplate", "")
        elseif obj:IsA("Pants") then
            perfSet(obj, "PantsTemplate", "")
        elseif obj:IsA("ShirtGraphic") then
            perfSet(obj, "Graphic", "")
        end
    end
end

local function restorePerf(yielding)
    perf.Token = perf.Token + 1
    disconnectAll(perf.Connections)
    local pending = {}
    for obj in pairs(perf.Saved) do
        table.insert(pending, obj)
    end
    for index, obj in ipairs(pending) do
        restoreObject(obj)
        if yielding and index % 800 == 0 then
            task.wait()
            if destroyed then return end
        end
    end
    if perf.Quality then
        pcall(function() settings().Rendering.QualityLevel = perf.Quality end)
        perf.Quality = nil
    end
end

local function applyPerf()
    local token = perf.Token
    local any = false
    for _, key in ipairs(PERF_FLAGS) do
        any = any or config[key]
    end
    if not any then return end
    local terrain = Workspace:FindFirstChildOfClass("Terrain")
    if config.PerfShadows then perfSet(Lighting, "GlobalShadows", false) end
    if config.PerfLighting then
        perfSet(Lighting, "EnvironmentDiffuseScale", 0)
        perfSet(Lighting, "EnvironmentSpecularScale", 0)
        if Lighting.Brightness > 1 then perfSet(Lighting, "Brightness", 1) end
    end
    if terrain and config.PerfWater then
        perfSet(terrain, "WaterWaveSize", 0)
        perfSet(terrain, "WaterWaveSpeed", 0)
        perfSet(terrain, "WaterReflectance", 0)
        perfSet(terrain, "WaterTransparency", 0)
    end
    if terrain and config.PerfGrass then perfSet(terrain, "Decoration", false) end
    if config.PerfQuality then
        pcall(function()
            local current = settings().Rendering.QualityLevel
            settings().Rendering.QualityLevel = Enum.QualityLevel.Level01
            perf.Quality = current
        end)
    end
    for _, root in ipairs({ Lighting, Workspace }) do
        trackConnection(root.DescendantAdded:Connect(function(desc)
            task.defer(function()
                if not destroyed and token == perf.Token and desc.Parent then process(desc) end
            end)
        end), perf.Connections)
        trackConnection(root.DescendantRemoving:Connect(function(desc)
            local store = perf.Saved[desc]
            if not store or store.Parent then return end
            task.defer(function()
                if token == perf.Token and desc.Parent == nil then restoreObject(desc) end
            end)
        end), perf.Connections)
    end
    task.spawn(function()
        for _, root in ipairs({ Lighting, Workspace }) do
            for index, desc in ipairs(root:GetDescendants()) do
                if destroyed or token ~= perf.Token then return end
                process(desc)
                if index % 400 == 0 then task.wait() end
            end
        end
    end)
end

local function set(obj, prop, value)
    local ok, current = pcall(function() return obj[prop] end)
    if not ok then return end
    local store = visual.Saved[obj]
    if not store then
        store = {}
        visual.Saved[obj] = store
    end
    local record = store[prop]
    if not record then
        record = { Original = current }
        store[prop] = record
    elseif current ~= record.Applied then
        record.Original = current
    end
    if current ~= value then pcall(function() obj[prop] = value end) end
    record.Applied = obj[prop]
end

local function effect(className)
    local obj = visual.Objects[className]
    if not obj or not obj.Parent then
        obj = Instance.new(className)
        obj.Name = "Vanta" .. className
        obj.Parent = Lighting
        visual.Objects[className] = obj
    end
    return obj
end

local function removeEffect(className)
    if visual.Objects[className] then
        visual.Objects[className]:Destroy()
        visual.Objects[className] = nil
    end
end

local function hideForeign(className)
    for _, child in ipairs(Lighting:GetChildren()) do
        if child:IsA(className) and child.Name:sub(1, 5) ~= "Vanta" then
            set(child, "Parent", nil)
        end
    end
end

local function restoreProperties()
    for obj, store in pairs(visual.Saved) do
        for prop, record in pairs(store) do
            pcall(function() obj[prop] = record.Original end)
        end
    end
    table.clear(visual.Saved)
end

local function restoreVisual()
    restoreProperties()
    for className in pairs(visual.Objects) do
        removeEffect(className)
    end
end

local DEFAULT_FACES = { "bk", "dn", "ft", "lf", "rt", "up" }
local SKY_PROPS = { "SkyboxBk", "SkyboxDn", "SkyboxFt", "SkyboxLf", "SkyboxRt", "SkyboxUp" }
local SKY_MOODS = {
    Sunset = { Clock = 17.7, Color = Color3.fromRGB(255, 170, 120), Decay = Color3.fromRGB(190, 90, 70), Density = 0.32, Stars = 500 },
    Night = { Clock = 0.5, Color = Color3.fromRGB(60, 75, 120), Decay = Color3.fromRGB(20, 25, 50), Density = 0.25, Stars = 5000 },
    Overcast = { Clock = 12, Color = Color3.fromRGB(175, 180, 188), Decay = Color3.fromRGB(110, 115, 125), Density = 0.45, Stars = 0 },
    Clear = { Clock = 13, Color = Color3.fromRGB(200, 215, 240), Decay = Color3.fromRGB(110, 130, 170), Density = 0.2, Stars = 3000 },
}

local function applySky()
    local choice = config.SkyPreset
    local customAir = config.AirDensity > 0 or config.AirHaze > 0 or config.AirGlare > 0
    if config.FogMode == "Game" and not SKY_MOODS[choice] and not customAir then removeEffect("Atmosphere") end
    if choice == "Game" then
        removeEffect("Sky")
        return
    end
    hideForeign("Sky")
    local sky = effect("Sky")
    local mood = SKY_MOODS[choice]
    local ids = {}
    for id in tostring(config.SkyId):gmatch("%d+") do
        table.insert(ids, "rbxassetid://" .. id)
    end
    for index, prop in ipairs(SKY_PROPS) do
        if choice == "Custom" and ids[1] then
            sky[prop] = ids[index] or ids[1]
        else
            sky[prop] = "rbxasset://textures/sky/sky512_" .. DEFAULT_FACES[index] .. ".tex"
        end
    end
    if mood then
        sky.StarCount = mood.Stars
        set(Lighting, "ClockTime", mood.Clock)
        if config.FogMode == "Game" then
            hideForeign("Atmosphere")
            local air = effect("Atmosphere")
            air.Color = mood.Color
            air.Decay = mood.Decay
            air.Density = mood.Density
            air.Haze = 1.5
        end
    end
end

local function applyVisual()
    applySky()
    if config.Exposure ~= 0 then set(Lighting, "ExposureCompensation", config.Exposure / 20) end
    if config.ShadowSoftness ~= 20 then set(Lighting, "ShadowSoftness", config.ShadowSoftness / 100) end
    if config.EnvDiffuse >= 0 then set(Lighting, "EnvironmentDiffuseScale", config.EnvDiffuse / 100) end
    if config.EnvSpecular >= 0 then set(Lighting, "EnvironmentSpecularScale", config.EnvSpecular / 100) end
    if config.ColorShift:upper() ~= "#000000" then set(Lighting, "ColorShift_Top", V.toColor(config.ColorShift)) end
    if config.FogMode == "Game" and (config.AirDensity > 0 or config.AirHaze > 0 or config.AirGlare > 0) then
        hideForeign("Atmosphere")
        local air = effect("Atmosphere")
        air.Density = config.AirDensity / 100
        air.Haze = config.AirHaze / 10
        air.Glare = config.AirGlare / 10
    end
    if config.TimeOverride then set(Lighting, "ClockTime", config.TimeValue) end
    if config.FogMode ~= "Game" then
        hideForeign("Atmosphere")
        removeEffect("Atmosphere")
        if config.FogMode == "Off" then
            set(Lighting, "FogStart", 100000)
            set(Lighting, "FogEnd", 100000)
        else
            set(Lighting, "FogStart", config.FogStart)
            set(Lighting, "FogEnd", math.max(config.FogEnd, config.FogStart + 10))
            set(Lighting, "FogColor", V.toColor(config.FogColor))
        end
    end
    if config.Fullbright then
        local level = math.floor(90 + config.FullbrightLevel * 33)
        local tone = Color3.fromRGB(level, level, level)
        set(Lighting, "Brightness", config.FullbrightLevel)
        set(Lighting, "Ambient", tone)
        set(Lighting, "OutdoorAmbient", tone)
        set(Lighting, "GlobalShadows", false)
    end
    if config.CCBrightness ~= 0 or config.CCContrast ~= 0 or config.CCSaturation ~= 0 or config.CCTint:upper() ~= "#FFFFFF" then
        local cc = effect("ColorCorrectionEffect")
        cc.Brightness = config.CCBrightness / 100
        cc.Contrast = config.CCContrast / 100
        cc.Saturation = config.CCSaturation / 100
        cc.TintColor = V.toColor(config.CCTint)
    else
        removeEffect("ColorCorrectionEffect")
    end
    if config.BloomIntensity > 0 then
        local bloom = effect("BloomEffect")
        bloom.Intensity = config.BloomIntensity / 100
        bloom.Size = config.BloomSize
        bloom.Threshold = config.BloomThreshold / 100
    else
        removeEffect("BloomEffect")
    end
    if config.SunRays > 0 then
        effect("SunRaysEffect").Intensity = config.SunRays / 100
    else
        removeEffect("SunRaysEffect")
    end
    if config.BlurSize > 0 then
        effect("BlurEffect").Size = config.BlurSize
    else
        removeEffect("BlurEffect")
    end
    if config.DepthBlur > 0 then
        local depth = effect("DepthOfFieldEffect")
        depth.FarIntensity = config.DepthBlur / 100
        depth.NearIntensity = 0
        depth.FocusDistance = config.DepthFocus
        depth.InFocusRadius = 30
    else
        removeEffect("DepthOfFieldEffect")
    end
end

function V.refreshVisual()
    restoreProperties()
    applyVisual()
end

function V.refreshPerf()
    perf.Dirty = true
    if perf.Busy then return end
    perf.Busy = true
    task.spawn(function()
        while perf.Dirty and not destroyed do
            perf.Dirty = false
            task.wait(0.15)
            local ok, err = pcall(function()
                restoreProperties()
                restorePerf(true)
                if destroyed then return end
                applyPerf()
                applyVisual()
            end)
            if not ok then warn("VantaHub performance error: " .. tostring(err)) end
        end
        perf.Busy = false
    end)
end

function V.stopWorld()
    restoreVisual()
    restorePerf()
end

task.spawn(function()
    while not destroyed do
        task.wait(1)
        if not destroyed and not perf.Busy then pcall(applyVisual) end
    end
end)
end

config = loadConfig()

do
local guis = {}
local bags = {}
local keysDown = {}
local clicks = {}
local smoothFps = 60

function V.toColor(text)
    local hex = tostring(text):match("^%s*#?(%x%x%x%x%x%x)%s*$")
    if hex then
        return Color3.fromRGB(tonumber(hex:sub(1, 2), 16), tonumber(hex:sub(3, 4), 16), tonumber(hex:sub(5, 6), 16))
    end
    local r, g, b = tostring(text):match("^%s*(%d+)[%s,]+(%d+)[%s,]+(%d+)%s*$")
    if r then
        return Color3.fromRGB(math.min(tonumber(r), 255), math.min(tonumber(g), 255), math.min(tonumber(b), 255))
    end
    return Color3.new(1, 1, 1)
end

function V.isTouch()
    return UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled
end

local imageCache = {}

function V.resolveImage(source)
    source = tostring(source):match("^%s*(.-)%s*$")
    if source == "" then return "" end
    if source:match("^%d+$") then return "rbxassetid://" .. source end
    if source:match("^rbx") then return source end
    if not source:match("^https?://") then return "" end
    if imageCache[source] then return imageCache[source] end
    local loader = (type(getcustomasset) == "function" and getcustomasset) or (type(getsynasset) == "function" and getsynasset)
    if not loader or type(writefile) ~= "function" then return "" end
    local ok, result = pcall(function()
        local data = game:HttpGet(source)
        local hash = 0
        for i = 1, #source do
            hash = (hash * 31 + source:byte(i)) % 1000000007
        end
        safeMakeFolder(FOLDER_NAME)
        local path = FOLDER_NAME .. "/img_" .. hash .. ".png"
        writefile(path, data)
        return loader(path)
    end)
    if ok and result then
        imageCache[source] = result
        return result
    end
    return ""
end

local function destroyGui(name)
    if bags[name] then
        disconnectAll(bags[name])
        bags[name] = nil
    end
    local gui = guis[name]
    if gui then
        for _, obj in ipairs(gui:GetDescendants()) do
            uiAnchors[obj] = nil
        end
        gui:Destroy()
        guis[name] = nil
    end
end

local function newGui(name, order)
    destroyGui(name)
    local gui = createScreenGui("Vanta" .. name, order)
    gui.Enabled = not V.Hidden
    guis[name] = gui
    bags[name] = {}
    return gui, bags[name]
end

local function shape(parent, x, y, width, height, color, round)
    local part = make("Frame", {
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.new(0.5, x, 0.5, y),
        Size = UDim2.new(0, width, 0, height),
        BackgroundColor3 = color,
    }, parent)
    if round then corner(part, UDim.new(1, 0)) end
    return part
end

local function outline(part, transparency)
    if config.CrossOutline then
        make("UIStroke", { Thickness = 1, Color = V.toColor(config.CrossOutlineColor), Transparency = transparency }, part)
    end
end

function V.drawCrosshair(parent)
    for _, child in ipairs(parent:GetChildren()) do
        if child.Name == "VantaMark" then
            for _, obj in ipairs(child:GetDescendants()) do
                uiAnchors[obj] = nil
            end
            child:Destroy()
        end
    end
    local root = make("Frame", { Name = "VantaMark", Size = UDim2.new(1, 0, 1, 0), BackgroundTransparency = 1, ZIndex = 5 }, parent)
    local color = V.toColor(config.CrossColor)
    local fade = config.CrossTransparency / 100
    local style = config.CrossStyle
    local length, thick, gap = config.CrossLength, config.CrossThickness, config.CrossGap
    local base = math.rad(config.CrossRotation)

    local function add(x, y, width, height, turn, round)
        local rx = x * math.cos(base) - y * math.sin(base)
        local ry = x * math.sin(base) + y * math.cos(base)
        local part = shape(root, rx, ry, width, height, color, round)
        part.Rotation = config.CrossRotation + (turn or 0)
        part.BackgroundTransparency = fade
        part.ZIndex = 6
        outline(part, fade)
        return part
    end

    if style == "Image" then
        local size = config.CrossImageSize
        local image = make("ImageLabel", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 0, 0.5, 0), Size = UDim2.new(0, size, 0, size), BackgroundTransparency = 1, ImageTransparency = fade, Rotation = config.CrossRotation, ZIndex = 6 }, root)
        task.spawn(function()
            local asset = V.resolveImage(config.CrossImage)
            if image.Parent then image.Image = asset end
        end)
        return
    end
    if style == "Cross" or style == "Cross + Dot" or style == "T" then
        local offset = gap + length / 2
        add(-offset, 0, length, thick)
        add(offset, 0, length, thick)
        add(0, offset, thick, length)
        if style ~= "T" then add(0, -offset, thick, length) end
    end
    if style == "Circle" or style == "Circle + Dot" then
        local size = (gap + length) * 2
        local ring = add(0, 0, size, size, 0, true)
        ring.BackgroundTransparency = 1
        for _, child in ipairs(ring:GetChildren()) do
            if child:IsA("UIStroke") then
                uiAnchors[child] = nil
                child:Destroy()
            end
        end
        make("UIStroke", { Thickness = thick, Color = color, Transparency = fade }, ring)
    end
    if style == "Chevron" then
        local half = length * 0.35
        add(-half, gap + half, length, thick, -45)
        add(half, gap + half, length, thick, 45)
    end
    if style == "Dot" or style == "Cross + Dot" or style == "Circle + Dot" or style == "T" then
        add(0, 0, config.CrossDot, config.CrossDot, 0, true)
    end
end

function V.updateCrosshair()
    if not config.CrossEnabled or destroyed then
        destroyGui("Crosshair")
        return
    end
    local gui = guis.Crosshair or newGui("Crosshair", 4)
    V.drawCrosshair(gui)
end

local cursor = { Holder = nil, Icon = nil }

function V.updateCursor()
    destroyGui("Cursor")
    if cursor.Icon ~= nil then
        pcall(function() UserInputService.MouseIconEnabled = cursor.Icon end)
        cursor.Icon = nil
    end
    if destroyed or config.CursorStyle == "Game" or V.isTouch() then return end
    local gui, bag = newGui("Cursor", 1000)
    local size = config.CursorSize
    local color = V.toColor(config.CursorColor)
    local holder = make("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Size = UDim2.new(0, size, 0, size), BackgroundTransparency = 1 }, gui)
    if config.CursorStyle == "Dot" then
        local dot = shape(holder, 0, 0, size / 2, size / 2, color, true)
        make("UIStroke", { Thickness = 1, Color = Color3.new(0, 0, 0) }, dot)
    elseif config.CursorStyle == "Ring" then
        local ring = shape(holder, 0, 0, size, size, color, true)
        ring.BackgroundTransparency = 1
        make("UIStroke", { Thickness = 2, Color = color }, ring)
        shape(holder, 0, 0, 3, 3, color, true)
    elseif config.CursorStyle == "Cross" then
        shape(holder, 0, 0, size, 2, color)
        shape(holder, 0, 0, 2, size, color)
    else
        local image = make("ImageLabel", { Size = UDim2.new(1, 0, 1, 0), BackgroundTransparency = 1 }, holder)
        task.spawn(function()
            local asset = V.resolveImage(config.CursorImage)
            if image.Parent then image.Image = asset end
        end)
    end
    cursor.Icon = UserInputService.MouseIconEnabled
    trackConnection(RunService.RenderStepped:Connect(function()
        local position = UserInputService:GetMouseLocation()
        holder.Position = UDim2.new(0, position.X, 0, position.Y)
        UserInputService.MouseIconEnabled = false
    end), bag)
end

function V.notify(text)
    if destroyed or not config.Notifications then return end
    local gui = guis.Notify or newGui("Notify", 50)
    local palette = getActivePalette()
    local count = #gui:GetChildren()
    local label = make("TextLabel", {
        AnchorPoint = Vector2.new(0.5, 0),
        Position = UDim2.new(0.5, 0, 0, 70 + count * 42),
        Size = UDim2.new(0, 260, 0, 36),
        BackgroundColor3 = palette.Surface,
        TextColor3 = palette.Text,
        Font = Enum.Font.GothamSemibold,
        TextSize = 13,
        TextTruncate = Enum.TextTruncate.AtEnd,
        Text = text,
    }, gui)
    corner(label)
    make("UIStroke", { Color = palette.Accent, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, label)
    task.delay(2.5, function()
        for _, child in ipairs(label:GetChildren()) do
            uiAnchors[child] = nil
        end
        uiAnchors[label] = nil
        label:Destroy()
    end)
end

V.newGui = newGui
V.destroyGui = destroyGui

local function widget(name, width, height, fallback)
    local gui, bag = newGui(name, 5)
    local palette = getActivePalette()
    local saved = config.Layout[name] or fallback
    local frame = make("Frame", { Position = UDim2.new(saved[1], 0, saved[2], 0), Size = UDim2.new(0, width, 0, height), BackgroundColor3 = palette.Surface, BackgroundTransparency = config.HudTransparency / 100, Active = V.Editing == true }, gui)
    corner(frame)
    make("UIScale", { Scale = config.HudScale / 100 }, frame)
    if V.Editing then
        make("UIStroke", { Thickness = 2, Color = palette.Accent }, frame)
        local start, origin
        trackConnection(frame.InputBegan:Connect(function(input)
            if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
                start, origin = input.Position, frame.AbsolutePosition - gui.AbsolutePosition
            end
        end), bag)
        trackConnection(UserInputService.InputChanged:Connect(function(input)
            if start and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
                local screen = gui.AbsoluteSize
                local x = math.clamp((origin.X + input.Position.X - start.X) / screen.X, 0, 0.95)
                local y = math.clamp((origin.Y + input.Position.Y - start.Y) / screen.Y, 0, 0.95)
                frame.Position = UDim2.new(x, 0, y, 0)
                config.Layout[name] = { x, y }
            end
        end), bag)
        trackConnection(UserInputService.InputEnded:Connect(function(input)
            if start and (input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch) then
                start = nil
                saveConfig()
            end
        end), bag)
    end
    return frame, bag, palette
end

local function textIn(parent, palette, text, props)
    local label = make("TextLabel", { Size = UDim2.new(1, -16, 1, -8), Position = UDim2.new(0, 8, 0, 4), BackgroundTransparency = 1, TextColor3 = palette.Text, Font = Enum.Font.Code, TextSize = 13, Text = text }, parent)
    for key, value in pairs(props or {}) do
        label[key] = value
    end
    return label
end

local function statLines()
    local lines = {}
    if config.HudFPS then table.insert(lines, "FPS: " .. math.floor(smoothFps + 0.5)) end
    if config.HudPing then table.insert(lines, "Ping: " .. getPing()) end
    if config.HudUptime then table.insert(lines, "Uptime: " .. getUptime()) end
    if config.HudPlayers then table.insert(lines, "Players: " .. getPlayerCount()) end
    if config.HudMemory then
        local ok, value = pcall(function() return Stats:GetTotalMemoryUsageMb() end)
        if ok then table.insert(lines, "Memory: " .. math.floor(value) .. " MB") end
    end
    return lines
end

local live = {}

function V.updateHud()
    for _, name in ipairs({ "Stats", "Keys", "Clock" }) do
        destroyGui(name)
    end
    table.clear(live)
    if destroyed then return end
    if config.ShowStatsHUD then
        local lines = statLines()
        local frame, _, palette = widget("Stats", 170, math.max(#lines, 1) * 16 + 12, { 0.01, 0.16 })
        live.Stats = textIn(frame, palette, table.concat(lines, "\n"), { TextXAlignment = Enum.TextXAlignment.Left })
        live.StatsFrame = frame
    end
    if config.ShowKeys then
        local frame, _, palette = widget("Keys", 132, 122, { 0.01, 0.45 })
        live.Keys = {}
        for _, item in ipairs({ { "W", 46, 6, 40 }, { "A", 4, 36, 40 }, { "S", 46, 36, 40 }, { "D", 88, 36, 40 }, { "LMB", 4, 66, 61 }, { "RMB", 67, 66, 61 }, { "Space", 4, 92, 124 } }) do
            local key = make("TextLabel", { Position = UDim2.new(0, item[2], 0, item[3]), Size = UDim2.new(0, item[4], 0, 26), BackgroundColor3 = palette.Button, TextColor3 = palette.Text, Font = Enum.Font.GothamBold, TextSize = 12, Text = item[1] }, frame)
            corner(key, UDim.new(0, 5))
            live.Keys[item[1]] = key
        end
    end
    if config.ShowClock then
        local frame, _, palette = widget("Clock", 90, 30, { 0.45, 0.02 })
        live.Clock = textIn(frame, palette, os.date("%H:%M"), { TextSize = 16 })
    end
end

function V.setHidden(hidden)
    V.Hidden = hidden
    for _, gui in pairs(guis) do
        gui.Enabled = not hidden
    end
    applyNoRenderMode(hidden and "No UI" or config.NoRenderMode)
    if noRender.Exit and hidden then noRender.Exit.Gui.Enabled = V.isTouch() end
end

function V.stopOverlays()
    for name in pairs(guis) do
        destroyGui(name)
    end
    if cursor.Icon ~= nil then
        pcall(function() UserInputService.MouseIconEnabled = cursor.Icon end)
        cursor.Icon = nil
    end
end

local elapsed = 0

trackConnection(RunService.RenderStepped:Connect(function(delta)
    if delta <= 0 then return end
    smoothFps = smoothFps + (1 / delta - smoothFps) * 0.08
    if live.Keys then
        local palette = getActivePalette()
        for name, label in pairs(live.Keys) do
            local down
            if name == "LMB" then
                down = UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton1)
            elseif name == "RMB" then
                down = UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton2)
            else
                down = UserInputService:IsKeyDown(Enum.KeyCode[name])
            end
            label.BackgroundColor3 = down and palette.Accent or palette.Button
            label.TextColor3 = down and palette.AccentText or palette.Text
        end
        while clicks[1] and os.clock() - clicks[1] > 1 do
            table.remove(clicks, 1)
        end
        live.Keys.LMB.Text = "LMB " .. #clicks
    end
    elapsed = elapsed + delta
    if elapsed < 0.3 then return end
    elapsed = 0
    if live.Stats then
        local lines = statLines()
        live.Stats.Text = table.concat(lines, "\n")
    end
    if live.Clock then live.Clock.Text = os.date("%H:%M") end
end))

trackConnection(UserInputService.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        table.insert(clicks, os.clock())
    end
end))
end

do
local focused = true

function V.persisted()
    local data = mergeKnown({}, config)
    data.HudEdit = false
    return data
end

function V.queueScript()
    if not config.AutoExec then return end
    local queue = (type(queue_on_teleport) == "function" and queue_on_teleport) or (type(syn) == "table" and syn.queue_on_teleport)
    if not queue or V.Queued == config.ScriptUrl then return end
    V.Queued = config.ScriptUrl
    local code
    if config.ScriptUrl:match("^https://") then
        code = string.format("loadstring(game:HttpGet(%q))()", config.ScriptUrl)
    else
        code = 'if isfile and isfile("VantaHub/VantaHub.lua") then loadstring(readfile("VantaHub/VantaHub.lua"))() end'
    end
    local guard = 'local ok, raw = pcall(readfile, "VantaHub/config.json") if ok and raw:find(\'"AutoExec":true\', 1, true) then ' .. code .. " end"
    pcall(queue, guard)
end

function V.applyAll()
    config.AspectPercent = math.floor(config.AspectRatio * 100 + 0.5)
    setAntiAFKEnabled(config.AntiAFK)
    applyFPSCap()
    updateFOVLock()
    updateAspectRatioLock()
    V.refreshPerf()
    setNoRenderMode(config.NoRenderMode)
    V.updateCrosshair()
    V.updateCursor()
    V.updateHud()
    V.updateBinds()
    V.queueScript()
    if applyTheme then
        applyTheme()
    else
        refreshCustomUIState()
    end
end

function V.switchProfile(value)
    if value then
        mergeKnown(config, readJson(PLACE_PATH))
        config.PerGameConfig = true
    else
        local shared = mergeKnown(deepCopy(DEFAULT_CONFIG), readJson(CONFIG_PATH) or config)
        shared.PerGameConfig = false
        mergeKnown(config, shared)
    end
    sanitizeConfig(config)
    saveConfig()
    V.applyAll()
end

function V.rejoin(button)
    local target = button or { Parent = Workspace, Text = "Rejoin" }
    V.notify("Rejoining...")
    runTeleport("Rejoin", target, "Rejoin", "Rejoining...", function()
        if #game.JobId > 0 then
            TeleportService:TeleportToPlaceInstance(game.PlaceId, game.JobId, Players.LocalPlayer)
        else
            TeleportService:Teleport(game.PlaceId, Players.LocalPlayer)
        end
    end)
end

function V.recordHistory()
    if #game.JobId == 0 then return end
    for index = #config.History, 1, -1 do
        if config.History[index].Job == game.JobId then table.remove(config.History, index) end
    end
    table.insert(config.History, 1, { Place = game.PlaceId, Job = game.JobId, Label = os.date("%d.%m %H:%M") .. "  |  " .. game.JobId:sub(1, 8) })
    config.History[11] = nil
    saveConfig()
end

trackConnection(UserInputService.WindowFocusReleased:Connect(function()
    focused = false
    if config.BackgroundLimit then
        fpsState.Modified = true
        callFPSCap(config.BackgroundFPS)
    end
end))
trackConnection(UserInputService.WindowFocused:Connect(function()
    focused = true
    if config.BackgroundLimit then
        callFPSCap(config.FPSCap > 0 and config.FPSCap or fpsState.Original or 0)
    end
end))

task.spawn(function()
    while not destroyed do
        task.wait(1.5)
        if not destroyed and config.FPSCap >= FPS_MIN and (focused or not config.BackgroundLimit) then
            applyFPSCap()
        end
    end
end)
end

do
local ICON_SOURCE = "https://github.com/latte-soft/lucide-roblox/releases/download/0.1.3/lucide-roblox.luau"
local iconLibrary = nil
local waiting = {}

local function paintIcon(image, names)
    if not iconLibrary or not image.Parent then return false end
    for _, name in ipairs(names) do
        local ok, asset = pcall(iconLibrary.GetAsset, name, 48)
        if ok and asset then
            image.Image = asset.Url
            image.ImageRectSize = asset.ImageRectSize
            image.ImageRectOffset = asset.ImageRectOffset
            return true
        end
    end
    return false
end

function V.icon(image, names, done)
    if iconLibrary then
        if paintIcon(image, names) and done then done() end
    else
        table.insert(waiting, { image, names, done })
    end
end

function V.loadIcons()
    task.spawn(function()
        local ok, result = pcall(function()
            return loadstring(game:HttpGet(ICON_SOURCE))()
        end)
        if destroyed or not ok or type(result) ~= "table" then return end
        iconLibrary = result
        for _, item in ipairs(waiting) do
            if paintIcon(item[1], item[2]) and item[3] then item[3]() end
        end
        table.clear(waiting)
    end)
end

local function swap(bind, key, wanted, apply)
    if config[key] == wanted then
        config[key] = type(bind.prev) == "number" and bind.prev or DEFAULT_CONFIG[key]
        bind.prev = nil
    else
        bind.prev = config[key]
        config[key] = wanted
    end
    apply(config[key])
end

local ACTIONS = {
    { Id = "fps", Name = "FPS Cap", Short = "FPS", Icons = { "gauge" }, Value = "60", Hint = "Frames per second, 1-240", Run = function(bind)
        swap(bind, "FPSCap", sanitizeFPSCap(tonumber(bind.value) or 60), function(value)
            if value >= FPS_MIN then applyFPSCap() else callFPSCap(fpsState.Original or 0) end
        end)
    end },
    { Id = "fov", Name = "Field of View", Short = "FOV", Icons = { "scan-eye", "eye" }, Value = "100", Hint = "Degrees, 30-150", Run = function(bind)
        swap(bind, "FOV", sanitizeFOV(tonumber(bind.value) or 100), function() updateFOVLock() end)
    end },
    { Id = "potato", Name = "Potato Graphics", Short = "POTATO", Icons = { "zap" }, Run = function()
        V.selectPreset(V.presetName() == "Potato" and "Off" or "Potato")
    end },
    { Id = "black", Name = "Black Screen", Short = "BLACK", Icons = { "moon" }, Run = function()
        setNoRenderMode(config.NoRenderMode == "Black Screen" and "Off" or "Black Screen")
    end },
    { Id = "noui", Name = "Hide Game UI", Short = "NO UI", Icons = { "eye-off" }, Run = function()
        setNoRenderMode(config.NoRenderMode == "No UI" and "Off" or "No UI")
    end },
    { Id = "cross", Name = "Crosshair", Short = "AIM", Icons = { "crosshair" }, Run = function()
        config.CrossEnabled = not config.CrossEnabled
        V.updateCrosshair()
    end },
    { Id = "bright", Name = "Fullbright", Short = "LIGHT", Icons = { "sun" }, Run = function()
        config.Fullbright = not config.Fullbright
        V.refreshVisual()
    end },
    { Id = "stats", Name = "Stats Widget", Short = "STATS", Icons = { "activity" }, Run = function()
        config.ShowStatsHUD = not config.ShowStatsHUD
        V.updateHud()
    end },
    { Id = "rejoin", Name = "Rejoin", Short = "REJOIN", Icons = { "refresh-cw" }, Run = function()
        V.rejoin()
    end },
}

V.Actions = ACTIONS

function V.action(id)
    for _, action in ipairs(ACTIONS) do
        if action.Id == id then return action end
    end
    return nil
end

local function describe(action)
    if action.Id == "fps" then
        if not (type(setfpscap) == "function" or type(set_fps_cap) == "function") then return "FPS cap is not supported by this executor" end
        return config.FPSCap > 0 and ("FPS cap: " .. config.FPSCap) or "FPS cap: unlimited"
    end
    if action.Id == "fov" then return config.FOV > 0 and ("FOV: " .. config.FOV) or "FOV: game default" end
    if action.Id == "potato" then return "Graphics: " .. V.presetName() end
    if action.Id == "black" or action.Id == "noui" then return "No Render: " .. config.NoRenderMode end
    if action.Id == "cross" then return config.CrossEnabled and "Crosshair on" or "Crosshair off" end
    if action.Id == "bright" then return config.Fullbright and "Fullbright on" or "Fullbright off" end
    if action.Id == "stats" then return config.ShowStatsHUD and "Stats on" or "Stats off" end
    return nil
end

function V.runBind(bind)
    local action = V.action(bind.action)
    if not action then return end
    local ok, err = pcall(function()
        action.Run(bind)
        saveConfig()
        refreshCustomUIState()
    end)
    if not ok then
        warn("VantaHub hotkey error: " .. tostring(err))
        V.notify("Error: " .. tostring(err))
        return
    end
    local message = describe(action)
    if message then V.notify(message) end
end

function V.addBind(id)
    local action = V.action(id)
    local highest = 0
    for _, bind in ipairs(config.Binds) do
        highest = math.max(highest, bind.id)
    end
    local bind = { id = highest + 1, action = id, value = action.Value or "", key = "None", x = 0.6, y = 0.45, size = 56 }
    table.insert(config.Binds, bind)
    saveConfig()
    V.updateBinds()
    return bind
end

function V.removeBind(bind)
    local index = table.find(config.Binds, bind)
    if index then table.remove(config.Binds, index) end
    saveConfig()
    V.updateBinds()
end

local bags = {}

function V.stopBinds()
    disconnectAll(bags)
end

function V.updateBinds()
    disconnectAll(bags)
    V.destroyGui("Binds")
    if destroyed or config.BindMode ~= "Phone" then return end
    local gui = V.newGui("Binds", 6)
    local palette = getActivePalette()
    for _, bind in ipairs(config.Binds) do
        local action = V.action(bind.action)
        if action then
            local text = action.Short
            if action.Value then text = text .. "\n" .. bind.value end
            local button = make("TextButton", { Position = UDim2.new(bind.x, 0, bind.y, 0), Size = UDim2.new(0, bind.size, 0, bind.size), BackgroundColor3 = palette.Surface, BackgroundTransparency = 0.2, TextColor3 = palette.Text, Font = Enum.Font.GothamBold, TextSize = math.floor(bind.size / 5), Text = text, AutoButtonColor = false }, gui)
            corner(button, UDim.new(0.25, 0))
            make("UIStroke", { Color = V.Moving and palette.Accent or palette.Border, Thickness = V.Moving and 2 or 1, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, button)
            local start, origin, dragged
            trackConnection(button.Activated:Connect(function()
                if not V.Moving then
                    V.runBind(bind)
                elseif not dragged then
                    V.Moving = false
                    saveConfig()
                    V.updateBinds()
                    V.notify("Positions saved")
                end
            end), bags)
            trackConnection(button.InputBegan:Connect(function(input)
                if V.Moving and (input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1) then
                    start, origin, dragged = input.Position, button.AbsolutePosition - gui.AbsolutePosition, false
                end
            end), bags)
            trackConnection(UserInputService.InputChanged:Connect(function(input)
                if start and (input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseMovement) then
                    local screen = gui.AbsoluteSize
                    local delta = input.Position - start
                    if math.abs(delta.X) + math.abs(delta.Y) < 8 and not dragged then return end
                    dragged = true
                    bind.x = math.clamp((origin.X + input.Position.X - start.X) / screen.X, 0, 0.95)
                    bind.y = math.clamp((origin.Y + input.Position.Y - start.Y) / screen.Y, 0, 0.95)
                    button.Position = UDim2.new(bind.x, 0, bind.y, 0)
                end
            end), bags)
            trackConnection(UserInputService.InputEnded:Connect(function(input)
                if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1 then start = nil end
            end), bags)
        end
    end
    if V.Moving then
        local save = make("TextButton", { AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 56), Size = UDim2.new(0, 140, 0, 38), BackgroundColor3 = palette.Accent, TextColor3 = palette.AccentText, Font = Enum.Font.GothamBold, TextSize = 14, Text = "Save positions" }, gui)
        corner(save)
        trackConnection(save.Activated:Connect(function()
            V.Moving = false
            saveConfig()
            V.updateBinds()
            V.notify("Saved")
        end), bags)
    end
end

trackConnection(UserInputService.InputBegan:Connect(function(input)
    if input.UserInputType ~= Enum.UserInputType.Keyboard or UserInputService:GetFocusedTextBox() then return end
    local name = input.KeyCode.Name
    if V.Binding then
        V.Binding.key = (name == "Backspace" or name == "Escape") and "None" or name
        V.Binding = nil
        saveConfig()
        refreshCustomUIState()
        return
    end
    if name == "F8" and config.NoRenderMode ~= "Off" then
        setNoRenderMode("Off")
        saveConfig()
        refreshCustomUIState()
        return
    end
    if config.BindMode ~= "PC" then return end
    for _, bind in ipairs(config.Binds) do
        if bind.key == name then V.runBind(bind) end
    end
end))
end

do
local TABS = {
    { "Main", { "home", "house" }, "Mn" }, { "Performance", { "gauge" }, "Pf" }, { "Visual", { "eye" }, "Vs" }, { "HUD", { "layout-dashboard" }, "HD" },
    { "Servers", { "server" }, "Sv" }, { "Hotkeys", { "keyboard" }, "Hk" }, { "Settings", { "settings" }, "St" },
}
local CHANGELOG = {
    "Bug fixes",
    "Fixed: phone hotkeys giving no response",
    "Fixed: square symbols instead of icons",
    "Fixed: FPS and FOV buttons forgetting the old value",
    "Fixed: Custom preset starting empty",
    "Fixed: lists staying open after switching tabs",
    "Fixed: button colors resetting on hover",
}
local SWATCHES = { "#FFFFFF", "#000000", "#FF3B3B", "#FF9F1C", "#FFE81F", "#39FF14", "#00E5FF", "#3B82F6", "#FF4FD8" }

function V.buildPage(parent, pageView)
    pageView = pageView or parent
    local paints = {}
    local function paint(obj, property, key)
        table.insert(paints, { obj, property, key })
        obj[property] = getActivePalette()[key]
        return obj
    end

    local function label(holder, value, size, muted, props)
        local item = make("TextLabel", { Text = value, BackgroundTransparency = 1, Size = UDim2.new(1, 0, 1, 0), Font = Enum.Font.Gotham, TextSize = size, TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd }, holder, muted and "MutedText" or "PrimaryText")
        for key, prop in pairs(props or {}) do
            item[key] = prop
        end
        return item
    end

    local function button(holder, value, size, position, bucket)
        local item = make("TextButton", { Text = value, Size = size, Position = position or UDim2.new(), Font = Enum.Font.GothamMedium, TextSize = 12, AutoButtonColor = false, TextTruncate = Enum.TextTruncate.AtEnd }, holder)
        corner(item, UDim.new(0, 6))
        paint(item, "BackgroundColor3", "Button")
        paint(item, "TextColor3", "Text")
        addFeedback(item, bucket)
        return item
    end

    local function field(holder, size, position, placeholder)
        local item = make("TextBox", { Size = size, Position = position or UDim2.new(), PlaceholderText = placeholder or "", Text = "", Font = Enum.Font.Gotham, TextSize = 12, ClearTextOnFocus = false, ClipsDescendants = true }, holder)
        corner(item, UDim.new(0, 6))
        paint(item, "BackgroundColor3", "Button")
        paint(item, "TextColor3", "Text")
        paint(item, "PlaceholderColor3", "MutedText")
        return item
    end

    local function destroy(obj)
        for _, desc in ipairs(obj:GetDescendants()) do
            uiAnchors[desc] = nil
        end
        uiAnchors[obj] = nil
        for index = #paints, 1, -1 do
            if paints[index][1] == obj or paints[index][1]:IsDescendantOf(obj) then table.remove(paints, index) end
        end
        obj:Destroy()
    end

    local function clearChildren(holder)
        for _, child in ipairs(holder:GetChildren()) do
            if child:IsA("GuiObject") then destroy(child) end
        end
    end

    local page = make("Frame", { Name = "VantaPage", Visible = false, BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 360), ZIndex = 2 }, nil)
    local root = make("Frame", { Size = UDim2.new(1, -12, 1, -8), Position = UDim2.new(0, 6, 0, 4), BackgroundTransparency = 1 }, page)
    local scale = make("UIScale", {}, root)
    local side = make("Frame", { Size = UDim2.new(0, 124, 1, 0), BackgroundTransparency = 1 }, root)
    make("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 2) }, side)
    local edge = make("Frame", { Size = UDim2.new(0, 1, 1, 0), BackgroundTransparency = 0.5 }, root)
    paint(edge, "BackgroundColor3", "Border")
    local body = make("Frame", { BackgroundTransparency = 1 }, root)
    local search = field(body, UDim2.new(1, 0, 0, 28), nil, "Search settings")
    make("UIPadding", { PaddingLeft = UDim.new(0, 8) }, search)
    search.TextXAlignment = Enum.TextXAlignment.Left
    local scroll = make("ScrollingFrame", { Position = UDim2.new(0, 0, 0, 34), Size = UDim2.new(1, 0, 1, -34), BackgroundTransparency = 1, ScrollBarThickness = 3, CanvasSize = UDim2.new(), ScrollingDirection = Enum.ScrollingDirection.Y }, body)
    scroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
    make("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder }, scroll)
    make("UIPadding", { PaddingRight = UDim.new(0, 8), PaddingBottom = UDim.new(0, 12) }, scroll)
    local main = make("Frame", { Position = scroll.Position, Size = scroll.Size, BackgroundTransparency = 1, ClipsDescendants = true }, body)

    local rows, navButtons, trays = {}, {}, {}
    local currentTab, currentGroup, order = "Main", nil, 0

    local function filter()
        local query = search.Text:lower()
        local onMain = query == "" and currentTab == "Main"
        main.Visible = onMain
        scroll.Visible = not onMain
        for _, row in ipairs(rows) do
            local visible
            if query == "" then
                visible = row.Tab == currentTab and (row.IsHeader or not row.Group or row.Group.Open)
            else
                visible = not row.IsHeader and row.Words:find(query, 1, true) ~= nil
            end
            row.Frame.Visible = visible and (not row.When or row.When()) or false
        end
    end

    local function addRow(tab, words, height, when)
        order = order + 1
        local frame = make("Frame", { Size = UDim2.new(1, 0, 0, height), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, LayoutOrder = order }, scroll)
        make("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder }, frame)
        local line = make("Frame", { Size = UDim2.new(1, 0, 0, height - 1), BackgroundTransparency = 1, LayoutOrder = 1 }, frame)
        local divider = make("Frame", { Size = UDim2.new(1, 0, 0, 1), BackgroundTransparency = 0.7, LayoutOrder = 3 }, frame)
        paint(divider, "BackgroundColor3", "Border")
        local row = { Frame = frame, Tab = tab, Words = (tab .. " " .. words):lower(), Group = currentGroup, When = when }
        table.insert(rows, row)
        return frame, line, row
    end

    local function symbol(holder, names, fallback, size, position)
        local image = make("ImageLabel", { Size = UDim2.new(0, size, 0, size), Position = position, BackgroundTransparency = 1 }, holder)
        paint(image, "ImageColor3", "MutedText")
        local text = make("TextLabel", { Size = UDim2.new(1, 0, 1, 0), BackgroundTransparency = 1, Font = Enum.Font.GothamBold, TextSize = 11, Text = fallback }, image, "MutedText")
        V.icon(image, names, function() text.Visible = false end)
        return image, text
    end

    local function group(tab, title, open, when)
        currentGroup = nil
        local frame, line, row = addRow(tab, title, 28, when)
        row.IsHeader = true
        local info = { Open = open }
        local head = make("TextButton", { Text = "", BackgroundTransparency = 1, Size = UDim2.new(1, 0, 1, 0), AutoButtonColor = false }, line)
        label(head, title:upper(), 11, true, { Font = Enum.Font.GothamBold, Size = UDim2.new(1, -18, 0, 14), Position = UDim2.new(0, 18, 1, -19) })
        local down, downText = symbol(head, { "chevron-down" }, "v", 12, UDim2.new(0, 0, 1, -18))
        local right, rightText = symbol(head, { "chevron-right" }, ">", 12, UDim2.new(0, 0, 1, -18))
        local function draw()
            down.Visible = info.Open
            right.Visible = not info.Open
        end
        draw()
        trackConnection(head.Activated:Connect(function()
            info.Open = not info.Open
            draw()
            filter()
        end))
        currentGroup = info
    end

    local function simple(tab, title, when)
        local frame, line = addRow(tab, title, 34, when)
        label(line, title, 13, false, { Size = UDim2.new(0.42, 0, 1, 0) })
        return frame, line
    end

    local function changed(key, hook)
        if hook then hook(config[key]) end
        saveConfig()
        refreshCustomUIState()
    end

    local function toggle(tab, title, key, hook, when)
        local _, line = simple(tab, title, when)
        local switch = make("TextButton", { Text = "", Size = UDim2.new(0, 36, 0, 20), Position = UDim2.new(1, -36, 0.5, -10), AutoButtonColor = false }, line)
        corner(switch, UDim.new(1, 0))
        local knob = make("Frame", { Size = UDim2.new(0, 16, 0, 16) }, switch)
        corner(knob, UDim.new(1, 0))
        local hit = make("TextButton", { Text = "", BackgroundTransparency = 1, Size = UDim2.new(0, 60, 1, 0), Position = UDim2.new(1, -60, 0, 0), ZIndex = 3 }, line)
        table.insert(ui.Refresh, function()
            local palette = getActivePalette()
            local on = config[key]
            switch.BackgroundColor3 = on and palette.Accent or palette.Track
            knob.BackgroundColor3 = on and palette.AccentText or palette.Text
            knob.Position = UDim2.new(on and 1 or 0, on and -18 or 2, 0.5, -8)
        end)
        local function flip()
            config[key] = not config[key]
            changed(key, hook)
        end
        trackConnection(switch.Activated:Connect(flip))
        trackConnection(hit.Activated:Connect(flip))
    end

    local function slider(tab, title, key, minimum, maximum, hook, when)
        local _, line = simple(tab, title, when)
        local hit = make("TextButton", { Size = UDim2.new(0.58, -52, 1, 0), Position = UDim2.new(0.42, 0, 0, 0), BackgroundTransparency = 1, Text = "", AutoButtonColor = false }, line)
        local track = make("Frame", { Size = UDim2.new(1, -12, 0, 4), Position = UDim2.new(0, 6, 0.5, -2) }, hit)
        local fill = make("Frame", {}, track)
        local knob = make("Frame", { Size = UDim2.new(0, 12, 0, 12), AnchorPoint = Vector2.new(0.5, 0.5) }, track)
        corner(track, UDim.new(1, 0))
        corner(fill, UDim.new(1, 0))
        corner(knob, UDim.new(1, 0))
        paint(track, "BackgroundColor3", "Track")
        paint(fill, "BackgroundColor3", "Accent")
        paint(knob, "BackgroundColor3", "Text")
        local box = field(line, UDim2.new(0, 46, 0, 22), UDim2.new(1, -46, 0.5, -11))
        local function draw()
            local ratio = math.clamp((config[key] - minimum) / (maximum - minimum), 0, 1)
            fill.Size = UDim2.new(ratio, 0, 1, 0)
            knob.Position = UDim2.new(ratio, 0, 0.5, 0)
            if not box:IsFocused() then box.Text = tostring(config[key]) end
        end
        table.insert(ui.Refresh, draw)
        local last = 0
        local function set(value, final)
            value = math.clamp(math.floor(value + 0.5), minimum, maximum)
            local differs = value ~= config[key]
            config[key] = value
            draw()
            if hook and (final or (differs and os.clock() - last > 0.1)) then
                last = os.clock()
                hook(value)
            end
        end
        local control = {}
        function control.Move(x)
            if track.AbsoluteSize.X > 1 then
                set(minimum + math.clamp((x - track.AbsolutePosition.X) / track.AbsoluteSize.X, 0, 1) * (maximum - minimum))
            end
        end
        function control.Finish()
            set(config[key], true)
        end
        trackConnection(hit.InputBegan:Connect(function(input)
            if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
                activeSliderDrag = control
                scroll.ScrollingEnabled = false
                if pageView:IsA("ScrollingFrame") then pageView.ScrollingEnabled = false end
                control.Move(input.Position.X)
            end
        end))
        trackConnection(box.FocusLost:Connect(function()
            local value = tonumber(box.Text)
            if value then set(value, true) end
            draw()
            saveConfig()
        end))
    end

    function V.endDrag()
        local control = activeSliderDrag
        if not control then return end
        activeSliderDrag = nil
        scroll.ScrollingEnabled = true
        if pageView:IsA("ScrollingFrame") then pageView.ScrollingEnabled = true end
        control.Finish()
        saveConfig()
        refreshCustomUIState()
    end
    trackConnection(UserInputService.InputChanged:Connect(function(input)
        if activeSliderDrag and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
            activeSliderDrag.Move(input.Position.X)
        end
    end))
    trackConnection(UserInputService.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then V.endDrag() end
    end))
    trackConnection(UserInputService.WindowFocusReleased:Connect(V.endDrag))

    local function tray(frame, height)
        local holder = make("Frame", { Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, LayoutOrder = 2, Visible = false }, frame)
        make("UIGridLayout", { CellSize = UDim2.new(0, height == 24 and 24 or 96, 0, height), CellPadding = UDim2.new(0, 5, 0, 5), SortOrder = Enum.SortOrder.LayoutOrder }, holder)
        make("UIPadding", { PaddingBottom = UDim.new(0, 6), PaddingTop = UDim.new(0, 2) }, holder)
        table.insert(trays, holder)
        return holder
    end

    local function choice(tab, title, options, get, pick, when)
        local frame, line = simple(tab, title, when)
        local current = button(line, "", UDim2.new(0, 150, 0, 24), UDim2.new(1, -150, 0.5, -12))
        symbol(current, { "chevron-down" }, "v", 12, UDim2.new(1, -18, 0.5, -6))
        local holder = tray(frame, 28)
        for index, name in ipairs(options) do
            local item = button(holder, name, UDim2.new())
            item.LayoutOrder = index
            trackConnection(item.Activated:Connect(function()
                holder.Visible = false
                pick(name)
                saveConfig()
                refreshCustomUIState()
            end))
        end
        trackConnection(current.Activated:Connect(function() holder.Visible = not holder.Visible end))
        table.insert(ui.Refresh, function() current.Text = tostring(get()) end)
    end

    local function option(tab, title, options, key, hook, when)
        choice(tab, title, options, function() return config[key] end, function(value)
            config[key] = value
            if hook then hook(value) end
        end, when)
    end

    local function input(tab, title, placeholder, key, hook, when)
        local _, line = simple(tab, title, when)
        local box = field(line, UDim2.new(0.58, 0, 0, 24), UDim2.new(0.42, 0, 0.5, -12), placeholder)
        if key then
            table.insert(ui.Refresh, function()
                if not box:IsFocused() then box.Text = config[key] end
            end)
        end
        trackConnection(box.FocusLost:Connect(function(entered)
            if key then
                config[key] = box.Text
                changed(key, hook)
            elseif entered and box.Text ~= "" then
                hook(box.Text)
                box.Text = ""
            end
        end))
    end

    local function color(tab, title, key, hook, when)
        local frame, line = simple(tab, title, when)
        local sample = make("TextButton", { Text = "", Size = UDim2.new(0, 36, 0, 20), Position = UDim2.new(1, -36, 0.5, -10), AutoButtonColor = false }, line)
        corner(sample, UDim.new(0, 5))
        stroke(sample, "BorderStroke")
        local box = field(line, UDim2.new(0, 96, 0, 22), UDim2.new(1, -140, 0.5, -11))
        local holder = tray(frame, 24)
        for _, hex in ipairs(SWATCHES) do
            local swatch = make("TextButton", { Text = "", BackgroundColor3 = V.toColor(hex), AutoButtonColor = false }, holder)
            corner(swatch, UDim.new(1, 0))
            stroke(swatch, "BorderStroke")
            trackConnection(swatch.Activated:Connect(function()
                config[key] = hex
                holder.Visible = false
                changed(key, hook)
            end))
        end
        table.insert(ui.Refresh, function()
            sample.BackgroundColor3 = V.toColor(config[key])
            if not box:IsFocused() then box.Text = config[key] end
        end)
        trackConnection(sample.Activated:Connect(function() holder.Visible = not holder.Visible end))
        trackConnection(box.FocusLost:Connect(function()
            config[key] = box.Text
            changed(key, hook)
        end))
    end

    local function action(tab, title, value, run, when)
        local _, line = simple(tab, title, when)
        local item = button(line, value, UDim2.new(0, 108, 0, 24), UDim2.new(1, -108, 0.5, -12))
        trackConnection(item.Activated:Connect(function() run(item) end))
    end

    local function info(tab, title)
        local _, line = simple(tab, title)
        return label(line, "", 12, true, { Size = UDim2.new(0.58, 0, 1, 0), Position = UDim2.new(0.42, 0, 0, 0), TextXAlignment = Enum.TextXAlignment.Right })
    end

    local function list(tab, title, load)
        local frame, line = simple(tab, title)
        local refresh = button(line, "Load", UDim2.new(0, 108, 0, 24), UDim2.new(1, -108, 0.5, -12))
        local holder = make("Frame", { Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, LayoutOrder = 2 }, frame)
        make("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder }, holder)
        local bag, token = {}, 0
        local function reload()
            token = token + 1
            local mine = token
            refresh.Text = "Loading..."
            task.spawn(function()
                local ok, entries, message = pcall(load)
                if destroyed or mine ~= token then return end
                disconnectAll(bag)
                clearChildren(holder)
                refresh.Text = "Refresh"
                if not ok then entries, message = {}, "Error" end
                if #entries == 0 then
                    label(holder, message or "Nothing here yet", 12, true, { Size = UDim2.new(1, 0, 0, 24) })
                end
                for index, entry in ipairs(entries) do
                    local item = make("Frame", { Size = UDim2.new(1, 0, 0, 28), BackgroundTransparency = 1, LayoutOrder = index }, holder)
                    label(item, entry.Text, 12, true, { Size = UDim2.new(1, -96, 1, 0), Position = UDim2.new(0, 8, 0, 0) })
                    local join = button(item, "Join", UDim2.new(0, 52, 0, 22), UDim2.new(1, -52, 0.5, -11), bag)
                    trackConnection(join.Activated:Connect(function() entry.Run(join) end), bag)
                    if entry.Remove then
                        local remove = button(item, "", UDim2.new(0, 26, 0, 22), UDim2.new(1, -82, 0.5, -11), bag)
                        symbol(remove, { "x" }, "X", 12, UDim2.new(0.5, -6, 0.5, -6))
                        trackConnection(remove.Activated:Connect(function()
                            entry.Remove()
                            reload()
                        end), bag)
                    end
                end
                refreshCustomUIState()
            end)
        end
        trackConnection(refresh.Activated:Connect(reload))
        return reload
    end

    local function teleport(control, placeId, jobId)
        runTeleport("Join", control, control.Text, "...", function()
            TeleportService:TeleportToPlaceInstance(placeId, jobId, Players.LocalPlayer)
        end)
    end

    for index, tab in ipairs(TABS) do
        local item = make("TextButton", { Size = UDim2.new(1, -6, 0, 30), LayoutOrder = index, Text = "", AutoButtonColor = false }, side)
        corner(item, UDim.new(0, 6))
        local image = make("ImageLabel", { Size = UDim2.new(0, 16, 0, 16), Position = UDim2.new(0, 10, 0.5, -8), BackgroundTransparency = 1 }, item)
        local short = label(item, tab[3], 11, false, { Size = UDim2.new(0, 24, 1, 0), Position = UDim2.new(0, 8, 0, 0), Font = Enum.Font.GothamBold })
        local name = label(item, tab[1], 12, false, { Size = UDim2.new(1, -36, 1, 0), Position = UDim2.new(0, 34, 0, 0), Font = Enum.Font.GothamMedium })
        navButtons[tab[1]] = { Button = item, Image = image, Name = name, Short = short }
        V.icon(image, tab[2], function() short.Visible = false end)
        addFeedback(item)
        trackConnection(item.Activated:Connect(function()
            V.endDrag()
            for _, holder in ipairs(trays) do
                holder.Visible = false
            end
            currentTab = tab[1]
            search.Text = ""
            scroll.CanvasPosition = Vector2.new()
            filter()
            refreshCustomUIState()
        end))
    end
    trackConnection(search:GetPropertyChangedSignal("Text"):Connect(filter))

    local top = make("Frame", { Size = UDim2.new(1, -8, 0, 50), BackgroundTransparency = 1 }, main)
    local avatar = make("ImageLabel", { Size = UDim2.new(0, 46, 0, 46), Position = UDim2.new(1, -46, 0, 0), BackgroundTransparency = 1 }, top)
    corner(avatar, UDim.new(1, 0))
    local greeting = label(top, "", 17, false, { Size = UDim2.new(1, -56, 0, 24), Font = Enum.Font.GothamBold })
    local clock = label(top, "", 12, true, { Size = UDim2.new(1, -56, 0, 18), Position = UDim2.new(0, 0, 0, 26) })
    local grid = make("Frame", { Size = UDim2.new(1, -8, 0, 66), Position = UDim2.new(0, 0, 0, 56), BackgroundTransparency = 1 }, main)
    make("UIGridLayout", { CellSize = UDim2.new(0.5, -4, 0, 20), CellPadding = UDim2.new(0, 8, 0, 2), SortOrder = Enum.SortOrder.LayoutOrder }, grid)
    local facts = {}
    for index = 1, 6 do
        facts[index] = label(grid, "", 12, true, { LayoutOrder = index })
    end
    local rule = make("Frame", { Size = UDim2.new(1, -8, 0, 1), Position = UDim2.new(0, 0, 0, 126), BackgroundTransparency = 0.5 }, main)
    paint(rule, "BackgroundColor3", "Border")
    label(main, "Version 2.1.1  ·  What's new", 12, false, { Size = UDim2.new(1, 0, 0, 18), Position = UDim2.new(0, 0, 0, 132), Font = Enum.Font.GothamBold })
    local notes = make("ScrollingFrame", { Size = UDim2.new(1, 0, 1, -154), Position = UDim2.new(0, 0, 0, 154), BackgroundTransparency = 1, ScrollBarThickness = 3, CanvasSize = UDim2.new() }, main)
    notes.AutomaticCanvasSize = Enum.AutomaticSize.Y
    make("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 2) }, notes)
    for index, text in ipairs(CHANGELOG) do
        label(notes, "•  " .. text, 12, true, { Size = UDim2.new(1, -8, 0, 16), AutomaticSize = Enum.AutomaticSize.Y, TextWrapped = true, TextTruncate = Enum.TextTruncate.None, LayoutOrder = index })
    end

    task.spawn(function()
        local ok, image = pcall(function()
            return Players:GetUserThumbnailAsync(Players.LocalPlayer.UserId, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size100x100)
        end)
        if ok and avatar.Parent then avatar.Image = image end
    end)
    local executor = "Unknown"
    pcall(function() executor = tostring((identifyexecutor())) end)
    local gameName = string.format("%.0f", game.PlaceId)
    task.spawn(function()
        local ok, data = pcall(function() return game:GetService("MarketplaceService"):GetProductInfo(game.PlaceId) end)
        if ok and type(data) == "table" and data.Name then gameName = data.Name end
    end)
    local function deviceType()
        if GuiService:IsTenFootInterface() then return "Console" end
        if not V.isTouch() then return "Computer" end
        local size = Workspace.CurrentCamera.ViewportSize
        return math.min(size.X, size.Y) < 600 and "Phone" or "Tablet"
    end
    local serverInfo

    group("Performance", "Preset", true)
    choice("Performance", "Graphics Preset", { "Off", "Low", "Medium", "Potato", "Custom" }, V.presetName, V.selectPreset)
    local function isCustom() return config.PerfCustom end
    for _, item in ipairs({
        { "PerfShadows", "No shadows" }, { "PerfLighting", "Simple lighting" }, { "PerfEffects", "No post effects" }, { "PerfParticles", "No particles" },
        { "PerfExplosions", "No explosions" }, { "PerfLights", "No lamps" }, { "PerfWater", "Simple water" }, { "PerfGrass", "No grass" },
        { "PerfMaterials", "Smooth materials" }, { "PerfTextures", "No textures" }, { "PerfClothing", "No clothing" },
        { "PerfAccessories", "No accessories (others)" }, { "PerfQuality", "Lowest render quality" },
    }) do
        toggle("Performance", item[2], item[1], V.saveCustom, isCustom)
    end
    group("Performance", "Frame rate", true)
    slider("Performance", "Max FPS (0 = unlimited)", "FPSCap", 0, FPS_MAX, applyFPSCap)
    toggle("Performance", "Limit in background", "BackgroundLimit")
    slider("Performance", "Background FPS", "BackgroundFPS", 5, 60, nil, function() return config.BackgroundLimit end)
    group("Performance", "Other", true)
    option("Performance", "No Render (F8 exits)", NO_RENDER_MODES, "NoRenderMode", setNoRenderMode)
    toggle("Performance", "Anti-AFK", "AntiAFK", setAntiAFKEnabled)

    group("Visual", "Crosshair", false)
    local _, stageLine = addRow("Visual", "crosshair preview", 88)
    local stage = make("Frame", { Size = UDim2.new(1, 0, 1, -8), Position = UDim2.new(0, 0, 0, 4), ClipsDescendants = true, BackgroundColor3 = Color3.fromRGB(40, 44, 52) }, stageLine)
    corner(stage)
    local drawn = nil
    table.insert(ui.Refresh, function()
        local signature = table.concat({ config.CrossStyle, config.CrossColor, config.CrossLength, config.CrossThickness, config.CrossGap, config.CrossDot, config.CrossRotation, config.CrossTransparency, tostring(config.CrossOutline), config.CrossOutlineColor, config.CrossImage, config.CrossImageSize }, "|")
        if signature ~= drawn then
            drawn = signature
            V.drawCrosshair(stage)
        end
    end)
    local function cross()
        V.updateCrosshair()
        refreshCustomUIState()
    end
    local function isImage() return config.CrossStyle == "Image" end
    toggle("Visual", "Show crosshair", "CrossEnabled", cross)
    option("Visual", "Crosshair shape", { "Dot", "Cross", "Cross + Dot", "T", "Circle", "Circle + Dot", "Chevron", "Image" }, "CrossStyle", cross)
    color("Visual", "Crosshair color", "CrossColor", cross)
    slider("Visual", "Length", "CrossLength", 2, 40, cross)
    slider("Visual", "Thickness", "CrossThickness", 1, 10, cross)
    slider("Visual", "Gap", "CrossGap", 0, 30, cross)
    slider("Visual", "Dot size", "CrossDot", 1, 16, cross)
    slider("Visual", "Rotation", "CrossRotation", 0, 90, cross)
    slider("Visual", "Crosshair transparency", "CrossTransparency", 0, 90, cross)
    toggle("Visual", "Outline", "CrossOutline", cross)
    color("Visual", "Outline color", "CrossOutlineColor", cross)
    input("Visual", "Image ID or PNG link", "123456789", "CrossImage", cross, isImage)
    slider("Visual", "Image size", "CrossImageSize", 8, 128, cross, isImage)

    local function hasMouse() return not V.isTouch() end
    group("Visual", "Cursor", false, hasMouse)
    option("Visual", "Mouse cursor", { "Game", "Dot", "Ring", "Cross", "Image" }, "CursorStyle", V.updateCursor, hasMouse)
    color("Visual", "Cursor color", "CursorColor", V.updateCursor, hasMouse)
    slider("Visual", "Cursor size", "CursorSize", 8, 64, V.updateCursor, hasMouse)
    input("Visual", "Cursor image ID or link", "123456789", "CursorImage", V.updateCursor, hasMouse)

    local KEYS = { "CCBrightness", "CCContrast", "CCSaturation", "CCTint", "BloomIntensity", "BloomSize", "BloomThreshold", "SunRays", "BlurSize", "DepthBlur", "DepthFocus", "Exposure", "ShadowSoftness", "EnvDiffuse", "EnvSpecular", "AirDensity", "AirHaze", "AirGlare", "ColorShift" }
    local SHADERS = {
        Off = { 0, 0, 0, "#FFFFFF", 0, 24, 100, 0, 0, 0, 40, 0, 20, -1, -1, 0, 0, 0, "#000000" },
        ["RTX Look"] = { 2, 18, 15, "#FFF6EA", 45, 28, 110, 12, 0, 18, 60, 3, 12, 100, 100, 28, 12, 4, "#1A1008" },
        Cinematic = { -3, 22, -8, "#FFEBD7", 30, 30, 120, 8, 0, 35, 45, 0, 25, 70, 80, 32, 15, 0, "#000000" },
        Vivid = { 3, 14, 45, "#FFFFFF", 20, 20, 130, 5, 0, 0, 40, 2, 20, 100, 100, 0, 0, 0, "#000000" },
        Night = { -8, 15, -15, "#B4C8FF", 60, 36, 90, 0, 0, 0, 40, -6, 30, 30, 60, 35, 10, 0, "#000000" },
        Clean = { 5, 8, 8, "#FFFFFF", 0, 24, 100, 0, 0, 0, 40, 2, 40, 100, 50, 0, 0, 0, "#000000" },
    }
    local function shaderName()
        for name, values in pairs(SHADERS) do
            local same = true
            for index, key in ipairs(KEYS) do
                if config[key] ~= values[index] then same = false break end
            end
            if same then return name end
        end
        return "Custom"
    end
    group("Visual", "Shaders", false)
    choice("Visual", "Shader preset", { "Off", "RTX Look", "Cinematic", "Vivid", "Night", "Clean" }, shaderName, function(name)
        for index, key in ipairs(KEYS) do
            config[key] = SHADERS[name][index]
        end
        V.refreshVisual()
    end)
    for _, item in ipairs({
        { "Exposure", "Exposure", -20, 20 }, { "CCBrightness", "Brightness", -50, 50 }, { "CCContrast", "Contrast", -50, 100 }, { "CCSaturation", "Saturation", -100, 100 },
        { "BloomIntensity", "Bloom strength", 0, 200 }, { "BloomSize", "Bloom size", 0, 56 }, { "BloomThreshold", "Bloom threshold", 50, 250 }, { "SunRays", "Sun rays", 0, 40 },
        { "BlurSize", "Blur", 0, 40 }, { "DepthBlur", "Depth of field", 0, 100 }, { "DepthFocus", "Focus distance", 5, 300 }, { "ShadowSoftness", "Shadow softness", 0, 100 },
        { "EnvDiffuse", "Ambient light (-1 = game)", -1, 100 }, { "EnvSpecular", "Reflections (-1 = game)", -1, 100 }, { "AirDensity", "Air density", 0, 80 }, { "AirHaze", "Air haze", 0, 100 }, { "AirGlare", "Air glare", 0, 100 },
    }) do
        slider("Visual", item[2], item[1], item[3], item[4], V.refreshVisual)
    end
    color("Visual", "Screen tint", "CCTint", V.refreshVisual)
    color("Visual", "Sun color shift", "ColorShift", V.refreshVisual)

    group("Visual", "World", false)
    option("Visual", "Sky", { "Game", "Default", "Clear", "Sunset", "Night", "Overcast", "Custom" }, "SkyPreset", V.refreshVisual)
    input("Visual", "Sky IDs (1 or 6)", "Asset IDs", "SkyId", V.refreshVisual, function() return config.SkyPreset == "Custom" end)
    toggle("Visual", "Lock time of day", "TimeOverride", V.refreshVisual)
    slider("Visual", "Hour", "TimeValue", 0, 24, V.refreshVisual, function() return config.TimeOverride end)
    option("Visual", "Fog", { "Game", "Off", "Custom" }, "FogMode", V.refreshVisual)
    local function hasFog() return config.FogMode == "Custom" end
    slider("Visual", "Fog start", "FogStart", 0, 2000, V.refreshVisual, hasFog)
    slider("Visual", "Fog end", "FogEnd", 50, 5000, V.refreshVisual, hasFog)
    color("Visual", "Fog color", "FogColor", V.refreshVisual, hasFog)
    toggle("Visual", "Fullbright (may break game rules)", "Fullbright", V.refreshVisual)
    slider("Visual", "Fullbright strength", "FullbrightLevel", 1, 5, V.refreshVisual, function() return config.Fullbright end)

    group("Visual", "Camera and theme", true)
    slider("Visual", "Field of view (0 = game)", "FOV", 0, 150, updateFOVLock)
    slider("Visual", "Aspect ratio % (0 = off)", "AspectPercent", 0, 100, function(value)
        config.AspectRatio = value / 100
        updateAspectRatioLock()
    end)
    option("Visual", "Menu mode", MODE_ORDER, "Theme", function() applyTheme() end)
    local themes = {}
    for _, item in ipairs(COLOR_THEMES) do
        table.insert(themes, item.Name)
    end
    option("Visual", "Color theme", themes, "ColorTheme", function() applyTheme() end)

    currentGroup = nil
    toggle("HUD", "Move widgets", "HudEdit", function(value)
        V.Editing = value
        V.updateHud()
    end)
    slider("HUD", "Widget size %", "HudScale", 60, 160, V.updateHud)
    slider("HUD", "Widget transparency %", "HudTransparency", 0, 90, V.updateHud)
    toggle("HUD", "Stats widget", "ShowStatsHUD", V.updateHud)
    for _, item in ipairs({ { "HudFPS", "FPS" }, { "HudPing", "Ping" }, { "HudUptime", "Uptime" }, { "HudPlayers", "Players" }, { "HudMemory", "Memory" } }) do
        toggle("HUD", "    " .. item[2], item[1], V.updateHud, function() return config.ShowStatsHUD end)
    end
    toggle("HUD", "Keys and CPS", "ShowKeys", V.updateHud)
    toggle("HUD", "Clock", "ShowClock", V.updateHud)

    serverInfo = info("Servers", "Current server")
    action("Servers", "Rejoin this server", "Rejoin", function(item) V.rejoin(item) end)
    option("Servers", "Hop filter", HOP_FILTER_ORDER, "ServerHopFilter")
    slider("Servers", "Max ping (0 = any)", "MaxPing", 0, 500)
    action("Servers", "Server hop", "Hop", function(item)
        runTeleport("Hop", item, "Hop", "...", function()
            local servers, failure = getFilteredServers(config.ServerHopFilter)
            if not servers[1] then return failure or "None" end
            TeleportService:TeleportToPlaceInstance(game.PlaceId, servers[1].id, Players.LocalPlayer)
        end)
    end)
    list("Servers", "Server browser", function()
        local servers, failure = getFilteredServers(config.ServerHopFilter)
        local entries = {}
        for index = 1, math.min(8, #servers) do
            local server = servers[index]
            local ping = server.ping == math.huge and "-" or tostring(math.floor(server.ping))
            table.insert(entries, { Text = string.format("%d/%d  ·  %s ms", server.playing, server.maxPlayers, ping), Run = function(b) teleport(b, game.PlaceId, server.id) end })
        end
        return entries, failure or "No servers found"
    end)
    local function saved(source, removable)
        local entries = {}
        for _, item in ipairs(source) do
            table.insert(entries, {
                Text = tostring(item.Label),
                Run = function(b) teleport(b, item.Place, item.Job) end,
                Remove = removable and function()
                    local index = table.find(source, item)
                    if index then table.remove(source, index) end
                    saveConfig()
                end or nil,
            })
        end
        return entries
    end
    local reloadFavorites = list("Servers", "Favorites", function() return saved(config.Favorites, true) end)
    action("Servers", "Save this server", "Add", function(item)
        if #game.JobId == 0 then
            flashButton(item, "Unavailable", "Add")
            return
        end
        table.insert(config.Favorites, 1, { Place = game.PlaceId, Job = game.JobId, Label = os.date("%d.%m %H:%M") .. "  ·  " .. game.JobId:sub(1, 8) })
        config.Favorites[11] = nil
        saveConfig()
        reloadFavorites()
    end)
    list("Servers", "History", function() return saved(config.History) end)
    list("Servers", "Friends online", function()
        local entries = {}
        for _, friend in ipairs(Players.LocalPlayer:GetFriendsOnline(100)) do
            if friend.PlaceId and friend.GameId then
                table.insert(entries, { Text = friend.DisplayName or friend.UserName, Run = function(b) teleport(b, friend.PlaceId, friend.GameId) end })
            end
        end
        return entries, "No joinable friends"
    end)
    input("Servers", "Join by JobId", "Paste, press Enter", nil, function(value)
        value = value:match("^%s*(.-)%s*$")
        if #value >= 8 then
            pcall(function() TeleportService:TeleportToPlaceInstance(game.PlaceId, value, Players.LocalPlayer) end)
        end
    end)
    action("Servers", "Server ID", "Copy", function(item)
        if #game.JobId == 0 then
            flashButton(item, "Unavailable", "Copy")
            return
        end
        flashButton(item, copyToClipboard(game.JobId) and "Copied" or "Unsupported", "Copy")
    end)
    toggle("Servers", "Auto-rejoin after kick", "AutoRejoin")
    toggle("Servers", "Run after teleport", "AutoExec", V.queueScript)
    input("Servers", "Script link (optional)", "https://...", "ScriptUrl", V.queueScript)

    local _, modeLine = addRow("Hotkeys", "mode pc phone", 34)
    label(modeLine, "Control type", 13, false, { Size = UDim2.new(0.42, 0, 1, 0) })
    local pcButton = button(modeLine, "PC keys", UDim2.new(0, 92, 0, 24), UDim2.new(1, -190, 0.5, -12))
    local phoneButton = button(modeLine, "Phone buttons", UDim2.new(0, 92, 0, 24), UDim2.new(1, -92, 0.5, -12))
    local boardFrame = addRow("Hotkeys", "hotkey add button", 1, function() return config.BindMode ~= "" end)
    local board = make("Frame", { Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, LayoutOrder = 2 }, boardFrame)
    make("UIGridLayout", { CellSize = UDim2.new(0.333, -5, 0, 48), CellPadding = UDim2.new(0, 6, 0, 6), SortOrder = Enum.SortOrder.LayoutOrder }, board)
    make("UIPadding", { PaddingTop = UDim.new(0, 6), PaddingBottom = UDim.new(0, 6) }, board)
    local editor = make("Frame", { Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, LayoutOrder = 4 }, boardFrame)
    make("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 5) }, editor)
    local boardBag, editorBag = {}, {}
    local selected, adding, shown = nil, false, ""

    local drawEditor, drawBoard

    local function reveal()
        task.delay(0.1, function()
            if destroyed or not boardFrame.Visible then return end
            local offset = boardFrame.AbsolutePosition.Y - scroll.AbsolutePosition.Y + scroll.CanvasPosition.Y
            scroll.CanvasPosition = Vector2.new(0, math.max(offset, 0))
        end)
    end

    local function editorRow(index, title)
        local line = make("Frame", { Size = UDim2.new(1, 0, 0, 28), BackgroundTransparency = 1, LayoutOrder = index }, editor)
        if title then label(line, title, 12, true, { Size = UDim2.new(0.42, 0, 1, 0) }) end
        return line
    end

    drawEditor = function()
        disconnectAll(editorBag)
        clearChildren(editor)
        if adding then
            label(editorRow(0), "What do you want to add?", 13, false, { Font = Enum.Font.GothamBold })
            for index, item in ipairs(V.Actions) do
                local line = editorRow(index)
                local pick = button(line, item.Name, UDim2.new(1, 0, 1, 0), nil, editorBag)
                trackConnection(pick.Activated:Connect(function()
                    adding = false
                    selected = V.addBind(item.Id)
                    drawBoard()
                    reveal()
                    V.notify(item.Name .. " added")
                end), editorBag)
            end
            return
        end
        local bind = selected
        if not bind or not table.find(config.Binds, bind) then return end
        local definition = V.action(bind.action)
        if not definition then return end
        label(editorRow(0), definition.Name, 13, false, { Font = Enum.Font.GothamBold })
        if definition.Value then
            local line = editorRow(1, definition.Hint)
            local box = field(line, UDim2.new(0.58, 0, 0, 24), UDim2.new(0.42, 0, 0, 2))
            box.Text = bind.value
            trackConnection(box.FocusLost:Connect(function()
                if tonumber(box.Text) then bind.value = box.Text end
                saveConfig()
                V.updateBinds()
                drawBoard()
            end), editorBag)
        end
        if config.BindMode == "PC" then
            local line = editorRow(2, "Key")
            local key = button(line, bind.key == "None" and "Press to set" or bind.key, UDim2.new(0.58, 0, 0, 24), UDim2.new(0.42, 0, 0, 2), editorBag)
            trackConnection(key.Activated:Connect(function()
                V.Binding = bind
                key.Text = "Press a key..."
            end), editorBag)
        else
            local line = editorRow(2, "Size")
            local text = label(line, tostring(bind.size), 12, false, { Size = UDim2.new(0, 40, 1, 0), Position = UDim2.new(0.42, 36, 0, 0), TextXAlignment = Enum.TextXAlignment.Center })
            for _, step in ipairs({ { "-", -6, 0 }, { "+", 6, 80 } }) do
                local change = button(line, step[1], UDim2.new(0, 30, 0, 24), UDim2.new(0.42, step[3], 0, 2), editorBag)
                trackConnection(change.Activated:Connect(function()
                    bind.size = math.clamp(bind.size + step[2], 36, 110)
                    text.Text = tostring(bind.size)
                    saveConfig()
                    V.updateBinds()
                end), editorBag)
            end
            local move = button(editorRow(3), "Place on screen (close menu, drag, press Save)", UDim2.new(1, 0, 1, 0), nil, editorBag)
            trackConnection(move.Activated:Connect(function()
                V.Moving = true
                V.updateBinds()
                V.notify("Close the menu, drag, then tap Save")
            end), editorBag)
        end
        local delete = button(editorRow(4), "Delete", UDim2.new(1, 0, 1, 0), nil, editorBag)
        trackConnection(delete.Activated:Connect(function()
            V.removeBind(bind)
            selected = nil
            drawBoard()
        end), editorBag)
    end

    drawBoard = function()
        disconnectAll(boardBag)
        clearChildren(board)
        for index, bind in ipairs(config.Binds) do
            local definition = V.action(bind.action)
            if definition then
                local detail = config.BindMode == "PC" and (bind.key == "None" and "no key" or bind.key) or ("size " .. bind.size)
                if definition.Value then detail = bind.value .. "  ·  " .. detail end
                local tile = button(board, definition.Name .. "\n" .. detail, UDim2.new(), nil, boardBag)
                tile.LayoutOrder = index
                trackConnection(tile.Activated:Connect(function()
                    adding = false
                    selected = bind
                    drawEditor()
                    refreshCustomUIState()
                    reveal()
                end), boardBag)
            end
        end
        local plus = button(board, "+  Add", UDim2.new(), nil, boardBag)
        plus.LayoutOrder = 1000
        trackConnection(plus.Activated:Connect(function()
            adding = not adding
            selected = nil
            drawEditor()
            refreshCustomUIState()
            reveal()
        end), boardBag)
        drawEditor()
        refreshCustomUIState()
    end

    local function setMode(mode)
        config.BindMode = mode
        V.Moving = false
        saveConfig()
        V.updateBinds()
        refreshCustomUIState()
    end
    trackConnection(pcButton.Activated:Connect(function() setMode("PC") end))
    trackConnection(phoneButton.Activated:Connect(function() setMode("Phone") end))
    table.insert(ui.Refresh, function()
        local signature = config.BindMode
        for _, bind in ipairs(config.Binds) do
            signature = signature .. "|" .. bind.id .. bind.key .. bind.value .. bind.size
        end
        if signature ~= shown then
            shown = signature
            drawBoard()
        end
    end)

    slider("Settings", "Menu size %", "MenuScale", 80, 120)
    toggle("Settings", "Notifications", "Notifications")
    toggle("Settings", "Per-game config", "PerGameConfig", V.switchProfile)
    action("Settings", "Export config", "Copy", function(item)
        flashButton(item, copyToClipboard(HttpService:JSONEncode(config)) and "Copied" or "Unsupported", "Copy")
    end)
    input("Settings", "Import config", "Paste, press Enter", nil, function(code)
        local ok, data = pcall(function() return HttpService:JSONDecode(code) end)
        if not ok or type(data) ~= "table" then
            V.notify("Invalid config")
            return
        end
        local link, autoRun, perGame = config.ScriptUrl, config.AutoExec, config.PerGameConfig
        mergeKnown(config, data)
        config.ScriptUrl, config.AutoExec, config.PerGameConfig = link, autoRun, perGame
        sanitizeConfig(config)
        saveConfig()
        V.applyAll()
        V.notify("Config imported")
    end)
    local armed = false
    action("Settings", "Reset to defaults", "Reset", function(item)
        if not armed then
            armed = true
            item.Text = "Confirm?"
            task.delay(3, function()
                armed = false
                if item.Parent then item.Text = "Reset" end
            end)
            return
        end
        armed = false
        item.Text = "Reset"
        local perGame = config.PerGameConfig
        mergeKnown(config, deepCopy(DEFAULT_CONFIG))
        config.PerGameConfig = perGame
        saveConfig()
        V.applyAll()
    end)

    table.insert(ui.Refresh, function()
        local palette = getActivePalette()
        for _, item in ipairs(paints) do
            item[1][item[2]] = palette[item[3]]
        end
        for name, nav in pairs(navButtons) do
            local active = name == currentTab
            nav.Button.BackgroundColor3 = palette.Button
            nav.Button.BackgroundTransparency = active and 0 or 1
            nav.Image.ImageColor3 = active and palette.Accent or palette.MutedText
            nav.Short.TextColor3 = active and palette.Accent or palette.MutedText
            nav.Name.TextColor3 = active and palette.Text or palette.MutedText
        end
        pcButton.BackgroundColor3 = config.BindMode == "PC" and palette.Accent or palette.Button
        pcButton.TextColor3 = config.BindMode == "PC" and palette.AccentText or palette.Text
        phoneButton.BackgroundColor3 = config.BindMode == "Phone" and palette.Accent or palette.Button
        phoneButton.TextColor3 = config.BindMode == "Phone" and palette.AccentText or palette.Text
        scale.Scale = config.MenuScale / 100
        root.Size = UDim2.new(100 / config.MenuScale, -12, 100 / config.MenuScale, -8)
        scroll.ScrollBarImageColor3 = palette.MutedText
        notes.ScrollBarImageColor3 = palette.MutedText
        filter()
    end)

    local fitting = false
    local function fit()
        if destroyed or fitting or not pageView.Parent then return end
        fitting = true
        local view = pageView:IsA("ScrollingFrame") and pageView.AbsoluteWindowSize or pageView.AbsoluteSize
        local height = math.max(math.floor(view.Y) - 4, 220)
        if math.abs(page.Size.Y.Offset - height) > 2 then page.Size = UDim2.new(1, 0, 0, height) end
        local narrow = view.X > 0 and view.X < 520
        local width = narrow and 42 or 124
        side.Size = UDim2.new(0, width, 1, 0)
        edge.Position = UDim2.new(0, width, 0, 0)
        body.Position = UDim2.new(0, width + 9, 0, 0)
        body.Size = UDim2.new(1, -width - 9, 1, 0)
        for _, nav in pairs(navButtons) do
            nav.Name.Visible = not narrow
        end
        if page.Visible and pageView:IsA("ScrollingFrame") then
            pageView.CanvasPosition = Vector2.new()
            pageView.CanvasSize = UDim2.new()
        end
        fitting = false
    end
    trackConnection(pageView:GetPropertyChangedSignal("AbsoluteSize"):Connect(fit))
    trackConnection(page:GetPropertyChangedSignal("Visible"):Connect(fit))

    task.spawn(function()
        while not destroyed do
            if page.Visible then
                pcall(function()
                    local hour = tonumber(os.date("%H"))
                    local word = (hour >= 5 and hour < 12) and "Good morning" or (hour >= 12 and hour < 18) and "Good afternoon" or (hour >= 18 and hour < 23) and "Good evening" or "Good night"
                    greeting.Text = word .. ", " .. Players.LocalPlayer.DisplayName
                    clock.Text = os.date("%H:%M:%S  ·  %d.%m.%Y")
                    local values = { "Game: " .. gameName, "Executor: " .. executor, "Device: " .. deviceType(), "Ping: " .. getPing(), "Players: " .. getPlayerCount(), "Uptime: " .. getUptime() }
                    for index, fact in ipairs(facts) do
                        fact.Text = values[index]
                    end
                    serverInfo.Text = getPing() .. "  ·  " .. getPlayerCount() .. "  ·  " .. getUptime()
                end)
            end
            task.wait(1)
        end
    end)

    page.Parent = parent
    fit()
    refreshCustomUIState()
    return page, fit
end
end


refreshCustomUIState = function()
    if destroyed then return end
    local palette = getActivePalette()

    for part in pairs(iconTintParts) do
        if part.Parent and part:IsA("Frame") then
            part.BackgroundColor3 = palette.Icon
        end
    end

    for obj, role in pairs(customRoleMap) do
        if obj.Parent then
            if role == "PrimaryText" and (obj:IsA("TextLabel") or obj:IsA("TextButton")) then
                obj.TextColor3 = palette.Text
            elseif role == "MutedText" and obj:IsA("TextLabel") then
                obj.TextColor3 = palette.MutedText
            elseif role == "Divider" and obj:IsA("Frame") then
                obj.BackgroundColor3 = palette.Border
            elseif role == "Card" and obj:IsA("Frame") then
                obj.BackgroundColor3 = palette.Surface
            elseif role == "SurfaceButton" and (obj:IsA("TextButton") or obj:IsA("Frame")) then
                obj.BackgroundColor3 = palette.Button
                if obj:IsA("TextButton") then
                    obj.TextColor3 = palette.Text
                end
            elseif role == "AccentButton" and obj:IsA("TextButton") then
                obj.BackgroundColor3 = palette.Accent
                obj.TextColor3 = palette.AccentText
            elseif role == "BorderStroke" and obj:IsA("UIStroke") then
                obj.Color = palette.Border
            elseif role == "InputBox" and obj:IsA("TextBox") then
                obj.BackgroundColor3 = palette.Surface
                obj.TextColor3 = palette.Text
                obj.PlaceholderColor3 = palette.MutedText
            end
        end
    end

    for _, callback in ipairs(ui.Refresh) do
        callback()
    end
    styleExitButton()
end

local applyThemeToObject

local function withTheming(callback)
    local previous = isApplyingTheme
    isApplyingTheme = true
    local ok, err = pcall(callback)
    isApplyingTheme = previous
    if not ok then
        warn("VantaHub theme error: " .. tostring(err))
    end
end

local function releaseThemeWatcher(obj)
    local list = themeWatchers[obj]
    if list then
        themeWatchers[obj] = nil
        watchedThemeObjects[obj] = nil
        disconnectAll(list)
    end
end

local function watchThemeObject(obj, mode)
    if watchedThemeObjects[obj] or destroyed then return end
    local properties = {}
    if obj:IsA("UIStroke") then
        properties = { "Color" }
    elseif obj:IsA("GuiObject") then
        properties = { "BackgroundColor3", "BackgroundTransparency" }
        if obj:IsA("TextLabel") or obj:IsA("TextButton") or obj:IsA("TextBox") then
            table.insert(properties, "TextColor3")
        elseif obj:IsA("ImageLabel") or obj:IsA("ImageButton") then
            table.insert(properties, "ImageColor3")
            table.insert(properties, "ImageTransparency")
        elseif obj:IsA("ScrollingFrame") then
            table.insert(properties, "ScrollBarImageColor3")
        end
    end
    if #properties == 0 then return end
    watchedThemeObjects[obj] = mode

    local function reapply()
        if destroyed or isApplyingTheme or not obj.Parent then return end
        withTheming(function()
            applyThemeToObject(obj, getActivePalette(), mode, true)
        end)
    end

    local list = {}
    themeWatchers[obj] = list
    for _, property in ipairs(properties) do
        trackConnection(obj:GetPropertyChangedSignal(property):Connect(reapply), list)
    end
    trackConnection(obj.Destroying:Connect(function()
        releaseThemeWatcher(obj)
    end), list)
end

local function luminance(c)
    return (c.R + c.G + c.B) / 3
end

local function isBlueAccent(c)
    return c.B > 0.6 and c.B - c.R > 0.3
end

local function isAccentSurface(obj)
    local current = obj.Parent
    for _ = 1, 4 do
        if not current or not current:IsA("GuiObject") then return false end
        local entry = originalColors[current]
        local color = nil
        if current.BackgroundTransparency < 0.5 then
            color = entry and entry.BackgroundColor3 or current.BackgroundColor3
        elseif (current:IsA("ImageLabel") or current:IsA("ImageButton")) and current.ScaleType == Enum.ScaleType.Slice and current.ImageTransparency < 0.5 then
            color = entry and entry.ImageColor3 or current.ImageColor3
        end
        if color then
            return not isNeutralColor(color) or luminance(color) >= 0.75
        end
        current = current.Parent
    end
    return false
end

local function surfaceColor(color, transparency, palette, isTopBar)
    if not isNeutralColor(color) then
        return isBlueAccent(color) and palette.Accent or nil
    end
    local level = luminance(color)
    if level < 0.13 then return isTopBar and palette.Surface or palette.Background end
    if level < 0.21 then return palette.Surface end
    if level < 0.45 then return palette.Button end
    if level < 0.75 then return palette.Border end
    return transparency >= 0.7 and palette.Text or palette.Accent
end

local function contentColor(obj, color, palette, normal)
    if not isNeutralColor(color) then return nil end
    local level = luminance(color)
    if level >= 0.75 then
        return isAccentSurface(obj) and palette.AccentText or normal
    end
    if level >= 0.3 then return palette.MutedText end
    return palette.AccentText
end

local function paint(obj, property, color)
    local entry = originalColors[obj]
    if not entry or entry[property] == nil then return end
    local target = color or entry[property]
    local record = appliedColors[obj]
    if not record then
        record = {}
        appliedColors[obj] = record
    end
    record[property] = target
    if obj[property] ~= target then
        obj[property] = target
    end
end

applyThemeToObject = function(obj, palette, mode, skipWatch)
    if not obj or not obj.Parent then return end
    if customControlledObjects[obj] then return end
    if isAvatarOrViewport(obj) or isBadgeOrStatus(obj) then return end

    snapshotOriginalColors(obj)
    local entry = originalColors[obj]
    if not entry then return end

    local record = appliedColors[obj]
    if record then
        for property, value in pairs(record) do
            if obj[property] ~= value then
                entry[property] = obj[property]
                record[property] = nil
            end
        end
    end

    local isTopBar = mode == "TopBar" or mode == "GameTopBar"

    if obj.Name == "TabSelection" then
        if obj:IsA("Frame") then
            paint(obj, "BackgroundColor3", palette.Accent)
        elseif obj:IsA("ImageLabel") then
            paint(obj, "ImageColor3", palette.Accent)
        end
    elseif obj:IsA("UIStroke") then
        local color = entry.Color
        if isNeutralColor(color) then
            paint(obj, "Color", luminance(color) >= 0.75 and palette.SelectionBorder or palette.Border)
        else
            paint(obj, "Color", isBlueAccent(color) and palette.Accent or nil)
        end
    elseif obj:IsA("GuiObject") then
        if obj.BackgroundTransparency < 0.99 and entry.BackgroundColor3 then
            paint(obj, "BackgroundColor3", surfaceColor(entry.BackgroundColor3, obj.BackgroundTransparency, palette, isTopBar))
        end
        if entry.TextColor3 then
            paint(obj, "TextColor3", contentColor(obj, entry.TextColor3, palette, palette.Text))
        end
        if entry.ImageColor3 and obj.ImageTransparency < 0.99 then
            if obj.ScaleType == Enum.ScaleType.Slice then
                paint(obj, "ImageColor3", surfaceColor(entry.ImageColor3, obj.ImageTransparency, palette, isTopBar))
            elseif luminance(entry.ImageColor3) >= 0.3 then
                paint(obj, "ImageColor3", contentColor(obj, entry.ImageColor3, palette, palette.Icon))
            end
        end
        if entry.ScrollBarImageColor3 then
            paint(obj, "ScrollBarImageColor3", palette.MutedText)
        end
    end

    if not skipWatch and (isTopBar or obj:IsA("GuiButton") or (obj.Parent and obj.Parent:IsA("GuiButton"))) then
        watchThemeObject(obj, mode)
    end
end

local function restoreAllOriginalColors()
    for obj in pairs(themeWatchers) do
        releaseThemeWatcher(obj)
    end
    withTheming(function()
        for obj, entry in pairs(originalColors) do
            for property, value in pairs(entry) do
                pcall(function() obj[property] = value end)
            end
        end
    end)
    table.clear(originalColors)
    table.clear(appliedColors)
    table.clear(watchedThemeObjects)
    table.clear(boundContainers)
    table.clear(trackedTopbarObjects)
    table.clear(trackedRobloxGuiObjects)
end

local function restoreOriginalTabLayouts()
    if gridLayoutRef and gridLayoutRef.Parent and originalGridCellSize then
        pcall(function()
            gridLayoutRef.CellSize = originalGridCellSize
        end)
    end
    if listLayoutRef and listLayoutRef.Parent then
        pcall(function() listLayoutRef.SortOrder = originalSortOrder end)
    end
    listLayoutRef = nil
    gridLayoutRef = nil
    originalGridCellSize = nil

    for tabObj, saved in pairs(originalTabLayouts) do
        if tabObj and tabObj.Parent then
            pcall(function()
                tabObj.Size = saved.Size
                tabObj.Position = saved.Position
                tabObj.LayoutOrder = saved.LayoutOrder
                tabObj.Visible = saved.Visible
            end)
        end
    end
    table.clear(originalTabLayouts)
end

env.VantaHubState = {
    Config = config,
    Cleanup = function()
        if destroyed then return end
        destroyed = true
        activeSliderDrag = nil
        disconnectAll(connections)
        setAntiAFKEnabled(false)
        stopFOVLock()
        unbindAspectRatio()
        V.stopBinds()
        V.stopOverlays()
        V.stopWorld()
        applyNoRenderMode("Off")
        for _, holder in ipairs({ noRender.Overlay or false, noRender.Exit or false }) do
            if holder then holder.Gui:Destroy() end
        end
        if restoreNativePage then pcall(restoreNativePage) end
        if vantaTab then pcall(function() vantaTab:Destroy() end) end
        if vantaPage then pcall(function() vantaPage:Destroy() end) end
        restoreOriginalTabLayouts()
        restoreAllOriginalColors()
        if fpsState.Modified then
            callFPSCap(fpsState.Original or 60)
        end
        table.clear(customControlledObjects)
        table.clear(customRoleMap)
        table.clear(iconTintParts)
        table.clear(uiAnchors)
        table.clear(pendingTeleports)
        table.clear(serverCache)
        table.clear(ui.Refresh)
        env.VantaHubState = nil
    end,
}

startTeleportMonitoring()
V.loadIcons()
V.applyAll()
V.recordHistory()

task.spawn(function()
    local last = resolveSystemTheme()
    while not destroyed do
        task.wait(2)
        if not destroyed and config.Theme == "System" then
            local current = resolveSystemTheme()
            if current ~= last then
                last = current
                if applyTheme then applyTheme() else refreshCustomUIState() end
            end
        end
    end
end)

local function findMenuContainer()
    local robloxGui = CoreGui:FindFirstChild("RobloxGui")
    if robloxGui then
        local clippingShield = robloxGui:FindFirstChild("SettingsClippingShield")
        if clippingShield then
            local shield = clippingShield:FindFirstChild("SettingsShield")
            local menu = shield and shield:FindFirstChild("MenuContainer")
            if menu then return menu end
        end
        local legacyOuter = robloxGui:FindFirstChild("SettingsShield")
        if legacyOuter then
            local legacyInner = legacyOuter:FindFirstChild("SettingsShield")
            local menu = legacyInner and legacyInner:FindFirstChild("MenuContainer")
            if menu then return menu end
        end
        local fallbackMenu = robloxGui:FindFirstChild("MenuContainer", true)
        if fallbackMenu then return fallbackMenu end
    end
    return CoreGui:FindFirstChild("MenuContainer", true)
end

local function findTabsContainerAndSource(menuContainer)
    for _, name in ipairs(KNOWN_TAB_NAMES) do
        local found = menuContainer:FindFirstChild(name, true)
        if found and found:IsA("GuiObject") and found.Parent and found.Name ~= "Vanta" then
            return found.Parent, found
        end
    end
    local hubNames = { "HubBarContainer", "TabsContainer", "HubBar" }
    for _, name in ipairs(hubNames) do
        local container = menuContainer:FindFirstChild(name, true)
        if container and container:IsA("GuiObject") then
            for _, child in ipairs(container:GetChildren()) do
                if child:IsA("GuiButton") and child.Name ~= "Vanta" then
                    return container, child
                end
            end
            for _, desc in ipairs(container:GetDescendants()) do
                if desc:IsA("GuiButton") and desc.Name ~= "Vanta" and desc.Parent and desc.Parent:IsA("GuiObject") then
                    return desc.Parent, desc
                end
            end
        end
    end
    return nil, nil
end

local function findPageContainers(menuContainer)
    local inner = menuContainer:FindFirstChild("PageViewInnerFrame", true)
    local pageView = nil
    if inner and inner.Parent and inner.Parent:IsA("ScrollingFrame") then
        pageView = inner.Parent
    else
        local clipper = menuContainer:FindFirstChild("PageViewClipper", true)
        pageView = (clipper and clipper:FindFirstChild("PageView")) or menuContainer:FindFirstChild("PageView", true)
        if not inner and pageView then
            inner = pageView:FindFirstChild("PageViewInnerFrame") or pageView
        end
    end
    return pageView, inner
end

local function isTabChild(obj)
    if not obj or not obj:IsA("GuiObject") then return false end
    if obj.Name == "TabSelection" or obj.Name == "Divider" then return false end
    if obj == vantaTab then return true end
    if obj:IsA("GuiButton") then return true end
    if obj.Name:lower():find("tab") then return true end
    if obj:FindFirstChildWhichIsA("GuiButton", true) then return true end
    return false
end

local function hasFlexLayout(container, tabs)
    local listLayout = container:FindFirstChildWhichIsA("UIListLayout")
    if listLayout then
        local ok, flex = pcall(function() return listLayout.HorizontalFlex end)
        if ok and flex ~= nil and flex ~= Enum.UIFlexAlignment.None then return true end
    end
    for _, tabObj in ipairs(tabs) do
        if tabObj:FindFirstChildWhichIsA("UIFlexItem") then return true end
    end
    return false
end

local function setTabSelectionVisual(tabObj, selected)
    if not tabObj then return end
    local sel = tabObj:FindFirstChild("TabSelection", true)
    if sel and sel:IsA("GuiObject") then
        sel.Visible = selected
    end
end

local function getClickablesFromTab(tabObj)
    local result = {}
    if not tabObj then return result end
    if tabObj:IsA("GuiButton") then
        table.insert(result, tabObj)
    end
    for _, desc in ipairs(tabObj:GetDescendants()) do
        if desc:IsA("GuiButton") then
            table.insert(result, desc)
        end
    end
    return result
end

local function sampleNativeTabFont(sourceTab)
    local fontFace = nil
    local textSize = 15
    for _, desc in ipairs(sourceTab:GetDescendants()) do
        if desc:IsA("TextLabel") or desc:IsA("TextButton") then
            local lower = desc.Name:lower()
            if (lower:find("title") or lower:find("label") or not lower:find("icon")) and #desc.Text >= 3 then
                local ok, face = pcall(function() return desc.FontFace end)
                if ok and face then fontFace = face end
                if desc.TextSize and desc.TextSize >= 12 and desc.TextSize <= 20 then
                    textSize = desc.TextSize
                end
                break
            end
        end
    end
    return fontFace, textSize
end

local function isNamedTopbarGui(gui)
    if not gui or not gui:IsA("ScreenGui") then return false end
    local lower = gui.Name:lower()
    return lower:find("topbar") ~= nil or lower == "topbarstandard" or lower == "topbarcentered"
end

local function isTopbarButtonCandidate(obj)
    if not obj or not obj:IsA("GuiObject") or not obj.Visible then return false end
    local screenGui = obj:FindFirstAncestorWhichIsA("ScreenGui")
    if not screenGui or not screenGui.Enabled then return false end
    local pos = obj.AbsolutePosition
    local sz = obj.AbsoluteSize
    if sz.X < 24 or sz.Y < 24 or sz.Y > 56 or sz.X > 220 then return false end
    if pos.Y < -60 or pos.Y > 64 then return false end
    local hasCorner = obj:FindFirstChildWhichIsA("UICorner") ~= nil
    local isBtn = obj:IsA("GuiButton") or obj:FindFirstChildWhichIsA("GuiButton") ~= nil
    if not (isBtn and (hasCorner or obj:IsA("ImageButton"))) then return false end
    if obj.BackgroundTransparency >= 0.99 and (not obj:IsA("ImageButton") or obj.ImageTransparency >= 0.99) then return false end
    return true
end

local function buildCrispSlidersIcon(parent)
    local holder = make("Frame", { Name = "VantaSlidersIcon", Size = UDim2.new(0, 20, 0, 20), LayoutOrder = 1, BackgroundTransparency = 1, ZIndex = 6 }, parent)
    for _, bar in ipairs({ { Y = 3, X = 12 }, { Y = 9, X = 4 }, { Y = 15, X = 11 } }) do
        local line = make("Frame", { Size = UDim2.new(0, 18, 0, 2), Position = UDim2.new(0, 1, 0, bar.Y), ZIndex = 6 }, holder)
        local knob = make("Frame", { Size = UDim2.new(0, 5, 0, 5), Position = UDim2.new(0, bar.X, 0, bar.Y - 1), ZIndex = 7 }, holder)
        for _, part in ipairs({ line, knob }) do
            iconTintParts[part] = true
            corner(part, UDim.new(1, 0))
        end
    end
end

task.spawn(function()
    local MenuContainer, TabsContainer, sourceTab, PageView, PageViewInnerFrame

    while not destroyed do
        MenuContainer = findMenuContainer()
        if MenuContainer then
            TabsContainer, sourceTab = findTabsContainerAndSource(MenuContainer)
            PageView, PageViewInnerFrame = findPageContainers(MenuContainer)
            if TabsContainer and sourceTab and PageViewInnerFrame then break end
        end
        task.wait(0.25)
    end
    if destroyed then return end

    local function themeTree(root, mode, skipWatch)
        local palette = getActivePalette()
        applyThemeToObject(root, palette, mode, skipWatch)
        for _, desc in ipairs(root:GetDescendants()) do
            applyThemeToObject(desc, palette, mode, skipWatch)
        end
    end

    local pending, pendingModes, working = {}, {}, false

    local function queueTheme(obj, mode)
        if destroyed or pendingModes[obj] then return end
        pendingModes[obj] = mode
        table.insert(pending, obj)
        if working then return end
        working = true
        task.spawn(function()
            local index = 1
            while index <= #pending and not destroyed do
                withTheming(function()
                    for _ = 1, 120 do
                        local item = pending[index]
                        if not item then break end
                        index = index + 1
                        local itemMode = pendingModes[item]
                        pendingModes[item] = nil
                        if item.Parent then
                            pcall(applyThemeToObject, item, getActivePalette(), itemMode, false)
                        end
                    end
                end)
                task.wait()
            end
            table.clear(pending)
            table.clear(pendingModes)
            working = false
        end)
    end

    local function queueTree(root, mode)
        queueTheme(root, mode)
        for _, desc in ipairs(root:GetDescendants()) do
            queueTheme(desc, mode)
        end
    end

    local function bindThemedContainer(container, mode)
        if boundContainers[container] or destroyed then return end
        boundContainers[container] = mode
        queueTree(container, mode)
        trackConnection(container.DescendantAdded:Connect(function(desc)
            queueTheme(desc, mode)
        end))
    end

    local function scanPlayerGuiTopbarButtons(playerGui)
        if destroyed then return end
        withTheming(function()
            for _, gui in ipairs(playerGui:GetChildren()) do
                if isNamedTopbarGui(gui) then
                    bindThemedContainer(gui, "GameTopBar")
                elseif gui:IsA("ScreenGui") and gui.Enabled and gui.Name:sub(1, 5) ~= "Vanta" then
                    for _, desc in ipairs(gui:GetDescendants()) do
                        if not trackedTopbarObjects[desc] and isTopbarButtonCandidate(desc) then
                            trackedTopbarObjects[desc] = true
                            themeTree(desc, "GameTopBar", false)
                        end
                    end
                end
            end
        end)
    end

    local queued = false

    local function themeMenu()
        if destroyed or queued then return end
        queued = true
        task.delay(0.25, function()
            queued = false
            if not destroyed and MenuContainer.Parent then queueTree(MenuContainer, "Menu") end
        end)
    end

    applyTheme = function()
        if destroyed then return end
        if MenuContainer.Parent then queueTree(MenuContainer, "Menu") end
        for container, mode in pairs(boundContainers) do
            if container.Parent then queueTree(container, mode) end
        end
        local lp = Players.LocalPlayer
        local playerGui = lp and lp:FindFirstChildOfClass("PlayerGui")
        if playerGui then
            for obj in pairs(trackedTopbarObjects) do
                if obj.Parent then queueTree(obj, "GameTopBar") end
            end
            scanPlayerGuiTopbarButtons(playerGui)
        end
        V.updateHud()
        V.updateBinds()
        refreshCustomUIState()
    end

    trackConnection(PageViewInnerFrame.ChildAdded:Connect(themeMenu))
    pcall(function() trackConnection(GuiService.MenuOpened:Connect(themeMenu)) end)

    local existingTopBar = CoreGui:FindFirstChild("TopBarApp")
    if existingTopBar then bindThemedContainer(existingTopBar, "TopBar") end
    trackConnection(CoreGui.ChildAdded:Connect(function(child)
        if child.Name == "TopBarApp" then bindThemedContainer(child, "TopBar") end
    end))

    task.spawn(function()
        while not Players.LocalPlayer do
            if destroyed then return end
            task.wait(0.1)
        end
        local playerGui = Players.LocalPlayer:WaitForChild("PlayerGui", 15)
        if destroyed or not playerGui then return end
        scanPlayerGuiTopbarButtons(playerGui)
        trackConnection(playerGui.ChildAdded:Connect(function(child)
            if isNamedTopbarGui(child) then
                bindThemedContainer(child, "GameTopBar")
            elseif child:IsA("ScreenGui") then
                task.delay(0.4, function() scanPlayerGuiTopbarButtons(playerGui) end)
            end
        end))
        task.delay(1.5, function() scanPlayerGuiTopbarButtons(playerGui) end)
    end)

    snapshotOriginalColors(MenuContainer)
    for _, desc in ipairs(MenuContainer:GetDescendants()) do
        snapshotOriginalColors(desc)
    end

    local staleTab = TabsContainer:FindFirstChild("Vanta")
    if staleTab then staleTab:Destroy() end
    local stalePage = PageViewInnerFrame:FindFirstChild("VantaPage")
    if stalePage then stalePage:Destroy() end

    local isRelayouting = false

    local function updateTabTitleFit()
        if destroyed or not vantaTab.Parent then return end
        local width = vantaTab.AbsoluteSize.X
        if width > 0 then vantaTitleLabel.Visible = width >= 72 end
    end

    local TAB_RANKS = {
        { Rank = 1, Keys = { "player", "people" } },
        { Rank = 2, Keys = { "settings" } },
        { Rank = 3, Keys = { "capture", "gallery", "record" } },
        { Rank = 4, Keys = { "report" } },
    }

    local function tabRank(tabObj)
        if tabObj == vantaTab then return 6 end
        local lowered = tabObj.Name:lower()
        for _, item in ipairs(TAB_RANKS) do
            for _, key in ipairs(item.Keys) do
                if lowered:find(key, 1, true) then return item.Rank end
            end
        end
        return 5
    end

    local function isHelpTab(tabObj)
        return tabObj ~= vantaTab and tabObj.Name:lower():find("help", 1, true) ~= nil
    end

    local function sortTabs(list)
        table.sort(list, function(a, b)
            local rankA, rankB = tabRank(a), tabRank(b)
            if rankA ~= rankB then return rankA < rankB end
            return a.Name < b.Name
        end)
    end

    local function saveTabLayout(tabObj)
        if tabObj ~= vantaTab and not originalTabLayouts[tabObj] then
            originalTabLayouts[tabObj] = { Size = tabObj.Size, Position = tabObj.Position, LayoutOrder = tabObj.LayoutOrder, Visible = tabObj.Visible }
        end
    end

    local function getTabs()
        local list = {}
        for _, child in ipairs(TabsContainer:GetChildren()) do
            if isTabChild(child) then table.insert(list, child) end
        end
        sortTabs(list)
        return list
    end

    local function relayoutTabs()
        if destroyed or isRelayouting or not TabsContainer.Parent then return end
        isRelayouting = true
        local visibleTabs = {}
        for index, tabObj in ipairs(getTabs()) do
            saveTabLayout(tabObj)
            if tabObj.LayoutOrder ~= index then tabObj.LayoutOrder = index end
            if isHelpTab(tabObj) then
                if tabObj.Visible then tabObj.Visible = false end
            elseif tabObj.Visible then
                table.insert(visibleTabs, tabObj)
            end
        end
        local count = #visibleTabs
        if count > 0 then
            local listLayout = TabsContainer:FindFirstChildWhichIsA("UIListLayout")
            local gridLayout = TabsContainer:FindFirstChildWhichIsA("UIGridLayout")
            if listLayout and listLayout.SortOrder ~= Enum.SortOrder.LayoutOrder then
                listLayoutRef = listLayout
                originalSortOrder = listLayout.SortOrder
                listLayout.SortOrder = Enum.SortOrder.LayoutOrder
            end
            if gridLayout then
                if not gridLayoutRef then
                    gridLayoutRef = gridLayout
                    originalGridCellSize = gridLayout.CellSize
                end
                local gap = gridLayout.CellPadding.X
                gridLayout.CellSize = UDim2.new((1 - gap.Scale * (count - 1)) / count, -math.ceil(gap.Offset * (count - 1) / count), gridLayout.CellSize.Y.Scale, gridLayout.CellSize.Y.Offset)
            elseif not hasFlexLayout(TabsContainer, visibleTabs) then
                local gap = listLayout and listLayout.Padding or UDim.new(0, 0)
                local widthScale = (1 - gap.Scale * (count - 1)) / count
                local widthOffset = -math.ceil(gap.Offset * (count - 1) / count)
                for i, tabObj in ipairs(visibleTabs) do
                    saveTabLayout(tabObj)
                    tabObj.Size = UDim2.new(widthScale, widthOffset, tabObj.Size.Y.Scale, tabObj.Size.Y.Offset)
                    if not listLayout then
                        tabObj.Position = UDim2.new((i - 1) / count, 0, tabObj.Position.Y.Scale, tabObj.Position.Y.Offset)
                    end
                end
            else
                if not vantaTab:FindFirstChildWhichIsA("UIFlexItem") then
                    local flexItem = Instance.new("UIFlexItem")
                    flexItem.FlexMode = Enum.UIFlexMode.Fill
                    flexItem.Parent = vantaTab
                end
                vantaTab.Size = UDim2.new(0, 108, sourceTab.Size.Y.Scale, sourceTab.Size.Y.Offset)
            end
        end
        isRelayouting = false
        updateTabTitleFit()
    end

    local sampledFontFace, sampledTextSize = sampleNativeTabFont(sourceTab)

    vantaTab = sourceTab:Clone()
    vantaTab.Name = "Vanta"
    vantaTab.Visible = true
    vantaTab.Active = true
    if vantaTab:IsA("TextButton") then vantaTab.Text = "" end
    for _, child in ipairs(vantaTab:GetChildren()) do
        if child:IsA("BaseScript") or not (child.Name == "TabSelection" or isAnyClass(child, { "UIFlexItem", "UICorner", "UIStroke", "UISizeConstraint", "UIPadding" })) then
            child:Destroy()
        end
    end

    if not vantaTab:FindFirstChild("TabSelection") then
        local selection = Instance.new("Frame")
        selection.Name = "TabSelection"
        selection.Size = UDim2.new(1, -12, 0, 3)
        selection.Position = UDim2.new(0, 6, 1, -3)
        selection.BorderSizePixel = 0
        selection.ZIndex = 8
        selection.Parent = vantaTab
        corner(selection, UDim.new(1, 0))
    end

    local tabContent = make("Frame", { Name = "VantaTabContent", Size = UDim2.new(1, 0, 1, 0), BackgroundTransparency = 1, ZIndex = 5 }, vantaTab)
    make("UIListLayout", {
        FillDirection = Enum.FillDirection.Horizontal,
        HorizontalAlignment = Enum.HorizontalAlignment.Center,
        VerticalAlignment = Enum.VerticalAlignment.Center,
        SortOrder = Enum.SortOrder.LayoutOrder,
        Padding = UDim.new(0, 7),
    }, tabContent)
    buildCrispSlidersIcon(tabContent)
    vantaTitleLabel = make("TextLabel", {
        Name = "VantaTitle",
        LayoutOrder = 2,
        Size = UDim2.new(0, 0, 1, 0),
        AutomaticSize = Enum.AutomaticSize.X,
        BackgroundTransparency = 1,
        Text = "Vanta",
        Font = Enum.Font.GothamSemibold,
        TextSize = sampledTextSize,
        TextXAlignment = Enum.TextXAlignment.Left,
        ZIndex = 6,
    }, tabContent, "PrimaryText")
    if sampledFontFace then
        pcall(function() vantaTitleLabel.FontFace = sampledFontFace end)
    end

    for _, tabObj in ipairs(getTabs()) do
        saveTabLayout(tabObj)
    end

    setTabSelectionVisual(vantaTab, false)
    vantaTab.Parent = TabsContainer
    trackConnection(vantaTab:GetPropertyChangedSignal("AbsoluteSize"):Connect(updateTabTitleFit))

    local fitPage
    vantaPage, fitPage = V.buildPage(PageViewInnerFrame, PageView)

    local lastNativePage = nil
    local lastNativeTab = nil
    local isSwitchingToVanta = false

    local function hasVisibleNativePage()
        for _, child in ipairs(PageViewInnerFrame:GetChildren()) do
            if child:IsA("GuiObject") and child ~= vantaPage and child.Visible then
                return true
            end
        end
        return false
    end

    local function restorePage()
        if hasVisibleNativePage() then return end
        if lastNativePage and lastNativePage.Parent == PageViewInnerFrame then
            lastNativePage.Visible = true
            if lastNativeTab then setTabSelectionVisual(lastNativeTab, true) end
        end
    end

    restoreNativePage = function()
        if vantaPage.Visible then
            vantaPage.Visible = false
            restorePage()
        end
    end

    local function hideVantaPage()
        if destroyed or not vantaPage.Visible then
            setTabSelectionVisual(vantaTab, false)
            return
        end
        vantaPage.Visible = false
        setTabSelectionVisual(vantaTab, false)
        task.defer(function()
            if not destroyed and not vantaPage.Visible then restorePage() end
        end)
    end

    local function showVantaPage()
        if destroyed or isSwitchingToVanta then return end
        V.endDrag()
        isSwitchingToVanta = true
        for _, child in ipairs(PageViewInnerFrame:GetChildren()) do
            if child:IsA("GuiObject") and child ~= vantaPage and child.Visible then
                lastNativePage = child
                child.Visible = false
            end
        end
        for _, tabChild in ipairs(TabsContainer:GetChildren()) do
            if isTabChild(tabChild) then
                local selection = tabChild:FindFirstChild("TabSelection", true)
                if tabChild ~= vantaTab and selection and selection.Visible then
                    lastNativeTab = tabChild
                end
                setTabSelectionVisual(tabChild, tabChild == vantaTab)
            end
        end
        if PageView and PageView:IsA("GuiObject") then PageView.Visible = true end
        vantaPage.Parent = PageViewInnerFrame
        vantaPage.Position = UDim2.new(0, 0, 0, 0)
        vantaPage.Visible = true
        if PageView and PageView:IsA("ScrollingFrame") then
            PageView.CanvasPosition = Vector2.new(0, 0)
        end
        fitPage()
        refreshCustomUIState()
        task.defer(function() isSwitchingToVanta = false end)
    end

    local tabButtons = getClickablesFromTab(vantaTab)
    for _, btn in ipairs(tabButtons) do
        trackConnection(btn.Activated:Connect(showVantaPage))
    end
    if #tabButtons == 0 then
        trackConnection(vantaTab.InputBegan:Connect(function(input)
            if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
                showVantaPage()
            end
        end))
    end

    local relayoutQueued = false
    local function queueRelayout()
        if relayoutQueued or destroyed then return end
        relayoutQueued = true
        task.defer(function()
            relayoutQueued = false
            relayoutTabs()
        end)
    end

    local function bindNativeTab(tabObj)
        if tabObj == vantaTab or not isTabChild(tabObj) then return end
        trackConnection(tabObj:GetPropertyChangedSignal("Visible"):Connect(queueRelayout))
        trackConnection(tabObj:GetPropertyChangedSignal("LayoutOrder"):Connect(queueRelayout))
        for _, btn in ipairs(getClickablesFromTab(tabObj)) do
            trackConnection(btn.Activated:Connect(hideVantaPage))
        end
    end

    local function watchNativePage(child)
        if child == vantaPage or not child:IsA("GuiObject") then return end
        local function yield()
            if child.Visible and not isSwitchingToVanta and vantaPage.Visible then
                vantaPage.Visible = false
                setTabSelectionVisual(vantaTab, false)
            end
        end
        trackConnection(child:GetPropertyChangedSignal("Visible"):Connect(yield))
        return yield
    end

    for _, tabChild in ipairs(TabsContainer:GetChildren()) do
        bindNativeTab(tabChild)
    end
    for _, child in ipairs(PageViewInnerFrame:GetChildren()) do
        watchNativePage(child)
    end
    trackConnection(PageViewInnerFrame.ChildAdded:Connect(function(child)
        local yield = watchNativePage(child)
        if yield then yield() end
    end))

    trackConnection(TabsContainer.ChildAdded:Connect(function(child)
        bindNativeTab(child)
        queueRelayout()
    end))
    trackConnection(TabsContainer.ChildRemoved:Connect(queueRelayout))

    queueRelayout()
    task.defer(function()
        if destroyed then return end
        applyTheme()
        fitPage()
    end)
end)
