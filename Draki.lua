-- ============================================================
--  draki.lua  —  Blox Fruits hub (self-contained, no loader)
-- ============================================================
local Players           = game:GetService("Players")
local RunService        = game:GetService("RunService")
local Workspace         = game:GetService("Workspace")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local VirtualUser       = game:GetService("VirtualUser")
local StarterGui        = game:GetService("StarterGui")
local UserInputService  = game:GetService("UserInputService")
local TweenService      = game:GetService("TweenService")
local LP = Players.LocalPlayer

-- ============================================================
--  THEME (cam -> đỏ)
-- ============================================================
local Theme = {
    Accent      = Color3.fromRGB(255, 120, 0),   -- cam
    Accent2     = Color3.fromRGB(220, 30, 30),   -- đỏ
    Bg          = Color3.fromRGB(18, 18, 22),
    Panel       = Color3.fromRGB(26, 26, 32),
    PanelLight  = Color3.fromRGB(34, 34, 42),
    Text        = Color3.fromRGB(240, 240, 240),
    TextDim     = Color3.fromRGB(150, 150, 160),
    Stroke      = Color3.fromRGB(55, 55, 65),
}
local function gradient(parent)
    local g = Instance.new("UIGradient")
    g.Color = ColorSequence.new(Theme.Accent, Theme.Accent2)
    g.Rotation = 90
    g.Parent = parent
    return g
end

-- ============================================================
--  UI LIBRARY
-- ============================================================
local Draki = {}
Draki.Flags = {}
Draki.Windows = {}

local gui = Instance.new("ScreenGui")
gui.Name = "draki"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = true
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
pcall(function() gui.Parent = game:GetService("CoreGui") end)
if not gui.Parent then gui.Parent = LP:WaitForChild("PlayerGui") end

-- Toggle Button
local toggleBtn = Instance.new("TextButton")
toggleBtn.Name = "drakiToggle"
toggleBtn.Size = UDim2.new(0, 54, 0, 54)
toggleBtn.Position = UDim2.new(0, 20, 0.5, -27)
toggleBtn.BackgroundColor3 = Theme.Accent
toggleBtn.Text = "đ"
toggleBtn.TextColor3 = Theme.Text
toggleBtn.Font = Enum.Font.GothamBlack
toggleBtn.TextSize = 26
toggleBtn.AutoButtonColor = false
toggleBtn.BorderSizePixel = 0
toggleBtn.ZIndex = 999
toggleBtn.Parent = gui
Instance.new("UICorner", toggleBtn).CornerRadius = UDim.new(0, 12)
local btnStroke = Instance.new("UIStroke", toggleBtn); btnStroke.Color = Theme.Accent2; btnStroke.Thickness = 2
gradient(toggleBtn)

-- Main Window
local main = Instance.new("Frame")
main.Name = "Main"
main.Size = UDim2.new(0, 560, 0, 400)
main.Position = UDim2.new(0.5, -280, 0.5, -200)
main.BackgroundColor3 = Theme.Bg
main.BorderSizePixel = 0
main.Visible = false
main.ZIndex = 500
main.Parent = gui
Instance.new("UICorner", main).CornerRadius = UDim.new(0, 14)
local mainStroke = Instance.new("UIStroke", main); mainStroke.Color = Theme.Stroke; mainStroke.Thickness = 1

-- Header
local header = Instance.new("Frame")
header.Size = UDim2.new(1, 0, 0, 48)
header.BackgroundColor3 = Theme.Panel
header.BorderSizePixel = 0
header.ZIndex = 501
header.Parent = main
Instance.new("UICorner", header).CornerRadius = UDim.new(0, 14)
local hfix = Instance.new("Frame", header)
hfix.Size = UDim2.new(1, 0, 0, 14); hfix.Position = UDim2.new(0, 0, 1, -14)
hfix.BackgroundColor3 = Theme.Panel; hfix.BorderSizePixel = 0; hfix.ZIndex = 501
gradient(header)

local title = Instance.new("TextLabel")
title.Size = UDim2.new(0, 200, 1, 0)
title.Position = UDim2.new(0, 18, 0, 0)
title.BackgroundTransparency = 1
title.Text = "draki"
title.Font = Enum.Font.GothamBlack
title.TextSize = 22
title.TextColor3 = Theme.Text
title.TextXAlignment = Enum.TextXAlignment.Left
title.ZIndex = 502
title.Parent = header

