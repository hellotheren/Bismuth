if getgenv().BismuthLoaded or getgenv().BismuthGuiUnloaded then
    if type(getgenv().BismuthUnload) == "function" then
        pcall(getgenv().BismuthUnload)
    end
    getgenv().BismuthLoaded = false
    getgenv().BismuthGuiUnloaded = false
    getgenv().BismuthUnload = nil
    pcall(function()
        local rs = game:GetService("RunService")
        rs:UnbindFromRenderStep("BismuthAimbot")
        rs:UnbindFromRenderStep("Freecam")
        local cas = game:GetService("ContextActionService")
        pcall(function() cas:UnbindAction("FreecamKeyboard") end)
        pcall(function() cas:UnbindAction("FreecamMousePan") end)
        for _, obj in ipairs(game:GetService("CoreGui"):GetChildren()) do
            if obj:IsA("ScreenGui") and type(obj.Name) == "string" and obj.Name:lower():find("iris") then
                obj:Destroy()
            end
        end
    end)
end
getgenv().BismuthLoaded = true
getgenv().BismuthGuiUnloaded = false

local Players = game:GetService("Players")
local Lighting = game:GetService("Lighting")
local HttpService = game:GetService("HttpService")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local SoundService = game:GetService("SoundService")

local Version = "2.0.3 Beta Private"
local HubName = "Bismuth"
local isMobile = UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled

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
    silentAimSound = Iris.State(true),
    silentAimSoundId = Iris.State("138656262630730"),
    silentAimSoundVolume = Iris.State(1),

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

    skyboxEnabled = Iris.State(false),
    skyboxPreset = Iris.State("Standard"),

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
    flyMode = Iris.State("Toggle"),

    noclipEnabled = Iris.State(false),
    noclipKey = Iris.State("N"),
    noclipActive = Iris.State(false),
    noclipMode = Iris.State("Toggle"),

    floorDropEnabled = Iris.State(false),
    floorDropKey = Iris.State("H"),
    floorDropMode = Iris.State("Hold"),

    disableJumpLimiter = Iris.State(false),
    disableFootsteps = Iris.State(false),
    disableAnimate = Iris.State(false),

    animLoaderId = Iris.State(""),
    animLoaderSpeed = Iris.State(1),
    animLoaderOverlay = Iris.State(false),

    cursorEnabled = Iris.State(not isMobile),
    cursorStyle = Iris.State("Crosshair"),
    cursorColor = Iris.State(Color3.fromRGB(255, 255, 255)),
    cursorSize = Iris.State(5),

    freecamEnabled = Iris.State(false),
    freecamKey = Iris.State("F"),
    freecamMode = Iris.State("Toggle"),
    freecamActive = Iris.State(false),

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
    espMaxDistance = Iris.State(500),
    espXray = Iris.State(false),
    espXrayKey = Iris.State("X"),
    espXrayDistance = Iris.State(1000),
    espXrayTransparency = Iris.State(0.5),
    espXrayFillTransparency = Iris.State(0.85),
    espXrayOutlineTransparency = Iris.State(0),
    espXrayMode = Iris.State("Hold"),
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
    espWeapon = Iris.State(false),
    espHealth = Iris.State(false),
    espDistance = Iris.State(false),

    fovEnabled = Iris.State(false),
    fovValue = Iris.State(80),

    zoomEnabled = Iris.State(false),
    zoomKey = Iris.State("Z"),
    zoomAmount = Iris.State(30),
    zoomMode = Iris.State("Hold"),

    espColor = Iris.State(Color3.fromRGB(255, 0, 0)),
    sleeperColor = Iris.State(Color3.fromRGB(0, 0, 255)),
    teamColor = Iris.State(Color3.fromRGB(0, 255, 0)),
    teamPlayers = Iris.State({}),
    teamNick = Iris.State(""),

    dropAllButton = Iris.State(false),
    dropInvButton = Iris.State(false),

    theme = Iris.State("Purple"),
    uiScale = Iris.State(1),
    toggleKey = Iris.State("RightShift"),
    guiVisible = Iris.State(true),
    watermarkVisible = Iris.State(false),

    configName = Iris.State("default"),
    renameName = Iris.State(""),
    configList = Iris.State({}),
    selectedConfig = Iris.State(""),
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
local raycastFilter = {}

-- XRAY
local xrayHeld, xrayToggled = false, false
local xrayState = { active = false, parts = {}, conn = nil, lastReapply = 0 }

local function isCharacterPart(v)
    local p = v.Parent
    if not p then return false end
    if p:FindFirstChildWhichIsA("Humanoid") then return true end
    local pp = p.Parent
    if pp and pp:FindFirstChildWhichIsA("Humanoid") then return true end
    return false
end

local function hasAncestorWithHighlight(v)
    local cur = v.Parent
    for _ = 1, 4 do
        if not cur or cur == Workspace then break end
        if cur:IsA("Model") then
            if cur:FindFirstChild("BismuthResHL") or cur:FindFirstChild("BismuthFarmHL") or cur:FindFirstChild("ESP") then
                return true
            end
        end
        cur = cur.Parent
    end
    return false
end

local function applyXrayToPart(v, amount)
    if not v or not v.Parent then return end
    if not v:IsA("BasePart") then return end
    if isCharacterPart(v) then return end
    if hasAncestorWithHighlight(v) then return end
    v.LocalTransparencyModifier = amount
    xrayState.parts[v] = true
end

local function enableXrayModifier()
    if xrayState.active then return end
    xrayState.active = true
    local amount = S.espXrayTransparency:get()
    for _, v in ipairs(Workspace:GetDescendants()) do applyXrayToPart(v, amount) end
    xrayState.conn = Workspace.DescendantAdded:Connect(function(v)
        if xrayState.active then applyXrayToPart(v, S.espXrayTransparency:get()) end
    end)
end

local function disableXrayModifier()
    if not xrayState.active then return end
    xrayState.active = false
    if xrayState.conn then xrayState.conn:Disconnect() xrayState.conn = nil end
    for v in pairs(xrayState.parts) do
        if v then pcall(function() v.LocalTransparencyModifier = 0 end) end
    end
    table.clear(xrayState.parts)
    xrayState.lastReapply = 0
end

-- SOUND
local shotSound = nil
local shotSoundCachedId = nil

local function playSilentAimSound()
    if not S.silentAimSound:get() then return end
    local raw = tostring(S.silentAimSoundId:get() or "")
    raw = raw:gsub("rbxassetid://", ""):gsub("%s+", "")
    if not tonumber(raw) then return end
    local fullId = "rbxassetid://" .. raw
    if not shotSound then
        shotSound = Instance.new("Sound")
        shotSound.Parent = SoundService
    end
    if shotSoundCachedId ~= fullId then
        shotSound.SoundId = fullId
        shotSoundCachedId = fullId
    end
    shotSound.Volume = S.silentAimSoundVolume:get()
    shotSound.TimePosition = 0
    shotSound:Play()
end

-- REMOTES
local FireRemote, HitRemote = nil, nil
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

local SwingRemote = nil
local GatheringRemotes = ReplicatedStorage:FindFirstChild("GatheringRemotes")
if GatheringRemotes then SwingRemote = GatheringRemotes:FindFirstChild("Swing") end

local BowFire, BowNock = nil, nil
local BowRemotes = ReplicatedStorage:FindFirstChild("BowRemotes")
if BowRemotes then
    BowFire = BowRemotes:FindFirstChild("Fire")
    BowNock = BowRemotes:FindFirstChild("Nock")
end

local DoubleBarrelFire, DoubleBarrelHit = nil, nil
local DoubleBarrelRemotes = ReplicatedStorage:FindFirstChild("DoubleBarrelRemotes")
if DoubleBarrelRemotes then
    DoubleBarrelFire = DoubleBarrelRemotes:FindFirstChild("Fire")
    DoubleBarrelHit = DoubleBarrelRemotes:FindFirstChild("Hit")
end

local InventoryAction = nil
local InventoryRemotes = ReplicatedStorage:FindFirstChild("InventoryRemotes")
if InventoryRemotes then
    InventoryAction = InventoryRemotes:FindFirstChild("Action")
end

-- SEED / BALLISTICS
local internalSilentSeed = 0
local internalTriggerSeed = 0

local function getSeed(inputValue, isTrigger)
    local manualNum = tonumber(inputValue)
    if manualNum and tostring(inputValue) ~= "auto" then return math.floor(manualNum) end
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

local BULLET_SPEED = 100000
local cachedPing = 0.05
local lastPingUpdate = 0

local function getPingSeconds()
    local now = os.clock()
    if now - lastPingUpdate < 0.5 then return cachedPing end
    lastPingUpdate = now
    local ok, ping = pcall(function()
        if LocalPlayer.GetNetworkPing then return LocalPlayer:GetNetworkPing() end
        return 0
    end)
    if ok and type(ping) == "number" and ping == ping then cachedPing = ping * 0.5 end
    return cachedPing
end

local function getPredictTime(mode, manualValue, part, origin)
    if mode == "manual" then return tonumber(manualValue) or 0 end
    local distance = (part and origin) and (part.Position - origin).Magnitude or 0
    return getPingSeconds() + distance / BULLET_SPEED
end

local function getPredicted(part, origin, mode, manualValue)
    if not part then return nil end
    local t = getPredictTime(mode, manualValue, part, origin)
    local v = part.AssemblyLinearVelocity
    if v.Magnitude < 0.1 then return part.Position end
    return part.Position + v * t
end

-- BOW BALLISTICS
local BOW_SPEED = 100
local BOW_GRAVITY = -5--196.2

local function getBowPredictTime(part, origin, mode, manualValue)
    if mode == "manual" then return tonumber(manualValue) or 0.35 end
    local distance = (part and origin) and (part.Position - origin).Magnitude or 0
    return getPingSeconds() + distance / BOW_SPEED
end

local function getBowPredicted(part, origin, mode, manualValue, useGravity)
    if not part then return nil end
    local t = getBowPredictTime(part, origin, mode, manualValue)
    local v = part.AssemblyLinearVelocity
    local pos = part.Position
    if v.Magnitude >= 0.1 then pos = pos + v * t end
    if useGravity then pos = pos - Vector3.new(0, 0.5 * BOW_GRAVITY * t * t, 0) end
    return pos
end

local bowRayFolder = Instance.new("Folder")
bowRayFolder.Name = "BismuthBowRays"
bowRayFolder.Parent = Workspace

local function drawBowArrowVisual(origin, direction, length)
    if not S.showRay:get() then return end
    local endPos = origin + direction.Unit * math.min(length, 400)
    local part = Instance.new("Part")
    part.Name = "BismuthArrow"
    part.Anchored = true
    part.CanCollide = false
    part.CanQuery = false
    part.CanTouch = false
    part.CastShadow = false
    part.Material = Enum.Material.Neon
    part.Color = S.rayColor:get()
    part.Transparency = 0.25
    part.Size = Vector3.new(0.12, 0.12, (endPos - origin).Magnitude)
    part.CFrame = CFrame.lookAt(origin, endPos) * CFrame.new(0, 0, -part.Size.Z / 2)
    part.Parent = bowRayFolder
    local light = Instance.new("PointLight")
    light.Color = S.rayColor:get()
    light.Brightness = 2
    light.Range = 10
    light.Shadows = false
    light.Parent = part
    task.delay(S.rayLength:get(), function()
        if part and part.Parent then
            local tw = TweenService:Create(part, TweenInfo.new(0.3), { Transparency = 1 })
            tw:Play()
            task.delay(0.3, function() if part and part.Parent then part:Destroy() end end)
        end
    end)
end

local function sendBowFire(origin, direction)
    if not BowFire then return false end
    local dir = direction.Unit
    local serverTime = Workspace:GetServerTimeNow()
    local claim = { o = origin, t = serverTime }
    pcall(function() BowFire:FireServer(dir, 1, 0, claim) end)
    drawBowArrowVisual(origin, dir, 300)
    return true
end

local function sendDoubleBarrelFire(origin, direction, targetPart, hitPos, seedValue)
    if not DoubleBarrelFire then return false end
    local dir = direction.Unit
    local serverTime = Workspace:GetServerTimeNow()
    local seed = getSeed(seedValue, false)
    local claim = { id = 1, t = serverTime, seed = seed }
    pcall(function() DoubleBarrelFire:FireServer(origin, dir, true, claim) end)
    drawShotRay(origin, dir, 300)
    playSilentAimSound()
    if DoubleBarrelHit and targetPart and hitPos then
        local now = Workspace:GetServerTimeNow()
        local pellets = {
            { 2, targetPart, hitPos, now },
            { 5, targetPart, hitPos, now + 0.004 },
            { 7, targetPart, hitPos, now + 0.005 },
            { 10, targetPart, hitPos, now + 0.007 },
            { 12, targetPart, hitPos, now + 0.008 },
        }
        pcall(function() DoubleBarrelHit:FireServer(2, pellets) end)
    end
    return true
end

-- RESOURCE CLASSIFICATION
local HIT_KEYWORDS = { "WeakSpot", "ChopMark", "Glint", "Canvas", "Hit", "Node", "Core", "Rubble", "Ore", "Vein", "Spot", "Mark" }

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
    return model.PrimaryPart or model:FindFirstChildWhichIsA("BasePart", true)
end

local resourceCache = {}
local lastResourceScan = 0
local RESOURCE_SCAN_INTERVAL = 2
local RESOURCE_FOLDERS = {"Trees", "Rocks", "Ores", "HQOres", "MetalOres", "SulfurOres", "StoneRocks", "WorldLoot"}

