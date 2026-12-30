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
            if obj:IsA("ScreenGui") and type(obj.Name) == "string" and obj.Name:lower():find("rayfield") then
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

local Version = "2.1 Private"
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

local Rayfield = loadstring(game:HttpGet("https://sirius.menu/rayfield"))()

local function State(initial)
    local t = { value = initial }
    function t:get() return self.value end
    function t:set(v) self.value = v end
    return t
end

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
    aimbot = State(false),
    aimbotKey = State("E"),
    aimPart = State("Head"),
    fovAim = State(120),
    fovColor = State(Color3.fromRGB(255, 255, 255)),
    fovRainbow = State(false),
    teamCheck = State(false),
    wallCheck = State(false),
    aimbotSmoothness = State(0),
    aimbotPrediction = State("auto"),
    aimbotPredictionTime = State(0.1),
    aimbotMode = State("Hold"),
    aimbotMaxDistance = State(1000),

    silentAim = State(false),
    silentAimKey = State("Q"),
    silentAimPart = State("Head"),
    silentAimFov = State(200),
    silentAimMaxDistance = State(1200),
    silentAimTeamCheck = State(true),
    silentAimWallCheck = State(false),
    silentAimMode = State("Hold"),
    silentAimAutoFire = State(true),
    silentAimFireRate = State(8),
    silentAimPrediction = State("auto"),
    silentAimPredictionTime = State(0.25),
    silentAimSeed = State("auto"),
    silentAimSound = State(true),
    silentAimSoundId = State("138656262630730"),
    silentAimSoundVolume = State(1),

    triggerBot = State(false),
    triggerBotKey = State("T"),
    triggerBotPart = State("Head"),
    triggerBotFov = State(6),
    triggerBotTeamCheck = State(true),
    triggerBotWallCheck = State(true),
    triggerBotDelay = State(50),
    triggerBotSeed = State("auto"),
    triggerBotPrediction = State("auto"),

    noFog = State(false),
    fullbright = State(false),
    showRay = State(true),
    rayColor = State(Color3.fromRGB(255, 190, 70)),
    rayLength = State(1.5),

    skyboxEnabled = State(false),
    skyboxPreset = State("Standard"),

    autoFarm = State(false),
    autoFarmDistance = State(20),
    autoFarmDelay = State(0.15),
    autoFarmShowTarget = State(true),

    longNeck = State(false),
    longNeckHeight = State(10),

    flyEnabled = State(false),
    flyKey = State("G"),
    flySpeed = State(60),
    flyActive = State(false),
    flyMode = State("Toggle"),

    noclipEnabled = State(false),
    noclipKey = State("N"),
    noclipActive = State(false),
    noclipMode = State("Toggle"),

    floorDropEnabled = State(false),
    floorDropKey = State("H"),
    floorDropMode = State("Hold"),

    disableJumpLimiter = State(false),
    disableFootsteps = State(false),
    disableAnimate = State(false),

    animLoaderId = State(""),
    animLoaderSpeed = State(1),
    animLoaderOverlay = State(false),

    cursorEnabled = State(not isMobile),
    cursorStyle = State("Crosshair"),
    cursorColor = State(Color3.fromRGB(255, 255, 255)),
    cursorSize = State(5),

    freecamEnabled = State(false),
    freecamKey = State("F"),
    freecamMode = State("Toggle"),
    freecamActive = State(false),

    espResources = State(false),
    espResBox = State(true),
    espResName = State(true),
    espResDistance = State(true),
    espResHighlight = State(true),
    espResHighlightFillTransparency = State(0.8),
    espResHighlightOutlineTransparency = State(0),
    espResColorTrees = State(Color3.fromRGB(0, 255, 0)),
    espResColorStone = State(Color3.fromRGB(180, 180, 180)),
    espResColorMetal = State(Color3.fromRGB(255, 165, 0)),
    espResColorSulfur = State(Color3.fromRGB(255, 255, 0)),
    espResColorHQ = State(Color3.fromRGB(0, 200, 255)),
    espResColorHQMore = State(Color3.fromRGB(255, 0, 200)),
    espResColorOther = State(Color3.fromRGB(150, 150, 255)),
    espResMaxDistance = State(300),

    espPlayers = State(false),
    espMaxDistance = State(500),
    espXray = State(false),
    espXrayKey = State("X"),
    espXrayDistance = State(1000),
    espXrayTransparency = State(0.5),
    espXrayFillTransparency = State(0.85),
    espXrayOutlineTransparency = State(0),
    espXrayMode = State("Hold"),
    espBox = State(false),
    espBoxColor = State(Color3.fromRGB(255, 255, 255)),
    espBoxUseESP = State(true),

    espSkeleton = State(false),
    espSkeletonColor = State(Color3.fromRGB(255, 255, 255)),
    espSkeletonUseESP = State(true),

    espTracers = State(false),
    espTracerColor = State(Color3.fromRGB(255, 255, 255)),
    espTracerUseESP = State(true),
    espTracerOrigin = State("Bottom"),

    espName = State(false),
    espWeapon = State(false),
    espHealth = State(false),
    espDistance = State(false),

    fovEnabled = State(false),
    fovValue = State(80),

    zoomEnabled = State(false),
    zoomKey = State("Z"),
    zoomAmount = State(80),
    zoomMode = State("Hold"),

    espColor = State(Color3.fromRGB(255, 0, 0)),
    sleeperColor = State(Color3.fromRGB(0, 0, 255)),
    teamColor = State(Color3.fromRGB(0, 255, 0)),
    teamPlayers = State({}),
    teamNick = State(""),

    dropAllButton = State(false),
    dropInvButton = State(false),

    theme = State("Purple"),
    uiScale = State(1),
    toggleKey = State("RightShift"),
    guiVisible = State(true),
    watermarkVisible = State(false),

    configName = State("default"),
    renameName = State(""),
    configList = State({}),
    selectedConfig = State(""),
}