local closeBtn = Instance.new("TextButton")
closeBtn.Size = UDim2.new(0, 32, 0, 32)
closeBtn.Position = UDim2.new(1, -44, 0.5, -16)
closeBtn.BackgroundColor3 = Theme.Accent2
closeBtn.Text = "×"
closeBtn.TextColor3 = Theme.Text
closeBtn.Font = Enum.Font.GothamBold
closeBtn.TextSize = 22
closeBtn.BorderSizePixel = 0
closeBtn.ZIndex = 502
closeBtn.Parent = header
Instance.new("UICorner", closeBtn).CornerRadius = UDim.new(0, 8)

-- Body & Sidebar
local body = Instance.new("Frame")
body.Size = UDim2.new(1, 0, 1, -48)
body.Position = UDim2.new(0, 0, 0, 48)
body.BackgroundTransparency = 1
body.ZIndex = 501
body.Parent = main

local sidebar = Instance.new("Frame")
sidebar.Size = UDim2.new(0, 150, 1, 0)
sidebar.BackgroundColor3 = Theme.Panel
sidebar.BorderSizePixel = 0
sidebar.ZIndex = 501
sidebar.Parent = body
Instance.new("UICorner", sidebar).CornerRadius = UDim.new(0, 0)
local sL = Instance.new("UIListLayout", sidebar)
sL.Padding = UDim.new(0, 6); sL.SortOrder = Enum.SortOrder.LayoutOrder
local sPad = Instance.new("UIPadding", sidebar)
sPad.PaddingTop = UDim.new(0, 10); sPad.PaddingLeft = UDim.new(0, 8); sPad.PaddingRight = UDim.new(0, 8)

local content = Instance.new("Frame")
content.Size = UDim2.new(1, -150, 1, 0)
content.Position = UDim2.new(0, 150, 0, 0)
content.BackgroundTransparency = 1
content.ZIndex = 501
content.Parent = body

local tabs = {}
local currentTab
local order = 0

local function makePage(name)
    local page = Instance.new("ScrollingFrame")
    page.Name = name
    page.Size = UDim2.new(1, -20, 1, -20)
    page.Position = UDim2.new(0, 10, 0, 10)
    page.BackgroundTransparency = 1
    page.BorderSizePixel = 0
    page.ScrollBarThickness = 4
    page.ScrollBarImageColor3 = Theme.Accent
    page.CanvasSize = UDim2.new(0, 0, 0, 0)
    page.AutomaticCanvasSize = Enum.AutomaticSize.Y
    page.Visible = false
    page.ZIndex = 502
    page.Parent = content
    local ll = Instance.new("UIListLayout", page)
    ll.Padding = UDim.new(0, 8); ll.SortOrder = Enum.SortOrder.LayoutOrder
    return page
end

local function selectTab(name)
    for n, p in pairs(tabs.pages) do p.Visible = (n == name) end
    for n, b in pairs(tabs.buttons) do
        b.BackgroundColor3 = (n == name) and Theme.Accent or Theme.PanelLight
        b.TextColor3 = (n == name) and Theme.Text or Theme.TextDim
    end
    currentTab = name
end

tabs.pages = {}
tabs.buttons = {}

function Draki:AddTab(name)
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(1, 0, 0, 36)
    btn.BackgroundColor3 = Theme.PanelLight
    btn.Text = name
    btn.Font = Enum.Font.GothamMedium
    btn.TextSize = 14
    btn.TextColor3 = Theme.TextDim
    btn.BorderSizePixel = 0
    btn.ZIndex = 502
    btn.Parent = sidebar
    Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 8)
    local page = makePage(name)
    tabs.pages[name] = page
    tabs.buttons[name] = btn
    btn.MouseButton1Click:Connect(function() selectTab(name) end)
    if not currentTab then selectTab(name) end
    return page
end

