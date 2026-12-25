-- Lokeii Blox Fruits | Loading + Menu + Farm EXP / Beli / Fruit
-- Lua (Luau) | Delta Mobile Compatible

if not game:IsLoaded() then game.Loaded:Wait() end

local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")
local VirtualUser = game:GetService("VirtualUser")
local UserInputService = game:GetService("UserInputService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local LP = Players.LocalPlayer
local pg = LP:WaitForChild("PlayerGui")

-- State
local Cfg = {
    exp = false,
    beli = false,
    fruit = false,
    minHP = 0.3,
    moveDist = 18,
    fruitRadius = 600,
    chestRadius = 120
}
local Stats = { kills = 0, fruits = 0, chests = 0, state = "Chờ lệnh" }

local function safe(fn, ...)
    local ok, err = pcall(fn, ...)
    if not ok then warn("[Lokeii] " .. tostring(err)) end
    return ok
end

-- Anti-AFK
LP.Idled:Connect(function()
    safe(function()
        VirtualUser:CaptureController()
        VirtualUser:ClickButton2(Vector2.new())
    end)
end)

-- ============================================================================
-- LOADING SCREEN
-- ============================================================================
local loadingGui = Instance.new("ScreenGui")
loadingGui.Name = "LokeiiLoading"
loadingGui.ResetOnSpawn = false
loadingGui.Parent = pg

local loadFrame = Instance.new("Frame")
loadFrame.Size = UDim2.new(0, 300, 0, 110)
loadFrame.Position = UDim2.new(0.5, -150, 0.5, -55)
loadFrame.BackgroundColor3 = Color3.fromRGB(18, 18, 24)
loadFrame.BorderSizePixel = 0
loadFrame.Parent = loadingGui

local loadTitle = Instance.new("TextLabel")
loadTitle.Size = UDim2.new(1, 0, 0, 46)
loadTitle.Position = UDim2.new(0, 0, 0, 12)
loadTitle.Text = "Đang tải Lokeii Blox Fruits..."
loadTitle.TextColor3 = Color3.fromRGB(230, 65, 65)
loadTitle.BackgroundTransparency = 1
loadTitle.Font = Enum.Font.GothamBold
loadTitle.TextSize = 17
loadTitle.Parent = loadFrame

local barBg = Instance.new("Frame")
barBg.Size = UDim2.new(0.8, 0, 0, 14)
barBg.Position = UDim2.new(0.1, 0, 0, 70)
barBg.BackgroundColor3 = Color3.fromRGB(42, 42, 52)
barBg.BorderSizePixel = 0
barBg.Parent = loadFrame

local loadBar = Instance.new("Frame")
loadBar.Size = UDim2.new(0, 0, 1, 0)
loadBar.BackgroundColor3 = Color3.fromRGB(220, 60, 60)
loadBar.BorderSizePixel = 0
loadBar.Parent = barBg

-- ============================================================================
-- HELPERS
-- ============================================================================
local function getRoot()
    if LP.Character then
        return LP.Character:FindFirstChild("HumanoidRootPart")
    end
    return nil
end

local function findEnemy()
    local root = getRoot()
    if not root then return nil end
    local best, bestDist = nil, math.huge
    local cont = Workspace:FindFirstChild("Enemies") or Workspace
    for _, m in ipairs(cont:GetChildren()) do
        if m:IsA("Model") and m:FindFirstChild("HumanoidRootPart") and m:FindFirstChild("Humanoid") and m.Humanoid.Health > 0 then
            if not Players:GetPlayerFromCharacter(m) then
                local d = (root.Position - m.HumanoidRootPart.Position).Magnitude
                if d < bestDist then
                    best = m
                    bestDist = d
                end
            end
        end
    end
    return best
end

local function doFarmEXP()
    local root = getRoot()
    if not root then return end
    local enemy = findEnemy()
    if not enemy then
        Stats.state = "Không thấy mob"
        return
    end
    local target = enemy.HumanoidRootPart.Position
    local dist = (root.Position - target).Magnitude
    if dist > Cfg.moveDist then
        safe(function()
            root.CFrame = CFrame.new(target + Vector3.new(0, 10, 0), target)
        end)
    end
    safe(function()
        local tool = LP.Character:FindFirstChildOfClass("Tool")
        if tool then tool:Activate() end
    end)
    Stats.kills = Stats.kills + 1
    Stats.state = "Đang farm EXP"
end

local function doFarmBeli()
    local root = getRoot()
    if not root then return end
    for _, m in ipairs(Workspace:GetDescendants()) do
        if m:IsA("Model") and m.Name:lower():find("chest") then
            local part = m:FindFirstChild("HumanoidRootPart") or m:FindFirstChild("Handle")
            if part then
                local d = (root.Position - part.Position).Magnitude
                if d < Cfg.chestRadius then
                    safe(function()
                        root.CFrame = CFrame.new(part.Position + Vector3.new(0, 3, 0))
                        firetouchinterest(root, part, 0)
                        task.wait(0.02)
                        firetouchinterest(root, part, 1)
                    end)
                    Stats.chests = Stats.chests + 1
                end
            end
        end
    end
end

local function doCollectFruit()
    local root = getRoot()
    if not root then return end
    for _, obj in ipairs(Workspace:GetDescendants()) do
        if obj:IsA("Tool") and obj:FindFirstChild("Handle") and obj.Name:lower():find("fruit") then
            local handle = obj.Handle
            local d = (root.Position - handle.Position).Magnitude
            if d < Cfg.fruitRadius then
                safe(function()
                    root.CFrame = CFrame.new(handle.Position + Vector3.new(0, 3, 0))
                    local prompt = handle:FindFirstChildOfClass("ProximityPrompt")
                    if prompt then fireproximityprompt(prompt) end
                    firetouchinterest(root, handle, 0)
                    task.wait(0.05)
                    firetouchinterest(root, handle, 1)
                end)
                task.wait(0.1)
                safe(function()
                    local comm = ReplicatedStorage:FindFirstChild("CommF_")
                    if comm then comm:InvokeServer("StoreFruit", obj.Name) end
                end)
                Stats.fruits = Stats.fruits + 1
                Stats.state = "Đã lụm trái"
                return
            end
        end
    end
end

-- ============================================================================
-- MAIN LOOP
-- ============================================================================
task.spawn(function()
    while true do
        task.wait(0.15)
        local root = getRoot()
        local char = LP.Character
        local hum = char and char:FindFirstChildOfClass("Humanoid")
        if root and hum and hum.Health > 0 then
            if hum.Health / hum.MaxHealth < Cfg.minHP then
                Stats.state = "Máu thấp - lùi"
                safe(function()
                    root.CFrame = root.CFrame + Vector3.new(0, 20, 0)
                end)
            else
                if Cfg.fruit then doCollectFruit() end
                if Cfg.beli then doFarmBeli() end
                if Cfg.exp then doFarmEXP() end
                if not Cfg.exp and not Cfg.beli and not Cfg.fruit then
                    Stats.state = "Chờ lệnh"
                end
            end
        end
    end
end)

-- ============================================================================
-- LOADING PROGRESS -> MENU
-- ============================================================================
task.spawn(function()
    for i = 0, 10 do
        task.wait(0.07)
        safe(function()
            loadBar.Size = UDim2.new(i / 10, 0, 1, 0)
        end)
    end

    safe(function() loadingGui:Destroy() end)

    local gui = Instance.new("ScreenGui")
    gui.Name = "LokeiiMenu"
    gui.ResetOnSpawn = false
    gui.Parent = pg

    local frame = Instance.new("Frame")
    frame.Size = UDim2.new(0, 280, 0, 310)
    frame.Position = UDim2.new(0, 15, 0, 70)
    frame.BackgroundColor3 = Color3.fromRGB(20, 20, 26)
    frame.BorderSizePixel = 0
    frame.Parent = gui

    local title = Instance.new("TextLabel")
    title.Size = UDim2.new(1, 0, 0, 32)
    title.Text = "Lokeii Blox Fruits"
    title.TextColor3 = Color3.fromRGB(230, 65, 65)
    title.BackgroundColor3 = Color3.fromRGB(30, 30, 38)
    title.BorderSizePixel = 0
    title.Font = Enum.Font.GothamBold
    title.TextSize = 15
    title.Parent = frame

    local function makeBtn(txt, y, fn)
        local b = Instance.new("TextButton")
        b.Size = UDim2.new(1, -16, 0, 32)
        b.Position = UDim2.new(0, 8, 0, y)
        b.Text = txt
        b.BackgroundColor3 = Color3.fromRGB(45, 45, 55)
        b.TextColor3 = Color3.fromRGB(220, 220, 230)
        b.Font = Enum.Font.Gotham
        b.TextSize = 13
        b.Parent = frame
        b.MouseButton1Click:Connect(fn)
        return b
    end

    local bExp = makeBtn("Farm EXP: TẮT", 38, function()
        Cfg.exp = not Cfg.exp
        bExp.Text = "Farm EXP: " .. (Cfg.exp and "BẬT" or "TẮT")
        bExp.BackgroundColor3 = Cfg.exp and Color3.fromRGB(40, 140, 70) or Color3.fromRGB(45, 45, 55)
    end)

    local bBeli = makeBtn("Farm Beli: TẮT", 74, function()
        Cfg.beli = not Cfg.beli
        bBeli.Text = "Farm Beli: " .. (Cfg.beli and "BẬT" or "TẮT")
        bBeli.BackgroundColor3 = Cfg.beli and Color3.fromRGB(40, 140, 70) or Color3.fromRGB(45, 45, 55)
    end)

    local bFruit = makeBtn("Lụm trái: TẮT", 110, function()
        Cfg.fruit = not Cfg.fruit
        bFruit.Text = "Lụm trái: " .. (Cfg.fruit and "BẬT" or "TẮT")
        bFruit.BackgroundColor3 = Cfg.fruit and Color3.fromRGB(40, 140, 70) or Color3.fromRGB(45, 45, 55)
    end)

    local status = Instance.new("TextLabel")
    status.Size = UDim2.new(1, -16, 0, 78)
    status.Position = UDim2.new(0, 8, 0, 150)
    status.BackgroundColor3 = Color3.fromRGB(30, 30, 38)
    status.BorderSizePixel = 0
    status.TextColor3 = Color3.fromRGB(180, 180, 190)
    status.Font = Enum.Font.Gotham
    status.TextSize = 11
    status.Text = "Trạng thái: Chờ lệnh\nKills: 0 | Chests: 0 | Trái: 0"
    status.Parent = frame

    local close = Instance.new("TextButton")
    close.Size = UDim2.new(0, 72, 0, 26)
    close.Position = UDim2.new(1, -80, 1, -34)
    close.Text = "ĐÓNG"
    close.BackgroundColor3 = Color3.fromRGB(60, 60, 70)
    close.TextColor3 = Color3.fromRGB(220, 220, 230)
    close.Font = Enum.Font.Gotham
    close.TextSize = 11
    close.Parent = frame
    close.MouseButton1Click:Connect(function()
        Cfg.exp = false
        Cfg.beli = false
        Cfg.fruit = false
        gui:Destroy()
    end)

    task.spawn(function()
        while gui.Parent do
            status.Text = string.format(
                "Trạng thái: %s\nKills: %d | Chests: %d | Trái: %d",
                Stats.state, Stats.kills, Stats.chests, Stats.fruits
            )
            task.wait(0.4)
        end
    end)
end)