local Themes = {
    Black = { WindowBgColor = Color3.fromRGB(0, 0, 0), WindowBgTransparency = 0, TitleBgColor = Color3.fromRGB(10, 10, 10), TitleBgActiveColor = Color3.fromRGB(40, 40, 40), ButtonColor = Color3.fromRGB(30, 30, 30), ButtonTransparency = 0, ButtonHoveredColor = Color3.fromRGB(60, 60, 60), ButtonHoveredTransparency = 0, ButtonActiveColor = Color3.fromRGB(90, 90, 90), ButtonActiveTransparency = 0, FrameBgColor = Color3.fromRGB(15, 15, 15), FrameBgTransparency = 0, FrameBgHoveredColor = Color3.fromRGB(35, 35, 35), FrameBgActiveColor = Color3.fromRGB(50, 50, 50), CheckMarkColor = Color3.fromRGB(255, 255, 255), SliderGrabColor = Color3.fromRGB(200, 200, 200), SliderGrabActiveColor = Color3.fromRGB(255, 255, 255), HeaderColor = Color3.fromRGB(25, 25, 25), HeaderHoveredColor = Color3.fromRGB(50, 50, 50), HeaderActiveColor = Color3.fromRGB(80, 80, 80), TabColor = Color3.fromRGB(20, 20, 20), TabActiveColor = Color3.fromRGB(60, 60, 60), SeparatorColor = Color3.fromRGB(50, 50, 50), SeparatorTransparency = 0, BorderColor = Color3.fromRGB(80, 80, 80), BorderActiveColor = Color3.fromRGB(255, 255, 255), TextColor = Color3.fromRGB(255, 255, 255), TextTransparency = 0 },
    White = { WindowBgColor = Color3.fromRGB(245, 245, 245), WindowBgTransparency = 0, TitleBgColor = Color3.fromRGB(235, 235, 235), TitleBgActiveColor = Color3.fromRGB(210, 210, 210), ButtonColor = Color3.fromRGB(220, 220, 220), ButtonTransparency = 0, ButtonHoveredColor = Color3.fromRGB(200, 200, 200), ButtonHoveredTransparency = 0, ButtonActiveColor = Color3.fromRGB(180, 180, 180), ButtonActiveTransparency = 0, FrameBgColor = Color3.fromRGB(255, 255, 255), FrameBgTransparency = 0, FrameBgHoveredColor = Color3.fromRGB(230, 230, 230), FrameBgActiveColor = Color3.fromRGB(200, 200, 200), CheckMarkColor = Color3.fromRGB(50, 50, 50), SliderGrabColor = Color3.fromRGB(150, 150, 150), SliderGrabActiveColor = Color3.fromRGB(100, 100, 100), HeaderColor = Color3.fromRGB(230, 230, 230), HeaderHoveredColor = Color3.fromRGB(210, 210, 210), HeaderActiveColor = Color3.fromRGB(190, 190, 190), TabColor = Color3.fromRGB(230, 230, 230), TabActiveColor = Color3.fromRGB(190, 190, 190), SeparatorColor = Color3.fromRGB(200, 200, 200), SeparatorTransparency = 0, BorderColor = Color3.fromRGB(180, 180, 180), BorderActiveColor = Color3.fromRGB(100, 100, 100), TextColor = Color3.fromRGB(20, 20, 20), TextTransparency = 0 },
    Purple = { WindowBgColor = Color3.fromRGB(20, 10, 30), WindowBgTransparency = 0.05, TitleBgColor = Color3.fromRGB(30, 15, 45), TitleBgActiveColor = Color3.fromRGB(150, 50, 255), ButtonColor = Color3.fromRGB(150, 50, 255), ButtonTransparency = 0.6, ButtonHoveredColor = Color3.fromRGB(180, 80, 255), ButtonHoveredTransparency = 0, ButtonActiveColor = Color3.fromRGB(120, 30, 200), ButtonActiveTransparency = 0, FrameBgColor = Color3.fromRGB(40, 25, 60), FrameBgTransparency = 0.5, FrameBgHoveredColor = Color3.fromRGB(70, 40, 100), FrameBgActiveColor = Color3.fromRGB(150, 50, 255), CheckMarkColor = Color3.fromRGB(200, 100, 255), SliderGrabColor = Color3.fromRGB(150, 50, 255), SliderGrabActiveColor = Color3.fromRGB(200, 100, 255), HeaderColor = Color3.fromRGB(150, 50, 255), HeaderHoveredColor = Color3.fromRGB(180, 80, 255), HeaderActiveColor = Color3.fromRGB(120, 30, 200), TabColor = Color3.fromRGB(45, 25, 70), TabActiveColor = Color3.fromRGB(150, 50, 255), SeparatorColor = Color3.fromRGB(150, 50, 255), SeparatorTransparency = 0.5, BorderColor = Color3.fromRGB(80, 40, 120), BorderActiveColor = Color3.fromRGB(200, 100, 255), TextColor = Color3.fromRGB(240, 230, 255), TextTransparency = 0 },
    Blue = { WindowBgColor = Color3.fromRGB(10, 15, 25), WindowBgTransparency = 0.05, TitleBgColor = Color3.fromRGB(15, 25, 40), TitleBgActiveColor = Color3.fromRGB(50, 150, 255), ButtonColor = Color3.fromRGB(50, 150, 255), ButtonTransparency = 0.6, ButtonHoveredColor = Color3.fromRGB(80, 180, 255), ButtonHoveredTransparency = 0, ButtonActiveColor = Color3.fromRGB(30, 110, 200), ButtonActiveTransparency = 0, FrameBgColor = Color3.fromRGB(25, 40, 60), FrameBgTransparency = 0.5, FrameBgHoveredColor = Color3.fromRGB(40, 70, 100), FrameBgActiveColor = Color3.fromRGB(50, 150, 255), CheckMarkColor = Color3.fromRGB(80, 180, 255), SliderGrabColor = Color3.fromRGB(50, 150, 255), SliderGrabActiveColor = Color3.fromRGB(80, 180, 255), HeaderColor = Color3.fromRGB(50, 150, 255), HeaderHoveredColor = Color3.fromRGB(80, 180, 255), HeaderActiveColor = Color3.fromRGB(30, 110, 200), TabColor = Color3.fromRGB(30, 50, 80), TabActiveColor = Color3.fromRGB(50, 150, 255), SeparatorColor = Color3.fromRGB(50, 150, 255), SeparatorTransparency = 0.5, BorderColor = Color3.fromRGB(40, 80, 120), BorderActiveColor = Color3.fromRGB(80, 180, 255), TextColor = Color3.fromRGB(220, 240, 255), TextTransparency = 0 },
    Red = { WindowBgColor = Color3.fromRGB(20, 10, 10), WindowBgTransparency = 0.05, TitleBgColor = Color3.fromRGB(30, 15, 15), TitleBgActiveColor = Color3.fromRGB(220, 50, 50), ButtonColor = Color3.fromRGB(220, 50, 50), ButtonTransparency = 0.6, ButtonHoveredColor = Color3.fromRGB(255, 80, 80), ButtonHoveredTransparency = 0, ButtonActiveColor = Color3.fromRGB(180, 30, 30), ButtonActiveTransparency = 0, FrameBgColor = Color3.fromRGB(50, 20, 20), FrameBgTransparency = 0.5, FrameBgHoveredColor = Color3.fromRGB(80, 40, 40), FrameBgActiveColor = Color3.fromRGB(220, 50, 50), CheckMarkColor = Color3.fromRGB(255, 80, 80), SliderGrabColor = Color3.fromRGB(220, 50, 50), SliderGrabActiveColor = Color3.fromRGB(255, 80, 80), HeaderColor = Color3.fromRGB(220, 50, 50), HeaderHoveredColor = Color3.fromRGB(255, 80, 80), HeaderActiveColor = Color3.fromRGB(180, 30, 30), TabColor = Color3.fromRGB(50, 20, 20), TabActiveColor = Color3.fromRGB(220, 50, 50), SeparatorColor = Color3.fromRGB(220, 50, 50), SeparatorTransparency = 0.5, BorderColor = Color3.fromRGB(100, 40, 40), BorderActiveColor = Color3.fromRGB(255, 80, 80), TextColor = Color3.fromRGB(255, 230, 230), TextTransparency = 0 }
}

local loadCustomAnimation, stopCustomAnimation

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
    pcall(function() if Rayfield and Rayfield.Destroy then Rayfield:Destroy() end end)
    pcall(function() if Window and Window.Destroy then Window:Destroy() end end)
    pcall(function()
        for _, p in ipairs({ game:GetService("CoreGui"), LocalPlayer:FindFirstChild("PlayerGui") }) do
            if p then
                for _, v in ipairs(p:GetChildren()) do
                    if v:IsA("ScreenGui") and (v.Name:lower():find("rayfield") or v.Name:lower():find("sirius")) then
                        v:Destroy()
                    end
                end
            end
        end
    end)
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
    if typeof(keyString) == "EnumItem" then
        keyString = keyString.Name
    end
    if type(keyString) ~= "string" or keyString == "" then return false end
    local ks = keyString:gsub("^Enum%.KeyCode%.", ""):gsub("^Enum%.UserInputType%.", "")
    local lower = ks:lower()
    if input.UserInputType == Enum.UserInputType.MouseButton1 and lower == "mousebutton1" then return true end
    if input.UserInputType == Enum.UserInputType.MouseButton2 and lower == "mousebutton2" then return true end
    if input.UserInputType == Enum.UserInputType.MouseButton3 and lower == "mousebutton3" then return true end
    if input.UserInputType == Enum.UserInputType.Keyboard then
        if input.KeyCode.Name:lower() == lower then return true end
        local ok, kc = pcall(function() return Enum.KeyCode[ks] end)
        if ok and kc and input.KeyCode == kc then return true end
        local ok2, kc2 = pcall(function() return Enum.KeyCode[ks:upper()] end)
        if ok2 and kc2 and input.KeyCode == kc2 then return true end
    end
    return false
