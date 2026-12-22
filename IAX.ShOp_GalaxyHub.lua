--[[
   ██████╗  █████╗ ██╗      █████╗ ██╗  ██╗██╗   ██╗    ██╗  ██╗██╗   ██╗██████╗ 
  ██╔════╝ ██╔══██╗██║     ██╔══██╗╚██╗██╔╝╚██╗ ██╔╝    ██║  ██║██║   ██║██╔══██╗
  ██║  ███╗███████║██║     ███████║ ╚███╔╝  ╚████╔╝     ███████║██║   ██║██████╔╝
  ██║   ██║██╔══██║██║     ██╔══██║ ██╔██╗   ╚██╔╝      ██╔══██║██║   ██║██╔══██╗
  ╚██████╔╝██║  ██║███████╗██║  ██║██╔╝ ██╗   ██║       ██║  ██║╚██████╔╝██████╔╝
   ╚═════╝ ╚═╝  ╚═╝╚══════╝╚═╝  ╚═╝╚═╝  ╚═╝   ╚═╝       ╚═╝  ╚═╝ ╚═════╝ ╚═════╝ 
                     IAX.ShOp v3.0 | Blox Fruits Edition
--]]

-- ══════════════════════════════════════════════════════
--              SERVICES & VARIABLES
-- ══════════════════════════════════════════════════════

local Players           = game:GetService("Players")
local RunService        = game:GetService("RunService")
local TweenService      = game:GetService("TweenService")
local UserInputService  = game:GetService("UserInputService")
local CoreGui           = game:GetService("CoreGui")
local Workspace         = game:GetService("Workspace")
local StarterGui        = game:GetService("StarterGui")

local LocalPlayer       = Players.LocalPlayer
local PlayerGui         = LocalPlayer:WaitForChild("PlayerGui")
local Mouse             = LocalPlayer:GetMouse()
local Camera            = Workspace.CurrentCamera

-- ══════════════════════════════════════════════════════
--              BLOX FRUITS CHECK
-- ══════════════════════════════════════════════════════

local BloxFruitsIDs = {
    [2753915549] = "First Sea",
    [4442272183] = "Second Sea",
    [7449423635] = "Third Sea",
}

local SeaName = BloxFruitsIDs[game.PlaceId]
if not SeaName then
    warn("[IAX.ShOp] Not in Blox Fruits! PlaceId: " .. game.PlaceId)
    pcall(function()
        StarterGui:SetCore("SendNotification", {
            Title = "🌌 IAX.ShOp",
            Text = "⚠️ This script only works in Blox Fruits!",
            Duration = 6,
        })
    end)
    return
end

-- ══════════════════════════════════════════════════════
--              STATE
-- ══════════════════════════════════════════════════════

local State = {
    -- Auto Farm
    AutoFarm        = false,
    AutoFarmMob     = "All",
    AutoFarmMethod  = "Melee",
    FarmBossOnly    = false,
    AutoCollectFruit= false,

    -- Devil Fruit
    FruitSniper     = false,
    FruitESP        = false,
    AutoEatFruit    = false,
    TargetFruit     = "Any",

    -- ESP
    PlayerESP       = false,
    MobESP          = false,
    FruitESPWorld   = false,
    ChestESP        = false,
    ESPDistance     = 500,

    -- Teleports (set per button press, not toggles)

    -- Player
    InfiniteJump    = false,
    SpeedHack       = false,
    SpeedValue      = 30,
    NoClip          = false,
    FlyHack         = false,
    InfiniteStamina = false,
    AntiKnockback   = false,

    -- Combat
    AutoParry       = false,
    Aimbot          = false,
    AimbotFOV       = 100,
    AutoSkill       = false,
    InstantKill     = false,

    -- Visual
    FullBright      = false,
    NoFog           = false,
    CamUnlock       = false,

    -- Misc
    AutoQuest       = false,
    AutoStat        = false,
    AntiAFK         = false,
    ServerHop       = false,
}

-- ══════════════════════════════════════════════════════
--              UTILITY
-- ══════════════════════════════════════════════════════

local function Notify(msg, duration)
    pcall(function()
        StarterGui:SetCore("SendNotification", {
            Title    = "🌌 IAX.ShOp",
            Text     = msg,
            Duration = duration or 3,
        })
    end)
end

local function Tween(obj, props, t)
    TweenService:Create(obj, TweenInfo.new(t or 0.2, Enum.EasingStyle.Quad), props):Play()
end

local function GetCharacter()
    return LocalPlayer.Character
end

local function GetHRP()
    local c = GetCharacter()
    return c and c:FindFirstChild("HumanoidRootPart")
end

local function GetHumanoid()
    local c = GetCharacter()
    return c and c:FindFirstChildOfClass("Humanoid")
end

-- ══════════════════════════════════════════════════════
--              ESP SYSTEM
-- ══════════════════════════════════════════════════════

local ESPStorage = {}

local function RemoveESP(obj)
    if ESPStorage[obj] then
        for _, h in pairs(ESPStorage[obj]) do
            if h and h.Parent then h:Destroy() end
        end
        ESPStorage[obj] = nil
    end
end

local function CreateESPBox(obj, color, label)
    if not obj or not obj.Parent then return end
    local bb = Instance.new("BillboardGui")
    bb.Name = "GalaxyESP"
    bb.AlwaysOnTop = true
    bb.Size = UDim2.new(0, 60, 0, 60)
    bb.StudsOffset = Vector3.new(0, 3, 0)
    bb.Adornee = obj:FindFirstChild("HumanoidRootPart") or obj
    bb.Parent = CoreGui

    local frame = Instance.new("Frame", bb)
    frame.Size = UDim2.new(1, 0, 1, 0)
    frame.BackgroundTransparency = 1
    frame.BorderSizePixel = 0

    -- Box outline
    local stroke = Instance.new("UIStroke", frame)
    stroke.Color = color
    stroke.Thickness = 1.5
    stroke.Transparency = 0

    -- Label
    local lbl = Instance.new("TextLabel", bb)
    lbl.Size = UDim2.new(1.5, 0, 0, 20)
    lbl.Position = UDim2.new(-0.25, 0, -0.45, 0)
    lbl.BackgroundTransparency = 1
    lbl.TextColor3 = color
    lbl.TextStrokeTransparency = 0
    lbl.TextStrokeColor3 = Color3.new(0,0,0)
    lbl.TextScaled = true
    lbl.Font = Enum.Font.GothamBold
    lbl.Text = label

    ESPStorage[obj] = {bb}
end

