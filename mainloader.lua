--@ArceusMetadata:OnAmITwnMCUUXjByOwNfMHZAY1I3BhVqNXIFK35MXVlcAxIaZ0BDRQcQPF1nCgl+R0cAQ3ZiTEFzSGlsPwwfMx0UEQpoTQ55Y3pwZWtsexQFPiQ8EU4xNw81AXEOBCsjIh9rKgBNAQYVUgIwQF5BCwZXA2cGXH0WRFpCcTdPTSAFcCorR1ZmDQNWQhAeFXtjcnFlamtmAVJ+Zy5YFDcmHyAQOlsee2x2BHBzRABcWV9DFGkPX1EQAwFcIRICOwECXAo=
local Players = game:GetService("Players")
local CoreGui = game:GetService("CoreGui")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")

local FOLDER = "VantaHub"
local MODE_PATH = FOLDER .. "/whichmode.txt"
local BASE_URL = "https://raw.githubusercontent.com/davyd1435-stack/RanoUI/HEAD/"
local EMAIL = "mailtotextung@gmail.com"
local BUILDS = {
    stable = { File = "VantaHub.lua", Saved = "stable" },
    beta = { File = "VantaHub1.lua", Saved = "beta version" },
}

local env = (type(getgenv) == "function" and getgenv()) or _G
if env.VantaLoaderClose then pcall(env.VantaLoaderClose) end

local function readMode()
    if type(isfile) ~= "function" or type(readfile) ~= "function" then return nil end
    local ok, text = pcall(function()
        return isfile(MODE_PATH) and readfile(MODE_PATH) or nil
    end)
    if not ok or not text then return nil end
    text = text:lower()
    if text:find("beta", 1, true) then return "beta" end
    if text:find("stable", 1, true) then return "stable" end
    return nil
end

local function saveMode(mode)
    if type(writefile) ~= "function" then return end
    pcall(function()
        if type(makefolder) == "function" and not (type(isfolder) == "function" and isfolder(FOLDER)) then
            makefolder(FOLDER)
        end
    end)
    pcall(writefile, MODE_PATH, BUILDS[mode].Saved)
end

local function fetch(mode)
    local ok, source = pcall(function()
        return game:HttpGet(BASE_URL .. BUILDS[mode].File)
    end)
    if not ok or type(source) ~= "string" or #source < 100 then
        return nil, "Could not download " .. BUILDS[mode].File
    end
    local chunk, problem = loadstring(source)
    if not chunk then
        return nil, "Script error: " .. tostring(problem)
    end
    return chunk
end

local function launch(chunk)
    task.spawn(function()
        local ok, problem = pcall(chunk)
        if not ok then warn("VantaHub: " .. tostring(problem)) end
    end)
end