end

local zoomHeld, zoomToggled = false, false
local defaultFov = 90
local floorDropHeld, floorDropToggled = false, false

cheat.utility.new_renderstepped(function()
    local cam = Workspace.CurrentCamera
    if not cam then return end
    if not defaultFov then defaultFov = cam.FieldOfView end

    if not S.zoomEnabled:get() then
        zoomToggled = false
        zoomHeld = false
    end

    local zoomActive
    if not S.zoomEnabled:get() then
        zoomActive = false
    elseif isMobile then
        zoomActive = true
    elseif S.zoomMode:get() == "Toggle" then
        zoomActive = zoomToggled
    else
        zoomActive = zoomHeld
    end

    if zoomActive then
        if cam.FieldOfView ~= S.zoomAmount:get() then
            cam.FieldOfView = S.zoomAmount:get()
        end
    elseif S.fovEnabled:get() then
        if cam.FieldOfView ~= S.fovValue:get() then
            cam.FieldOfView = S.fovValue:get()
        end
    else
        if cam.FieldOfView ~= defaultFov then
            cam.FieldOfView = defaultFov
        end
    end
end)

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
    aimbotHeld, aimbotToggled = false, false
    silentHeld, silentToggled = false, false
    triggerToggled = false
    zoomHeld, zoomToggled = false, false
    floorDropHeld, floorDropToggled = false, false
    xrayHeld, xrayToggled = false, false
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

-- RAYFIELD GUI --

local Window = Rayfield:CreateWindow({
    Name = "Bismuth",
    LoadingTitle = "Bismuth",
    LoadingSubtitle = Version,
    ConfigurationSaving = { Enabled = false },
    KeySystem = false,
})

task.spawn(function()
    for _ = 1, 100 do
        task.wait(0.1)
        local found = false
        for _, parent in ipairs({ game:GetService("CoreGui"), LocalPlayer:WaitForChild("PlayerGui") }) do
            if parent then
                for _, v in ipairs(parent:GetChildren()) do
                    if v:IsA("ScreenGui") and (v.Name:lower():find("rayfield") or v.Name:lower():find("sirius")) then
                        if v.ResetOnSpawn ~= false then v.ResetOnSpawn = false end
                        found = true
                    end
                end
            end
        end
        if found then break end
    end
end)

local uiElements = {}
local function reg(flag, obj)
    if flag then uiElements[flag] = obj end
    return obj
end

local function normalizeKey(k)
    if typeof(k) == "EnumItem" then return k.Name end
    if type(k) == "string" then
        return (k:gsub("^Enum%.KeyCode%.", ""):gsub("^Enum%.UserInputType%.", ""))
    end
    return nil
end

local function safeKey(stateObj)
    return function(k)
        local nk = normalizeKey(k)
        if nk and nk ~= "" then stateObj:set(nk) end
    end
end

local function cb(stateObj)
    return function(v) stateObj:set(v) end
end

local function dd(stateObj)
    return function(o)
        stateObj:set(type(o) == "table" and o[1] or o)
    end
end

local ChangeTab = Window:CreateTab("Changelogs", nil)
local AimTab    = Window:CreateTab("Aimbot", nil)
local VisualTab = Window:CreateTab("Visual", nil)
local EspTab    = Window:CreateTab("ESP", nil)
local FarmTab   = Window:CreateTab("Farm", nil)
local PlayerTab = Window:CreateTab("Player", nil)
local MiscTab   = Window:CreateTab("Misc", nil)
local SetTab    = Window:CreateTab("Settings", nil)

-- ═══════════════ CHANGELOGS ═══════════════
ChangeTab:CreateSection("Latest Changes")

ChangeTab:CreateParagraph({
    Title = "2.1 Private",
    Content = table.concat({
        "• Released as full version.",
        "• Switched to new gui, to reduce ui bugs.",
        "• Fixed little errors.",
    }, "\n"),
})



ChangeTab:CreateSection("Previous")

ChangeTab:CreateParagraph({
    Title = "2.0.3",
    Content = table.concat({
        "• Migrated the whole GUI from Iris to Rayfield.",
        "• Added a built-in Config Manager (save / load / delete).",
        "• Added Team Manager: pick players from the list or enter a nickname manually.",
        "• Added a live preview of the current team.",
        "• Fixed keybinds returning Enum strings after loading a config.",
        "• Fixed Hold mode not working for aimbot, silent aim, zoom, xray, freecam and floor drop.",
        "• Fixed Zoom and FOV logic; both are now independent and reset correctly after respawn.",
        "• Fixed GUI disappearing after character death (ResetOnSpawn = false).",
        "• Removed non-working Theme, UI Scale, Toggle Key, GUI Visible and Watermark controls.",
        "• Simplified the Config Manager: only Save / Load / Delete are left.",
    }, "\n"),
})

ChangeTab:CreateParagraph({
    Title = "2.x.x",
    Content = table.concat({
        "• Silent Aim now supports Bow, DoubleBarrel and regular Firearms.",
        "• Added ballistic prediction with auto / manual modes.",
        "• Added Trigger Bot with configurable delay and prediction.",
        "• Added X-Ray with Hold / Toggle modes.",
        "• Added Resource ESP with per-type colors and distance limits.",
        "• Added Auto Farm with target highlight.",
        "• Added Fly, Noclip, Freecam, Floor Drop and Long Neck.",
        "• Added Animation Loader with overlay option.",
    }, "\n"),
})

ChangeTab:CreateParagraph({
    Title = "1.x",
    Content = table.concat({
        "• Initial release based on Iris library.",
        "• Basic Aimbot, ESP, Lighting and Cursor features.",
        "• First version of the Team Manager.",
    }, "\n"),
})

