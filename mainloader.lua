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

    local surface = Color3.fromRGB(24, 24, 28)
    local raised = Color3.fromRGB(34, 35, 41)
    local border = Color3.fromRGB(62, 64, 74)
    local white = Color3.fromRGB(242, 243, 245)
    local muted = Color3.fromRGB(168, 172, 182)
    local accent = Color3.fromRGB(115, 130, 246)

    local panel = round(make("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 0, 0.5, 0), Size = UDim2.new(0, 360, 0, 276), BackgroundColor3 = surface, Active = true }, gui), 12)
    outline(panel, border)
    local scale = make("UIScale", {}, panel)
    local camera = workspace.CurrentCamera
    if camera then
        local view = camera.ViewportSize
        scale.Scale = math.clamp(math.min(view.X / 380, view.Y / 300), 0.7, 1)
    end

    local function label(text, y, height, size, color, font)
        return make("TextLabel", { Position = UDim2.new(0, 16, 0, y), Size = UDim2.new(1, -32, 0, height), BackgroundTransparency = 1, Text = text, TextSize = size, TextColor3 = color, Font = font or Enum.Font.Gotham, TextXAlignment = Enum.TextXAlignment.Left, TextWrapped = true }, panel)
    end

    local function button(text, position, size, color, parent)
        local item = round(make("TextButton", { Position = position, Size = size, BackgroundColor3 = color, Text = text, TextColor3 = white, TextSize = 13, Font = Enum.Font.GothamBold, AutoButtonColor = false }, parent or panel), 8)
        table.insert(connections, item.MouseEnter:Connect(function()
            TweenService:Create(item, TweenInfo.new(0.12), { BackgroundTransparency = 0.15 }):Play()
        end))
        table.insert(connections, item.MouseLeave:Connect(function()
            TweenService:Create(item, TweenInfo.new(0.12), { BackgroundTransparency = 0 }):Play()
        end))
        return item
    end

    label("VantaHub", 14, 22, 18, white, Enum.Font.GothamBold)
    local status = label(message or "Choose a version", 38, 16, 12, muted)
    local closeButton = button("X", UDim2.new(1, -40, 0, 12), UDim2.new(0, 28, 0, 28), raised)

    local function card(title, note, x, color)
        local item = button("", UDim2.new(x, x == 0 and 16 or 4, 0, 62), UDim2.new(0.5, -20, 0, 92), raised)
        outline(item, color)
        make("TextLabel", { Position = UDim2.new(0, 10, 0, 10), Size = UDim2.new(1, -20, 0, 18), BackgroundTransparency = 1, Text = title, TextColor3 = white, TextSize = 14, Font = Enum.Font.GothamBold, TextXAlignment = Enum.TextXAlignment.Left }, item)
        make("TextLabel", { Position = UDim2.new(0, 10, 0, 34), Size = UDim2.new(1, -20, 0, 48), BackgroundTransparency = 1, Text = note, TextColor3 = muted, TextSize = 11, Font = Enum.Font.Gotham, TextWrapped = true, TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Top }, item)
        return item
    end

    local stable = card("Stable version", "The latest stable release", 0, accent)
    local beta = card("Beta version", "Newest updates. May be unstable and have bugs", 0.5, Color3.fromRGB(250, 180, 40))

    local remember = false
    local checkbox = round(make("TextButton", { Position = UDim2.new(0, 16, 0, 166), Size = UDim2.new(0, 20, 0, 20), BackgroundColor3 = raised, Text = "", AutoButtonColor = false }, panel), 5)
    outline(checkbox, border)
    local tick = round(make("Frame", { Position = UDim2.new(0, 5, 0, 5), Size = UDim2.new(0, 10, 0, 10), BackgroundColor3 = white, Visible = false }, checkbox), 3)
    local rememberText = make("TextButton", { Position = UDim2.new(0, 44, 0, 166), Size = UDim2.new(1, -60, 0, 20), BackgroundTransparency = 1, Text = "Remember my choice", TextColor3 = white, TextSize = 12, Font = Enum.Font.GothamMedium, TextXAlignment = Enum.TextXAlignment.Left }, panel)
    label("To change it later, open your executor workspace, go to the VantaHub folder and delete whichmode.txt yourself.", 192, 30, 10, Color3.fromRGB(250, 180, 40))

    make("Frame", { Position = UDim2.new(0, 16, 0, 232), Size = UDim2.new(1, -32, 0, 1), BackgroundColor3 = border }, panel)
    label("Report bugs:\n" .. EMAIL, 240, 28, 11, muted)
    local copy = button("Copy email", UDim2.new(1, -108, 0, 240), UDim2.new(0, 92, 0, 26), raised)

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

    table.insert(connections, checkbox.Activated:Connect(flip))
    table.insert(connections, rememberText.Activated:Connect(flip))
    table.insert(connections, stable.Activated:Connect(function() choose("stable") end))
    table.insert(connections, beta.Activated:Connect(function() choose("beta") end))
    table.insert(connections, closeButton.Activated:Connect(close))
    table.insert(connections, copy.Activated:Connect(function()
        local set = (type(setclipboard) == "function" and setclipboard) or (type(toclipboard) == "function" and toclipboard)
        local ok = set and pcall(set, EMAIL)
        copy.Text = ok and "Copied" or "Unsupported"
        task.delay(1.5, function()
            if copy.Parent then copy.Text = "Copy email" end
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
