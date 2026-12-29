-- Bismuth 2.0.3 Beta Private (rbimgui-2 edition)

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
    end)
end
getgenv().BismuthLoaded = true
getgenv().BismuthGuiUnloaded = false

-- Services
local Players = game:GetService("Players")
local Lighting = game:GetService("Lighting")
local HttpService = game:GetService("HttpService")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local SoundService = game:GetService("SoundService")
local ContextActionService = game:GetService("ContextActionService")

local Version = "2.0.3 Beta Private"
local HubName = "Bismuth"
local isMobile = UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled

-- Cheat utility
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

-- Engine init
local engine = loadstring(game:HttpGet("https://raw.githubusercontent.com/hellotheren/Bismuth/refs/heads/main/library_new.lua"))()

local LocalPlayer = Players.LocalPlayer
local Camera = Workspace.CurrentCamera

-- State adapter (совместимость с Iris :get()/:set())
local function State(v)
    local obj = { value = v }
    function obj:get() return self.value end
    function obj:set(nv) self.value = nv end
    return obj
end

-- Все состояния чита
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
    zoomAmount = State(30),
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

-- Сохраняем оригинальные настройки освещения
if not getgenv().Light_Original then
    getgenv().Light_Original = {
        FogEnd = Lighting.FogEnd, FogStart = Lighting.FogStart,
        Brightness = Lighting.Brightness, ClockTime = Lighting.ClockTime,
        GlobalShadows = Lighting.GlobalShadows, Ambient = Lighting.Ambient,
        OutdoorAmbient = Lighting.OutdoorAmbient,
    }
end

-- Raycast params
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

-- Sound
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

-- Remotes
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

-- Seed / ballistics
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

-- Bow ballistics
local BOW_SPEED = 100
local BOW_GRAVITY = -5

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

-- Resource classification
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

-- Auto farm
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

-- Animate handler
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
    local loadOk = pcall(function()
        anim = animator:LoadAnimation(animation)
    end)
    if not loadOk or not anim then return end

    anim.Priority = overlay and Enum.AnimationPriority.Action or Enum.AnimationPriority.Movement
    anim:Play()
    if speed then anim:AdjustSpeed(speed) end
    currentCustomAnim = anim
end

-- Misc updaters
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

-- Fly / noclip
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

-- Freecam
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

-- World-to-screen / ray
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

-- Lighting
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

-- Skybox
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

-- ESP cache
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

-- Unload GUI
local dropAllBtn, dropAllConn = nil, nil
local dropInvBtn, dropInvConn = nil, nil
local inputConnections = {}
local mainWindow = nil

local function unloadGui()
    if getgenv().BismuthGuiUnloaded then return end
    getgenv().BismuthGuiUnloaded = true
    pcall(function() RunService:UnbindFromRenderStep("BismuthSkybox") end)
    restoreOriginalSky()
    getgenv().BismuthSkyOriginal = nil
    if mainWindow and mainWindow.close then pcall(function() mainWindow:close() end) end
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

-- Cursor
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

-- FOV circles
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

-- ESP drawings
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

-- Resource ESP drawings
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

-- Main ESP loop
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

-- Input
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

-- Target finding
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

-- State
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

-- Aimbot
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

-- Silent aim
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

-- Trigger bot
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

-- Auto farm loop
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

-- Fly / noclip sync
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

-- Freecam sync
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

-- Config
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

-- Inventory drop buttons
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
            task.wait(0.15)
        end
    end)

    return btn, conn
end

cheat.utility.new_renderstepped(function()
    local container = findInventoryContainer()
    dropAllBtn, dropAllConn = handleDropButton(container, "BismuthDropAll", "DROP ALL", {1, 30}, S.dropAllButton, dropAllBtn, dropAllConn, 1)
    dropInvBtn, dropInvConn = handleDropButton(container, "BismuthDropInv", "DROP INV", {7, 24}, S.dropInvButton, dropInvBtn, dropInvConn, 2)
end)

-- Config updaters
cheat.utility.new_renderstepped(function()
    updateLighting()
    updateJumpLimiter()
    updateFootsteps()
    updateAnimate()
    updateLongNeck()
end)

-- rbimgui-2 UI
local window = engine.new({
    text = HubName .. " " .. Version,
    size = UDim2.new(0, 620, 0, 520),
    color = Color3.fromRGB(20, 10, 30),
})
window.open()
mainWindow = window

-- Changelogs
local tabChangelogs = window.new({ text = "Changelogs" })
tabChangelogs.new("label", { text = Version })
tabChangelogs.new("label", { text = "- Added Skybox Changer (Misc)" })
tabChangelogs.new("label", { text = "- Added Custom Animation Loader (Misc)" })
tabChangelogs.new("label", { text = "- Added Drop To Floor (Misc)" })
tabChangelogs.new("label", { text = "- Added Disable Animate (Misc)" })
tabChangelogs.new("label", { text = "- Added Animation Loader (Misc)" })
tabChangelogs.new("label", { text = "- Fixed GUI Bugs (GUI)" })

-- Main
local tabMain = window.new({ text = "Main" })
do
    local discord = tabMain.new("button", { text = "Discord" })
    discord.event:Connect(function()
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
    end)
    tabMain.new("label", { text = "Current Version : " .. Version })
    tabMain.new("label", { text = "Credits : kirilldk20" })
    tabMain.new("label", { text = "Platform: " .. (isMobile and "Mobile" or "PC") })
end

-- ============================================================
-- Вкладка Combat
-- ============================================================
local tabCombat = window.new({ text = "Combat" })