local function showMenu(message)
    local connections = {}
    local gui = Instance.new("ScreenGui")
    gui.Name = "VantaLoader"
    gui.IgnoreGuiInset = true
    gui.ResetOnSpawn = false
    gui.DisplayOrder = 100
    gui.Parent = CoreGui

    local function close()
        for _, connection in ipairs(connections) do
            connection:Disconnect()
        end
        gui:Destroy()
        env.VantaLoaderClose = nil
    end
    env.VantaLoaderClose = close

    local function make(className, props, parent)
        local object = Instance.new(className)
        if object:IsA("GuiObject") then object.BorderSizePixel = 0 end
        for key, value in pairs(props) do
            object[key] = value
        end
        object.Parent = parent
        return object
    end

    local function round(object, radius)
        make("UICorner", { CornerRadius = UDim.new(0, radius) }, object)
        return object
    end

    local function outline(object, color)
        make("UIStroke", { Color = color, Thickness = 1, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, object)
    end

    local surface = Color3.fromRGB(17, 17, 20)
    local raised = Color3.fromRGB(27, 27, 31)
    local line = Color3.fromRGB(46, 46, 52)
    local white = Color3.fromRGB(244, 243, 238)
    local muted = Color3.fromRGB(142, 142, 148)
    local accent = Color3.fromRGB(255, 91, 35)

    local panel = round(make("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 0, 0.5, 0), Size = UDim2.new(0, 320, 0, 316), BackgroundColor3 = surface, Active = true }, gui), 14)
    outline(panel, line)
    local scale = make("UIScale", {}, panel)
    local camera = workspace.CurrentCamera
    if camera then
        local view = camera.ViewportSize
        scale.Scale = math.clamp(math.min(view.X / 340, view.Y / 336), 0.7, 1)
    end

    local function text(value, x, y, width, height, size, color, font, parent)
        return make("TextLabel", { Position = UDim2.new(0, x, 0, y), Size = UDim2.new(0, width, 0, height), BackgroundTransparency = 1, Text = value, TextSize = size, TextColor3 = color, Font = font or Enum.Font.Gotham, TextXAlignment = Enum.TextXAlignment.Left }, parent or panel)
    end

    local function hit(position, size, parent)
        return make("TextButton", { Position = position, Size = size, BackgroundTransparency = 1, Text = "", AutoButtonColor = false }, parent or panel)
    end

    local function arm(x, rotation, color)
        round(make("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0, x, 0, 31), Size = UDim2.new(0, 6, 0, 24), Rotation = rotation, BackgroundColor3 = color }, panel), 1)
    end

    arm(25, -22, white)
    arm(34, 22, accent)
    text("VantaHub", 46, 21, 160, 20, 17, white, Enum.Font.GothamBold)
    local closeButton = hit(UDim2.new(1, -44, 0, 15), UDim2.new(0, 32, 0, 32))
    closeButton.Text = "X"
    closeButton.TextColor3 = muted
    closeButton.TextSize = 13
    closeButton.Font = Enum.Font.GothamMedium

    local status = text(message or "Select a version", 20, 56, 280, 16, 12, muted)

    local selected = "stable"
    local options = {}

    local function paint()
        for mode, option in pairs(options) do
            local active = mode == selected
            option.Stroke.Color = active and accent or line
            option.Ring.Color = active and accent or muted
            option.Dot.Visible = active
        end
    end

    local function option(mode, title, note, y)
        local row = round(make("Frame", { Position = UDim2.new(0, 16, 0, y), Size = UDim2.new(1, -32, 0, 50), BackgroundColor3 = raised }, panel), 10)
        local stroke = make("UIStroke", { Color = line, Thickness = 1, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, row)
        local radio = round(make("Frame", { Position = UDim2.new(0, 14, 0, 17), Size = UDim2.new(0, 16, 0, 16), BackgroundTransparency = 1 }, row), 8)
        local ring = make("UIStroke", { Color = muted, Thickness = 1.5 }, radio)
        local dot = round(make("Frame", { Position = UDim2.new(0, 4, 0, 4), Size = UDim2.new(0, 8, 0, 8), BackgroundColor3 = accent }, radio), 4)
        text(title, 42, 8, 220, 18, 13, white, Enum.Font.GothamMedium, row)
        text(note, 42, 27, 230, 14, 11, muted, nil, row)
        options[mode] = { Stroke = stroke, Ring = ring, Dot = dot }
        local press = hit(UDim2.new(0, 0, 0, 0), UDim2.new(1, 0, 1, 0), row)
        press.Name = mode
        table.insert(connections, press.Activated:Connect(function()
            selected = mode
            paint()
        end))
    end

    option("stable", "Stable", "Last tested release", 80)
    option("beta", "Beta", "Newest features, may have bugs", 136)
    paint()

    local remember = false
    local checkbox = round(make("Frame", { Position = UDim2.new(0, 20, 0, 200), Size = UDim2.new(0, 16, 0, 16), BackgroundColor3 = raised }, panel), 4)
    outline(checkbox, line)
    local tick = round(make("Frame", { Position = UDim2.new(0, 4, 0, 4), Size = UDim2.new(0, 8, 0, 8), BackgroundColor3 = surface, Visible = false }, checkbox), 2)
    text("Remember my choice", 46, 198, 200, 20, 12, white)
    text("To switch later, delete VantaHub/whichmode.txt", 46, 217, 260, 14, 10, muted)
    local rememberHit = hit(UDim2.new(0, 16, 0, 194), UDim2.new(0, 200, 0, 30))
    rememberHit.Name = "remember"

    local launchButton = round(make("TextButton", { Position = UDim2.new(0, 16, 0, 240), Size = UDim2.new(1, -32, 0, 36), BackgroundColor3 = accent, Text = "Launch", TextColor3 = surface, TextSize = 14, Font = Enum.Font.GothamBold, AutoButtonColor = false }, panel), 10)
    table.insert(connections, launchButton.MouseEnter:Connect(function()
        TweenService:Create(launchButton, TweenInfo.new(0.12), { BackgroundTransparency = 0.12 }):Play()
    end))
    table.insert(connections, launchButton.MouseLeave:Connect(function()
        TweenService:Create(launchButton, TweenInfo.new(0.12), { BackgroundTransparency = 0 }):Play()
    end))

    text("Bugs: " .. EMAIL, 20, 288, 236, 18, 11, muted)
    local copy = hit(UDim2.new(1, -64, 0, 282), UDim2.new(0, 48, 0, 30))
    copy.Text = "Copy"
    copy.TextColor3 = white
    copy.TextSize = 11
    copy.Font = Enum.Font.GothamMedium

    local function flip()
        remember = not remember
        tick.Visible = remember
        checkbox.BackgroundColor3 = remember and accent or raised
    end

    local busy = false
    local function choose(mode)
        if busy then return end
        busy = true
        status.Text = "Loading " .. BUILDS[mode].File .. "..."
        task.spawn(function()
            local chunk, problem = fetch(mode)
            if not gui.Parent then return end
            if not chunk then
                status.Text = problem
                busy = false
                return
            end
            if remember then saveMode(mode) end
            close()
            launch(chunk)
        end)
    end

    table.insert(connections, rememberHit.Activated:Connect(flip))
    table.insert(connections, launchButton.Activated:Connect(function() choose(selected) end))
    table.insert(connections, closeButton.Activated:Connect(close))
    table.insert(connections, copy.Activated:Connect(function()
        local set = (type(setclipboard) == "function" and setclipboard) or (type(toclipboard) == "function" and toclipboard)
        local ok = set and pcall(set, EMAIL)
        copy.Text = ok and "Copied" or "Unsupported"
        task.delay(1.5, function()
            if copy.Parent then copy.Text = "Copy" end
        end)
    end))
end

local saved = readMode()
if saved then
    local chunk, problem = fetch(saved)
    if chunk then
        launch(chunk)
    else
        showMenu(problem)
    end
else
    showMenu()
end