-- Widgets
function Draki:AddToggle(page, text, default, callback)
    local flag = text
    self.Flags[flag] = default or false
    local row = Instance.new("TextButton")
    row.Size = UDim2.new(1, 0, 0, 40)
    row.BackgroundColor3 = Theme.Panel
    row.Text = ""
    row.BorderSizePixel = 0
    row.ZIndex = 502
    row.Parent = page
    Instance.new("UICorner", row).CornerRadius = UDim.new(0, 10)
    local lbl = Instance.new("TextLabel", row)
    lbl.Size = UDim2.new(1, -70, 1, 0); lbl.Position = UDim2.new(0, 14, 0, 0)
    lbl.BackgroundTransparency = 1; lbl.Text = text
    lbl.Font = Enum.Font.GothamMedium; lbl.TextSize = 14
    lbl.TextColor3 = Theme.Text; lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.ZIndex = 503
    local sw = Instance.new("Frame", row)
    sw.Size = UDim2.new(0, 46, 0, 24); sw.Position = UDim2.new(1, -60, 0.5, -12)
    sw.BackgroundColor3 = self.Flags[flag] and Theme.Accent or Theme.PanelLight
    sw.BorderSizePixel = 0; sw.ZIndex = 503
    Instance.new("UICorner", sw).CornerRadius = UDim.new(1, 0)
    local kn = Instance.new("Frame", sw)
    kn.Size = UDim2.new(0, 18, 0, 18); kn.Position = UDim2.new(0, self.Flags[flag] and 25 or 3, 0.5, -9)
    kn.BackgroundColor3 = Theme.Text; kn.BorderSizePixel = 0; kn.ZIndex = 504
    Instance.new("UICorner", kn).CornerRadius = UDim.new(1, 0)
    local function setState(v)
        self.Flags[flag] = v
        TweenService:Create(sw, TweenInfo.new(0.15), {BackgroundColor3 = v and Theme.Accent or Theme.PanelLight}):Play()
        TweenService:Create(kn, TweenInfo.new(0.15), {Position = UDim2.new(0, v and 25 or 3, 0.5, -9)}):Play()
        if callback then pcall(callback, v) end
    end
    row.MouseButton1Click:Connect(function() setState(not self.Flags[flag]) end)
    return setState
end

function Draki:AddSlider(page, text, min, max, default, callback)
    local row = Instance.new("Frame")
    row.Size = UDim2.new(1, 0, 0, 58)
    row.BackgroundColor3 = Theme.Panel
    row.BorderSizePixel = 0
    row.ZIndex = 502
    row.Parent = page
    Instance.new("UICorner", row).CornerRadius = UDim.new(0, 10)
    local lbl = Instance.new("TextLabel", row)
    lbl.Size = UDim2.new(1, -100, 0, 24); lbl.Position = UDim2.new(0, 14, 0, 6)
    lbl.BackgroundTransparency = 1; lbl.Text = text .. ": " .. default
    lbl.Font = Enum.Font.GothamMedium; lbl.TextSize = 14
    lbl.TextColor3 = Theme.Text; lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.ZIndex = 503
    local track = Instance.new("Frame", row)
    track.Size = UDim2.new(1, -28, 0, 6); track.Position = UDim2.new(0, 14, 1, -18)
    track.BackgroundColor3 = Theme.PanelLight; track.BorderSizePixel = 0; track.ZIndex = 503
    Instance.new("UICorner", track).CornerRadius = UDim.new(1, 0)
    local fill = Instance.new("Frame", track)
    fill.Size = UDim2.new((default - min) / (max - min), 0, 1, 0)
    fill.BackgroundColor3 = Theme.Accent; fill.BorderSizePixel = 0; fill.ZIndex = 504
    gradient(fill)
    Instance.new("UICorner", fill).CornerRadius = UDim.new(1, 0)
    local val = default
    local function setFromX(x)
        local rel = math.clamp((x - track.AbsolutePosition.X) / track.AbsoluteSize.X, 0, 1)
        val = math.floor(min + (max - min) * rel + 0.5)
        fill.Size = UDim2.new(rel, 0, 1, 0)
        lbl.Text = text .. ": " .. val
        if callback then pcall(callback, val) end
    end
    track.InputBegan:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
            local conn
            conn = UserInputService.InputChanged:Connect(function(inp)
                if inp.UserInputType == Enum.UserInputType.MouseMovement or inp.UserInputType == Enum.UserInputType.Touch then
                    setFromX(inp.Position.X)
                end
            end)
            UserInputService.InputEnded:Connect(function(inp)
                if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
                    if conn then conn:Disconnect() end
                end
            end)
            setFromX(i.Position.X)
        end
    end)
    return function() return val end
end

function Draki:AddButton(page, text, callback)
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(1, 0, 0, 38)
    btn.BackgroundColor3 = Theme.Panel
    btn.Text = text
    btn.Font = Enum.Font.GothamMedium
    btn.TextSize = 14
    btn.TextColor3 = Theme.Text
    btn.BorderSizePixel = 0
    btn.ZIndex = 502
    btn.Parent = page
    Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 10)
    local grad = gradient(btn)
    grad.Transparency = NumberSequence.new(1)
    btn.MouseEnter:Connect(function() grad.Transparency = NumberSequence.new(0.85) end)
    btn.MouseLeave:Connect(function() grad.Transparency = NumberSequence.new(1) end)
    btn.MouseButton1Click:Connect(function() if callback then pcall(callback) end end)
