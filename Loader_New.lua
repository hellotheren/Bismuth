-- Bismuth 2.1 Beta Private — Full adapted for 4DBug/imgui-luau (optimized)
-- Оптимизировано: кэширование, уменьшение аллокаций в кадре, безопасные обёртки ImGui,
-- корректное завершение кадра и очистка при выгрузке.

if getgenv().BismuthLoaded or getgenv().BismuthGuiUnloaded then
    if type(getgenv().BismuthUnload) == "function" then pcall(getgenv().BismuthUnload) end
    getgenv().BismuthLoaded = false
    getgenv().BismuthGuiUnloaded = false
    getgenv().BismuthUnload = nil
end
getgenv().BismuthLoaded = true
getgenv().BismuthGuiUnloaded = false

-- ========== 1. LOAD 4DBug/imgui-luau ==========
local G
do
    local urls = {
        "https://raw.githubusercontent.com/4DBug/imgui-luau/master/build/ImGui.luau",
        "https://raw.githubusercontent.com/4DBug/imgui-luau/main/build/ImGui.luau",
    }
    for _, url in ipairs(urls) do
        local ok, res = pcall(function()
            return loadstring(game:HttpGet(url))()
        end)
        if ok and res then G = res break end
    end
    if not G then error("Failed to load 4DBug/imgui-luau") end
end

local ImGui   = G.ImGui or G.imgui
local Backend = G.ImGui_ImplRoblox or G.Backend or G.ImGui_ImplRobloxBackend

ImGui.CreateContext()
Backend.Init()

local Cond        = (G and (G.ImGuiCond or G.Cond)) or _G.ImGuiCond or (ImGui and (ImGui.Cond or ImGui.ImGuiCond)) or {}
local WindowFlags = (G and (G.ImGuiWindowFlags or G.WindowFlags)) or _G.ImGuiWindowFlags or (ImGui and (ImGui.WindowFlags or ImGui.ImGuiWindowFlags)) or {}

local FLAG_MAP = {
    NoTitleBar = 1, NoResize = 2, NoMove = 4, NoScrollbar = 8, NoScrollWithMouse = 16,
    NoCollapse = 32, AlwaysAutoResize = 64, NoBackground = 128, NoSavedSettings = 256,
    NoMouseInputs = 512, MenuBar = 1024, HorizontalScrollbar = 2048,
    NoFocusOnAppearing = 4096, NoBringToFrontOnFocus = 8192,
    AlwaysVerticalScrollbar = 16384, AlwaysHorizontalScrollbar = 32768,
    NoNavInputs = 65536, NoNavFocus = 131072, UnsavedDocument = 262144, NoDocking = 524288,
}
local function flagNum(name, v)
    if type(v) == "number" then return v end
    if v == true then return FLAG_MAP[name] or 0 end
    return 0
end
local function condNum(v)
    if type(v) == "number" then return v end
    if v == true then return 2 end
    return 0
end

local function Vec2(x, y)
    local ctor = (G and G.ImVec2) or _G.ImVec2
    if ctor then
        if type(ctor) == "table" and ctor.new then return ctor.new(x, y) end
        return ctor(x, y)
    end
    return Vector2.new(x, y)
end

local function Vec4(r, g, b, a)
    local ctor = (G and G.ImVec4) or _G.ImVec4
    if ctor then
        if type(ctor) == "table" and ctor.new then return ctor.new(r, g, b, a) end
        return ctor(r, g, b, a)
    end
    return Vector4.new(r, g, b, a)
end

-- ========== 2. SERVICES & STATE ==========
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

local Version = "2.1 Beta Private"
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

local imguiConn = nil

local LocalPlayer = Players.LocalPlayer
local Camera = Workspace.CurrentCamera

if not getgenv().BismuthDefaultFov then
    getgenv().BismuthDefaultFov = Camera and Camera.FieldOfView or 70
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
    aimbot = false, aimbotKey = "E", aimPart = "Head", fovAim = 120,
    fovColor = Color3.fromRGB(255, 255, 255), fovRainbow = false,
    teamCheck = false, wallCheck = false, aimbotSmoothness = 0,
    aimbotPrediction = "auto", aimbotPredictionTime = 0.1,
    aimbotMode = "Hold", aimbotMaxDistance = 1000,

    silentAim = false, silentAimKey = "Q", silentAimPart = "Head",
    silentAimFov = 200, silentAimMaxDistance = 1200,
    silentAimTeamCheck = true, silentAimWallCheck = false,
    silentAimMode = "Hold", silentAimAutoFire = true, silentAimFireRate = 8,
    silentAimPrediction = "auto", silentAimPredictionTime = 0.25,
    silentAimSeed = "auto", silentAimSound = true,
    silentAimSoundId = "138656262630730", silentAimSoundVolume = 1,

    triggerBot = false, triggerBotKey = "T", triggerBotPart = "Head",
    triggerBotFov = 6, triggerBotTeamCheck = true, triggerBotWallCheck = true,
    triggerBotDelay = 50, triggerBotSeed = "auto", triggerBotPrediction = "auto",

    noFog = false, fullbright = false, showRay = true,
    rayColor = Color3.fromRGB(255, 190, 70), rayLength = 1.5,

    skyboxEnabled = false, skyboxPreset = "Standard",

    autoFarm = false, autoFarmDistance = 20, autoFarmDelay = 0.15,
    autoFarmShowTarget = true,

    longNeck = false, longNeckHeight = 10,

    flyEnabled = false, flyKey = "G", flySpeed = 60,
    flyActive = false, flyMode = "Toggle",

    noclipEnabled = false, noclipKey = "N", noclipActive = false,
    noclipMode = "Toggle",

    floorDropEnabled = false, floorDropKey = "H", floorDropMode = "Hold",

    disableJumpLimiter = false, disableFootsteps = false, disableAnimate = false,

    animLoaderId = "", animLoaderSpeed = 1, animLoaderOverlay = false,

    cursorEnabled = not isMobile, cursorStyle = "Crosshair",
    cursorColor = Color3.fromRGB(255, 255, 255), cursorSize = 5,

    freecamEnabled = false, freecamKey = "F", freecamMode = "Toggle", freecamActive = false,

    espResources = false, espResBox = true, espResName = true, espResDistance = true,
    espResHighlight = true,
    espResHighlightFillTransparency = 0.8, espResHighlightOutlineTransparency = 0,
    espResColorTrees = Color3.fromRGB(0, 255, 0),
    espResColorStone = Color3.fromRGB(180, 180, 180),
    espResColorMetal = Color3.fromRGB(255, 165, 0),
    espResColorSulfur = Color3.fromRGB(255, 255, 0),
    espResColorHQ = Color3.fromRGB(0, 200, 255),
    espResColorHQMore = Color3.fromRGB(255, 0, 200),
    espResColorOther = Color3.fromRGB(150, 150, 255),
    espResMaxDistance = 300,

    espPlayers = false, espMaxDistance = 500,
    espSleepers = false,
    espXray = false, espXrayKey = "X", espXrayDistance = 1000,
    espXrayTransparency = 0.5, espXrayFillTransparency = 0.85,
    espXrayOutlineTransparency = 0, espXrayMode = "Hold",
    espBox = false, espBoxColor = Color3.fromRGB(255, 255, 255), espBoxUseESP = true,
    espSkeleton = false, espSkeletonColor = Color3.fromRGB(255, 255, 255),
    espSkeletonUseESP = true,
    espTracers = false, espTracerColor = Color3.fromRGB(255, 255, 255),
    espTracerUseESP = true, espTracerOrigin = "Bottom",
    espName = false, espWeapon = false, espHealth = false, espDistance = false,

    fovEnabled = false, fovValue = 80,
    zoomEnabled = false, zoomKey = "Z", zoomAmount = 30, zoomMode = "Hold",

    espColor = Color3.fromRGB(255, 0, 0),
    sleeperColor = Color3.fromRGB(0, 0, 255),
    teamColor = Color3.fromRGB(0, 255, 0),
    teamPlayers = {}, teamNick = "",

    dropAllButton = false, dropInvButton = false,

    theme = "Purple", uiScale = 1, toggleKey = "RightShift",
    guiVisible = true, watermarkVisible = false,

    configName = "default", renameName = "",
    configList = {}, selectedConfig = "",
}

-- ========== 3. UI HELPERS ==========
local open = true
local shown = true
local wmLastTime = os.clock()
local wmFrames = 0
local wmFPS = 0

local function checkbox(label, key)
    local cur = S[key] and true or false
    local r1, r2 = ImGui.Checkbox(label, cur)
    local changed, val
    if type(r1) == "boolean" and type(r2) == "boolean" then
        changed, val = r1, r2
    elseif type(r1) == "boolean" then
        changed = r1
        val = r2 and true or false
    else
        changed = r2 and true or false
        val = r1 and true or false
    end
    if changed then S[key] = val end
end