local function refreshResourceCache()
    local now = os.clock()
    if now - lastResourceScan < RESOURCE_SCAN_INTERVAL then return end
    lastResourceScan = now
    table.clear(resourceCache)
    local function addModel(model)
        if not model or not model.Parent then return end
        local hit = getResourceHitPart(model)
        if hit and hit.Parent then
            table.insert(resourceCache, { model = model, hit = hit, kind = classifyResource(model) })
        end
    end
    for _, fname in ipairs(RESOURCE_FOLDERS) do
        local folder = Workspace:FindFirstChild(fname)
        if folder then
            for _, child in pairs(folder:GetChildren()) do
                if child:IsA("Model") then addModel(child)
                elseif child:IsA("BasePart") then table.insert(resourceCache, { model = child, hit = child, kind = "other" })
                end
            end
        end
    end
    for _, child in pairs(Workspace:GetChildren()) do
        if child:IsA("Model") and (child:FindFirstChild("WeakSpot", true) or child:FindFirstChild("ChopMark", true) or child:FindFirstChild("Glint", true)) then
            addModel(child)
        end
    end
end

-- AUTO FARM
local autoFarmTarget = nil
local autoFarmLastSwing = 0
local farmHLModel = nil

local function findNearestResource(maxDist)
    local char = LocalPlayer.Character
    local root = char and char:FindFirstChild("HumanoidRootPart")
    if not root then return nil end
    local origin = root.Position
    local bestModel, bestDist, bestSwingTarget, bestHitPos = nil, maxDist, nil, nil

    for _, fname in ipairs(RESOURCE_FOLDERS) do
        local folder = Workspace:FindFirstChild(fname)
        if folder then
            for _, child in pairs(folder:GetChildren()) do
                local model, swingTarget, hitPos
                if child:IsA("Model") then
                    model = child
                    local trunk = child:FindFirstChild("Trunk")
                    if trunk and trunk:IsA("BasePart") then
                        swingTarget = trunk
                        local p = trunk.Position
                        local chop = child:FindFirstChild("ChopMark")
                        if chop then
                            local canvas = chop:FindFirstChild("Canvas") or chop:FindFirstChildWhichIsA("BasePart")
                            if canvas and canvas:IsA("BasePart") then p = canvas.Position end
                        end
                        hitPos = p
                    else
                        local hit = getResourceHitPart(child)
                        if hit and hit:IsA("BasePart") then
                            swingTarget = hit
                            hitPos = hit.Position
                        end
                    end
                elseif child:IsA("BasePart") then
                    model = child
                    swingTarget = child
                    hitPos = child.Position
                end

                if model and swingTarget and hitPos then
                    local d = (hitPos - origin).Magnitude
                    if d < bestDist then
                        bestDist = d
                        bestModel = model
                        bestSwingTarget = swingTarget
                        bestHitPos = hitPos
                    end
                end
            end
        end
    end

    return bestModel, bestSwingTarget, bestHitPos, bestDist
end

local function showFarmTarget(model)
    if not S.autoFarmShowTarget:get() or not model then return end
    if not model:IsA("Model") then return end
    local hl = model:FindFirstChild("BismuthFarmHL")
    if not hl then
        hl = Instance.new("Highlight")
        hl.Name = "BismuthFarmHL"
        hl.Adornee = model
        hl.FillColor = Color3.fromRGB(0, 255, 0)
        hl.OutlineColor = Color3.fromRGB(0, 255, 0)
        hl.FillTransparency = 0.7
        hl.OutlineTransparency = 0
        hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
        hl.Parent = model
    end
    hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
    farmHLModel = model
end

local function clearFarmHighlights()
    if farmHLModel then
        local h = farmHLModel:FindFirstChild("BismuthFarmHL")
        if h then h:Destroy() end
        farmHLModel = nil
    end
end

local resHighlighted = {}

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
    hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
    resHighlighted[model] = true
    return hl
end

local function removeResHighlight(model)
    if model and model.Parent then
        local hl = model:FindFirstChild("BismuthResHL")
        if hl then hl:Destroy() end
    end
    resHighlighted[model] = nil
end

local function clearAllResHighlights()
    for model in pairs(resHighlighted) do
        if model and model.Parent then
            local h = model:FindFirstChild("BismuthResHL")
            if h then h:Destroy() end
        end
    end
    table.clear(resHighlighted)
end

-- ANIMATE HANDLER --

local function anim2track(asset_id)
    local objs = game:GetObjects(asset_id)
    for i = 1, #objs do
        if objs[i]:IsA("Animation") then
            return objs[i].AnimationId
        end
    end
    return asset_id
end

local currentCustomAnim = nil

local function stopCustomAnimation()
    if currentCustomAnim then
        pcall(function() currentCustomAnim:Stop() end)
        currentCustomAnim = nil
    end
end

local function loadCustomAnimation()
    local raw = S.animLoaderId:get()
    if not raw or raw == "" then return end

    local character = LocalPlayer.Character
    if not character then return end
    local humanoid = character:FindFirstChildOfClass("Humanoid")
        or character:FindFirstChildOfClass("AnimationController")
    if not humanoid then return end

    local animid = tostring(raw)
    if not animid:find("rbxassetid://") then
        animid = "rbxassetid://" .. animid
    end

    local ok, resolved = pcall(anim2track, animid)
    if ok and resolved then animid = resolved end

    local overlay = S.animLoaderOverlay:get()
    local speed = tonumber(S.animLoaderSpeed:get()) or 1

    local animator = humanoid:FindFirstChildWhichIsA("Animator") or humanoid

    if not overlay then
        for _, track in ipairs(animator:GetPlayingAnimationTracks()) do
            pcall(function() track:Stop() end)
        end
    end

    stopCustomAnimation()

    local animation = Instance.new("Animation")
    animation.AnimationId = animid

    local anim
    local loadOk, loadErr = pcall(function()
        anim = animator:LoadAnimation(animation)
    end)
    if not loadOk or not anim then return end

    anim.Priority = overlay and Enum.AnimationPriority.Action or Enum.AnimationPriority.Movement
    anim:Play()
    if speed then anim:AdjustSpeed(speed) end
    currentCustomAnim = anim
end

-- MISC UPDATERS
local function updateLongNeck()
    local char = LocalPlayer.Character
    if not char then return end
    local head = char:FindFirstChild("Head")
    local humanoid = char:FindFirstChildOfClass("Humanoid")
    local neck = (head and head:FindFirstChild("Neck")) or (humanoid and humanoid:FindFirstChild("Neck"))
    if not neck or not neck:IsA("Motor6D") then return end
    if S.longNeck:get() then
        neck.Transform = CFrame.new(0, S.longNeckHeight:get(), 0)
    else
        neck.Transform = CFrame.new(0, 0, 0)
    end
end

local function updateAnimate()
    local char = LocalPlayer.Character
    if not char then return end
    local animate = char:FindFirstChild("Animate")
    if animate and animate:IsA("LocalScript") then animate.Disabled = S.disableAnimate:get() end
end

local function updateJumpLimiter()
    local char = LocalPlayer.Character
    if not char then return end
    local limiter = char:FindFirstChild("JumpLimiter")
    if limiter and limiter:IsA("LocalScript") then limiter.Disabled = S.disableJumpLimiter:get() end
end

local function updateFootsteps()
    local char = LocalPlayer.Character
    if not char then return end
    local foot = char:FindFirstChild("Footsteps")
    if foot and foot:IsA("LocalScript") then foot.Disabled = S.disableFootsteps:get() end
end

-- FLY / NOCLIP
local flyState = { conn = nil, bv = nil, bg = nil, root = nil, hum = nil, savedCF = nil, savedVel = nil, noclipConns = {}, noclipActive = false }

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
    if UserInputService:IsKeyDown(k.LeftControl) or UserInputService:IsKeyDown(k.LeftShift) then dir += Vector3.new(0, -1, 0) end
    if dir.Magnitude > 0 then dir = dir.Unit end
    return dir
end

local function enableFlyInternal()
    if flyState.conn then return end
    local char = LocalPlayer.Character
    local root = char and char:FindFirstChild("HumanoidRootPart")
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    if not root or not hum then return end
    flyState.root = root flyState.hum = hum
    hum.PlatformStand = true
    local bv = Instance.new("BodyVelocity")
    bv.MaxForce = Vector3.new(1e5, 1e5, 1e5) bv.Velocity = Vector3.zero bv.Parent = root
    flyState.bv = bv
    local bg = Instance.new("BodyGyro")
    bg.MaxTorque = Vector3.new(1e5, 1e5, 1e5) bg.P = 1e5 bg.Parent = root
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
    flyState.root, flyState.hum = nil, nil
end

