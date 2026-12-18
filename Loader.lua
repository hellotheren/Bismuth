local Players = game:GetService("Players")
local Lighting = game:GetService("Lighting")
local HttpService = game:GetService("HttpService")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local cheat = {
    connections = { heartbeats = {}, renderstepped = {} },
    drawings = {},
    hooks = {},
    unloaded = false
}
cheat.utility = {}

do
    cheat.utility.new_heartbeat = function(func)
        local obj = {}
        cheat.connections.heartbeats[func] = func
        function obj:Disconnect()
            if func then cheat.connections.heartbeats[func] = nil func = nil end
        end
        return obj
    end

    cheat.utility.new_renderstepped = function(func)
        local obj = {}
        cheat.connections.renderstepped[func] = func
        function obj:Disconnect()
            if func then cheat.connections.renderstepped[func] = nil func = nil end
        end
        return obj
    end

    cheat.utility.new_drawing = function(drawobj, args)
        local obj = Drawing.new(drawobj)
        for i, v in pairs(args) do obj[i] = v end
        cheat.drawings[obj] = obj
        return obj
    end

    local connection = RunService.Heartbeat:Connect(function(delta)
        for _, func in pairs(cheat.connections.heartbeats) do func(delta) end
    end)

    local connection1 = RunService.RenderStepped:Connect(function(delta)
        for _, func in pairs(cheat.connections.renderstepped) do func(delta) end
    end)

    cheat.utility.unload = function()
        if cheat.unloaded then return end
        cheat.unloaded = true

        connection:Disconnect()
        connection1:Disconnect()
        pcall(function() RunService:UnbindFromRenderStep("BismuthAimbot") end)

        table.clear(cheat.connections.heartbeats)
        table.clear(cheat.connections.renderstepped)

        for drawing, _ in pairs(cheat.drawings) do
            pcall(function() drawing:Remove() end)
            cheat.drawings[drawing] = nil
        end

        table.clear(cheat.hooks)
    end
end

local Iris = loadstring(game:HttpGet("https://raw.githubusercontent.com/hellotheren/Bismuth/refs/heads/main/Library.lua"))().Init(game.CoreGui)

local LocalPlayer = Players.LocalPlayer
local Camera = Workspace.CurrentCamera

for _, obj in pairs(LocalPlayer.PlayerGui:GetChildren()) do
    if obj:IsA("ScreenGui") and obj:FindFirstChildOfClass("LocalScript") and #obj:GetChildren() == 1 and obj.Name ~= "ShopHolder" and #obj.Name == 10 then
        obj:FindFirstChildOfClass("LocalScript").Enabled = false
    end
end

if not getgenv().Light_Original then
    getgenv().Light_Original = {
        FogEnd = Lighting.FogEnd, FogStart = Lighting.FogStart,
        Brightness = Lighting.Brightness, ClockTime = Lighting.ClockTime,
        GlobalShadows = Lighting.GlobalShadows, Ambient = Lighting.Ambient,
        OutdoorAmbient = Lighting.OutdoorAmbient,
    }
end

local S = {
    aimbot = Iris.State(false),
    aimbotKey = Iris.State("E"),
    aimPart = Iris.State("Head"),
    fovAim = Iris.State(120),
    fovColor = Iris.State(Color3.fromRGB(255, 255, 255)),
    fovRainbow = Iris.State(false),
    teamCheck = Iris.State(false),
    wallCheck = Iris.State(false),
    aimbotSmoothness = Iris.State(0),
    aimbotPrediction = Iris.State("auto"),
    aimbotPredictionTime = Iris.State(0.1),
    aimbotMode = Iris.State("Hold"),
    aimbotMaxDistance = Iris.State(1000),

    silentAim = Iris.State(false),
    silentAimKey = Iris.State("Q"),
    silentAimPart = Iris.State("Head"),
    silentAimFov = Iris.State(200),
    silentAimMaxDistance = Iris.State(1200),
    silentAimTeamCheck = Iris.State(true),
    silentAimWallCheck = Iris.State(false),
    silentAimMode = Iris.State("Hold"),
    silentAimAutoFire = Iris.State(true),
    silentAimFireRate = Iris.State(8),
    silentAimPrediction = Iris.State("auto"),
    silentAimPredictionTime = Iris.State(0.25),
    silentAimSeed = Iris.State("auto"),

    triggerBot = Iris.State(false),
    triggerBotKey = Iris.State("T"),
    triggerBotPart = Iris.State("Head"),
    triggerBotFov = Iris.State(6),
    triggerBotTeamCheck = Iris.State(true),
    triggerBotWallCheck = Iris.State(true),
    triggerBotDelay = Iris.State(50),
    triggerBotSeed = Iris.State("auto"),
    triggerBotPrediction = Iris.State("auto"),

    noFog = Iris.State(false),
    fullbright = Iris.State(false),
    showRay = Iris.State(true),
    rayColor = Iris.State(Color3.fromRGB(255, 190, 70)),
    rayLength = Iris.State(1.5),

    autoFarm = Iris.State(false),
    autoFarmDistance = Iris.State(20),
    autoFarmDelay = Iris.State(0.15),
    autoFarmShowTarget = Iris.State(true),

    longNeck = Iris.State(false),
    longNeckHeight = Iris.State(10),

    flyEnabled = Iris.State(false),
    flyKey = Iris.State("G"),
    flySpeed = Iris.State(60),
    flyActive = Iris.State(false),

    noclipEnabled = Iris.State(false),
    noclipKey = Iris.State("N"),
    noclipActive = Iris.State(false),

    espResources = Iris.State(false),
    espResBox = Iris.State(true),
    espResName = Iris.State(true),
    espResDistance = Iris.State(true),
    espResHighlight = Iris.State(true),
    espResHighlightFillTransparency = Iris.State(0.8),
    espResHighlightOutlineTransparency = Iris.State(0),
    espResColorTrees = Iris.State(Color3.fromRGB(0, 255, 0)),
    espResColorStone = Iris.State(Color3.fromRGB(180, 180, 180)),
    espResColorMetal = Iris.State(Color3.fromRGB(255, 165, 0)),
    espResColorSulfur = Iris.State(Color3.fromRGB(255, 255, 0)),
    espResColorHQ = Iris.State(Color3.fromRGB(0, 200, 255)),
    espResColorHQMore = Iris.State(Color3.fromRGB(255, 0, 200)),
    espResColorOther = Iris.State(Color3.fromRGB(150, 150, 255)),
    espResMaxDistance = Iris.State(300),

    espPlayers = Iris.State(false),
    espBox = Iris.State(false),
    espBoxColor = Iris.State(Color3.fromRGB(255, 255, 255)),
    espBoxUseESP = Iris.State(true),

    espSkeleton = Iris.State(false),
    espSkeletonColor = Iris.State(Color3.fromRGB(255, 255, 255)),
    espSkeletonUseESP = Iris.State(true),

    espTracers = Iris.State(false),
    espTracerColor = Iris.State(Color3.fromRGB(255, 255, 255)),
    espTracerUseESP = Iris.State(true),
    espTracerOrigin = Iris.State("Bottom"),

    espName = Iris.State(false),
    espHealth = Iris.State(false),
    espDistance = Iris.State(false),

    fovEnabled = Iris.State(false),
    fovValue = Iris.State(80),

    zoomEnabled = Iris.State(false),
    zoomKey = Iris.State("Z"),
    zoomAmount = Iris.State(30),

    espColor = Iris.State(Color3.fromRGB(255, 0, 0)),
    sleeperColor = Iris.State(Color3.fromRGB(0, 0, 255)),
    teamColor = Iris.State(Color3.fromRGB(0, 255, 0)),
    teamPlayers = Iris.State({}),

    theme = Iris.State("Purple"),
    uiScale = Iris.State(1),
    toggleKey = Iris.State("RightShift"),
    guiVisible = Iris.State(true),
    watermarkVisible = Iris.State(false),

    cursorStyle = Iris.State("Crosshair"),
    cursorColor = Iris.State(Color3.fromRGB(255, 255, 255)),
    cursorSize = Iris.State(5),

    configName = Iris.State("default"),
    configList = Iris.State({}),
    selectedConfig = Iris.State(""),

    disableJumpLimiter = Iris.State(false),
}