-- Aimbot
local folderAimbot = tabCombat.new("folder", { text = "Aimbot" })
folderAimbot.open()
do
    local sw = folderAimbot.new("switch", { text = "Enable" })
    sw.set(S.aimbot:get())
    sw.event:Connect(function(state) S.aimbot:set(state) end)

    if not isMobile then
        -- Key: dropdown
        local keyList = {"E","Q","R","F","G","C","V","B","T","X","Z"}
        local ddKey = folderAimbot.new("dropdown", { text = "Key" })
        for _, k in ipairs(keyList) do ddKey.new(k) end
        ddKey.event:Connect(function(sel) S.aimbotKey:set(sel) end)
        ddKey:set(S.aimbotKey:get())

        local ddMode = folderAimbot.new("dropdown", { text = "Mode" })
        ddMode.new("Hold") ddMode.new("Toggle")
        ddMode.event:Connect(function(sel) S.aimbotMode:set(sel) end)
        ddMode.set(S.aimbotMode:get())
    end

    local ddPart = folderAimbot.new("dropdown", { text = "Aim Part" })
    for _, p in ipairs({"Head","UpperTorso","LowerTorso","HumanoidRootPart","LeftUpperArm","LeftLowerArm","LeftHand","RightUpperArm","RightLowerArm","RightHand","LeftUpperLeg","LeftLowerLeg","LeftFoot","RightUpperLeg","RightLowerLeg","RightFoot"}) do
        ddPart.new(p)
    end
    ddPart.event:Connect(function(sel) S.aimPart:set(sel) end)
    ddPart.set(S.aimPart:get())

    local slFov = folderAimbot.new("slider", { text = "FOV", min = 0, max = 500, value = S.fovAim:get(), rounding = 0 })
    slFov.event:Connect(function(v) S.fovAim:set(v) end)

    local slDist = folderAimbot.new("slider", { text = "Max Distance", min = 0, max = 2000, value = S.aimbotMaxDistance:get(), rounding = 0 })
    slDist.event:Connect(function(v) S.aimbotMaxDistance:set(v) end)

    local slSmooth = folderAimbot.new("slider", { text = "Smoothness", min = 0, max = 1, value = S.aimbotSmoothness:get(), rounding = 2 })
    slSmooth.event:Connect(function(v) S.aimbotSmoothness:set(v) end)

    local ddPred = folderAimbot.new("dropdown", { text = "Prediction" })
    ddPred.new("auto") ddPred.new("manual")
    ddPred.event:Connect(function(sel) S.aimbotPrediction:set(sel) end)
    ddPred.set(S.aimbotPrediction:get())

    local slPredTime = folderAimbot.new("slider", { text = "Prediction Time", min = 0, max = 1, value = S.aimbotPredictionTime:get(), rounding = 2 })
    slPredTime.event:Connect(function(v) S.aimbotPredictionTime:set(v) end)

    local cpFov = folderAimbot.new("color", { text = "FOV Color", color = S.fovColor:get() })
    cpFov.event:Connect(function(c) S.fovColor:set(c) end)

    local swRainbow = folderAimbot.new("switch", { text = "Rainbow FOV" })
    swRainbow.set(S.fovRainbow:get())
    swRainbow.event:Connect(function(state) S.fovRainbow:set(state) end)

    local swTeam = folderAimbot.new("switch", { text = "Team Check" })
    swTeam.set(S.teamCheck:get())
    swTeam.event:Connect(function(state) S.teamCheck:set(state) end)

    local swWall = folderAimbot.new("switch", { text = "Wall Check" })
    swWall.set(S.wallCheck:get())
    swWall.event:Connect(function(state) S.wallCheck:set(state) end)
end

-- Silent Aim
local folderSilent = tabCombat.new("folder", { text = "Silent Aim (Fire + Bow + Double Barrel)" })
folderSilent.open()
do
    local sw = folderSilent.new("switch", { text = "Enable" })
    sw.set(S.silentAim:get())
    sw.event:Connect(function(state) S.silentAim:set(state) end)

    if not isMobile then
        local ddKey = folderSilent.new("dropdown", { text = "Key" })
        for _, k in ipairs({"E","Q","R","F","G","C","V","B","T","X","Z"}) do ddKey.new(k) end
        ddKey.event:Connect(function(sel) S.silentAimKey:set(sel) end)
        ddKey.set(S.silentAimKey:get())

        local ddMode = folderSilent.new("dropdown", { text = "Mode" })
        ddMode.new("Hold") ddMode.new("Toggle")
        ddMode.event:Connect(function(sel) S.silentAimMode:set(sel) end)
        ddMode.set(S.silentAimMode:get())
    end

    local ddPart = folderSilent.new("dropdown", { text = "Aim Part" })
    for _, p in ipairs({"Head","UpperTorso","LowerTorso","HumanoidRootPart","LeftUpperArm","LeftLowerArm","LeftHand","RightUpperArm","RightLowerArm","RightHand","LeftUpperLeg","LeftLowerLeg","LeftFoot","RightUpperLeg","RightLowerLeg","RightFoot"}) do
        ddPart.new(p)
    end
    ddPart.event:Connect(function(sel) S.silentAimPart:set(sel) end)
    ddPart.set(S.silentAimPart:get())

    local slFov = folderSilent.new("slider", { text = "FOV", min = 0, max = 500, value = S.silentAimFov:get(), rounding = 0 })
    slFov.event:Connect(function(v) S.silentAimFov:set(v) end)

    local slDist = folderSilent.new("slider", { text = "Max Distance", min = 0, max = 2000, value = S.silentAimMaxDistance:get(), rounding = 0 })
    slDist.event:Connect(function(v) S.silentAimMaxDistance:set(v) end)

    local ddSeed = folderSilent.new("dropdown", { text = "Seed" })
    for _, s in ipairs({"auto","1","2","3","4","5"}) do ddSeed.new(s) end
    ddSeed.event:Connect(function(sel) S.silentAimSeed:set(sel) end)
    ddSeed.set(S.silentAimSeed:get())

    local swAuto = folderSilent.new("switch", { text = "Auto Fire" })
    swAuto.set(S.silentAimAutoFire:get())
    swAuto.event:Connect(function(state) S.silentAimAutoFire:set(state) end)

    local slRate = folderSilent.new("slider", { text = "Fire Rate (shots/s)", min = 1, max = 30, value = S.silentAimFireRate:get(), rounding = 0 })
    slRate.event:Connect(function(v) S.silentAimFireRate:set(v) end)

    local ddPred = folderSilent.new("dropdown", { text = "Prediction" })
    ddPred.new("auto") ddPred.new("manual")
    ddPred.event:Connect(function(sel) S.silentAimPrediction:set(sel) end)
    ddPred.set(S.silentAimPrediction:get())

    local slPredTime = folderSilent.new("slider", { text = "Prediction Time", min = 0, max = 1, value = S.silentAimPredictionTime:get(), rounding = 2 })
    slPredTime.event:Connect(function(v) S.silentAimPredictionTime:set(v) end)

    local swTeam = folderSilent.new("switch", { text = "Team Check" })
    swTeam.set(S.silentAimTeamCheck:get())
    swTeam.event:Connect(function(state) S.silentAimTeamCheck:set(state) end)

    local swWall = folderSilent.new("switch", { text = "Wall Check" })
    swWall.set(S.silentAimWallCheck:get())
    swWall.event:Connect(function(state) S.silentAimWallCheck:set(state) end)

    folderSilent.new("label", { text = "Shot Sound" })
    local swSound = folderSilent.new("switch", { text = "Sound Enabled" })
    swSound.set(S.silentAimSound:get())
    swSound.event:Connect(function(state) S.silentAimSound:set(state) end)

    local ddSoundId = folderSilent.new("dropdown", { text = "Sound ID" })
    for _, id in ipairs({"138656262630730","rbxassetid://138656262630730","rbxassetid://1234567890","rbxassetid://9876543210"}) do ddSoundId.new(id) end
    ddSoundId.event:Connect(function(sel) S.silentAimSoundId:set(sel) end)
    ddSoundId.set(S.silentAimSoundId:get())

    local slVol = folderSilent.new("slider", { text = "Sound Volume", min = 0, max = 5, value = S.silentAimSoundVolume:get(), rounding = 2 })
    slVol.event:Connect(function(v) S.silentAimSoundVolume:set(v) end)

    local btnTest = folderSilent.new("button", { text = "Test Sound" })
    btnTest.event:Connect(function() playSilentAimSound() end)
end