AimTab:CreateSection("Aimbot")
reg("aimbot", AimTab:CreateToggle({ Name = "Enable Aimbot", CurrentValue = S.aimbot:get(), Flag = "aimbot", Callback = cb(S.aimbot) }))
reg("aimbotKey", AimTab:CreateKeybind({ Name = "Aimbot Key", CurrentKeybind = normalizeKey(S.aimbotKey:get()) or "E", HoldToInteract = false, Flag = "aimbotKey", Callback = safeKey(S.aimbotKey) }))
reg("aimbotMode", AimTab:CreateDropdown({ Name = "Aimbot Mode", Options = {"Hold","Toggle"}, CurrentOption = {S.aimbotMode:get()}, Flag = "aimbotMode", Callback = dd(S.aimbotMode) }))
reg("aimPart", AimTab:CreateDropdown({ Name = "Aim Part", Options = {"Head","Torso"}, CurrentOption = {S.aimPart:get()}, Flag = "aimPart", Callback = dd(S.aimPart) }))
reg("fovAim", AimTab:CreateSlider({ Name = "FOV", Range = {0, 800}, Increment = 1, CurrentValue = S.fovAim:get(), Flag = "fovAim", Callback = cb(S.fovAim) }))
reg("fovColor", AimTab:CreateColorPicker({ Name = "FOV Color", Color = S.fovColor:get(), Flag = "fovColor", Callback = cb(S.fovColor) }))
reg("fovRainbow", AimTab:CreateToggle({ Name = "FOV Rainbow", CurrentValue = S.fovRainbow:get(), Flag = "fovRainbow", Callback = cb(S.fovRainbow) }))
reg("aimbotMaxDistance", AimTab:CreateSlider({ Name = "Max Distance", Range = {50, 5000}, Increment = 10, CurrentValue = S.aimbotMaxDistance:get(), Flag = "aimbotMaxDistance", Callback = cb(S.aimbotMaxDistance) }))
reg("aimbotSmoothness", AimTab:CreateSlider({ Name = "Smoothness", Range = {0, 1}, Increment = 0.01, CurrentValue = S.aimbotSmoothness:get(), Flag = "aimbotSmoothness", Callback = cb(S.aimbotSmoothness) }))
reg("aimbotPrediction", AimTab:CreateDropdown({ Name = "Prediction", Options = {"auto","manual"}, CurrentOption = {S.aimbotPrediction:get()}, Flag = "aimbotPrediction", Callback = dd(S.aimbotPrediction) }))
reg("aimbotPredictionTime", AimTab:CreateSlider({ Name = "Prediction Time", Range = {0, 1}, Increment = 0.01, CurrentValue = S.aimbotPredictionTime:get(), Flag = "aimbotPredictionTime", Callback = cb(S.aimbotPredictionTime) }))
reg("teamCheck", AimTab:CreateToggle({ Name = "Team Check", CurrentValue = S.teamCheck:get(), Flag = "teamCheck", Callback = cb(S.teamCheck) }))
reg("wallCheck", AimTab:CreateToggle({ Name = "Wall Check", CurrentValue = S.wallCheck:get(), Flag = "wallCheck", Callback = cb(S.wallCheck) }))

AimTab:CreateSection("Silent Aim")
reg("silentAim", AimTab:CreateToggle({ Name = "Enable Silent Aim", CurrentValue = S.silentAim:get(), Flag = "silentAim", Callback = cb(S.silentAim) }))
reg("silentAimKey", AimTab:CreateKeybind({ Name = "Silent Aim Key", CurrentKeybind = normalizeKey(S.silentAimKey:get()) or "Q", HoldToInteract = false, Flag = "silentAimKey", Callback = safeKey(S.silentAimKey) }))
reg("silentAimMode", AimTab:CreateDropdown({ Name = "Silent Mode", Options = {"Hold","Toggle"}, CurrentOption = {S.silentAimMode:get()}, Flag = "silentAimMode", Callback = dd(S.silentAimMode) }))
reg("silentAimPart", AimTab:CreateDropdown({ Name = "Silent Aim Part", Options = {"Head","Torso"}, CurrentOption = {S.silentAimPart:get()}, Flag = "silentAimPart", Callback = dd(S.silentAimPart) }))
reg("silentAimFov", AimTab:CreateSlider({ Name = "Silent FOV", Range = {0, 800}, Increment = 1, CurrentValue = S.silentAimFov:get(), Flag = "silentAimFov", Callback = cb(S.silentAimFov) }))
reg("silentAimMaxDistance", AimTab:CreateSlider({ Name = "Silent Max Distance", Range = {50, 5000}, Increment = 10, CurrentValue = S.silentAimMaxDistance:get(), Flag = "silentAimMaxDistance", Callback = cb(S.silentAimMaxDistance) }))
reg("silentAimTeamCheck", AimTab:CreateToggle({ Name = "Silent Team Check", CurrentValue = S.silentAimTeamCheck:get(), Flag = "silentAimTeamCheck", Callback = cb(S.silentAimTeamCheck) }))
reg("silentAimWallCheck", AimTab:CreateToggle({ Name = "Silent Wall Check", CurrentValue = S.silentAimWallCheck:get(), Flag = "silentAimWallCheck", Callback = cb(S.silentAimWallCheck) }))
reg("silentAimAutoFire", AimTab:CreateToggle({ Name = "Auto Fire", CurrentValue = S.silentAimAutoFire:get(), Flag = "silentAimAutoFire", Callback = cb(S.silentAimAutoFire) }))
reg("silentAimFireRate", AimTab:CreateSlider({ Name = "Fire Rate", Range = {1, 30}, Increment = 1, CurrentValue = S.silentAimFireRate:get(), Flag = "silentAimFireRate", Callback = cb(S.silentAimFireRate) }))
reg("silentAimPrediction", AimTab:CreateDropdown({ Name = "Silent Prediction", Options = {"auto","manual"}, CurrentOption = {S.silentAimPrediction:get()}, Flag = "silentAimPrediction", Callback = dd(S.silentAimPrediction) }))
reg("silentAimPredictionTime", AimTab:CreateSlider({ Name = "Silent Prediction Time", Range = {0, 1}, Increment = 0.01, CurrentValue = S.silentAimPredictionTime:get(), Flag = "silentAimPredictionTime", Callback = cb(S.silentAimPredictionTime) }))
reg("silentAimSeed", AimTab:CreateInput({ Name = "Seed", CurrentValue = tostring(S.silentAimSeed:get()), PlaceholderText = "auto", RemoveTextAfterFocusLost = false, Flag = "silentAimSeed", Callback = cb(S.silentAimSeed) }))
reg("silentAimSound", AimTab:CreateToggle({ Name = "Shot Sound", CurrentValue = S.silentAimSound:get(), Flag = "silentAimSound", Callback = cb(S.silentAimSound) }))
reg("silentAimSoundId", AimTab:CreateInput({ Name = "Sound ID", CurrentValue = tostring(S.silentAimSoundId:get()), PlaceholderText = "138656262630730", RemoveTextAfterFocusLost = false, Flag = "silentAimSoundId", Callback = cb(S.silentAimSoundId) }))
reg("silentAimSoundVolume", AimTab:CreateSlider({ Name = "Sound Volume", Range = {0, 5}, Increment = 0.05, CurrentValue = S.silentAimSoundVolume:get(), Flag = "silentAimSoundVolume", Callback = cb(S.silentAimSoundVolume) }))

AimTab:CreateSection("Trigger Bot")
reg("triggerBot", AimTab:CreateToggle({ Name = "Enable Trigger Bot", CurrentValue = S.triggerBot:get(), Flag = "triggerBot", Callback = cb(S.triggerBot) }))
reg("triggerBotKey", AimTab:CreateKeybind({ Name = "Trigger Key", CurrentKeybind = normalizeKey(S.triggerBotKey:get()) or "T", HoldToInteract = false, Flag = "triggerBotKey", Callback = safeKey(S.triggerBotKey) }))
reg("triggerBotPart", AimTab:CreateDropdown({ Name = "Trigger Part", Options = {"Head","Torso"}, CurrentOption = {S.triggerBotPart:get()}, Flag = "triggerBotPart", Callback = dd(S.triggerBotPart) }))
reg("triggerBotFov", AimTab:CreateSlider({ Name = "Trigger FOV", Range = {0, 100}, Increment = 1, CurrentValue = S.triggerBotFov:get(), Flag = "triggerBotFov", Callback = cb(S.triggerBotFov) }))
reg("triggerBotTeamCheck", AimTab:CreateToggle({ Name = "Trigger Team Check", CurrentValue = S.triggerBotTeamCheck:get(), Flag = "triggerBotTeamCheck", Callback = cb(S.triggerBotTeamCheck) }))
reg("triggerBotWallCheck", AimTab:CreateToggle({ Name = "Trigger Wall Check", CurrentValue = S.triggerBotWallCheck:get(), Flag = "triggerBotWallCheck", Callback = cb(S.triggerBotWallCheck) }))
reg("triggerBotDelay", AimTab:CreateSlider({ Name = "Trigger Delay (ms)", Range = {0, 500}, Increment = 5, CurrentValue = S.triggerBotDelay:get(), Flag = "triggerBotDelay", Callback = cb(S.triggerBotDelay) }))
reg("triggerBotSeed", AimTab:CreateInput({ Name = "Trigger Seed", CurrentValue = tostring(S.triggerBotSeed:get()), PlaceholderText = "auto", RemoveTextAfterFocusLost = false, Flag = "triggerBotSeed", Callback = cb(S.triggerBotSeed) }))
reg("triggerBotPrediction", AimTab:CreateDropdown({ Name = "Trigger Prediction", Options = {"auto","manual"}, CurrentOption = {S.triggerBotPrediction:get()}, Flag = "triggerBotPrediction", Callback = dd(S.triggerBotPrediction) }))