local Themes = {
    Black = { WindowBgColor = Color3.fromRGB(0, 0, 0), WindowBgTransparency = 0, TitleBgColor = Color3.fromRGB(10, 10, 10), TitleBgActiveColor = Color3.fromRGB(40, 40, 40), ButtonColor = Color3.fromRGB(30, 30, 30), ButtonTransparency = 0, ButtonHoveredColor = Color3.fromRGB(60, 60, 60), ButtonHoveredTransparency = 0, ButtonActiveColor = Color3.fromRGB(90, 90, 90), ButtonActiveTransparency = 0, FrameBgColor = Color3.fromRGB(15, 15, 15), FrameBgTransparency = 0, FrameBgHoveredColor = Color3.fromRGB(35, 35, 35), FrameBgActiveColor = Color3.fromRGB(50, 50, 50), CheckMarkColor = Color3.fromRGB(255, 255, 255), SliderGrabColor = Color3.fromRGB(200, 200, 200), SliderGrabActiveColor = Color3.fromRGB(255, 255, 255), HeaderColor = Color3.fromRGB(25, 25, 25), HeaderHoveredColor = Color3.fromRGB(50, 50, 50), HeaderActiveColor = Color3.fromRGB(80, 80, 80), TabColor = Color3.fromRGB(20, 20, 20), TabActiveColor = Color3.fromRGB(60, 60, 60), SeparatorColor = Color3.fromRGB(50, 50, 50), SeparatorTransparency = 0, BorderColor = Color3.fromRGB(80, 80, 80), BorderActiveColor = Color3.fromRGB(255, 255, 255), TextColor = Color3.fromRGB(255, 255, 255), TextTransparency = 0 },
    White = { WindowBgColor = Color3.fromRGB(245, 245, 245), WindowBgTransparency = 0, TitleBgColor = Color3.fromRGB(235, 235, 235), TitleBgActiveColor = Color3.fromRGB(210, 210, 210), ButtonColor = Color3.fromRGB(220, 220, 220), ButtonTransparency = 0, ButtonHoveredColor = Color3.fromRGB(200, 200, 200), ButtonHoveredTransparency = 0, ButtonActiveColor = Color3.fromRGB(180, 180, 180), ButtonActiveTransparency = 0, FrameBgColor = Color3.fromRGB(255, 255, 255), FrameBgTransparency = 0, FrameBgHoveredColor = Color3.fromRGB(230, 230, 230), FrameBgActiveColor = Color3.fromRGB(200, 200, 200), CheckMarkColor = Color3.fromRGB(50, 50, 50), SliderGrabColor = Color3.fromRGB(150, 150, 150), SliderGrabActiveColor = Color3.fromRGB(100, 100, 100), HeaderColor = Color3.fromRGB(230, 230, 230), HeaderHoveredColor = Color3.fromRGB(210, 210, 210), HeaderActiveColor = Color3.fromRGB(190, 190, 190), TabColor = Color3.fromRGB(230, 230, 230), TabActiveColor = Color3.fromRGB(190, 190, 190), SeparatorColor = Color3.fromRGB(200, 200, 200), SeparatorTransparency = 0, BorderColor = Color3.fromRGB(180, 180, 180), BorderActiveColor = Color3.fromRGB(100, 100, 100), TextColor = Color3.fromRGB(20, 20, 20), TextTransparency = 0 },
    Purple = { WindowBgColor = Color3.fromRGB(20, 10, 30), WindowBgTransparency = 0.05, TitleBgColor = Color3.fromRGB(30, 15, 45), TitleBgActiveColor = Color3.fromRGB(150, 50, 255), ButtonColor = Color3.fromRGB(150, 50, 255), ButtonTransparency = 0.6, ButtonHoveredColor = Color3.fromRGB(180, 80, 255), ButtonHoveredTransparency = 0, ButtonActiveColor = Color3.fromRGB(120, 30, 200), ButtonActiveTransparency = 0, FrameBgColor = Color3.fromRGB(40, 25, 60), FrameBgTransparency = 0.5, FrameBgHoveredColor = Color3.fromRGB(70, 40, 100), FrameBgActiveColor = Color3.fromRGB(150, 50, 255), CheckMarkColor = Color3.fromRGB(200, 100, 255), SliderGrabColor = Color3.fromRGB(150, 50, 255), SliderGrabActiveColor = Color3.fromRGB(200, 100, 255), HeaderColor = Color3.fromRGB(150, 50, 255), HeaderHoveredColor = Color3.fromRGB(180, 80, 255), HeaderActiveColor = Color3.fromRGB(120, 30, 200), TabColor = Color3.fromRGB(45, 25, 70), TabActiveColor = Color3.fromRGB(150, 50, 255), SeparatorColor = Color3.fromRGB(150, 50, 255), SeparatorTransparency = 0.5, BorderColor = Color3.fromRGB(80, 40, 120), BorderActiveColor = Color3.fromRGB(200, 100, 255), TextColor = Color3.fromRGB(240, 230, 255), TextTransparency = 0 },
    Blue = { WindowBgColor = Color3.fromRGB(10, 15, 25), WindowBgTransparency = 0.05, TitleBgColor = Color3.fromRGB(15, 25, 40), TitleBgActiveColor = Color3.fromRGB(50, 150, 255), ButtonColor = Color3.fromRGB(50, 150, 255), ButtonTransparency = 0.6, ButtonHoveredColor = Color3.fromRGB(80, 180, 255), ButtonHoveredTransparency = 0, ButtonActiveColor = Color3.fromRGB(30, 110, 200), ButtonActiveTransparency = 0, FrameBgColor = Color3.fromRGB(25, 40, 60), FrameBgTransparency = 0.5, FrameBgHoveredColor = Color3.fromRGB(40, 70, 100), FrameBgActiveColor = Color3.fromRGB(50, 150, 255), CheckMarkColor = Color3.fromRGB(80, 180, 255), SliderGrabColor = Color3.fromRGB(50, 150, 255), SliderGrabActiveColor = Color3.fromRGB(80, 180, 255), HeaderColor = Color3.fromRGB(50, 150, 255), HeaderHoveredColor = Color3.fromRGB(80, 180, 255), HeaderActiveColor = Color3.fromRGB(30, 110, 200), TabColor = Color3.fromRGB(30, 50, 80), TabActiveColor = Color3.fromRGB(50, 150, 255), SeparatorColor = Color3.fromRGB(50, 150, 255), SeparatorTransparency = 0.5, BorderColor = Color3.fromRGB(40, 80, 120), BorderActiveColor = Color3.fromRGB(80, 180, 255), TextColor = Color3.fromRGB(220, 240, 255), TextTransparency = 0 },
    Red = { WindowBgColor = Color3.fromRGB(20, 10, 10), WindowBgTransparency = 0.05, TitleBgColor = Color3.fromRGB(30, 15, 15), TitleBgActiveColor = Color3.fromRGB(220, 50, 50), ButtonColor = Color3.fromRGB(220, 50, 50), ButtonTransparency = 0.6, ButtonHoveredColor = Color3.fromRGB(255, 80, 80), ButtonHoveredTransparency = 0, ButtonActiveColor = Color3.fromRGB(180, 30, 30), ButtonActiveTransparency = 0, FrameBgColor = Color3.fromRGB(50, 20, 20), FrameBgTransparency = 0.5, FrameBgHoveredColor = Color3.fromRGB(80, 40, 40), FrameBgActiveColor = Color3.fromRGB(220, 50, 50), CheckMarkColor = Color3.fromRGB(255, 80, 80), SliderGrabColor = Color3.fromRGB(220, 50, 50), SliderGrabActiveColor = Color3.fromRGB(255, 80, 80), HeaderColor = Color3.fromRGB(220, 50, 50), HeaderHoveredColor = Color3.fromRGB(255, 80, 80), HeaderActiveColor = Color3.fromRGB(180, 30, 30), TabColor = Color3.fromRGB(50, 20, 20), TabActiveColor = Color3.fromRGB(220, 50, 50), SeparatorColor = Color3.fromRGB(220, 50, 50), SeparatorTransparency = 0.5, BorderColor = Color3.fromRGB(100, 40, 40), BorderActiveColor = Color3.fromRGB(255, 80, 80), TextColor = Color3.fromRGB(255, 230, 230), TextTransparency = 0 }
}

Iris.UpdateGlobalConfig(Themes.Purple)

local raycastParams = RaycastParams.new()
raycastParams.FilterType = Enum.RaycastFilterType.Exclude
raycastParams.IgnoreWater = true

-- ==================== FIRE REMOTE & SEED ====================

local FireRemote = nil
local HitRemote = nil
local FirearmsRemotes = ReplicatedStorage:FindFirstChild("FirearmsRemotes")

if FirearmsRemotes then
    FireRemote = FirearmsRemotes:FindFirstChild("Fire")
    HitRemote = FirearmsRemotes:FindFirstChild("Hit")
    if not FireRemote then
        for _, v in pairs(FirearmsRemotes:GetChildren()) do
            if v:IsA("RemoteEvent") and v.Name:lower():find("fire") then
                FireRemote = v
                break
            end
        end
    end
end

if not FireRemote then
    warn("[Bismuth] Fire remote not found. Silent aim and trigger bot disabled.")
end

-- ==================== GATHERING REMOTE ====================

local SwingRemote = nil
local GatheringRemotes = ReplicatedStorage:FindFirstChild("GatheringRemotes")
if GatheringRemotes then
    SwingRemote = GatheringRemotes:FindFirstChild("Swing")
end
if not SwingRemote then
    warn("[Bismuth] Swing remote not found. Auto Farm disabled.")
end

local internalSilentSeed = 0
local internalTriggerSeed = 0

local function getSeed(inputValue, isTrigger)
    local manualNum = tonumber(inputValue)
    if manualNum and tostring(inputValue) ~= "auto" then
        return math.floor(manualNum)
    end

    if FirearmsRemotes then
        local s = FirearmsRemotes:GetAttribute("SeedBase") 
               or FirearmsRemotes:GetAttribute("LastSeed") 
               or FirearmsRemotes:GetAttribute("Seed")
        if type(s) == "number" then return math.floor(s) end
    end
    
    if LocalPlayer.Character then
        local tool = LocalPlayer.Character:FindFirstChildOfClass("Tool")
        if tool then
            local a = tool:GetAttribute("Ammo") or tool:GetAttribute("Seed") or tool:GetAttribute("Id")
            if type(a) == "number" then return math.floor(a) end
        end
    end

    if isTrigger then
        internalTriggerSeed = internalTriggerSeed + 1
        return internalTriggerSeed
    else
        internalSilentSeed = internalSilentSeed + 1
        return internalSilentSeed
    end
end

local function getShotOrigin()
    return Workspace.CurrentCamera.CFrame.Position
end

-- ==================== BALLISTICS (hitscan, no gravity) ====================

local BULLET_SPEED = 100000
local GRAVITY = 0
local USE_GRAVITY_COMP = false

local function getPingSeconds()
    local ok, ping = pcall(function()
        if LocalPlayer.GetNetworkPing then
            return LocalPlayer:GetNetworkPing()
        end
        return 0
    end)
    if ok and type(ping) == "number" and ping == ping then
        return ping * 0.5
    end
    return 0.05
end

local function getPredictTime(mode, manualValue, part, origin)
    if mode == "manual" then
        return tonumber(manualValue) or 0
    end
    local ping = getPingSeconds()
    local distance = 0
    if part and origin then
        distance = (part.Position - origin).Magnitude
    end
    local flight = distance / BULLET_SPEED
    return ping + flight
end

local function getPredicted(part, origin, mode, manualValue)
    if not part then return nil end
    local t = getPredictTime(mode, manualValue, part, origin)
    local v = part.AssemblyLinearVelocity
    if v.Magnitude < 0.1 then return part.Position end
    return part.Position + v * t
end

local function applyGravityCompensation(origin, targetPos)
    return targetPos
end

-- ==================== RESOURCE CLASSIFICATION ====================

local HIT_KEYWORDS = {
    "WeakSpot", "ChopMark", "Glint", "Canvas", "Hit", "Node",
    "Core", "Rubble", "Ore", "Vein", "Spot", "Mark"
}

local function classifyResource(model)
    local name = (model.Name or ""):lower()
    local parentName = (model.Parent and model.Parent.Name or ""):lower()

    if name:find("tree") or parentName:find("tree") then return "tree" end
    if name:find("stonerock") or name:find("stone") then return "stone" end
    if name:find("hqmore") or name:find("hq_more") then return "hqmore" end
    if name:find("hqore") or name:find("hq") then return "hqore" end
    if name:find("metal") then return "metal" end
    if name:find("sulfur") then return "sulfur" end
    if name:find("rock") then return "stone" end
    if name:find("ore") then return "metal" end
    return "other"
end

local function getResourceHitPart(model)
    for _, kw in ipairs(HIT_KEYWORDS) do
        local obj = model:FindFirstChild(kw, true)
        if obj then
            if obj:IsA("BasePart") then return obj end
            local child = obj:FindFirstChildWhichIsA("BasePart", true)
            if child then return child end
        end
    end
    local fallback = model:FindFirstChild("Trunk") or model:FindFirstChild("Rock") or model:FindFirstChild("Log") or model:FindFirstChild("Body")
    if fallback and fallback:IsA("BasePart") then return fallback end
    return model.PrimaryPart
end

-- ==================== AUTO FARM RESOURCE ====================

local autoFarmTarget = nil
local autoFarmLastSwing = 0

local function findNearestTree(maxDist)
    local treesFolder = Workspace:FindFirstChild("Trees")
    if not treesFolder then return nil end
    local char = LocalPlayer.Character
    if not char then return nil end
    local root = char:FindFirstChild("HumanoidRootPart")
    if not root then return nil end
    local origin = root.Position

    local bestModel = nil
    local bestDist = maxDist
    local bestTrunk = nil
    local bestHitPos = nil

    for _, model in pairs(treesFolder:GetChildren()) do
        if model:IsA("Model") then
            local trunk = model:FindFirstChild("Trunk")
            local chop = model:FindFirstChild("ChopMark")
            if trunk and trunk:IsA("BasePart") then
                local hitPos
                if chop then
                    local canvas = chop:FindFirstChild("Canvas") or chop:FindFirstChildWhichIsA("BasePart")
                    if canvas and canvas:IsA("BasePart") then
                        hitPos = canvas.Position
                    end
                end
                if not hitPos then
                    hitPos = trunk.Position
                end
                local d = (hitPos - origin).Magnitude
                if d < bestDist then
                    bestDist = d
                    bestModel = model
                    bestTrunk = trunk
                    bestHitPos = hitPos
                end
            end
        end
    end

    return bestModel, bestTrunk, bestHitPos, bestDist
end

