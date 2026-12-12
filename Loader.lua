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
    silentAim = Iris.State(false),
    fovAim = Iris.State(120),
    fovColor = Iris.State(Color3.fromRGB(255, 255, 255)),
    fovRainbow = Iris.State(false),
    teamCheck = Iris.State(false),
    wallCheck = Iris.State(false),
    triggerBot = Iris.State(false),

    noFog = Iris.State(false),
    fullbright = Iris.State(false),
    espPlayers = Iris.State(false),
    espBox = Iris.State(true),
    espName = Iris.State(true),
    espHealth = Iris.State(true),
    fovEnabled = Iris.State(false),
    fovValue = Iris.State(80),

    espColor = Iris.State(Color3.fromRGB(255, 0, 0)),
    sleeperColor = Iris.State(Color3.fromRGB(0, 0, 255)),
    teamColor = Iris.State(Color3.fromRGB(0, 255, 0)),
    teamPlayers = Iris.State({}),

    fly = Iris.State(false),
    flySpeed = Iris.State(50),
    noclip = Iris.State(false),
    antiAfk = Iris.State(false),

    theme = Iris.State("Purple"),
    uiScale = Iris.State(1),
    toggleKey = Iris.State("RightShift"),
    guiVisible = Iris.State(true),
    watermarkVisible = Iris.State(true),

    cursorStyle = Iris.State("Crosshair"),
    cursorColor = Iris.State(Color3.fromRGB(255, 255, 255)),
    cursorSize = Iris.State(5),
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

local function getClosestPlayer()
    local closest = nil
    local shortestDistance = S.fovAim:get()
    local center = Camera.ViewportSize / 2

    raycastParams.FilterDescendantsInstances = {LocalPlayer.Character, Camera}

    for _, plr in pairs(Players:GetPlayers()) do
        if plr ~= LocalPlayer and plr.Character and plr.Character:FindFirstChild("Humanoid") then
            local hum = plr.Character.Humanoid
            local isDead = hum.Health <= 0
            
            local isTeammate = false
            if S.teamCheck:get() and plr.Team == LocalPlayer.Team then
                isTeammate = true
            end
            
            local currentTeam = S.teamPlayers:get()
            if currentTeam then
                for _, name in ipairs(currentTeam) do
                    if name == plr.Name then isTeammate = true; break end
                end
            end

            local partName = S.aimPart:get()
            if partName == "Torso" and plr.Character:FindFirstChild("UpperTorso") then
                partName = "UpperTorso"
            end
            
            local targetPart = plr.Character:FindFirstChild(partName)

            if not isDead and not isTeammate and targetPart then
                local screenPos, onScreen = Camera:WorldToViewportPoint(targetPart.Position)
                
                if onScreen then
                    local distance = (Vector2.new(screenPos.X, screenPos.Y) - center).Magnitude
                    if distance < shortestDistance then
                        
                        local canSee = true
                        if S.wallCheck:get() then
                            local origin = Camera.CFrame.Position
                            local direction = (targetPart.Position - origin)
                            local rayResult = Workspace:Raycast(origin, direction, raycastParams)
                            
                            if rayResult and rayResult.Instance and not rayResult.Instance:IsDescendantOf(plr.Character) then
                                canSee = false
                            end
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
    return closest
end

local aimbotHeld = false

UserInputService.InputBegan:Connect(function(input, gameProcessed)
    if gameProcessed then return end
    local keyString = S.aimbotKey:get()
    if keyString == "" then return end
    
    if input.KeyCode == Enum.KeyCode[keyString] then
        aimbotHeld = true
    elseif input.UserInputType == Enum.UserInputType.MouseButton1 and keyString:lower() == "mousebutton1" then
        aimbotHeld = true
    elseif input.UserInputType == Enum.UserInputType.MouseButton2 and keyString:lower() == "mousebutton2" then
        aimbotHeld = true
    end
end)

UserInputService.InputEnded:Connect(function(input, gameProcessed)
    local keyString = S.aimbotKey:get()
    if keyString == "" then return end

    if input.KeyCode == Enum.KeyCode[keyString] then
        aimbotHeld = false
    elseif input.UserInputType == Enum.UserInputType.MouseButton1 and keyString:lower() == "mousebutton1" then
        aimbotHeld = false
    elseif input.UserInputType == Enum.UserInputType.MouseButton2 and keyString:lower() == "mousebutton2" then
        aimbotHeld = false
    end
end)