VisualTab:CreateSection("Lighting")
reg("noFog", VisualTab:CreateToggle({ Name = "No Fog", CurrentValue = S.noFog:get(), Flag = "noFog", Callback = cb(S.noFog) }))
reg("fullbright", VisualTab:CreateToggle({ Name = "Fullbright", CurrentValue = S.fullbright:get(), Flag = "fullbright", Callback = cb(S.fullbright) }))

VisualTab:CreateSection("Shot Ray")
reg("showRay", VisualTab:CreateToggle({ Name = "Show Ray", CurrentValue = S.showRay:get(), Flag = "showRay", Callback = cb(S.showRay) }))
reg("rayColor", VisualTab:CreateColorPicker({ Name = "Ray Color", Color = S.rayColor:get(), Flag = "rayColor", Callback = cb(S.rayColor) }))
reg("rayLength", VisualTab:CreateSlider({ Name = "Ray Fade Delay", Range = {0.1, 5}, Increment = 0.1, CurrentValue = S.rayLength:get(), Flag = "rayLength", Callback = cb(S.rayLength) }))

VisualTab:CreateSection("Skybox")
reg("skyboxEnabled", VisualTab:CreateToggle({ Name = "Enable Skybox", CurrentValue = S.skyboxEnabled:get(), Flag = "skyboxEnabled", Callback = cb(S.skyboxEnabled) }))
reg("skyboxPreset", VisualTab:CreateDropdown({ Name = "Skybox Preset", Options = {"Standard","Among Us","Spongebob","Deep Space","Winter","Clouded Sky"}, CurrentOption = {S.skyboxPreset:get()}, Flag = "skyboxPreset", Callback = dd(S.skyboxPreset) }))

VisualTab:CreateSection("Cursor")
reg("cursorEnabled", VisualTab:CreateToggle({ Name = "Enable Cursor", CurrentValue = S.cursorEnabled:get(), Flag = "cursorEnabled", Callback = cb(S.cursorEnabled) }))
reg("cursorStyle", VisualTab:CreateDropdown({ Name = "Cursor Style", Options = {"Crosshair","Dot"}, CurrentOption = {S.cursorStyle:get()}, Flag = "cursorStyle", Callback = dd(S.cursorStyle) }))
reg("cursorColor", VisualTab:CreateColorPicker({ Name = "Cursor Color", Color = S.cursorColor:get(), Flag = "cursorColor", Callback = cb(S.cursorColor) }))
reg("cursorSize", VisualTab:CreateSlider({ Name = "Cursor Size", Range = {1, 20}, Increment = 1, CurrentValue = S.cursorSize:get(), Flag = "cursorSize", Callback = cb(S.cursorSize) }))

VisualTab:CreateSection("FOV / Zoom")
reg("fovEnabled", VisualTab:CreateToggle({ Name = "Enable FOV", CurrentValue = S.fovEnabled:get(), Flag = "fovEnabled", Callback = cb(S.fovEnabled) }))
reg("fovValue", VisualTab:CreateSlider({ Name = "FOV Value", Range = {10, 120}, Increment = 1, CurrentValue = S.fovValue:get(), Flag = "fovValue", Callback = cb(S.fovValue) }))
reg("zoomEnabled", VisualTab:CreateToggle({ Name = "Enable Zoom", CurrentValue = S.zoomEnabled:get(), Flag = "zoomEnabled", Callback = cb(S.zoomEnabled) }))
reg("zoomKey", VisualTab:CreateKeybind({ Name = "Zoom Key", CurrentKeybind = normalizeKey(S.zoomKey:get()) or "Z", HoldToInteract = false, Flag = "zoomKey", Callback = safeKey(S.zoomKey) }))
reg("zoomMode", VisualTab:CreateDropdown({ Name = "Zoom Mode", Options = {"Hold","Toggle"}, CurrentOption = {S.zoomMode:get()}, Flag = "zoomMode", Callback = dd(S.zoomMode) }))
reg("zoomAmount", VisualTab:CreateSlider({ Name = "Zoom Amount", Range = {5, 120}, Increment = 1, CurrentValue = S.zoomAmount:get(), Flag = "zoomAmount", Callback = cb(S.zoomAmount) }))

EspTab:CreateSection("Players")
reg("espPlayers", EspTab:CreateToggle({ Name = "ESP Players", CurrentValue = S.espPlayers:get(), Flag = "espPlayers", Callback = cb(S.espPlayers) }))
reg("espMaxDistance", EspTab:CreateSlider({ Name = "Max Distance", Range = {50, 5000}, Increment = 10, CurrentValue = S.espMaxDistance:get(), Flag = "espMaxDistance", Callback = cb(S.espMaxDistance) }))
reg("espColor", EspTab:CreateColorPicker({ Name = "ESP Color", Color = S.espColor:get(), Flag = "espColor", Callback = cb(S.espColor) }))
reg("sleeperColor", EspTab:CreateColorPicker({ Name = "Sleeper Color", Color = S.sleeperColor:get(), Flag = "sleeperColor", Callback = cb(S.sleeperColor) }))
reg("teamColor", EspTab:CreateColorPicker({ Name = "Team Color", Color = S.teamColor:get(), Flag = "teamColor", Callback = cb(S.teamColor) }))

reg("espBox", EspTab:CreateToggle({ Name = "ESP Box", CurrentValue = S.espBox:get(), Flag = "espBox", Callback = cb(S.espBox) }))
reg("espBoxUseESP", EspTab:CreateToggle({ Name = "Box Use ESP Color", CurrentValue = S.espBoxUseESP:get(), Flag = "espBoxUseESP", Callback = cb(S.espBoxUseESP) }))
reg("espBoxColor", EspTab:CreateColorPicker({ Name = "Box Color", Color = S.espBoxColor:get(), Flag = "espBoxColor", Callback = cb(S.espBoxColor) }))

reg("espSkeleton", EspTab:CreateToggle({ Name = "ESP Skeleton", CurrentValue = S.espSkeleton:get(), Flag = "espSkeleton", Callback = cb(S.espSkeleton) }))
reg("espSkeletonUseESP", EspTab:CreateToggle({ Name = "Skeleton Use ESP Color", CurrentValue = S.espSkeletonUseESP:get(), Flag = "espSkeletonUseESP", Callback = cb(S.espSkeletonUseESP) }))
reg("espSkeletonColor", EspTab:CreateColorPicker({ Name = "Skeleton Color", Color = S.espSkeletonColor:get(), Flag = "espSkeletonColor", Callback = cb(S.espSkeletonColor) }))

reg("espTracers", EspTab:CreateToggle({ Name = "ESP Tracers", CurrentValue = S.espTracers:get(), Flag = "espTracers", Callback = cb(S.espTracers) }))
reg("espTracerUseESP", EspTab:CreateToggle({ Name = "Tracer Use ESP Color", CurrentValue = S.espTracerUseESP:get(), Flag = "espTracerUseESP", Callback = cb(S.espTracerUseESP) }))
reg("espTracerColor", EspTab:CreateColorPicker({ Name = "Tracer Color", Color = S.espTracerColor:get(), Flag = "espTracerColor", Callback = cb(S.espTracerColor) }))
reg("espTracerOrigin", EspTab:CreateDropdown({ Name = "Tracer Origin", Options = {"Bottom","Center"}, CurrentOption = {S.espTracerOrigin:get()}, Flag = "espTracerOrigin", Callback = dd(S.espTracerOrigin) }))

