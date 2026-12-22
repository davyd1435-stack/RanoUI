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

local PERF_LEVELS = { "Off", "Light", "Medium", "Potato" }
local NO_RENDER_MODES = { "Off", "White Screen", "Black Screen", "No UI" }

local DEFAULT_CONFIG = {
    Theme = "System",
    ColorTheme = "Default",
    AntiAFK = true,
    FPSCap = FPS_DEFAULT,
    FOV = FOV_DEFAULT,
    AspectRatio = ASPECT_DEFAULT,
    PerformancePreset = "Off",
    NoRenderMode = "Off",
    ServerHopFilter = "Best Ping",
    ShowStatsHUD = false,
    AutoRejoin = false,
    PerGameConfig = false,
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

local ui = {
    Toggles = {},
    Sliders = {},
    Dropdowns = {},
    ThemeCards = {},
}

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

local function updateSliderVisual(ctrl, palette)
    if not ctrl then return end
    local active = ctrl.IsActive()
    local progress = ctrl.GetProgress()
    if ctrl.ValueLabel and ctrl.ValueLabel.Parent then
        ctrl.ValueLabel.Text = ctrl.GetDisplayText()
        ctrl.ValueLabel.TextColor3 = palette.Text
    end
    if ctrl.InputBox and ctrl.InputBox.Parent then
        ctrl.InputBox.BackgroundColor3 = palette.Surface
        ctrl.InputBox.TextColor3 = palette.Text
        ctrl.InputBox.PlaceholderColor3 = palette.MutedText
    end
    if ctrl.InputStroke and ctrl.InputStroke.Parent then
        ctrl.InputStroke.Color = palette.Accent
    end
    if ctrl.Track and ctrl.Track.Parent then
        ctrl.Track.BackgroundColor3 = palette.Track
    end
    if ctrl.Fill and ctrl.Fill.Parent then
        ctrl.Fill.Size = UDim2.new(progress, 0, 1, 0)
        ctrl.Fill.BackgroundColor3 = active and palette.Accent or palette.MutedText
    end
    if ctrl.Knob and ctrl.Knob.Parent then
        ctrl.Knob.Position = UDim2.new(progress, -7, 0.5, -7)
        ctrl.Knob.BackgroundColor3 = palette.Text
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

local function mergeKnown(target, source)
    if not source then return target end
    for key in pairs(DEFAULT_CONFIG) do
        if source[key] ~= nil then
            target[key] = source[key]
        end
    end
    return target
end

local function sanitizeConfig(cfg)
    if type(cfg.PerformancePreset) == "boolean" then
        cfg.PerformancePreset = cfg.PerformancePreset and "Medium" or "Off"
    end
    if not table.find(PERF_LEVELS, cfg.PerformancePreset) then
        cfg.PerformancePreset = DEFAULT_CONFIG.PerformancePreset
    end
    if not isValidMode(cfg.Theme) then cfg.Theme = DEFAULT_CONFIG.Theme end
    if not COLOR_THEME_MAP[cfg.ColorTheme] then cfg.ColorTheme = DEFAULT_CONFIG.ColorTheme end
    if not isValidNoRenderMode(cfg.NoRenderMode) then cfg.NoRenderMode = DEFAULT_CONFIG.NoRenderMode end
    if not isValidHopFilter(cfg.ServerHopFilter) then cfg.ServerHopFilter = DEFAULT_CONFIG.ServerHopFilter end
    for _, key in ipairs({ "AntiAFK", "ShowStatsHUD", "AutoRejoin", "PerGameConfig" }) do
        if type(cfg[key]) ~= "boolean" then cfg[key] = DEFAULT_CONFIG[key] end
    end
    cfg.FPSCap = sanitizeFPSCap(cfg.FPSCap)
    cfg.FOV = sanitizeFOV(cfg.FOV)
    cfg.AspectRatio = sanitizeAspectRatio(cfg.AspectRatio)
    return cfg
end

local function loadConfig()
    local stored = readJson(CONFIG_PATH)
    local cfg = mergeKnown(table.clone(DEFAULT_CONFIG), stored)
    if cfg.PerGameConfig == true then
        mergeKnown(cfg, readJson(PLACE_PATH))
        cfg.PerGameConfig = true
    end
    sanitizeConfig(cfg)
    if not stored then
        writeJson(CONFIG_PATH, cfg)
    end
    return cfg
end

local function saveConfig()
    if config.PerGameConfig then
        local globalConfig = sanitizeConfig(mergeKnown(table.clone(DEFAULT_CONFIG), readJson(CONFIG_PATH) or config))
        globalConfig.PerGameConfig = true
        writeJson(CONFIG_PATH, globalConfig)
        local placeConfig = mergeKnown({}, config)
        placeConfig.PerGameConfig = nil
        writeJson(PLACE_PATH, placeConfig)
    else
        writeJson(CONFIG_PATH, mergeKnown({}, config))
    end
end

config = loadConfig()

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
    if destroyed or fov.Setting or not cam or config.FOV < FOV_INPUT_MIN then return end
    if fov.Originals[cam] == nil then
        fov.Originals[cam] = cam.FieldOfView
    end
    if math.abs(cam.FieldOfView - config.FOV) > 0.001 then
        fov.Setting = true
        pcall(function() cam.FieldOfView = config.FOV end)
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

local PARTICLE_CLASSES = { "ParticleEmitter", "Smoke", "Fire", "Sparkles", "Trail", "Beam" }
local POST_CLASSES = { "BloomEffect", "BlurEffect", "ColorCorrectionEffect", "DepthOfFieldEffect", "SunRaysEffect" }

local perf = { Token = 0, Rank = 0, Saved = {}, Connections = {} }

local function isAnyClass(obj, classes)
    for _, className in ipairs(classes) do
        if obj:IsA(className) then return true end
    end
    return false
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

local function perfRestoreObject(obj)
    local store = perf.Saved[obj]
    if not store then return end
    for prop, value in pairs(store) do
        pcall(function() obj[prop] = value end)
    end
    perf.Saved[obj] = nil
end

local function perfProcess(obj)
    if perf.Rank >= 1 and isAnyClass(obj, POST_CLASSES) and obj:IsDescendantOf(Lighting) then
        perfSet(obj, "Enabled", false)
    end
    if perf.Rank >= 2 then
        if obj:IsA("Explosion") then
            perfSet(obj, "Visible", false)
        elseif isAnyClass(obj, PARTICLE_CLASSES) then
            perfSet(obj, "Enabled", false)
        end
    end
    if perf.Rank >= 3 then
        if obj:IsA("BasePart") and not obj:IsA("Terrain") then
            perfSet(obj, "Material", Enum.Material.SmoothPlastic)
            perfSet(obj, "CastShadow", false)
        elseif obj:IsA("Decal") then
            perfSet(obj, "Transparency", 1)
        end
    end
end

local function applyPerformancePreset(level)
    perf.Token = perf.Token + 1
    local token = perf.Token
    disconnectAll(perf.Connections)
    for obj in pairs(perf.Saved) do
        perfRestoreObject(obj)
    end
    perf.Rank = (table.find(PERF_LEVELS, level) or 1) - 1
    if perf.Rank == 0 then return end

    perfSet(Lighting, "GlobalShadows", false)
    perfSet(Lighting, "EnvironmentDiffuseScale", 0)
    perfSet(Lighting, "EnvironmentSpecularScale", 0)
    if Lighting.Brightness > 1 then
        perfSet(Lighting, "Brightness", 1)
    end
    if perf.Rank >= 3 then
        local terrain = Workspace:FindFirstChildOfClass("Terrain")
        if terrain then perfSet(terrain, "Decoration", false) end
    end

    local roots = perf.Rank >= 2 and { Lighting, Workspace } or { Lighting }
    for _, root in ipairs(roots) do
        trackConnection(root.DescendantAdded:Connect(function(desc)
            task.defer(function()
                if not destroyed and token == perf.Token and desc.Parent then
                    perfProcess(desc)
                end
            end)
        end), perf.Connections)
        trackConnection(root.DescendantRemoving:Connect(function(desc)
            if not perf.Saved[desc] then return end
            task.defer(function()
                if token == perf.Token and desc.Parent == nil then
                    perfRestoreObject(desc)
                end
            end)
        end), perf.Connections)
    end

    task.spawn(function()
        for _, root in ipairs(roots) do
            for index, desc in ipairs(root:GetDescendants()) do
                if destroyed or token ~= perf.Token then return end
                perfProcess(desc)
                if index % 1500 == 0 then task.wait() end
            end
        end
    end)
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
            AnchorPoint = Vector2.new(1, 1),
            Position = UDim2.new(1, -16, 1, -16),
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
            setNoRenderMode("Off")
            saveConfig()
            refreshCustomUIState()
        end))
    end
    return noRender.Exit