local function slider(label, key, min, max)
    local cur = tonumber(S[key]) or min
    local r1, r2 = ImGui.SliderFloat(label, cur, min, max)
    local changed, val
    if type(r1) == "boolean" then
        changed, val = r1, r2
    elseif type(r2) == "boolean" then
        changed, val = r2, r1
    else
        changed = false
        val = r2 or r1
    end
    if changed and type(val) == "number" then
        S[key] = val
    end
end

local function colorEdit(label, key)
    local c = S[key]
    if typeof(c) ~= "Color3" then c = Color3.new(1, 1, 1) end
    local vec = Vec4(c.R, c.G, c.B, 1)
    local r1, r2 = ImGui.ColorEdit4(label, vec)
    local changed, newVec
    if type(r1) == "boolean" then
        changed, newVec = r1, r2
    elseif type(r2) == "boolean" then
        changed, newVec = r2, r1
    else
        changed = false
        newVec = r2 or r1
    end
    if changed and newVec and type(newVec) ~= "boolean" then
        local r = newVec.x or newVec.X or newVec[1] or c.R
        local g = newVec.y or newVec.Y or newVec[2] or c.G
        local b = newVec.z or newVec.Z or newVec[3] or c.B
        S[key] = Color3.new(r, g, b)
    end
end

local function comboRaw(label, current, options)
    local cur = 0
    for i, opt in ipairs(options) do
        if opt == current then cur = i - 1 break end
    end
    local r1, r2 = ImGui.Combo(label, cur, options)
    local changed, idx
    if type(r1) == "boolean" then
        changed, idx = r1, r2
    elseif type(r2) == "boolean" then
        changed, idx = r2, r1
    else
        changed = false
        idx = cur
    end
    if changed and type(idx) == "number" then
        local val = options[idx + 1]
        if val ~= nil then return true, val end
    end
    return false, current
end

local function combo(label, key, options)
    local changed, val = comboRaw(label, S[key], options)
    if changed then S[key] = val end
end

local textBuffers = {}
local function inputText(label, key)
    local buf = textBuffers[key]
    if not buf and ImGui.NewTextBuffer then
        buf = ImGui.NewTextBuffer(tostring(S[key] or ""), 256)
        textBuffers[key] = buf
    end
    if buf then
        local r1, r2 = ImGui.InputText(label, buf, 256)
        local changed = (type(r1) == "boolean" and r1)
                     or (type(r2) == "boolean" and r2)
                     or false
        if changed then
            local val = nil
            if buf.GetText then val = buf:GetText()
            elseif buf.Text then val = buf.Text
            elseif buf.GetString then val = buf:GetString()
            elseif type(r1) == "string" then val = r1
            elseif type(r2) == "string" then val = r2
            end
            if val ~= nil then S[key] = val end
        end
    else
        local ok, r1, r2 = pcall(ImGui.InputText, label, tostring(S[key] or ""), 256)
        if ok then
            local changed = (type(r1) == "boolean" and r1)
                         or (type(r2) == "boolean" and r2)
                         or false
            if changed then
                if type(r1) == "string" then S[key] = r1
                elseif type(r2) == "string" then S[key] = r2 end
            end
        end
    end
end

local function button(label, callback)
    local ok, clicked = pcall(ImGui.Button, label)
    if ok and clicked then
        callback()
    end
end

local function text(str)
    str = tostring(str or "")
    if ImGui.Text then
        ImGui.Text(str)
    elseif ImGui.TextUnformatted then
        ImGui.TextUnformatted(str)
    elseif ImGui.LabelText then
        ImGui.LabelText(str, "")
    end
end

local function sep()
    if ImGui.Separator then
        pcall(ImGui.Separator)
    end
end

-- ========== THEME ==========
local THEME_ACCENTS = {
    Purple = Color3.fromRGB(150, 50, 255),
    Blue   = Color3.fromRGB(50, 150, 255),
    Red    = Color3.fromRGB(220, 50, 50),
    Black  = Color3.fromRGB(160, 160, 160),
    White  = Color3.fromRGB(60, 60, 60),
}

local function applyTheme(name)
    name = name or "Purple"
    local accent = THEME_ACCENTS[name] or THEME_ACCENTS.Purple
    local light = (name == "White")

    pcall(function()
        if light then
            if ImGui.StyleColorsLight then ImGui.StyleColorsLight() end
        else
            if ImGui.StyleColorsDark then ImGui.StyleColorsDark() end
        end
    end)

    pcall(function()
        local style = ImGui.GetStyle and ImGui.GetStyle()
        if not style or not style.Colors then return end
        local col = (G and G.ImGuiCol) or _G.ImGuiCol or ImGui.Col or ImGui.ImGuiCol or ImGui.Colors
        if not col then return end

        local function setColor(key, c, a)
            local idx = col[key]
            if idx == nil then return end
            local ok = pcall(function() style.Colors[idx] = Vec4(c.R, c.G, c.B, a or 1) end)
            if not ok then pcall(function() style.Colors[idx] = c end) end
        end

        local textCol, windowBg, frameBg, tabBg
        if light then
            textCol  = Color3.fromRGB(20, 20, 20)
            windowBg = Color3.fromRGB(245, 245, 245)
            frameBg  = Color3.fromRGB(228, 228, 228)
            tabBg    = Color3.fromRGB(222, 222, 222)
        elseif name == "Purple" then
            textCol  = Color3.fromRGB(240, 230, 255)
            windowBg = Color3.fromRGB(20, 10, 30)
            frameBg  = Color3.fromRGB(40, 25, 60)
            tabBg    = Color3.fromRGB(45, 25, 70)
        elseif name == "Blue" then
            textCol  = Color3.fromRGB(220, 240, 255)
            windowBg = Color3.fromRGB(10, 15, 25)
            frameBg  = Color3.fromRGB(25, 40, 60)
            tabBg    = Color3.fromRGB(30, 50, 80)
        elseif name == "Red" then
            textCol  = Color3.fromRGB(255, 230, 230)
            windowBg = Color3.fromRGB(20, 10, 10)
            frameBg  = Color3.fromRGB(50, 20, 20)
            tabBg    = Color3.fromRGB(50, 20, 20)
        else
            textCol  = Color3.fromRGB(255, 255, 255)
            windowBg = Color3.fromRGB(0, 0, 0)
            frameBg  = Color3.fromRGB(25, 25, 25)
            tabBg    = Color3.fromRGB(20, 20, 20)
        end

        setColor("Text", textCol)
        setColor("WindowBg", windowBg, 0.95)
        setColor("ChildBg", windowBg, 0.95)
        setColor("PopupBg", windowBg, 0.95)
        setColor("TitleBg", windowBg, 1)
        setColor("TitleBgActive", accent)
        setColor("TitleBgCollapsed", windowBg, 1)
        setColor("MenuBarBg", windowBg, 1)
        setColor("FrameBg", frameBg, 1)
        setColor("FrameBgHovered", frameBg, 1)
        setColor("FrameBgActive", accent)
        setColor("Button", accent, 0.55)
        setColor("ButtonHovered", accent, 1)
        setColor("ButtonActive", accent, 1)
        setColor("Tab", tabBg, 1)
        setColor("TabHovered", accent)
        setColor("TabActive", accent)
        setColor("TabUnfocused", tabBg, 1)
        setColor("TabUnfocusedActive", accent)
        setColor("Header", accent, 0.6)
        setColor("HeaderHovered", accent, 1)
        setColor("HeaderActive", accent, 1)
        setColor("CheckMark", accent)
        setColor("SliderGrab", accent)
        setColor("SliderGrabActive", accent)
        setColor("Separator", accent, 0.5)
        setColor("Border", accent, 0.5)
        setColor("ScrollbarBg", windowBg, 1)
        setColor("ScrollbarGrab", accent)
        setColor("ResizeGrip", accent)
    end)
end

local appliedScale = 1
local function applyUiScale(scale)
    scale = math.clamp(tonumber(scale) or 1, 0.5, 2)
    local delta = scale / (appliedScale or 1)
    appliedScale = scale
    pcall(function()
        local io = ImGui.GetIO and ImGui.GetIO()
        if io and io.FontGlobalScale ~= nil then io.FontGlobalScale = scale end
    end)
    pcall(function()
        local style = ImGui.GetStyle and ImGui.GetStyle()
        if style and style.ScaleAllSizes then style:ScaleAllSizes(delta) end
    end)
end

local hasUiScaleApi = false
do
    local ok, res = pcall(function()
        local io = ImGui.GetIO and ImGui.GetIO()
        return io ~= nil and io.FontGlobalScale ~= nil
    end)
    if ok and res then hasUiScaleApi = true end
    if not hasUiScaleApi then
        local ok2, res2 = pcall(function()
            local style = ImGui.GetStyle and ImGui.GetStyle()
            return style ~= nil and style.ScaleAllSizes ~= nil
        end)
        if ok2 and res2 then hasUiScaleApi = true end
    end
end

local lastTheme = nil

-- ========== 4. CONFIG FUNCTIONS ==========
local CONFIG_FOLDER = "BismuthConfigs"
local memConfigs = getgenv().BismuthConfigsStore or {}
getgenv().BismuthConfigsStore = memConfigs