-- Trigger Bot
local folderTrigger = tabCombat.new("folder", { text = "Trigger Bot (Fire remote)" })
folderTrigger.open()
do
    local sw = folderTrigger.new("switch", { text = "Enable" })
    sw.set(S.triggerBot:get())
    sw.event:Connect(function(state) S.triggerBot:set(state) end)

    if not isMobile then
        local ddKey = folderTrigger.new("dropdown", { text = "Key" })
        for _, k in ipairs({"E","Q","R","F","G","C","V","B","T","X","Z"}) do ddKey.new(k) end
        ddKey.event:Connect(function(sel) S.triggerBotKey:set(sel) end)
        ddKey.set(S.triggerBotKey:get())
    end

    local ddPart = folderTrigger.new("dropdown", { text = "Aim Part" })
    for _, p in ipairs({"Head","UpperTorso","LowerTorso","HumanoidRootPart","LeftUpperArm","LeftLowerArm","LeftHand","RightUpperArm","RightLowerArm","RightHand","LeftUpperLeg","LeftLowerLeg","LeftFoot","RightUpperLeg","RightLowerLeg","RightFoot"}) do
        ddPart.new(p)
    end
    ddPart.event:Connect(function(sel) S.triggerBotPart:set(sel) end)
    ddPart.set(S.triggerBotPart:get())

    local slFov = folderTrigger.new("slider", { text = "FOV", min = 0, max = 50, value = S.triggerBotFov:get(), rounding = 0 })
    slFov.event:Connect(function(v) S.triggerBotFov:set(v) end)

    local slDelay = folderTrigger.new("slider", { text = "Delay (ms)", min = 0, max = 500, value = S.triggerBotDelay:get(), rounding = 0 })
    slDelay.event:Connect(function(v) S.triggerBotDelay:set(v) end)

    local ddSeed = folderTrigger.new("dropdown", { text = "Seed" })
    for _, s in ipairs({"auto","1","2","3","4","5"}) do ddSeed.new(s) end
    ddSeed.event:Connect(function(sel) S.triggerBotSeed:set(sel) end)
    ddSeed.set(S.triggerBotSeed:get())

    local ddPred = folderTrigger.new("dropdown", { text = "Prediction" })
    ddPred.new("auto") ddPred.new("manual")
    ddPred.event:Connect(function(sel) S.triggerBotPrediction:set(sel) end)
    ddPred.set(S.triggerBotPrediction:get())

    local swTeam = folderTrigger.new("switch", { text = "Team Check" })
    swTeam.set(S.triggerBotTeamCheck:get())
    swTeam.event:Connect(function(state) S.triggerBotTeamCheck:set(state) end)

    local swWall = folderTrigger.new("switch", { text = "Wall Check" })
    swWall.set(S.triggerBotWallCheck:get())
    swWall.event:Connect(function(state) S.triggerBotWallCheck:set(state) end)
end

-- Ray Visualizer
local folderRay = tabCombat.new("folder", { text = "Ray Visualizer" })
folderRay.open()
do
    local sw = folderRay.new("switch", { text = "Show Ray" })
    sw.set(S.showRay:get())
    sw.event:Connect(function(state) S.showRay:set(state) end)

    local cp = folderRay.new("color", { text = "Ray Color", color = S.rayColor:get() })
    cp.event:Connect(function(c) S.rayColor:set(c) end)

    local sl = folderRay.new("slider", { text = "Ray Duration", min = 0.1, max = 5, value = S.rayLength:get(), rounding = 1 })
    sl.event:Connect(function(v) S.rayLength:set(v) end)
end

-- ============================================================
-- Вкладка Visual
-- ============================================================
local tabVisual = window.new({ text = "Visual" })