end

local function hideGui(child)
    if child:IsA("ScreenGui") and child.Name ~= "RobloxGui" and child.Name:sub(1, 5) ~= "Vanta" and noRender.Hidden[child] == nil then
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

local hud = { Gui = nil, Connections = {}, Position = UDim2.new(0, 16, 0, 90) }

local function destroyHud()
    disconnectAll(hud.Connections)
    if hud.Gui then
        for _, obj in ipairs(hud.Gui:GetDescendants()) do
            uiAnchors[obj] = nil
        end
        hud.Gui:Destroy()
        hud.Gui = nil
    end
end

local function styleHud()
    if not hud.Gui then return end
    local palette = getActivePalette()
    hud.Frame.BackgroundColor3 = palette.Surface
    hud.Stroke.Color = palette.Accent
    hud.Label.TextColor3 = palette.Text
end

local function updateHud()
    if destroyed then return end
    if not config.ShowStatsHUD then
        destroyHud()
        return
    end
    if hud.Gui and hud.Gui.Parent then
        styleHud()
        return
    end
    destroyHud()
    hud.Gui = createScreenGui("VantaStatsHUD", 5)
    hud.Frame = make("Frame", { Position = hud.Position, Size = UDim2.new(0, 160, 0, 86), Active = true }, hud.Gui)
    corner(hud.Frame)
    hud.Stroke = stroke(hud.Frame)
    hud.Label = make("TextLabel", {
        Position = UDim2.new(0, 10, 0, 6),
        Size = UDim2.new(1, -20, 1, -12),
        BackgroundTransparency = 1,
        Font = Enum.Font.Code,
        TextSize = 13,
        TextXAlignment = Enum.TextXAlignment.Left,
        Text = "",
    }, hud.Frame)
    styleHud()

    local dragStart, startPosition = nil, nil
    trackConnection(hud.Frame.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragStart, startPosition = input.Position, hud.Frame.Position
        end
    end), hud.Connections)
    trackConnection(UserInputService.InputChanged:Connect(function(input)
        if not dragStart then return end
        if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
            local delta = input.Position - dragStart
            hud.Position = UDim2.new(startPosition.X.Scale, startPosition.X.Offset + delta.X, startPosition.Y.Scale, startPosition.Y.Offset + delta.Y)
            hud.Frame.Position = hud.Position
        end
    end), hud.Connections)
    trackConnection(UserInputService.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragStart = nil
        end
    end), hud.Connections)
    trackConnection(UserInputService.WindowFocusReleased:Connect(function()
        dragStart = nil
    end), hud.Connections)

    local smoothed, elapsed = 60, 1
    trackConnection(RunService.RenderStepped:Connect(function(delta)
        if delta <= 0 then return end
        smoothed = smoothed + (1 / delta - smoothed) * 0.08
        elapsed = elapsed + delta
        if elapsed < 0.25 then return end
        elapsed = 0
        hud.Label.Text = string.format("FPS: %d\nPing: %s\nUptime: %s\nPlayers: %s", math.floor(smoothed + 0.5), getPing(), getUptime(), getPlayerCount())
    end), hud.Connections)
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
    local result = table.clone(list)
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