local function ensureConfigFolder()
    if type(isfolder) == "function" and type(makefolder) == "function" then
        pcall(function()
            if not isfolder(CONFIG_FOLDER) then makefolder(CONFIG_FOLDER) end
        end)
    end
end

local function serializeValue(v)
    if typeof(v) == "Color3" then
        return { __type = "Color3", R = v.R, G = v.G, B = v.B }
    end
    return v
end

local function deserializeValue(v)
    if type(v) == "table" and v.__type == "Color3" then
        return Color3.new(v.R, v.G, v.B)
    end
    return v
end

local function getConfigs()
    ensureConfigFolder()
    local list = {}
    local seen = {}
    if type(listfiles) == "function" and type(isfolder) == "function" then
        pcall(function()
            if isfolder(CONFIG_FOLDER) then
                for _, f in ipairs(listfiles(CONFIG_FOLDER)) do
                    local name = f:match("([^/\\]+)%.json$")
                    if name and not seen[name] then seen[name] = true table.insert(list, name) end
                end
            end
        end)
    end
    for name in pairs(memConfigs) do
        if not seen[name] then seen[name] = true table.insert(list, name) end
    end
    table.sort(list)
    return list
end

local function saveConfig(name)
    name = tostring(name or "default")
    ensureConfigFolder()
    local data = {}
    for k, v in pairs(S) do
        if k ~= "configList" and k ~= "selectedConfig" and k ~= "teamPlayers" then
            data[k] = serializeValue(v)
        end
    end
    data.teamPlayers = S.teamPlayers
    local encoded = HttpService:JSONEncode(data)
    memConfigs[name] = encoded
    if type(writefile) == "function" then
        pcall(function()
            writefile(CONFIG_FOLDER .. "/" .. name .. ".json", encoded)
        end)
    end
end

local function loadConfig(name)
    name = tostring(name or "default")
    ensureConfigFolder()
    local encoded = nil
    if type(isfile) == "function" and type(readfile) == "function" then
        pcall(function()
            local path = CONFIG_FOLDER .. "/" .. name .. ".json"
            if isfile(path) then encoded = readfile(path) end
        end)
    end
    if not encoded then encoded = memConfigs[name] end
    if not encoded then return end
    local ok, data = pcall(function() return HttpService:JSONDecode(encoded) end)
    if not ok or type(data) ~= "table" then return end
    for k, v in pairs(data) do
        if S[k] ~= nil and k ~= "configList" and k ~= "selectedConfig" then
            if k == "teamPlayers" and type(v) == "table" then
                S.teamPlayers = v
            elseif type(v) == type(S[k]) or typeof(S[k]) == "Color3" then
                S[k] = deserializeValue(v)
            end
        end
    end
end