local function showFarmTarget(model)
    if not S.autoFarmShowTarget:get() then return end
    if not model then return end
    local trunk = model:FindFirstChild("Trunk")
    if not trunk then return end
    local hl = model:FindFirstChild("BismuthFarmHL")
    if not hl then
        hl = Instance.new("Highlight")
        hl.Name = "BismuthFarmHL"
        hl.Adornee = model
        hl.FillColor = Color3.fromRGB(0, 255, 0)
        hl.OutlineColor = Color3.fromRGB(0, 255, 0)
        hl.FillTransparency = 0.7
        hl.OutlineTransparency = 0
        hl.Parent = model
    end
end

local function clearFarmHighlights()
    for _, obj in pairs(Workspace:GetChildren()) do
        if obj:FindFirstChild("BismuthFarmHL") then
            obj.BismuthFarmHL:Destroy()
        end
    end
end

-- ==================== RESOURCE HIGHLIGHT HELPERS ====================

local function createResHighlight(model, col)
    local hl = model:FindFirstChild("BismuthResHL")
    if not hl then
        hl = Instance.new("Highlight")
        hl.Name = "BismuthResHL"
        hl.Adornee = model
        hl.Parent = model
    end
    hl.FillColor = col
    hl.OutlineColor = col
    hl.FillTransparency = S.espResHighlightFillTransparency:get()
    hl.OutlineTransparency = S.espResHighlightOutlineTransparency:get()
    return hl
end

local function removeResHighlight(model)
    local hl = model and model:FindFirstChild("BismuthResHL")
    if hl then hl:Destroy() end
end

local function clearAllResHighlights()
    for _, obj in pairs(Workspace:GetChildren()) do
        if obj:IsA("Model") then
            local h = obj:FindFirstChild("BismuthResHL")
            if h then h:Destroy() end
        end
    end
end

-- ==================== LONG NECK ====================

local function updateLongNeck()
    local char = LocalPlayer.Character
    if not char then return end

    local head = char:FindFirstChild("Head")
    local humanoid = char:FindFirstChildOfClass("Humanoid")
    if not head and not humanoid then return end

    local neck = nil
    if head then
        neck = head:FindFirstChild("Neck")
    end
    if not neck and humanoid then
        neck = humanoid:FindFirstChild("Neck")
    end
    if not neck or not neck:IsA("Motor6D") then return end

    if S.longNeck:get() then
        neck.Transform = CFrame.new(0, S.longNeckHeight:get(), 0)
    else
        neck.Transform = CFrame.new(0, 0, 0)
    end
end

local function updateJumpLimiter()
    local playerFolder = LocalPlayer.Character
    if not playerFolder then return end
    local limiter = playerFolder:FindFirstChild("JumpLimiter")
    if not limiter then return end

    if S.disableJumpLimiter:get() then
        if limiter:IsA("LocalScript") then
            limiter.Disabled = S.disableJumpLimiter:get()
        end
    end
end

-- ==================== FLY / NOCLIP ====================

local flyState = {
    conn = nil,
    bv = nil,
    bg = nil,
    root = nil,
    hum = nil,
    savedCF = nil,
    savedVel = nil,
    noclipConns = {},
    noclipActive = false,
}

local function getFlyDir()
    local cam = Workspace.CurrentCamera
    if not cam then return Vector3.zero end

    local mv = Vector3.zero
    local k = Enum.KeyCode
    if UserInputService:IsKeyDown(k.W) then mv += Vector3.new(0, 0, -1) end
    if UserInputService:IsKeyDown(k.S) then mv += Vector3.new(0, 0, 1) end
    if UserInputService:IsKeyDown(k.A) then mv += Vector3.new(-1, 0, 0) end
    if UserInputService:IsKeyDown(k.D) then mv += Vector3.new(1, 0, 0) end

    local look = cam.CFrame.LookVector
    local flatLook = Vector3.new(look.X, 0, look.Z)
    if flatLook.Magnitude > 0 then flatLook = flatLook.Unit end

    local right = cam.CFrame.RightVector
    local flatRight = Vector3.new(right.X, 0, right.Z)
    if flatRight.Magnitude > 0 then flatRight = flatRight.Unit end

    local dir = flatLook * -mv.Z + flatRight * mv.X
    if UserInputService:IsKeyDown(k.Space) then dir += Vector3.new(0, 1, 0) end
    if UserInputService:IsKeyDown(k.LeftControl) or UserInputService:IsKeyDown(k.LeftShift) then
        dir += Vector3.new(0, -1, 0)
    end

    if dir.Magnitude > 0 then dir = dir.Unit end
    return dir
end

local function enableFlyInternal()
    if flyState.conn then return end

    local char = LocalPlayer.Character
    if not char then return end

    local root = char:FindFirstChild("HumanoidRootPart")
    local hum = char:FindFirstChildOfClass("Humanoid")
    if not root or not hum then return end

    flyState.root = root
    flyState.hum = hum
    hum.PlatformStand = true

    local bv = Instance.new("BodyVelocity")
    bv.MaxForce = Vector3.new(1e5, 1e5, 1e5)
    bv.Velocity = Vector3.zero
    bv.Parent = root
    flyState.bv = bv

    local bg = Instance.new("BodyGyro")
    bg.MaxTorque = Vector3.new(1e5, 1e5, 1e5)
    bg.P = 1e5
    bg.Parent = root
    flyState.bg = bg

    flyState.conn = RunService.Heartbeat:Connect(function()
        if not flyState.root or not flyState.root.Parent then return end
        local cam = Workspace.CurrentCamera
        if not cam then return end
        flyState.bv.Velocity = getFlyDir() * S.flySpeed:get()
        flyState.bg.CFrame = CFrame.new(flyState.root.Position, flyState.root.Position + cam.CFrame.LookVector)
    end)
end

local function disableFlyInternal()
    if flyState.conn then flyState.conn:Disconnect() flyState.conn = nil end
    if flyState.bv then flyState.bv:Destroy() flyState.bv = nil end
    if flyState.bg then flyState.bg:Destroy() flyState.bg = nil end
    if flyState.hum and flyState.hum.Parent then flyState.hum.PlatformStand = false end
    if flyState.root and flyState.root.Parent then flyState.root.Velocity = Vector3.zero end
    flyState.root = nil
    flyState.hum = nil
end

local function enableNoclipInternal()
    if flyState.noclipActive then return end
    flyState.noclipActive = true

    table.insert(flyState.noclipConns, RunService.Stepped:Connect(function()
        local c = LocalPlayer.Character
        if not c then return end
        local r = c:FindFirstChild("HumanoidRootPart")
        if r then
            flyState.savedCF = r.CFrame
            flyState.savedVel = r.AssemblyLinearVelocity
        end
    end))

    table.insert(flyState.noclipConns, RunService.Heartbeat:Connect(function(dt)
        local c = LocalPlayer.Character
        if not c or not flyState.savedCF or not flyState.savedVel then return end

        local r = c:FindFirstChild("HumanoidRootPart")
        local h = c:FindFirstChildOfClass("Humanoid")
        if not r or not h then return end

        local move = h.MoveDirection * h.WalkSpeed
        local pos = flyState.savedCF.Position + Vector3.new(move.X, flyState.savedVel.Y, move.Z) * dt
        r.CFrame = CFrame.new(pos) * (flyState.savedCF - flyState.savedCF.Position)
    end))
end

local function disableNoclipInternal()
    for _, conn in ipairs(flyState.noclipConns) do
        pcall(function() conn:Disconnect() end)
    end
    flyState.noclipConns = {}
    flyState.savedCF = nil
    flyState.savedVel = nil
    flyState.noclipActive = false
end

-- ==================== WORLD TO SCREEN ====================

local function worldToScreen(pos)
    local cam = Workspace.CurrentCamera
    if not cam then return Vector2.new(0,0), false end
    local sp, on = cam:WorldToViewportPoint(pos)
    return Vector2.new(sp.X, sp.Y), on
end

-- ==================== RAY VISUALIZER ====================

local rayFolder = Instance.new("Folder")
rayFolder.Name = "BismuthRays"
rayFolder.Parent = Workspace

local function drawShotRay(origin, direction, length)
    if not S.showRay:get() then return end
    local endPos = origin + direction.Unit * length

    local part = Instance.new("Part")
    part.Name = "BismuthRay"
    part.Anchored = true
    part.CanCollide = false
    part.CanQuery = false
    part.CanTouch = false
    part.CastShadow = false
    part.Material = Enum.Material.Neon
    part.Color = S.rayColor:get()
    part.Transparency = 0.35
    part.Size = Vector3.new(0.15, 0.15, (endPos - origin).Magnitude)
    part.CFrame = CFrame.lookAt(origin, endPos) * CFrame.new(0, 0, -part.Size.Z / 2)
    part.Parent = rayFolder

    local light = Instance.new("PointLight")
    light.Color = S.rayColor:get()
    light.Brightness = 2
    light.Range = 12
    light.Shadows = false
    light.Parent = part

    task.delay(S.rayLength:get(), function()
        if part and part.Parent then
            local tweenService = game:GetService("TweenService")
            local tw = tweenService:Create(part, TweenInfo.new(0.4), { Transparency = 1 })
            tw:Play()
            task.delay(0.4, function()
                if part and part.Parent then part:Destroy() end
            end)
        end
    end)
end

-- ==================== SEND FIRE ====================

local function sendFire(origin, direction, targetPart, seedValue, isTrigger)
    if not FireRemote then return false end
    
    local dir = direction.Unit
    local s = getSeed(seedValue, isTrigger)
    local serverTime = Workspace:GetServerTimeNow()
    
    local claim = { id = s, t = serverTime, c = true }
    
    pcall(function()
        FireRemote:FireServer(origin, dir, s, claim)
    end)

    drawShotRay(origin, dir, 300)

    if HitRemote and targetPart then
        local hitPos = targetPart.Position
        task.wait()
        pcall(function()
            HitRemote:FireServer(s, 1, targetPart, hitPos, Workspace:GetServerTimeNow())
        end)
    end
    
    return true
end

-- ==================== LIGHTING ====================

local function updateLighting()
    if S.noFog:get() then
        Lighting.FogEnd = 1e9
        Lighting.FogStart = 1e9
        local atm = Lighting:FindFirstChildOfClass("Atmosphere")
        if atm then atm.Parent = game.CoreGui end
    else
        Lighting.FogEnd = getgenv().Light_Original.FogEnd
        Lighting.FogStart = getgenv().Light_Original.FogStart
        local atm = game.CoreGui:FindFirstChildOfClass("Atmosphere")
        if atm then atm.Parent = Lighting end
    end

    if S.fullbright:get() then
        pcall(function() LocalPlayer.PlayerGui.DayNightClientHolder.DayNightClient.Enabled = false end)
        Lighting.Brightness = 2
        Lighting.ClockTime = 12
        Lighting.GlobalShadows = false
        Lighting.Ambient = Color3.fromRGB(255, 255, 255)
        Lighting.OutdoorAmbient = Color3.fromRGB(255, 255, 255)
    else
        pcall(function() LocalPlayer.PlayerGui.DayNightClientHolder.DayNightClient.Enabled = true end)
        Lighting.Brightness = getgenv().Light_Original.Brightness
        Lighting.ClockTime = getgenv().Light_Original.ClockTime
        Lighting.GlobalShadows = getgenv().Light_Original.GlobalShadows
        Lighting.Ambient = getgenv().Light_Original.Ambient
        Lighting.OutdoorAmbient = getgenv().Light_Original.OutdoorAmbient
    end
end