refreshCustomUIState = function()
    if destroyed then return end
    local palette, resolvedMode = getActivePalette()

    for _, toggle in ipairs(ui.Toggles) do
        local enabled = config[toggle.Key]
        toggle.Button.BackgroundColor3 = enabled and palette.Accent or palette.Track
        toggle.Knob.BackgroundColor3 = enabled and palette.AccentText or palette.Text
        TweenService:Create(toggle.Knob, TweenInfo.new(0.15), { Position = UDim2.new(enabled and 1 or 0, enabled and -25 or 3, 0.5, -11) }):Play()
    end
    for _, slider in ipairs(ui.Sliders) do
        updateSliderVisual(slider, palette)
    end

    for _, drop in ipairs(ui.Dropdowns) do
        local selected = config[drop.Key]
        drop.ValueLabel.Text = selected
        drop.Chevron.Text = drop.Open and "^" or "v"
        drop.List.Visible = drop.Open
        drop.List.BackgroundColor3 = palette.DropdownBg
        drop.ListStroke.Color = palette.Border
        if drop.Row then
            drop.Row.ZIndex = drop.Open and 30 or drop.BaseZ
        end
        for name, ref in pairs(drop.Options) do
            ref.Button.BackgroundColor3 = (selected == name) and palette.Button or palette.DropdownBg
            ref.Label.TextColor3 = palette.Text
            ref.Check.TextColor3 = palette.Text
            ref.Check.Visible = selected == name
        end
    end

    for name, ref in pairs(ui.ThemeCards) do
        local themeDef = COLOR_THEME_MAP[name]
        local selected = config.ColorTheme == name
        ref.Card.BackgroundColor3 = palette.Surface
        ref.Stroke.Color = selected and palette.SelectionBorder or palette.Border
        ref.Stroke.Thickness = selected and 2 or 1
        ref.Label.TextColor3 = palette.Text
        ref.Swatch.BackgroundColor3 = (resolvedMode == "Light") and themeDef.LightSwatch or themeDef.DarkSwatch
        ref.SwatchStroke.Color = palette.Border
    end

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

    styleHud()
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

    if not skipWatch then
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
        applyPerformancePreset("Off")
        applyNoRenderMode("Off")
        destroyHud()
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
        table.clear(ui.Toggles)
        table.clear(ui.Sliders)
        table.clear(ui.Dropdowns)
        table.clear(ui.ThemeCards)
        env.VantaHubState = nil
    end,
}

local function applyAllSystems()
    setAntiAFKEnabled(config.AntiAFK)
    applyFPSCap()
    updateFOVLock()
    updateAspectRatioLock()
    applyPerformancePreset(config.PerformancePreset)
    setNoRenderMode(config.NoRenderMode)
    updateHud()
    if applyTheme then
        applyTheme()
    else
        refreshCustomUIState()
    end
end

startTeleportMonitoring()
applyAllSystems()

trackConnection(UserInputService.InputBegan:Connect(function(input)
    if input.KeyCode == Enum.KeyCode.F8 and config.NoRenderMode ~= "Off" and not UserInputService:GetFocusedTextBox() then
        setNoRenderMode("Off")
        saveConfig()
        refreshCustomUIState()
    end
end))