end

-- Window toggle & Drag
local open = false
toggleBtn.MouseButton1Click:Connect(function() open = not open; main.Visible = open end)
closeBtn.MouseButton1Click:Connect(function() open = false; main.Visible = false end)

local dragging, dragStart, startPos
header.InputBegan:Connect(function(i)
    if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
        dragging = true; dragStart = i.Position; startPos = main.Position
    end
end)
UserInputService.InputChanged:Connect(function(i)
    if dragging and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then
        local d = i.Position - dragStart
        main.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + d.X, startPos.Y.Scale, startPos.Y.Offset + d.Y)
    end
end)
UserInputService.InputEnded:Connect(function(i)
    if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
        dragging = false
    end
end)

-- ============================================================
--  MODULES (Config & Logic)
-- ============================================================
local Config = {
    AutoFarm = false, AutoClick = false, AutoHaki = false, AutoDevilFruit = false,
    AutoChest = false, AutoQuest = false, KillAura = false, Noclip = false,
    BringMobs = false, FarmRange = 150, AttackDelay = 0.15,
}

local function notify(t, x)
    pcall(function() StarterGui:SetCore("SendNotification", {Title = t, Text = x, Duration = 3}) end)
end

local function getChar()
    local c = LP.Character
    if not c or not c.Parent then c = LP.CharacterAdded:Wait() end
    local h = c:FindFirstChildOfClass("Humanoid")
    while not h or h.Health <= 0 do RunService.Heartbeat:Wait(); h = c:FindFirstChildOfClass("Humanoid") end
    return c, h
end
local function getRoot() local c = getChar(); return c and c:FindFirstChild("HumanoidRootPart") end

local Remotes = {}
local function resolveRemotes()
    local rf = ReplicatedStorage:FindFirstChild("Remotes")
    if not rf then
        for _, v in ipairs(ReplicatedStorage:GetDescendants()) do
            if v:IsA("Folder") and v.Name:lower():find("remote") then rf = v; break end
        end
    end
    if rf then for _, r in ipairs(rf:GetChildren()) do Remotes[r.Name] = r end end
end
resolveRemotes()

local function fire(name, ...)
    local r = Remotes[name]
    if r and r:IsA("RemoteEvent") then pcall(function() r:FireServer(...) end)
    elseif r and r:IsA("RemoteFunction") then pcall(function() return r:InvokeServer(...) end) end
end

LP.Idled:Connect(function() VirtualUser:CaptureController(); VirtualUser:ClickButton2(Vector2.new()) end)

task.spawn(function() -- Haki
    while task.wait(1) do
        if not Config.AutoHaki then continue end
        pcall(function()
            local b = LP.Backpack:FindFirstChild("Buso") or LP.Character:FindFirstChild("Buso")
            local h = LP.Character and LP.Character:FindFirstChildOfClass("Humanoid")
            if b and b:IsA("Tool") and h then h:EquipTool(b) end
        end)
    end
end)

task.spawn(function() -- Fruit
    while task.wait(3) do
        if not Config.AutoDevilFruit then continue end
        pcall(function()
            local h = LP.Character and LP.Character:FindFirstChildOfClass("Humanoid"); if not h then return end
            for _, t in ipairs(LP.Backpack:GetChildren()) do
                if t:IsA("Tool") and (t:FindFirstChild("Fruit") or t.Name:find("Fruit")) then h:EquipTool(t); break end
            end
        end)
    end
end)

local function getMobs()
    local root = getRoot(); if not root then return {} end
    local list = {}
    for _, m in ipairs(Workspace:GetDescendants()) do
        if m:IsA("Model") then
            local hum = m:FindFirstChildOfClass("Humanoid")
            if hum and hum.Health > 0 and m ~= LP.Character then
                local hrp = m:FindFirstChild("HumanoidRootPart")
                if hrp and (hrp.Position - root.Position).Magnitude <= Config.FarmRange then
                    table.insert(list, {model=m, hrp=hrp, hum=hum, dist=(hrp.Position-root.Position).Magnitude})
                end
            end
        end
    end
    table.sort(list, function(a,b) return a.dist < b.dist end)
    return list
end