local function unloadGui()
    if Iris and Iris.Shutdown then pcall(Iris.Shutdown) end
    cheat.utility.unload()
    UserInputService.MouseIconEnabled = true

    if flyState.conn then disableFlyInternal() end
    if flyState.noclipActive then disableNoclipInternal() end

    if rayFolder then rayFolder:Destroy() end
    clearFarmHighlights()
    clearAllResHighlights()
    S.flyActive:set(false)
    S.noclipActive:set(false)
    local char = LocalPlayer.Character
    if char then
        local head = char:FindFirstChild("Head")
        local humanoid = char:FindFirstChildOfClass("Humanoid")
        local neck = (head and head:FindFirstChild("Neck")) or (humanoid and humanoid:FindFirstChild("Neck"))
        if neck and neck:IsA("Motor6D") then
            neck.C0 = CFrame.new(0, 1, 0)
            neck.Transform = CFrame.new(0, 0, 0)
        end
    end

    if getgenv().BismuthKeyConnection then
        pcall(function() getgenv().BismuthKeyConnection:Disconnect() end)
        getgenv().BismuthKeyConnection = nil
    end
    if getgenv().Light_Original then
        pcall(function()
            Lighting.FogEnd = getgenv().Light_Original.FogEnd
            Lighting.FogStart = getgenv().Light_Original.FogStart
            Lighting.Brightness = getgenv().Light_Original.Brightness
            Lighting.ClockTime = getgenv().Light_Original.ClockTime
            Lighting.GlobalShadows = getgenv().Light_Original.GlobalShadows
            Lighting.Ambient = getgenv().Light_Original.Ambient
            Lighting.OutdoorAmbient = getgenv().Light_Original.OutdoorAmbient
        end)
    end
end

-- ==================== ESP ====================

local function updateESP()
    for _, plr in pairs(Players:GetPlayers()) do
        if plr ~= LocalPlayer and plr.Character and plr.Character:FindFirstChild("ESP") then
            plr.Character:FindFirstChild("ESP"):Destroy()
        end
    end
    local sleepersFolder = Workspace:FindFirstChild("Sleepers")
    if sleepersFolder then
        for _, plr in pairs(sleepersFolder:GetChildren()) do
            if plr and plr:IsA("Model") and plr:FindFirstChild("ESP") then
                plr:FindFirstChild("ESP"):Destroy()
            end
        end
    end
    if not S.espPlayers:get() then return end

    for _, plr in pairs(Players:GetPlayers()) do
        if plr ~= LocalPlayer and plr.Character then
            local hl = Instance.new("Highlight", plr.Character)
            hl.Name = "ESP" hl.Adornee = plr.Character
            local isMate = false
            local ct = S.teamPlayers:get()
            if ct then for _, n in ipairs(ct) do if n == plr.Name then isMate = true break end end end
            local c = isMate and S.teamColor:get() or S.espColor:get()
            hl.FillColor = c hl.OutlineColor = c
            hl.FillTransparency = 0.5 hl.OutlineTransparency = 0
        end
    end
    if sleepersFolder then
        for _, model in pairs(sleepersFolder:GetChildren()) do
            if model and model:IsA("Model") then
                local hl = Instance.new("Highlight", model)
                hl.Name = "ESP" hl.Adornee = model
                local c = S.sleeperColor:get()
                hl.FillColor = c hl.OutlineColor = c
                hl.FillTransparency = 0.5 hl.OutlineTransparency = 0
            end
        end
    end
end

-- ==================== CURSOR & FOV ====================

local cursorH = cheat.utility.new_drawing("Line", {Thickness = 2, Visible = true})
local cursorV = cheat.utility.new_drawing("Line", {Thickness = 2, Visible = true})
local cursorDot = cheat.utility.new_drawing("Circle", {Filled = true, Visible = false})
UserInputService.MouseIconEnabled = false

cheat.utility.new_renderstepped(function()
    local mouse = UserInputService:GetMouseLocation()
    local size = S.cursorSize:get()
    local color = S.cursorColor:get()
    local style = S.cursorStyle:get()
    cursorH.Color = color cursorV.Color = color cursorDot.Color = color
    if style == "Crosshair" then
        cursorH.Visible = true cursorV.Visible = true cursorDot.Visible = false
        cursorH.From = Vector2.new(mouse.X - size, mouse.Y)
        cursorH.To = Vector2.new(mouse.X + size, mouse.Y)
        cursorV.From = Vector2.new(mouse.X, mouse.Y - size)
        cursorV.To = Vector2.new(mouse.X, mouse.Y + size)
    else
        cursorH.Visible = false cursorV.Visible = false cursorDot.Visible = true
        cursorDot.Position = mouse cursorDot.Radius = size / 2
    end
end)

local fovCircle = cheat.utility.new_drawing("Circle", {Thickness = 2, NumSides = 60, Filled = false, Transparency = 1})
local silentFovCircle = cheat.utility.new_drawing("Circle", {Thickness = 2, NumSides = 60, Filled = false, Transparency = 1})
local triggerFovCircle = cheat.utility.new_drawing("Circle", {Thickness = 2, NumSides = 60, Filled = false, Transparency = 1})

cheat.utility.new_renderstepped(function()
    local vp = Workspace.CurrentCamera and Workspace.CurrentCamera.ViewportSize or Camera.ViewportSize
    fovCircle.Position = vp / 2
    fovCircle.Radius = S.fovAim:get()
    fovCircle.Visible = S.aimbot:get()
    if S.fovRainbow:get() then fovCircle.Color = Color3.fromHSV(tick() % 1, 1, 1)
    else fovCircle.Color = S.fovColor:get() end

    silentFovCircle.Position = vp / 2
    silentFovCircle.Radius = S.silentAimFov:get()
    silentFovCircle.Visible = S.silentAim:get()
    silentFovCircle.Color = Color3.fromRGB(255, 100, 100)

    triggerFovCircle.Position = vp / 2
    triggerFovCircle.Radius = S.triggerBotFov:get()
    triggerFovCircle.Visible = S.triggerBot:get()
    triggerFovCircle.Color = Color3.fromRGB(100, 255, 100)
end)

-- ==================== ESP DRAWINGS ====================

local tracers, boxes, skeletons, healthBars, distanceTexts, nameTexts = {}, {}, {}, {}, {}, {}

local r15Bones = {
    {"Head","UpperTorso"},{"UpperTorso","LowerTorso"},
    {"UpperTorso","LeftUpperArm"},{"LeftUpperArm","LeftLowerArm"},{"LeftLowerArm","LeftHand"},
    {"UpperTorso","RightUpperArm"},{"RightUpperArm","RightLowerArm"},{"RightLowerArm","RightHand"},
    {"LowerTorso","LeftUpperLeg"},{"LeftUpperLeg","LeftLowerLeg"},{"LeftLowerLeg","LeftFoot"},
    {"LowerTorso","RightUpperLeg"},{"RightUpperLeg","RightLowerLeg"},{"RightLowerLeg","RightFoot"}
}
local r6Bones = {{"Head","Torso"},{"Torso","Left Arm"},{"Torso","Right Arm"},{"Torso","Left Leg"},{"Torso","Right Leg"}}

local function setupPlayerDrawings(plr)
    if plr ~= LocalPlayer then
        tracers[plr] = cheat.utility.new_drawing("Line", {Thickness = 1, Visible = false})
        boxes[plr] = cheat.utility.new_drawing("Square", {Thickness = 1, Visible = false, Filled = false})
        healthBars[plr] = cheat.utility.new_drawing("Square", {Thickness = 1, Visible = false, Filled = true})
        distanceTexts[plr] = cheat.utility.new_drawing("Text", {Size = 14, Center = true, Outline = true, Visible = false})
        nameTexts[plr] = cheat.utility.new_drawing("Text", {Size = 14, Center = true, Outline = true, Visible = false})
        skeletons[plr] = {}
        for i = 1, 15 do skeletons[plr][i] = cheat.utility.new_drawing("Line", {Thickness = 1, Visible = false}) end
    end
end

local function removePlayerDrawings(plr)
    if tracers[plr] then tracers[plr]:Remove() tracers[plr] = nil end
    if boxes[plr] then boxes[plr]:Remove() boxes[plr] = nil end
    if healthBars[plr] then healthBars[plr]:Remove() healthBars[plr] = nil end
    if distanceTexts[plr] then distanceTexts[plr]:Remove() distanceTexts[plr] = nil end
    if nameTexts[plr] then nameTexts[plr]:Remove() nameTexts[plr] = nil end
    if skeletons[plr] then for _, l in ipairs(skeletons[plr]) do l:Remove() end skeletons[plr] = nil end
end

for _, plr in pairs(Players:GetPlayers()) do setupPlayerDrawings(plr) end
Players.PlayerAdded:Connect(setupPlayerDrawings)
Players.PlayerRemoving:Connect(removePlayerDrawings)

-- ==================== RESOURCE ESP DRAWINGS ====================

local resDrawings = {}

local function makeResDrawing()
    return {
        box = cheat.utility.new_drawing("Square", {Thickness = 1, Visible = false, Filled = false}),
        name = cheat.utility.new_drawing("Text", {Size = 12, Center = true, Outline = true, Visible = false}),
        dist = cheat.utility.new_drawing("Text", {Size = 12, Center = true, Outline = true, Visible = false}),
    }
end

local function getResDrawing(id)
    local d = resDrawings[id]
    if not d then
        d = makeResDrawing()
        resDrawings[id] = d
    end
    return d
end

local function resColorFor(kind)
    if kind == "tree" then return S.espResColorTrees:get() end
    if kind == "stone" then return S.espResColorStone:get() end
    if kind == "metal" then return S.espResColorMetal:get() end
    if kind == "sulfur" then return S.espResColorSulfur:get() end
    if kind == "hqore" then return S.espResColorHQ:get() end
    if kind == "hqmore" then return S.espResColorHQMore:get() end
    return S.espResColorOther:get()
end