task.spawn(function()
    while not destroyed do
        task.wait(1.5)
        if not destroyed and config.FPSCap >= FPS_MIN then
            applyFPSCap()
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

    local function bindThemedContainer(container, mode)
        if boundContainers[container] or destroyed then return end
        boundContainers[container] = mode
        withTheming(function() themeTree(container, mode, false) end)
        trackConnection(container.DescendantAdded:Connect(function(desc)
            if destroyed then return end
            withTheming(function()
                applyThemeToObject(desc, getActivePalette(), mode, false)
            end)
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

    local ROBLOX_THEMED = { "Frame", "TextLabel", "TextButton", "ImageLabel", "ImageButton", "UIStroke", "ScrollingFrame", "CanvasGroup" }

    local function themeRobloxObject(desc)
        if isAnyClass(desc, ROBLOX_THEMED) then
            trackedRobloxGuiObjects[desc] = true
            applyThemeToObject(desc, getActivePalette(), "Menu", false)
        end
    end

    local GUI_KEYWORDS = { "roblox", "menu", "settings", "capture", "gallery", "report", "playerlist", "experience", "inspect", "prompt" }
    local boundRobloxGuis = setmetatable({}, { __mode = "k" })

    local function isRobloxGui(gui)
        if not gui:IsA("ScreenGui") or gui.Name:sub(1, 5) == "Vanta" then return false end
        local lowered = gui.Name:lower()
        for _, keyword in ipairs(GUI_KEYWORDS) do
            if lowered:find(keyword, 1, true) then return true end
        end
        return false
    end

    local function bindRobloxGui(gui)
        if boundRobloxGuis[gui] or not isRobloxGui(gui) then return end
        boundRobloxGuis[gui] = true
        trackConnection(gui.DescendantAdded:Connect(function(desc)
            task.defer(function()
                if destroyed or not desc.Parent then return end
                withTheming(function() themeRobloxObject(desc) end)
            end)
        end))
    end

    applyTheme = function()
        if destroyed then return end
        withTheming(function()
            if MenuContainer.Parent then
                themeTree(MenuContainer, "Menu", false)
            end
            local topBarApp = CoreGui:FindFirstChild("TopBarApp")
            if topBarApp then
                bindThemedContainer(topBarApp, "TopBar")
                themeTree(topBarApp, "TopBar", false)
            end
            for _, gui in ipairs(CoreGui:GetChildren()) do
                bindRobloxGui(gui)
                if isRobloxGui(gui) then
                    for _, desc in ipairs(gui:GetDescendants()) do
                        themeRobloxObject(desc)
                    end
                end
            end
            local lp = Players.LocalPlayer
            local playerGui = lp and lp:FindFirstChildOfClass("PlayerGui")
            if playerGui then
                for _, gui in ipairs(playerGui:GetChildren()) do
                    if isNamedTopbarGui(gui) then
                        bindThemedContainer(gui, "GameTopBar")
                        themeTree(gui, "GameTopBar", false)
                    end
                end
                for obj in pairs(trackedTopbarObjects) do
                    if obj.Parent then themeTree(obj, "GameTopBar", false) end
                end
                scanPlayerGuiTopbarButtons(playerGui)
            end
        end)
        refreshCustomUIState()
    end

    local existingTopBar = CoreGui:FindFirstChild("TopBarApp")
    if existingTopBar then bindThemedContainer(existingTopBar, "TopBar") end
    trackConnection(CoreGui.ChildAdded:Connect(function(child)
        if child.Name == "TopBarApp" then bindThemedContainer(child, "TopBar") end
    end))

    trackConnection(CoreGui.ChildAdded:Connect(function(child)
        task.defer(function()
            if destroyed or not isRobloxGui(child) then return end
            applyTheme()
        end)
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

    vantaPage = make("Frame", { Name = "VantaPage", Visible = false, BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 740), ZIndex = 2 }, nil)
    pcall(function() vantaPage.AutomaticSize = Enum.AutomaticSize.Y end)
    local pageLayout = make("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 10) }, vantaPage)
    make("UIPadding", { PaddingTop = UDim.new(0, 14), PaddingBottom = UDim.new(0, 44), PaddingLeft = UDim.new(0, 20), PaddingRight = UDim.new(0, 20) }, vantaPage)

    local isSyncingCanvas = false
    local function syncPageCanvasSize()
        if isSyncingCanvas or destroyed then return end
        if vantaPage.Visible and PageView and PageView:IsA("ScrollingFrame") then
            isSyncingCanvas = true
            PageView.CanvasSize = UDim2.new(0, 0, 0, math.max(740, pageLayout.AbsoluteContentSize.Y + 64, PageView.AbsoluteWindowSize.Y))
            isSyncingCanvas = false
        end
    end
    trackConnection(pageLayout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(syncPageCanvasSize))
    trackConnection(vantaPage:GetPropertyChangedSignal("Visible"):Connect(syncPageCanvasSize))

    local function closeAllDropdowns(except)
        for _, drop in ipairs(ui.Dropdowns) do
            if drop ~= except then drop.Open = false end
        end
        refreshCustomUIState()
    end

    local function label(parent, text, size, position, font, textSize, role, z)
        return make("TextLabel", {
            Text = text,
            Size = size,
            Position = position or UDim2.new(0, 0, 0, 0),
            BackgroundTransparency = 1,
            Font = font,
            TextSize = textSize,
            TextXAlignment = Enum.TextXAlignment.Left,
            TextTruncate = Enum.TextTruncate.AtEnd,
            ZIndex = z or 4,
        }, parent, role)
    end

    local function button(parent, text, size, position, role, bucket)
        local btn = make("TextButton", {
            Text = text,
            Size = size,
            Position = position,
            Font = Enum.Font.GothamSemibold,
            TextSize = 14,
            AutoButtonColor = false,
            ZIndex = 4,
        }, parent, role)
        corner(btn)
        if role == "SurfaceButton" then stroke(btn, "BorderStroke") end
        addFeedback(btn, bucket)
        return btn
    end

    local function createSectionTitle(text, order)
        local title = label(vantaPage, text, UDim2.new(1, 0, 0, 28), nil, Enum.Font.GothamBold, 20, "PrimaryText", 3)
        title.LayoutOrder = order
    end

    local function createDivider(order)
        make("Frame", { Name = "Divider", Size = UDim2.new(1, 0, 0, 1), LayoutOrder = order, BackgroundTransparency = 0.72, ZIndex = 3 }, vantaPage, "Divider")
    end

    local function createBaseRow(name, order, titleText, subtitleText, leftScale)
        local card = make("Frame", { Name = name, Size = UDim2.new(1, 0, 0, 62), LayoutOrder = order, ZIndex = 3 }, vantaPage, "Card")
        corner(card, UDim.new(0, 10))
        stroke(card, "BorderStroke")
        local row = make("Frame", { Size = UDim2.new(1, -28, 0, 52), Position = UDim2.new(0, 14, 0.5, -26), BackgroundTransparency = 1, ZIndex = 3 }, card)
        local left = make("Frame", { Size = UDim2.new(leftScale, 0, 1, 0), BackgroundTransparency = 1, ZIndex = 3 }, row)
        label(left, titleText, UDim2.new(1, 0, 0, 22), UDim2.new(0, 0, 0, 4), Enum.Font.GothamSemibold, 16, "PrimaryText")
        local sub = label(left, subtitleText, UDim2.new(1, 0, 0, 18), UDim2.new(0, 0, 0, 27), Enum.Font.Gotham, 12, "MutedText")
        return row, sub, card
    end

    local function createDropdown(parent, key, options, size, position, onSelect, row, baseZ)
        local main = button(parent, "", size, position, "SurfaceButton")
        main.ZIndex = 15
        local drop = { Key = key, Open = false, Button = main, Options = {}, Row = row, BaseZ = baseZ }
        drop.ValueLabel = label(main, config[key], UDim2.new(1, -34, 1, 0), UDim2.new(0, 12, 0, 0), Enum.Font.GothamSemibold, 13, "PrimaryText", 16)
        drop.Chevron = label(main, "v", UDim2.new(0, 20, 1, 0), UDim2.new(1, -24, 0, 0), Enum.Font.GothamBold, 12, "PrimaryText", 16)
        drop.List = make("Frame", { Size = UDim2.new(1, 0, 0, #options * 34 + 6), Position = UDim2.new(0, 0, 1, 6), Visible = false, ZIndex = 35, Active = true }, main)
        corner(drop.List)
        drop.ListStroke = stroke(drop.List)
        make("UIPadding", { PaddingTop = UDim.new(0, 4), PaddingBottom = UDim.new(0, 4), PaddingLeft = UDim.new(0, 4), PaddingRight = UDim.new(0, 4) }, drop.List)
        make("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 2) }, drop.List)
        for index, name in ipairs(options) do
            local option = make("TextButton", { Text = "", Size = UDim2.new(1, 0, 0, 32), LayoutOrder = index, AutoButtonColor = false, ZIndex = 36 }, drop.List)
            corner(option, UDim.new(0, 6))
            addFeedback(option)
            drop.Options[name] = {
                Button = option,
                Label = label(option, name, UDim2.new(1, -28, 1, 0), UDim2.new(0, 10, 0, 0), Enum.Font.GothamSemibold, 13, nil, 37),
                Check = label(option, "✓", UDim2.new(0, 20, 1, 0), UDim2.new(1, -22, 0, 0), Enum.Font.GothamBold, 13, nil, 37),
            }
            trackConnection(option.Activated:Connect(function()
                drop.Open = false
                onSelect(name)
                refreshCustomUIState()
            end))
        end
        trackConnection(main.Activated:Connect(function()
            drop.Open = not drop.Open
            closeAllDropdowns(drop)
        end))
        table.insert(ui.Dropdowns, drop)
        return drop
    end

    local function createDropdownRow(opts)
        local baseZ = 20 - math.floor(opts.Order / 3)
        local row, _, card = createBaseRow(opts.RowName, opts.Order, opts.Title, opts.Subtitle, 0.54)
        card.ZIndex = baseZ
        createDropdown(row, opts.Key, opts.Options, UDim2.new(0.42, 0, 0, 38), UDim2.new(0.58, 0, 0.5, -19), opts.OnSelect, card, baseZ)
    end

    local function createToggleRow(key, titleText, subtitleText, order, onChange)
        local row = createBaseRow(key .. "Row", order, titleText, subtitleText, 0.62)
        local value = make("TextButton", { Text = "", Size = UDim2.new(0, 52, 0, 28), Position = UDim2.new(1, -52, 0.5, -14), AutoButtonColor = false, ZIndex = 4 }, row)
        corner(value, UDim.new(1, 0))
        local knob = make("Frame", { Size = UDim2.new(0, 22, 0, 22), Position = UDim2.new(0, 3, 0.5, -11), ZIndex = 5 }, value)
        corner(knob, UDim.new(1, 0))
        addFeedback(value)
        table.insert(ui.Toggles, { Key = key, Button = value, Knob = knob })
        trackConnection(value.Activated:Connect(function()
            closeAllDropdowns()
            onChange(not config[key])
            refreshCustomUIState()
        end))
    end

    local function createSliderRow(opts)
        local key = opts.Key
        local row = createBaseRow(key .. "Row", opts.Order, opts.Title, opts.Subtitle, 0.45)
        local right = make("Frame", { Size = UDim2.new(0.53, 0, 1, 0), Position = UDim2.new(0.47, 0, 0, 0), BackgroundTransparency = 1, ZIndex = 3 }, row)
        local valueButton = make("TextButton", { Size = UDim2.new(0, 68, 0, 28), Position = UDim2.new(1, -68, 0.5, -14), BackgroundTransparency = 1, Text = "", Font = Enum.Font.GothamSemibold, TextSize = 14, TextXAlignment = Enum.TextXAlignment.Right, AutoButtonColor = false, ZIndex = 6 }, right)
        local input = make("TextBox", { Size = UDim2.new(0, 74, 0, 30), Position = UDim2.new(1, -74, 0.5, -15), Visible = false, Text = "", PlaceholderText = opts.Placeholder, Font = Enum.Font.GothamSemibold, TextSize = 13, ClearTextOnFocus = false, ZIndex = 10 }, right)
        corner(input, UDim.new(0, 6))
        local hitbox = make("TextButton", { Size = UDim2.new(1, -82, 0, 32), Position = UDim2.new(0, 0, 0.5, -16), BackgroundTransparency = 1, Text = "", AutoButtonColor = false, ZIndex = 5 }, right)
        local track = make("Frame", { Size = UDim2.new(1, 0, 0, 6), Position = UDim2.new(0, 0, 0.5, -3), ZIndex = 6 }, hitbox)
        local fill = make("Frame", { Size = UDim2.new(0, 0, 1, 0), ZIndex = 7 }, track)
        local knob = make("Frame", { Size = UDim2.new(0, 14, 0, 14), Position = UDim2.new(0, -7, 0.5, -7), ZIndex = 8 }, track)
        corner(track, UDim.new(1, 0))
        corner(fill, UDim.new(1, 0))
        corner(knob, UDim.new(1, 0))

        local function commit(value)
            if config[key] ~= value then
                config[key] = value
                opts.Apply()
            end
        end

        local ctrl = {
            ValueLabel = valueButton,
            InputBox = input,
            InputStroke = stroke(input),
            Track = track,
            Fill = fill,
            Knob = knob,
            IsActive = function() return config[key] >= opts.Min end,
            GetProgress = function()
                if config[key] < opts.Min then return 0 end
                return 0.04 + math.clamp((config[key] - opts.SliderMin) / (opts.SliderMax - opts.SliderMin), 0, 1) * 0.96
            end,
            GetDisplayText = function()
                if config[key] < opts.Min then return opts.OffText end
                return string.format(opts.Format, config[key])
            end,
            OnRatio = function(ratio)
                local value = 0
                if ratio > 0.04 then
                    local raw = opts.SliderMin + (ratio - 0.04) / 0.96 * (opts.SliderMax - opts.SliderMin)
                    value = math.clamp(math.floor(raw * opts.Scale + 0.5) / opts.Scale, opts.SliderMin, opts.SliderMax)
                end
                commit(value)
            end,
        }

        trackConnection(valueButton.Activated:Connect(function()
            closeAllDropdowns()
            valueButton.Visible = false
            input.Text = config[key] >= opts.Min and string.format(opts.Format, config[key]) or ""
            input.Visible = true
            task.defer(function()
                if input.Parent and input.Visible then input:CaptureFocus() end
            end)
        end))
        trackConnection(input.FocusLost:Connect(function()
            local text = input.Text:match("^%s*(.-)%s*$") or ""
            input.Visible = false
            valueButton.Visible = true
            local parsed = text == "" and 0 or tonumber(text)
            if parsed then
                commit(opts.Sanitize(parsed))
                saveConfig()
            end
            updateSliderVisual(ctrl, getActivePalette())
        end))
        trackConnection(hitbox.InputBegan:Connect(function(io)
            if io.UserInputType == Enum.UserInputType.MouseButton1 or io.UserInputType == Enum.UserInputType.Touch then
                closeAllDropdowns()
                activeSliderDrag = ctrl
                lastSliderDragTick = 0
                if track.AbsoluteSize.X > 1 then
                    ctrl.OnRatio(math.clamp((io.Position.X - track.AbsolutePosition.X) / track.AbsoluteSize.X, 0, 1))
                    updateSliderVisual(ctrl, getActivePalette())
                end
            end
        end))
        table.insert(ui.Sliders, ctrl)
    end

    local function endSliderDrag()
        if activeSliderDrag then
            activeSliderDrag = nil
            saveConfig()
        end
    end

    trackConnection(UserInputService.InputChanged:Connect(function(input)
        local ctrl = activeSliderDrag
        if not ctrl then return end
        if input.UserInputType ~= Enum.UserInputType.MouseMovement and input.UserInputType ~= Enum.UserInputType.Touch then return end
        local now = os.clock()
        if now - lastSliderDragTick < 0.015 then return end
        lastSliderDragTick = now
        local track = ctrl.Track
        if track.AbsoluteSize.X > 1 then
            ctrl.OnRatio(math.clamp((input.Position.X - track.AbsolutePosition.X) / track.AbsoluteSize.X, 0, 1))
            updateSliderVisual(ctrl, getActivePalette())
        end
    end))
    trackConnection(UserInputService.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            endSliderDrag()
        end
    end))
    trackConnection(UserInputService.WindowFocusReleased:Connect(endSliderDrag))

    createSectionTitle("Vanta", 1)
    createToggleRow("AntiAFK", "Anti-AFK", "Prevents automatic idle disconnection", 2, function(value)
        config.AntiAFK = value
        setAntiAFKEnabled(value)
        saveConfig()
    end)
    createSliderRow({
        Key = "FPSCap", Order = 3, Title = "Maximum Frame Rate", Subtitle = "Slide or click value (1-240, <1 Unlimited)", Placeholder = "1-240",
        Min = FPS_MIN, SliderMin = FPS_MIN, SliderMax = FPS_MAX, Scale = 1, Format = "%d", OffText = "Unlimited",
        Sanitize = sanitizeFPSCap, Apply = applyFPSCap,
    })
    createSliderRow({
        Key = "FOV", Order = 4, Title = "Field of View", Subtitle = "Slide 50-120 or click to type (30-150, <30 Off)", Placeholder = "30-150",
        Min = FOV_INPUT_MIN, SliderMin = FOV_SLIDER_MIN, SliderMax = FOV_SLIDER_MAX, Scale = 1, Format = "%d", OffText = "Off",
        Sanitize = sanitizeFOV, Apply = updateFOVLock,
    })
    createSliderRow({
        Key = "AspectRatio", Order = 5, Title = "Aspect Ratio", Subtitle = "Slide 0.3-1.0 or click to type (0.1-1.0, <0.1 Off)", Placeholder = "0.1-1.0",
        Min = ASPECT_INPUT_MIN, SliderMin = ASPECT_SLIDER_MIN, SliderMax = ASPECT_SLIDER_MAX, Scale = 100, Format = "%.2f", OffText = "Off",
        Sanitize = sanitizeAspectRatio, Apply = updateAspectRatioLock,
    })
    createDropdownRow({
        RowName = "PerformancePresetRow", Order = 6, Title = "Performance Preset", Subtitle = "Lower visual quality for higher frame rates",
        Key = "PerformancePreset", Options = PERF_LEVELS,
        OnSelect = function(value)
            config.PerformancePreset = value
            applyPerformancePreset(value)
            saveConfig()
        end,
    })
    createDropdownRow({
        RowName = "NoRenderRow", Order = 7, Title = "No Render", Subtitle = "Blank screen or hide UI (F8 to exit)",
        Key = "NoRenderMode", Options = NO_RENDER_MODES,
        OnSelect = function(value)
            setNoRenderMode(value)
            saveConfig()
        end,
    })
    createToggleRow("ShowStatsHUD", "Stats HUD", "Floating FPS, ping, uptime and players", 8, function(value)
        config.ShowStatsHUD = value
        updateHud()
        saveConfig()
    end)
    createToggleRow("AutoRejoin", "Auto-Rejoin", "Rejoin after a kick or disconnect", 9, function(value)
        config.AutoRejoin = value
        saveConfig()
    end)
    createToggleRow("PerGameConfig", "Per-Game Config", "Keep separate settings for this experience", 10, function(value)
        if value then
            local placeConfig = readJson(PLACE_PATH)
            config.PerGameConfig = true
            mergeKnown(config, placeConfig)
            config.PerGameConfig = true
            sanitizeConfig(config)
            saveConfig()
        else
            local globalConfig = mergeKnown(table.clone(DEFAULT_CONFIG), readJson(CONFIG_PATH) or config)
            globalConfig.PerGameConfig = false
            mergeKnown(config, sanitizeConfig(globalConfig))
            saveConfig()
        end
        applyAllSystems()
    end)

    local resetRow = createBaseRow("ResetRow", 11, "Reset to Defaults", "Restore the default settings", 0.62)
    local resetButton = button(resetRow, "Reset", UDim2.new(0, 128, 0, 36), UDim2.new(1, -128, 0.5, -18), "SurfaceButton")
    local resetToken, resetArmed = 0, false
    trackConnection(resetButton.Activated:Connect(function()
        closeAllDropdowns()
        resetToken = resetToken + 1
        local token = resetToken
        if not resetArmed then
            resetArmed = true
            resetButton.Text = "Confirm?"
            task.delay(3, function()
                if not destroyed and token == resetToken then
                    resetArmed = false
                    resetButton.Text = "Reset"
                end
            end)
            return
        end
        resetArmed = false
        resetButton.Text = "Reset"
        local perGame = config.PerGameConfig
        mergeKnown(config, DEFAULT_CONFIG)
        config.PerGameConfig = perGame
        saveConfig()
        applyAllSystems()
    end))

    createDivider(12)
    createSectionTitle("Server Utilities", 13)

    local _, serverInfo = createBaseRow("ServerInfoRow", 14, "Current Server Info", "", 1)
    local function updateServerInfo()
        serverInfo.Text = string.format("Ping: %s  |  Players: %s  |  Uptime: %s", getPing(), getPlayerCount(), getUptime())
    end

    local function actionRow(name, order, titleText, subtitleText, buttonText, role)
        local row = createBaseRow(name, order, titleText, subtitleText, 0.62)
        return button(row, buttonText, UDim2.new(0, 128, 0, 36), UDim2.new(1, -128, 0.5, -18), role or "SurfaceButton")
    end

    local rejoinButton = actionRow("RejoinRow", 15, "Rejoin Server", "Reconnect to the current server instance", "Rejoin")
    trackConnection(rejoinButton.Activated:Connect(function()
        closeAllDropdowns()
        runTeleport("Rejoin", rejoinButton, "Rejoin", "Rejoining...", function()
            if #game.JobId > 0 then
                TeleportService:TeleportToPlaceInstance(game.PlaceId, game.JobId, Players.LocalPlayer)
            else
                TeleportService:Teleport(game.PlaceId, Players.LocalPlayer)
            end
        end)
    end))

    local browser = { Token = 0, Loaded = false, Connections = {}, Rows = {} }
    local loadBrowser

    local hopRow, _, hopCard = createBaseRow("ServerHopRow", 16, "Server Hop", "Find and join another public server", 0.42)
    hopCard.ZIndex = 14
    local hopRight = make("Frame", { Size = UDim2.new(0.56, 0, 1, 0), Position = UDim2.new(0.44, 0, 0, 0), BackgroundTransparency = 1, ZIndex = 12 }, hopRow)
    local hopButton = button(hopRight, "Hop", UDim2.new(0, 84, 0, 36), UDim2.new(1, -84, 0.5, -18), "AccentButton")
    createDropdown(hopRight, "ServerHopFilter", HOP_FILTER_ORDER, UDim2.new(1, -92, 0, 36), UDim2.new(0, 0, 0.5, -18), function(value)
        config.ServerHopFilter = value
        saveConfig()
        if browser.Loaded then loadBrowser() end
    end, hopCard, 14)
    trackConnection(hopButton.Activated:Connect(function()
        closeAllDropdowns()
        runTeleport("Hop", hopButton, "Hop", "...", function()
            local servers, failure = getFilteredServers(config.ServerHopFilter)
            if destroyed then return end
            if not servers[1] then return failure or "None" end
            hopButton.Text = "Joining"
            TeleportService:TeleportToPlaceInstance(game.PlaceId, servers[1].id, Players.LocalPlayer)
        end)
    end))

    local function copyAction(btn, defaultText, buildText)
        trackConnection(btn.Activated:Connect(function()
            closeAllDropdowns()
            if #game.JobId == 0 then
                flashButton(btn, "Unavailable", defaultText)
                return
            end
            flashButton(btn, copyToClipboard(buildText()) and "Copied!" or "Unsupported", defaultText)
        end))
    end

    local copyIdButton = actionRow("CopyServerIdRow", 17, "Copy Server ID", #game.JobId > 0 and game.JobId or "Unavailable in local session", "Copy")
    copyAction(copyIdButton, "Copy", function() return game.JobId end)

    local copyScriptButton = actionRow("CopyJoinScriptRow", 18, "Copy Join Script", "Script that joins this exact server", "Copy Join Script")
    copyAction(copyScriptButton, "Copy Join Script", function()
        return string.format('game:GetService("TeleportService"):TeleportToPlaceInstance(%.0f, "%s", game:GetService("Players").LocalPlayer)', game.PlaceId, game.JobId)
    end)

    local joinRow = createBaseRow("JoinServerRow", 19, "Join Specific Server", "Paste a server JobId to join directly", 0.42)
    local joinRight = make("Frame", { Size = UDim2.new(0.56, 0, 1, 0), Position = UDim2.new(0.44, 0, 0, 0), BackgroundTransparency = 1, ZIndex = 3 }, joinRow)
    local joinButton = button(joinRight, "Join", UDim2.new(0, 84, 0, 36), UDim2.new(1, -84, 0.5, -18), "SurfaceButton")
    local joinInput = make("TextBox", { Size = UDim2.new(1, -92, 0, 36), Position = UDim2.new(0, 0, 0.5, -18), Text = "", PlaceholderText = "Paste JobId...", Font = Enum.Font.Gotham, TextSize = 13, TextXAlignment = Enum.TextXAlignment.Left, ClearTextOnFocus = false, ClipsDescendants = true, ZIndex = 4 }, joinRight, "InputBox")
    corner(joinInput)
    stroke(joinInput, "BorderStroke")
    make("UIPadding", { PaddingLeft = UDim.new(0, 10), PaddingRight = UDim.new(0, 10) }, joinInput)

    local function joinServer(btn, jobId)
        closeAllDropdowns()
        runTeleport("Join", btn, "Join", "Joining...", function()
            TeleportService:TeleportToPlaceInstance(game.PlaceId, jobId, Players.LocalPlayer)
        end)
    end

    trackConnection(joinButton.Activated:Connect(function()
        local jobId = joinInput.Text:match("^%s*(.-)%s*$") or ""
        if #jobId < 8 then
            flashButton(joinButton, "Invalid", "Join")
            return
        end
        joinServer(joinButton, jobId)
    end))

    local browserPanel = make("Frame", { Name = "ServerBrowser", Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, LayoutOrder = 20, ZIndex = 3 }, vantaPage, "Card")
    corner(browserPanel)
    stroke(browserPanel, "BorderStroke")
    make("UIPadding", { PaddingTop = UDim.new(0, 8), PaddingBottom = UDim.new(0, 8), PaddingLeft = UDim.new(0, 10), PaddingRight = UDim.new(0, 10) }, browserPanel)
    make("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 6) }, browserPanel)
    local header = make("Frame", { Size = UDim2.new(1, 0, 0, 32), BackgroundTransparency = 1, LayoutOrder = 0, ZIndex = 3 }, browserPanel)
    label(header, "Quick Server Browser", UDim2.new(1, -100, 1, 0), nil, Enum.Font.GothamSemibold, 15, "PrimaryText")
    local refreshButton = button(header, "Refresh", UDim2.new(0, 90, 0, 30), UDim2.new(1, -90, 0, 1), "AccentButton")
    local browserStatus = label(browserPanel, "Press Refresh to load servers", UDim2.new(1, 0, 0, 18), nil, Enum.Font.Gotham, 12, "MutedText")
    browserStatus.LayoutOrder = 1

    local function clearBrowserRows()
        disconnectAll(browser.Connections)
        for _, row in ipairs(browser.Rows) do
            for _, desc in ipairs(row:GetDescendants()) do
                uiAnchors[desc] = nil
            end
            uiAnchors[row] = nil
            row:Destroy()
        end
        table.clear(browser.Rows)
    end

    loadBrowser = function()
        browser.Token = browser.Token + 1
        local token = browser.Token
        browser.Loaded = true
        clearBrowserRows()
        browserStatus.Visible = true
        browserStatus.Text = "Loading..."
        task.spawn(function()
            local servers, failure = getFilteredServers(config.ServerHopFilter)
            if destroyed or token ~= browser.Token then return end
            browserStatus.Visible = #servers == 0
            browserStatus.Text = failure or "No servers found"
            for index = 1, math.min(5, #servers) do
                local server = servers[index]
                local row = make("Frame", { Size = UDim2.new(1, 0, 0, 32), BackgroundTransparency = 1, LayoutOrder = index + 1, ZIndex = 3 }, browserPanel)
                local ping = server.ping == math.huge and "-" or tostring(math.floor(server.ping + 0.5))
                label(row, string.format("%d/%d    %s ms", server.playing, server.maxPlayers, ping), UDim2.new(1, -84, 1, 0), nil, Enum.Font.Gotham, 13, "PrimaryText")
                local join = button(row, "Join", UDim2.new(0, 74, 0, 28), UDim2.new(1, -74, 0, 2), "AccentButton", browser.Connections)
                trackConnection(join.Activated:Connect(function()
                    joinServer(join, server.id)
                end), browser.Connections)
                table.insert(browser.Rows, row)
            end
            refreshCustomUIState()
        end)
    end

    trackConnection(refreshButton.Activated:Connect(function()
        closeAllDropdowns()
        loadBrowser()
    end))

    createDivider(21)
    createSectionTitle("Device Preferences", 22)
    createDropdownRow({
        RowName = "ModeRow", Order = 23, Title = "Mode", Subtitle = "Select menu mode. Applies to menu and top bar.",
        Key = "Theme", Options = MODE_ORDER,
        OnSelect = function(value)
            config.Theme = value
            saveConfig()
            applyTheme()
        end,
    })

    local themeHeader = make("Frame", { Size = UDim2.new(1, 0, 0, 44), LayoutOrder = 24, BackgroundTransparency = 1, ZIndex = 2 }, vantaPage)
    label(themeHeader, "App theme", UDim2.new(1, 0, 0, 22), UDim2.new(0, 0, 0, 2), Enum.Font.GothamSemibold, 16, "PrimaryText", 3)
    label(themeHeader, "Customize menu and topbar colors with theme presets.", UDim2.new(1, 0, 0, 18), UDim2.new(0, 0, 0, 24), Enum.Font.Gotham, 12, "MutedText", 3)

    local function createThemeCard(themeDef, parent, size, order)
        local card = make("TextButton", { Size = size, LayoutOrder = order, Text = "", AutoButtonColor = false, ZIndex = 3 }, parent)
        corner(card)
        local swatch = make("Frame", { Size = UDim2.new(0, 24, 0, 24), Position = UDim2.new(0, 12, 0.5, -12), ZIndex = 4 }, card)
        corner(swatch, UDim.new(1, 0))
        ui.ThemeCards[themeDef.Name] = {
            Card = card,
            Stroke = stroke(card),
            Swatch = swatch,
            SwatchStroke = stroke(swatch),
            Label = label(card, themeDef.Name, UDim2.new(1, -48, 1, 0), UDim2.new(0, 44, 0, 0), Enum.Font.GothamSemibold, 13),
        }
        addFeedback(card)
        trackConnection(card.Activated:Connect(function()
            config.ColorTheme = themeDef.Name
            closeAllDropdowns()
            saveConfig()
            applyTheme()
        end))
    end

    createThemeCard(COLOR_THEMES[1], vantaPage, UDim2.new(1, 0, 0, 44), 25)
    local grid = make("Frame", { Size = UDim2.new(1, 0, 0, 152), LayoutOrder = 26, BackgroundTransparency = 1, ZIndex = 2 }, vantaPage)
    pcall(function() grid.AutomaticSize = Enum.AutomaticSize.Y end)
    make("UIGridLayout", { SortOrder = Enum.SortOrder.LayoutOrder, CellSize = UDim2.new(0.322, 0, 0, 44), CellPadding = UDim2.new(0.017, 0, 0, 10) }, grid)
    for i = 2, #COLOR_THEMES do
        createThemeCard(COLOR_THEMES[i], grid, UDim2.new(0, 160, 0, 44), i - 1)
    end

    vantaPage.Parent = PageViewInnerFrame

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
        closeAllDropdowns()
        endSliderDrag()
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
        syncPageCanvasSize()
        updateServerInfo()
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
        trackConnection(tabObj:GetPropertyChangedSignal("Size"):Connect(queueRelayout))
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

    local function contains(obj, position)
        local start, size = obj.AbsolutePosition, obj.AbsoluteSize
        return position.X >= start.X and position.X <= start.X + size.X and position.Y >= start.Y and position.Y <= start.Y + size.Y
    end

    trackConnection(UserInputService.InputBegan:Connect(function(input)
        if input.UserInputType ~= Enum.UserInputType.MouseButton1 and input.UserInputType ~= Enum.UserInputType.Touch then return end
        for _, drop in ipairs(ui.Dropdowns) do
            if drop.Open and not contains(drop.Button, input.Position) and not contains(drop.List, input.Position) then
                closeAllDropdowns()
                return
            end
        end
    end))

    task.spawn(function()
        while not destroyed do
            if vantaPage.Visible then updateServerInfo() end
            task.wait(1)
        end
    end)

    queueRelayout()
    task.defer(function()
        if destroyed then return end
        applyTheme()
        updateServerInfo()
        syncPageCanvasSize()
    end)
end)