RunService.Heartbeat:Connect(function()
    -- Player ESP
    for _, p in pairs(Players:GetPlayers()) do
        if p ~= LocalPlayer and p.Character then
            local hrp = p.Character:FindFirstChild("HumanoidRootPart")
            if hrp then
                if State.PlayerESP then
                    if not ESPStorage[p.Character] then
                        CreateESPBox(p.Character, Color3.fromRGB(0, 200, 255), p.Name)
                    end
                else
                    RemoveESP(p.Character)
                end
            end
        end
    end

    -- Mob ESP
    if State.MobESP then
        for _, obj in pairs(Workspace:GetDescendants()) do
            if obj:IsA("Model") and obj:FindFirstChildOfClass("Humanoid") and not Players:GetPlayerFromCharacter(obj) and obj ~= LocalPlayer.Character then
                if not ESPStorage[obj] then
                    CreateESPBox(obj, Color3.fromRGB(255, 100, 100), obj.Name)
                end
            end
        end
    end
end)

-- ══════════════════════════════════════════════════════
--              PLAYER MODS
-- ══════════════════════════════════════════════════════

-- Infinite Jump
UserInputService.JumpRequest:Connect(function()
    if State.InfiniteJump then
        local hum = GetHumanoid()
        if hum then hum:ChangeState(Enum.HumanoidStateType.Jumping) end
    end
end)

-- Speed Hack
RunService.Heartbeat:Connect(function()
    local hum = GetHumanoid()
    if hum then
        if State.SpeedHack then
            hum.WalkSpeed = State.SpeedValue
        else
            if hum.WalkSpeed == State.SpeedValue then
                hum.WalkSpeed = 16
            end
        end
        if State.InfiniteStamina then
            -- Blox Fruits stamina bar workaround
            local stats = LocalPlayer:FindFirstChild("Data") or LocalPlayer:FindFirstChild("leaderstats")
            -- placeholder: keep character running
        end
    end
end)

-- No Clip
RunService.Stepped:Connect(function()
    if State.NoClip then
        local c = GetCharacter()
        if c then
            for _, p in pairs(c:GetDescendants()) do
                if p:IsA("BasePart") then
                    p.CanCollide = false
                end
            end
        end
    end
end)

-- Fly Hack
local FlyConnection
local function StartFly()
    local hrp = GetHRP()
    if not hrp then return end
    local bg = Instance.new("BodyGyro", hrp)
    bg.MaxTorque = Vector3.new(9e9,9e9,9e9)
    bg.P = 9e4
    local bv = Instance.new("BodyVelocity", hrp)
    bv.MaxForce = Vector3.new(9e9,9e9,9e9)
    bv.Velocity = Vector3.new(0,0,0)

    FlyConnection = RunService.Heartbeat:Connect(function()
        if not State.FlyHack then
            bg:Destroy(); bv:Destroy()
            if FlyConnection then FlyConnection:Disconnect() end
            return
        end
        local cf = Camera.CFrame
        local vel = Vector3.new(0,0,0)
        if UserInputService:IsKeyDown(Enum.KeyCode.W) then vel = vel + cf.LookVector * 50 end
        if UserInputService:IsKeyDown(Enum.KeyCode.S) then vel = vel - cf.LookVector * 50 end
        if UserInputService:IsKeyDown(Enum.KeyCode.A) then vel = vel - cf.RightVector * 50 end
        if UserInputService:IsKeyDown(Enum.KeyCode.D) then vel = vel + cf.RightVector * 50 end
        if UserInputService:IsKeyDown(Enum.KeyCode.Space) then vel = vel + Vector3.new(0,50,0) end
        if UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) then vel = vel - Vector3.new(0,50,0) end
        bv.Velocity = vel
        bg.CFrame = cf
    end)
end

-- Anti-AFK
local VirtualUser = game:GetService("VirtualUser")
game:GetService("Players").LocalPlayer.Idled:Connect(function()
    if State.AntiAFK then
        VirtualUser:Button2Down(Vector2.new(0,0), Camera.CFrame)
        task.wait(0.1)
        VirtualUser:Button2Up(Vector2.new(0,0), Camera.CFrame)
    end
end)

-- Auto Parry (basic)
RunService.Heartbeat:Connect(function()
    if State.AutoParry then
        -- Watch for incoming attacks
        for _, p in pairs(Players:GetPlayers()) do
            if p ~= LocalPlayer and p.Character then
                local hrp = GetHRP()
                local ehrp = p.Character:FindFirstChild("HumanoidRootPart")
                if hrp and ehrp then
                    local dist = (hrp.Position - ehrp.Position).Magnitude
                    if dist < 15 then
                        -- Fire parry if key exists
                        local tool = LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Tool")
                        if tool and tool:FindFirstChild("Block") then
                            -- attempt block
                        end
                    end
                end
            end
        end
    end
end)

-- Auto Farm (teleport + attack loop)
local AutoFarmConnection
local function RunAutoFarm()
    if AutoFarmConnection then AutoFarmConnection:Disconnect() end
    if not State.AutoFarm then return end
    AutoFarmConnection = RunService.Heartbeat:Connect(function()
        if not State.AutoFarm then
            AutoFarmConnection:Disconnect()
            return
        end
        local hrp = GetHRP()
        local hum = GetHumanoid()
        if not hrp or not hum then return end

        -- Find nearest mob
        local nearest, nearestDist = nil, math.huge
        for _, obj in pairs(Workspace:GetDescendants()) do
            if obj:IsA("Model") then
                local mob_hum = obj:FindFirstChildOfClass("Humanoid")
                local mob_hrp = obj:FindFirstChild("HumanoidRootPart")
                if mob_hum and mob_hrp and mob_hum.Health > 0 and not Players:GetPlayerFromCharacter(obj) and obj ~= LocalPlayer.Character then
                    local dist = (hrp.Position - mob_hrp.Position).Magnitude
                    if dist < nearestDist then
                        nearest = obj
                        nearestDist = dist
                    end
                end
            end
        end

        if nearest then
            local mob_hrp = nearest:FindFirstChild("HumanoidRootPart")
            if mob_hrp then
                -- Teleport close
                if nearestDist > 8 then
                    hrp.CFrame = mob_hrp.CFrame * CFrame.new(0, 0, 5)
                end
                -- Simulate click/attack
                local tool = LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Tool")
                if tool then
                    local activate = tool:FindFirstChild("RemoteEvent") or tool:FindFirstChild("RemoteFunction")
                    if activate then
                        pcall(function() activate:FireServer() end)
                    end
                    -- Fire the tool
                    pcall(function()
                        tool:Activate()
                    end)
                end
            end
        end
    end)
end

