-- Lokeii Blox Fruits | EMB0 UI + Auto Farm Level
if not game:IsLoaded() then game.Loaded:Wait() end

local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")
local VirtualUser = game:GetService("VirtualUser")
local UserInputService = game:GetService("UserInputService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

local LP = Players.LocalPlayer
local pg = LP:WaitForChild("PlayerGui")
local LOGO_URL = "https://files.catbox.moe/xn7x0p.png"

local LOGO_IMAGE = LOGO_URL
pcall(function()
    local data = game:HttpGet(LOGO_URL)
    if writefile then
        writefile("lokeii_embo.png", data)
        if getcustomasset then
            LOGO_IMAGE = getcustomasset("lokeii_embo.png")
        elseif getsynasset then
            LOGO_IMAGE = getsynasset("lokeii_embo.png")
        end
    end
end)

local Cfg = {
    farmLevel = false,
    teleportLevel = true,
    autoQuest = true,
    bringMob = true,
    flyAttack = true,
    auraDamage = true,
    autoMelee = true,
    autoKen = true,
    minHP = 0.3,
    flyHeight = 14,
    bringRadius = 45,
    auraRadius = 30
}
local Stats = { kills = 0, state = "Chờ lệnh", quest = "Không có", island = "-" }

local function safe(fn, ...)
    local ok, err = pcall(fn, ...)
    if not ok then warn("[Lokeii] " .. tostring(err)) end
    return ok
end

LP.Idled:Connect(function()
    safe(function()
        VirtualUser:CaptureController()
        VirtualUser:ClickButton2(Vector2.new())
    end)
end)

-- ===== LOADING =====
local loadingGui = Instance.new("ScreenGui")
loadingGui.Name = "LokeiiLoading"
loadingGui.ResetOnSpawn = false
loadingGui.IgnoreGuiInset = true
loadingGui.DisplayOrder = 999
loadingGui.Parent = pg

local overlay = Instance.new("Frame")
overlay.Size = UDim2.new(1,0,1,0)
overlay.BackgroundColor3 = Color3.fromRGB(6,8,12)
overlay.BackgroundTransparency = 0.1
overlay.BorderSizePixel = 0
overlay.Parent = loadingGui

local card = Instance.new("Frame")
card.Size = UDim2.new(0,310,0,190)
card.Position = UDim2.new(0.5,-155,0.5,-95)
card.BackgroundColor3 = Color3.fromRGB(14,16,22)
card.BorderSizePixel = 0
card.Parent = loadingGui
local cc = Instance.new("UICorner"); cc.CornerRadius = UDim.new(0,14); cc.Parent = card
local cs = Instance.new("UIStroke"); cs.Color = Color3.fromRGB(70,190,120); cs.Thickness = 1.5; cs.Transparency = 0.2; cs.Parent = card

local logoHolder = Instance.new("Frame")
logoHolder.Size = UDim2.new(0,84,0,84)
logoHolder.Position = UDim2.new(0.5,-42,0,16)
logoHolder.BackgroundColor3 = Color3.fromRGB(8,10,14)
logoHolder.BorderSizePixel = 0
logoHolder.Parent = card
local lhc = Instance.new("UICorner"); lhc.CornerRadius = UDim.new(1,0); lhc.Parent = logoHolder

local logoFallback = Instance.new("TextLabel")
logoFallback.Size = UDim2.new(1,0,1,0)
logoFallback.BackgroundTransparency = 1
logoFallback.Text = "EMBO"
logoFallback.TextColor3 = Color3.fromRGB(90,190,255)
logoFallback.Font = Enum.Font.GothamBlack
logoFallback.TextSize = 18
logoFallback.ZIndex = 1
logoFallback.Parent = logoHolder

local logoImg = Instance.new("ImageLabel")
logoImg.Size = UDim2.new(1,0,1,0)
logoImg.BackgroundTransparency = 1
logoImg.Image = LOGO_IMAGE
logoImg.ScaleType = Enum.ScaleType.Fit
logoImg.ZIndex = 2
logoImg.Parent = logoHolder

local loadTitle = Instance.new("TextLabel")
loadTitle.Size = UDim2.new(1,0,0,28)
loadTitle.Position = UDim2.new(0,0,0,108)
loadTitle.Text = "Đang tải Lokeii Blox Fruits..."
loadTitle.TextColor3 = Color3.fromRGB(225,230,240)
loadTitle.BackgroundTransparency = 1
loadTitle.Font = Enum.Font.GothamBold
loadTitle.TextSize = 15
loadTitle.Parent = card

local barBg = Instance.new("Frame")
barBg.Size = UDim2.new(0.82,0,0,12)
barBg.Position = UDim2.new(0.09,0,0,146)
barBg.BackgroundColor3 = Color3.fromRGB(30,34,44)
barBg.BorderSizePixel = 0
barBg.Parent = card
local bbc = Instance.new("UICorner"); bbc.CornerRadius = UDim.new(1,0); bbc.Parent = barBg

local loadBar = Instance.new("Frame")
loadBar.Size = UDim2.new(0,0,1,0)
loadBar.BackgroundColor3 = Color3.fromRGB(80,200,140)
loadBar.BorderSizePixel = 0
loadBar.Parent = barBg
local lbc = Instance.new("UICorner"); lbc.CornerRadius = UDim.new(1,0); lbc.Parent = loadBar

-- ===== HELPERS =====
local function getRoot()
    if LP.Character then return LP.Character:FindFirstChild("HumanoidRootPart") end
    return nil
end

local function getHumanoid()
    if LP.Character then return LP.Character:FindFirstChildOfClass("Humanoid") end
    return nil
end

local function getLevel()
    local ok, lv = pcall(function()
        local data = LP:FindFirstChild("Data")
        if data and data:FindFirstChild("Level") then
            return data.Level.Value
        end
        return 1
    end)
    if ok and lv then return lv end
    return 1
end

local function equipMelee()
    if not Cfg.autoMelee then return end
    safe(function()
        local char = LP.Character
        if not char then return end
        local current = char:FindFirstChildOfClass("Tool")
        if current and current.ToolType == "Melee" then return end
        for _, tool in ipairs(LP.Backpack:GetChildren()) do
            if tool:IsA("Tool") and tool.ToolType == "Melee" then
                tool.Parent = char
                return
            end
        end
    end)
end

local function enableKen()
    if not Cfg.autoKen then return end
    safe(function()
        local comm = ReplicatedStorage:FindFirstChild("CommF_")
        if comm then
            comm:InvokeServer("Ken", true)
        end
    end)
end

local function getQuestName()
    local ok, q = pcall(function()
        local data = LP:FindFirstChild("Data")
        if not data then return nil end
        local qs = data:FindFirstChild("Quests")
        if not qs then return nil end
        local cur = qs:FindFirstChild("CurrentQuest")
        if cur and cur.Value and cur.Value ~= "" then return cur.Value end
        return nil
    end)
    if ok and q then return q end
    return nil
end

local function findQuestPrompt()
    local root = getRoot()
    if not root then return nil end
    local best, bestDist = nil, math.huge
    for _, obj in ipairs(Workspace:GetDescendants()) do
        if obj:IsA("ProximityPrompt") then
            local parent = obj.Parent
            local name = (parent and parent.Name or ""):lower()
            local act = (obj.ActionText or ""):lower()
            if name:find("quest") or name:find("mysterious") or name:find("job") or act:find("quest") then
                local part = parent:IsA("BasePart") and parent or (parent:FindFirstChild("HumanoidRootPart") or parent:FindFirstChild("Head"))
                if part then
                    local d = (root.Position - part.Position).Magnitude
                    if d < bestDist then
                        best = obj
                        bestDist = d
                    end
                end
            end
        end
    end
    return best
end

local function acceptQuest()
    local prompt = findQuestPrompt()
    if prompt then
        local parent = prompt.Parent
        local part = parent:IsA("BasePart") and parent or (parent:FindFirstChild("HumanoidRootPart") or parent:FindFirstChild("Head"))
        if part then
            local root = getRoot()
            if root then
                safe(function()
                    root.CFrame = CFrame.new(part.Position + Vector3.new(0,3,0))
                end)
                task.wait(0.2)
                safe(function() fireproximityprompt(prompt) end)
                task.wait(0.3)
                return true
            end
        end
    end
    safe(function()
        local comm = ReplicatedStorage:FindFirstChild("CommF_")
        if comm then comm:InvokeServer("StartQuest") end
    end)
    return false
end

local ISLANDS = {
    {min=1, max=10, name="Bandit", title="Starter"},
    {min=10, max=30, name="Jungle", title="Jungle"},
    {min=30, max=60, name="Pirate", title="Pirate Village"},
    {min=60, max=90, name="Desert", title="Desert"},
    {min=90, max=120, name="Snow", title="Frozen Village"},
    {min=120, max=150, name="Marine", title="Marine Fortress"},
    {min=150, max=190, name="Sky", title="Skylands"},
    {min=190, max=250, name="Prison", title="Prison"},
    {min=250, max=300, name="Colosseum", title="Colosseum"},
    {min=300, max=375, name="Magma", title="Magma Village"},
    {min=375, max=450, name="Fishman", title="Underwater City"},
    {min=450, max=525, name="Sky", title="Upper Skylands"},
    {min=525, max=625, name="Fountain", title="Fountain City"},
    {min=625, max=700, name="Raider", title="Raider"},
    {min=700, max=775, name="Swan", title="Swan Pirate"},
    {min=775, max=875, name="Marine", title="Marine"},
    {min=875, max=950, name="Zombie", title="Zombie"},
    {min=950, max=1000, name="Snow", title="Snow"},
    {min=1000, max=1100, name="Lab", title="Lab"},
    {min=1100, max=1250, name="Ship", title="Ship"},
    {min=1250, max=1350, name="Arctic", title="Arctic"},
    {min=1350, max=1425, name="Sea", title="Sea"},
    {min=1425, max=1500, name="Pirate", title="Pirate"},
    {min=1500, max=1575, name="Dragon", title="Dragon"},
    {min=1575, max=1700, name="Marine", title="Marine"},
    {min=1700, max=1775, name="Fishman", title="Fishman"},
    {min=1775, max=1975, name="Skeleton", title="Skeleton"},
    {min=1975, max=2075, name="Cookie", title="Cookie"},
    {min=2075, max=2275, name="Cake", title="Cake"},
    {min=2275, max=99999, name="Cake", title="Cake"}
}

local function getIslandForLevel(lv)
    for _, isl in ipairs(ISLANDS) do
        if lv >= isl.min and lv <= isl.max then
            return isl
        end
    end
    return ISLANDS[#ISLANDS]
end

local function teleportToIsland(isl)
    local root = getRoot()
    if not root then return false end
    local found = nil
    for _, obj in ipairs(Workspace:GetDescendants()) do
        if obj:IsA("Model") and obj.Name:lower():find(isl.name:lower(), 1, true) then
            local part = obj:FindFirstChild("HumanoidRootPart") or obj:FindFirstChild("PrimaryPart") or obj:FindFirstChildWhichIsA("BasePart")
            if part then
                found = part
                break
            end
        end
    end
    if found then
        safe(function()
            root.CFrame = CFrame.new(found.Position + Vector3.new(0, 10, 0))
        end)
        return true
    end
    return false
end

local function findMobByName(name)
    local root = getRoot()
    if not root then return nil end
    local best, bestDist = nil, math.huge
    local cont = Workspace:FindFirstChild("Enemies") or Workspace
    for _, m in ipairs(cont:GetChildren()) do
        if m:IsA("Model") and m:FindFirstChild("HumanoidRootPart") and m:FindFirstChild("Humanoid") and m.Humanoid.Health > 0 then
            if not Players:GetPlayerFromCharacter(m) then
                local match = true
                if name then
                    match = m.Name:lower():find(name:lower(), 1, true) ~= nil
                end
                if match then
                    local d = (root.Position - m.HumanoidRootPart.Position).Magnitude
                    if d < bestDist then
                        best = m
                        bestDist = d
                    end
                end
            end
        end
    end
    return best
end

local function flyTo(pos)
    local root = getRoot()
    if not root then return end
    safe(function()
        root.CFrame = CFrame.new(pos + Vector3.new(0, Cfg.flyHeight, 0))
    end)
end

local function attackMob(mob)
    if not mob or not mob:FindFirstChild("HumanoidRootPart") then return end
    local root = getRoot()
    if not root then return end
    local target = mob.HumanoidRootPart.Position
    if Cfg.flyAttack then flyTo(target) end
    safe(function()
        root.CFrame = CFrame.new(root.Position, Vector3.new(target.X, root.Position.Y, target.Z))
    end)
    safe(function()
        local tool = LP.Character:FindFirstChildOfClass("Tool")
        if tool then tool:Activate() end
    end)
end

local function bringMobs(center)
    if not Cfg.bringMob then return end
    local cont = Workspace:FindFirstChild("Enemies") or Workspace
    for _, m in ipairs(cont:GetChildren()) do
        if m:IsA("Model") and m:FindFirstChild("HumanoidRootPart") and m:FindFirstChild("Humanoid") and m.Humanoid.Health > 0 then
            if not Players:GetPlayerFromCharacter(m) then
                local d = (center - m.HumanoidRootPart.Position).Magnitude
                if d < Cfg.bringRadius then
                    safe(function()
                        m.HumanoidRootPart.CFrame = CFrame.new(center + Vector3.new(math.random(-8,8),0,math.random(-8,8)))
                    end)
                end
            end
        end
    end
end

local function auraDamage()
    if not Cfg.auraDamage then return end
    local root = getRoot()
    if not root then return end
    local cont = Workspace:FindFirstChild("Enemies") or Workspace
    for _, m in ipairs(cont:GetChildren()) do
        if m:IsA("Model") and m:FindFirstChild("HumanoidRootPart") and m:FindFirstChild("Humanoid") and m.Humanoid.Health > 0 then
            if not Players:GetPlayerFromCharacter(m) then
                local d = (root.Position - m.HumanoidRootPart.Position).Magnitude
                if d < Cfg.auraRadius then
                    safe(function()
                        local tool = LP.Character:FindFirstChildOfClass("Tool")
                        if tool then tool:Activate() end
                    end)
                    break
                end
            end
        end
    end
end

-- ===== MAIN LOOP =====
task.spawn(function()
    while true do
        task.wait(0.15)
        local root = getRoot()
        local hum = getHumanoid()
        if root and hum and hum.Health > 0 then
            if hum.Health / hum.MaxHealth < Cfg.minHP then
                Stats.state = "Máu thấp - lùi"
                safe(function() root.CFrame = root.CFrame + Vector3.new(0,20,0) end)
            else
                if Cfg.farmLevel then
                    equipMelee()
                    enableKen()
                    local lv = getLevel()
                    local isl = getIslandForLevel(lv)
                    Stats.island = isl.title
                    local qName = getQuestName()
                    if qName then
                        Stats.quest = qName
                        local mob = findMobByName(qName)
                        if mob then
                            attackMob(mob)
                            bringMobs(mob.HumanoidRootPart.Position)
                            Stats.state = "Farm: " .. qName
                            Stats.kills = Stats.kills + 1
                        else
                            if Cfg.teleportLevel then
                                teleportToIsland(isl)
                                Stats.state = "Tới đảo " .. isl.title
                            end
                        end
                    else
                        if Cfg.autoQuest then
                            acceptQuest()
                            Stats.state = "Nhận quest"
                        elseif Cfg.teleportLevel then
                            teleportToIsland(isl)
                            Stats.state = "Tới đảo " .. isl.title
                        end
                    end
                    auraDamage()
                else
                    Stats.state = "Chờ lệnh"
                end
            end
        end
    end
end)

-- ===== MENU =====
local function buildMenu()
    local gui = Instance.new("ScreenGui")
    gui.Name = "LokeiiMenu"
    gui.ResetOnSpawn = false
    gui.IgnoreGuiInset = true
    gui.DisplayOrder = 998
    gui.Parent = pg

    local iconHolder = Instance.new("Frame")
    iconHolder.Size = UDim2.new(0,62,0,62)
    iconHolder.Position = UDim2.new(0,18,0.42,0)
    iconHolder.BackgroundColor3 = Color3.fromRGB(8,10,14)
    iconHolder.BorderSizePixel = 0
    iconHolder.Parent = gui
    local ihc = Instance.new("UICorner"); ihc.CornerRadius = UDim.new(1,0); ihc.Parent = iconHolder
    local ihs = Instance.new("UIStroke"); ihs.Color = Color3.fromRGB(70,190,120); ihs.Thickness = 2; ihs.Parent = iconHolder

    local iconFallback = Instance.new("TextLabel")
    iconFallback.Size = UDim2.new(1,0,1,0)
    iconFallback.BackgroundTransparency = 1
    iconFallback.Text = "EMBO"
    iconFallback.TextColor3 = Color3.fromRGB(90,190,255)
    iconFallback.Font = Enum.Font.GothamBlack
    iconFallback.TextSize = 13
    iconFallback.ZIndex = 1
    iconFallback.Parent = iconHolder

    local iconImg = Instance.new("ImageLabel")
    iconImg.Size = UDim2.new(1,0,1,0)
    iconImg.BackgroundTransparency = 1
    iconImg.Image = LOGO_IMAGE
    iconImg.ScaleType = Enum.ScaleType.Fit
    iconImg.ZIndex = 2
    iconImg.Parent = iconHolder

    local iconBtn = Instance.new("TextButton")
    iconBtn.Size = UDim2.new(1,0,1,0)
    iconBtn.BackgroundTransparency = 1
    iconBtn.Text = ""
    iconBtn.ZIndex = 3
    iconBtn.Parent = iconHolder

    local frame = Instance.new("Frame")
    frame.Size = UDim2.new(0,300,0,420)
    frame.Position = UDim2.new(0,90,0.18,0)
    frame.BackgroundColor3 = Color3.fromRGB(16,18,24)
    frame.BorderSizePixel = 0
    frame.Visible = false
    frame.Parent = gui
    local fc = Instance.new("UICorner"); fc.CornerRadius = UDim.new(0,12); fc.Parent = frame
    local fs = Instance.new("UIStroke"); fs.Color = Color3.fromRGB(70,190,120); fs.Thickness = 1.2; fs.Transparency = 0.35; fs.Parent = frame

    local grad = Instance.new("UIGradient")
    grad.Color = ColorSequence.new(Color3.fromRGB(18,20,28), Color3.fromRGB(10,12,18))
    grad.Rotation = 90
    grad.Parent = frame

    local header = Instance.new("Frame")
    header.Size = UDim2.new(1,0,0,40)
    header.BackgroundColor3 = Color3.fromRGB(24,26,36)
    header.BorderSizePixel = 0
    header.Parent = frame
    local hc = Instance.new("UICorner"); hc.CornerRadius = UDim.new(0,12); hc.Parent = header
    local hgrad = Instance.new("UIGradient")
    hgrad.Color = ColorSequence.new(Color3.fromRGB(40,44,60), Color3.fromRGB(20,22,30))
    hgrad.Parent = header

    local title = Instance.new("TextLabel")
    title.Size = UDim2.new(1,-20,1,0)
    title.Position = UDim2.new(0,12,0,0)
    title.Text = "LOKEII  •  EMB0"
    title.TextColor3 = Color3.fromRGB(235,240,250)
    title.BackgroundTransparency = 1
    title.Font = Enum.Font.GothamBold
    title.TextSize = 15
    title.TextXAlignment = Enum.TextXAlignment.Left
    title.Parent = header

    local dragHint = Instance.new("TextLabel")
    dragHint.Size = UDim2.new(0,40,1,0)
    dragHint.Position = UDim2.new(1,-44,0,0)
    dragHint.Text = "⠿"
    dragHint.TextColor3 = Color3.fromRGB(150,160,175)
    dragHint.BackgroundTransparency = 1
    dragHint.Font = Enum.Font.GothamBold
    dragHint.TextSize = 18
    dragHint.Parent = header

    local function makeToggle(text, y, key)
        local btn = Instance.new("TextButton")
        btn.Size = UDim2.new(1,-20,0,34)
        btn.Position = UDim2.new(0,10,0,y)
        btn.BackgroundColor3 = Color3.fromRGB(36,40,52)
        btn.Text = text .. ": TẮT"
        btn.TextColor3 = Color3.fromRGB(215,220,232)
        btn.Font = Enum.Font.Gotham
        btn.TextSize = 13
        btn.Parent = frame
        local bc = Instance.new("UICorner"); bc.CornerRadius = UDim.new(0,8); bc.Parent = btn
        local bs = Instance.new("UIStroke"); bs.Color = Color3.fromRGB(70,80,100); bs.Thickness = 1; bs.Transparency = 0.5; bs.Parent = btn
        btn.MouseButton1Click:Connect(function()
            Cfg[key] = not Cfg[key]
            local on = Cfg[key]
            btn.Text = text .. ": " .. (on and "BẬT" or "TẮT")
            TweenService:Create(btn, TweenInfo.new(0.15), {
                BackgroundColor3 = on and Color3.fromRGB(34,120,70) or Color3.fromRGB(36,40,52)
            }):Play()
            TweenService:Create(bs, TweenInfo.new(0.15), {
                Color = on and Color3.fromRGB(80,220,140) or Color3.fromRGB(70,80,100),
                Transparency = on and 0.1 or 0.5
            }):Play()
        end)
        return btn
    end

    makeToggle("Auto Farm Level", 46, "farmLevel")
    makeToggle("Teleport theo level", 84, "teleportLevel")
    makeToggle("Auto nhận quest", 122, "autoQuest")
    makeToggle("Gom quái", 160, "bringMob")
    makeToggle("Bay lên đánh", 198, "flyAttack")
    makeToggle("Aura sát thương", 236, "auraDamage")
    makeToggle("Auto dùng võ", 274, "autoMelee")
    makeToggle("Thiên Lý Nhãn (Ken)", 312, "autoKen")

    local status = Instance.new("TextLabel")
    status.Size = UDim2.new(1,-20,0,54)
    status.Position = UDim2.new(0,10,0,352)
    status.BackgroundColor3 = Color3.fromRGB(22,24,34)
    status.BorderSizePixel = 0
    status.TextColor3 = Color3.fromRGB(170,178,195)
    status.Font = Enum.Font.Gotham
    status.TextSize = 11
    status.TextWrapped = true
    status.Text = "Chờ lệnh | Quest: - | Đảo: -"
    status.Parent = frame
    local sc = Instance.new("UICorner"); sc.CornerRadius = UDim.new(0,8); sc.Parent = status
    local ss = Instance.new("UIStroke"); ss.Color = Color3.fromRGB(60,70,90); ss.Thickness = 1; ss.Transparency = 0.6; ss.Parent = status

    local close = Instance.new("TextButton")
    close.Size = UDim2.new(0,84,0,28)
    close.Position = UDim2.new(1,-94,1,-34)
    close.Text = "ĐÓNG"
    close.BackgroundColor3 = Color3.fromRGB(54,58,72)
    close.TextColor3 = Color3.fromRGB(220,225,235)
    close.Font = Enum.Font.GothamBold
    close.TextSize = 12
    close.Parent = frame
    local clc = Instance.new("UICorner"); clc.CornerRadius = UDim.new(0,8); clc.Parent = close
    close.MouseButton1Click:Connect(function()
        Cfg.farmLevel = false
        frame.Visible = false
    end)

    iconBtn.MouseButton1Click:Connect(function()
        frame.Visible = not frame.Visible
    end)

    local draggingIcon, iconStartPos, iconStartInput = false, nil, nil
    iconBtn.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            draggingIcon = true
            iconStartInput = input.Position
            iconStartPos = iconHolder.Position
            input.Changed:Connect(function()
                if input.UserInputState == Enum.UserInputState.End then draggingIcon = false end
            end)
        end
    end)
    UserInputService.InputChanged:Connect(function(input)
        if draggingIcon and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
            local delta = input.Position - iconStartInput
            iconHolder.Position = UDim2.new(iconStartPos.X.Scale, iconStartPos.X.Offset + delta.X, iconStartPos.Y.Scale, iconStartPos.Y.Offset + delta.Y)
        end
    end)

    local draggingFrame, frameStartPos, frameStartInput = false, nil, nil
    header.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            draggingFrame = true
            frameStartInput = input.Position
            frameStartPos = frame.Position
            input.Changed:Connect(function()
                if input.UserInputState == Enum.UserInputState.End then draggingFrame = false end
            end)
        end
    end)
    UserInputService.InputChanged:Connect(function(input)
        if draggingFrame and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
            local delta = input.Position - frameStartInput
            frame.Position = UDim2.new(frameStartPos.X.Scale, frameStartPos.X.Offset + delta.X, frameStartPos.Y.Scale, frameStartPos.Y.Offset + delta.Y)
        end
    end)

    task.spawn(function()
        while gui.Parent do
            status.Text = string.format("%s | Quest: %s | Đảo: %s | Kill: %d", Stats.state, Stats.quest, Stats.island, Stats.kills)
            task.wait(0.4)
        end
    end)
end

-- ===== BOOT =====
task.spawn(function()
    for i = 0, 16 do
        task.wait(0.1)
        safe(function()
            TweenService:Create(loadBar, TweenInfo.new(0.1), {Size = UDim2.new(i/16,0,1,0)}):Play()
        end)
    end
    task.wait(0.2)
    loadingGui:Destroy()
    buildMenu()
end)