-- ========== 5. UI RENDER LOOP ==========
imguiConn = RunService.RenderStepped:Connect(function()
    if not Backend or not ImGui then return end

    local mainWindowBegun = false
    local watermarkBegun  = false
    local tabBarBegun     = false
    local tabItemBegun    = false

    local okFrame, errFrame = pcall(function()
        Backend.NewFrame()
        ImGui.NewFrame()

        if lastTheme ~= S.theme then
            lastTheme = S.theme
            applyTheme(S.theme)
        end

        local now = os.clock()
        wmFrames = wmFrames + 1
        if now - wmLastTime >= 0.5 then
            wmFPS = math.floor(wmFrames / (now - wmLastTime))
            wmFrames = 0
            wmLastTime = now
        end

        if S.watermarkVisible then
            pcall(function()
                if ImGui.SetNextWindowPos then
                    ImGui.SetNextWindowPos(Vec2(10, 10), condNum(Cond.FirstUseEver))
                end
                if ImGui.SetNextWindowBgAlpha then
                    ImGui.SetNextWindowBgAlpha(0.80)
                end

                local flags = bit32.bor(
                    flagNum("NoTitleBar", WindowFlags.NoTitleBar),
                    flagNum("NoResize", WindowFlags.NoResize),
                    flagNum("AlwaysAutoResize", WindowFlags.AlwaysAutoResize),
                    flagNum("NoCollapse", WindowFlags.NoCollapse),
                    flagNum("NoSavedSettings", WindowFlags.NoSavedSettings)
                )

                local vis = ImGui.Begin("BismuthWatermark", true, flags)
                watermarkBegun = true
                if vis then
                    text("Bismuth " .. Version .. "  |  " .. wmFPS .. " FPS")
                end
                ImGui.End()
                watermarkBegun = false
            end)
        end

        if not shown then return end

        ImGui.SetNextWindowSize(Vec2(580, 620), condNum(Cond.FirstUseEver))
        local visible, newOpen = ImGui.Begin("Bismuth " .. Version, open)
        mainWindowBegun = true
        if type(newOpen) == "boolean" then open = newOpen end
        if not visible then
            ImGui.End()
            mainWindowBegun = false
            return
        end

        ImGui.BeginTabBar("BismuthTabs")
        tabBarBegun = true

        if ImGui.BeginTabItem("Changelogs") then
            tabItemBegun = true
            text("Bismuth 2.1 Private")
            text(" - Fixed UI Bugs")
            text(" - Released")
            text(" - And Something New Things Added")
            text("")
            text("Bismuth 2.0.3 Beta Private")
            text(" - UI ported to imgui-luau (4DBug)")
            text(" - Removed custom cursor")
            text(" - Added Settings and Changelogs tabs")
            text(" - Config list now displays saved presets")
            text("")
            text("2.0.2")
            text(" - Silent aim / trigger bot fixes")
            text(" - Resource ESP improvements")
            text(" - Bow ballistics prediction")
            text("")
            text("2.0.1")
            text(" - Initial beta release")
            ImGui.EndTabItem()
            tabItemBegun = false
        end

        if ImGui.BeginTabItem("Aimbot") then
            tabItemBegun = true
            checkbox("Enable", "aimbot")
            inputText("Key", "aimbotKey")
            combo("Part", "aimPart", { "Head", "UpperTorso", "LowerTorso", "Torso",
            "LeftUpperArm", "LeftLowerArm", "LeftHand",
            "RightUpperArm", "RightLowerArm", "RightHand",
            "LeftUpperLeg", "LeftLowerLeg", "LeftFoot",
            "RightUpperLeg", "RightLowerLeg", "RightFoot" })
            slider("FOV", "fovAim", 10, 600)
            colorEdit("FOV Color", "fovColor")
            checkbox("FOV Rainbow", "fovRainbow")
            checkbox("Team Check", "teamCheck")
            checkbox("Wall Check", "wallCheck")
            slider("Smoothness", "aimbotSmoothness", 0, 1)
            combo("Prediction", "aimbotPrediction", { "auto", "manual" })
            slider("Prediction Time", "aimbotPredictionTime", 0, 1)
            combo("Mode", "aimbotMode", { "Hold", "Toggle" })
            slider("Max Distance", "aimbotMaxDistance", 10, 2000)
            ImGui.EndTabItem()
            tabItemBegun = false
        end

        if ImGui.BeginTabItem("Silent Aim") then
            tabItemBegun = true
            checkbox("Enable", "silentAim")
            inputText("Key", "silentAimKey")
            combo("Part", "silentAimPart", { "Head", "UpperTorso", "LowerTorso", "Torso",
            "LeftUpperArm", "LeftLowerArm", "LeftHand",
            "RightUpperArm", "RightLowerArm", "RightHand",
            "LeftUpperLeg", "LeftLowerLeg", "LeftFoot",
            "RightUpperLeg", "RightLowerLeg", "RightFoot" })
            slider("FOV", "silentAimFov", 10, 600)
            slider("Max Distance", "silentAimMaxDistance", 50, 2000)
            checkbox("Team Check", "silentAimTeamCheck")
            checkbox("Wall Check", "silentAimWallCheck")
            combo("Mode", "silentAimMode", { "Hold", "Toggle" })
            checkbox("Auto Fire", "silentAimAutoFire")
            slider("Fire Rate", "silentAimFireRate", 1, 30)
            combo("Prediction", "silentAimPrediction", { "auto", "manual" })
            slider("Prediction Time", "silentAimPredictionTime", 0, 1)
            checkbox("Sound", "silentAimSound")
            inputText("Sound ID", "silentAimSoundId")
            slider("Sound Volume", "silentAimSoundVolume", 0, 5)
            ImGui.EndTabItem()
            tabItemBegun = false
        end

        if ImGui.BeginTabItem("Trigger Bot") then
            tabItemBegun = true
            checkbox("Enable", "triggerBot")
            inputText("Key", "triggerBotKey")
            combo("Part", "triggerBotPart", { "Head", "UpperTorso", "LowerTorso", "Torso",
            "LeftUpperArm", "LeftLowerArm", "LeftHand",
            "RightUpperArm", "RightLowerArm", "RightHand",
            "LeftUpperLeg", "LeftLowerLeg", "LeftFoot",
            "RightUpperLeg", "RightLowerLeg", "RightFoot" })
            slider("FOV", "triggerBotFov", 1, 100)
            checkbox("Team Check", "triggerBotTeamCheck")
            checkbox("Wall Check", "triggerBotWallCheck")
            slider("Delay (ms)", "triggerBotDelay", 0, 1000)
            combo("Prediction", "triggerBotPrediction", { "auto", "manual" })
            ImGui.EndTabItem()
            tabItemBegun = false
        end

        if ImGui.BeginTabItem("Visuals") then
            tabItemBegun = true
            checkbox("No Fog", "noFog")
            checkbox("Fullbright", "fullbright")
            checkbox("Show Ray", "showRay")
            colorEdit("Ray Color", "rayColor")
            slider("Ray Length", "rayLength", 0.2, 5)
            checkbox("Skybox Enabled", "skyboxEnabled")
            combo("Skybox Preset", "skyboxPreset", { "Standard", "Among Us", "Spongebob", "Deep Space", "Winter", "Clouded Sky" })
            ImGui.EndTabItem()
            tabItemBegun = false
        end

        if ImGui.BeginTabItem("ESP") then
            tabItemBegun = true
            checkbox("Players ESP", "espPlayers")
            checkbox("Sleepers", "espSleepers")
            slider("Max Distance", "espMaxDistance", 50, 5000)
            checkbox("Xray", "espXray")
            inputText("Xray Key", "espXrayKey")
            slider("Xray Distance", "espXrayDistance", 50, 5000)
            slider("Xray Transparency", "espXrayTransparency", 0, 1)
            combo("Xray Mode", "espXrayMode", { "Hold", "Toggle" })
            checkbox("Box", "espBox")
            checkbox("Box Use ESP Color", "espBoxUseESP")
            colorEdit("Box Color", "espBoxColor")
            checkbox("Skeleton", "espSkeleton")
            checkbox("Skeleton Use ESP Color", "espSkeletonUseESP")
            colorEdit("Skeleton Color", "espSkeletonColor")
            checkbox("Tracers", "espTracers")
            checkbox("Tracer Use ESP Color", "espTracerUseESP")
            colorEdit("Tracer Color", "espTracerColor")
            combo("Tracer Origin", "espTracerOrigin", { "Bottom", "Center" })
            checkbox("Name", "espName")
            checkbox("Weapon", "espWeapon")
            checkbox("Health", "espHealth")
            checkbox("Distance", "espDistance")
            colorEdit("ESP Color", "espColor")
            colorEdit("Sleeper Color", "sleeperColor")
            colorEdit("Team Color", "teamColor")
            ImGui.EndTabItem()
            tabItemBegun = false
        end

        if ImGui.BeginTabItem("Team") then
            tabItemBegun = true
            inputText("Player Name", "teamNick")
            button("Add to Team", function()
                local n = S.teamNick
                if n and n ~= "" then
                    local exists = false
                    for _, v in ipairs(S.teamPlayers) do
                        if v == n then exists = true break end
                    end
                    if not exists then table.insert(S.teamPlayers, n) end
                    S.teamNick = ""
                end
            end)
            button("Add LocalPlayer", function()
                local n = LocalPlayer.Name
                local exists = false
                for _, v in ipairs(S.teamPlayers) do
                    if v == n then exists = true break end
                end
                if not exists then table.insert(S.teamPlayers, n) end
            end)
            button("Clear Team", function() table.clear(S.teamPlayers) end)
            colorEdit("Team Color", "teamColor")
            checkbox("Team Check (Aimbot)", "teamCheck")
            checkbox("Team Check (Silent)", "silentAimTeamCheck")
            checkbox("Team Check (Trigger)", "triggerBotTeamCheck")
            if S.teamPlayers and #S.teamPlayers > 0 then
                for _, name in ipairs(S.teamPlayers) do
                    button("Remove " .. name, function()
                        for idx, v in ipairs(S.teamPlayers) do
                            if v == name then table.remove(S.teamPlayers, idx) break end
                        end
                    end)
                end
            end
            ImGui.EndTabItem()
            tabItemBegun = false
        end

        if ImGui.BeginTabItem("Resources") then
            tabItemBegun = true
            checkbox("Resource ESP", "espResources")
            checkbox("Box", "espResBox")
            checkbox("Name", "espResName")
            checkbox("Distance", "espResDistance")
            checkbox("Highlight", "espResHighlight")
            slider("Max Distance", "espResMaxDistance", 50, 1000)
            colorEdit("Tree Color", "espResColorTrees")
            colorEdit("Stone Color", "espResColorStone")
            colorEdit("Metal Color", "espResColorMetal")
            colorEdit("Sulfur Color", "espResColorSulfur")
            colorEdit("HQ Color", "espResColorHQ")
            colorEdit("HQ More Color", "espResColorHQMore")
            colorEdit("Other Color", "espResColorOther")
            ImGui.EndTabItem()
            tabItemBegun = false
        end

        if ImGui.BeginTabItem("Auto Farm") then
            tabItemBegun = true
            checkbox("Enable", "autoFarm")
            slider("Distance", "autoFarmDistance", 5, 100)
            slider("Delay", "autoFarmDelay", 0.05, 2)
            checkbox("Show Target", "autoFarmShowTarget")
            ImGui.EndTabItem()
            tabItemBegun = false
        end

        if ImGui.BeginTabItem("Movement") then
            tabItemBegun = true
            checkbox("Fly", "flyEnabled")
            inputText("Fly Key", "flyKey")
            slider("Fly Speed", "flySpeed", 10, 300)
            combo("Fly Mode", "flyMode", { "Toggle", "Hold" })
            checkbox("Noclip", "noclipEnabled")
            inputText("Noclip Key", "noclipKey")
            combo("Noclip Mode", "noclipMode", { "Toggle", "Hold" })
            checkbox("Floor Drop", "floorDropEnabled")
            inputText("Floor Drop Key", "floorDropKey")
            combo("Floor Drop Mode", "floorDropMode", { "Hold", "Toggle" })
            checkbox("Disable Jump Limiter", "disableJumpLimiter")
            checkbox("Disable Footsteps", "disableFootsteps")
            checkbox("Disable Animate", "disableAnimate")
            checkbox("Long Neck", "longNeck")
            slider("Long Neck Height", "longNeckHeight", 0, 50)
            ImGui.EndTabItem()
            tabItemBegun = false
        end

        if ImGui.BeginTabItem("Misc") then
            tabItemBegun = true
            checkbox("Freecam", "freecamEnabled")
            inputText("Freecam Key", "freecamKey")
            combo("Freecam Mode", "freecamMode", { "Toggle", "Hold" })
            checkbox("Zoom", "zoomEnabled")
            inputText("Zoom Key", "zoomKey")
            slider("Zoom Amount", "zoomAmount", 10, 100)
            combo("Zoom Mode", "zoomMode", { "Hold", "Toggle" })
            checkbox("FOV Enabled", "fovEnabled")
            slider("FOV Value", "fovValue", 40, 120)
            checkbox("Drop All Button", "dropAllButton")
            checkbox("Drop Inv Button", "dropInvButton")
            ImGui.EndTabItem()
            tabItemBegun = false
        end

        if ImGui.BeginTabItem("Anim Loader") then
            tabItemBegun = true
            inputText("Animation ID", "animLoaderId")
            button("Load Animation", function() loadCustomAnimation() end)
            button("Stop Animation", function() stopCustomAnimation() end)
            slider("Speed", "animLoaderSpeed", 0.1, 5)
            checkbox("Overlay", "animLoaderOverlay")
            ImGui.EndTabItem()
            tabItemBegun = false
        end

        if ImGui.BeginTabItem("Configs") then
            tabItemBegun = true
            inputText("Config Name", "configName")
            button("Load Config", function()
                local name = (S.configName ~= "" and S.configName) or "default"
                if loadConfig then loadConfig(name) end
            end)
            button("Save Config", function()
                local name = (S.configName ~= "" and S.configName) or "default"
                if saveConfig then saveConfig(name) end
                if getConfigs then S.configList = getConfigs() end
            end)
            button("Refresh List", function()
                if getConfigs then S.configList = getConfigs() end
            end)
            if S.configList and #S.configList > 0 then
                local changed, val = comboRaw("Saved Configs", S.configName, S.configList)
                if changed then S.configName = val end
            end
            ImGui.EndTabItem()
            tabItemBegun = false
        end

        if ImGui.BeginTabItem("Settings") then
            tabItemBegun = true
            inputText("Toggle Key", "toggleKey")
            checkbox("Watermark", "watermarkVisible")
            if hasUiScaleApi then slider("UI Scale", "uiScale", 0.5, 2) end
            combo("Theme", "theme", { "Purple", "Blue", "Red", "Black", "White" })
            button("Unload GUI", function()
                if getgenv().BismuthUnload then getgenv().BismuthUnload() end
            end)
            ImGui.EndTabItem()
            tabItemBegun = false
        end

        ImGui.EndTabBar()
        tabBarBegun = false

        ImGui.End()
        mainWindowBegun = false
    end)

    if tabItemBegun then
        pcall(function() ImGui.EndTabItem() end)
        tabItemBegun = false
    end
    if tabBarBegun then
        pcall(function() ImGui.EndTabBar() end)
        tabBarBegun = false
    end
    if mainWindowBegun then
        pcall(function() ImGui.End() end)
        mainWindowBegun = false
    end
    if watermarkBegun then
        pcall(function() ImGui.End() end)
        watermarkBegun = false
    end

    if not okFrame then
        warn("[Bismuth UI] Ошибка в кадре: " .. tostring(errFrame))
        pcall(function()
            if ImGui.Render then
                ImGui.Render()
            elseif ImGui.EndFrame then
                ImGui.EndFrame()
            end
        end)
    else
        ImGui.Render()
        if Backend and Backend.RenderDrawData then
            Backend.RenderDrawData(ImGui.GetDrawData())
        end
    end
end)