reg("espName", EspTab:CreateToggle({ Name = "ESP Name", CurrentValue = S.espName:get(), Flag = "espName", Callback = cb(S.espName) }))
reg("espWeapon", EspTab:CreateToggle({ Name = "ESP Weapon", CurrentValue = S.espWeapon:get(), Flag = "espWeapon", Callback = cb(S.espWeapon) }))
reg("espHealth", EspTab:CreateToggle({ Name = "ESP Health", CurrentValue = S.espHealth:get(), Flag = "espHealth", Callback = cb(S.espHealth) }))
reg("espDistance", EspTab:CreateToggle({ Name = "ESP Distance", CurrentValue = S.espDistance:get(), Flag = "espDistance", Callback = cb(S.espDistance) }))

EspTab:CreateSection("X-Ray")
reg("espXray", EspTab:CreateToggle({ Name = "Enable X-Ray", CurrentValue = S.espXray:get(), Flag = "espXray", Callback = cb(S.espXray) }))
reg("espXrayKey", EspTab:CreateKeybind({ Name = "X-Ray Key", CurrentKeybind = normalizeKey(S.espXrayKey:get()) or "X", HoldToInteract = false, Flag = "espXrayKey", Callback = safeKey(S.espXrayKey) }))
reg("espXrayMode", EspTab:CreateDropdown({ Name = "X-Ray Mode", Options = {"Hold","Toggle"}, CurrentOption = {S.espXrayMode:get()}, Flag = "espXrayMode", Callback = dd(S.espXrayMode) }))
reg("espXrayDistance", EspTab:CreateSlider({ Name = "X-Ray Distance", Range = {50, 5000}, Increment = 10, CurrentValue = S.espXrayDistance:get(), Flag = "espXrayDistance", Callback = cb(S.espXrayDistance) }))
reg("espXrayTransparency", EspTab:CreateSlider({ Name = "X-Ray Transparency", Range = {0, 1}, Increment = 0.05, CurrentValue = S.espXrayTransparency:get(), Flag = "espXrayTransparency", Callback = cb(S.espXrayTransparency) }))
reg("espXrayFillTransparency", EspTab:CreateSlider({ Name = "X-Ray Fill", Range = {0, 1}, Increment = 0.05, CurrentValue = S.espXrayFillTransparency:get(), Flag = "espXrayFillTransparency", Callback = cb(S.espXrayFillTransparency) }))
reg("espXrayOutlineTransparency", EspTab:CreateSlider({ Name = "X-Ray Outline", Range = {0, 1}, Increment = 0.05, CurrentValue = S.espXrayOutlineTransparency:get(), Flag = "espXrayOutlineTransparency", Callback = cb(S.espXrayOutlineTransparency) }))

EspTab:CreateSection("Resources")
reg("espResources", EspTab:CreateToggle({ Name = "ESP Resources", CurrentValue = S.espResources:get(), Flag = "espResources", Callback = cb(S.espResources) }))
reg("espResBox", EspTab:CreateToggle({ Name = "Show Box", CurrentValue = S.espResBox:get(), Flag = "espResBox", Callback = cb(S.espResBox) }))
reg("espResName", EspTab:CreateToggle({ Name = "Show Name", CurrentValue = S.espResName:get(), Flag = "espResName", Callback = cb(S.espResName) }))
reg("espResDistance", EspTab:CreateToggle({ Name = "Show Distance", CurrentValue = S.espResDistance:get(), Flag = "espResDistance", Callback = cb(S.espResDistance) }))
reg("espResHighlight", EspTab:CreateToggle({ Name = "Highlight", CurrentValue = S.espResHighlight:get(), Flag = "espResHighlight", Callback = cb(S.espResHighlight) }))
reg("espResHighlightFillTransparency", EspTab:CreateSlider({ Name = "Highlight Fill", Range = {0, 1}, Increment = 0.05, CurrentValue = S.espResHighlightFillTransparency:get(), Flag = "espResHighlightFillTransparency", Callback = cb(S.espResHighlightFillTransparency) }))
reg("espResHighlightOutlineTransparency", EspTab:CreateSlider({ Name = "Highlight Outline", Range = {0, 1}, Increment = 0.05, CurrentValue = S.espResHighlightOutlineTransparency:get(), Flag = "espResHighlightOutlineTransparency", Callback = cb(S.espResHighlightOutlineTransparency) }))
reg("espResMaxDistance", EspTab:CreateSlider({ Name = "Resource Max Distance", Range = {50, 2000}, Increment = 10, CurrentValue = S.espResMaxDistance:get(), Flag = "espResMaxDistance", Callback = cb(S.espResMaxDistance) }))
reg("espResColorTrees", EspTab:CreateColorPicker({ Name = "Tree Color", Color = S.espResColorTrees:get(), Flag = "espResColorTrees", Callback = cb(S.espResColorTrees) }))
reg("espResColorStone", EspTab:CreateColorPicker({ Name = "Stone Color", Color = S.espResColorStone:get(), Flag = "espResColorStone", Callback = cb(S.espResColorStone) }))
reg("espResColorMetal", EspTab:CreateColorPicker({ Name = "Metal Color", Color = S.espResColorMetal:get(), Flag = "espResColorMetal", Callback = cb(S.espResColorMetal) }))
reg("espResColorSulfur", EspTab:CreateColorPicker({ Name = "Sulfur Color", Color = S.espResColorSulfur:get(), Flag = "espResColorSulfur", Callback = cb(S.espResColorSulfur) }))
reg("espResColorHQ", EspTab:CreateColorPicker({ Name = "HQ Ore Color", Color = S.espResColorHQ:get(), Flag = "espResColorHQ", Callback = cb(S.espResColorHQ) }))
reg("espResColorHQMore", EspTab:CreateColorPicker({ Name = "HQ More Color", Color = S.espResColorHQMore:get(), Flag = "espResColorHQMore", Callback = cb(S.espResColorHQMore) }))
reg("espResColorOther", EspTab:CreateColorPicker({ Name = "Other Color", Color = S.espResColorOther:get(), Flag = "espResColorOther", Callback = cb(S.espResColorOther) }))

EspTab:CreateSection("Team Manager")

local function getAllPlayerNames()
    local seen, names = {}, {}
    for _, p in ipairs(Players:GetPlayers()) do
        if p ~= LocalPlayer and not seen[p.Name:lower()] then
            seen[p.Name:lower()] = true
            table.insert(names, p.Name)
        end
    end
    for _, n in ipairs(S.teamPlayers:get() or {}) do
        if type(n) == "string" and n ~= "" and not seen[n:lower()] then
            seen[n:lower()] = true
            table.insert(names, n)
        end
    end
    return names
end

local teamParagraph
local teamDropdown

local function updateTeamUI()
    local team = S.teamPlayers:get() or {}
    local text = #team > 0 and table.concat(team, ", ") or "Empty"
    if teamParagraph then
        pcall(function() teamParagraph:Set({ Title = "Current Team", Content = text }) end)
    end
    if teamDropdown then
        pcall(function() teamDropdown:Refresh(getAllPlayerNames(), false) end)
        pcall(function() teamDropdown:Set(team) end)
    end
end

teamDropdown = EspTab:CreateDropdown({
    Name = "Pick Players",
    Options = getAllPlayerNames(),
    CurrentOption = S.teamPlayers:get(),
    Multi = true,
    Flag = "teamPlayersDropdown",
    Callback = function(opt)
        if type(opt) == "table" then
            S.teamPlayers:set(opt)
            updateTeamUI()
        end
    end,
})

