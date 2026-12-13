local Players = game:GetService("Players")
local Lighting = game:GetService("Lighting")
local HttpService = game:GetService("HttpService")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local cheat = {
    connections = {
        heartbeats = {},
        renderstepped = {}
    },
    drawings = {},
    hooks = {}
}

cheat.utility = {}

do
    cheat.utility.new_heartbeat = function(func)
        local obj = {}
        cheat.connections.heartbeats[func] = func
        function obj:Disconnect()
            if func then
                cheat.connections.heartbeats[func] = nil
                func = nil
            end
        end
        return obj
    end

    cheat.utility.new_renderstepped = function(func)
        local obj = {}
        cheat.connections.renderstepped[func] = func
        function obj:Disconnect()
            if func then
                cheat.connections.renderstepped[func] = nil
                func = nil
            end
        end
        return obj
    end

    cheat.utility.new_drawing = function(drawobj, args)
        local obj = Drawing.new(drawobj)
        for i, v in pairs(args) do
            obj[i] = v
        end
        cheat.drawings[obj] = obj
        return obj
    end

    local connection = RunService.Heartbeat:Connect(function(delta)
        for _, func in pairs(cheat.connections.heartbeats) do
            func(delta)
        end
    end)

    local connection1 = RunService.RenderStepped:Connect(function(delta)
        for _, func in pairs(cheat.connections.renderstepped) do
            func(delta)
        end
    end)

    cheat.utility.unload = function()
        connection:Disconnect()
        connection1:Disconnect()
        
        table.clear(cheat.connections.heartbeats)
        table.clear(cheat.connections.renderstepped)

        for drawing, _ in pairs(cheat.drawings) do
            pcall(function() drawing:Remove() end)
            cheat.drawings[drawing] = nil
        end

        for hooked, original in pairs(cheat.hooks) do
            if type(original) == "function" then
                hookfunction(hooked, clonefunction(original))
            elseif type(original) == "table" then
                hookmetamethod(original["instance"], original["metamethod"], clonefunction(original["func"]))
            end
        end
        table.clear(cheat.hooks)
    end
end

local Iris = loadstring(game:HttpGet("https://raw.githubusercontent.com/hellotheren/Bismuth/refs/heads/main/library.lua"))().Init(game.CoreGui)

local LocalPlayer = Players.LocalPlayer
local Camera = Workspace.CurrentCamera

for _, obj in pairs(LocalPlayer.PlayerGui:GetChildren()) do
    if obj:IsA("ScreenGui") and obj:FindFirstChildOfClass("LocalScript") and #obj:GetChildren() == 1 and obj.Name ~= "ShopHolder" and #obj.Name == 10 then
        obj:FindFirstChildOfClass("LocalScript").Enabled = false
    end
end

if not getgenv().Light_Original then
    getgenv().Light_Original = {
        FogEnd = Lighting.FogEnd,
        FogStart = Lighting.FogStart,
        Brightness = Lighting.Brightness,
        ClockTime = Lighting.ClockTime,
        GlobalShadows = Lighting.GlobalShadows,
        Ambient = Lighting.Ambient,
        OutdoorAmbient = Lighting.OutdoorAmbient,
    }
end