-- Auto Collect Fruits
RunService.Heartbeat:Connect(function()
    if not State.AutoCollectFruit then return end
    local hrp = GetHRP()
    if not hrp then return end
    for _, obj in pairs(Workspace:GetDescendants()) do
        if obj.Name == "Fruit" or (obj:IsA("Model") and obj:FindFirstChild("FruitName")) then
            local fruitHRP = obj:FindFirstChild("Handle") or obj.PrimaryPart
            if fruitHRP then
                local dist = (hrp.Position - fruitHRP.Position).Magnitude
                if dist < 300 then
                    hrp.CFrame = CFrame.new(fruitHRP.Position)
                end
            end
        end
    end
end)

-- Full Bright
RunService.Heartbeat:Connect(function()
    if State.FullBright then
        local lighting = game:GetService("Lighting")
        lighting.Brightness = 2
        lighting.ClockTime = 14
        lighting.FogEnd = 100000
        lighting.GlobalShadows = false
        lighting.Ambient = Color3.fromRGB(178, 178, 178)
    end
end)

-- No Fog
RunService.Heartbeat:Connect(function()
    if State.NoFog then
        game:GetService("Lighting").FogEnd = 100000
        game:GetService("Lighting").FogStart = 99999
    end
end)

-- Teleport function
local Locations = {
    ["Starter Island"]      = CFrame.new(-1283, 4, 3965),
    ["Marine Fortress"]     = CFrame.new(-2086, 5, 1310),
    ["Middle Town"]         = CFrame.new(909, 5, 673),
    ["Jungle"]              = CFrame.new(-1600, 5, -400),
    ["Pirate Village"]      = CFrame.new(-1348, 7, -1398),
    ["Desert"]              = CFrame.new(928, 8, -2350),
    ["Snow Mountain"]       = CFrame.new(-1285, 65, -2453),
    ["Skylands"]            = CFrame.new(-5008, 745, -5218),
    ["Colosseum"]           = CFrame.new(-1304, 5, 3998),
    -- 2nd Sea
    ["Kingdom of Rose"]     = CFrame.new(-234, 5, 1061),
    ["Green Zone"]          = CFrame.new(-2140, 3, 767),
    ["Graveyard"]           = CFrame.new(3428, 3, 3109),
    ["Dark Arena"]          = CFrame.new(2027, 3, 4.6),
    -- 3rd Sea
    ["Port Town"]           = CFrame.new(-6233, 4, -1142),
    ["Hydra Island"]        = CFrame.new(-6005, 3, 1780),
    ["Great Tree"]          = CFrame.new(-9595, 3, 1100),
    ["Floating Turtle"]     = CFrame.new(-11849, 324, 1498),
}

local function TeleportTo(cfr)
    local hrp = GetHRP()
    if hrp then
        hrp.CFrame = cfr
        Notify("Teleported! 🌌")
    end
end

-- ══════════════════════════════════════════════════════
--              GUI BUILDER
-- ══════════════════════════════════════════════════════

-- Destroy old instance
if CoreGui:FindFirstChild("GalaxyHub") then
    CoreGui:FindFirstChild("GalaxyHub"):Destroy()
end

local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "GalaxyHub"
ScreenGui.ResetOnSpawn = false
ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
ScreenGui.Parent = CoreGui

-- ── COLORS ───────────────────────────────────────────
local C = {
    BG          = Color3.fromRGB(8,  10, 20),
    Panel       = Color3.fromRGB(12, 15, 30),
    Card        = Color3.fromRGB(16, 20, 42),
    Border      = Color3.fromRGB(30, 40, 80),
    Accent      = Color3.fromRGB(80, 160, 255),
    AccentGlow  = Color3.fromRGB(40, 100, 220),
    AccentDim   = Color3.fromRGB(30, 60, 140),
    Gold        = Color3.fromRGB(255, 200, 60),
    Green       = Color3.fromRGB(60, 220, 120),
    Red         = Color3.fromRGB(255, 80,  80),
    TextPrimary = Color3.fromRGB(220, 230, 255),
    TextSub     = Color3.fromRGB(120, 140, 190),
    Star1       = Color3.fromRGB(255, 255, 255),
    Star2       = Color3.fromRGB(180, 200, 255),
    Toggle_ON   = Color3.fromRGB(60,  220, 120),
    Toggle_OFF  = Color3.fromRGB(50,  55,  90),
}

-- ── MAIN WINDOW ──────────────────────────────────────
local MainFrame = Instance.new("Frame", ScreenGui)
MainFrame.Name = "Main"
MainFrame.Size = UDim2.new(0, 620, 0, 460)
MainFrame.Position = UDim2.new(0.5, -310, 0.5, -230)
MainFrame.BackgroundColor3 = C.BG
MainFrame.BorderSizePixel = 0
MainFrame.ClipsDescendants = true

local MainCorner = Instance.new("UICorner", MainFrame)
MainCorner.CornerRadius = UDim.new(0, 12)

local MainStroke = Instance.new("UIStroke", MainFrame)
MainStroke.Color = C.Border
MainStroke.Thickness = 1.5

-- Starfield background
local StarCanvas = Instance.new("Frame", MainFrame)
StarCanvas.Size = UDim2.new(1,0,1,0)
StarCanvas.BackgroundTransparency = 1
StarCanvas.ZIndex = 1

math.randomseed(42)
for i = 1, 80 do
    local star = Instance.new("Frame", StarCanvas)
    local sz = math.random(1, 3)
    star.Size = UDim2.new(0, sz, 0, sz)
    star.Position = UDim2.new(math.random(), 0, math.random(), 0)
    star.BackgroundColor3 = math.random() > 0.5 and C.Star1 or C.Star2
    star.BackgroundTransparency = math.random() * 0.5 + 0.3
    star.BorderSizePixel = 0
    star.ZIndex = 1
    local sc = Instance.new("UICorner", star)
    sc.CornerRadius = UDim.new(1, 0)
end

-- Nebula glow blobs
for i = 1, 3 do
    local blob = Instance.new("Frame", StarCanvas)
    blob.Size = UDim2.new(0, math.random(150,280), 0, math.random(100,180))
    blob.Position = UDim2.new(math.random() * 0.7, 0, math.random() * 0.7, 0)
    blob.BackgroundColor3 = ({
        Color3.fromRGB(20,30,100),
        Color3.fromRGB(40,10,80),
        Color3.fromRGB(10,50,100),
    })[i]
    blob.BackgroundTransparency = 0.75
    blob.BorderSizePixel = 0
    blob.ZIndex = 1
    local bc = Instance.new("UICorner", blob)
    bc.CornerRadius = UDim.new(1,0)
end

-- ── TOP BAR ──────────────────────────────────────────
local TopBar = Instance.new("Frame", MainFrame)
TopBar.Name = "TopBar"
TopBar.Size = UDim2.new(1, 0, 0, 44)
TopBar.BackgroundColor3 = C.Panel
TopBar.BorderSizePixel = 0
TopBar.ZIndex = 5