EspTab:CreateInput({
    Name = "Player Nickname",
    CurrentValue = S.teamNick:get(),
    PlaceholderText = "Name (comma separated)",
    RemoveTextAfterFocusLost = false,
    Flag = "teamNick",
    Callback = cb(S.teamNick),
})

EspTab:CreateButton({
    Name = "Add To Team",
    Callback = function()
        local cur = {}
        for _, n in ipairs(S.teamPlayers:get() or {}) do cur[n:lower()] = n end
        for _, n in ipairs((teamDropdown and teamDropdown.CurrentOption) or {}) do
            if type(n) == "string" and n ~= "" then cur[n:lower()] = n end
        end
        local raw = tostring(S.teamNick:get() or "")
        for nick in raw:gmatch("[^,%s]+") do
            if nick ~= "" then cur[nick:lower()] = nick end
        end
        local out = {}
        for _, n in pairs(cur) do table.insert(out, n) end
        S.teamPlayers:set(out)
        updateTeamUI()
    end,
})

EspTab:CreateButton({
    Name = "Remove From Team",
    Callback = function()
        local rem = {}
        for _, n in ipairs((teamDropdown and teamDropdown.CurrentOption) or {}) do
            if type(n) == "string" then rem[n:lower()] = true end
        end
        local raw = tostring(S.teamNick:get() or "")
        for nick in raw:gmatch("[^,%s]+") do
            if nick ~= "" then rem[nick:lower()] = true end
        end
        local out = {}
        for _, n in ipairs(S.teamPlayers:get() or {}) do
            if not rem[n:lower()] then table.insert(out, n) end
        end
        S.teamPlayers:set(out)
        updateTeamUI()
    end,
})

EspTab:CreateButton({
    Name = "Clear Team",
    Callback = function()
        S.teamPlayers:set({})
        updateTeamUI()
    end,
})

EspTab:CreateButton({
    Name = "Refresh Players",
    Callback = function()
        updateTeamUI()
    end,
})