local S = {
    walkSpeed = Iris.State(16),
    jumpPower = Iris.State(50),
    infiniteJump = Iris.State(false),

    aimbot = Iris.State(false),
    aimbotKey = Iris.State("E"),
    aimPart = Iris.State("Head"),
    fovAim = Iris.State(120),
    fovColor = Iris.State(Color3.fromRGB(255, 255, 255)),
    fovRainbow = Iris.State(false),
    teamCheck = Iris.State(false),
    wallCheck = Iris.State(false),

    noFog = Iris.State(false),
    fullbright = Iris.State(false),
    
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
raycastParams.FilterDescendantsInstances = {LocalPlayer.Character, Camera}
raycastParams.FilterType = Enum.RaycastFilterType.Exclude
raycastParams.IgnoreWater = true

local function unloadGui()
    if Iris and Iris.Shutdown then
        pcall(Iris.Shutdown)
    end
    cheat.utility.unload()
    UserInputService.MouseIconEnabled = true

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
            hl.Name = "ESP"
            hl.Adornee = plr.Character
            
            local isTeammate = false
            local currentTeam = S.teamPlayers:get()
            if currentTeam then
                for _, name in ipairs(currentTeam) do
                    if name == plr.Name then isTeammate = true; break end
                end
            end

            local finalColor
            if isTeammate then
                finalColor = S.teamColor:get()
            else
                finalColor = S.espColor:get()
            end

            hl.FillColor = finalColor
            hl.OutlineColor = finalColor 
            hl.FillTransparency = 0.5
            hl.OutlineTransparency = 0
        end
    end

    if sleepersFolder then
        for _, model in pairs(sleepersFolder:GetChildren()) do
            if model and model:IsA("Model") then
                local hl = Instance.new("Highlight", model)
                hl.Name = "ESP"
                hl.Adornee = model
                
                local sColor = S.sleeperColor:get()
                hl.FillColor = sColor
                hl.OutlineColor = sColor
                hl.FillTransparency = 0.5
                hl.OutlineTransparency = 0
            end
        end
    end
end

local cursorH = cheat.utility.new_drawing("Line", {Thickness = 2, Visible = true})
local cursorV = cheat.utility.new_drawing("Line", {Thickness = 2, Visible = true})
local cursorDot = cheat.utility.new_drawing("Circle", {Filled = true, Visible = false})

UserInputService.MouseIconEnabled = false

cheat.utility.new_renderstepped(function()
    local mouse = UserInputService:GetMouseLocation()
    local size = S.cursorSize:get()
    local color = S.cursorColor:get()
    local style = S.cursorStyle:get()
    
    cursorH.Color = color
    cursorV.Color = color
    cursorDot.Color = color

    if style == "Crosshair" then
        cursorH.Visible = true
        cursorV.Visible = true
        cursorDot.Visible = false
        cursorH.Thickness = 2
        cursorV.Thickness = 2
        cursorH.From = Vector2.new(mouse.X - size, mouse.Y)
        cursorH.To = Vector2.new(mouse.X + size, mouse.Y)
        cursorV.From = Vector2.new(mouse.X, mouse.Y - size)
        cursorV.To = Vector2.new(mouse.X, mouse.Y + size)
    elseif style == "Dot" then
        cursorH.Visible = false
        cursorV.Visible = false
        cursorDot.Visible = true
        cursorDot.Position = mouse
        cursorDot.Radius = size / 2
    end
end)

local fovCircle = cheat.utility.new_drawing("Circle", {
    Thickness = 2, 
    NumSides = 60, 
    Filled = false, 
    Transparency = 1
})

cheat.utility.new_renderstepped(function()
    fovCircle.Position = Camera.ViewportSize / 2
    fovCircle.Radius = S.fovAim:get()
    fovCircle.Visible = S.aimbot:get()

    if S.fovRainbow:get() then
        local hue = tick() % 1
        fovCircle.Color = Color3.fromHSV(hue, 1, 1)
    else
        fovCircle.Color = S.fovColor:get()
    end
end)

local tracers = {}
local boxes = {}
local skeletons = {}
local healthBars = {}
local distanceTexts = {}
local nameTexts = {}

local r15Bones = {
    {"Head", "UpperTorso"},
    {"UpperTorso", "LowerTorso"},
    {"UpperTorso", "LeftUpperArm"},
    {"LeftUpperArm", "LeftLowerArm"},
    {"LeftLowerArm", "LeftHand"},
    {"UpperTorso", "RightUpperArm"},
    {"RightUpperArm", "RightLowerArm"},
    {"RightLowerArm", "RightHand"},
    {"LowerTorso", "LeftUpperLeg"},
    {"LeftUpperLeg", "LeftLowerLeg"},
    {"LeftLowerLeg", "LeftFoot"},
    {"LowerTorso", "RightUpperLeg"},
    {"RightUpperLeg", "RightLowerLeg"},
    {"RightLowerLeg", "RightFoot"}
}
local r6Bones = {
    {"Head", "Torso"},
    {"Torso", "Left Arm"},
    {"Torso", "Right Arm"},
    {"Torso", "Left Leg"},
    {"Torso", "Right Leg"}
}

local function setupPlayerDrawings(plr)
    if plr ~= LocalPlayer then
        tracers[plr] = cheat.utility.new_drawing("Line", {Thickness = 1, Visible = false})
        boxes[plr] = cheat.utility.new_drawing("Square", {Thickness = 1, Visible = false, Filled = false})
        healthBars[plr] = cheat.utility.new_drawing("Square", {Thickness = 1, Visible = false, Filled = true})
        distanceTexts[plr] = cheat.utility.new_drawing("Text", {Size = 14, Center = true, Outline = true, Visible = false})
        nameTexts[plr] = cheat.utility.new_drawing("Text", {Size = 14, Center = true, Outline = true, Visible = false})
        
        skeletons[plr] = {}
        for i = 1, 15 do
            skeletons[plr][i] = cheat.utility.new_drawing("Line", {Thickness = 1, Visible = false})
        end
    end
end

local function removePlayerDrawings(plr)
    if tracers[plr] then tracers[plr]:Remove() tracers[plr] = nil end
    if boxes[plr] then boxes[plr]:Remove() boxes[plr] = nil end
    if healthBars[plr] then healthBars[plr]:Remove() healthBars[plr] = nil end
    if distanceTexts[plr] then distanceTexts[plr]:Remove() distanceTexts[plr] = nil end
    if nameTexts[plr] then nameTexts[plr]:Remove() nameTexts[plr] = nil end
    if skeletons[plr] then
        for _, line in ipairs(skeletons[plr]) do line:Remove() end
        skeletons[plr] = nil
    end
end

for _, plr in pairs(Players:GetPlayers()) do setupPlayerDrawings(plr) end
Players.PlayerAdded:Connect(setupPlayerDrawings)
Players.PlayerRemoving:Connect(removePlayerDrawings)

cheat.utility.new_renderstepped(function()
    local screenSize = Camera.ViewportSize
    
    for plr, tracer in pairs(tracers) do
        if plr.Character and plr.Character:FindFirstChild("Humanoid") and plr.Character.Humanoid.Health > 0 and (plr.Character:FindFirstChild("Head") or plr.Character:FindFirstChild("HumanoidRootPart")) then
            local isTeammate = false
            local currentTeam = S.teamPlayers:get()
            if currentTeam then
                for _, name in ipairs(currentTeam) do
                    if name == plr.Name then isTeammate = true; break end
                end
            end

            local baseColor = isTeammate and S.teamColor:get() or S.espColor:get()
            
            if S.espTracers:get() and S.espPlayers:get() then
                local targetPart = plr.Character:FindFirstChild("Head") or plr.Character:FindFirstChild("HumanoidRootPart")
                local pos, onScreen = Camera:WorldToViewportPoint(targetPart.Position)
                if onScreen then
                    local originPos
                    if S.espTracerOrigin:get() == "Bottom" then
                        originPos = Vector2.new(screenSize.X / 2, screenSize.Y)
                    else
                        originPos = Vector2.new(screenSize.X / 2, screenSize.Y / 2)
                    end
                    tracer.From = originPos
                    tracer.To = Vector2.new(pos.X, pos.Y)
                    tracer.Color = S.espTracerUseESP:get() and baseColor or S.espTracerColor:get()
                    tracer.Visible = true
                else
                    tracer.Visible = false
                end
            else
                tracer.Visible = false
            end

            local box = boxes[plr]
            local healthBar = healthBars[plr]
            local distText = distanceTexts[plr]
            local nameText = nameTexts[plr]
            
            if (S.espBox:get() or S.espHealth:get() or S.espDistance:get() or S.espName:get()) and S.espPlayers:get() then
                local head = plr.Character:FindFirstChild("Head")
                local root = plr.Character:FindFirstChild("HumanoidRootPart") or plr.Character:FindFirstChild("Torso") or plr.Character:FindFirstChild("UpperTorso")
                local hum = plr.Character:FindFirstChild("Humanoid")
                
                if head and root and hum then
                    local headPos, onScreenHead = Camera:WorldToViewportPoint(head.Position + Vector3.new(0, 1, 0))
                    local rootPos, onScreenRoot = Camera:WorldToViewportPoint(root.Position - Vector3.new(0, 3.5, 0))
                    
                    if onScreenHead and onScreenRoot then
                        local height = math.abs(headPos.Y - rootPos.Y)
                        local width = height / 1.8
                        local boxColor = S.espBoxUseESP:get() and baseColor or S.espBoxColor:get()
                        
                        if S.espBox:get() then
                            box.Size = Vector2.new(width, height)
                            box.Position = Vector2.new(headPos.X - width / 2, headPos.Y)
                            box.Color = boxColor
                            box.Visible = true
                        else
                            box.Visible = false
                        end
                        
                        if S.espHealth:get() then
                            healthBar.Size = Vector2.new(3, height * (hum.Health / hum.MaxHealth))
                            healthBar.Position = Vector2.new(headPos.X - width / 2 - 5, headPos.Y + (height - (height * (hum.Health / hum.MaxHealth))))
                            healthBar.Color = Color3.fromHSV(hum.Health / hum.MaxHealth * 0.33, 1, 1)
                            healthBar.Visible = true
                        else
                            healthBar.Visible = false
                        end
                        
                        if S.espDistance:get() then
                            local distance = math.floor((root.Position - Camera.CFrame.Position).Magnitude)
                            distText.Text = tostring(distance) .. "m"
                            distText.Position = Vector2.new(headPos.X, rootPos.Y + 15)
                            distText.Color = boxColor
                            distText.Visible = true
                        else
                            distText.Visible = false
                        end

                        if S.espName:get() then
                            nameText.Text = plr.Name
                            nameText.Position = Vector2.new(headPos.X, headPos.Y - 15)
                            nameText.Color = boxColor
                            nameText.Visible = true
                        else
                            nameText.Visible = false
                        end
                    else
                        box.Visible = false
                        healthBar.Visible = false
                        distText.Visible = false
                        nameText.Visible = false
                    end
                else
                    box.Visible = false
                    healthBar.Visible = false
                    distText.Visible = false
                    nameText.Visible = false
                end
            else
                box.Visible = false
                healthBar.Visible = false
                distText.Visible = false
                nameText.Visible = false
            end

            if S.espSkeleton:get() and S.espPlayers:get() then
                local isR15 = plr.Character:FindFirstChild("UpperTorso") ~= nil
                local bonesList = isR15 and r15Bones or r6Bones
                local skelColor = S.espSkeletonUseESP:get() and baseColor or S.espSkeletonColor:get()
                
                for i, bone in ipairs(bonesList) do
                    local line = skeletons[plr][i]
                    local part1 = plr.Character:FindFirstChild(bone[1])
                    local part2 = plr.Character:FindFirstChild(bone[2])
                    
                    if part1 and part2 then
                        local p1, on1 = Camera:WorldToViewportPoint(part1.Position)
                        local p2, on2 = Camera:WorldToViewportPoint(part2.Position)
                        
                        if on1 and on2 then
                            line.From = Vector2.new(p1.X, p1.Y)
                            line.To = Vector2.new(p2.X, p2.Y)
                            line.Color = skelColor
                            line.Visible = true
                        else
                            line.Visible = false
                        end
                    else
                        line.Visible = false
                    end
                end
                
                for i = #bonesList + 1, #skeletons[plr] do
                    skeletons[plr][i].Visible = false
                end
            else
                for _, line in ipairs(skeletons[plr]) do line.Visible = false end
            end
        else
            tracer.Visible = false
            if boxes[plr] then boxes[plr].Visible = false end
            if healthBars[plr] then healthBars[plr].Visible = false end
            if distanceTexts[plr] then distanceTexts[plr].Visible = false end
            if nameTexts[plr] then nameTexts[plr].Visible = false end
            if skeletons[plr] then
                for _, line in ipairs(skeletons[plr]) do line.Visible = false end
            end
        end
    end
end)

local function getInputKey(input, keyString)
    if keyString == "" then return false end
    
    if input.UserInputType == Enum.UserInputType.MouseButton1 and keyString:lower() == "mousebutton1" then return true end
    if input.UserInputType == Enum.UserInputType.MouseButton2 and keyString:lower() == "mousebutton2" then return true end
    if input.UserInputType == Enum.UserInputType.MouseButton3 and keyString:lower() == "mousebutton3" then return true end
    
    if input.UserInputType == Enum.UserInputType.Keyboard then
        local success, keyCode = pcall(function() return Enum.KeyCode[keyString] end)
        if success and keyCode and input.KeyCode == keyCode then 
            return true 
        end
    end
    
    return false
end

local zoomHeld = false
local defaultFov = 80

UserInputService.InputBegan:Connect(function(input, gameProcessed)
    if gameProcessed then return end
    if not S.zoomEnabled:get() then return end
    if getInputKey(input, S.zoomKey:get()) then
        zoomHeld = true
    end
end)

UserInputService.InputEnded:Connect(function(input, gameProcessed)
    if getInputKey(input, S.zoomKey:get()) then
        zoomHeld = false
    end
end)

cheat.utility.new_renderstepped(function()
    if S.zoomEnabled:get() and zoomHeld then
        local targetFov = S.zoomAmount:get()
        if Camera.FieldOfView ~= targetFov then
            Camera.FieldOfView = targetFov
        end
    else
        if not S.fovEnabled:get() and Camera.FieldOfView ~= defaultFov then
            Camera.FieldOfView = defaultFov
        end
    end
end)

local function getClosestTarget()
    local closest = nil
    local shortestDistance = S.fovAim:get()
    local center = Camera.ViewportSize / 2
    raycastParams.FilterDescendantsInstances = {LocalPlayer.Character, Camera}
    local partName = S.aimPart:get()

    for _, plr in pairs(Players:GetPlayers()) do
        if plr ~= LocalPlayer and plr.Character and plr.Character:FindFirstChild("Humanoid") then
            local hum = plr.Character.Humanoid
            local isDead = hum.Health <= 0
            local isTeammate = (S.teamCheck:get() and plr.Team == LocalPlayer.Team)
            
            local currentTeam = S.teamPlayers:get()
            if currentTeam then
                for _, name in ipairs(currentTeam) do
                    if name == plr.Name then isTeammate = true; break end
                end
            end

            local pName = partName
            if pName == "Torso" and plr.Character:FindFirstChild("UpperTorso") then pName = "UpperTorso" end
            local targetPart = plr.Character:FindFirstChild(pName)

            if not isDead and not isTeammate and targetPart then
                local screenPos, onScreen = Camera:WorldToViewportPoint(targetPart.Position)
                if onScreen then
                    local distance = (Vector2.new(screenPos.X, screenPos.Y) - center).Magnitude
                    if distance < shortestDistance then
                        local canSee = true
                        if S.wallCheck:get() then
                            local rayResult = Workspace:Raycast(Camera.CFrame.Position, (targetPart.Position - Camera.CFrame.Position), raycastParams)
                            if rayResult and rayResult.Instance and not rayResult.Instance:IsDescendantOf(plr.Character) then canSee = false end
                        end
                        if canSee then
                            shortestDistance = distance
                            closest = targetPart
                        end
                    end
                end
            end
        end
    end

    local sleepersFolder = Workspace:FindFirstChild("Sleepers")
    if sleepersFolder then
        for _, model in pairs(sleepersFolder:GetChildren()) do
            if model:IsA("Model") then
                local pName = partName
                if pName == "Torso" and model:FindFirstChild("UpperTorso") then pName = "UpperTorso" end
                local targetPart = model:FindFirstChild(pName)
                
                if targetPart then
                    local screenPos, onScreen = Camera:WorldToViewportPoint(targetPart.Position)
                    if onScreen then
                        local distance = (Vector2.new(screenPos.X, screenPos.Y) - center).Magnitude
                        if distance < shortestDistance then
                            local canSee = true
                            if S.wallCheck:get() then
                                local rayResult = Workspace:Raycast(Camera.CFrame.Position, (targetPart.Position - Camera.CFrame.Position), raycastParams)
                                if rayResult and rayResult.Instance and not rayResult.Instance:IsDescendantOf(model) then canSee = false end
                            end
                            if canSee then
                                shortestDistance = distance
                                closest = targetPart
                            end
                        end
                    end
                end
            end
        end
    end
    return closest
end

local aimbotHeld = false

UserInputService.InputBegan:Connect(function(input, gameProcessed)
    if gameProcessed then return end
    if getInputKey(input, S.aimbotKey:get()) then
        aimbotHeld = true
    end
end)

UserInputService.InputEnded:Connect(function(input, gameProcessed)
    if getInputKey(input, S.aimbotKey:get()) then
        aimbotHeld = false
    end
end)

cheat.utility.new_renderstepped(function()
    if S.aimbot:get() and aimbotHeld then
        local target = getClosestTarget()
        if target then
            Camera.CFrame = CFrame.new(Camera.CFrame.Position, target.Position)
        end
    end
end)

cheat.utility.new_renderstepped(function()
    updateLighting()
end)

local function getConfigs()
    local list = {}
    if isfolder("Bismuth_Configs") then
        for _, file in ipairs(listfiles("Bismuth_Configs")) do
            local name = file:match("([^/\\]+)%.json$")
            if name then table.insert(list, name) end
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
            if typeof(val) == "Color3" then
                data[k] = {r = val.R, g = val.G, b = val.B}
            else
                data[k] = val
            end
        end
    end
    writefile("Bismuth_Configs/" .. name .. ".json", HttpService:JSONEncode(data))
    S.configList:set(getConfigs())
end

local function loadConfig(name)
    local path = "Bismuth_Configs/" .. name .. ".json"
    if isfile(path) then
        local success, decoded = pcall(function() return HttpService:JSONDecode(readfile(path)) end)
        if success and decoded then
            for k, v in pairs(decoded) do
                if S[k] and S[k].set then
                    if type(v) == "table" and v.r then
                        S[k]:set(Color3.new(v.r, v.g, v.b))
                    else
                        S[k]:set(v)
                    end
                end
            end
            updateESP()
        end
    end
end

local function deleteConfig(name)
    local path = "Bismuth_Configs/" .. name .. ".json"
    if isfile(path) then
        delfile(path)
        S.configList:set(getConfigs())
    end
end

S.configList:set(getConfigs())

local launch = function()
    if S.guiVisible:get() then
        Iris.Window({"Bismuth 1.0 Private Niggers Lol"})
        do
            Iris.CollapsingHeader({"Main"})
            do
                local discord = Iris.Button({"Discord"})
                if discord.clicked() then
                    setclipboard("https://discord.gg/gpKfZqnpnp")
                    request({
                        Url = 'http://127.0.0.1:6463/rpc?v=1',
                        Method = 'POST',
                        Headers = {
                            ['Content-Type'] = 'application/json',
                            Origin = 'https://discord.com'
                        },
                        Body = HttpService:JSONEncode({
                            cmd = 'INVITE_BROWSER',
                            nonce = HttpService:GenerateGUID(false),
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
                local aimbot = Iris.Checkbox({"Aimbot"}, { isChecked = S.aimbot })
                Iris.InputText({"Aimbot Key"}, { text = S.aimbotKey })
                Iris.ComboArray({"Aim Part"}, { index = S.aimPart }, { 
                    "Head", "UpperTorso", "LowerTorso", "HumanoidRootPart", 
                    "LeftUpperArm", "LeftLowerArm", "LeftHand", 
                    "RightUpperArm", "RightLowerArm", "RightHand", 
                    "LeftUpperLeg", "LeftLowerLeg", "LeftFoot", 
                    "RightUpperLeg", "RightLowerLeg", "RightFoot" 
                })
                local fovAim = Iris.SliderNum({"FOV", 1, 0, 500}, { number = S.fovAim })
                Iris.InputColor3({"FOV Color"}, { color = S.fovColor })
                Iris.Checkbox({"Rainbow FOV"}, { isChecked = S.fovRainbow })
                local teamCheck = Iris.Checkbox({"Team Check"}, { isChecked = S.teamCheck })
                local wallCheck = Iris.Checkbox({"Wall Check"}, { isChecked = S.wallCheck })
            end
            Iris.End()

            Iris.CollapsingHeader({"Visual"})
            do
                local espColorPicker = Iris.InputColor3({"ESP Color"}, { color = S.espColor })
                local sleeperColorPicker = Iris.InputColor3({"Sleeper Color"}, { color = S.sleeperColor })
                local teamColorPicker = Iris.InputColor3({"Team Color"}, { color = S.teamColor })

                local noFog = Iris.Checkbox({"No Fog"}, { isChecked = S.noFog })
                local fullbright = Iris.Checkbox({"Fullbright"}, { isChecked = S.fullbright })
                
                local fovEnabled = Iris.Checkbox({"FOV Changer"}, { isChecked = S.fovEnabled })
                local fovValue = Iris.SliderNum({"FOV Value", 1, 30, 120}, { number = S.fovValue })

                if S.fovEnabled:get() then
                    local targetFov = S.fovValue:get()
                    if Camera.FieldOfView ~= targetFov then
                        Camera.FieldOfView = targetFov
                    end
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
                
                Iris.Tree({"Manage Team"})
                do
                    local inputName = Iris.InputText({"Player Name"}, { text = Iris.State("") })
                    if Iris.Button({"Add to Team"}).clicked() then
                        local nameToAdd = inputName.text:get()
                        local newList = table.clone(S.teamPlayers:get())
                        table.insert(newList, nameToAdd)
                        S.teamPlayers:set(newList)
                    end
                    
                    if Iris.Button({"Clear Team"}).clicked() then
                        S.teamPlayers:set({})
                    end
                    
                    Iris.Text({"Current Teammates:"})
                    for _, name in ipairs(S.teamPlayers:get()) do
                        Iris.Text({"- " .. name})
                    end
                end
                Iris.End()

                local currentEspColor = espColorPicker.color:get()
                local currentSleeperColor = sleeperColorPicker.color:get()
                local currentTeamColor = teamColorPicker.color:get()

                if espPlayers.checked() or espPlayers.unchecked() 
                or S.espColor:get() ~= currentEspColor 
                or S.sleeperColor:get() ~= currentSleeperColor 
                or S.teamColor:get() ~= currentTeamColor 
                then
                    S.espColor:set(currentEspColor)
                    S.sleeperColor:set(currentSleeperColor)
                    S.teamColor:set(currentTeamColor)
                    updateESP()
                end
            end
            Iris.End()

            Iris.CollapsingHeader({"Misc"})
            do
                local zoomEnabled = Iris.Checkbox({"Zoom"}, { isChecked = S.zoomEnabled })
                Iris.InputText({"Zoom Key"}, { text = S.zoomKey })
                Iris.SliderNum({"Zoom Amount", 1, 10, 120}, { number = S.zoomAmount })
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
                local themeSelect = Iris.ComboArray({"Theme"}, { index = S.theme }, { "Black", "White", "Purple", "Blue", "Red" })
                
                if themeSelect.closed() then
                    local selected = S.theme:get()
                    if selected and Themes and Themes[selected] then
                        Iris.UpdateGlobalConfig(Themes[selected])
                    end
                end

                Iris.ComboArray({"Cursor Style"}, { index = S.cursorStyle }, { "Crosshair", "Dot" })
                Iris.InputColor3({"Cursor Color"}, { color = S.cursorColor })
                Iris.SliderNum({"Cursor Size", 1, 1, 20}, { number = S.cursorSize })

                local toggleKey = Iris.InputText({"Toggle Key"}, { text = S.toggleKey })
                Iris.Checkbox({"Show Watermark"}, { isChecked = S.watermarkVisible })
                
                Iris.Separator()
                
                if Iris.Button({"Apply Toggle Key"}).clicked() then
                    if getgenv().BismuthKeyConnection then
                        getgenv().BismuthKeyConnection:Disconnect()
                    end
                    local newKey = S.toggleKey:get()
                    getgenv().BismuthKeyConnection = UserInputService.InputBegan:Connect(function(input, processed)
                        if not processed and getInputKey(input, newKey) then
                            S.guiVisible:set(not S.guiVisible:get())
                        end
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

    if S.watermarkVisible:get() then
        Iris.Window({"Bismuth | Overlay"}, { size = Iris.State(Vector2.new(280, 420)), position = Iris.State(Vector2.new(20, 20)) })
        do
            Iris.Text({"--- Combat ---"})
            Iris.PushConfig({ TextColor = S.aimbot:get() and Color3.fromRGB(0, 255, 0) or Color3.fromRGB(255, 50, 50) })
            Iris.Text({"Aimbot [" .. S.aimbotKey:get() .. "]: " .. (S.aimbot:get() and "ON" or "OFF")})
            Iris.PopConfig()
            Iris.PushConfig({ TextColor = S.wallCheck:get() and Color3.fromRGB(0, 255, 0) or Color3.fromRGB(255, 50, 50) })
            Iris.Text({"Wall Check: " .. (S.wallCheck:get() and "ON" or "OFF")})
            Iris.PopConfig()
            Iris.PushConfig({ TextColor = S.teamCheck:get() and Color3.fromRGB(0, 255, 0) or Color3.fromRGB(255, 50, 50) })
            Iris.Text({"Team Check: " .. (S.teamCheck:get() and "ON" or "OFF")})
            Iris.PopConfig()
            Iris.PushConfig({ TextColor = S.fovRainbow:get() and Color3.fromRGB(0, 255, 0) or Color3.fromRGB(255, 50, 50) })
            Iris.Text({"Rainbow FOV: " .. (S.fovRainbow:get() and "ON" or "OFF")})
            Iris.PopConfig()
            Iris.Text({"Aim Part: " .. S.aimPart:get()})

            Iris.Separator()
            Iris.Text({"--- Visual ---"})
            Iris.PushConfig({ TextColor = S.espPlayers:get() and Color3.fromRGB(0, 255, 0) or Color3.fromRGB(255, 50, 50) })
            Iris.Text({"Players ESP: " .. (S.espPlayers:get() and "ON" or "OFF")})
            Iris.PopConfig()
            Iris.PushConfig({ TextColor = S.espBox:get() and Color3.fromRGB(0, 255, 0) or Color3.fromRGB(255, 50, 50) })
            Iris.Text({"ESP Box: " .. (S.espBox:get() and "ON" or "OFF")})
            Iris.PopConfig()
            Iris.PushConfig({ TextColor = S.espSkeleton:get() and Color3.fromRGB(0, 255, 0) or Color3.fromRGB(255, 50, 50) })
            Iris.Text({"Skeleton: " .. (S.espSkeleton:get() and "ON" or "OFF")})
            Iris.PopConfig()
            Iris.PushConfig({ TextColor = S.espTracers:get() and Color3.fromRGB(0, 255, 0) or Color3.fromRGB(255, 50, 50) })
            Iris.Text({"Tracers: " .. (S.espTracers:get() and "ON" or "OFF")})
            Iris.PopConfig()
            Iris.PushConfig({ TextColor = S.espName:get() and Color3.fromRGB(0, 255, 0) or Color3.fromRGB(255, 50, 50) })
            Iris.Text({"ESP Name: " .. (S.espName:get() and "ON" or "OFF")})
            Iris.PopConfig()
            Iris.PushConfig({ TextColor = S.espHealth:get() and Color3.fromRGB(0, 255, 0) or Color3.fromRGB(255, 50, 50) })
            Iris.Text({"ESP Health: " .. (S.espHealth:get() and "ON" or "OFF")})
            Iris.PopConfig()
            Iris.PushConfig({ TextColor = S.espDistance:get() and Color3.fromRGB(0, 255, 0) or Color3.fromRGB(255, 50, 50) })
            Iris.Text({"ESP Distance: " .. (S.espDistance:get() and "ON" or "OFF")})
            Iris.PopConfig()
            Iris.PushConfig({ TextColor = S.fullbright:get() and Color3.fromRGB(0, 255, 0) or Color3.fromRGB(255, 50, 50) })
            Iris.Text({"Fullbright: " .. (S.fullbright:get() and "ON" or "OFF")})
            Iris.PopConfig()
            Iris.PushConfig({ TextColor = S.noFog:get() and Color3.fromRGB(0, 255, 0) or Color3.fromRGB(255, 50, 50) })
            Iris.Text({"No Fog: " .. (S.noFog:get() and "ON" or "OFF")})
            Iris.PopConfig()

            Iris.Separator()
            Iris.Text({"--- Misc & Settings ---"})
            Iris.PushConfig({ TextColor = S.zoomEnabled:get() and Color3.fromRGB(0, 255, 0) or Color3.fromRGB(255, 50, 50) })
            Iris.Text({"Zoom [" .. S.zoomKey:get() .. "]: " .. (S.zoomEnabled:get() and "ON" or "OFF")})
            Iris.PopConfig()
            Iris.Text({"Theme: " .. S.theme:get()})
            Iris.Text({"Cursor: " .. S.cursorStyle:get()})
            Iris.Text({"Config: " .. S.configName:get()})
            Iris.Text({"Toggle: " .. S.toggleKey:get()})
        end
        Iris.End()
    end
end

Iris:Connect(launch)