cheat.utility.new_renderstepped(function()
    local cam = Workspace.CurrentCamera
    if not cam then return end
    local screenSize = cam.ViewportSize
    for plr, tracer in pairs(tracers) do
        if plr.Character and plr.Character:FindFirstChild("Humanoid") and plr.Character.Humanoid.Health > 0 and (plr.Character:FindFirstChild("Head") or plr.Character:FindFirstChild("HumanoidRootPart")) then
            local isMate = false
            local ct = S.teamPlayers:get()
            if ct then for _, n in ipairs(ct) do if n == plr.Name then isMate = true break end end end
            local baseColor = isMate and S.teamColor:get() or S.espColor:get()

            if S.espTracers:get() and S.espPlayers:get() then
                local tp = plr.Character:FindFirstChild("Head") or plr.Character:FindFirstChild("HumanoidRootPart")
                local pos, on = worldToScreen(tp.Position)
                if on then
                    local o = S.espTracerOrigin:get() == "Bottom" and Vector2.new(screenSize.X/2, screenSize.Y) or Vector2.new(screenSize.X/2, screenSize.Y/2)
                    tracer.From = o tracer.To = pos
                    tracer.Color = S.espTracerUseESP:get() and baseColor or S.espTracerColor:get()
                    tracer.Visible = true
                else tracer.Visible = false end
            else tracer.Visible = false end

            local box, hb, dt, nt = boxes[plr], healthBars[plr], distanceTexts[plr], nameTexts[plr]
            if (S.espBox:get() or S.espHealth:get() or S.espDistance:get() or S.espName:get()) and S.espPlayers:get() then
                local head = plr.Character:FindFirstChild("Head")
                local root = plr.Character:FindFirstChild("HumanoidRootPart") or plr.Character:FindFirstChild("Torso") or plr.Character:FindFirstChild("UpperTorso")
                local hum = plr.Character:FindFirstChild("Humanoid")
                if head and root and hum then
                    local hp, onH = worldToScreen(head.Position + Vector3.new(0,1,0))
                    local rp, onR = worldToScreen(root.Position - Vector3.new(0,3.5,0))
                    if onH and onR then
                        local h = math.abs(hp.Y - rp.Y) local w = h / 1.8
                        local bc = S.espBoxUseESP:get() and baseColor or S.espBoxColor:get()
                        if S.espBox:get() then
                            box.Size = Vector2.new(w, h) box.Position = Vector2.new(hp.X - w/2, hp.Y)
                            box.Color = bc box.Visible = true
                        else box.Visible = false end
                        if S.espHealth:get() then
                            hb.Size = Vector2.new(3, h * (hum.Health / hum.MaxHealth))
                            hb.Position = Vector2.new(hp.X - w/2 - 5, hp.Y + (h - (h * (hum.Health / hum.MaxHealth))))
                            hb.Color = Color3.fromHSV(hum.Health / hum.MaxHealth * 0.33, 1, 1)
                            hb.Visible = true
                        else hb.Visible = false end
                        if S.espDistance:get() then
                            dt.Text = tostring(math.floor((root.Position - cam.CFrame.Position).Magnitude)) .. "m"
                            dt.Position = Vector2.new(hp.X, rp.Y + 15) dt.Color = bc dt.Visible = true
                        else dt.Visible = false end
                        if S.espName:get() then
                            nt.Text = plr.Name nt.Position = Vector2.new(hp.X, hp.Y - 15)
                            nt.Color = bc nt.Visible = true
                        else nt.Visible = false end
                    else box.Visible = false hb.Visible = false dt.Visible = false nt.Visible = false end
                else box.Visible = false hb.Visible = false dt.Visible = false nt.Visible = false end
            else box.Visible = false hb.Visible = false dt.Visible = false nt.Visible = false end

            if S.espSkeleton:get() and S.espPlayers:get() then
                local isR15 = plr.Character:FindFirstChild("UpperTorso") ~= nil
                local bl = isR15 and r15Bones or r6Bones
                local sc = S.espSkeletonUseESP:get() and baseColor or S.espSkeletonColor:get()
                for i, bone in ipairs(bl) do
                    local line = skeletons[plr][i]
                    local p1 = plr.Character:FindFirstChild(bone[1])
                    local p2 = plr.Character:FindFirstChild(bone[2])
                    if p1 and p2 then
                        local s1, o1 = worldToScreen(p1.Position)
                        local s2, o2 = worldToScreen(p2.Position)
                        if o1 and o2 then
                            line.From = s1 line.To = s2
                            line.Color = sc line.Visible = true
                        else line.Visible = false end
                    else line.Visible = false end
                end
                for i = #bl + 1, #skeletons[plr] do skeletons[plr][i].Visible = false end
            else
                for _, l in ipairs(skeletons[plr]) do l.Visible = false end
            end
        else
            tracer.Visible = false
            if boxes[plr] then boxes[plr].Visible = false end
            if healthBars[plr] then healthBars[plr].Visible = false end
            if distanceTexts[plr] then distanceTexts[plr].Visible = false end
            if nameTexts[plr] then nameTexts[plr].Visible = false end
            if skeletons[plr] then for _, l in ipairs(skeletons[plr]) do l.Visible = false end end
        end
    end

    if S.espResources:get() then
        local maxDist = S.espResMaxDistance:get()
        local seen = {}
        local function drawRes(model, hitPart)
            local id = model
            seen[id] = true
            local d = getResDrawing(id)
            local dist = (hitPart.Position - cam.CFrame.Position).Magnitude
            if dist > maxDist then
                d.box.Visible = false d.name.Visible = false d.dist.Visible = false
                if S.espResHighlight:get() then removeResHighlight(model) end
                return
            end
            local sp, on = worldToScreen(hitPart.Position)
            if not on then
                d.box.Visible = false d.name.Visible = false d.dist.Visible = false
                if S.espResHighlight:get() then removeResHighlight(model) end
                return
            end
            local kind = classifyResource(model)
            local col = resColorFor(kind)

            if S.espResBox:get() then
                local size = hitPart.Size
                local top, _ = worldToScreen(hitPart.Position + Vector3.new(0, size.Y/2, 0))
                local bot, _ = worldToScreen(hitPart.Position - Vector3.new(0, size.Y/2, 0))
                local h = math.max(8, math.abs(bot.Y - top.Y))
                local w = h * 0.6
                d.box.Size = Vector2.new(w, h)
                d.box.Position = Vector2.new(sp.X - w/2, sp.Y - h/2)
                d.box.Color = col
                d.box.Visible = true
            else d.box.Visible = false end

            if S.espResName:get() then
                d.name.Text = model.Name
                d.name.Position = Vector2.new(sp.X, sp.Y - 14)
                d.name.Color = col
                d.name.Visible = true
            else d.name.Visible = false end

            if S.espResDistance:get() then
                d.dist.Text = tostring(math.floor(dist)) .. "m"
                d.dist.Position = Vector2.new(sp.X, sp.Y + 6)
                d.dist.Color = col
                d.dist.Visible = true
            else d.dist.Visible = false end

            if S.espResHighlight:get() then
                createResHighlight(model, col)
            else
                removeResHighlight(model)
            end
        end

        local folders = {"Trees", "Rocks", "Ores", "HQOres", "MetalOres", "SulfurOres", "StoneRocks"}
        for _, fname in ipairs(folders) do
            local folder = Workspace:FindFirstChild(fname)
            if folder then
                for _, child in pairs(folder:GetChildren()) do
                    if child:IsA("Model") then
                        local hit = getResourceHitPart(child)
                        if hit then drawRes(child, hit) end
                    end
                end
            end
        end

        for _, child in pairs(Workspace:GetChildren()) do
            if child:IsA("Model") then
                if child:FindFirstChild("WeakSpot", true) or child:FindFirstChild("ChopMark", true) or child:FindFirstChild("Glint", true) then
                    local hit = getResourceHitPart(child)
                    if hit then drawRes(child, hit) end
                end
            end
        end

        for id, d in pairs(resDrawings) do
            if not seen[id] then
                d.box.Visible = false d.name.Visible = false d.dist.Visible = false
                if S.espResHighlight:get() then removeResHighlight(id) end
            end
        end
    else
        for _, d in pairs(resDrawings) do
            d.box.Visible = false d.name.Visible = false d.dist.Visible = false
        end
        clearAllResHighlights()
    end
end)

-- ==================== INPUT ====================

local inputConnections = {}

local function trackConnection(conn)
    table.insert(inputConnections, conn)
    return conn
end

local function getInputKey(input, keyString)
    if keyString == "" then return false end
    if input.UserInputType == Enum.UserInputType.MouseButton1 and keyString:lower() == "mousebutton1" then return true end
    if input.UserInputType == Enum.UserInputType.MouseButton2 and keyString:lower() == "mousebutton2" then return true end
    if input.UserInputType == Enum.UserInputType.MouseButton3 and keyString:lower() == "mousebutton3" then return true end
    if input.UserInputType == Enum.UserInputType.Keyboard then
        local ok, kc = pcall(function() return Enum.KeyCode[keyString] end)
        if ok and kc and input.KeyCode == kc then return true end
    end
    return false
end

local zoomHeld = false
local defaultFov = 80

trackConnection(UserInputService.InputBegan:Connect(function(input, gp)
    if gp then return end
    if not S.zoomEnabled:get() then return end
    if getInputKey(input, S.zoomKey:get()) then zoomHeld = true end
end))

trackConnection(UserInputService.InputEnded:Connect(function(input)
    if getInputKey(input, S.zoomKey:get()) then zoomHeld = false end
end))

cheat.utility.new_renderstepped(function()
    if S.zoomEnabled:get() and zoomHeld then
        if Camera.FieldOfView ~= S.zoomAmount:get() then Camera.FieldOfView = S.zoomAmount:get() end
    else
        if not S.fovEnabled:get() and Camera.FieldOfView ~= defaultFov then Camera.FieldOfView = defaultFov end
    end
end)

-- ==================== TARGET FINDING ====================

local function isMate(plr)
    local ct = S.teamPlayers:get()
    if ct then for _, n in ipairs(ct) do if n == plr.Name then return true end end end
    if plr.Team and LocalPlayer.Team and plr.Team == LocalPlayer.Team then return true end
    return false
end

local function findTarget(fov, partName, maxDist, teamCheck, wallCheck, params)
    if not LocalPlayer.Character then return nil end
    local closest, shortest = nil, fov
    local cam = Workspace.CurrentCamera
    if not cam then return nil end
    local center = cam.ViewportSize / 2
    params.FilterDescendantsInstances = {LocalPlayer.Character, cam}

    for _, plr in pairs(Players:GetPlayers()) do
        if plr ~= LocalPlayer and plr.Character and plr.Character:FindFirstChild("Humanoid") then
            local hum = plr.Character.Humanoid
            if hum.Health > 0 and not (teamCheck and isMate(plr)) then
                local pName = partName
                if pName == "Torso" and plr.Character:FindFirstChild("UpperTorso") then pName = "UpperTorso" end
                local tp = plr.Character:FindFirstChild(pName)
                if tp then
                    local wd = (tp.Position - cam.CFrame.Position).Magnitude
                    if wd <= maxDist then
                        local sp, on = worldToScreen(tp.Position)
                        if on then
                            local d = (sp - center).Magnitude
                            if d < shortest then
                                local canSee = true
                                if wallCheck then
                                    local r = Workspace:Raycast(cam.CFrame.Position, tp.Position - cam.CFrame.Position, params)
                                    if r and not r.Instance:IsDescendantOf(plr.Character) then canSee = false end
                                end
                                if canSee then shortest = d closest = tp end
                            end
                        end
                    end
                end
            end
        end
    end

    local sf = Workspace:FindFirstChild("Sleepers")
    if sf then
        for _, model in pairs(sf:GetChildren()) do
            if model:IsA("Model") then
                local pName = partName
                if pName == "Torso" and model:FindFirstChild("UpperTorso") then pName = "UpperTorso" end
                local tp = model:FindFirstChild(pName)
                if tp then
                    local wd = (tp.Position - cam.CFrame.Position).Magnitude
                    if wd <= maxDist then
                        local sp, on = worldToScreen(tp.Position)
                        if on then
                            local d = (sp - center).Magnitude
                            if d < shortest then
                                local canSee = true
                                if wallCheck then
                                    local r = Workspace:Raycast(cam.CFrame.Position, tp.Position - cam.CFrame.Position, params)
                                    if r and not r.Instance:IsDescendantOf(model) then canSee = false end
                                end
                                if canSee then shortest = d closest = tp end
                            end
                        end
                    end
                end
            end
        end
    end
    return closest
end

-- ==================== STATE ====================

local aimbotHeld, aimbotToggled = false, false
local silentHeld, silentToggled = false, false
local triggerToggled = false

trackConnection(UserInputService.InputBegan:Connect(function(input, gp)
    if gp then return end
    if getInputKey(input, S.aimbotKey:get()) then
        if S.aimbotMode:get() == "Toggle" then aimbotToggled = not aimbotToggled
        else aimbotHeld = true end
    end
    if getInputKey(input, S.silentAimKey:get()) then
        if S.silentAimMode:get() == "Toggle" then silentToggled = not silentToggled
        else silentHeld = true end
    end
    if getInputKey(input, S.triggerBotKey:get()) then
        triggerToggled = not triggerToggled
    end
    if S.flyEnabled:get() and getInputKey(input, S.flyKey:get()) then
        S.flyActive:set(not S.flyActive:get())
    end
    if S.noclipEnabled:get() and getInputKey(input, S.noclipKey:get()) then
        S.noclipActive:set(not S.noclipActive:get())
    end
end))