teamParagraph = EspTab:CreateParagraph({
    Title = "Current Team",
    Content = (#(S.teamPlayers:get() or {}) > 0) and table.concat(S.teamPlayers:get(), ", ") or "Empty",
})

PlayerTab:CreateSection("Fly")
reg("flyEnabled", PlayerTab:CreateToggle({ Name = "Enable Fly", CurrentValue = S.flyEnabled:get(), Flag = "flyEnabled", Callback = cb(S.flyEnabled) }))
reg("flyKey", PlayerTab:CreateKeybind({ Name = "Fly Key", CurrentKeybind = normalizeKey(S.flyKey:get()) or "G", HoldToInteract = false, Flag = "flyKey", Callback = safeKey(S.flyKey) }))
reg("flyMode", PlayerTab:CreateDropdown({ Name = "Fly Mode", Options = {"Hold","Toggle"}, CurrentOption = {S.flyMode:get()}, Flag = "flyMode", Callback = dd(S.flyMode) }))
reg("flySpeed", PlayerTab:CreateSlider({ Name = "Fly Speed", Range = {10, 500}, Increment = 5, CurrentValue = S.flySpeed:get(), Flag = "flySpeed", Callback = cb(S.flySpeed) }))

PlayerTab:CreateSection("Noclip")
reg("noclipEnabled", PlayerTab:CreateToggle({ Name = "Enable Noclip", CurrentValue = S.noclipEnabled:get(), Flag = "noclipEnabled", Callback = cb(S.noclipEnabled) }))
reg("noclipKey", PlayerTab:CreateKeybind({ Name = "Noclip Key", CurrentKeybind = normalizeKey(S.noclipKey:get()) or "N", HoldToInteract = false, Flag = "noclipKey", Callback = safeKey(S.noclipKey) }))
reg("noclipMode", PlayerTab:CreateDropdown({ Name = "Noclip Mode", Options = {"Hold","Toggle"}, CurrentOption = {S.noclipMode:get()}, Flag = "noclipMode", Callback = dd(S.noclipMode) }))

PlayerTab:CreateSection("Freecam")
reg("freecamEnabled", PlayerTab:CreateToggle({ Name = "Enable Freecam", CurrentValue = S.freecamEnabled:get(), Flag = "freecamEnabled", Callback = cb(S.freecamEnabled) }))
reg("freecamKey", PlayerTab:CreateKeybind({ Name = "Freecam Key", CurrentKeybind = normalizeKey(S.freecamKey:get()) or "F", HoldToInteract = false, Flag = "freecamKey", Callback = safeKey(S.freecamKey) }))
reg("freecamMode", PlayerTab:CreateDropdown({ Name = "Freecam Mode", Options = {"Hold","Toggle"}, CurrentOption = {S.freecamMode:get()}, Flag = "freecamMode", Callback = dd(S.freecamMode) }))

PlayerTab:CreateSection("Floor Drop")
reg("floorDropEnabled", PlayerTab:CreateToggle({ Name = "Enable Floor Drop", CurrentValue = S.floorDropEnabled:get(), Flag = "floorDropEnabled", Callback = cb(S.floorDropEnabled) }))
reg("floorDropKey", PlayerTab:CreateKeybind({ Name = "Floor Drop Key", CurrentKeybind = normalizeKey(S.floorDropKey:get()) or "H", HoldToInteract = false, Flag = "floorDropKey", Callback = safeKey(S.floorDropKey) }))
reg("floorDropMode", PlayerTab:CreateDropdown({ Name = "Floor Drop Mode", Options = {"Hold","Toggle"}, CurrentOption = {S.floorDropMode:get()}, Flag = "floorDropMode", Callback = dd(S.floorDropMode) }))

PlayerTab:CreateSection("Long Neck")
reg("longNeck", PlayerTab:CreateToggle({ Name = "Long Neck", CurrentValue = S.longNeck:get(), Flag = "longNeck", Callback = cb(S.longNeck) }))
reg("longNeckHeight", PlayerTab:CreateSlider({ Name = "Neck Height", Range = {1, 50}, Increment = 1, CurrentValue = S.longNeckHeight:get(), Flag = "longNeckHeight", Callback = cb(S.longNeckHeight) }))

PlayerTab:CreateSection("Misc")
reg("disableJumpLimiter", PlayerTab:CreateToggle({ Name = "Disable Jump Limiter", CurrentValue = S.disableJumpLimiter:get(), Flag = "disableJumpLimiter", Callback = cb(S.disableJumpLimiter) }))
reg("disableFootsteps", PlayerTab:CreateToggle({ Name = "Disable Footsteps", CurrentValue = S.disableFootsteps:get(), Flag = "disableFootsteps", Callback = cb(S.disableFootsteps) }))
reg("disableAnimate", PlayerTab:CreateToggle({ Name = "Disable Animate", CurrentValue = S.disableAnimate:get(), Flag = "disableAnimate", Callback = cb(S.disableAnimate) }))

PlayerTab:CreateSection("Animation Loader")
reg("animLoaderId", PlayerTab:CreateInput({ Name = "Animation ID", CurrentValue = S.animLoaderId:get(), PlaceholderText = "rbxassetid://", RemoveTextAfterFocusLost = false, Flag = "animLoaderId", Callback = cb(S.animLoaderId) }))
reg("animLoaderSpeed", PlayerTab:CreateSlider({ Name = "Animation Speed", Range = {0.1, 5}, Increment = 0.05, CurrentValue = S.animLoaderSpeed:get(), Flag = "animLoaderSpeed", Callback = cb(S.animLoaderSpeed) }))
reg("animLoaderOverlay", PlayerTab:CreateToggle({ Name = "Overlay", CurrentValue = S.animLoaderOverlay:get(), Flag = "animLoaderOverlay", Callback = cb(S.animLoaderOverlay) }))
PlayerTab:CreateButton({ Name = "Play Animation", Callback = function() if loadCustomAnimation then loadCustomAnimation() end end })
PlayerTab:CreateButton({ Name = "Stop Animation", Callback = function() if stopCustomAnimation then stopCustomAnimation() end end })

reg("autoFarm", FarmTab:CreateToggle({ Name = "Auto Farm", CurrentValue = S.autoFarm:get(), Flag = "autoFarm", Callback = cb(S.autoFarm) }))
reg("autoFarmDistance", FarmTab:CreateSlider({ Name = "Farm Distance", Range = {5, 100}, Increment = 1, CurrentValue = S.autoFarmDistance:get(), Flag = "autoFarmDistance", Callback = cb(S.autoFarmDistance) }))
reg("autoFarmDelay", FarmTab:CreateSlider({ Name = "Swing Delay", Range = {0.05, 1}, Increment = 0.01, CurrentValue = S.autoFarmDelay:get(), Flag = "autoFarmDelay", Callback = cb(S.autoFarmDelay) }))
reg("autoFarmShowTarget", FarmTab:CreateToggle({ Name = "Show Target Highlight", CurrentValue = S.autoFarmShowTarget:get(), Flag = "autoFarmShowTarget", Callback = cb(S.autoFarmShowTarget) }))

MiscTab:CreateSection("Inventory Buttons")
reg("dropAllButton", MiscTab:CreateToggle({ Name = "Show Drop All Button", CurrentValue = S.dropAllButton:get(), Flag = "dropAllButton", Callback = cb(S.dropAllButton) }))
reg("dropInvButton", MiscTab:CreateToggle({ Name = "Show Drop Inv Button", CurrentValue = S.dropInvButton:get(), Flag = "dropInvButton", Callback = cb(S.dropInvButton) }))

MiscTab:CreateButton({
    Name = "Unload Script",
    Callback = function()
        pcall(function() if getgenv().BismuthUnload then getgenv().BismuthUnload() end end)
        pcall(function() Rayfield:Destroy() end)
        pcall(function() Window:Destroy() end)
    end,
})

SetTab:CreateSection("Config")

local CONFIG_FOLDER = "BismuthConfigs"
local memoryConfigs = {}

local function ensureFolder()
    pcall(function()
        if not isfolder(CONFIG_FOLDER) then makefolder(CONFIG_FOLDER) end
    end)
end

local function listConfigs()
    ensureFolder()
    local set, out = {}, {}
    pcall(function()
        if listfiles then
            for _, f in ipairs(listfiles(CONFIG_FOLDER)) do
                local name = tostring(f):match("([^/\\]+)%.json$")
                if name and not set[name] then set[name] = true table.insert(out, name) end
            end
        end
    end)
    for name in pairs(memoryConfigs) do
        if not set[name] then set[name] = true table.insert(out, name) end
    end
    table.sort(out)
    if #out == 0 then out = {"default"} end
    return out
end

local function serialize(v)
    if typeof(v) == "Color3" then
        return { __type = "Color3", r = v.R, g = v.G, b = v.B }
    elseif type(v) == "table" then
        local t = {}
        for k, val in pairs(v) do t[k] = serialize(val) end
        return t
    end
    return v
end

local function deserialize(v)
    if type(v) == "table" then
        if v.__type == "Color3" then return Color3.new(v.r, v.g, v.b) end
        for k, val in pairs(v) do v[k] = deserialize(val) end
        return v
    end
    return v
end

local function saveConfig(name)
    ensureFolder()
    local data = {}
    for k, obj in pairs(S) do
        if type(obj) == "table" and obj.get then
            data[k] = serialize(obj:get())
        end
    end
    local path = CONFIG_FOLDER .. "/" .. name .. ".json"
    local ok = pcall(function() writefile(path, HttpService:JSONEncode(data)) end)
    if not ok then memoryConfigs[name] = data end
end

local function loadConfig(name)
    local path = CONFIG_FOLDER .. "/" .. name .. ".json"
    local data = nil
    pcall(function()
        if isfile and isfile(path) then
            data = HttpService:JSONDecode(readfile(path))
        end
    end)
    if not data then data = memoryConfigs[name] end
    if type(data) ~= "table" then return end
    for k, v in pairs(data) do
        v = deserialize(v)
        if k == "teamPlayers" and type(v) ~= "table" then v = {} end
        if S[k] and S[k].set then pcall(function() S[k]:set(v) end) end
        local elem = uiElements[k]
        if elem and elem.Set then
            local target = (k:lower():find("key")) and normalizeKey(v) or v
            local ok = pcall(function() elem:Set(target) end)
            if not ok and type(target) == "string" then
                pcall(function() elem:Set({target}) end)
            end
        end
    end
    updateTeamUI()
end

local function deleteConfig(name)
    local path = CONFIG_FOLDER .. "/" .. name .. ".json"
    pcall(function() if delfile then delfile(path) end end)
    memoryConfigs[name] = nil
end

local configParagraph
local configDropdown

local function refreshConfigs(selectName)
    local list = listConfigs()
    S.configList:set(list)
    local selected = selectName or S.selectedConfig:get()
    if not selected or selected == "" or not table.find(list, selected) then
        selected = list[1] or "default"
        S.selectedConfig:set(selected)
    end
    if configDropdown then
        pcall(function() configDropdown:Refresh(list, false) end)
        pcall(function() configDropdown:Set({ selected }) end)
    end
    if configParagraph then
        pcall(function() configParagraph:Set({ Title = "Available Configs", Content = table.concat(list, ", ") }) end)
    end
end

SetTab:CreateInput({
    Name = "Config Name",
    CurrentValue = S.configName:get(),
    PlaceholderText = "default",
    RemoveTextAfterFocusLost = false,
    Flag = "configName",
    Callback = cb(S.configName),
})

configDropdown = SetTab:CreateDropdown({
    Name = "Select Config",
    Options = listConfigs(),
    CurrentOption = { S.selectedConfig:get() ~= "" and S.selectedConfig:get() or "default" },
    Flag = "selectedConfig",
    Callback = dd(S.selectedConfig),
})

SetTab:CreateButton({
    Name = "Save Config",
    Callback = function()
        local name = tostring(S.configName:get() or ""):gsub("%s+", "")
        if name == "" then name = S.selectedConfig:get() or "default" end
        saveConfig(name)
        S.selectedConfig:set(name)
        refreshConfigs(name)
    end,
})

SetTab:CreateButton({
    Name = "Load Config",
    Callback = function()
        local name = S.selectedConfig:get()
        if not name or name == "" then return end
        loadConfig(name)
        refreshConfigs(name)
    end,
})

SetTab:CreateButton({
    Name = "Delete Config",
    Callback = function()
        local name = S.selectedConfig:get()
        if not name or name == "" then return end
        deleteConfig(name)
        refreshConfigs(nil)
    end,
})

configParagraph = SetTab:CreateParagraph({
    Title = "Available Configs",
    Content = table.concat(listConfigs(), ", "),
})

cheat.utility.new_renderstepped(function()
    for flag, elem in pairs(uiElements) do
        if type(flag) == "string" and flag:sub(-3) == "Key" and elem and elem.CurrentKeybind ~= nil then
            local st = S[flag]
            if st and st.get and st.set then
                local cur = normalizeKey(elem.CurrentKeybind)
                if cur and cur ~= "" and st:get() ~= cur then
                    st:set(cur)
                end
            end
        end
    end
end)

refreshConfigs(nil)
updateTeamUI()