task.spawn(function() -- Kill Aura
    while task.wait(Config.AttackDelay) do
        if not (Config.KillAura and Config.AutoFarm) then continue end
        pcall(function()
            local c = LP.Character; if not c then return end
            for _, t in ipairs(c:GetChildren()) do
                if t:IsA("Tool") and t:FindFirstChild("Handle") then pcall(function() t:Activate() end) end
            end
            fire("CommF_")
        end)
    end
end)

task.spawn(function() -- Bring Mobs
    while task.wait(0.5) do
        if not Config.BringMobs then continue end
        pcall(function()
            local root = getRoot(); if not root then return end
            for _, m in ipairs(getMobs()) do m.hrp.CFrame = root.CFrame * CFrame.new(0,0,-5) end
        end)
    end
end)

task.spawn(function() -- Chest
    while task.wait(5) do
        if not Config.AutoChest then continue end
        pcall(function()
            local root = getRoot(); if not root then return end
            for _, c in ipairs(Workspace:GetDescendants()) do
                if c:IsA("Model") and c.Name:lower():find("chest") then
                    local h = c:FindFirstChild("HumanoidRootPart") or c:FindFirstChild("Handle")
                    if h and (h.Position - root.Position).Magnitude < 300 then
                        root.CFrame = CFrame.new(h.Position + Vector3.new(0,3,0)); task.wait(0.4)
                    end
                end
            end
        end)
    end
end)

task.spawn(function() -- Quest
    while task.wait(2) do
        if not Config.AutoQuest then continue end
        pcall(function()
            local root = getRoot(); if not root then return end
            for _, n in ipairs(Workspace:GetDescendants()) do
                if n:IsA("Model") and n:FindFirstChildOfClass("Humanoid") and n ~= LP.Character then
                    local hrp = n:FindFirstChild("HumanoidRootPart")
                    if hrp and (n.Name:lower():find("quest") or n.Name:lower():find("master"))
                       and (hrp.Position - root.Position).Magnitude < 40 then
                        local px = hrp:FindFirstChildOfClass("ProximityPrompt")
                        if px then pcall(function() px:InputHoldBegin(); px:InputHoldEnd() end) end
                    end
                end
            end
        end)
    end
end)

task.spawn(function() -- Noclip
    while task.wait(0.1) do
        if not Config.Noclip then continue end
        pcall(function()
            local c = LP.Character; if not c then return end
            for _, p in ipairs(c:GetDescendants()) do
                if p:IsA("BasePart") and p.CanCollide then p.CanCollide = false end
            end
        end)
    end
end)

task.spawn(function() -- Farm
    while task.wait(0.3) do
        if not Config.AutoFarm then continue end
        pcall(function()
            local root = getRoot(); if not root then return end
            local t = getMobs()[1]
            if t then root.CFrame = t.hrp.CFrame * CFrame.new(0,5,0) end
        end)
    end
end)

-- ============================================================
--  WIRE UI
-- ============================================================
local Farm = Draki:AddTab("Farm")
Draki:AddToggle(Farm, "Auto Farm", false, function(v) Config.AutoFarm = v end)
Draki:AddToggle(Farm, "Kill Aura", false, function(v) Config.KillAura = v end)
Draki:AddToggle(Farm, "Bring Mobs", false, function(v) Config.BringMobs = v end)
Draki:AddToggle(Farm, "Auto Click", false, function(v) Config.AutoClick = v end)
Draki:AddSlider(Farm, "Farm Range", 30, 400, 150, function(v) Config.FarmRange = v end)
Draki:AddSlider(Farm, "Attack Delay", 0.05, 1, 0.15, function(v) Config.AttackDelay = v end)

local Util = Draki:AddTab("Utility")
Draki:AddToggle(Util, "Auto Haki", false, function(v) Config.AutoHaki = v end)
Draki:AddToggle(Util, "Auto Devil Fruit", false, function(v) Config.AutoDevilFruit = v end)
Draki:AddToggle(Util, "Auto Chest", false, function(v) Config.AutoChest = v end)
Draki:AddToggle(Util, "Auto Quest", false, function(v) Config.AutoQuest = v end)
Draki:AddToggle(Util, "Noclip", false, function(v) Config.Noclip = v end)

local Misc = Draki:AddTab("Misc")
Draki:AddButton(Misc, "Rejoin Server", function() game:GetService("TeleportService"):Teleport(game.PlaceId, LP) end)
Draki:AddButton(Misc, "Reset Character", function() local c = LP.Character; if c then c:BreakJoints() end end)

notify("draki", "Menu đã load. Bấm nút 'đ' để mở.")