trackConnection(UserInputService.InputEnded:Connect(function(input)
    if getInputKey(input, S.aimbotKey:get()) then aimbotHeld = false end
    if getInputKey(input, S.silentAimKey:get()) then silentHeld = false end
end))

-- ==================== AIMBOT ====================

RunService:BindToRenderStep("BismuthAimbot", Enum.RenderPriority.Camera.Value + 50, function()
    if not S.aimbot:get() then return end
    if not (aimbotHeld or aimbotToggled) then return end
    local t = findTarget(S.fovAim:get(), S.aimPart:get(), S.aimbotMaxDistance:get(), S.teamCheck:get(), S.wallCheck:get(), raycastParams)
    if not t then return end
    local cam = Workspace.CurrentCamera
    if not cam then return end
    local origin = cam.CFrame.Position
    local pos = getPredicted(t, origin, S.aimbotPrediction:get(), S.aimbotPredictionTime:get())
    if not pos then pos = t.Position end
    pos = applyGravityCompensation(origin, pos)
    local goal = CFrame.new(cam.CFrame.Position, pos)
    local sm = S.aimbotSmoothness:get()
    if sm > 0.001 then cam.CFrame = cam.CFrame:Lerp(goal, math.clamp(1 - sm, 0.01, 1))
    else cam.CFrame = goal end
end)

-- ==================== SILENT AIM ====================

local silentFireAccum = 0

cheat.utility.new_renderstepped(function(dt)
    if not S.silentAim:get() then return end
    if not (silentHeld or silentToggled) then return end
    if not S.silentAimAutoFire:get() then return end
    if not FireRemote then return end

    silentFireAccum = silentFireAccum + (dt or (1/60))
    local interval = 1 / math.max(1, S.silentAimFireRate:get())
    if silentFireAccum < interval then return end
    silentFireAccum = 0

    local t = findTarget(S.silentAimFov:get(), S.silentAimPart:get(), S.silentAimMaxDistance:get(), S.silentAimTeamCheck:get(), S.silentAimWallCheck:get(), raycastParams)
    if not t then return end

    local origin = getShotOrigin()
    if not origin then return end

    local pos = getPredicted(t, origin, S.silentAimPrediction:get(), S.silentAimPredictionTime:get())
    if not pos then pos = t.Position end
    pos = applyGravityCompensation(origin, pos)

    local dir = pos - origin
    sendFire(origin, dir, t, S.silentAimSeed:get(), false)
end)

trackConnection(UserInputService.InputBegan:Connect(function(input, gp)
    if gp then return end
    if not S.silentAim:get() then return end
    if not (silentHeld or silentToggled) then return end
    if S.silentAimAutoFire:get() then return end
    if input.UserInputType ~= Enum.UserInputType.MouseButton1 then return end
    if not FireRemote then return end

    local t = findTarget(S.silentAimFov:get(), S.silentAimPart:get(), S.silentAimMaxDistance:get(), S.silentAimTeamCheck:get(), S.silentAimWallCheck:get(), raycastParams)
    if not t then return end
    
    local origin = getShotOrigin()
    if not origin then return end
    
    local pos = getPredicted(t, origin, S.silentAimPrediction:get(), S.silentAimPredictionTime:get())
    if not pos then pos = t.Position end
    pos = applyGravityCompensation(origin, pos)
    
    local dir = pos - origin
    sendFire(origin, dir, t, S.silentAimSeed:get(), false)
end))

-- ==================== TRIGGER BOT ====================

local triggerLastFire = 0

cheat.utility.new_renderstepped(function()
    if not S.triggerBot:get() then return end
    if not triggerToggled then return end
    if not FireRemote then return end

    local now = os.clock() * 1000
    if now - triggerLastFire < S.triggerBotDelay:get() then return end

    local t = findTarget(S.triggerBotFov:get(), S.triggerBotPart:get(), 2000, S.triggerBotTeamCheck:get(), S.triggerBotWallCheck:get(), raycastParams)
    if not t then return end

    local origin = getShotOrigin()
    if not origin then return end

    triggerLastFire = now
    local pos = getPredicted(t, origin, S.triggerBotPrediction:get(), 0.08)
    if not pos then pos = t.Position end
    pos = applyGravityCompensation(origin, pos)
    local dir = pos - origin
    sendFire(origin, dir, t, S.triggerBotSeed:get(), true)
end)

-- ==================== AUTO FARM RESOURCE ====================

cheat.utility.new_renderstepped(function()
    if not S.autoFarm:get() then
        if S.autoFarmShowTarget:get() then clearFarmHighlights() end
        return
    end
    if not SwingRemote then return end

    local now = os.clock()
    if now - autoFarmLastSwing < S.autoFarmDelay:get() then return end

    local model, trunk, hitPos, dist = findNearestTree(S.autoFarmDistance:get())
    if not model or not trunk or not hitPos then
        if S.autoFarmShowTarget:get() then clearFarmHighlights() end
        return
    end

    autoFarmLastSwing = now
    autoFarmTarget = model

    pcall(function()
        SwingRemote:FireServer(trunk, hitPos, Workspace:GetServerTimeNow(), false)
    end)

    if S.autoFarmShowTarget:get() then
        clearFarmHighlights()
        showFarmTarget(model)
    end
end)

-- ==================== FLY / NOCLIP SYNC ====================

cheat.utility.new_renderstepped(function()
    -- Fly: галочка = разрешение, active = реально летим
    if S.flyEnabled:get() and S.flyActive:get() then
        if not flyState.conn then enableFlyInternal() end
    else
        if flyState.conn then disableFlyInternal() end
    end

    -- Noclip: галочка = разрешение, active = реально проходим стены
    if S.noclipEnabled:get() and S.noclipActive:get() then
        if not flyState.noclipActive then enableNoclipInternal() end
    else
        if flyState.noclipActive then disableNoclipInternal() end
    end
end)

trackConnection(LocalPlayer.CharacterAdded:Connect(function()
    if flyState.conn then disableFlyInternal() end
    if flyState.noclipActive then disableNoclipInternal() end
    S.flyActive:set(false)
    S.noclipActive:set(false)
end))

-- ==================== CONFIG ====================

cheat.utility.new_renderstepped(function()
    updateLighting()
    updateJumpLimiter()
    updateLongNeck()
end)

local function getConfigs()
    local list = {}
    if isfolder("Bismuth_Configs") then
        for _, file in ipairs(listfiles("Bismuth_Configs")) do
            local n = file:match("([^/\\]+)%.json$")
            if n then table.insert(list, n) end
        end
    end
    return list
end

local function saveConfig(name)
    if not isfolder("Bismuth_Configs") then makefolder("Bismuth_Configs") end
    local data = {}
    for k, v in pairs(S) do
        if typeof(v) == "table" and v.get and k ~= "configList" and k ~= "selectedConfig" and k ~= "configName" then
            local val = v:get()
            if typeof(val) == "Color3" then data[k] = {r=val.R,g=val.G,b=val.B}
            else data[k] = val end
        end
    end
    writefile("Bismuth_Configs/" .. name .. ".json", HttpService:JSONEncode(data))
    S.configList:set(getConfigs())
end

local function loadConfig(name)
    local path = "Bismuth_Configs/" .. name .. ".json"
    if isfile(path) then
        local ok, dec = pcall(function() return HttpService:JSONDecode(readfile(path)) end)
        if ok and dec then
            for k, v in pairs(dec) do
                if S[k] and S[k].set then
                    if type(v) == "table" and v.r then S[k]:set(Color3.new(v.r, v.g, v.b))
                    else S[k]:set(v) end
                end
            end
            updateESP()
        end
    end
end

local function deleteConfig(name)
    local path = "Bismuth_Configs/" .. name .. ".json"
    if isfile(path) then delfile(path) S.configList:set(getConfigs()) end
end

S.configList:set(getConfigs())

-- ==================== GUI ====================