cheat.utility.new_renderstepped(function()
    if S.aimbot:get() and aimbotHeld then
        local target = getClosestPlayer()
        if target then
            Camera.CFrame = CFrame.new(Camera.CFrame.Position, target.Position)
        end
    end
end)

cheat.utility.new_renderstepped(function()
    updateLighting()
end)

local launch = function()
    if S.guiVisible:get() then
        Iris.Window({"Bismuth Beta 0.1"})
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
                local silentAim = Iris.Checkbox({"Silent Aim"}, { isChecked = S.silentAim })
                local triggerBot = Iris.Checkbox({"Trigger Bot"}, { isChecked = S.triggerBot })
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
                else
                    if Camera.FieldOfView ~= 80 then
                        Camera.FieldOfView = 80
                    end
                end

                local espPlayers = Iris.Checkbox({"Players ESP"}, { isChecked = S.espPlayers })
                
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
                local fly = Iris.Checkbox({"Fly"}, { isChecked = S.fly })
                local flySpeed = Iris.SliderNum({"Fly Speed", 1, 0, 500}, { number = S.flySpeed })
                local noclip = Iris.Checkbox({"Noclip"}, { isChecked = S.noclip })
                local antiAfk = Iris.Checkbox({"Anti AFK"}, { isChecked = S.antiAfk })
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
                    local keyCode = Enum.KeyCode[newKey]
                    if keyCode then
                        getgenv().BismuthKeyConnection = UserInputService.InputBegan:Connect(function(input, processed)
                            if not processed and input.KeyCode == keyCode then
                                S.guiVisible:set(not S.guiVisible:get())
                            end
                        end)
                    end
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
        Iris.Window({"Bismuth | Watermark"}, { size = Iris.State(Vector2.new(240, 220)), position = Iris.State(Vector2.new(20, 20)) })
        do
            Iris.PushConfig({ TextColor = S.aimbot:get() and Color3.fromRGB(0, 255, 0) or Color3.fromRGB(255, 50, 50) })
            Iris.Text({"Aimbot [" .. S.aimbotKey:get() .. "]: " .. (S.aimbot:get() and "ON" or "OFF")})
            Iris.PopConfig()

            Iris.PushConfig({ TextColor = S.silentAim:get() and Color3.fromRGB(0, 255, 0) or Color3.fromRGB(255, 50, 50) })
            Iris.Text({"Silent Aim: " .. (S.silentAim:get() and "ON" or "OFF")})
            Iris.PopConfig()

            Iris.PushConfig({ TextColor = S.espPlayers:get() and Color3.fromRGB(0, 255, 0) or Color3.fromRGB(255, 50, 50) })
            Iris.Text({"Players ESP: " .. (S.espPlayers:get() and "ON" or "OFF")})
            Iris.PopConfig()

            Iris.PushConfig({ TextColor = S.fullbright:get() and Color3.fromRGB(0, 255, 0) or Color3.fromRGB(255, 50, 50) })
            Iris.Text({"Fullbright: " .. (S.fullbright:get() and "ON" or "OFF")})
            Iris.PopConfig()

            Iris.PushConfig({ TextColor = S.noFog:get() and Color3.fromRGB(0, 255, 0) or Color3.fromRGB(255, 50, 50) })
            Iris.Text({"No Fog: " .. (S.noFog:get() and "ON" or "OFF")})
            Iris.PopConfig()

            Iris.PushConfig({ TextColor = S.noclip:get() and Color3.fromRGB(0, 255, 0) or Color3.fromRGB(255, 50, 50) })
            Iris.Text({"Noclip: " .. (S.noclip:get() and "ON" or "OFF")})
            Iris.PopConfig()

            Iris.PushConfig({ TextColor = S.fly:get() and Color3.fromRGB(0, 255, 0) or Color3.fromRGB(255, 50, 50) })
            Iris.Text({"Fly: " .. (S.fly:get() and "ON" or "OFF")})
            Iris.PopConfig()
        end
        Iris.End()
    end
end

Iris:Connect(launch)