-- ========== 6. LOGIC ==========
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
    local amount = S.espXrayTransparency
    for _, v in ipairs(Workspace:GetDescendants()) do applyXrayToPart(v, amount) end
    xrayState.conn = Workspace.DescendantAdded:Connect(function(v)
        if xrayState.active then applyXrayToPart(v, S.espXrayTransparency) end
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
    if not S.silentAimSound then return end
    local raw = tostring(S.silentAimSoundId or "")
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
    shotSound.Volume = S.silentAimSoundVolume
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
    local cam = Workspace.CurrentCamera
    return cam and cam.CFrame.Position or Vector3.zero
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
    if not S.showRay then return end
    local endPos = origin + direction.Unit * math.min(length, 400)
    local part = Instance.new("Part")
    part.Name = "BismuthArrow"
    part.Anchored = true
    part.CanCollide = false
    part.CanQuery = false
    part.CanTouch = false
    part.CastShadow = false
    part.Material = Enum.Material.Neon
    part.Color = S.rayColor
    part.Transparency = 0.25
    part.Size = Vector3.new(0.12, 0.12, (endPos - origin).Magnitude)
    part.CFrame = CFrame.lookAt(origin, endPos) * CFrame.new(0, 0, -part.Size.Z / 2)
    part.Parent = bowRayFolder
    local light = Instance.new("PointLight")
    light.Color = S.rayColor
    light.Brightness = 2
    light.Range = 10
    light.Shadows = false
    light.Parent = part
    task.delay(S.rayLength, function()
        if part and part.Parent then
            local tw = TweenService:Create(part, TweenInfo.new(0.3), { Transparency = 1 })
            tw:Play()
            task.delay(0.3, function() if part and part.Parent then part:Destroy() end end)
        end
    end)
end

local rayFolder = Instance.new("Folder")
rayFolder.Name = "BismuthRays"
rayFolder.Parent = Workspace

local function drawShotRay(origin, direction, length)
    if not S.showRay then return end
    local endPos = origin + direction.Unit * length
    local part = Instance.new("Part")
    part.Name = "BismuthRay"
    part.Anchored = true
    part.CanCollide = false
    part.CanQuery = false
    part.CanTouch = false
    part.CastShadow = false
    part.Material = Enum.Material.Neon
    part.Color = S.rayColor
    part.Transparency = 0.35
    part.Size = Vector3.new(0.15, 0.15, (endPos - origin).Magnitude)
    part.CFrame = CFrame.lookAt(origin, endPos) * CFrame.new(0, 0, -part.Size.Z / 2)
    part.Parent = rayFolder
    local light = Instance.new("PointLight")
    light.Color = S.rayColor
    light.Brightness = 2
    light.Range = 12
    light.Shadows = false
    light.Parent = part
    task.delay(S.rayLength, function()
        if part and part.Parent then
            local tw = TweenService:Create(part, TweenInfo.new(0.4), { Transparency = 1 })
            tw:Play()
            task.delay(0.4, function() if part and part.Parent then part:Destroy() end end)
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
    playSilentAimSound()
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
                elseif child:IsA("BasePart") then table.insert(resourceCache, { model = child, hit = child, kind = "other" }) end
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
local autoFarmSwingTarget = nil
local autoFarmHitPos = nil
local autoFarmLastSwing = 0
local autoFarmLastScan = 0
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
    if not S.autoFarmShowTarget or not model then return end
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
    hl.FillTransparency = S.espResHighlightFillTransparency
    hl.OutlineTransparency = S.espResHighlightOutlineTransparency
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

-- ANIMATE HANDLER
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

function stopCustomAnimation()
    if currentCustomAnim then
        pcall(function() currentCustomAnim:Stop() end)
        currentCustomAnim = nil
    end
end

function loadCustomAnimation()
    local raw = S.animLoaderId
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

    local overlay = S.animLoaderOverlay
    local speed = tonumber(S.animLoaderSpeed) or 1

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

-- MISC UPDATERS
local function updateLongNeck()
    local char = LocalPlayer.Character
    if not char then return end
    local head = char:FindFirstChild("Head")
    local humanoid = char:FindFirstChildOfClass("Humanoid")
    local neck = (head and head:FindFirstChild("Neck")) or (humanoid and humanoid:FindFirstChild("Neck"))
    if not neck or not neck:IsA("Motor6D") then return end
    if S.longNeck then
        neck.Transform = CFrame.new(0, S.longNeckHeight, 0)
    else
        neck.Transform = CFrame.new(0, 0, 0)
    end
end

local function updateAnimate()
    local char = LocalPlayer.Character
    if not char then return end
    local animate = char:FindFirstChild("Animate")
    if animate and animate:IsA("LocalScript") then animate.Disabled = S.disableAnimate end
end

local function updateJumpLimiter()
    local char = LocalPlayer.Character
    if not char then return end
    local limiter = char:FindFirstChild("JumpLimiter")
    if limiter and limiter:IsA("LocalScript") then limiter.Disabled = S.disableJumpLimiter end
end

local function updateFootsteps()
    local char = LocalPlayer.Character
    if not char then return end
    local foot = char:FindFirstChild("Footsteps")
    if foot and foot:IsA("LocalScript") then foot.Disabled = S.disableFootsteps end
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
        flyState.bv.Velocity = getFlyDir() * S.flySpeed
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
    keyboard = { W = 0, A = 0, S = 0, D = 0, E = 0, Q = 0, Up = 0, Down = 0, LeftShift = 0 },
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
    local kKeyboard = Vector3.new(k.D - k.A, k.E - k.Q, k.S - k.W) * fcInput.NAV_KEYBOARD_SPEED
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
    local cameraCFrame = CFrame.new(cameraPos) * CFrame.fromOrientation(cameraRot.x, cameraRot.y, 0) * CFrame.new(vel * 64 * dt)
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

function StartFreecam(pos)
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

function StopFreecam()
    if not fcRunning then return end
    fcStopCapture()
    RunService:UnbindFromRenderStep("Freecam")
    fcPopState()
    fcRunning = false
end

-- WORLD TO SCREEN
local function worldToScreen(pos)
    local cam = Workspace.CurrentCamera
    if not cam then return Vector2.new(0, 0), false end
    local sp, on = cam:WorldToViewportPoint(pos)
    return Vector2.new(sp.X, sp.Y), on
end

-- LIGHTING
local function updateLighting()
    if S.noFog then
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
    if S.fullbright then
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

-- SKYBOX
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
    if S.skyboxEnabled then
        local preset = S.skyboxPreset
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

-- ESP CACHE & DRAWINGS
local playerHighlights = {}
local sleeperHighlights = {}
local inputConnections = {}

local function clearAllPlayerHighlights()
    for plr, entry in pairs(playerHighlights) do pcall(function() entry.hl:Destroy() end) end
    table.clear(playerHighlights)
    for model, entry in pairs(sleeperHighlights) do pcall(function() entry.hl:Destroy() end) end
    table.clear(sleeperHighlights)
end

local dropAllBtn, dropAllConn = nil, nil
local dropInvBtn, dropInvConn = nil, nil

-- FOV CIRCLES
local fovCircle = cheat.utility.new_drawing("Circle", {Thickness = 2, NumSides = 60, Filled = false, Transparency = 1})
local silentFovCircle = cheat.utility.new_drawing("Circle", {Thickness = 2, NumSides = 60, Filled = false, Transparency = 1})
local triggerFovCircle = cheat.utility.new_drawing("Circle", {Thickness = 2, NumSides = 60, Filled = false, Transparency = 1})

cheat.utility.new_renderstepped(function()
    local cam = Workspace.CurrentCamera
    local vp = cam and cam.ViewportSize or Vector2.new(1920, 1080)
    local center = vp / 2

    fovCircle.Visible = S.aimbot
    if S.aimbot then
        fovCircle.Position = center
        fovCircle.Radius = S.fovAim
        if S.fovRainbow then fovCircle.Color = Color3.fromHSV(os.clock() % 1, 1, 1)
        else fovCircle.Color = S.fovColor end
    end

    silentFovCircle.Visible = S.silentAim
    if S.silentAim then
        silentFovCircle.Position = center
        silentFovCircle.Radius = S.silentAimFov
        silentFovCircle.Color = Color3.fromRGB(255, 100, 100)
    end

    triggerFovCircle.Visible = S.triggerBot
    if S.triggerBot then
        triggerFovCircle.Position = center
        triggerFovCircle.Radius = S.triggerBotFov
        triggerFovCircle.Color = Color3.fromRGB(100, 255, 100)
    end
end)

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
local function getBonesFor(cacheKey, char)
    local cached = boneCache[cacheKey]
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
    boneCache[cacheKey] = cached
    return cached
end

local function getBones(plr, char) return getBonesFor(plr, char) end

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
    if kind == "tree" then return S.espResColorTrees end
    if kind == "stone" then return S.espResColorStone end
    if kind == "metal" then return S.espResColorMetal end
    if kind == "sulfur" then return S.espResColorSulfur end
    if kind == "hqore" then return S.espResColorHQ end
    if kind == "hqmore" then return S.espResColorHQMore end
    return S.espResColorOther
end

local sleeperDrawings = {}

local function setupSleeperDrawing(model)
    local d = sleeperDrawings[model]
    if d then return d end
    d = {
        tracer = cheat.utility.new_drawing("Line", {Thickness = 1, Visible = false}),
        box = cheat.utility.new_drawing("Square", {Thickness = 1, Visible = false, Filled = false}),
        healthBar = cheat.utility.new_drawing("Square", {Thickness = 1, Visible = false, Filled = true}),
        distText = cheat.utility.new_drawing("Text", {Size = 14, Center = true, Outline = true, Visible = false}),
        nameText = cheat.utility.new_drawing("Text", {Size = 14, Center = true, Outline = true, Visible = false}),
        weaponText = cheat.utility.new_drawing("Text", {Size = 12, Center = true, Outline = true, Visible = false}),
        skeleton = {},
    }
    for i = 1, 15 do
        d.skeleton[i] = cheat.utility.new_drawing("Line", {Thickness = 1, Visible = false})
    end
    sleeperDrawings[model] = d
    return d
end

local function removeSleeperDrawing(model)
    local d = sleeperDrawings[model]
    if not d then return end
    for _, k in ipairs({"tracer","box","healthBar","distText","nameText","weaponText"}) do
        pcall(function() d[k]:Remove() end)
    end
    for _, l in ipairs(d.skeleton) do pcall(function() l:Remove() end) end
    sleeperDrawings[model] = nil
end

-- MAIN ESP LOOP
cheat.utility.new_renderstepped(function()
    local cam = Workspace.CurrentCamera
    if not cam then return end
    local screenSize = cam.ViewportSize
    local halfX, halfY = screenSize.X * 0.5, screenSize.Y * 0.5
    local bottomOrigin = Vector2.new(halfX, screenSize.Y)
    local centerOrigin = Vector2.new(halfX, halfY)
    local camPos = cam.CFrame.Position
    local playerEspOn = S.espPlayers
    local xrayOn = isMobile and S.espXray or (S.espXrayMode == "Toggle" and (S.espXray and xrayToggled) or (S.espXray and xrayHeld))

    if not S.espXray then xrayToggled = false xrayHeld = false end
    if xrayOn and not xrayState.active then enableXrayModifier()
    elseif not xrayOn and xrayState.active then disableXrayModifier() end

    if xrayState.active then
        local now = os.clock()
        if now - xrayState.lastReapply > 2 then
            xrayState.lastReapply = now
            local amount = S.espXrayTransparency
            for v in pairs(xrayState.parts) do
                if v and v.Parent and v.LocalTransparencyModifier ~= amount then
                    pcall(function() v.LocalTransparencyModifier = amount end)
                end
            end
        end
    end

    local playerMaxDist = xrayOn and S.espXrayDistance or S.espMaxDistance
    local playerMaxDistSq = playerMaxDist * playerMaxDist
    local hlFill = 0.5 local hlOutline = 0

    local espTracersOn = S.espTracers
    local espBoxOn = S.espBox
    local espSkelOn = S.espSkeleton
    local espHealthOn = S.espHealth
    local espDistOn = S.espDistance
    local espNameOn = S.espName
    local espWeaponOn = S.espWeapon
    local ct = S.teamPlayers
    local teamCol = S.teamColor
    local espCol = S.espColor
    local sleeperCol = S.sleeperColor
    local tracerUseESP = S.espTracerUseESP
    local tracerCol = S.espTracerColor
    local tracerOrigin = S.espTracerOrigin
    local boxUseESP = S.espBoxUseESP
    local boxCol = S.espBoxColor
    local skelUseESP = S.espSkeletonUseESP
    local skelCol = S.espSkeletonColor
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
                    local o = tracerOrigin == "Bottom" and bottomOrigin or centerOrigin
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
        local sleeperOn = playerEspOn or S.espSleepers
        local showSleeperDrawings = S.espSleepers

        for _, model in pairs(sleepersFolder:GetChildren()) do
            if model:IsA("Model") then
                local entry = sleeperHighlights[model]
                local root = model:FindFirstChild("HumanoidRootPart") or model:FindFirstChild("Torso") or model:FindFirstChild("UpperTorso")
                local head = model:FindFirstChild("Head")
                local hum = model:FindFirstChildOfClass("Humanoid")
                local withinDist = false
                if root then
                    local dvec = root.Position - camPos
                    withinDist = (dvec.X*dvec.X + dvec.Y*dvec.Y + dvec.Z*dvec.Z) <= playerMaxDistSq
                end

                if sleeperOn and withinDist then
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

                if showSleeperDrawings and withinDist and head and root then
                    local d = setupSleeperDrawing(model)
                    local baseColor = sleeperCol

                    if espTracersOn then
                        local pos, on = worldToScreen(head.Position)
                        if on then
                            local o = tracerOrigin == "Bottom" and bottomOrigin or centerOrigin
                            d.tracer.From = o d.tracer.To = pos
                            d.tracer.Color = tracerUseESP and baseColor or tracerCol
                            d.tracer.Visible = true
                        else d.tracer.Visible = false end
                    elseif d.tracer.Visible then d.tracer.Visible = false end

                    local hp, onH = worldToScreen(head.Position + Vector3.new(0,1,0))
                    local rp, onR = worldToScreen(root.Position - Vector3.new(0,3.5,0))
                    if onH and onR then
                        local h = math.abs(hp.Y - rp.Y) local w = h / 1.8
                        local bc = boxUseESP and baseColor or boxCol
                        if espBoxOn then
                            d.box.Size = Vector2.new(w, h) d.box.Position = Vector2.new(hp.X - w/2, hp.Y)
                            d.box.Color = bc d.box.Visible = true
                        else d.box.Visible = false end
                        if espHealthOn and hum then
                            local maxH = math.max(hum.MaxHealth, 1)
                            local frac = math.clamp(hum.Health / maxH, 0, 1)
                            d.healthBar.Size = Vector2.new(3, h * frac)
                            d.healthBar.Position = Vector2.new(hp.X - w/2 - 5, hp.Y + (h - h * frac))
                            d.healthBar.Color = Color3.fromHSV(frac * 0.33, 1, 1)
                            d.healthBar.Visible = true
                        else d.healthBar.Visible = false end
                        if espDistOn then
                            local dvec = root.Position - camPos
                            d.distText.Text = tostring(math.floor(math.sqrt(dvec.X*dvec.X + dvec.Y*dvec.Y + dvec.Z*dvec.Z))) .. "m"
                            d.distText.Position = Vector2.new(hp.X, rp.Y + 15) d.distText.Color = bc d.distText.Visible = true
                        else d.distText.Visible = false end
                        if espNameOn then
                            d.nameText.Text = model.Name d.nameText.Position = Vector2.new(hp.X, hp.Y - 15)
                            d.nameText.Color = bc d.nameText.Visible = true
                        else d.nameText.Visible = false end
                        if espWeaponOn then
                            local tool = model:FindFirstChildOfClass("Tool")
                            if tool then
                                d.weaponText.Text = tool.Name d.weaponText.Position = Vector2.new(hp.X, hp.Y - 30)
                                d.weaponText.Color = bc d.weaponText.Visible = true
                            elseif d.weaponText.Visible then d.weaponText.Visible = false end
                        elseif d.weaponText.Visible then d.weaponText.Visible = false end
                    else
                        d.box.Visible = false d.healthBar.Visible = false d.distText.Visible = false d.nameText.Visible = false
                        if d.weaponText.Visible then d.weaponText.Visible = false end
                    end

                    if espSkelOn then
                        local bc2 = getBonesFor(model, model)
                        if bc2 then
                            local sc = skelUseESP and baseColor or skelCol
                            local lines = d.skeleton
                            for i = 1, bc2.count do
                                local p = bc2.parts[i]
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
                            for i = bc2.count + 1, #lines do lines[i].Visible = false end
                        else
                            for _, l in ipairs(d.skeleton) do l.Visible = false end
                        end
                    else
                        for _, l in ipairs(d.skeleton) do l.Visible = false end
                    end
                else
                    local d = sleeperDrawings[model]
                    if d then
                        d.tracer.Visible = false
                        d.box.Visible = false
                        d.healthBar.Visible = false
                        d.distText.Visible = false
                        d.nameText.Visible = false
                        d.weaponText.Visible = false
                        for _, l in ipairs(d.skeleton) do l.Visible = false end
                    end
                end
            end
        end

        for model, entry in pairs(sleeperHighlights) do
            if not model.Parent then pcall(function() entry.hl:Destroy() end) sleeperHighlights[model] = nil end
        end
        for model, _ in pairs(sleeperDrawings) do
            if not model.Parent then removeSleeperDrawing(model) end
        end
    end

    if S.espResources then
        refreshResourceCache()
        resFrameId = resFrameId + 1
        local maxDist = S.espResMaxDistance
        local maxDistSq = maxDist * maxDist
        local showBox = S.espResBox
        local showName = S.espResName
        local showDist = S.espResDistance
        local showHL = S.espResHighlight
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
    local lower = keyString:lower()
    if input.UserInputType == Enum.UserInputType.MouseButton1 and lower == "mousebutton1" then return true end
    if input.UserInputType == Enum.UserInputType.MouseButton2 and lower == "mousebutton2" then return true end
    if input.UserInputType == Enum.UserInputType.MouseButton3 and lower == "mousebutton3" then return true end
    if input.UserInputType == Enum.UserInputType.Keyboard then
        local ok, kc = pcall(function() return Enum.KeyCode[keyString] end)
        if ok and kc and input.KeyCode == kc then return true end
    end
    return false
end

local function isKeyDown(keyString)
    if keyString == "" then return false end
    local lower = keyString:lower()
    if lower == "mousebutton1" then return UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton1) end
    if lower == "mousebutton2" then return UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton2) end
    if lower == "mousebutton3" then return UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton3) end
    local ok, kc = pcall(function() return Enum.KeyCode[keyString] end)
    if ok and kc then return UserInputService:IsKeyDown(kc) end
    return false