local launch = function()
    if S.guiVisible:get() then
        Iris.Window({"Bismuth 1.0 Private"})
        do
            Iris.CollapsingHeader({"Main"})
            do
                local discord = Iris.Button({"Discord"})
                if discord.clicked() then
                    setclipboard("https://discord.gg/gpKfZqnpnp")
                    request({
                        Url = 'http://127.0.0.1:6463/rpc?v=1',
                        Method = 'POST',
                        Headers = {['Content-Type'] = 'application/json', Origin = 'https://discord.com'},
                        Body = HttpService:JSONEncode({
                            cmd = 'INVITE_BROWSER', nonce = HttpService:GenerateGUID(false),
                            args = {code = "gpKfZqnpnp"}
                        })
                    })
                end
                Iris.Text({"Current Version : 0.1 Beta Private"})
                Iris.Text({"Credits : kirilldk20"})
            end
            Iris.End()

            Iris.CollapsingHeader({"Combat"})
            do
                Iris.Tree({"Aimbot"})
                do
                    Iris.Checkbox({"Enable"}, { isChecked = S.aimbot })
                    Iris.InputText({"Key"}, { text = S.aimbotKey })
                    Iris.ComboArray({"Mode"}, { index = S.aimbotMode }, { "Hold", "Toggle" })
                    Iris.ComboArray({"Aim Part"}, { index = S.aimPart }, {
                        "Head", "UpperTorso", "LowerTorso", "HumanoidRootPart",
                        "LeftUpperArm", "LeftLowerArm", "LeftHand",
                        "RightUpperArm", "RightLowerArm", "RightHand",
                        "LeftUpperLeg", "LeftLowerLeg", "LeftFoot",
                        "RightUpperLeg", "RightLowerLeg", "RightFoot"
                    })
                    Iris.SliderNum({"FOV", 1, 0, 500}, { number = S.fovAim })
                    Iris.SliderNum({"Max Distance", 10, 0, 2000}, { number = S.aimbotMaxDistance })
                    Iris.SliderNum({"Smoothness", 0.01, 0, 1}, { number = S.aimbotSmoothness })
                    Iris.ComboArray({"Prediction"}, { index = S.aimbotPrediction }, { "auto", "manual" })
                    Iris.SliderNum({"Prediction Time", 0.01, 0, 1}, { number = S.aimbotPredictionTime })
                    Iris.InputColor3({"FOV Color"}, { color = S.fovColor })
                    Iris.Checkbox({"Rainbow FOV"}, { isChecked = S.fovRainbow })
                    Iris.Checkbox({"Team Check"}, { isChecked = S.teamCheck })
                    Iris.Checkbox({"Wall Check"}, { isChecked = S.wallCheck })
                end
                Iris.End()

                Iris.Tree({"Silent Aim (Fire remote)"})
                do
                    Iris.Checkbox({"Enable"}, { isChecked = S.silentAim })
                    Iris.InputText({"Key"}, { text = S.silentAimKey })
                    Iris.ComboArray({"Mode"}, { index = S.silentAimMode }, { "Hold", "Toggle" })
                    Iris.ComboArray({"Aim Part"}, { index = S.silentAimPart }, {
                        "Head", "UpperTorso", "LowerTorso", "HumanoidRootPart",
                        "LeftUpperArm", "LeftLowerArm", "LeftHand",
                        "RightUpperArm", "RightLowerArm", "RightHand",
                        "LeftUpperLeg", "LeftLowerLeg", "LeftFoot",
                        "RightUpperLeg", "RightLowerLeg", "RightFoot"
                    })
                    Iris.SliderNum({"FOV", 1, 0, 500}, { number = S.silentAimFov })
                    Iris.SliderNum({"Max Distance", 10, 0, 2000}, { number = S.silentAimMaxDistance })
                    Iris.InputText({"Seed (auto or number)"}, { text = S.silentAimSeed })
                    Iris.Checkbox({"Auto Fire"}, { isChecked = S.silentAimAutoFire })
                    Iris.SliderNum({"Fire Rate (shots/s)", 1, 1, 30}, { number = S.silentAimFireRate })
                    Iris.ComboArray({"Prediction"}, { index = S.silentAimPrediction }, { "auto", "manual" })
                    Iris.SliderNum({"Prediction Time", 0.01, 0, 1}, { number = S.silentAimPredictionTime })
                    Iris.Checkbox({"Team Check"}, { isChecked = S.silentAimTeamCheck })
                    Iris.Checkbox({"Wall Check"}, { isChecked = S.silentAimWallCheck })
                end
                Iris.End()

                Iris.Tree({"Trigger Bot (Fire remote)"})
                do
                    Iris.Checkbox({"Enable"}, { isChecked = S.triggerBot })
                    Iris.InputText({"Key"}, { text = S.triggerBotKey })
                    Iris.ComboArray({"Aim Part"}, { index = S.triggerBotPart }, {
                        "Head", "UpperTorso", "HumanoidRootPart"
                    })
                    Iris.SliderNum({"FOV", 1, 0, 50}, { number = S.triggerBotFov })
                    Iris.SliderNum({"Delay (ms)", 1, 0, 500}, { number = S.triggerBotDelay })
                    Iris.InputText({"Seed (auto or number)"}, { text = S.triggerBotSeed })
                    Iris.ComboArray({"Prediction"}, { index = S.triggerBotPrediction }, { "auto", "manual" })
                    Iris.Checkbox({"Team Check"}, { isChecked = S.triggerBotTeamCheck })
                    Iris.Checkbox({"Wall Check"}, { isChecked = S.triggerBotWallCheck })
                end
                Iris.End()

                Iris.Tree({"Ray Visualizer"})
                do
                    Iris.Checkbox({"Show Ray"}, { isChecked = S.showRay })
                    Iris.InputColor3({"Ray Color"}, { color = S.rayColor })
                    Iris.SliderNum({"Ray Duration", 0.1, 0.1, 5}, { number = S.rayLength })
                end
                Iris.End()
            end
            Iris.End()

            Iris.CollapsingHeader({"Visual"})
            do
                local espColorPicker = Iris.InputColor3({"ESP Color"}, { color = S.espColor })
                local sleeperColorPicker = Iris.InputColor3({"Sleeper Color"}, { color = S.sleeperColor })
                local teamColorPicker = Iris.InputColor3({"Team Color"}, { color = S.teamColor })

                Iris.Checkbox({"No Fog"}, { isChecked = S.noFog })
                Iris.Checkbox({"Fullbright"}, { isChecked = S.fullbright })
                Iris.Checkbox({"FOV Changer"}, { isChecked = S.fovEnabled })
                Iris.SliderNum({"FOV Value", 1, 30, 120}, { number = S.fovValue })

                if S.fovEnabled:get() then
                    if Camera.FieldOfView ~= S.fovValue:get() then Camera.FieldOfView = S.fovValue:get() end
                end

                local espPlayers = Iris.Checkbox({"Players ESP"}, { isChecked = S.espPlayers })

                Iris.Tree({"Box ESP"})
                do
                    Iris.Checkbox({"Enable"}, { isChecked = S.espBox })
                    Iris.Checkbox({"Use ESP Color"}, { isChecked = S.espBoxUseESP })
                    Iris.InputColor3({"Box Color"}, { color = S.espBoxColor })
                end
                Iris.End()

                Iris.Tree({"Skeleton ESP"})
                do
                    Iris.Checkbox({"Enable"}, { isChecked = S.espSkeleton })
                    Iris.Checkbox({"Use ESP Color"}, { isChecked = S.espSkeletonUseESP })
                    Iris.InputColor3({"Skeleton Color"}, { color = S.espSkeletonColor })
                end
                Iris.End()

                Iris.Tree({"Tracers"})
                do
                    Iris.Checkbox({"Enable"}, { isChecked = S.espTracers })
                    Iris.Checkbox({"Use ESP Color"}, { isChecked = S.espTracerUseESP })
                    Iris.InputColor3({"Tracer Color"}, { color = S.espTracerColor })
                    Iris.ComboArray({"Origin"}, { index = S.espTracerOrigin }, { "Bottom", "Center" })
                end
                Iris.End()

                Iris.Tree({"Extra ESP"})
                do
                    Iris.Checkbox({"Name"}, { isChecked = S.espName })
                    Iris.Checkbox({"Health"}, { isChecked = S.espHealth })
                    Iris.Checkbox({"Distance"}, { isChecked = S.espDistance })
                end
                Iris.End()

                Iris.Tree({"Resource ESP"})
                do
                    Iris.Checkbox({"Enable"}, { isChecked = S.espResources })
                    Iris.Checkbox({"Box"}, { isChecked = S.espResBox })
                    Iris.Checkbox({"Name"}, { isChecked = S.espResName })
                    Iris.Checkbox({"Distance"}, { isChecked = S.espResDistance })
                    Iris.Checkbox({"Highlight"}, { isChecked = S.espResHighlight })
                    Iris.SliderNum({"HL Fill Transparency", 0.01, 0, 1}, { number = S.espResHighlightFillTransparency })
                    Iris.SliderNum({"HL Outline Transparency", 0.01, 0, 1}, { number = S.espResHighlightOutlineTransparency })
                    Iris.InputColor3({"Trees Color"}, { color = S.espResColorTrees })
                    Iris.InputColor3({"StoneRock Color"}, { color = S.espResColorStone })
                    Iris.InputColor3({"MetalOre Color"}, { color = S.espResColorMetal })
                    Iris.InputColor3({"SulfurOre Color"}, { color = S.espResColorSulfur })
                    Iris.InputColor3({"HQOre Color"}, { color = S.espResColorHQ })
                    Iris.InputColor3({"HQMore Color"}, { color = S.espResColorHQMore })
                    Iris.InputColor3({"Other Color"}, { color = S.espResColorOther })
                    Iris.SliderNum({"Max Distance", 10, 10, 1000}, { number = S.espResMaxDistance })
                end
                Iris.End()

                Iris.Tree({"Manage Team"})
                do
                    local inputName = Iris.InputText({"Player Name"}, { text = Iris.State("") })
                    if Iris.Button({"Add to Team"}).clicked() then
                        local n = inputName.text:get()
                        local list = table.clone(S.teamPlayers:get())
                        table.insert(list, n)
                        S.teamPlayers:set(list)
                    end
                    if Iris.Button({"Clear Team"}).clicked() then S.teamPlayers:set({}) end
                    Iris.Text({"Current Teammates:"})
                    for _, n in ipairs(S.teamPlayers:get()) do Iris.Text({"- " .. n}) end
                end
                Iris.End()

                local cE = espColorPicker.color:get()
                local cS = sleeperColorPicker.color:get()
                local cT = teamColorPicker.color:get()
                if espPlayers.checked() or espPlayers.unchecked() or S.espColor:get() ~= cE or S.sleeperColor:get() ~= cS or S.teamColor:get() ~= cT then
                    S.espColor:set(cE) S.sleeperColor:set(cS) S.teamColor:set(cT) updateESP()
                end
            end
            Iris.End()

            Iris.CollapsingHeader({"Misc"})
            do
                Iris.Checkbox({"Zoom"}, { isChecked = S.zoomEnabled })
                Iris.InputText({"Zoom Key"}, { text = S.zoomKey })
                Iris.SliderNum({"Zoom Amount", 1, 10, 120}, { number = S.zoomAmount })

                Iris.Checkbox({"Jump Limiter"}, { isChecked = S.disableJumpLimiter })

                Iris.Tree({"Auto Farm Resource"})
                do
                    Iris.Checkbox({"Enable"}, { isChecked = S.autoFarm })
                    Iris.SliderNum({"Max Distance", 1, 1, 100}, { number = S.autoFarmDistance })
                    Iris.SliderNum({"Swing Delay (s)", 0.05, 0.05, 2}, { number = S.autoFarmDelay })
                    Iris.Checkbox({"Show Target"}, { isChecked = S.autoFarmShowTarget })
                end
                Iris.End()

                Iris.Tree({"Long Neck"})
                do
                    Iris.Checkbox({"Enable"}, { isChecked = S.longNeck })
                    Iris.SliderNum({"Height", 1, 1, 50}, { number = S.longNeckHeight })
                end
                Iris.End()

                Iris.Tree({"Fly"})
                do
                    Iris.Checkbox({"Enable"}, { isChecked = S.flyEnabled })
                    Iris.InputText({"Key"}, { text = S.flyKey })
                    Iris.SliderNum({"Speed", 1, 5, 500}, { number = S.flySpeed })
                    Iris.Text({"WASD: move | Space: up | Ctrl/Shift: down"})
                end
                Iris.End()

                Iris.Tree({"Noclip"})
                do
                    Iris.Checkbox({"Enable"}, { isChecked = S.noclipEnabled })
                    Iris.InputText({"Key"}, { text = S.noclipKey })
                    Iris.Text({"Walk through walls"})
                end
                Iris.End()
            end
            Iris.End()

            Iris.CollapsingHeader({"Config"})
            do
                Iris.InputText({"Config Name"}, { text = S.configName })
                Iris.SameLine()
                if Iris.Button({"Save"}).clicked() then saveConfig(S.configName:get()) end
                if Iris.Button({"Load"}).clicked() then loadConfig(S.configName:get()) end
                if Iris.Button({"Delete"}).clicked() then deleteConfig(S.configName:get()) end
                Iris.End()
                Iris.ComboArray({"Available Configs"}, { index = S.selectedConfig }, S.configList:get())
            end
            Iris.End()

            Iris.CollapsingHeader({"Settings"})
            do
                local ts = Iris.ComboArray({"Theme"}, { index = S.theme }, { "Black", "White", "Purple", "Blue", "Red" })
                if ts.closed() then
                    local sel = S.theme:get()
                    if sel and Themes[sel] then Iris.UpdateGlobalConfig(Themes[sel]) end
                end
                Iris.ComboArray({"Cursor Style"}, { index = S.cursorStyle }, { "Crosshair", "Dot" })
                Iris.InputColor3({"Cursor Color"}, { color = S.cursorColor })
                Iris.SliderNum({"Cursor Size", 1, 1, 20}, { number = S.cursorSize })
                Iris.InputText({"Toggle Key"}, { text = S.toggleKey })
                Iris.Checkbox({"Show Watermark"}, { isChecked = S.watermarkVisible })
                Iris.Separator()
                if Iris.Button({"Apply Toggle Key"}).clicked() then
                    if getgenv().BismuthKeyConnection then getgenv().BismuthKeyConnection:Disconnect() end
                    local nk = S.toggleKey:get()
                    getgenv().BismuthKeyConnection = UserInputService.InputBegan:Connect(function(input, p)
                        if not p and getInputKey(input, nk) then S.guiVisible:set(not S.guiVisible:get()) end
                    end)
                end
                Iris.Separator()
                if Iris.Button({"Unload GUI"}).clicked() then
                    S.guiVisible:set(false) S.watermarkVisible:set(false)
                    task.defer(unloadGui)
                end
            end
            Iris.End()
        end
        Iris.End()
    end

    if S.watermarkVisible:get() then
        Iris.Window({"Bismuth | Overlay"}, { size = Iris.State(Vector2.new(340, 760)), position = Iris.State(Vector2.new(20, 20)) })
        do
            Iris.Text({"--- Status ---"})
            Iris.PushConfig({ TextColor = FireRemote and Color3.fromRGB(0,255,0) or Color3.fromRGB(255,50,50) })
            Iris.Text({"Fire Remote: " .. (FireRemote and "OK" or "MISSING")})
            Iris.PopConfig()
            Iris.PushConfig({ TextColor = HitRemote and Color3.fromRGB(0,255,0) or Color3.fromRGB(255,50,50) })
            Iris.Text({"Hit Remote: " .. (HitRemote and "OK" or "MISSING")})
            Iris.PopConfig()
            local ping = getPingSeconds() * 1000
            Iris.Text({string.format("Ping: %.0fms (one-way %.0fms)", ping, ping * 0.5)})

            Iris.Separator()
            Iris.Text({"--- Ballistics ---"})
            Iris.Text({"Bullet Speed: " .. tostring(BULLET_SPEED) .. " studs/s"})
            Iris.Text({"Gravity: " .. tostring(GRAVITY)})
            Iris.Text({"Gravity Comp: " .. (USE_GRAVITY_COMP and "ON" or "OFF")})

            Iris.Separator()
            Iris.Text({"--- Aimbot ---"})
            Iris.PushConfig({ TextColor = S.aimbot:get() and Color3.fromRGB(0,255,0) or Color3.fromRGB(255,50,50) })
            Iris.Text({"Enabled [" .. S.aimbotKey:get() .. "]: " .. (S.aimbot:get() and "ON" or "OFF")})
            Iris.PopConfig()
            Iris.Text({"  Mode: " .. S.aimbotMode:get() .. " | Part: " .. S.aimPart:get()})
            Iris.Text({"  FOV: " .. tostring(S.fovAim:get()) .. " | Max Dist: " .. tostring(S.aimbotMaxDistance:get())})
            Iris.Text({"  Smoothness: " .. string.format("%.3f", S.aimbotSmoothness:get())})
            Iris.Text({"  Prediction: " .. S.aimbotPrediction:get() .. (S.aimbotPrediction:get() == "manual" and (" | Time: " .. tostring(S.aimbotPredictionTime:get()) .. "s") or "")})
            Iris.Text({"  Team Check: " .. (S.teamCheck:get() and "ON" or "OFF") .. " | Wall Check: " .. (S.wallCheck:get() and "ON" or "OFF")})

            Iris.Separator()
            Iris.Text({"--- Silent Aim ---"})
            Iris.PushConfig({ TextColor = S.silentAim:get() and Color3.fromRGB(0,255,0) or Color3.fromRGB(255,50,50) })
            Iris.Text({"Enabled [" .. S.silentAimKey:get() .. "]: " .. (S.silentAim:get() and "ON" or "OFF")})
            Iris.PopConfig()
            Iris.Text({"  Mode: " .. S.silentAimMode:get() .. " | Part: " .. S.silentAimPart:get()})
            Iris.Text({"  FOV: " .. tostring(S.silentAimFov:get()) .. " | Max Dist: " .. tostring(S.silentAimMaxDistance:get())})
            Iris.Text({"  Auto Fire: " .. (S.silentAimAutoFire:get() and "ON" or "OFF") .. " | Rate: " .. tostring(S.silentAimFireRate:get()) .. " shots/s"})
            Iris.Text({"  Seed: " .. tostring(S.silentAimSeed:get())})
            Iris.Text({"  Prediction: " .. S.silentAimPrediction:get() .. (S.silentAimPrediction:get() == "manual" and (" | Time: " .. tostring(S.silentAimPredictionTime:get()) .. "s") or "")})
            Iris.Text({"  Team Check: " .. (S.silentAimTeamCheck:get() and "ON" or "OFF") .. " | Wall Check: " .. (S.silentAimWallCheck:get() and "ON" or "OFF")})

            Iris.Separator()
            Iris.Text({"--- Trigger Bot ---"})
            Iris.PushConfig({ TextColor = S.triggerBot:get() and Color3.fromRGB(0,255,0) or Color3.fromRGB(255,50,50) })
            Iris.Text({"Enabled [" .. S.triggerBotKey:get() .. "]: " .. (S.triggerBot:get() and "ON" or "OFF")})
            Iris.PopConfig()
            Iris.Text({"  Part: " .. S.triggerBotPart:get() .. " | FOV: " .. tostring(S.triggerBotFov:get())})
            Iris.Text({"  Delay: " .. tostring(S.triggerBotDelay:get()) .. "ms | Seed: " .. tostring(S.triggerBotSeed:get())})
            Iris.Text({"  Prediction: " .. S.triggerBotPrediction:get()})
            Iris.Text({"  Team Check: " .. (S.triggerBotTeamCheck:get() and "ON" or "OFF") .. " | Wall Check: " .. (S.triggerBotWallCheck:get() and "ON" or "OFF")})

            Iris.Separator()
            Iris.Text({"--- Ray Visualizer ---"})
            Iris.PushConfig({ TextColor = S.showRay:get() and Color3.fromRGB(0,255,0) or Color3.fromRGB(255,50,50) })
            Iris.Text({"Show Ray: " .. (S.showRay:get() and "ON" or "OFF")})
            Iris.PopConfig()
            Iris.Text({"  Duration: " .. tostring(S.rayLength:get()) .. "s"})
            Iris.Text({"  Color: " .. tostring(S.rayColor:get())})

            Iris.Separator()
            Iris.Text({"--- Auto Farm ---"})
            Iris.PushConfig({ TextColor = S.autoFarm:get() and Color3.fromRGB(0,255,0) or Color3.fromRGB(255,50,50) })
            Iris.Text({"Enabled: " .. (S.autoFarm:get() and "ON" or "OFF")})
            Iris.PopConfig()
            Iris.Text({"  Max Dist: " .. tostring(S.autoFarmDistance:get())})
            Iris.Text({"  Delay: " .. string.format("%.2fs", S.autoFarmDelay:get())})
            Iris.PushConfig({ TextColor = SwingRemote and Color3.fromRGB(0,255,0) or Color3.fromRGB(255,50,50) })
            Iris.Text({"Swing Remote: " .. (SwingRemote and "OK" or "MISSING")})
            Iris.PopConfig()

            Iris.Separator()
            Iris.Text({"--- Resource ESP ---"})
            Iris.PushConfig({ TextColor = S.espResources:get() and Color3.fromRGB(0,255,0) or Color3.fromRGB(255,50,50) })
            Iris.Text({"Enabled: " .. (S.espResources:get() and "ON" or "OFF")})
            Iris.PopConfig()
            Iris.Text({"  Box: " .. (S.espResBox:get() and "ON" or "OFF") .. " | Name: " .. (S.espResName:get() and "ON" or "OFF") .. " | Dist: " .. (S.espResDistance:get() and "ON" or "OFF")})
            Iris.Text({"  Highlight: " .. (S.espResHighlight:get() and "ON" or "OFF")})
            Iris.Text({"  Max Dist: " .. tostring(S.espResMaxDistance:get())})

            Iris.Separator()
            Iris.Text({"--- ESP ---"})
            Iris.PushConfig({ TextColor = S.espPlayers:get() and Color3.fromRGB(0,255,0) or Color3.fromRGB(255,50,50) })
            Iris.Text({"Players ESP: " .. (S.espPlayers:get() and "ON" or "OFF")})
            Iris.PopConfig()
            Iris.Text({"  Box: " .. (S.espBox:get() and "ON" or "OFF") .. " | Skel: " .. (S.espSkeleton:get() and "ON" or "OFF")})
            Iris.Text({"  Tracers: " .. (S.espTracers:get() and "ON" or "OFF") .. " | Origin: " .. S.espTracerOrigin:get()})
            Iris.Text({"  Name: " .. (S.espName:get() and "ON" or "OFF") .. " | Hp: " .. (S.espHealth:get() and "ON" or "OFF") .. " | Dist: " .. (S.espDistance:get() and "ON" or "OFF")})
            Iris.Text({"  Team Count: " .. tostring(#S.teamPlayers:get())})

            Iris.Separator()
            Iris.Text({"--- Lighting & Camera ---"})
            Iris.PushConfig({ TextColor = S.fullbright:get() and Color3.fromRGB(0,255,0) or Color3.fromRGB(255,50,50) })
            Iris.Text({"Fullbright: " .. (S.fullbright:get() and "ON" or "OFF")})
            Iris.PopConfig()
            Iris.PushConfig({ TextColor = S.noFog:get() and Color3.fromRGB(0,255,0) or Color3.fromRGB(255,50,50) })
            Iris.Text({"No Fog: " .. (S.noFog:get() and "ON" or "OFF")})
            Iris.PopConfig()
            Iris.PushConfig({ TextColor = S.fovEnabled:get() and Color3.fromRGB(0,255,0) or Color3.fromRGB(255,50,50) })
            Iris.Text({"FOV Changer: " .. (S.fovEnabled:get() and ("ON (" .. tostring(S.fovValue:get()) .. ")") or "OFF")})
            Iris.PopConfig()
            Iris.PushConfig({ TextColor = S.zoomEnabled:get() and Color3.fromRGB(0,255,0) or Color3.fromRGB(255,50,50) })
            Iris.Text({"Zoom [" .. S.zoomKey:get() .. "]: " .. (S.zoomEnabled:get() and ("ON (" .. tostring(S.zoomAmount:get()) .. ")") or "OFF")})
            Iris.PopConfig()
            Iris.PushConfig({ TextColor = S.longNeck:get() and Color3.fromRGB(0,255,0) or Color3.fromRGB(255,50,50) })
            Iris.Text({"Long Neck: " .. (S.longNeck:get() and ("ON (" .. tostring(S.longNeckHeight:get()) .. ")") or "OFF")})
            Iris.PopConfig()
            Iris.PushConfig({ TextColor = S.disableJumpLimiter:get() and Color3.fromRGB(0,255,0) or Color3.fromRGB(255,50,50) })
            Iris.Text({"Jump Limiter: " .. (S.disableJumpLimiter:get() and "OFF" or "ACTIVE")})
            Iris.PopConfig()

            Iris.Separator()
            Iris.Text({"--- Movement ---"})
            local flyPerm = S.flyEnabled:get()
            local flyOn = flyPerm and S.flyActive:get()
            local flyCol = flyOn and Color3.fromRGB(0,255,0) or (flyPerm and Color3.fromRGB(255,255,0) or Color3.fromRGB(255,50,50))
            Iris.PushConfig({ TextColor = flyCol })
            Iris.Text({"Fly [" .. S.flyKey:get() .. "]: " .. (flyOn and ("ON (" .. tostring(S.flySpeed:get()) .. ")") or (flyPerm and "READY" or "OFF"))})
            Iris.PopConfig()

            local ncPerm = S.noclipEnabled:get()
            local ncOn = ncPerm and S.noclipActive:get()
            local ncCol = ncOn and Color3.fromRGB(0,255,0) or (ncPerm and Color3.fromRGB(255,255,0) or Color3.fromRGB(255,50,50))
            Iris.PushConfig({ TextColor = ncCol })
            Iris.Text({"Noclip [" .. S.noclipKey:get() .. "]: " .. (ncOn and "ON" or (ncPerm and "READY" or "OFF"))})
            Iris.PopConfig()

            Iris.Separator()
            Iris.Text({"--- Settings ---"})
            Iris.Text({"Theme: " .. S.theme:get()})
            Iris.Text({"Cursor: " .. S.cursorStyle:get() .. " | Size: " .. tostring(S.cursorSize:get())})
            Iris.Text({"Toggle Key: " .. S.toggleKey:get()})
            Iris.Text({"Config: " .. S.configName:get()})
            Iris.Text({"UI Visible: " .. (S.guiVisible:get() and "ON" or "OFF")})
        end
        Iris.End()
    end
end

Iris:Connect(launch)