do
    local cpESP = tabVisual.new("color", { text = "ESP Color", color = S.espColor:get() })
    cpESP.event:Connect(function(c) S.espColor:set(c) end)

    local cpSleeper = tabVisual.new("color", { text = "Sleeper Color", color = S.sleeperColor:get() })
    cpSleeper.event:Connect(function(c) S.sleeperColor:set(c) end)

    local cpTeam = tabVisual.new("color", { text = "Team Color", color = S.teamColor:get() })
    cpTeam.event:Connect(function(c) S.teamColor:set(c) end)

    local swNoFog = tabVisual.new("switch", { text = "No Fog" })
    swNoFog.set(S.noFog:get())
    swNoFog.event:Connect(function(state) S.noFog:set(state) end)

    local swFull = tabVisual.new("switch", { text = "Fullbright" })
    swFull.set(S.fullbright:get())
    swFull.event:Connect(function(state) S.fullbright:set(state) end)

    local swFov = tabVisual.new("switch", { text = "FOV Changer" })
    swFov.set(S.fovEnabled:get())
    swFov.event:Connect(function(state) S.fovEnabled:set(state) end)

    local slFov = tabVisual.new("slider", { text = "FOV Value", min = 30, max = 120, value = S.fovValue:get(), rounding = 0 })
    slFov.event:Connect(function(v) S.fovValue:set(v) end)

    local swPlayers = tabVisual.new("switch", { text = "Players ESP" })
    swPlayers.set(S.espPlayers:get())
    swPlayers.event:Connect(function(state) S.espPlayers:set(state) end)

    local slDist = tabVisual.new("slider", { text = "Max Distance", min = 10, max = 5000, value = S.espMaxDistance:get(), rounding = 0 })
    slDist.event:Connect(function(v) S.espMaxDistance:set(v) end)

    local swSky = tabVisual.new("switch", { text = "Skybox Changer" })
    swSky.set(S.skyboxEnabled:get())
    swSky.event:Connect(function(state) S.skyboxEnabled:set(state) end)

    local ddSky = tabVisual.new("dropdown", { text = "Skybox Preset" })
    for _, s in ipairs({"Standard","Among Us","Spongebob","Deep Space","Winter","Clouded Sky"}) do ddSky.new(s) end
    ddSky.event:Connect(function(sel) S.skyboxPreset:set(sel) end)
    ddSky.set(S.skyboxPreset:get())

    -- Xray
    local folderXray = tabVisual.new("folder", { text = "Xray" })
    folderXray.open()
    do
        local sw = folderXray.new("switch", { text = "Enable" })
        sw.set(S.espXray:get())
        sw.event:Connect(function(state) S.espXray:set(state) end)

        if not isMobile then
            local ddKey = folderXray.new("dropdown", { text = "Key" })
            for _, k in ipairs({"E","Q","R","F","G","C","V","B","T","X","Z"}) do ddKey.new(k) end
            ddKey.event:Connect(function(sel) S.espXrayKey:set(sel) end)
            ddKey.set(S.espXrayKey:get())

            local ddMode = folderXray.new("dropdown", { text = "Mode" })
            ddMode.new("Hold") ddMode.new("Toggle")
            ddMode.event:Connect(function(sel) S.espXrayMode:set(sel) end)
            ddMode.set(S.espXrayMode:get())
        end

        local slTrans = folderXray.new("slider", { text = "Transparency", min = 0, max = 1, value = S.espXrayTransparency:get(), rounding = 2 })
        slTrans.event:Connect(function(v) S.espXrayTransparency:set(v) end)

        local slXrayDist = folderXray.new("slider", { text = "Xray Distance", min = 10, max = 5000, value = S.espXrayDistance:get(), rounding = 0 })
        slXrayDist.event:Connect(function(v) S.espXrayDistance:set(v) end)

        folderXray.new("label", { text = "Walls become semi-transparent" })
    end

    -- Box ESP
    local folderBox = tabVisual.new("folder", { text = "Box ESP" })
    folderBox.open()
    do
        local sw = folderBox.new("switch", { text = "Enable" })
        sw.set(S.espBox:get())
        sw.event:Connect(function(state) S.espBox:set(state) end)

        local swUse = folderBox.new("switch", { text = "Use ESP Color" })
        swUse.set(S.espBoxUseESP:get())
        swUse.event:Connect(function(state) S.espBoxUseESP:set(state) end)

        local cp = folderBox.new("color", { text = "Box Color", color = S.espBoxColor:get() })
        cp.event:Connect(function(c) S.espBoxColor:set(c) end)
    end

    -- Skeleton ESP
    local folderSkel = tabVisual.new("folder", { text = "Skeleton ESP" })
    folderSkel.open()
    do
        local sw = folderSkel.new("switch", { text = "Enable" })
        sw.set(S.espSkeleton:get())
        sw.event:Connect(function(state) S.espSkeleton:set(state) end)

        local swUse = folderSkel.new("switch", { text = "Use ESP Color" })
        swUse.set(S.espSkeletonUseESP:get())
        swUse.event:Connect(function(state) S.espSkeletonUseESP:set(state) end)

        local cp = folderSkel.new("color", { text = "Skeleton Color", color = S.espSkeletonColor:get() })
        cp.event:Connect(function(c) S.espSkeletonColor:set(c) end)
    end

    -- Tracers
    local folderTracers = tabVisual.new("folder", { text = "Tracers" })
    folderTracers.open()
    do
        local sw = folderTracers.new("switch", { text = "Enable" })
        sw.set(S.espTracers:get())
        sw.event:Connect(function(state) S.espTracers:set(state) end)

        local swUse = folderTracers.new("switch", { text = "Use ESP Color" })
        swUse.set(S.espTracerUseESP:get())
        swUse.event:Connect(function(state) S.espTracerUseESP:set(state) end)

        local cp = folderTracers.new("color", { text = "Tracer Color", color = S.espTracerColor:get() })
        cp.event:Connect(function(c) S.espTracerColor:set(c) end)

        local dd = folderTracers.new("dropdown", { text = "Origin" })
        dd.new("Bottom") dd.new("Center")
        dd.event:Connect(function(sel) S.espTracerOrigin:set(sel) end)
        dd.set(S.espTracerOrigin:get())
    end

    -- Extra ESP
    local folderExtra = tabVisual.new("folder", { text = "Extra ESP" })
    folderExtra.open()
    do
        local swName = folderExtra.new("switch", { text = "Name" })
        swName.set(S.espName:get())
        swName.event:Connect(function(state) S.espName:set(state) end)

        local swWeapon = folderExtra.new("switch", { text = "Weapon" })
        swWeapon.set(S.espWeapon:get())
        swWeapon.event:Connect(function(state) S.espWeapon:set(state) end)

        local swHealth = folderExtra.new("switch", { text = "Health" })
        swHealth.set(S.espHealth:get())
        swHealth.event:Connect(function(state) S.espHealth:set(state) end)

        local swDist = folderExtra.new("switch", { text = "Distance" })
        swDist.set(S.espDistance:get())
        swDist.event:Connect(function(state) S.espDistance:set(state) end)
    end

    -- Resource ESP
    local folderRes = tabVisual.new("folder", { text = "Resource ESP" })
    folderRes.open()
    do
        local sw = folderRes.new("switch", { text = "Enable" })
        sw.set(S.espResources:get())
        sw.event:Connect(function(state) S.espResources:set(state) end)

        local swBox = folderRes.new("switch", { text = "Box" })
        swBox.set(S.espResBox:get())
        swBox.event:Connect(function(state) S.espResBox:set(state) end)

        local swName = folderRes.new("switch", { text = "Name" })
        swName.set(S.espResName:get())
        swName.event:Connect(function(state) S.espResName:set(state) end)

        local swDist = folderRes.new("switch", { text = "Distance" })
        swDist.set(S.espResDistance:get())
        swDist.event:Connect(function(state) S.espResDistance:set(state) end)

        local swHL = folderRes.new("switch", { text = "Highlight" })
        swHL.set(S.espResHighlight:get())
        swHL.event:Connect(function(state) S.espResHighlight:set(state) end)

        local slFill = folderRes.new("slider", { text = "HL Fill Transparency", min = 0, max = 1, value = S.espResHighlightFillTransparency:get(), rounding = 2 })
        slFill.event:Connect(function(v) S.espResHighlightFillTransparency:set(v) end)

        local slOutline = folderRes.new("slider", { text = "HL Outline Transparency", min = 0, max = 1, value = S.espResHighlightOutlineTransparency:get(), rounding = 2 })
        slOutline.event:Connect(function(v) S.espResHighlightOutlineTransparency:set(v) end)

        local cpTrees = folderRes.new("color", { text = "Trees Color", color = S.espResColorTrees:get() })
        cpTrees.event:Connect(function(c) S.espResColorTrees:set(c) end)

        local cpStone = folderRes.new("color", { text = "StoneRock Color", color = S.espResColorStone:get() })
        cpStone.event:Connect(function(c) S.espResColorStone:set(c) end)

        local cpMetal = folderRes.new("color", { text = "MetalOre Color", color = S.espResColorMetal:get() })
        cpMetal.event:Connect(function(c) S.espResColorMetal:set(c) end)

        local cpSulfur = folderRes.new("color", { text = "SulfurOre Color", color = S.espResColorSulfur:get() })
        cpSulfur.event:Connect(function(c) S.espResColorSulfur:set(c) end)

        local cpHQ = folderRes.new("color", { text = "HQOre Color", color = S.espResColorHQ:get() })
        cpHQ.event:Connect(function(c) S.espResColorHQ:set(c) end)

        local cpHQMore = folderRes.new("color", { text = "HQMore Color", color = S.espResColorHQMore:get() })
        cpHQMore.event:Connect(function(c) S.espResColorHQMore:set(c) end)

        local cpOther = folderRes.new("color", { text = "Other Color", color = S.espResColorOther:get() })
        cpOther.event:Connect(function(c) S.espResColorOther:set(c) end)

        local slMax = folderRes.new("slider", { text = "Max Distance", min = 10, max = 1000, value = S.espResMaxDistance:get(), rounding = 0 })
        slMax.event:Connect(function(v) S.espResMaxDistance:set(v) end)
    end

    -- Manage Team
    local folderTeam = tabVisual.new("folder", { text = "Manage Team" })
    folderTeam.open()
    do
        local ddNick = folderTeam.new("dropdown", { text = "Player Nickname" })
        for _, plr in ipairs(Players:GetPlayers()) do
            if plr ~= LocalPlayer then ddNick.new(plr.Name) end
        end
        ddNick.event:Connect(function(sel) S.teamNick:set(sel) end)

        local btnAdd = folderTeam.new("button", { text = "Add" })
        btnAdd.event:Connect(function()
            local n = (S.teamNick:get() or ""):match("^%s*(.-)%s*$")
            if n ~= "" then
                local found = false
                for _, v in ipairs(S.teamPlayers:get()) do if v == n then found = true break end end
                if not found then
                    local newList = {}
                    for _, v in ipairs(S.teamPlayers:get()) do table.insert(newList, v) end
                    table.insert(newList, n)
                    S.teamPlayers:set(newList)
                    updateESP()
                end
            end
        end)

        local btnRemove = folderTeam.new("button", { text = "Remove" })
        btnRemove.event:Connect(function()
            local n = (S.teamNick:get() or ""):match("^%s*(.-)%s*$")
            if n ~= "" then
                local newList = {}
                for _, v in ipairs(S.teamPlayers:get()) do if v ~= n then table.insert(newList, v) end end
                S.teamPlayers:set(newList)
                updateESP()
            end
        end)

        folderTeam.new("separator")

        local btnClear = folderTeam.new("button", { text = "Clear Team" })
        btnClear.event:Connect(function()
            S.teamPlayers:set({})
            updateESP()
        end)

        local btnOffline = folderTeam.new("button", { text = "Remove Offline" })
        btnOffline.event:Connect(function()
            local newList = {}
            for _, n in ipairs(S.teamPlayers:get()) do
                if Players:FindFirstChild(n) then table.insert(newList, n) end
            end
            S.teamPlayers:set(newList)
            updateESP()
        end)

        local cur = S.teamPlayers:get()
        folderTeam.new("label", { text = "Current Teammates (" .. tostring(#cur) .. "):" })
        if #cur == 0 then
            folderTeam.new("label", { text = "- none" })
        else
            for _, n in ipairs(cur) do folderTeam.new("label", { text = "- " .. n }) end
        end
    end
end

-- ============================================================
-- Вкладка Misc
-- ============================================================
local tabMisc = window.new({ text = "Misc" })

do
    local swZoom = tabMisc.new("switch", { text = "Zoom" })
    swZoom.set(S.zoomEnabled:get())
    swZoom.event:Connect(function(state) S.zoomEnabled:set(state) end)

    if not isMobile then
        local ddKey = tabMisc.new("dropdown", { text = "Zoom Key" })
        for _, k in ipairs({"Z","X","C","V","B","N","M","E","Q","R","F","G"}) do ddKey.new(k) end
        ddKey.event:Connect(function(sel) S.zoomKey:set(sel) end)
        ddKey.set(S.zoomKey:get())

        local ddMode = tabMisc.new("dropdown", { text = "Zoom Mode" })
        ddMode.new("Hold") ddMode.new("Toggle")
        ddMode.event:Connect(function(sel) S.zoomMode:set(sel) end)
        ddMode.set(S.zoomMode:get())
    end

    local slZoom = tabMisc.new("slider", { text = "Zoom Amount", min = 10, max = 120, value = S.zoomAmount:get(), rounding = 0 })
    slZoom.event:Connect(function(v) S.zoomAmount:set(v) end)

    local swJump = tabMisc.new("switch", { text = "Jump Limiter" })
    swJump.set(S.disableJumpLimiter:get())
    swJump.event:Connect(function(state) S.disableJumpLimiter:set(state) end)

    local swFoot = tabMisc.new("switch", { text = "Footsteps" })
    swFoot.set(S.disableFootsteps:get())
    swFoot.event:Connect(function(state) S.disableFootsteps:set(state) end)

    local swFloor = tabMisc.new("switch", { text = "Drop To Floor" })
    swFloor.set(S.floorDropEnabled:get())
    swFloor.event:Connect(function(state) S.floorDropEnabled:set(state) end)

    if not isMobile then
        local ddKey = tabMisc.new("dropdown", { text = "Drop Key" })
        for _, k in ipairs({"H","J","K","L","U","I","O","P","Y","T","R","E"}) do ddKey.new(k) end
        ddKey.event:Connect(function(sel) S.floorDropKey:set(sel) end)
        ddKey.set(S.floorDropKey:get())

        local ddMode = tabMisc.new("dropdown", { text = "Drop Mode" })
        ddMode.new("Hold") ddMode.new("Toggle")
        ddMode.event:Connect(function(sel) S.floorDropMode:set(sel) end)
        ddMode.set(S.floorDropMode:get())
    end

    local swAnim = tabMisc.new("switch", { text = "Disable Animate" })
    swAnim.set(S.disableAnimate:get())
    swAnim.event:Connect(function(state) S.disableAnimate:set(state) end)

    -- Custom Animation Loader
    local folderAnim = tabMisc.new("folder", { text = "Custom Animation Loader" })
    folderAnim.open()
    do
        local ddId = folderAnim.new("dropdown", { text = "Asset ID" })
        for _, id in ipairs({"","rbxassetid://507766666","rbxassetid://507766951","rbxassetid://507766388","rbxassetid://507777826"}) do ddId.new(id) end
        ddId.event:Connect(function(sel) S.animLoaderId:set(sel) end)
        ddId.set(S.animLoaderId:get())

        local slSpeed = folderAnim.new("slider", { text = "Speed", min = 0, max = 10, value = S.animLoaderSpeed:get(), rounding = 2 })
        slSpeed.event:Connect(function(v) S.animLoaderSpeed:set(v) end)

        local swOverlay = folderAnim.new("switch", { text = "Overlay" })
        swOverlay.set(S.animLoaderOverlay:get())
        swOverlay.event:Connect(function(state) S.animLoaderOverlay:set(state) end)

        local btnPlay = folderAnim.new("button", { text = "Play Animation" })
        btnPlay.event:Connect(function() task.spawn(loadCustomAnimation) end)

        local btnStop = folderAnim.new("button", { text = "Stop Animation" })
        btnStop.event:Connect(function() stopCustomAnimation() end)
    end

    -- Auto Farm Resource
    local folderFarm = tabMisc.new("folder", { text = "Auto Farm Resource" })
    folderFarm.open()
    do
        local sw = folderFarm.new("switch", { text = "Enable" })
        sw.set(S.autoFarm:get())
        sw.event:Connect(function(state) S.autoFarm:set(state) end)

        local slDist = folderFarm.new("slider", { text = "Max Distance", min = 1, max = 100, value = S.autoFarmDistance:get(), rounding = 0 })
        slDist.event:Connect(function(v) S.autoFarmDistance:set(v) end)

        local slDelay = folderFarm.new("slider", { text = "Swing Delay (s)", min = 0.05, max = 2, value = S.autoFarmDelay:get(), rounding = 2 })
        slDelay.event:Connect(function(v) S.autoFarmDelay:set(v) end)

        local swTarget = folderFarm.new("switch", { text = "Show Target" })
        swTarget.set(S.autoFarmShowTarget:get())
        swTarget.event:Connect(function(state) S.autoFarmShowTarget:set(state) end)
    end

    -- Long Neck
    local folderNeck = tabMisc.new("folder", { text = "Long Neck" })
    folderNeck.open()
    do
        local sw = folderNeck.new("switch", { text = "Enable" })
        sw.set(S.longNeck:get())
        sw.event:Connect(function(state) S.longNeck:set(state) end)

        local sl = folderNeck.new("slider", { text = "Height", min = 1, max = 50, value = S.longNeckHeight:get(), rounding = 0 })
        sl.event:Connect(function(v) S.longNeckHeight:set(v) end)
    end

    -- Fly
    local folderFly = tabMisc.new("folder", { text = "Fly" })
    folderFly.open()
    do
        local sw = folderFly.new("switch", { text = "Enable" })
        sw.set(S.flyEnabled:get())
        sw.event:Connect(function(state) S.flyEnabled:set(state) end)

        if not isMobile then
            local ddKey = folderFly.new("dropdown", { text = "Key" })
            for _, k in ipairs({"G","F","H","J","K","L","V","B","N","M"}) do ddKey.new(k) end
            ddKey.event:Connect(function(sel) S.flyKey:set(sel) end)
            ddKey.set(S.flyKey:get())

            local ddMode = folderFly.new("dropdown", { text = "Mode" })
            ddMode.new("Toggle") ddMode.new("Hold")
            ddMode.event:Connect(function(sel) S.flyMode:set(sel) end)
            ddMode.set(S.flyMode:get())
        end

        local slSpeed = folderFly.new("slider", { text = "Speed", min = 5, max = 500, value = S.flySpeed:get(), rounding = 0 })
        slSpeed.event:Connect(function(v) S.flySpeed:set(v) end)

        folderFly.new("label", { text = "WASD: move | Space: up | Ctrl/Shift: down" })
    end

    -- Noclip
    local folderNoclip = tabMisc.new("folder", { text = "Noclip" })
    folderNoclip.open()
    do
        local sw = folderNoclip.new("switch", { text = "Enable" })
        sw.set(S.noclipEnabled:get())
        sw.event:Connect(function(state) S.noclipEnabled:set(state) end)

        if not isMobile then
            local ddKey = folderNoclip.new("dropdown", { text = "Key" })
            for _, k in ipairs({"N","M","B","V","C","X","Z","F","G","H"}) do ddKey.new(k) end
            ddKey.event:Connect(function(sel) S.noclipKey:set(sel) end)
            ddKey.set(S.noclipKey:get())

            local ddMode = folderNoclip.new("dropdown", { text = "Mode" })
            ddMode.new("Toggle") ddMode.new("Hold")
            ddMode.event:Connect(function(sel) S.noclipMode:set(sel) end)
            ddMode.set(S.noclipMode:get())
        end

        folderNoclip.new("label", { text = "Walk through walls" })
    end

    -- Freecam
    local folderFreecam = tabMisc.new("folder", { text = "Freecam" })
    folderFreecam.open()
    do
        local sw = folderFreecam.new("switch", { text = "Enable" })
        sw.set(S.freecamEnabled:get())
        sw.event:Connect(function(state) S.freecamEnabled:set(state) end)

        if not isMobile then
            local ddKey = folderFreecam.new("dropdown", { text = "Key" })
            for _, k in ipairs({"F","G","H","J","K","L","V","B","N","M"}) do ddKey.new(k) end
            ddKey.event:Connect(function(sel) S.freecamKey:set(sel) end)
            ddKey.set(S.freecamKey:get())

            local ddMode = folderFreecam.new("dropdown", { text = "Mode" })
            ddMode.new("Toggle") ddMode.new("Hold")
            ddMode.event:Connect(function(sel) S.freecamMode:set(sel) end)
            ddMode.set(S.freecamMode:get())
        end

        folderFreecam.new("label", { text = "WASD/QE/Up/Down: move | Shift: slow | Mouse: pan" })
    end

    -- Inventory Buttons
    local folderInv = tabMisc.new("folder", { text = "Inventory Buttons" })
    folderInv.open()
    do
        local swAll = folderInv.new("switch", { text = "Drop All (slots 1-30)" })
        swAll.set(S.dropAllButton:get())
        swAll.event:Connect(function(state) S.dropAllButton:set(state) end)

        local swInv = folderInv.new("switch", { text = "Drop Inventory (slots 7-24)" })
        swInv.set(S.dropInvButton:get())
        swInv.event:Connect(function(state) S.dropInvButton:set(state) end)

        folderInv.new("label", { text = "Creates buttons near SortMine" })
    end
end

-- ============================================================
-- Вкладка Config
-- ============================================================
local tabConfig = window.new({ text = "Config" })

do
    local ddNew = tabConfig.new("dropdown", { text = "New Config Name" })
    for _, n in ipairs(getConfigs()) do ddNew.new(n) end
    ddNew.event:Connect(function(sel) S.configName:set(sel) end)
    ddNew.set(S.configName:get())

    local btnSave = tabConfig.new("button", { text = "Save" })
    btnSave.event:Connect(function()
        local n = S.configName:get()
        if n and n ~= "" then task.spawn(function() saveConfig(n) end) end
    end)

    local btnRefresh = tabConfig.new("button", { text = "Refresh" })
    btnRefresh.event:Connect(function()
        task.spawn(function() S.configList:set(getConfigs()) end)
    end)

    tabConfig.new("separator")
    tabConfig.new("label", { text = "--- Load Config ---" })

    local ddLoad = tabConfig.new("dropdown", { text = "Available Configs" })
    for _, n in ipairs(S.configList:get()) do ddLoad.new(n) end
    ddLoad.event:Connect(function(sel)
        if sel and sel ~= "" then task.spawn(function() loadConfig(sel) end) end
    end)
    ddLoad.set(S.selectedConfig:get())

    tabConfig.new("separator")
    tabConfig.new("label", { text = "--- Manage Selected ---" })

    local sel = S.selectedConfig:get()
    local hasSel = sel and sel ~= "" and configExists(sel)
    if not hasSel then
        tabConfig.new("label", { text = "No config selected" })
    else
        tabConfig.new("label", { text = "Selected: " .. sel })

        local ddRename = tabConfig.new("dropdown", { text = "Rename To" })
        for _, n in ipairs(getConfigs()) do ddRename.new(n) end
        ddRename.event:Connect(function(newName) S.renameName:set(newName) end)
        ddRename.set(S.renameName:get())

        local btnRename = tabConfig.new("button", { text = "Rename" })
        btnRename.event:Connect(function()
            local newName = S.renameName:get()
            if newName and newName ~= "" and newName ~= sel then
                task.spawn(function()
                    if renameConfig(sel, newName) then S.renameName:set("") end
                end)
            end
        end)

        local btnDup = tabConfig.new("button", { text = "Duplicate" })
        btnDup.event:Connect(function() task.spawn(function() duplicateConfig(sel) end) end)

        tabConfig.new("separator")
        local now = os.clock()
        local isPending = deleteConfirm.pending == sel and (now - deleteConfirm.at) < 3
        if isPending then
            tabConfig.new("label", { text = "Click again to confirm delete", color = Color3.fromRGB(255, 200, 50) })
        end
        local btnDel = tabConfig.new("button", { text = isPending and "Confirm Delete" or "Delete" })
        btnDel.event:Connect(function()
            if isPending then
                task.spawn(function() deleteConfig(sel) end)
                deleteConfirm.pending = nil
                deleteConfirm.at = 0
            else
                deleteConfirm.pending = sel
                deleteConfirm.at = os.clock()
            end
        end)
    end

    tabConfig.new("separator")
    tabConfig.new("label", { text = "Total: " .. tostring(#S.configList:get()) .. " config(s)" })
end

-- ============================================================
-- Вкладка Settings
-- ============================================================
local tabSettings = window.new({ text = "Settings" })

do
    -- В rbimgui-2 нет глобальных тем, поэтому выбор темы убран.
    -- Цвет окна задаётся при создании (window.color).

    local swCursor = tabSettings.new("switch", { text = "Custom Cursor" })
    swCursor.set(S.cursorEnabled:get())
    swCursor.event:Connect(function(state) S.cursorEnabled:set(state) end)

    local ddCursorStyle = tabSettings.new("dropdown", { text = "Cursor Style" })
    ddCursorStyle.new("Crosshair") ddCursorStyle.new("Dot")
    ddCursorStyle.event:Connect(function(sel) S.cursorStyle:set(sel) end)
    ddCursorStyle.set(S.cursorStyle:get())

    local cpCursor = tabSettings.new("color", { text = "Cursor Color", color = S.cursorColor:get() })
    cpCursor.event:Connect(function(c) S.cursorColor:set(c) end)

    local slCursorSize = tabSettings.new("slider", { text = "Cursor Size", min = 1, max = 20, value = S.cursorSize:get(), rounding = 0 })
    slCursorSize.event:Connect(function(v) S.cursorSize:set(v) end)

    if not isMobile then
        local ddToggleKey = tabSettings.new("dropdown", { text = "Toggle Key" })
        for _, k in ipairs({"RightShift","LeftShift","Tab","Backspace","F1","F2","F3","F4"}) do ddToggleKey.new(k) end
        ddToggleKey.event:Connect(function(sel) S.toggleKey:set(sel) end)
        ddToggleKey.set(S.toggleKey:get())
    end

    local swWatermark = tabSettings.new("switch", { text = "Show Watermark" })
    swWatermark.set(S.watermarkVisible:get())
    swWatermark.event:Connect(function(state) S.watermarkVisible:set(state) end)

    tabSettings.new("separator")

    local btnApplyToggle = tabSettings.new("button", { text = "Apply Toggle Key" })
    btnApplyToggle.event:Connect(function()
        if getgenv().BismuthKeyConnection then getgenv().BismuthKeyConnection:Disconnect() end
        local nk = S.toggleKey:get()
        getgenv().BismuthKeyConnection = UserInputService.InputBegan:Connect(function(input, p)
            if not p and getInputKey(input, nk) then
                S.guiVisible:set(not S.guiVisible:get())
                if window and window.isopen ~= nil then
                    if window.isopen then window:close() else window.open() end
                end
            end
        end)
    end)

    tabSettings.new("separator")

    local btnUnload = tabSettings.new("button", { text = "Unload GUI" })
    btnUnload.event:Connect(function()
        S.guiVisible:set(false)
        S.watermarkVisible:set(false)
        task.defer(unloadGui)
    end)
end

-- ============================================================
-- Watermark (отдельное окно)
-- ============================================================
local watermarkWindow = nil

local function updateWatermark()
    if S.watermarkVisible:get() then
        if not watermarkWindow then
            watermarkWindow = engine.new({
                text = "Bismuth | Overlay",
                size = UDim2.new(0, 360, 0, 820),
                color = Color3.fromRGB(20, 10, 30),
            })
            watermarkWindow.open()

            local wt = watermarkWindow.new({ text = "Status" })
            wt.new("label", { text = HubName .. " " .. Version })
            wt.new("separator")

            local function addStatus(label, ok)
                wt.new("label", { text = label .. ": " .. (ok and "OK" or "MISSING"), color = ok and Color3.fromRGB(0, 255, 0) or Color3.fromRGB(255, 50, 50) })
            end
            addStatus("Fire Remote", FireRemote ~= nil)
            addStatus("Hit Remote", HitRemote ~= nil)
            addStatus("Bow Remote", BowFire ~= nil)
            addStatus("Double Barrel Fire", DoubleBarrelFire ~= nil)
            addStatus("Double Barrel Hit", DoubleBarrelHit ~= nil)
            addStatus("Swing Remote", SwingRemote ~= nil)

            local ping = getPingSeconds() * 1000
            wt.new("label", { text = string.format("Ping: %.0fms (one-way %.0fms)", ping, ping * 0.5) })
            wt.new("label", { text = "Platform: " .. (isMobile and "Mobile" or "PC") })

            wt.new("separator")
            wt.new("label", { text = "--- Ballistics ---" })
            wt.new("label", { text = "Bullet Speed: " .. tostring(BULLET_SPEED) .. " studs/s" })
            wt.new("label", { text = "Bow Speed: " .. tostring(BOW_SPEED) .. " studs/s" })
            wt.new("label", { text = "Bow Gravity: " .. tostring(BOW_GRAVITY) })

            wt.new("separator")
            wt.new("label", { text = "--- Aimbot ---" })
            wt.new("label", { text = "Enabled [" .. S.aimbotKey:get() .. "]: " .. (S.aimbot:get() and "ON" or "OFF") })
            wt.new("label", { text = "  Mode: " .. S.aimbotMode:get() .. " | Part: " .. S.aimPart:get() })
            wt.new("label", { text = "  FOV: " .. tostring(S.fovAim:get()) .. " | Max Dist: " .. tostring(S.aimbotMaxDistance:get()) })
            wt.new("label", { text = "  Smoothness: " .. string.format("%.3f", S.aimbotSmoothness:get()) })
            wt.new("label", { text = "  Prediction: " .. S.aimbotPrediction:get() .. (S.aimbotPrediction:get() == "manual" and (" | Time: " .. tostring(S.aimbotPredictionTime:get()) .. "s") or "") })
            wt.new("label", { text = "  Team Check: " .. (S.teamCheck:get() and "ON" or "OFF") .. " | Wall Check: " .. (S.wallCheck:get() and "ON" or "OFF") })

            wt.new("separator")
            wt.new("label", { text = "--- Silent Aim ---" })
            wt.new("label", { text = "Enabled [" .. S.silentAimKey:get() .. "]: " .. (S.silentAim:get() and "ON" or "OFF") })
            wt.new("label", { text = "  Weapon: " .. tostring(getEquippedWeaponType() or "none") })
            wt.new("label", { text = "  Mode: " .. S.silentAimMode:get() .. " | Part: " .. S.silentAimPart:get() })
            wt.new("label", { text = "  FOV: " .. tostring(S.silentAimFov:get()) .. " | Max Dist: " .. tostring(S.silentAimMaxDistance:get()) })
            wt.new("label", { text = "  Auto Fire: " .. (S.silentAimAutoFire:get() and "ON" or "OFF") .. " | Rate: " .. tostring(S.silentAimFireRate:get()) .. " shots/s" })
            wt.new("label", { text = "  Seed: " .. tostring(S.silentAimSeed:get()) })
            wt.new("label", { text = "  Prediction: " .. S.silentAimPrediction:get() .. (S.silentAimPrediction:get() == "manual" and (" | Time: " .. tostring(S.silentAimPredictionTime:get()) .. "s") or "") })
            wt.new("label", { text = "  Team Check: " .. (S.silentAimTeamCheck:get() and "ON" or "OFF") .. " | Wall Check: " .. (S.silentAimWallCheck:get() and "ON" or "OFF") })
            wt.new("label", { text = "  Sound: " .. (S.silentAimSound:get() and ("ON (" .. tostring(S.silentAimSoundId:get()) .. ")") or "OFF"), color = S.silentAimSound:get() and Color3.fromRGB(0, 255, 0) or Color3.fromRGB(255, 50, 50) })

            wt.new("separator")
            wt.new("label", { text = "--- Trigger Bot ---" })
            wt.new("label", { text = "Enabled [" .. S.triggerBotKey:get() .. "]: " .. (S.triggerBot:get() and "ON" or "OFF") })
            wt.new("label", { text = "  Part: " .. S.triggerBotPart:get() .. " | FOV: " .. tostring(S.triggerBotFov:get()) })
            wt.new("label", { text = "  Delay: " .. tostring(S.triggerBotDelay:get()) .. "ms | Seed: " .. tostring(S.triggerBotSeed:get()) })
            wt.new("label", { text = "  Prediction: " .. S.triggerBotPrediction:get() })
            wt.new("label", { text = "  Team Check: " .. (S.triggerBotTeamCheck:get() and "ON" or "OFF") .. " | Wall Check: " .. (S.triggerBotWallCheck:get() and "ON" or "OFF") })

            wt.new("separator")
            wt.new("label", { text = "--- Ray Visualizer ---" })
            wt.new("label", { text = "Show Ray: " .. (S.showRay:get() and "ON" or "OFF") })
            wt.new("label", { text = "  Duration: " .. tostring(S.rayLength:get()) .. "s" })
            local rc = S.rayColor:get()
            wt.new("label", { text = string.format("  Color: RGB(%d, %d, %d)", math.floor(rc.R * 255), math.floor(rc.G * 255), math.floor(rc.B * 255)) })

            wt.new("separator")
            wt.new("label", { text = "--- Auto Farm ---" })
            wt.new("label", { text = "Enabled: " .. (S.autoFarm:get() and "ON" or "OFF") })
            wt.new("label", { text = "  Max Dist: " .. tostring(S.autoFarmDistance:get()) })
            wt.new("label", { text = "  Delay: " .. string.format("%.2fs", S.autoFarmDelay:get()) })
            wt.new("label", { text = "  Show Target: " .. (S.autoFarmShowTarget:get() and "ON" or "OFF") })

            wt.new("separator")
            wt.new("label", { text = "--- ESP Players ---" })
            wt.new("label", { text = "Players ESP: " .. (S.espPlayers:get() and "ON" or "OFF") })
            wt.new("label", { text = "  Max Distance: " .. tostring(S.espMaxDistance:get()) })
            wt.new("label", { text = "  Box: " .. (S.espBox:get() and "ON" or "OFF") .. " | Skel: " .. (S.espSkeleton:get() and "ON" or "OFF") })
            wt.new("label", { text = "  Tracers: " .. (S.espTracers:get() and "ON" or "OFF") .. " | Origin: " .. S.espTracerOrigin:get() })
            wt.new("label", { text = "  Name: " .. (S.espName:get() and "ON" or "OFF") .. " | Weapon: " .. (S.espWeapon:get() and "ON" or "OFF") })
            wt.new("label", { text = "  Health: " .. (S.espHealth:get() and "ON" or "OFF") .. " | Dist: " .. (S.espDistance:get() and "ON" or "OFF") })
            wt.new("label", { text = "  Team Count: " .. tostring(#S.teamPlayers:get()) })

            wt.new("separator")
            wt.new("label", { text = "--- Xray ---" })
            wt.new("label", { text = "Enabled [" .. S.espXrayKey:get() .. "]: " .. (S.espXray:get() and "ON" or "OFF") })
            wt.new("label", { text = "  Mode: " .. S.espXrayMode:get() .. " | Transparency: " .. tostring(S.espXrayTransparency:get()) })
            wt.new("label", { text = "  Xray Distance: " .. tostring(S.espXrayDistance:get()) })

            wt.new("separator")
            wt.new("label", { text = "--- Resource ESP ---" })
            wt.new("label", { text = "Enabled: " .. (S.espResources:get() and "ON" or "OFF") })
            wt.new("label", { text = "  Box: " .. (S.espResBox:get() and "ON" or "OFF") .. " | Name: " .. (S.espResName:get() and "ON" or "OFF") .. " | Dist: " .. (S.espResDistance:get() and "ON" or "OFF") })
            wt.new("label", { text = "  Highlight: " .. (S.espResHighlight:get() and "ON" or "OFF") })
            wt.new("label", { text = "  HL Fill: " .. tostring(S.espResHighlightFillTransparency:get()) .. " | HL Outline: " .. tostring(S.espResHighlightOutlineTransparency:get()) })
            wt.new("label", { text = "  Max Distance: " .. tostring(S.espResMaxDistance:get()) })

            wt.new("separator")
            wt.new("label", { text = "--- Lighting & Camera ---" })
            wt.new("label", { text = "Fullbright: " .. (S.fullbright:get() and "ON" or "OFF") })
            wt.new("label", { text = "No Fog: " .. (S.noFog:get() and "ON" or "OFF") })
            wt.new("label", { text = "FOV Changer: " .. (S.fovEnabled:get() and ("ON (" .. tostring(S.fovValue:get()) .. ")") or "OFF") })
            wt.new("label", { text = "Zoom [" .. S.zoomKey:get() .. "]: " .. (S.zoomEnabled:get() and ("ON (" .. tostring(S.zoomAmount:get()) .. ")") or "OFF") })
            wt.new("label", { text = "Long Neck: " .. (S.longNeck:get() and ("ON (" .. tostring(S.longNeckHeight:get()) .. ")") or "OFF") })
            wt.new("label", { text = "Jump Limiter: " .. (S.disableJumpLimiter:get() and "OFF" or "ACTIVE") })
            wt.new("label", { text = "Footsteps: " .. (S.disableFootsteps:get() and "OFF" or "ACTIVE") })

            wt.new("separator")
            wt.new("label", { text = "--- Movement ---" })
            local flyPerm = S.flyEnabled:get()
            local flyOn = flyPerm and S.flyActive:get()
            wt.new("label", { text = "Fly [" .. S.flyKey:get() .. "]: " .. (flyOn and ("ON (" .. tostring(S.flySpeed:get()) .. ")") or (flyPerm and "READY" or "OFF")) })
            wt.new("label", { text = "  Mode: " .. S.flyMode:get() })

            local ncPerm = S.noclipEnabled:get()
            local ncOn = ncPerm and S.noclipActive:get()
            wt.new("label", { text = "Noclip [" .. S.noclipKey:get() .. "]: " .. (ncOn and "ON" or (ncPerm and "READY" or "OFF")) })
            wt.new("label", { text = "  Mode: " .. S.noclipMode:get() })

            wt.new("separator")
            wt.new("label", { text = "--- Settings ---" })
            wt.new("label", { text = "Cursor: " .. S.cursorStyle:get() .. " | Size: " .. tostring(S.cursorSize:get()) .. " | Enabled: " .. (S.cursorEnabled:get() and "ON" or "OFF") })
            wt.new("label", { text = "Toggle Key: " .. S.toggleKey:get() })
            wt.new("label", { text = "Config: " .. S.configName:get() .. " (" .. tostring(#S.configList:get()) .. " saved)" })
            wt.new("label", { text = "GUI Visible: " .. (S.guiVisible:get() and "ON" or "OFF") })
        end
    else
        if watermarkWindow then
            pcall(function() watermarkWindow:close() end)
            watermarkWindow = nil
        end
    end
end

cheat.utility.new_renderstepped(updateWatermark)

-- ============================================================
-- Синхронизация видимости окна с S.guiVisible
-- ============================================================
cheat.utility.new_renderstepped(function()
    if window and window.isopen ~= nil then
        if S.guiVisible:get() and not window.isopen then
            window.open()
        elseif not S.guiVisible:get() and window.isopen then
            window:close()
        end
    end
end)