end

local zoomHeld, zoomToggled = false, false
local defaultFov = getgenv().BismuthDefaultFov or 70
local floorDropHeld, floorDropToggled = false, false
local aimbotHeld, aimbotToggled = false, false
local silentHeld, silentToggled = false, false
local triggerHeld, triggerToggled = false, false
local flyHeld, flyToggled = false, false
local noclipHeld, noclipToggled = false, false
local freecamHeld, freecamToggled = false, false

trackConnection(UserInputService.InputBegan:Connect(function(input, gp)
    if gp then return end
    if S.zoomEnabled and getInputKey(input, S.zoomKey) then
        if S.zoomMode == "Toggle" then zoomToggled = not zoomToggled
        else zoomHeld = true end
    end
    if S.espXray and getInputKey(input, S.espXrayKey) then
        if S.espXrayMode == "Toggle" then xrayToggled = not xrayToggled
        else xrayHeld = true end
    end
    if S.floorDropEnabled and getInputKey(input, S.floorDropKey) then
        if S.floorDropMode == "Toggle" then floorDropToggled = not floorDropToggled
        else floorDropHeld = true end
    end
    if S.aimbot and getInputKey(input, S.aimbotKey) then
        if S.aimbotMode == "Toggle" then aimbotToggled = not aimbotToggled
        else aimbotHeld = true end
    end
    if S.silentAim and getInputKey(input, S.silentAimKey) then
        if S.silentAimMode == "Toggle" then silentToggled = not silentToggled
        else silentHeld = true end
    end
    if S.triggerBot and getInputKey(input, S.triggerBotKey) then
        if S.triggerBotMode == "Toggle" then triggerToggled = not triggerToggled
        else triggerHeld = true end
    end
    if S.flyEnabled and getInputKey(input, S.flyKey) then
        if S.flyMode == "Toggle" then flyToggled = not flyToggled
        else flyHeld = true end
    end
    if S.noclipEnabled and getInputKey(input, S.noclipKey) then
        if S.noclipMode == "Toggle" then noclipToggled = not noclipToggled
        else noclipHeld = true end
    end
    if S.freecamEnabled and getInputKey(input, S.freecamKey) then
        if S.freecamMode == "Toggle" then freecamToggled = not freecamToggled
        else freecamHeld = true end
    end
end))