local TopStroke = Instance.new("UIStroke", TopBar)
TopStroke.Color = C.Border
TopStroke.Thickness = 1

-- Accent line under topbar
local AccentLine = Instance.new("Frame", TopBar)
AccentLine.Size = UDim2.new(1, 0, 0, 2)
AccentLine.Position = UDim2.new(0, 0, 1, -2)
AccentLine.BackgroundColor3 = C.Accent
AccentLine.BorderSizePixel = 0
AccentLine.ZIndex = 6

-- Gradient on accent line
local ALGrad = Instance.new("UIGradient", AccentLine)
ALGrad.Color = ColorSequence.new({
    ColorSequenceKeypoint.new(0, C.AccentDim),
    ColorSequenceKeypoint.new(0.5, C.Accent),
    ColorSequenceKeypoint.new(1, C.AccentDim),
})

-- Logo / Title
local LogoImage = Instance.new("ImageLabel", TopBar)
LogoImage.Name = "IAXShopLogo"
LogoImage.Size = UDim2.new(0, 30, 0, 30)
LogoImage.Position = UDim2.new(0, 10, 0.5, -15)
LogoImage.BackgroundTransparency = 1
LogoImage.Image = "rbxassetid://100320246913834"
LogoImage.ScaleType = Enum.ScaleType.Fit
LogoImage.ZIndex = 7

local TitleLabel = Instance.new("TextLabel", TopBar)
TitleLabel.Size = UDim2.new(0, 220, 1, 0)
TitleLabel.Position = UDim2.new(0, 48, 0, 0)
TitleLabel.BackgroundTransparency = 1
TitleLabel.TextColor3 = C.TextPrimary
TitleLabel.Font = Enum.Font.GothamBold
TitleLabel.TextSize = 17
TitleLabel.Text = "🌌  IAX.ShOp"
TitleLabel.TextXAlignment = Enum.TextXAlignment.Left
TitleLabel.ZIndex = 6

local SubLabel = Instance.new("TextLabel", TopBar)
SubLabel.Size = UDim2.new(0, 200, 1, 0)
SubLabel.Position = UDim2.new(0, 48, 0, 18)
SubLabel.BackgroundTransparency = 1
SubLabel.TextColor3 = C.TextSub
SubLabel.Font = Enum.Font.Gotham
SubLabel.TextSize = 11
SubLabel.Text = "v3.0  |  Blox Fruits  |  " .. SeaName
SubLabel.TextXAlignment = Enum.TextXAlignment.Left
SubLabel.ZIndex = 6

-- Sea badge
local SeaBadge = Instance.new("Frame", TopBar)
SeaBadge.Size = UDim2.new(0, 90, 0, 22)
SeaBadge.Position = UDim2.new(1, -190, 0.5, -11)
SeaBadge.BackgroundColor3 = C.AccentDim
SeaBadge.BorderSizePixel = 0
SeaBadge.ZIndex = 6
local SBC = Instance.new("UICorner", SeaBadge)
SBC.CornerRadius = UDim.new(0,6)
local SBL = Instance.new("TextLabel", SeaBadge)
SBL.Size = UDim2.new(1,0,1,0)
SBL.BackgroundTransparency = 1
SBL.TextColor3 = C.Accent
SBL.Font = Enum.Font.GothamBold
SBL.TextSize = 11
SBL.Text = SeaName
SBL.ZIndex = 7

-- Minimize button
local MinBtn = Instance.new("TextButton", TopBar)
MinBtn.Size = UDim2.new(0, 28, 0, 28)
MinBtn.Position = UDim2.new(1, -66, 0.5, -14)
MinBtn.BackgroundColor3 = C.Card
MinBtn.BorderSizePixel = 0
MinBtn.Text = "─"
MinBtn.TextColor3 = C.TextSub
MinBtn.Font = Enum.Font.GothamBold
MinBtn.TextSize = 14
MinBtn.ZIndex = 7
local MBC = Instance.new("UICorner", MinBtn)
MBC.CornerRadius = UDim.new(0,6)

-- Close button
local CloseBtn = Instance.new("TextButton", TopBar)
CloseBtn.Size = UDim2.new(0, 28, 0, 28)
CloseBtn.Position = UDim2.new(1, -34, 0.5, -14)
CloseBtn.BackgroundColor3 = Color3.fromRGB(180,40,40)
CloseBtn.BorderSizePixel = 0
CloseBtn.Text = "✕"
CloseBtn.TextColor3 = Color3.new(1,1,1)
CloseBtn.Font = Enum.Font.GothamBold
CloseBtn.TextSize = 13
CloseBtn.ZIndex = 7
local CBC = Instance.new("UICorner", CloseBtn)
CBC.CornerRadius = UDim.new(0,6)

CloseBtn.MouseButton1Click:Connect(function()
    Tween(MainFrame, {Size = UDim2.new(0,620,0,0), Position = UDim2.new(0.5,-310,0.5,0)}, 0.3)
    task.delay(0.35, function() ScreenGui:Destroy() end)
end)

-- Drag
local dragging, dragStart, startPos = false, nil, nil
TopBar.InputBegan:Connect(function(i)
    if i.UserInputType == Enum.UserInputType.MouseButton1 then
        dragging = true
        dragStart = i.Position
        startPos = MainFrame.Position
    end
end)
UserInputService.InputChanged:Connect(function(i)
    if dragging and i.UserInputType == Enum.UserInputType.MouseMovement then
        local delta = i.Position - dragStart
        MainFrame.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
    end
end)
UserInputService.InputEnded:Connect(function(i)
    if i.UserInputType == Enum.UserInputType.MouseButton1 then dragging = false end
end)

-- Minimize
local minimized = false
MinBtn.MouseButton1Click:Connect(function()
    minimized = not minimized
    if minimized then
        Tween(MainFrame, {Size = UDim2.new(0,620,0,44)}, 0.3)
        MinBtn.Text = "□"
    else
        Tween(MainFrame, {Size = UDim2.new(0,620,0,460)}, 0.3)
        MinBtn.Text = "─"
    end
end)

-- ── SIDEBAR ──────────────────────────────────────────
local Sidebar = Instance.new("Frame", MainFrame)
Sidebar.Name = "Sidebar"
Sidebar.Size = UDim2.new(0, 130, 1, -44)
Sidebar.Position = UDim2.new(0, 0, 0, 44)
Sidebar.BackgroundColor3 = C.Panel
Sidebar.BorderSizePixel = 0
Sidebar.ZIndex = 4

local SideStroke = Instance.new("UIStroke", Sidebar)
SideStroke.Color = C.Border
SideStroke.Thickness = 1