local function enableNoclipInternal()
    if flyState.noclipActive then return end
    flyState.noclipActive = true
    table.insert(flyState.noclipConns, RunService.Stepped:Connect(function()
        local c = LocalPlayer.Character
        local r = c and c:FindFirstChild("HumanoidRootPart")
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
    for _, conn in ipairs(flyState.noclipConns) do pcall(function() conn:Disconnect() end) end
    flyState.noclipConns = {}
    flyState.savedCF = nil flyState.savedVel = nil flyState.noclipActive = false
end

-- FREECAM
local ContextActionService = game:GetService("ContextActionService")
local fcRunning = false
local cameraFov = 70
local cameraPos = Vector3.new()
local cameraRot = Vector2.new()

local Spring = {}
do
    Spring.__index = Spring
    function Spring.new(freq, pos)
        local self = setmetatable({}, Spring)
        self.f = freq
        self.p = pos
        self.v = pos * 0
        return self
    end
    function Spring:Update(dt, goal)
        local f = self.f * 2 * math.pi
        local p0 = self.p
        local v0 = self.v
        local offset = goal - p0
        local decay = math.exp(-f * dt)
        local p1 = goal + (v0 * dt - offset * (f * dt + 1)) * decay
        local v1 = (f * dt * (offset * f - v0) + v0) * decay
        self.p = p1
        self.v = v1
        return p1
    end
    function Spring:Reset(pos)
        self.p = pos
        self.v = pos * 0
    end
end

local velSpring = Spring.new(5, Vector3.new())
local panSpring = Spring.new(5, Vector2.new())

local fcInput = {
    keyboard = {
        W = 0, A = 0, S = 0, D = 0,
        E = 0, Q = 0, Up = 0, Down = 0, LeftShift = 0,
    },
    mouse = { Delta = Vector2.new() },
    NAV_KEYBOARD_SPEED = Vector3.new(1, 1, 1),
    PAN_MOUSE_SPEED = Vector2.new(1, 1) * (math.pi / 64),
    NAV_ADJ_SPEED = 0.75,
    NAV_SHIFT_MUL = 0.25,
    navSpeed = 1,
}

local INPUT_PRIORITY = Enum.ContextActionPriority.High.Value

local function fcVel(dt)
    fcInput.navSpeed = math.clamp(
        fcInput.navSpeed + dt * (fcInput.keyboard.Up - fcInput.keyboard.Down) * fcInput.NAV_ADJ_SPEED,
        0.01, 4
    )
    local k = fcInput.keyboard
    local kKeyboard = Vector3.new(
        k.D - k.A,
        k.E - k.Q,
        k.S - k.W
    ) * fcInput.NAV_KEYBOARD_SPEED
    local shift = UserInputService:IsKeyDown(Enum.KeyCode.LeftShift)
    return kKeyboard * (fcInput.navSpeed * (shift and fcInput.NAV_SHIFT_MUL or 1))
end

local function fcPan(dt)
    local kMouse = fcInput.mouse.Delta * fcInput.PAN_MOUSE_SPEED
    fcInput.mouse.Delta = Vector2.new()
    return kMouse
end

local function fcZero(t)
    for k, v in pairs(t) do t[k] = v * 0 end
end

local function fcKeypress(action, state, input)
    fcInput.keyboard[input.KeyCode.Name] = state == Enum.UserInputState.Begin and 1 or 0
    return Enum.ContextActionResult.Sink
end

local function fcMousePan(action, state, input)
    local delta = input.Delta
    fcInput.mouse.Delta = Vector2.new(-delta.y, -delta.x)
    return Enum.ContextActionResult.Sink
end

local function fcStartCapture()
    ContextActionService:BindActionAtPriority("FreecamKeyboard", fcKeypress, false, INPUT_PRIORITY,
        Enum.KeyCode.W, Enum.KeyCode.A, Enum.KeyCode.S, Enum.KeyCode.D,
        Enum.KeyCode.E, Enum.KeyCode.Q, Enum.KeyCode.Up, Enum.KeyCode.Down
    )
    ContextActionService:BindActionAtPriority("FreecamMousePan", fcMousePan, false, INPUT_PRIORITY, Enum.UserInputType.MouseMovement)
end

local function fcStopCapture()
    fcInput.navSpeed = 1
    fcZero(fcInput.keyboard)
    fcZero(fcInput.mouse)
    ContextActionService:UnbindAction("FreecamKeyboard")
    ContextActionService:UnbindAction("FreecamMousePan")
end

local function GetFocusDistance(cameraFrame)
    local znear = 0.1
    local viewport = Camera.ViewportSize
    local projy = 2 * math.tan(cameraFov / 2)
    local projx = viewport.x / viewport.y * projy
    local fx = cameraFrame.RightVector
    local fy = cameraFrame.UpVector
    local fz = cameraFrame.LookVector

    local minVect = Vector3.new()
    local minDist = 512

    local params = RaycastParams.new()
    params.FilterType = Enum.RaycastFilterType.Exclude
    params.FilterDescendantsInstances = { LocalPlayer.Character }

    for x = 0, 1, 0.5 do
        for y = 0, 1, 0.5 do
            local cx = (x - 0.5) * projx
            local cy = (y - 0.5) * projy
            local offset = fx * cx - fy * cy + fz
            local origin = cameraFrame.Position + offset * znear
            local result = Workspace:Raycast(origin, offset.Unit * minDist, params)
            local dist = result and (result.Position - origin).Magnitude or minDist
            if minDist > dist then
                minDist = dist
                minVect = offset.Unit
            end
        end
    end
    return fz:Dot(minVect) * minDist
end

local function StepFreecam(dt)
    local vel = velSpring:Update(dt, fcVel(dt))
    local pan = panSpring:Update(dt, fcPan(dt))

    local zoomFactor = math.sqrt(math.tan(math.rad(70 / 2)) / math.tan(math.rad(cameraFov / 2)))

    cameraRot = cameraRot + pan * Vector2.new(0.75, 1) * 8 * (dt / zoomFactor)
    cameraRot = Vector2.new(math.clamp(cameraRot.x, -math.rad(90), math.rad(90)), cameraRot.y % (2 * math.pi))

    local cameraCFrame = CFrame.new(cameraPos) * CFrame.fromOrientation(cameraRot.x, cameraRot.y, 0) * CFrame.new(vel * Vector3.new(1, 1, 1) * 64 * dt)
    cameraPos = cameraCFrame.Position

    Camera.CFrame = cameraCFrame
    Camera.Focus = cameraCFrame * CFrame.new(0, 0, -GetFocusDistance(cameraCFrame))
    Camera.FieldOfView = cameraFov
end

local FCPlayerState = {
    mouseBehavior = Enum.MouseBehavior.Default,
    mouseIconEnabled = true,
    cameraType = Enum.CameraType.Custom,
    cameraFocus = CFrame.new(),
    cameraCFrame = CFrame.new(),
    cameraFieldOfView = 70,
}

local function fcPushState()
    FCPlayerState.cameraFieldOfView = Camera.FieldOfView
    Camera.FieldOfView = 70

    FCPlayerState.cameraType = Camera.CameraType
    Camera.CameraType = Enum.CameraType.Custom

    FCPlayerState.cameraCFrame = Camera.CFrame
    FCPlayerState.cameraFocus = Camera.Focus

    FCPlayerState.mouseIconEnabled = UserInputService.MouseIconEnabled
    UserInputService.MouseIconEnabled = true

    FCPlayerState.mouseBehavior = UserInputService.MouseBehavior
    UserInputService.MouseBehavior = Enum.MouseBehavior.Default
end

local function fcPopState()
    Camera.FieldOfView = FCPlayerState.cameraFieldOfView
    Camera.CameraType = FCPlayerState.cameraType
    Camera.CFrame = FCPlayerState.cameraCFrame
    Camera.Focus = FCPlayerState.cameraFocus
    UserInputService.MouseIconEnabled = FCPlayerState.mouseIconEnabled
    UserInputService.MouseBehavior = FCPlayerState.mouseBehavior
end

local function StartFreecam(pos)
    if fcRunning then StopFreecam() end
    local cameraCFrame = Camera.CFrame
    if pos then cameraCFrame = pos end
    cameraRot = Vector2.new()
    cameraPos = cameraCFrame.Position
    cameraFov = Camera.FieldOfView

    velSpring:Reset(Vector3.new())
    panSpring:Reset(Vector2.new())

    fcPushState()
    RunService:BindToRenderStep("Freecam", Enum.RenderPriority.Camera.Value, StepFreecam)
    fcStartCapture()
    fcRunning = true
end

local function StopFreecam()
    if not fcRunning then return end
    fcStopCapture()
    RunService:UnbindFromRenderStep("Freecam")
    fcPopState()
    fcRunning = false
end

-- WORLD TO SCREEN / RAY
local function worldToScreen(pos)
    local cam = Workspace.CurrentCamera
    if not cam then return Vector2.new(0, 0), false end
    local sp, on = cam:WorldToViewportPoint(pos)
    return Vector2.new(sp.X, sp.Y), on
end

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
            local tw = TweenService:Create(part, TweenInfo.new(0.4), { Transparency = 1 })
            tw:Play()
            task.delay(0.4, function() if part and part.Parent then part:Destroy() end end)
        end
    end)
end

local function sendFire(origin, direction, targetPart, seedValue, isTrigger)
    if not FireRemote then return false end
    local dir = direction.Unit
    local s = getSeed(seedValue, isTrigger)
    local serverTime = Workspace:GetServerTimeNow()
    local claim = { id = s, t = serverTime, c = true }
    pcall(function() FireRemote:FireServer(origin, dir, s, claim) end)
    drawShotRay(origin, dir, 300)
    playSilentAimSound()
    if HitRemote and targetPart then
        local hitPos = targetPart.Position
        task.wait()
        pcall(function() HitRemote:FireServer(s, 1, targetPart, hitPos, Workspace:GetServerTimeNow()) end)
    end
    return true
end

-- LIGHTING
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

-- SKYBOX CHANGER
local SKY_FACES = { "SkyboxBk", "SkyboxDn", "SkyboxFt", "SkyboxLf", "SkyboxRt", "SkyboxUp" }
local SkyBoxes = {
    ["Standard"] = "Standard",
    ["Among Us"] = { ["SkyboxBk"] = "rbxassetid://5752463190", ["SkyboxDn"] = "rbxassetid://5752463190", ["SkyboxFt"] = "rbxassetid://5752463190", ["SkyboxLf"] = "rbxassetid://5752463190", ["SkyboxRt"] = "rbxassetid://5752463190", ["SkyboxUp"] = "rbxassetid://5752463190" },
    ["Spongebob"] = { ["SkyboxBk"] = "rbxassetid://277099484", ["SkyboxDn"] = "rbxassetid://277099500", ["SkyboxFt"] = "rbxassetid://277099554", ["SkyboxLf"] = "rbxassetid://277099531", ["SkyboxRt"] = "rbxassetid://277099589", ["SkyboxUp"] = "rbxassetid://277101591" },
    ["Deep Space"] = { ["SkyboxBk"] = "rbxassetid://159248188", ["SkyboxDn"] = "rbxassetid://159248183", ["SkyboxFt"] = "rbxassetid://159248187", ["SkyboxLf"] = "rbxassetid://159248173", ["SkyboxRt"] = "rbxassetid://159248192", ["SkyboxUp"] = "rbxassetid://159248176" },
    ["Winter"] = { ["SkyboxBk"] = "rbxassetid://510645155", ["SkyboxDn"] = "rbxassetid://510645130", ["SkyboxFt"] = "rbxassetid://510645179", ["SkyboxLf"] = "rbxassetid://510645117", ["SkyboxRt"] = "rbxassetid://510645146", ["SkyboxUp"] = "rbxassetid://510645195" },
    ["Clouded Sky"] = { ["SkyboxBk"] = "rbxassetid://252760981", ["SkyboxDn"] = "rbxassetid://252763035", ["SkyboxFt"] = "rbxassetid://252761439", ["SkyboxLf"] = "rbxassetid://252760980", ["SkyboxRt"] = "rbxassetid://252760986", ["SkyboxUp"] = "rbxassetid://252762652" },
}

local skyApplied = false

local function getSkyInstance()
    local ok, sky = pcall(function() return Lighting:FindFirstChildOfClass("Sky") end)
    if ok and sky then return sky end
    local createOk, newSky = pcall(function()
        local s = Instance.new("Sky")
        s.Name = "BismuthSky"
        s.Parent = Lighting
        return s
    end)
    if createOk then return newSky end
    return nil
end

local function saveOriginalSky()
    if getgenv().BismuthSkyOriginal then return end
    local sky = getSkyInstance()
    if not sky then
        getgenv().BismuthSkyOriginal = { exists = false }
        return
    end
    local orig = { exists = true }
    for _, face in ipairs(SKY_FACES) do
        local ok, val = pcall(function() return sky[face] end)
        if ok then orig[face] = val end
    end
    getgenv().BismuthSkyOriginal = orig
end

local function restoreOriginalSky()
    if not skyApplied then return end
    skyApplied = false
    local orig = getgenv().BismuthSkyOriginal
    if not orig then return end
    local sky = Lighting:FindFirstChildOfClass("Sky")
    if not orig.exists then
        if sky and sky.Name == "BismuthSky" then pcall(function() sky:Destroy() end) end
        return
    end
    if not sky then return end
    for _, face in ipairs(SKY_FACES) do
        local v = orig[face]
        if v ~= nil and v ~= "" then
            pcall(function() sky[face] = v end)
        end
    end
end

local function applySkyboxPreset(presetName)
    local preset = SkyBoxes[presetName]
    if not preset then return end
    if preset == "Standard" then
        restoreOriginalSky()
        return
    end
    saveOriginalSky()
    local sky = getSkyInstance()
    if not sky then return end
    skyApplied = true
    for _, face in ipairs(SKY_FACES) do
        local id = preset[face]
        if id and id ~= "" then
            local ok, cur = pcall(function() return sky[face] end)
            if not ok or cur ~= id then
                pcall(function() sky[face] = id end)
            end
        end
    end
end

local function updateSkybox()
    if S.skyboxEnabled:get() then
        local preset = S.skyboxPreset:get()
        if not preset or preset == "Standard" then
            restoreOriginalSky()
        else
            applySkyboxPreset(preset)
        end
    else
        restoreOriginalSky()
    end
end

RunService:BindToRenderStep("BismuthSkybox", Enum.RenderPriority.Last.Value, updateSkybox)

-- ESP CACHE
local playerHighlights = {}
local sleeperHighlights = {}

local function updateESP()
    for plr, entry in pairs(playerHighlights) do pcall(function() entry.hl:Destroy() end) end
    table.clear(playerHighlights)
    for model, entry in pairs(sleeperHighlights) do pcall(function() entry.hl:Destroy() end) end
    table.clear(sleeperHighlights)
end

local function clearAllPlayerHighlights()
    for plr, entry in pairs(playerHighlights) do pcall(function() entry.hl:Destroy() end) end
    table.clear(playerHighlights)
    for model, entry in pairs(sleeperHighlights) do pcall(function() entry.hl:Destroy() end) end
    table.clear(sleeperHighlights)
end

local dropAllBtn, dropAllConn = nil, nil
local dropInvBtn, dropInvConn = nil, nil

local guiUnloaded = false

local inputConnections = {}

local function unloadGui()
    if getgenv().BismuthGuiUnloaded then return end
    getgenv().BismuthGuiUnloaded = true
    pcall(function() RunService:UnbindFromRenderStep("BismuthSkybox") end)
    restoreOriginalSky()
    getgenv().BismuthSkyOriginal = nil
    if Iris and Iris.Shutdown then pcall(Iris.Shutdown) end
    if fcRunning then StopFreecam() end
    S.freecamActive:set(false)
    cheat.utility.unload()
    UserInputService.MouseIconEnabled = true
    if dropAllBtn then pcall(function() dropAllBtn:Destroy() end) dropAllBtn = nil end
    if dropAllConn then pcall(function() dropAllConn:Disconnect() end) dropAllConn = nil end
    if dropInvBtn then pcall(function() dropInvBtn:Destroy() end) dropInvBtn = nil end
    if dropInvConn then pcall(function() dropInvConn:Disconnect() end) dropInvConn = nil end
    pcall(function()
        local pg = LocalPlayer:FindFirstChild("PlayerGui")
        local inv = pg and pg:FindFirstChild("InventoryGui")
        local layout = inv and inv:FindFirstChild("Layout")
        local container = layout and layout:FindFirstChild("Inventory")
        if container then
            local a = container:FindFirstChild("BismuthDropAll")
            if a then a:Destroy() end
            local b = container:FindFirstChild("BismuthDropInv")
            if b then b:Destroy() end
        end
    end)
    if flyState.conn then disableFlyInternal() end
    if flyState.noclipActive then disableNoclipInternal() end
    if xrayState.active then disableXrayModifier() end
    if rayFolder then rayFolder:Destroy() end
    if bowRayFolder then bowRayFolder:Destroy() end
    clearFarmHighlights()
    clearAllResHighlights()
    clearAllPlayerHighlights()
    if shotSound then pcall(function() shotSound:Destroy() end) shotSound = nil end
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
    for _, conn in ipairs(inputConnections) do
        pcall(function() conn:Disconnect() end)
    end
    table.clear(inputConnections)
    pcall(function() RunService:UnbindFromRenderStep("Freecam") end)
    getgenv().BismuthLoaded = false
    getgenv().BismuthGuiUnloaded = false
    if getgenv().BismuthUnload == unloadGui then
        getgenv().BismuthUnload = nil
    end
end
getgenv().BismuthUnload = unloadGui
-- CURSOR
local cursorH = cheat.utility.new_drawing("Line", {Thickness = 2, Visible = false})
local cursorV = cheat.utility.new_drawing("Line", {Thickness = 2, Visible = false})
local cursorDot = cheat.utility.new_drawing("Circle", {Filled = true, Visible = false})

cheat.utility.new_renderstepped(function()
    if fcRunning then
        if cursorH.Visible then cursorH.Visible = false end
        if cursorV.Visible then cursorV.Visible = false end
        if cursorDot.Visible then cursorDot.Visible = false end
        if UserInputService.MouseIconEnabled == false then UserInputService.MouseIconEnabled = true end
        return
    end
    if not S.cursorEnabled:get() then
        if UserInputService.MouseIconEnabled == false then UserInputService.MouseIconEnabled = true end
        if cursorH.Visible then cursorH.Visible = false end
        if cursorV.Visible then cursorV.Visible = false end
        if cursorDot.Visible then cursorDot.Visible = false end
        return
    end
    if UserInputService.MouseIconEnabled then UserInputService.MouseIconEnabled = false end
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

-- FOV CIRCLES
local fovCircle = cheat.utility.new_drawing("Circle", {Thickness = 2, NumSides = 60, Filled = false, Transparency = 1})
local silentFovCircle = cheat.utility.new_drawing("Circle", {Thickness = 2, NumSides = 60, Filled = false, Transparency = 1})
local triggerFovCircle = cheat.utility.new_drawing("Circle", {Thickness = 2, NumSides = 60, Filled = false, Transparency = 1})

cheat.utility.new_renderstepped(function()
    local cam = Workspace.CurrentCamera
    local vp = cam and cam.ViewportSize or Vector2.new(1920, 1080)
    local center = vp / 2

    local aimOn = S.aimbot:get()
    fovCircle.Visible = aimOn
    if aimOn then
        fovCircle.Position = center
        fovCircle.Radius = S.fovAim:get()
        if S.fovRainbow:get() then fovCircle.Color = Color3.fromHSV(tick() % 1, 1, 1)
        else fovCircle.Color = S.fovColor:get() end
    end

    local sOn = S.silentAim:get()
    silentFovCircle.Visible = sOn
    if sOn then
        silentFovCircle.Position = center
        silentFovCircle.Radius = S.silentAimFov:get()
        silentFovCircle.Color = Color3.fromRGB(255, 100, 100)
    end

    local tOn = S.triggerBot:get()
    triggerFovCircle.Visible = tOn
    if tOn then
        triggerFovCircle.Position = center
        triggerFovCircle.Radius = S.triggerBotFov:get()
        triggerFovCircle.Color = Color3.fromRGB(100, 255, 100)
    end
end)

-- ESP DRAWINGS
local tracers, boxes, skeletons, healthBars, distanceTexts, nameTexts, weaponTexts = {}, {}, {}, {}, {}, {}, {}

local r15Bones = {
    {"Head","UpperTorso"},{"UpperTorso","LowerTorso"},
    {"UpperTorso","LeftUpperArm"},{"LeftUpperArm","LeftLowerArm"},{"LeftLowerArm","LeftHand"},
    {"UpperTorso","RightUpperArm"},{"RightUpperArm","RightLowerArm"},{"RightLowerArm","RightHand"},
    {"LowerTorso","LeftUpperLeg"},{"LeftUpperLeg","LeftLowerLeg"},{"LeftLowerLeg","LeftFoot"},
    {"LowerTorso","RightUpperLeg"},{"RightUpperLeg","RightLowerLeg"},{"RightLowerLeg","RightFoot"}
}
local r6Bones = {{"Head","Torso"},{"Torso","Left Arm"},{"Torso","Right Arm"},{"Torso","Left Leg"},{"Torso","Right Leg"}}

local playerPartsCache = setmetatable({}, { __mode = "k" })
local function getPlayerParts(plr)
    local char = plr.Character
    if not char then return nil end
    local cache = playerPartsCache[plr]
    if cache and cache.char == char and cache.head and cache.hum then return cache end
    local head = char:FindFirstChild("Head")
    local hum = char:FindFirstChild("Humanoid")
    if not head or not hum then return nil end
    cache = {
        char = char,
        head = head,
        root = char:FindFirstChild("HumanoidRootPart") or char:FindFirstChild("Torso") or char:FindFirstChild("UpperTorso"),
        hum = hum,
    }
    playerPartsCache[plr] = cache
    return cache
end

local boneCache = setmetatable({}, { __mode = "k" })
local function getBones(plr, char)
    local cached = boneCache[plr]
    if cached and cached.char == char then return cached end
    local isR15 = char:FindFirstChild("UpperTorso") ~= nil
    local hasTorso = isR15 or char:FindFirstChild("Torso") ~= nil
    if not hasTorso then return nil end
    local bl = isR15 and r15Bones or r6Bones
    local parts = {}
    for i, bone in ipairs(bl) do
        parts[i] = { char:FindFirstChild(bone[1]), char:FindFirstChild(bone[2]) }
    end
    cached = { char = char, parts = parts, count = #bl }
    boneCache[plr] = cached
    return cached
end

local function setupPlayerDrawings(plr)
    if plr ~= LocalPlayer then
        tracers[plr] = cheat.utility.new_drawing("Line", {Thickness = 1, Visible = false})
        boxes[plr] = cheat.utility.new_drawing("Square", {Thickness = 1, Visible = false, Filled = false})
        healthBars[plr] = cheat.utility.new_drawing("Square", {Thickness = 1, Visible = false, Filled = true})
        distanceTexts[plr] = cheat.utility.new_drawing("Text", {Size = 14, Center = true, Outline = true, Visible = false})
        nameTexts[plr] = cheat.utility.new_drawing("Text", {Size = 14, Center = true, Outline = true, Visible = false})
        weaponTexts[plr] = cheat.utility.new_drawing("Text", {Size = 12, Center = true, Outline = true, Visible = false})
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
    if weaponTexts[plr] then weaponTexts[plr]:Remove() weaponTexts[plr] = nil end
    if skeletons[plr] then for _, l in ipairs(skeletons[plr]) do l:Remove() end skeletons[plr] = nil end
    playerPartsCache[plr] = nil
    boneCache[plr] = nil
end

for _, plr in pairs(Players:GetPlayers()) do setupPlayerDrawings(plr) end
Players.PlayerAdded:Connect(setupPlayerDrawings)
Players.PlayerRemoving:Connect(removePlayerDrawings)

-- RESOURCE ESP
local resDrawings = {}
local resFrameId = 0

local function makeResDrawing()
    return {
        box = cheat.utility.new_drawing("Square", {Thickness = 1, Visible = false, Filled = false}),
        name = cheat.utility.new_drawing("Text", {Size = 12, Center = true, Outline = true, Visible = false}),
        dist = cheat.utility.new_drawing("Text", {Size = 12, Center = true, Outline = true, Visible = false}),
        lastFrame = 0,
    }
end

local function getResDrawing(id)
    local d = resDrawings[id]
    if not d then d = makeResDrawing() resDrawings[id] = d end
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

-- MAIN ESP LOOP
cheat.utility.new_renderstepped(function()
    local cam = Workspace.CurrentCamera
    if not cam then return end
    local screenSize = cam.ViewportSize
    local camPos = cam.CFrame.Position
    local playerEspOn = S.espPlayers:get()
    local xrayOn = isMobile and S.espXray:get() or (S.espXrayMode:get() == "Toggle" and (S.espXray:get() and xrayToggled) or (S.espXray:get() and xrayHeld))

    if not S.espXray:get() then xrayToggled = false xrayHeld = false end
    if xrayOn and not xrayState.active then enableXrayModifier()
    elseif not xrayOn and xrayState.active then disableXrayModifier() end

    if xrayState.active then
        local now = os.clock()
        if now - xrayState.lastReapply > 2 then
            xrayState.lastReapply = now
            local amount = S.espXrayTransparency:get()
            for v in pairs(xrayState.parts) do
                if v and v.Parent and v.LocalTransparencyModifier ~= amount then
                    pcall(function() v.LocalTransparencyModifier = amount end)
                end
            end
        end
    end

    local playerMaxDist = xrayOn and S.espXrayDistance:get() or S.espMaxDistance:get()
    local playerMaxDistSq = playerMaxDist * playerMaxDist
    local hlFill = 0.5 local hlOutline = 0 local hlDepth = Enum.HighlightDepthMode.AlwaysOnTop

    local espTracersOn = S.espTracers:get()
    local espBoxOn = S.espBox:get()
    local espSkelOn = S.espSkeleton:get()
    local espHealthOn = S.espHealth:get()
    local espDistOn = S.espDistance:get()
    local espNameOn = S.espName:get()
    local espWeaponOn = S.espWeapon:get()
    local ct = S.teamPlayers:get()
    local teamCol = S.teamColor:get()
    local espCol = S.espColor:get()
    local sleeperCol = S.sleeperColor:get()
    local tracerUseESP = S.espTracerUseESP:get()
    local tracerCol = S.espTracerColor:get()
    local tracerOrigin = S.espTracerOrigin:get()
    local boxUseESP = S.espBoxUseESP:get()
    local boxCol = S.espBoxColor:get()
    local skelUseESP = S.espSkeletonUseESP:get()
    local skelCol = S.espSkeletonColor:get()
    local anyPlayerDraw = espBoxOn or espSkelOn or espTracersOn or espHealthOn or espDistOn or espNameOn or espWeaponOn

    for plr, tracer in pairs(tracers) do
        local parts = getPlayerParts(plr)
        local alive = parts and parts.hum and parts.hum.Health > 0 and parts.head
        local withinDist = false
        local baseColor = espCol

        if alive then
            local refPos = parts.root and parts.root.Position or parts.head.Position
            local dvec = refPos - camPos
            withinDist = (dvec.X*dvec.X + dvec.Y*dvec.Y + dvec.Z*dvec.Z) <= playerMaxDistSq
            local isMate = false
            if ct then for _, n in ipairs(ct) do if n == plr.Name then isMate = true break end end end
            if isMate then baseColor = teamCol end
        end

        if playerEspOn and withinDist then
            local entry = playerHighlights[plr]
            if entry and entry.hl and entry.hl.Parent and entry.char == parts.char then
                if entry.hl.FillColor ~= baseColor then
                    entry.hl.FillColor = baseColor
                    entry.hl.OutlineColor = baseColor
                end
                entry.hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
            else
                if entry and entry.hl then pcall(function() entry.hl:Destroy() end) end
                local hl = Instance.new("Highlight")
                hl.Name = "ESP" hl.Adornee = parts.char
                hl.FillColor = baseColor hl.OutlineColor = baseColor
                hl.FillTransparency = hlFill hl.OutlineTransparency = hlOutline
                hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
                hl.Parent = parts.char
                playerHighlights[plr] = { hl = hl, char = parts.char }
            end
        else
            local entry = playerHighlights[plr]
            if entry and entry.hl then pcall(function() entry.hl:Destroy() end) playerHighlights[plr] = nil end
        end

        if playerEspOn and withinDist and anyPlayerDraw then
            if espTracersOn then
                local pos, on = worldToScreen(parts.head.Position)
                if on then
                    local o = tracerOrigin == "Bottom" and Vector2.new(screenSize.X/2, screenSize.Y) or Vector2.new(screenSize.X/2, screenSize.Y/2)
                    tracer.From = o tracer.To = pos
                    tracer.Color = tracerUseESP and baseColor or tracerCol
                    tracer.Visible = true
                else tracer.Visible = false end
            elseif tracer.Visible then tracer.Visible = false end

            local box, hb, dt, nt, wt = boxes[plr], healthBars[plr], distanceTexts[plr], nameTexts[plr], weaponTexts[plr]
            if espBoxOn or espHealthOn or espDistOn or espNameOn or espWeaponOn then
                local root = parts.root local hum = parts.hum
                if parts.head and root and hum then
                    local hp, onH = worldToScreen(parts.head.Position + Vector3.new(0,1,0))
                    local rp, onR = worldToScreen(root.Position - Vector3.new(0,3.5,0))
                    if onH and onR then
                        local h = math.abs(hp.Y - rp.Y) local w = h / 1.8
                        local bc = boxUseESP and baseColor or boxCol
                        if espBoxOn then
                            box.Size = Vector2.new(w, h) box.Position = Vector2.new(hp.X - w/2, hp.Y)
                            box.Color = bc box.Visible = true
                        else box.Visible = false end
                        if espHealthOn then
                            hb.Size = Vector2.new(3, h * (hum.Health / hum.MaxHealth))
                            hb.Position = Vector2.new(hp.X - w/2 - 5, hp.Y + (h - (h * (hum.Health / hum.MaxHealth))))
                            hb.Color = Color3.fromHSV(hum.Health / hum.MaxHealth * 0.33, 1, 1)
                            hb.Visible = true
                        else hb.Visible = false end
                        if espDistOn then
                            local dvec = root.Position - camPos
                            dt.Text = tostring(math.floor(math.sqrt(dvec.X*dvec.X + dvec.Y*dvec.Y + dvec.Z*dvec.Z))) .. "m"
                            dt.Position = Vector2.new(hp.X, rp.Y + 15) dt.Color = bc dt.Visible = true
                        else dt.Visible = false end
                        if espNameOn then
                            nt.Text = plr.Name nt.Position = Vector2.new(hp.X, hp.Y - 15)
                            nt.Color = bc nt.Visible = true
                        else nt.Visible = false end
                        if espWeaponOn then
                            local tool = parts.char:FindFirstChildOfClass("Tool")
                            if tool then
                                wt.Text = tool.Name wt.Position = Vector2.new(hp.X, hp.Y - 30)
                                wt.Color = bc wt.Visible = true
                            elseif wt.Visible then wt.Visible = false end
                        elseif wt.Visible then wt.Visible = false end
                    else
                        box.Visible = false hb.Visible = false dt.Visible = false nt.Visible = false
                        if wt.Visible then wt.Visible = false end
                    end
                else
                    box.Visible = false hb.Visible = false dt.Visible = false nt.Visible = false
                    if wt.Visible then wt.Visible = false end
                end
            else
                box.Visible = false hb.Visible = false dt.Visible = false nt.Visible = false
                if wt.Visible then wt.Visible = false end
            end

            if espSkelOn then
                local bc = getBones(plr, parts.char)
                if bc then
                    local sc = skelUseESP and baseColor or skelCol
                    local lines = skeletons[plr]
                    for i = 1, bc.count do
                        local p = bc.parts[i]
                        local line = lines[i]
                        local p1, p2 = p[1], p[2]
                        if p1 and p2 then
                            local s1, o1 = worldToScreen(p1.Position)
                            local s2, o2 = worldToScreen(p2.Position)
                            if o1 and o2 then
                                line.From = s1 line.To = s2
                                line.Color = sc line.Visible = true
                            else line.Visible = false end
                        else line.Visible = false end
                    end
                    for i = bc.count + 1, #lines do lines[i].Visible = false end
                else
                    for _, l in ipairs(skeletons[plr]) do l.Visible = false end
                end
            else
                for _, l in ipairs(skeletons[plr]) do l.Visible = false end
            end
        else
            if tracer.Visible then tracer.Visible = false end
            if boxes[plr] then boxes[plr].Visible = false end
            if healthBars[plr] then healthBars[plr].Visible = false end
            if distanceTexts[plr] then distanceTexts[plr].Visible = false end
            if nameTexts[plr] then nameTexts[plr].Visible = false end
            if weaponTexts[plr] then weaponTexts[plr].Visible = false end
            if skeletons[plr] then for _, l in ipairs(skeletons[plr]) do l.Visible = false end end
        end
    end

    for plr, entry in pairs(playerHighlights) do
        if not plr.Parent then
            pcall(function() entry.hl:Destroy() end)
            playerHighlights[plr] = nil
        end
    end

    local sleepersFolder = Workspace:FindFirstChild("Sleepers")
    if sleepersFolder then
        if playerEspOn then
            for _, model in pairs(sleepersFolder:GetChildren()) do
                if model:IsA("Model") then
                    local entry = sleeperHighlights[model]
                    local root = model:FindFirstChild("HumanoidRootPart") or model:FindFirstChild("Torso") or model:FindFirstChild("UpperTorso")
                    local withinDist = false
                    if root then
                        local dvec = root.Position - camPos
                        withinDist = (dvec.X*dvec.X + dvec.Y*dvec.Y + dvec.Z*dvec.Z) <= playerMaxDistSq
                    end
                    if withinDist then
                        if entry and entry.hl and entry.hl.Parent then
                            if entry.hl.FillColor ~= sleeperCol then
                                entry.hl.FillColor = sleeperCol
                                entry.hl.OutlineColor = sleeperCol
                            end
                            entry.hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
                        else
                            if entry and entry.hl then pcall(function() entry.hl:Destroy() end) end
                            local hl = Instance.new("Highlight")
                            hl.Name = "ESP" hl.Adornee = model
                            hl.FillColor = sleeperCol hl.OutlineColor = sleeperCol
                            hl.FillTransparency = hlFill hl.OutlineTransparency = hlOutline
                            hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
                            hl.Parent = model
                            sleeperHighlights[model] = { hl = hl }
                        end
                    else
                        if entry and entry.hl then pcall(function() entry.hl:Destroy() end) sleeperHighlights[model] = nil end
                    end
                end
            end
            for model, entry in pairs(sleeperHighlights) do
                if not model.Parent then pcall(function() entry.hl:Destroy() end) sleeperHighlights[model] = nil end
            end
        else
            for _, entry in pairs(sleeperHighlights) do pcall(function() entry.hl:Destroy() end) end
            table.clear(sleeperHighlights)
        end
    end

    if S.espResources:get() then
        refreshResourceCache()
        resFrameId = resFrameId + 1
        local maxDist = S.espResMaxDistance:get()
        local maxDistSq = maxDist * maxDist
        local showBox = S.espResBox:get()
        local showName = S.espResName:get()
        local showDist = S.espResDistance:get()
        local showHL = S.espResHighlight:get()
        for _, entry in ipairs(resourceCache) do
            local model, hit, kind = entry.model, entry.hit, entry.kind
            if model.Parent and hit.Parent then
                local dvec = hit.Position - camPos
                local distSq = dvec.X*dvec.X + dvec.Y*dvec.Y + dvec.Z*dvec.Z
                if distSq <= maxDistSq then
                    local sp, on = worldToScreen(hit.Position)
                    if on then
                        local d = getResDrawing(model)
                        d.lastFrame = resFrameId
                        local col = resColorFor(kind)
                        if showBox then
                            local size = hit.Size
                            local top, _ = worldToScreen(hit.Position + Vector3.new(0, size.Y/2, 0))
                            local bot, _ = worldToScreen(hit.Position - Vector3.new(0, size.Y/2, 0))
                            local h = math.max(8, math.abs(bot.Y - top.Y))
                            local w = h * 0.6
                            d.box.Size = Vector2.new(w, h)
                            d.box.Position = Vector2.new(sp.X - w/2, sp.Y - h/2)
                            d.box.Color = col
                            d.box.Visible = true
                        elseif d.box.Visible then d.box.Visible = false end
                        if showName then
                            d.name.Text = model.Name
                            d.name.Position = Vector2.new(sp.X, sp.Y - 14)
                            d.name.Color = col
                            d.name.Visible = true
                        elseif d.name.Visible then d.name.Visible = false end
                        if showDist then
                            d.dist.Text = tostring(math.floor(math.sqrt(distSq))) .. "m"
                            d.dist.Position = Vector2.new(sp.X, sp.Y + 6)
                            d.dist.Color = col
                            d.dist.Visible = true
                        elseif d.dist.Visible then d.dist.Visible = false end
                        if showHL then createResHighlight(model, col)
                        else removeResHighlight(model) end
                    end
                end
            end
        end
        for id, d in pairs(resDrawings) do
            if d.lastFrame ~= resFrameId then
                if d.box.Visible then d.box.Visible = false end
                if d.name.Visible then d.name.Visible = false end
                if d.dist.Visible then d.dist.Visible = false end
                removeResHighlight(id)
            end
        end
    else
        for _, d in pairs(resDrawings) do
            if d.box.Visible then d.box.Visible = false end
            if d.name.Visible then d.name.Visible = false end
            if d.dist.Visible then d.dist.Visible = false end
        end
        clearAllResHighlights()
    end
end)

-- INPUT

local function trackConnection(conn) table.insert(inputConnections, conn) return conn end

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

local zoomHeld, zoomToggled, defaultFov = false, false, 80
local floorDropHeld, floorDropToggled = false, false

trackConnection(UserInputService.InputBegan:Connect(function(input, gp)
    if gp then return end
    if not S.zoomEnabled:get() then return end
    if getInputKey(input, S.zoomKey:get()) then
        if S.zoomMode:get() == "Toggle" then zoomToggled = not zoomToggled
        else zoomHeld = true end
    end
end))

trackConnection(UserInputService.InputEnded:Connect(function(input)
    if getInputKey(input, S.zoomKey:get()) then zoomHeld = false end
end))

cheat.utility.new_renderstepped(function()
    local zoomActive = isMobile and S.zoomEnabled:get() or (S.zoomMode:get() == "Toggle" and (S.zoomEnabled:get() and zoomToggled) or (S.zoomEnabled:get() and zoomHeld))
    if not S.zoomEnabled:get() then zoomToggled = false zoomHeld = false end
    if zoomActive then
        if Camera.FieldOfView ~= S.zoomAmount:get() then Camera.FieldOfView = S.zoomAmount:get() end
    else
        if not S.fovEnabled:get() and Camera.FieldOfView ~= defaultFov then Camera.FieldOfView = defaultFov end
    end
end)

cheat.utility.new_renderstepped(function()
    if not S.floorDropEnabled:get() then
        if floorDropToggled then floorDropToggled = false end
        floorDropHeld = false
        return
    end
    local active
    if isMobile then active = true
    elseif S.floorDropMode:get() == "Toggle" then active = floorDropToggled
    else active = floorDropHeld end
    if not active then return end

    local char = LocalPlayer.Character
    local root = char and char:FindFirstChild("HumanoidRootPart")
    if not root then return end

    local params = RaycastParams.new()
    params.FilterType = Enum.RaycastFilterType.Exclude
    params.FilterDescendantsInstances = { char }
    params.IgnoreWater = true

    local result = Workspace:Raycast(root.Position, Vector3.new(0, -50, 0), params)
    if not result then return end

    local targetY = result.Position.Y + root.Size.Y / 2
    if root.Position.Y - targetY > 0.01 then
        root.CFrame = CFrame.new(root.Position.X, targetY, root.Position.Z) * root.CFrame.Rotation
        local vel = root.AssemblyLinearVelocity
        root.AssemblyLinearVelocity = Vector3.new(vel.X, 0, vel.Z)
    end
end)

trackConnection(UserInputService.InputBegan:Connect(function(input, gp)
    if gp then return end
    if not S.espXray:get() then return end
    if not getInputKey(input, S.espXrayKey:get()) then return end
    if S.espXrayMode:get() == "Toggle" then xrayToggled = not xrayToggled
    else xrayHeld = true end
end))

trackConnection(UserInputService.InputEnded:Connect(function(input)
    if getInputKey(input, S.espXrayKey:get()) then xrayHeld = false end
end))

-- TARGET FINDING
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
    local camPos = cam.CFrame.Position
    table.clear(raycastFilter)
    raycastFilter[1] = LocalPlayer.Character
    raycastFilter[2] = cam
    params.FilterDescendantsInstances = raycastFilter

    for _, plr in pairs(Players:GetPlayers()) do
        if plr ~= LocalPlayer then
            local parts = getPlayerParts(plr)
            if parts and parts.hum and parts.hum.Health > 0 and not (teamCheck and isMate(plr)) then
                local pName = partName
                if pName == "Torso" and parts.char:FindFirstChild("UpperTorso") then pName = "UpperTorso" end
                local tp = parts.char:FindFirstChild(pName)
                if tp then
                    local dvec = tp.Position - camPos
                    if dvec.X*dvec.X + dvec.Y*dvec.Y + dvec.Z*dvec.Z <= maxDist*maxDist then
                        local sp, on = worldToScreen(tp.Position)
                        if on then
                            local d = (sp - center).Magnitude
                            if d < shortest then
                                local canSee = true
                                if wallCheck then
                                    local r = Workspace:Raycast(camPos, tp.Position - camPos, params)
                                    if r and not r.Instance:IsDescendantOf(parts.char) then canSee = false end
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
                    local dvec = tp.Position - camPos
                    if dvec.X*dvec.X + dvec.Y*dvec.Y + dvec.Z*dvec.Z <= maxDist*maxDist then
                        local sp, on = worldToScreen(tp.Position)
                        if on then
                            local d = (sp - center).Magnitude
                            if d < shortest then
                                local canSee = true
                                if wallCheck then
                                    local r = Workspace:Raycast(camPos, tp.Position - camPos, params)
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

-- STATE
local aimbotHeld, aimbotToggled = false, false
local silentHeld, silentToggled = false, false
local triggerToggled = false

if not isMobile then
    trackConnection(UserInputService.InputBegan:Connect(function(input, gp)
        if gp then return end
        if getInputKey(input, S.aimbotKey:get()) then
            if S.aimbotMode:get() == "Toggle" then aimbotToggled = not aimbotToggled
            else aimbotHeld = true end
        end
        if getInputKey(input, S.floorDropKey:get()) then
            if S.floorDropMode:get() == "Toggle" then floorDropToggled = not floorDropToggled
            else floorDropHeld = true end
        end
        if S.freecamEnabled:get() and getInputKey(input, S.freecamKey:get()) then
            if S.freecamMode:get() == "Toggle" then
                S.freecamActive:set(not S.freecamActive:get())
            else
                S.freecamActive:set(true)
            end
        end
        if getInputKey(input, S.silentAimKey:get()) then
            if S.silentAimMode:get() == "Toggle" then silentToggled = not silentToggled
            else silentHeld = true end
        end
        if getInputKey(input, S.triggerBotKey:get()) then triggerToggled = not triggerToggled end
        if S.flyEnabled:get() and getInputKey(input, S.flyKey:get()) then
            if S.flyMode:get() == "Toggle" then S.flyActive:set(not S.flyActive:get())
            else S.flyActive:set(true) end
        end
        if S.noclipEnabled:get() and getInputKey(input, S.noclipKey:get()) then
            if S.noclipMode:get() == "Toggle" then S.noclipActive:set(not S.noclipActive:get())
            else S.noclipActive:set(true) end
        end
    end))

    trackConnection(UserInputService.InputEnded:Connect(function(input)
        if S.freecamMode:get() == "Hold" and getInputKey(input, S.freecamKey:get()) then S.freecamActive:set(false) end
        if getInputKey(input, S.floorDropKey:get()) then floorDropHeld = false end
        if getInputKey(input, S.aimbotKey:get()) then aimbotHeld = false end
        if getInputKey(input, S.silentAimKey:get()) then silentHeld = false end
        if S.flyMode:get() == "Hold" and getInputKey(input, S.flyKey:get()) then S.flyActive:set(false) end
        if S.noclipMode:get() == "Hold" and getInputKey(input, S.noclipKey:get()) then S.noclipActive:set(false) end
    end))
else
    cheat.utility.new_renderstepped(function()
        if fcRunning then return end
        aimbotToggled = S.aimbot:get() aimbotHeld = S.aimbot:get()
        silentToggled = S.silentAim:get() silentHeld = S.silentAim:get()
        triggerToggled = S.triggerBot:get()
        if S.flyActive:get() ~= S.flyEnabled:get() then S.flyActive:set(S.flyEnabled:get()) end
        if S.noclipActive:get() ~= S.noclipEnabled:get() then S.noclipActive:set(S.noclipEnabled:get()) end
    end)
end

-- AIMBOT
RunService:BindToRenderStep("BismuthAimbot", Enum.RenderPriority.Camera.Value + 50, function()
    if not S.aimbot:get() then return end
    if not (aimbotHeld or aimbotToggled) then return end
    local t = findTarget(S.fovAim:get(), S.aimPart:get(), S.aimbotMaxDistance:get(), S.teamCheck:get(), S.wallCheck:get(), raycastParams)
    if not t then return end
    local cam = Workspace.CurrentCamera
    if not cam then return end
    local origin = cam.CFrame.Position
    local pos = getPredicted(t, origin, S.aimbotPrediction:get(), S.aimbotPredictionTime:get()) or t.Position
    local goal = CFrame.new(cam.CFrame.Position, pos)
    local sm = S.aimbotSmoothness:get()
    if sm > 0.001 then cam.CFrame = cam.CFrame:Lerp(goal, math.clamp(1 - sm, 0.01, 1))
    else cam.CFrame = goal end
end)

-- SILENT AIM (Fire + Bow + DoubleBarrel)
local silentFireAccum = 0

local function getEquippedWeaponType()
    local char = LocalPlayer.Character
    if not char then return nil end
    local tool = char:FindFirstChildOfClass("Tool")
    if not tool then return nil end
    local n = tool.Name:lower()
    if n:find("bow") or n:find("arc") then return "bow" end
    if n:find("double") or n:find("barrel") or n:find("shotgun") then return "doublebarrel" end
    return "firearm"
end

local function doSilentShot()
    local t = findTarget(S.silentAimFov:get(), S.silentAimPart:get(), S.silentAimMaxDistance:get(), S.silentAimTeamCheck:get(), S.silentAimWallCheck:get(), raycastParams)
    if not t then return end
    local origin = getShotOrigin()
    if not origin then return end
    local weapon = getEquippedWeaponType()
    if weapon == "bow" then
        if not BowFire then return end
        local pos = getBowPredicted(t, origin, S.silentAimPrediction:get(), S.silentAimPredictionTime:get(), true) or t.Position
        local dir = pos - origin
        sendBowFire(origin, dir)
    elseif weapon == "doublebarrel" then
        if not DoubleBarrelFire then return end
        local pos = getPredicted(t, origin, S.silentAimPrediction:get(), S.silentAimPredictionTime:get()) or t.Position
        local dir = pos - origin
        sendDoubleBarrelFire(origin, dir, t, pos, S.silentAimSeed:get())
    else
        if not FireRemote then return end
        local pos = getPredicted(t, origin, S.silentAimPrediction:get(), S.silentAimPredictionTime:get()) or t.Position
        local dir = pos - origin
        sendFire(origin, dir, t, S.silentAimSeed:get(), false)
    end
end

cheat.utility.new_renderstepped(function(dt)
    if not S.silentAim:get() then return end
    if not (silentHeld or silentToggled) then return end
    if not S.silentAimAutoFire:get() then return end
    local weapon = getEquippedWeaponType()
    if weapon == "bow" then
        if not BowFire then return end
    elseif weapon == "doublebarrel" then
        if not DoubleBarrelFire then return end
    else
        if not FireRemote then return end
    end
    silentFireAccum = silentFireAccum + (dt or (1/60))
    local interval = 1 / math.max(1, S.silentAimFireRate:get())
    if silentFireAccum < interval then return end
    silentFireAccum = 0
    doSilentShot()
end)

if not isMobile then
    trackConnection(UserInputService.InputBegan:Connect(function(input, gp)
        if gp then return end
        if not S.silentAim:get() then return end
        if not (silentHeld or silentToggled) then return end
        if S.silentAimAutoFire:get() then return end
        if input.UserInputType ~= Enum.UserInputType.MouseButton1 then return end
        local weapon = getEquippedWeaponType()
        if weapon == "bow" then
            if not BowFire then return end
        elseif weapon == "doublebarrel" then
            if not DoubleBarrelFire then return end
        else
            if not FireRemote then return end
        end
        doSilentShot()
    end))
end

-- TRIGGER BOT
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
    local pos = getPredicted(t, origin, S.triggerBotPrediction:get(), 0.08) or t.Position
    local dir = pos - origin
    sendFire(origin, dir, t, S.triggerBotSeed:get(), true)
end)

-- AUTO FARM LOOP
local lastAutoFarmScan = 0
local AUTOFARM_SCAN_INTERVAL = 1.0
local cachedFarmModel, cachedSwingTarget, cachedHitPos = nil, nil, nil

cheat.utility.new_renderstepped(function()
    if not S.autoFarm:get() then
        if S.autoFarmShowTarget:get() then clearFarmHighlights() end
        cachedFarmModel, cachedSwingTarget, cachedHitPos = nil, nil, nil
        return
    end
    if not SwingRemote then return end

    local now = os.clock()

    local needScan = (now - lastAutoFarmScan >= AUTOFARM_SCAN_INTERVAL)
        or not cachedFarmModel or not cachedFarmModel.Parent
        or not cachedSwingTarget or not cachedSwingTarget.Parent

    if needScan then
        lastAutoFarmScan = now
        local m, st, hp = findNearestResource(S.autoFarmDistance:get())
        if m and st and hp then
            cachedFarmModel, cachedSwingTarget, cachedHitPos = m, st, hp
        else
            cachedFarmModel, cachedSwingTarget, cachedHitPos = nil, nil, nil
        end
    end

    if not cachedFarmModel then
        if S.autoFarmShowTarget:get() then clearFarmHighlights() end
        return
    end

    if now - autoFarmLastSwing < S.autoFarmDelay:get() then return end

    autoFarmLastSwing = now
    autoFarmTarget = cachedFarmModel
    pcall(function()
        SwingRemote:FireServer(cachedSwingTarget, cachedHitPos, Workspace:GetServerTimeNow(), false)
    end)

    if S.autoFarmShowTarget:get() then
        clearFarmHighlights()
        showFarmTarget(cachedFarmModel)
    end
end)

-- FLY / NOCLIP SYNC
cheat.utility.new_renderstepped(function()
    if not S.flyEnabled:get() and S.flyActive:get() then S.flyActive:set(false) end
    if not S.noclipEnabled:get() and S.noclipActive:get() then S.noclipActive:set(false) end
    if isMobile then
        if S.flyEnabled:get() ~= S.flyActive:get() then S.flyActive:set(S.flyEnabled:get()) end
        if S.noclipEnabled:get() ~= S.noclipActive:get() then S.noclipActive:set(S.noclipEnabled:get()) end
    end
    if S.flyEnabled:get() and S.flyActive:get() then
        if not flyState.conn then enableFlyInternal() end
    else
        if flyState.conn then disableFlyInternal() end
    end
    if S.noclipEnabled:get() and S.noclipActive:get() then
        if not flyState.noclipActive then enableNoclipInternal() end
    else
        if flyState.noclipActive then disableNoclipInternal() end
    end
end)
-- FREECAM SYNC
cheat.utility.new_renderstepped(function()
    if not S.freecamEnabled:get() and S.freecamActive:get() then
        S.freecamActive:set(false)
    end
    if isMobile then
        if S.freecamEnabled:get() ~= S.freecamActive:get() then
            S.freecamActive:set(S.freecamEnabled:get())
        end
    end
    if S.freecamEnabled:get() and S.freecamActive:get() then
        if not fcRunning then StartFreecam() end
    else
        if fcRunning then StopFreecam() end
    end
end)

trackConnection(LocalPlayer.CharacterAdded:Connect(function()
    if fcRunning then StopFreecam() end
    S.freecamActive:set(false)
    if flyState.conn then disableFlyInternal() end
    if flyState.noclipActive then disableNoclipInternal() end
    S.flyActive:set(false)
    S.noclipActive:set(false)
    stopCustomAnimation()
end))

-- INVENTORY DROP BUTTONS

local function findInventoryContainer()
    local pg = LocalPlayer:FindFirstChild("PlayerGui")
    if not pg then return nil end
    local inv = pg:FindFirstChild("InventoryGui")
    if not inv then return nil end
    local layout = inv:FindFirstChild("Layout")
    if not layout then return nil end
    return layout:FindFirstChild("Inventory")
end

local function handleDropButton(container, name, text, slotRange, state, currentBtn, currentConn, offsetIndex)
    if not state:get() then
        if currentBtn then pcall(function() currentBtn:Destroy() end) end
        if currentConn then pcall(function() currentConn:Disconnect() end) end
        return nil, nil
    end
    if not container then
        return currentBtn, currentConn
    end
    if currentBtn and currentBtn.Parent == container then
        return currentBtn, currentConn
    end
    if currentBtn then pcall(function() currentBtn:Destroy() end) end
    if currentConn then pcall(function() currentConn:Disconnect() end) end

    local existing = container:FindFirstChild(name)
    if existing then existing:Destroy() end

    local sortMine = container:FindFirstChild("SortMine")
    local sortX = sortMine and sortMine.Position.X.Offset or 350
    local sortY = sortMine and sortMine.Position.Y.Offset or 8
    local sortW = sortMine and sortMine.Size.X.Offset or 54

    local gap = 6
    local step = sortW + gap
    local xPos = sortX - step * offsetIndex

    local btn = Instance.new("TextButton")
    btn.Name = name
    btn.Size = UDim2.new(0, sortW, 0, 22)
    btn.Position = UDim2.new(0, xPos, 0, sortY)
    btn.AnchorPoint = Vector2.new(0, 0)
    btn.AutoButtonColor = false
    btn.Modal = false
    btn.Selected = false
    btn.Style = Enum.ButtonStyle.Custom
    btn.Active = true
    btn.Visible = true
    btn.BackgroundColor3 = Color3.fromRGB(94, 92, 87)
    btn.BackgroundTransparency = 0.1
    btn.BorderColor3 = Color3.fromRGB(27, 42, 53)
    btn.BorderSizePixel = 0
    btn.ZIndex = 3
    btn.ClipsDescendants = false
    btn.Text = text
    btn.TextColor3 = Color3.fromRGB(230, 226, 216)
    btn.Font = Enum.Font.Unknown
    btn.TextSize = 7
    btn.TextScaled = false
    btn.TextWrapped = false
    btn.TextXAlignment = Enum.TextXAlignment.Center
    btn.TextYAlignment = Enum.TextYAlignment.Center
    btn.RichText = false
    btn.Parent = container

    local conn = btn.MouseButton1Click:Connect(function()
        if not InventoryAction then return end
        for i = slotRange[1], slotRange[2] do
            pcall(function()
                InventoryAction:FireServer("drop", i)
            end)
            task.wait(0.15 )
        end
    end)

    return btn, conn
end



-- CONFIG

cheat.utility.new_renderstepped(function()
    local container = findInventoryContainer()
    dropAllBtn, dropAllConn = handleDropButton(container, "BismuthDropAll", "DROP ALL", {1, 30}, S.dropAllButton, dropAllBtn, dropAllConn, 1)
    dropInvBtn, dropInvConn = handleDropButton(container, "BismuthDropInv", "DROP INV", {7, 30}, S.dropInvButton, dropInvBtn, dropInvConn, 2)
    updateLighting()
    updateJumpLimiter()
    updateFootsteps()
    updateAnimate()
    updateLongNeck()
end)


local EXCLUDED_FROM_CONFIG = {
    configList = true, selectedConfig = true, configName = true, renameName = true,
    flyActive = true, noclipActive = true, teamNick = true, freecamActive = true,
}

local function getConfigs()
    local list = {}
    if isfolder("Bismuth_Configs") then
        for _, file in ipairs(listfiles("Bismuth_Configs")) do
            local n = file:match("([^/\\]+)%.json$")
            if n then table.insert(list, n) end
        end
    end
    table.sort(list)
    return list
end

local function configExists(name)
    if not name or name == "" then return false end
    return isfile("Bismuth_Configs/" .. name .. ".json")
end

local function saveConfig(name)
    if not name or name == "" then return end
    if not isfolder("Bismuth_Configs") then makefolder("Bismuth_Configs") end
    local data = {}
    for k, v in pairs(S) do
        if typeof(v) == "table" and v.get and not EXCLUDED_FROM_CONFIG[k] then
            local val = v:get()
            if typeof(val) == "Color3" then data[k] = {r=val.R,g=val.G,b=val.B}
            else data[k] = val end
        end
    end
    writefile("Bismuth_Configs/" .. name .. ".json", HttpService:JSONEncode(data))
    S.configList:set(getConfigs())
    S.selectedConfig:set(name)
end

local function loadConfig(name)
    if not name or name == "" then return end
    local path = "Bismuth_Configs/" .. name .. ".json"
    if isfile(path) then
        local ok, dec = pcall(function() return HttpService:JSONDecode(readfile(path)) end)
        if ok and dec then
            for k, v in pairs(dec) do
                if S[k] and S[k].set and not EXCLUDED_FROM_CONFIG[k] then
                    if type(v) == "table" and v.r then S[k]:set(Color3.new(v.r, v.g, v.b))
                    else S[k]:set(v) end
                end
            end
            S.flyActive:set(false)
            S.noclipActive:set(false)
            updateESP()
        end
    end
end

local function deleteConfig(name)
    if not name or name == "" then return end
    local path = "Bismuth_Configs/" .. name .. ".json"
    if isfile(path) then
        delfile(path)
        S.configList:set(getConfigs())
        if S.selectedConfig:get() == name then S.selectedConfig:set("") end
    end
end

local function renameConfig(oldName, newName)
    if not oldName or oldName == "" or not newName or newName == "" or oldName == newName then return false end
    local oldPath = "Bismuth_Configs/" .. oldName .. ".json"
    local newPath = "Bismuth_Configs/" .. newName .. ".json"
    if not isfile(oldPath) or isfile(newPath) then return false end
    local ok, content = pcall(function() return readfile(oldPath) end)
    if not ok or not content then return false end
    local writeOk = pcall(function() writefile(newPath, content) end)
    if not writeOk then return false end
    pcall(function() delfile(oldPath) end)
    S.configList:set(getConfigs())
    if S.selectedConfig:get() == oldName then S.selectedConfig:set(newName) end
    return true
end

local function duplicateConfig(name)
    if not name or name == "" then return false end
    local srcPath = "Bismuth_Configs/" .. name .. ".json"
    if not isfile(srcPath) then return false end
    local ok, content = pcall(function() return readfile(srcPath) end)
    if not ok or not content then return false end
    local newName = name .. "_copy"
    local i = 1
    while isfile("Bismuth_Configs/" .. newName .. ".json") do
        i = i + 1
        newName = name .. "_copy" .. i
    end
    local writeOk = pcall(function() writefile("Bismuth_Configs/" .. newName .. ".json", content) end)
    if not writeOk then return false end
    S.configList:set(getConfigs())
    S.selectedConfig:set(newName)
    return true
end

local deleteConfirm = { pending = nil, at = 0 }
S.configList:set(getConfigs())

-- GUI
local launch = function()
    local mainWindow = nil
    if S.guiVisible:get() then
        mainWindow = Iris.Window({HubName.." "..Version}, { isOpened = S.guiVisible })
        do
            Iris.CollapsingHeader({"Changelogs"})
            do
                Iris.Text({Version})
                Iris.Text({"- Added Skybox Changer (Misc)"})
                Iris.Text({"- Added Custom Animation Loader (Misc)"})
                Iris.Text({"- Added Drop To Floor (Misc)"})
                Iris.Text({"- Added Disable Animate (Misc)"})
                Iris.Text({"- Added Animation Loader (Misc)"})
                Iris.Text({"- Fixed GUI Bugs (GUI)"})
            end
            Iris.End()

            Iris.CollapsingHeader({"Main"})
            do
                local discord = Iris.Button({"Discord"})
                if discord.clicked() then
                    setclipboard("https://discord.gg/gpKfZqnpnp")
                    task.spawn(function()
                        request({
                            Url = 'http://127.0.0.1:6463/rpc?v=1',
                            Method = 'POST',
                            Headers = {['Content-Type'] = 'application/json', Origin = 'https://discord.com'},
                            Body = HttpService:JSONEncode({
                                cmd = 'INVITE_BROWSER', nonce = HttpService:GenerateGUID(false),
                                args = {code = "gpKfZqnpnp"}
                            })
                        })
                    end)
                end
                Iris.Text({"Current Version : "..Version})
                Iris.Text({"Credits : kirilldk20"})
                Iris.Text({"Platform: " .. (isMobile and "Mobile" or "PC")})
            end
            Iris.End()

            Iris.CollapsingHeader({"Combat"})
            do
                Iris.Tree({"Aimbot"})
                do
                    Iris.Checkbox({"Enable"}, { isChecked = S.aimbot })
                    if not isMobile then
                        Iris.InputText({"Key"}, { text = S.aimbotKey })
                        Iris.ComboArray({"Mode"}, { index = S.aimbotMode }, { "Hold", "Toggle" })
                    end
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

                Iris.Tree({"Silent Aim (Fire + Bow + Double Barrel)"})
                do
                    Iris.Checkbox({"Enable"}, { isChecked = S.silentAim })
                    if not isMobile then
                        Iris.InputText({"Key"}, { text = S.silentAimKey })
                        Iris.ComboArray({"Mode"}, { index = S.silentAimMode }, { "Hold", "Toggle" })
                    end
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
                    Iris.Separator()
                    Iris.Text({"Shot Sound"})
                    Iris.Checkbox({"Sound Enabled"}, { isChecked = S.silentAimSound })
                    Iris.InputText({"Sound ID"}, { text = S.silentAimSoundId })
                    Iris.SliderNum({"Sound Volume", 0.1, 0, 5}, { number = S.silentAimSoundVolume })
                    if Iris.Button({"Test Sound"}).clicked() then playSilentAimSound() end
                end
                Iris.End()

                Iris.Tree({"Trigger Bot (Fire remote)"})
                do
                    Iris.Checkbox({"Enable"}, { isChecked = S.triggerBot })
                    if not isMobile then Iris.InputText({"Key"}, { text = S.triggerBotKey }) end
                    Iris.ComboArray({"Aim Part"}, { index = S.triggerBotPart }, {
                        "Head", "UpperTorso", "LowerTorso", "HumanoidRootPart",
                        "LeftUpperArm", "LeftLowerArm", "LeftHand",
                        "RightUpperArm", "RightLowerArm", "RightHand",
                        "LeftUpperLeg", "LeftLowerLeg", "LeftFoot",
                        "RightUpperLeg", "RightLowerLeg", "RightFoot"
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

                if S.fovEnabled:get() and not fcRunning then
                    if Camera.FieldOfView ~= S.fovValue:get() then Camera.FieldOfView = S.fovValue:get() end
                end

                local espPlayers = Iris.Checkbox({"Players ESP"}, { isChecked = S.espPlayers })
                Iris.SliderNum({"Max Distance", 10, 10, 5000}, { number = S.espMaxDistance })

                Iris.Checkbox({"Skybox Changer"}, { isChecked = S.skyboxEnabled })
                Iris.ComboArray({"Skybox Preset"}, { index = S.skyboxPreset }, {
                    "Standard", "Among Us", "Spongebob", "Deep Space", "Winter", "Clouded Sky"
                })

                Iris.Tree({"Xray"})
                do
                    Iris.Checkbox({"Enable"}, { isChecked = S.espXray })
                    if not isMobile then
                        Iris.InputText({"Key"}, { text = S.espXrayKey })
                        Iris.ComboArray({"Mode"}, { index = S.espXrayMode }, { "Hold", "Toggle" })
                    end
                    Iris.SliderNum({"Transparency", 0.01, 0, 1}, { number = S.espXrayTransparency })
                    Iris.SliderNum({"Xray Distance", 10, 10, 5000}, { number = S.espXrayDistance })
                    Iris.Text({"Walls become semi-transparent"})
                end
                Iris.End()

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
                    Iris.Checkbox({"Weapon"}, { isChecked = S.espWeapon })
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
                    Iris.InputText({"Player Nickname"}, { text = S.teamNick })
                    local function isInTeam(name)
                        for _, n in ipairs(S.teamPlayers:get()) do
                            if n == name then return true end
                        end
                        return false
                    end
                    if Iris.Button({"Add"}).clicked() then
                        local n = (S.teamNick:get() or ""):match("^%s*(.-)%s*$")
                        if n ~= "" and not isInTeam(n) then
                            local newList = {}
                            for _, v in ipairs(S.teamPlayers:get()) do table.insert(newList, v) end
                            table.insert(newList, n)
                            S.teamPlayers:set(newList)
                            updateESP()
                        end
                    end
                    if Iris.Button({"Remove"}).clicked() then
                        local n = (S.teamNick:get() or ""):match("^%s*(.-)%s*$")
                        if n ~= "" and isInTeam(n) then
                            local newList = {}
                            for _, v in ipairs(S.teamPlayers:get()) do
                                if v ~= n then table.insert(newList, v) end
                            end
                            S.teamPlayers:set(newList)
                            updateESP()
                        end
                    end
                    Iris.Separator()
                    if Iris.Button({"Clear Team"}).clicked() then
                        S.teamPlayers:set({})
                        updateESP()
                    end
                    if Iris.Button({"Remove Offline"}).clicked() then
                        local newList = {}
                        for _, n in ipairs(S.teamPlayers:get()) do
                            if Players:FindFirstChild(n) then table.insert(newList, n) end
                        end
                        S.teamPlayers:set(newList)
                        updateESP()
                    end
                    local cur = S.teamPlayers:get()
                    Iris.Text({"Current Teammates (" .. tostring(#cur) .. "):"})
                    if #cur == 0 then
                        Iris.Text({"- none"})
                    else
                        for _, n in ipairs(cur) do Iris.Text({"- " .. n}) end
                    end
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
                if not isMobile then
                    Iris.InputText({"Zoom Key"}, { text = S.zoomKey })
                    Iris.ComboArray({"Zoom Mode"}, { index = S.zoomMode }, { "Hold", "Toggle" })
                end
                Iris.SliderNum({"Zoom Amount", 1, 10, 120}, { number = S.zoomAmount })
                Iris.Checkbox({"Jump Limiter"}, { isChecked = S.disableJumpLimiter })
                Iris.Checkbox({"Footsteps"}, { isChecked = S.disableFootsteps })

                Iris.Checkbox({"Drop To Floor"}, { isChecked = S.floorDropEnabled })
                if not isMobile then
                    Iris.InputText({"Drop Key"}, { text = S.floorDropKey })
                    Iris.ComboArray({"Drop Mode"}, { index = S.floorDropMode }, { "Hold", "Toggle" })
                end

                Iris.Checkbox({"Disable Animate"}, { isChecked = S.disableAnimate })

                Iris.Tree({"Custom Animation Loader"})
                do
                    Iris.InputText({"Asset ID"}, { text = S.animLoaderId })
                    Iris.SliderNum({"Speed", 0.1, 0, 10}, { number = S.animLoaderSpeed })
                    Iris.Checkbox({"Overlay"}, { isChecked = S.animLoaderOverlay })

                    if Iris.Button({"Play Animation"}).clicked() then
                        task.spawn(loadCustomAnimation)
                    end
                    if Iris.Button({"Stop Animation"}).clicked() then
                        stopCustomAnimation()
                    end
                end
                Iris.End()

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
                    if not isMobile then
                        Iris.InputText({"Key"}, { text = S.flyKey })
                        Iris.ComboArray({"Mode"}, { index = S.flyMode }, { "Toggle", "Hold" })
                    end
                    Iris.SliderNum({"Speed", 1, 5, 500}, { number = S.flySpeed })
                    Iris.Text({"WASD: move | Space: up | Ctrl/Shift: down"})
                end
                Iris.End()

                Iris.Tree({"Noclip"})
                do
                    Iris.Checkbox({"Enable"}, { isChecked = S.noclipEnabled })
                    if not isMobile then
                        Iris.InputText({"Key"}, { text = S.noclipKey })
                        Iris.ComboArray({"Mode"}, { index = S.noclipMode }, { "Toggle", "Hold" })
                    end
                    Iris.Text({"Walk through walls"})
                end
                Iris.End()

                Iris.Tree({"Freecam"})
                do
                    Iris.Checkbox({"Enable"}, { isChecked = S.freecamEnabled })
                    if not isMobile then
                        Iris.InputText({"Key"}, { text = S.freecamKey })
                        Iris.ComboArray({"Mode"}, { index = S.freecamMode }, { "Toggle", "Hold" })
                    end
                    Iris.Text({"WASD/QE/Up/Down: move | Shift: slow | Mouse: pan"})
                end
                Iris.End()

                Iris.Tree({"Inventory Buttons"})
                do
                    Iris.Checkbox({"Drop All (slots 1-30)"}, { isChecked = S.dropAllButton })
                    Iris.Checkbox({"Drop Inventory (slots 7-24)"}, { isChecked = S.dropInvButton })
                    Iris.Text({"Creates buttons near SortMine"})
                end
                Iris.End()
            end
            Iris.End()

            Iris.CollapsingHeader({"Config"})
            do
                Iris.InputText({"New Config Name"}, { text = S.configName })
                if Iris.Button({"Save"}).clicked() then
                    local n = S.configName:get()
                    if n and n ~= "" then task.spawn(function() saveConfig(n) end) end
                end
                if Iris.Button({"Refresh"}).clicked() then
                    task.spawn(function() S.configList:set(getConfigs()) end)
                end

                Iris.Separator()
                Iris.Text({"--- Load Config ---"})
                local list = S.configList:get()
                local combo = Iris.ComboArray({"Available Configs"}, { index = S.selectedConfig }, list)
                if combo.closed() then
                    local sel = S.selectedConfig:get()
                    if sel and sel ~= "" then task.spawn(function() loadConfig(sel) end) end
                end

                Iris.Separator()
                Iris.Text({"--- Manage Selected ---"})
                local sel = S.selectedConfig:get()
                local hasSel = sel and sel ~= "" and configExists(sel)
                if not hasSel then
                    Iris.Text({"No config selected"})
                else
                    Iris.Text({"Selected: " .. sel})
                    Iris.InputText({"Rename To"}, { text = S.renameName })
                    if Iris.Button({"Rename"}).clicked() then
                        local newName = S.renameName:get()
                        if newName and newName ~= "" and newName ~= sel then
                            task.spawn(function()
                                if renameConfig(sel, newName) then S.renameName:set("") end
                            end)
                        end
                    end
                    if Iris.Button({"Duplicate"}).clicked() then
                        task.spawn(function() duplicateConfig(sel) end)
                    end

                    Iris.Separator()
                    local now = os.clock()
                    local isPending = deleteConfirm.pending == sel and (now - deleteConfirm.at) < 3
                    if isPending then
                        Iris.PushConfig({ TextColor = Color3.fromRGB(255, 200, 50) })
                        Iris.Text({"Click again to confirm delete"})
                        Iris.PopConfig()
                    end
                    if Iris.Button({isPending and "Confirm Delete" or "Delete"}).clicked() then
                        if isPending then
                            task.spawn(function() deleteConfig(sel) end)
                            deleteConfirm.pending = nil
                            deleteConfirm.at = 0
                        else
                            deleteConfirm.pending = sel
                            deleteConfirm.at = now
                        end
                    end
                end
                Iris.Separator()
                Iris.Text({"Total: " .. tostring(#list) .. " config(s)"})
            end
            Iris.End()

            Iris.CollapsingHeader({"Settings"})
            do
                local ts = Iris.ComboArray({"Theme"}, { index = S.theme }, { "Black", "White", "Purple", "Blue", "Red" })
                if ts.closed() then
                    local sel = S.theme:get()
                    if sel and Themes[sel] then Iris.UpdateGlobalConfig(Themes[sel]) end
                end
                Iris.Checkbox({"Custom Cursor"}, { isChecked = S.cursorEnabled })
                Iris.ComboArray({"Cursor Style"}, { index = S.cursorStyle }, { "Crosshair", "Dot" })
                Iris.InputColor3({"Cursor Color"}, { color = S.cursorColor })
                Iris.SliderNum({"Cursor Size", 1, 1, 20}, { number = S.cursorSize })
                if not isMobile then Iris.InputText({"Toggle Key"}, { text = S.toggleKey }) end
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
                    S.guiVisible:set(false)
                    S.watermarkVisible:set(false)
                    task.defer(unloadGui)
                end
            end
            Iris.End()
        end
        Iris.End()
    end

    if mainWindow and mainWindow.closed and mainWindow.closed() then
        S.guiVisible:set(false)
        S.watermarkVisible:set(false)
        task.defer(unloadGui)
    end

    if S.watermarkVisible:get() then
        Iris.Window({"Bismuth | Overlay"}, { size = Iris.State(Vector2.new(360, 820)), position = Iris.State(Vector2.new(20, 20)) })
        do
            Iris.Text({HubName .. " " .. Version})
            Iris.Separator()

            Iris.Text({"--- Status ---"})
            Iris.PushConfig({ TextColor = FireRemote and Color3.fromRGB(0, 255, 0) or Color3.fromRGB(255, 50, 50) })
            Iris.Text({"Fire Remote: " .. (FireRemote and "OK" or "MISSING")})
            Iris.PopConfig()
            Iris.PushConfig({ TextColor = HitRemote and Color3.fromRGB(0, 255, 0) or Color3.fromRGB(255, 50, 50) })
            Iris.Text({"Hit Remote: " .. (HitRemote and "OK" or "MISSING")})
            Iris.PopConfig()
            Iris.PushConfig({ TextColor = BowFire and Color3.fromRGB(0, 255, 0) or Color3.fromRGB(255, 50, 50) })
            Iris.Text({"Bow Remote: " .. (BowFire and "OK" or "MISSING")})
            Iris.PopConfig()
            Iris.PushConfig({ TextColor = DoubleBarrelFire and Color3.fromRGB(0, 255, 0) or Color3.fromRGB(255, 50, 50) })
            Iris.Text({"Double Barrel Fire: " .. (DoubleBarrelFire and "OK" or "MISSING")})
            Iris.PopConfig()
            Iris.PushConfig({ TextColor = DoubleBarrelHit and Color3.fromRGB(0, 255, 0) or Color3.fromRGB(255, 50, 50) })
            Iris.Text({"Double Barrel Hit: " .. (DoubleBarrelHit and "OK" or "MISSING")})
            Iris.PopConfig()
            Iris.PushConfig({ TextColor = SwingRemote and Color3.fromRGB(0, 255, 0) or Color3.fromRGB(255, 50, 50) })
            Iris.Text({"Swing Remote: " .. (SwingRemote and "OK" or "MISSING")})
            Iris.PopConfig()
            local ping = getPingSeconds() * 1000
            Iris.Text({string.format("Ping: %.0fms (one-way %.0fms)", ping, ping * 0.5)})
            Iris.Text({"Platform: " .. (isMobile and "Mobile" or "PC")})

            Iris.Separator()
            Iris.Text({"--- Ballistics ---"})
            Iris.Text({"Bullet Speed: " .. tostring(BULLET_SPEED) .. " studs/s"})
            Iris.Text({"Bow Speed: " .. tostring(BOW_SPEED) .. " studs/s"})
            Iris.Text({"Bow Gravity: " .. tostring(BOW_GRAVITY)})

            Iris.Separator()
            Iris.Text({"--- Aimbot ---"})
            Iris.PushConfig({ TextColor = S.aimbot:get() and Color3.fromRGB(0, 255, 0) or Color3.fromRGB(255, 50, 50) })
            Iris.Text({"Enabled [" .. S.aimbotKey:get() .. "]: " .. (S.aimbot:get() and "ON" or "OFF")})
            Iris.PopConfig()
            Iris.Text({"  Mode: " .. S.aimbotMode:get() .. " | Part: " .. S.aimPart:get()})
            Iris.Text({"  FOV: " .. tostring(S.fovAim:get()) .. " | Max Dist: " .. tostring(S.aimbotMaxDistance:get())})
            Iris.Text({"  Smoothness: " .. string.format("%.3f", S.aimbotSmoothness:get())})
            Iris.Text({"  Prediction: " .. S.aimbotPrediction:get() .. (S.aimbotPrediction:get() == "manual" and (" | Time: " .. tostring(S.aimbotPredictionTime:get()) .. "s") or "")})
            Iris.Text({"  Team Check: " .. (S.teamCheck:get() and "ON" or "OFF") .. " | Wall Check: " .. (S.wallCheck:get() and "ON" or "OFF")})

            Iris.Separator()
            Iris.Text({"--- Silent Aim ---"})
            Iris.PushConfig({ TextColor = S.silentAim:get() and Color3.fromRGB(0, 255, 0) or Color3.fromRGB(255, 50, 50) })
            Iris.Text({"Enabled [" .. S.silentAimKey:get() .. "]: " .. (S.silentAim:get() and "ON" or "OFF")})
            Iris.PopConfig()
            Iris.Text({"  Weapon: " .. tostring(getEquippedWeaponType() or "none")})
            Iris.Text({"  Mode: " .. S.silentAimMode:get() .. " | Part: " .. S.silentAimPart:get()})
            Iris.Text({"  FOV: " .. tostring(S.silentAimFov:get()) .. " | Max Dist: " .. tostring(S.silentAimMaxDistance:get())})
            Iris.Text({"  Auto Fire: " .. (S.silentAimAutoFire:get() and "ON" or "OFF") .. " | Rate: " .. tostring(S.silentAimFireRate:get()) .. " shots/s"})
            Iris.Text({"  Seed: " .. tostring(S.silentAimSeed:get())})
            Iris.Text({"  Prediction: " .. S.silentAimPrediction:get() .. (S.silentAimPrediction:get() == "manual" and (" | Time: " .. tostring(S.silentAimPredictionTime:get()) .. "s") or "")})
            Iris.Text({"  Team Check: " .. (S.silentAimTeamCheck:get() and "ON" or "OFF") .. " | Wall Check: " .. (S.silentAimWallCheck:get() and "ON" or "OFF")})
            Iris.PushConfig({ TextColor = S.silentAimSound:get() and Color3.fromRGB(0, 255, 0) or Color3.fromRGB(255, 50, 50) })
            Iris.Text({"  Sound: " .. (S.silentAimSound:get() and ("ON (" .. tostring(S.silentAimSoundId:get()) .. ")") or "OFF")})
            Iris.PopConfig()

            Iris.Separator()
            Iris.Text({"--- Trigger Bot ---"})
            Iris.PushConfig({ TextColor = S.triggerBot:get() and Color3.fromRGB(0, 255, 0) or Color3.fromRGB(255, 50, 50) })
            Iris.Text({"Enabled [" .. S.triggerBotKey:get() .. "]: " .. (S.triggerBot:get() and "ON" or "OFF")})
            Iris.PopConfig()
            Iris.Text({"  Part: " .. S.triggerBotPart:get() .. " | FOV: " .. tostring(S.triggerBotFov:get())})
            Iris.Text({"  Delay: " .. tostring(S.triggerBotDelay:get()) .. "ms | Seed: " .. tostring(S.triggerBotSeed:get())})
            Iris.Text({"  Prediction: " .. S.triggerBotPrediction:get()})
            Iris.Text({"  Team Check: " .. (S.triggerBotTeamCheck:get() and "ON" or "OFF") .. " | Wall Check: " .. (S.triggerBotWallCheck:get() and "ON" or "OFF")})

            Iris.Separator()
            Iris.Text({"--- Ray Visualizer ---"})
            Iris.PushConfig({ TextColor = S.showRay:get() and Color3.fromRGB(0, 255, 0) or Color3.fromRGB(255, 50, 50) })
            Iris.Text({"Show Ray: " .. (S.showRay:get() and "ON" or "OFF")})
            Iris.PopConfig()
            local rc = S.rayColor:get()
            Iris.Text({"  Duration: " .. tostring(S.rayLength:get()) .. "s"})
            Iris.Text({string.format("  Color: RGB(%d, %d, %d)", math.floor(rc.R * 255), math.floor(rc.G * 255), math.floor(rc.B * 255))})

            Iris.Separator()
            Iris.Text({"--- Auto Farm ---"})
            Iris.PushConfig({ TextColor = S.autoFarm:get() and Color3.fromRGB(0, 255, 0) or Color3.fromRGB(255, 50, 50) })
            Iris.Text({"Enabled: " .. (S.autoFarm:get() and "ON" or "OFF")})
            Iris.PopConfig()
            Iris.Text({"  Max Dist: " .. tostring(S.autoFarmDistance:get())})
            Iris.Text({"  Delay: " .. string.format("%.2fs", S.autoFarmDelay:get())})
            Iris.Text({"  Show Target: " .. (S.autoFarmShowTarget:get() and "ON" or "OFF")})

            Iris.Separator()
            Iris.Text({"--- ESP Players ---"})
            Iris.PushConfig({ TextColor = S.espPlayers:get() and Color3.fromRGB(0, 255, 0) or Color3.fromRGB(255, 50, 50) })
            Iris.Text({"Players ESP: " .. (S.espPlayers:get() and "ON" or "OFF")})
            Iris.PopConfig()
            Iris.Text({"  Max Distance: " .. tostring(S.espMaxDistance:get())})
            Iris.Text({"  Box: " .. (S.espBox:get() and "ON" or "OFF") .. " | Skel: " .. (S.espSkeleton:get() and "ON" or "OFF")})
            Iris.Text({"  Tracers: " .. (S.espTracers:get() and "ON" or "OFF") .. " | Origin: " .. S.espTracerOrigin:get()})
            Iris.Text({"  Name: " .. (S.espName:get() and "ON" or "OFF") .. " | Weapon: " .. (S.espWeapon:get() and "ON" or "OFF")})
            Iris.Text({"  Health: " .. (S.espHealth:get() and "ON" or "OFF") .. " | Dist: " .. (S.espDistance:get() and "ON" or "OFF")})
            Iris.Text({"  Team Count: " .. tostring(#S.teamPlayers:get())})

            Iris.Separator()
            Iris.Text({"--- Xray ---"})
            Iris.PushConfig({ TextColor = S.espXray:get() and Color3.fromRGB(0, 255, 0) or Color3.fromRGB(255, 50, 50) })
            Iris.Text({"Enabled [" .. S.espXrayKey:get() .. "]: " .. (S.espXray:get() and "ON" or "OFF")})
            Iris.PopConfig()
            Iris.Text({"  Mode: " .. S.espXrayMode:get() .. " | Transparency: " .. tostring(S.espXrayTransparency:get())})
            Iris.Text({"  Xray Distance: " .. tostring(S.espXrayDistance:get())})

            Iris.Separator()
            Iris.Text({"--- Resource ESP ---"})
            Iris.PushConfig({ TextColor = S.espResources:get() and Color3.fromRGB(0, 255, 0) or Color3.fromRGB(255, 50, 50) })
            Iris.Text({"Enabled: " .. (S.espResources:get() and "ON" or "OFF")})
            Iris.PopConfig()
            Iris.Text({"  Box: " .. (S.espResBox:get() and "ON" or "OFF") .. " | Name: " .. (S.espResName:get() and "ON" or "OFF") .. " | Dist: " .. (S.espResDistance:get() and "ON" or "OFF")})
            Iris.Text({"  Highlight: " .. (S.espResHighlight:get() and "ON" or "OFF")})
            Iris.Text({"  HL Fill: " .. tostring(S.espResHighlightFillTransparency:get()) .. " | HL Outline: " .. tostring(S.espResHighlightOutlineTransparency:get())})
            Iris.Text({"  Max Distance: " .. tostring(S.espResMaxDistance:get())})

            Iris.Separator()
            Iris.Text({"--- Lighting & Camera ---"})
            Iris.PushConfig({ TextColor = S.fullbright:get() and Color3.fromRGB(0, 255, 0) or Color3.fromRGB(255, 50, 50) })
            Iris.Text({"Fullbright: " .. (S.fullbright:get() and "ON" or "OFF")})
            Iris.PopConfig()
            Iris.PushConfig({ TextColor = S.noFog:get() and Color3.fromRGB(0, 255, 0) or Color3.fromRGB(255, 50, 50) })
            Iris.Text({"No Fog: " .. (S.noFog:get() and "ON" or "OFF")})
            Iris.PopConfig()
            Iris.PushConfig({ TextColor = S.fovEnabled:get() and Color3.fromRGB(0, 255, 0) or Color3.fromRGB(255, 50, 50) })
            Iris.Text({"FOV Changer: " .. (S.fovEnabled:get() and ("ON (" .. tostring(S.fovValue:get()) .. ")") or "OFF")})
            Iris.PopConfig()
            Iris.PushConfig({ TextColor = S.zoomEnabled:get() and Color3.fromRGB(0, 255, 0) or Color3.fromRGB(255, 50, 50) })
            Iris.Text({"Zoom [" .. S.zoomKey:get() .. "]: " .. (S.zoomEnabled:get() and ("ON (" .. tostring(S.zoomAmount:get()) .. ")") or "OFF")})
            Iris.PopConfig()
            Iris.PushConfig({ TextColor = S.longNeck:get() and Color3.fromRGB(0, 255, 0) or Color3.fromRGB(255, 50, 50) })
            Iris.Text({"Long Neck: " .. (S.longNeck:get() and ("ON (" .. tostring(S.longNeckHeight:get()) .. ")") or "OFF")})
            Iris.PopConfig()
            Iris.PushConfig({ TextColor = S.disableJumpLimiter:get() and Color3.fromRGB(0, 255, 0) or Color3.fromRGB(255, 50, 50) })
            Iris.Text({"Jump Limiter: " .. (S.disableJumpLimiter:get() and "OFF" or "ACTIVE")})
            Iris.PopConfig()
            Iris.PushConfig({ TextColor = S.disableFootsteps:get() and Color3.fromRGB(0, 255, 0) or Color3.fromRGB(255, 50, 50) })
            Iris.Text({"Footsteps: " .. (S.disableFootsteps:get() and "OFF" or "ACTIVE")})
            Iris.PopConfig()

            Iris.Separator()
            Iris.Text({"--- Movement ---"})
            local flyPerm = S.flyEnabled:get()
            local flyOn = flyPerm and S.flyActive:get()
            local flyCol = flyOn and Color3.fromRGB(0, 255, 0) or (flyPerm and Color3.fromRGB(255, 255, 0) or Color3.fromRGB(255, 50, 50))
            Iris.PushConfig({ TextColor = flyCol })
            Iris.Text({"Fly [" .. S.flyKey:get() .. "]: " .. (flyOn and ("ON (" .. tostring(S.flySpeed:get()) .. ")") or (flyPerm and "READY" or "OFF"))})
            Iris.PopConfig()
            Iris.Text({"  Mode: " .. S.flyMode:get()})

            local ncPerm = S.noclipEnabled:get()
            local ncOn = ncPerm and S.noclipActive:get()
            local ncCol = ncOn and Color3.fromRGB(0, 255, 0) or (ncPerm and Color3.fromRGB(255, 255, 0) or Color3.fromRGB(255, 50, 50))
            Iris.PushConfig({ TextColor = ncCol })
            Iris.Text({"Noclip [" .. S.noclipKey:get() .. "]: " .. (ncOn and "ON" or (ncPerm and "READY" or "OFF"))})
            Iris.PopConfig()
            Iris.Text({"  Mode: " .. S.noclipMode:get()})

            Iris.Separator()
            Iris.Text({"--- Settings ---"})
            Iris.Text({"Theme: " .. S.theme:get()})
            Iris.Text({"Cursor: " .. S.cursorStyle:get() .. " | Size: " .. tostring(S.cursorSize:get()) .. " | Enabled: " .. (S.cursorEnabled:get() and "ON" or "OFF")})
            Iris.Text({"Toggle Key: " .. S.toggleKey:get()})
            Iris.Text({"Config: " .. S.configName:get() .. " (" .. tostring(#S.configList:get()) .. " saved)"})
            Iris.Text({"GUI Visible: " .. (S.guiVisible:get() and "ON" or "OFF")})
        end
        Iris.End()
    end
end

local _closeWatcherFired = false
local _wasGuiVisible = S.guiVisible:get()
Iris:Connect(function()
    local nowVis = S.guiVisible:get()
    if _wasGuiVisible and not nowVis and not _closeWatcherFired then
        _closeWatcherFired = true
        task.defer(function()
            S.watermarkVisible:set(false)
            unloadGui()
        end)
    end
    _wasGuiVisible = nowVis
end)

Iris:Connect(launch)