trackConnection(UserInputService.InputBegan:Connect(function(input, gp)
    if gp then return end
    if input.UserInputType ~= Enum.UserInputType.Keyboard then return end
    local focused = false
    pcall(function() focused = UserInputService:GetFocusedTextBox() ~= nil end)
    if focused then return end
    local key = Enum.KeyCode[S.toggleKey or "RightShift"] or Enum.KeyCode.RightShift
    if input.KeyCode == key then
        shown = not shown
    end
end))

trackConnection(UserInputService.InputEnded:Connect(function(input)
    if getInputKey(input, S.zoomKey) then zoomHeld = false end
    if getInputKey(input, S.espXrayKey) then xrayHeld = false end
    if getInputKey(input, S.floorDropKey) then floorDropHeld = false end
    if getInputKey(input, S.aimbotKey) then aimbotHeld = false end
    if getInputKey(input, S.silentAimKey) then silentHeld = false end
    if getInputKey(input, S.triggerBotKey) then triggerHeld = false end
    if getInputKey(input, S.flyKey) then flyHeld = false end
    if getInputKey(input, S.noclipKey) then noclipHeld = false end
    if getInputKey(input, S.freecamKey) then freecamHeld = false end
end))

cheat.utility.new_renderstepped(function()
    if fcRunning then return end
    local cam = Workspace.CurrentCamera
    if not cam then return end
    Camera = cam

    local zoomActive = isMobile and S.zoomEnabled
        or (S.zoomMode == "Toggle" and (S.zoomEnabled and zoomToggled)
        or (S.zoomEnabled and zoomHeld))
    if not S.zoomEnabled then zoomToggled = false zoomHeld = false end

    if zoomActive then
        if cam.FieldOfView ~= S.zoomAmount then cam.FieldOfView = S.zoomAmount end
    elseif S.fovEnabled then
        if cam.FieldOfView ~= S.fovValue then cam.FieldOfView = S.fovValue end
    else
        if cam.FieldOfView ~= defaultFov then cam.FieldOfView = defaultFov end
    end
end)