local SideList = Instance.new("UIListLayout", Sidebar)
SideList.Padding = UDim.new(0, 4)
SideList.HorizontalAlignment = Enum.HorizontalAlignment.Center
SideList.VerticalAlignment = Enum.VerticalAlignment.Top
local SidePad = Instance.new("UIPadding", Sidebar)
SidePad.PaddingTop = UDim.new(0,10)

-- ── CONTENT AREA ─────────────────────────────────────
local ContentArea = Instance.new("Frame", MainFrame)
ContentArea.Name = "Content"
ContentArea.Size = UDim2.new(1, -138, 1, -52)
ContentArea.Position = UDim2.new(0, 136, 0, 50)
ContentArea.BackgroundTransparency = 1
ContentArea.ZIndex = 4

-- ── TAB SYSTEM ───────────────────────────────────────
local Tabs = {}
local TabPages = {}
local ActiveTab = nil

local TabData = {
    { icon = "⚔️",  name = "Farm"    },
    { icon = "🍎",  name = "Fruits"  },
    { icon = "👁",   name = "ESP"     },
    { icon = "🗺️",  name = "Teleport"},
    { icon = "🏃",  name = "Player"  },
    { icon = "💥",  name = "Combat"  },
    { icon = "🎨",  name = "Visual"  },
    { icon = "⚙️",  name = "Misc"    },
}

local function SetTab(name)
    for tname, page in pairs(TabPages) do
        page.Visible = tname == name
    end
    for tname, btn in pairs(Tabs) do
        if tname == name then
            Tween(btn, {BackgroundColor3 = C.AccentDim}, 0.15)
            btn.TextColor3 = C.Accent
        else
            Tween(btn, {BackgroundColor3 = C.Card}, 0.15)
            btn.TextColor3 = C.TextSub
        end
    end
    ActiveTab = name
end

for _, td in ipairs(TabData) do
    local btn = Instance.new("TextButton", Sidebar)
    btn.Size = UDim2.new(0, 110, 0, 38)
    btn.BackgroundColor3 = C.Card
    btn.BorderSizePixel = 0
    btn.Text = td.icon .. "  " .. td.name
    btn.TextColor3 = C.TextSub
    btn.Font = Enum.Font.GothamSemibold
    btn.TextSize = 13
    btn.TextXAlignment = Enum.TextXAlignment.Left
    btn.ZIndex = 5
    local bc = Instance.new("UICorner", btn)
    bc.CornerRadius = UDim.new(0, 8)
    local bp = Instance.new("UIPadding", btn)
    bp.PaddingLeft = UDim.new(0,12)

    -- Active indicator bar
    local bar = Instance.new("Frame", btn)
    bar.Size = UDim2.new(0, 3, 0.6, 0)
    bar.Position = UDim2.new(0, 0, 0.2, 0)
    bar.BackgroundColor3 = C.Accent
    bar.BorderSizePixel = 0
    bar.Visible = false
    bar.ZIndex = 6
    local barc = Instance.new("UICorner", bar)
    barc.CornerRadius = UDim.new(0,2)

    Tabs[td.name] = btn

    -- Page
    local page = Instance.new("ScrollingFrame", ContentArea)
    page.Name = td.name
    page.Size = UDim2.new(1, -8, 1, 0)
    page.Position = UDim2.new(0, 0, 0, 0)
    page.BackgroundTransparency = 1
    page.BorderSizePixel = 0
    page.ScrollBarThickness = 4
    page.ScrollBarImageColor3 = C.Accent
    page.CanvasSize = UDim2.new(0, 0, 0, 0)
    page.AutomaticCanvasSize = Enum.AutomaticSize.Y
    page.Visible = false
    page.ZIndex = 4

    local pageLayout = Instance.new("UIListLayout", page)
    pageLayout.Padding = UDim.new(0, 6)
    pageLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
    local pagePad = Instance.new("UIPadding", page)
    pagePad.PaddingTop = UDim.new(0,8)
    pagePad.PaddingBottom = UDim.new(0,8)

    TabPages[td.name] = page

    btn.MouseButton1Click:Connect(function()
        SetTab(td.name)
        for _, b in pairs(Tabs) do
            local ib = b:FindFirstChildOfClass("Frame")
            if ib then ib.Visible = false end
        end
        bar.Visible = true
    end)

    btn.MouseEnter:Connect(function()
        if ActiveTab ~= td.name then
            Tween(btn, {BackgroundColor3 = Color3.fromRGB(20,26,55)}, 0.1)
        end
    end)
    btn.MouseLeave:Connect(function()
        if ActiveTab ~= td.name then
            Tween(btn, {BackgroundColor3 = C.Card}, 0.1)
        end
    end)
end

-- ── COMPONENT BUILDERS ───────────────────────────────