cheat.utility.new_renderstepped(function()
    if not S.floorDropEnabled then
        if floorDropToggled then floorDropToggled = false end
        floorDropHeld = false
        return
    end
    local active
    if isMobile then active = true
    elseif S.floorDropMode == "Toggle" then active = floorDropToggled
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

-- TARGET FINDING
local function isMate(plr)
    local ct = S.teamPlayers
    if ct then for _, n in ipairs(ct) do if n == plr.Name then return true end end end
    if plr.Team and LocalPlayer.Team and plr.Team == LocalPlayer.Team then return true end
    return false
end

local function findTarget(fov, partName, maxDist, teamCheck, wallCheck, params)
    if not LocalPlayer.Character then return nil end
    local cam = Workspace.CurrentCamera
    if not cam then return nil end
    local center = cam.ViewportSize / 2
    local origin = cam.CFrame.Position
    local closest, shortest = nil, fov
    local targetPart = nil

    for _, plr in ipairs(Players:GetPlayers()) do
        if plr ~= LocalPlayer and plr.Character then
            local char = plr.Character
            local hum = char:FindFirstChildOfClass("Humanoid")
            local part = char:FindFirstChild(partName) or char:FindFirstChild("Head")
            if hum and part and hum.Health > 0 then
                if not (teamCheck and isMate(plr)) then
                    local dist = (part.Position - origin).Magnitude
                    if dist <= maxDist then
                        local sp, on = cam:WorldToViewportPoint(part.Position)
                        if on then
                            local dx = sp.X - center.X
                            local dy = sp.Y - center.Y
                            local d = math.sqrt(dx*dx + dy*dy)
                            if d < shortest then
                                local blocked = false
                                if wallCheck and params then
                                    local dir = part.Position - origin
                                    params.FilterDescendantsInstances = { LocalPlayer.Character, char }
                                    local res = Workspace:Raycast(origin, dir, params)
                                    if res and res.Instance and not res.Instance:IsDescendantOf(char) then
                                        blocked = true
                                    end
                                end
                                if not blocked then
                                    shortest = d
                                    closest = plr
                                    targetPart = part
                                end
                            end
                        end
                    end
                end
            end
        end
    end
    return closest, targetPart
end

-- AIMBOT
local function moveMouseToTarget(part, smooth)
    local cam = Workspace.CurrentCamera
    if not cam or not part then return end
    local sp, on = cam:WorldToViewportPoint(part.Position)
    if not on then return end
    local vp = cam.ViewportSize
    local cx, cy = vp.X * 0.5, vp.Y * 0.5
    local dx, dy = sp.X - cx, sp.Y - cy
    if smooth and smooth > 0 then
        local factor = 1 - smooth
        dx = dx * factor
        dy = dy * factor
    end
    if mousemoverel then
        mousemoverel(dx, dy)
    else
        cam.CFrame = CFrame.new(cam.CFrame.Position, part.Position)
    end
end

cheat.utility.new_renderstepped(function()
    if not S.aimbot then
        aimbotToggled = false
        aimbotHeld = false
        return
    end
    local active
    if isMobile then active = true
    elseif S.aimbotMode == "Toggle" then active = aimbotToggled
    else active = aimbotHeld end
    if not active then return end

    local plr, part = findTarget(S.fovAim, S.aimPart, S.aimbotMaxDistance, S.teamCheck, S.wallCheck, raycastParams)
    if not part then return end

    local origin = getShotOrigin()
    local predicted = getPredicted(part, origin, S.aimbotPrediction, S.aimbotPredictionTime)
    if not predicted then return end

    local cam = Workspace.CurrentCamera
    if not cam then return end
    local sp, on = cam:WorldToViewportPoint(predicted)
    if not on then return end
    local vp = cam.ViewportSize
    local cx, cy = vp.X * 0.5, vp.Y * 0.5
    local dx, dy = sp.X - cx, sp.Y - cy
    local smooth = tonumber(S.aimbotSmoothness) or 0
    if smooth > 0 then
        local factor = 1 - smooth
        dx = dx * factor
        dy = dy * factor
    end
    if mousemoverel then
        mousemoverel(dx, dy)
    else
        cam.CFrame = CFrame.new(cam.CFrame.Position, predicted)
    end
end)

-- SILENT AIM
local silentAccum = 0

local function performSilentShot(targetPart)
    local origin = getShotOrigin()
    local tool = LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Tool")
    local name = tool and tool.Name:lower() or ""
    local predicted, dir
    if name:find("bow") then
        predicted = getBowPredicted(targetPart, origin, S.silentAimPrediction, S.silentAimPredictionTime, true)
        if not predicted then return false end
        dir = predicted - origin
        return sendBowFire(origin, dir)
    elseif name:find("double") or name:find("barrel") then
        predicted = getPredicted(targetPart, origin, S.silentAimPrediction, S.silentAimPredictionTime)
        if not predicted then return false end
        dir = predicted - origin
        return sendDoubleBarrelFire(origin, dir, targetPart, predicted, S.silentAimSeed)
    else
        predicted = getPredicted(targetPart, origin, S.silentAimPrediction, S.silentAimPredictionTime)
        if not predicted then return false end
        dir = predicted - origin
        return sendFire(origin, dir, targetPart, S.silentAimSeed, false)
    end
end

cheat.utility.new_renderstepped(function(dt)
    if not S.silentAim then
        silentToggled = false
        silentHeld = false
        silentAccum = 0
        return
    end
    local active
    if isMobile then active = true
    elseif S.silentAimMode == "Toggle" then active = silentToggled
    else active = silentHeld end
    if not active then silentAccum = 0 return end

    local plr, part = findTarget(S.silentAimFov, S.silentAimPart, S.silentAimMaxDistance, S.silentAimTeamCheck, S.silentAimWallCheck, raycastParams)
    if not part then silentAccum = 0 return end

    if S.silentAimAutoFire then
        silentAccum = silentAccum + dt
        local interval = 1 / math.max(S.silentAimFireRate, 1)
        if silentAccum >= interval then
            silentAccum = 0
            performSilentShot(part)
        end
    end
end)

trackConnection(UserInputService.InputBegan:Connect(function(input, gp)
    if gp then return end
    if not S.silentAim then return end
    if not getInputKey(input, S.silentAimKey) then return end
    if S.silentAimAutoFire then return end
    local plr, part = findTarget(S.silentAimFov, S.silentAimPart, S.silentAimMaxDistance, S.silentAimTeamCheck, S.silentAimWallCheck, raycastParams)
    if part then performSilentShot(part) end
end))

-- TRIGGER BOT
local triggerLastFire = 0

cheat.utility.new_renderstepped(function()
    if not S.triggerBot then
        triggerToggled = false
        triggerHeld = false
        return
    end
    local active
    if isMobile then active = true
    elseif S.triggerBotMode == "Toggle" then active = triggerToggled
    else active = triggerHeld end
    if not active then return end

    local cam = Workspace.CurrentCamera
    if not cam then return end
    local plr, part = findTarget(S.triggerBotFov, S.triggerBotPart, S.silentAimMaxDistance, S.triggerBotTeamCheck, S.triggerBotWallCheck, raycastParams)
    if not part then return end

    local now = os.clock()
    if now - triggerLastFire < (S.triggerBotDelay / 1000) then return end
    triggerLastFire = now

    local origin = getShotOrigin()
    local predicted = getPredicted(part, origin, S.triggerBotPrediction, S.triggerBotPredictionTime)
    if not predicted then return end
    local dir = predicted - origin
    sendFire(origin, dir, part, S.triggerBotSeed, true)
end)

-- AUTO FARM LOOP
cheat.utility.new_heartbeat(function()
    if not S.autoFarm then
        if autoFarmTarget then
            clearFarmHighlights()
            autoFarmTarget = nil
            autoFarmSwingTarget = nil
            autoFarmHitPos = nil
        end
        return
    end
    local char = LocalPlayer.Character
    local root = char and char:FindFirstChild("HumanoidRootPart")
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    if not root or not hum then return end
    local now = os.clock()
    if now - autoFarmLastScan >= 0.5 then
        autoFarmLastScan = now
        local model, swingTarget, hitPos, dist = findNearestResource(S.autoFarmDistance)
        if model then
            autoFarmTarget = model
            autoFarmSwingTarget = swingTarget
            autoFarmHitPos = hitPos
            showFarmTarget(model)
        else
            clearFarmHighlights()
            autoFarmTarget = nil
            autoFarmSwingTarget = nil
            autoFarmHitPos = nil
        end
    end
    if autoFarmTarget and autoFarmTarget.Parent and autoFarmHitPos then
        local d = (autoFarmHitPos - root.Position).Magnitude
        if d > 6 then
            hum:MoveTo(autoFarmHitPos)
        elseif now - autoFarmLastSwing >= S.autoFarmDelay then
            autoFarmLastSwing = now
            if SwingRemote then
                pcall(function() SwingRemote:FireServer(autoFarmSwingTarget, autoFarmHitPos) end)
            end
        end
    end
end)

-- FLY / NOCLIP / FREECAM STATE LOOP
cheat.utility.new_heartbeat(function()
    local flyActive
    if isMobile then flyActive = S.flyEnabled
    elseif S.flyMode == "Toggle" then flyActive = S.flyEnabled and flyToggled
    else flyActive = S.flyEnabled and flyHeld end
    if flyActive then enableFlyInternal() else disableFlyInternal() end

    local noclipActive
    if isMobile then noclipActive = S.noclipEnabled
    elseif S.noclipMode == "Toggle" then noclipActive = S.noclipEnabled and noclipToggled
    else noclipActive = S.noclipEnabled and noclipHeld end
    if noclipActive then enableNoclipInternal() else disableNoclipInternal() end

    local freecamActive
    if isMobile then freecamActive = S.freecamEnabled
    elseif S.freecamMode == "Toggle" then freecamActive = S.freecamEnabled and freecamToggled
    else freecamActive = S.freecamEnabled and freecamHeld end
    if freecamActive then
        if not fcRunning then StartFreecam() end
    else
        if fcRunning then StopFreecam() end
    end
end)

-- MISC UPDATERS LOOP
local lastMiscUpdate = 0
cheat.utility.new_heartbeat(function()
    local now = os.clock()
    if now - lastMiscUpdate < 0.25 then return end
    lastMiscUpdate = now
    updateLongNeck()
    updateAnimate()
    updateJumpLimiter()
    updateFootsteps()
end)

-- LIGHTING LOOP
local lastLightingUpdate = 0
cheat.utility.new_heartbeat(function()
    local now = os.clock()
    if now - lastLightingUpdate < 0.5 then return end
    lastLightingUpdate = now
    updateLighting()
end)

-- ========== 7. UNLOAD EXTENSION ==========
local baseUnload = cheat.utility.unload
cheat.utility.unload = function()
    if cheat.unloaded then return end
    if imguiConn then
        pcall(function() imguiConn:Disconnect() end)
        imguiConn = nil
    end
    if StopFreecam then pcall(StopFreecam) end
    if disableFlyInternal then pcall(disableFlyInternal) end
    if disableNoclipInternal then pcall(disableNoclipInternal) end
    if disableXrayModifier then pcall(disableXrayModifier) end
    clearAllPlayerHighlights()
    clearAllResHighlights()
    baseUnload()
end
getgenv().BismuthUnload = cheat.utility.unload