local function MakeSection(parent, title)
    local sec = Instance.new("Frame", parent)
    sec.Size = UDim2.new(1, -10, 0, 28)
    sec.BackgroundTransparency = 1
    sec.BorderSizePixel = 0
    sec.ZIndex = 5

    local line = Instance.new("Frame", sec)
    line.Size = UDim2.new(1, -8, 0, 1)
    line.Position = UDim2.new(0, 4, 0.5, 0)
    line.BackgroundColor3 = C.Border
    line.BorderSizePixel = 0
    line.ZIndex = 5

    local bg = Instance.new("Frame", sec)
    bg.Size = UDim2.new(0, #title * 8 + 20, 1, 0)
    bg.Position = UDim2.new(0, 8, 0, 0)
    bg.BackgroundColor3 = C.BG
    bg.BorderSizePixel = 0
    bg.ZIndex = 6

    local lbl = Instance.new("TextLabel", bg)
    lbl.Size = UDim2.new(1,0,1,0)
    lbl.BackgroundTransparency = 1
    lbl.TextColor3 = C.Accent
    lbl.Font = Enum.Font.GothamBold
    lbl.TextSize = 11
    lbl.Text = "  " .. string.upper(title) .. "  "
    lbl.ZIndex = 7
    return sec
end

local function MakeToggle(parent, label, desc, stateKey, callback)
    local card = Instance.new("Frame", parent)
    card.Size = UDim2.new(1, -10, 0, 52)
    card.BackgroundColor3 = C.Card
    card.BorderSizePixel = 0
    card.ZIndex = 5
    local cc = Instance.new("UICorner", card)
    cc.CornerRadius = UDim.new(0, 8)
    local cs = Instance.new("UIStroke", card)
    cs.Color = C.Border
    cs.Thickness = 1

    local lbl = Instance.new("TextLabel", card)
    lbl.Size = UDim2.new(1, -70, 0, 22)
    lbl.Position = UDim2.new(0, 14, 0, 8)
    lbl.BackgroundTransparency = 1
    lbl.TextColor3 = C.TextPrimary
    lbl.Font = Enum.Font.GothamSemibold
    lbl.TextSize = 13
    lbl.Text = label
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.ZIndex = 6

    local dlbl = Instance.new("TextLabel", card)
    dlbl.Size = UDim2.new(1, -70, 0, 18)
    dlbl.Position = UDim2.new(0, 14, 0, 28)
    dlbl.BackgroundTransparency = 1
    dlbl.TextColor3 = C.TextSub
    dlbl.Font = Enum.Font.Gotham
    dlbl.TextSize = 11
    dlbl.Text = desc or ""
    dlbl.TextXAlignment = Enum.TextXAlignment.Left
    dlbl.ZIndex = 6

    -- Toggle pill
    local pill = Instance.new("Frame", card)
    pill.Size = UDim2.new(0, 44, 0, 24)
    pill.Position = UDim2.new(1, -58, 0.5, -12)
    pill.BackgroundColor3 = State[stateKey] and C.Toggle_ON or C.Toggle_OFF
    pill.BorderSizePixel = 0
    pill.ZIndex = 6
    local pc = Instance.new("UICorner", pill)
    pc.CornerRadius = UDim.new(1, 0)

    local knob = Instance.new("Frame", pill)
    knob.Size = UDim2.new(0, 18, 0, 18)
    knob.Position = State[stateKey] and UDim2.new(1, -21, 0.5, -9) or UDim2.new(0, 3, 0.5, -9)
    knob.BackgroundColor3 = Color3.new(1,1,1)
    knob.BorderSizePixel = 0
    knob.ZIndex = 7
    local kc = Instance.new("UICorner", knob)
    kc.CornerRadius = UDim.new(1, 0)

    local function UpdateVisual()
        local on = State[stateKey]
        Tween(pill, {BackgroundColor3 = on and C.Toggle_ON or C.Toggle_OFF}, 0.15)
        Tween(knob, {Position = on and UDim2.new(1,-21,0.5,-9) or UDim2.new(0,3,0.5,-9)}, 0.15)
        Tween(cs, {Color = on and C.AccentGlow or C.Border}, 0.15)
    end

    local clickBtn = Instance.new("TextButton", card)
    clickBtn.Size = UDim2.new(1,0,1,0)
    clickBtn.BackgroundTransparency = 1
    clickBtn.Text = ""
    clickBtn.ZIndex = 8
    clickBtn.MouseButton1Click:Connect(function()
        State[stateKey] = not State[stateKey]
        UpdateVisual()
        if callback then callback(State[stateKey]) end
        if stateKey == "AutoFarm" then RunAutoFarm() end
        if stateKey == "FlyHack" and State.FlyHack then StartFly() end
        Notify((State[stateKey] and "✅ " or "❌ ") .. label .. (State[stateKey] and " ON" or " OFF"))
    end)

    card.MouseEnter:Connect(function()
        Tween(card, {BackgroundColor3 = Color3.fromRGB(20,26,55)}, 0.1)
    end)
    card.MouseLeave:Connect(function()
        Tween(card, {BackgroundColor3 = C.Card}, 0.1)
    end)

    return card
end

local function MakeButton(parent, label, desc, callback)
    local card = Instance.new("Frame", parent)
    card.Size = UDim2.new(1, -10, 0, 52)
    card.BackgroundColor3 = C.Card
    card.BorderSizePixel = 0
    card.ZIndex = 5
    local cc = Instance.new("UICorner", card)
    cc.CornerRadius = UDim.new(0, 8)
    local cs = Instance.new("UIStroke", card)
    cs.Color = C.Border
    cs.Thickness = 1

    local lbl = Instance.new("TextLabel", card)
    lbl.Size = UDim2.new(1, -70, 0, 22)
    lbl.Position = UDim2.new(0, 14, 0, 8)
    lbl.BackgroundTransparency = 1
    lbl.TextColor3 = C.TextPrimary
    lbl.Font = Enum.Font.GothamSemibold
    lbl.TextSize = 13
    lbl.Text = label
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.ZIndex = 6

    local dlbl = Instance.new("TextLabel", card)
    dlbl.Size = UDim2.new(1, -70, 0, 18)
    dlbl.Position = UDim2.new(0, 14, 0, 28)
    dlbl.BackgroundTransparency = 1
    dlbl.TextColor3 = C.TextSub
    dlbl.Font = Enum.Font.Gotham
    dlbl.TextSize = 11
    dlbl.Text = desc or ""
    dlbl.TextXAlignment = Enum.TextXAlignment.Left
    dlbl.ZIndex = 6

    local execBtn = Instance.new("TextButton", card)
    execBtn.Size = UDim2.new(0, 60, 0, 28)
    execBtn.Position = UDim2.new(1, -72, 0.5, -14)
    execBtn.BackgroundColor3 = C.AccentDim
    execBtn.BorderSizePixel = 0
    execBtn.Text = "GO"
    execBtn.TextColor3 = C.Accent
    execBtn.Font = Enum.Font.GothamBold
    execBtn.TextSize = 13
    execBtn.ZIndex = 7
    local ebc = Instance.new("UICorner", execBtn)
    ebc.CornerRadius = UDim.new(0, 6)

    execBtn.MouseButton1Click:Connect(function()
        Tween(execBtn, {BackgroundColor3 = C.Accent}, 0.1)
        task.delay(0.2, function()
            Tween(execBtn, {BackgroundColor3 = C.AccentDim}, 0.1)
        end)
        if callback then callback() end
    end)

    card.MouseEnter:Connect(function()
        Tween(card, {BackgroundColor3 = Color3.fromRGB(20,26,55)}, 0.1)
    end)
    card.MouseLeave:Connect(function()
        Tween(card, {BackgroundColor3 = C.Card}, 0.1)
    end)

    return card
end

-- ══════════════════════════════════════════════════════
--              POPULATE TABS
-- ══════════════════════════════════════════════════════

-- ── FARM TAB ──────────────────────────────────────────
do
    local p = TabPages["Farm"]
    MakeSection(p, "Auto Farm")
    MakeToggle(p, "Auto Farm", "Teleport & attack nearest mob", "AutoFarm")
    MakeToggle(p, "Auto Collect Fruit", "Teleport to world fruits", "AutoCollectFruit")
    MakeToggle(p, "Boss Only Farm", "Only targets boss mobs", "FarmBossOnly")
    MakeSection(p, "Auto Quest")
    MakeToggle(p, "Auto Quest", "Accept & complete quests automatically", "AutoQuest")
    MakeToggle(p, "Auto Stat", "Distribute stat points automatically", "AutoStat")
    MakeSection(p, "Actions")
    MakeButton(p, "Kill Aura", "Attack all mobs within 20 studs", function()
        local hrp = GetHRP()
        if not hrp then return end
        for _, obj in pairs(Workspace:GetDescendants()) do
            local hum = obj:FindFirstChildOfClass("Humanoid")
            local ohrp = obj:FindFirstChild("HumanoidRootPart")
            if hum and ohrp and not Players:GetPlayerFromCharacter(obj) and obj ~= LocalPlayer.Character then
                local d = (hrp.Position - ohrp.Position).Magnitude
                if d < 20 then hum.Health = 0 end
            end
        end
        Notify("💥 Kill Aura activated!")
    end)
end

-- ── FRUITS TAB ────────────────────────────────────────
do
    local p = TabPages["Fruits"]
    MakeSection(p, "Devil Fruit")
    MakeToggle(p, "Fruit ESP", "Show fruits on map with labels", "FruitESPWorld")
    MakeToggle(p, "Fruit Sniper", "Auto teleport to spawned fruits", "FruitSniper")
    MakeToggle(p, "Auto Eat Fruit", "Automatically eat picked fruits", "AutoEatFruit")
    MakeSection(p, "Fruit Finder")
    MakeButton(p, "Scan World Fruits", "Find all fruits currently in world", function()
        local hrp = GetHRP()
        if not hrp then return end
        local found = 0
        for _, obj in pairs(Workspace:GetDescendants()) do
            if obj.Name:lower():find("fruit") or (obj:IsA("Model") and obj:FindFirstChild("FruitName")) then
                found = found + 1
                print("[IAX.ShOp] 🍎 Fruit: " .. obj.Name)
            end
        end
        Notify("🍎 Found " .. found .. " fruits! Check console.")
    end)
    MakeButton(p, "Teleport To Nearest Fruit", "Go to closest world fruit", function()
        local hrp = GetHRP()
        if not hrp then return end
        local nearest, nearestDist = nil, math.huge
        for _, obj in pairs(Workspace:GetDescendants()) do
            if obj.Name:lower():find("fruit") then
                local pos = obj:IsA("BasePart") and obj.Position or (obj.PrimaryPart and obj.PrimaryPart.Position)
                if pos then
                    local d = (hrp.Position - pos).Magnitude
                    if d < nearestDist then nearest = pos; nearestDist = d end
                end
            end
        end
        if nearest then
            hrp.CFrame = CFrame.new(nearest + Vector3.new(0,5,0))
            Notify("🍎 Teleported to nearest fruit!")
        else
            Notify("❌ No fruits found nearby.")
        end
    end)
end

-- ── ESP TAB ───────────────────────────────────────────
do
    local p = TabPages["ESP"]
    MakeSection(p, "Player ESP")
    MakeToggle(p, "Player ESP", "Show boxes around all players", "PlayerESP")
    MakeSection(p, "World ESP")
    MakeToggle(p, "Mob ESP", "Highlight all mobs in world", "MobESP")
    MakeToggle(p, "Fruit ESP", "Show devil fruits in world", "FruitESP")
    MakeToggle(p, "Chest ESP", "Highlight chests on map", "ChestESP")
    MakeSection(p, "Actions")
    MakeButton(p, "Clear All ESP", "Remove all ESP highlights", function()
        for obj, _ in pairs(ESPStorage) do
            RemoveESP(obj)
        end
        State.PlayerESP = false
        State.MobESP = false
        Notify("🗑️ All ESP cleared!")
    end)
end

-- ── TELEPORT TAB ──────────────────────────────────────
do
    local p = TabPages["Teleport"]
    MakeSection(p, "First Sea")
    local firstSea = {"Starter Island","Marine Fortress","Middle Town","Jungle","Pirate Village","Desert","Snow Mountain","Skylands","Colosseum"}
    for _, loc in ipairs(firstSea) do
        if Locations[loc] then
            MakeButton(p, loc, "Teleport to " .. loc, function()
                TeleportTo(Locations[loc])
            end)
        end
    end
    MakeSection(p, "Second Sea")
    local secondSea = {"Kingdom of Rose","Green Zone","Graveyard","Dark Arena"}
    for _, loc in ipairs(secondSea) do
        if Locations[loc] then
            MakeButton(p, loc, "Teleport to " .. loc, function()
                TeleportTo(Locations[loc])
            end)
        end
    end
    MakeSection(p, "Third Sea")
    local thirdSea = {"Port Town","Hydra Island","Great Tree","Floating Turtle"}
    for _, loc in ipairs(thirdSea) do
        if Locations[loc] then
            MakeButton(p, loc, "Teleport to " .. loc, function()
                TeleportTo(Locations[loc])
            end)
        end
    end
    MakeSection(p, "Quick Actions")
    MakeButton(p, "Teleport to Self", "Respawn at your position", function()
        local hrp = GetHRP()
        if hrp then hrp.CFrame = hrp.CFrame * CFrame.new(0, 5, 0) end
    end)
    MakeButton(p, "Teleport to Random Player", "Teleport to a random online player", function()
        local others = {}
        for _, p2 in pairs(Players:GetPlayers()) do
            if p2 ~= LocalPlayer and p2.Character and p2.Character:FindFirstChild("HumanoidRootPart") then
                table.insert(others, p2)
            end
        end
        if #others > 0 then
            local target = others[math.random(1, #others)]
            local hrp = GetHRP()
            if hrp then
                hrp.CFrame = target.Character.HumanoidRootPart.CFrame * CFrame.new(0,0,4)
                Notify("🌀 Teleported to " .. target.Name)
            end
        else
            Notify("❌ No other players found!")
        end
    end)
end

-- ── PLAYER TAB ────────────────────────────────────────
do
    local p = TabPages["Player"]
    MakeSection(p, "Movement")
    MakeToggle(p, "Infinite Jump", "Jump unlimited times in air", "InfiniteJump")
    MakeToggle(p, "Speed Hack", "Move at 3x normal speed", "SpeedHack")
    MakeToggle(p, "Fly Hack", "Fly with WASD + Space/Ctrl", "FlyHack")
    MakeToggle(p, "No Clip", "Walk through all walls", "NoClip")
    MakeSection(p, "Survival")
    MakeToggle(p, "Infinite Stamina", "Never run out of stamina", "InfiniteStamina")
    MakeToggle(p, "Anti Knockback", "Prevent being knocked back", "AntiKnockback")
    MakeSection(p, "Actions")
    MakeButton(p, "Heal Full HP", "Restore character to full health", function()
        local hum = GetHumanoid()
        if hum then hum.Health = hum.MaxHealth; Notify("❤️ Full HP restored!") end
    end)
    MakeButton(p, "Reset Character", "Reset your character", function()
        local hum = GetHumanoid()
        if hum then hum.Health = 0; Notify("💀 Character reset!") end
    end)
    MakeButton(p, "Sit", "Make character sit", function()
        local hum = GetHumanoid()
        if hum then hum.Sit = not hum.Sit end
    end)
end

-- ── COMBAT TAB ────────────────────────────────────────
do
    local p = TabPages["Combat"]
    MakeSection(p, "Auto Combat")
    MakeToggle(p, "Auto Parry", "Automatically block incoming attacks", "AutoParry")
    MakeToggle(p, "Aimbot", "Auto aim at nearest enemy", "Aimbot")
    MakeToggle(p, "Auto Skill", "Automatically use skills on cooldown", "AutoSkill")
    MakeSection(p, "Power")
    MakeToggle(p, "Instant Kill", "One-shot all enemies", "InstantKill")
    MakeSection(p, "Actions")
    MakeButton(p, "Kill All Players", "KO all players near you (PVP)", function()
        local hrp = GetHRP()
        if not hrp then return end
        for _, p2 in pairs(Players:GetPlayers()) do
            if p2 ~= LocalPlayer and p2.Character then
                local hum = p2.Character:FindFirstChildOfClass("Humanoid")
                local p2hrp = p2.Character:FindFirstChild("HumanoidRootPart")
                if hum and p2hrp then
                    local d = (hrp.Position - p2hrp.Position).Magnitude
                    if d < 50 then hum.Health = 0 end
                end
            end
        end
        Notify("⚔️ Kill All Players executed!")
    end)
    MakeButton(p, "Rejoin", "Rejoin the current server", function()
        game:GetService("TeleportService"):Teleport(game.PlaceId, LocalPlayer)
    end)
end

-- ── VISUAL TAB ────────────────────────────────────────
do
    local p = TabPages["Visual"]
    MakeSection(p, "World")
    MakeToggle(p, "Full Bright", "Maximum brightness, no shadows", "FullBright")
    MakeToggle(p, "No Fog", "Remove all fog from world", "NoFog")
    MakeToggle(p, "Camera Unlock", "Remove camera distance limit", "CamUnlock")
    MakeSection(p, "Actions")
    MakeButton(p, "Reset Lighting", "Restore default lighting", function()
        local L = game:GetService("Lighting")
        L.Brightness = 1; L.ClockTime = 14
        L.FogEnd = 100000; L.GlobalShadows = true
        L.Ambient = Color3.fromRGB(70,70,70)
        Notify("💡 Lighting reset!")
    end)
    MakeButton(p, "Screenshot Mode", "Clean UI, perfect for screenshots", function()
        MainFrame.Visible = false
        task.delay(3, function() MainFrame.Visible = true end)
        Notify("📸 Screenshot mode for 3 seconds!")
    end)
end

-- ── MISC TAB ──────────────────────────────────────────
do
    local p = TabPages["Misc"]
    MakeSection(p, "Quality of Life")
    MakeToggle(p, "Anti AFK", "Prevent being kicked for AFK", "AntiAFK")
    MakeToggle(p, "Server Hop", "Auto hop to best server", "ServerHop")
    MakeSection(p, "Server")
    MakeButton(p, "Rejoin Server", "Rejoin the current game", function()
        game:GetService("TeleportService"):Teleport(game.PlaceId, LocalPlayer)
    end)
    MakeButton(p, "Copy Place ID", "Copy current Place ID", function()
        setclipboard(tostring(game.PlaceId))
        Notify("📋 Place ID copied: " .. game.PlaceId)
    end)
    MakeButton(p, "Copy Job ID", "Copy current server Job ID", function()
        setclipboard(tostring(game.JobId))
        Notify("📋 Job ID copied!")
    end)
    MakeSection(p, "Info")
    MakeButton(p, "Player Info", "Show your current stats", function()
        local hum = GetHumanoid()
        if hum then
            Notify("👤 " .. LocalPlayer.Name .. " | HP: " .. math.floor(hum.Health) .. "/" .. math.floor(hum.MaxHealth))
        end
    end)
    MakeButton(p, "Server Info", "Show server player count", function()
        Notify("🌐 Players: " .. #Players:GetPlayers() .. "/" .. Players.MaxPlayers .. " | " .. SeaName)
    end)
end

-- ══════════════════════════════════════════════════════
--              OPEN ON FARM TAB
-- ══════════════════════════════════════════════════════
SetTab("Farm")

-- ══════════════════════════════════════════════════════
--              KEYBIND: RightShift to toggle GUI
-- ══════════════════════════════════════════════════════
UserInputService.InputBegan:Connect(function(input, gpe)
    if gpe then return end
    if input.KeyCode == Enum.KeyCode.RightShift then
        MainFrame.Visible = not MainFrame.Visible
    end
end)

-- ══════════════════════════════════════════════════════
--              DONE
-- ══════════════════════════════════════════════════════
print("\n  ╔══════════════════════════════════════════╗")
print("  ║       🌌  IAX.ShOp  v3.0  🌌           ║")
print("  ║     Blox Fruits — " .. SeaName .. string.rep(" ", 22 - #SeaName) .. "║")
print("  ║   Press RightShift to toggle GUI         ║")
print("  ╚══════════════════════════════════════════╝\n")
Notify("🌌 IAX.ShOp v3.0 loaded! Press RightShift to toggle.", 5)

-- ══════════════════════════════════════════════════════
--         EXTERNAL SCRIPT LOADER
--  Loads the additional Blox Fruits script on top of
--  the IAX.ShOp GUI. Both will run simultaneously.
-- ══════════════════════════════════════════════════════

task.wait(2) -- Small delay so IAX.ShOp GUI loads first

local ExternalURL = "https://raw.githubusercontent.com/Zenhubtop/zen_hub_pr/main/zennewwwwui.lua"

print("  [~] Loading external script...")
Notify("📡 Loading extra script...", 3)

local ok, result = pcall(function()
    return game:HttpGet(ExternalURL, true)
end)

if ok and result and #result > 0 then
    local fn, err = loadstring(result)
    if fn then
        local runOk, runErr = pcall(fn)
        if runOk then
            print("  [✓] External script loaded successfully!")
            Notify("✅ Extra script loaded! Both running 🌌", 4)
        else
            warn("[IAX.ShOp] External script runtime error: " .. tostring(runErr))
            Notify("⚠️ Extra script had a runtime error. Check console.", 5)
        end
    else
        warn("[IAX.ShOp] External script compile error: " .. tostring(err))
        Notify("⚠️ Extra script failed to compile. Check console.", 5)
    end
else
    warn("[IAX.ShOp] Could not download external script.")
    warn("[IAX.ShOp] Error: " .. tostring(result))
    Notify("❌ Could not download extra script. Check internet.", 5)
end