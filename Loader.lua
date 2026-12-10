--[[ LOADER UI ]]
local Iris = loadstring(game:HttpGet("https://raw.githubusercontent.com/hellotheren/Bismuth/refs/heads/main/library.lua"))().Init(game.CoreGui)

local Players = game:GetService("Players")
local Lighting = game:GetService("Lighting")
local HttpService = game:GetService("HttpService")
local UserInputService = game:GetService("UserInputService")

local LocalPlayer = Players.LocalPlayer

for _, obj in pairs(LocalPlayer.PlayerGui:GetDescendants()) do
    if obj:IsA("LocalScript") and obj.Name == "C3f7a38afb" then
        obj.Enabled = false
    end
end

if not getgenv().Light_Original then
    getgenv().Light_Original = {
        FogEnd = Lighting.FogEnd,
        FogStart = Lighting.FogStart,
    }
end

local Notify  = function(title,text,duration)
    game:GetService("StarterGui"):SetCore("SendNotification", {
        Title = title,
        Text = text,
        Duration = duration
    })
end

local S = {
    walkSpeed = Iris.State(16),
    jumpPower = Iris.State(50),
    infiniteJump = Iris.State(false),

    aimbot = Iris.State(false),
    silentAim = Iris.State(false),
    fovAim = Iris.State(120),
    teamCheck = Iris.State(true),
    wallCheck = Iris.State(false),
    triggerBot = Iris.State(false),

    noFog = Iris.State(false),
    espPlayers = Iris.State(false),
    espBox = Iris.State(true),
    espName = Iris.State(true),
    espHealth = Iris.State(true),
    fovEnabled = Iris.State(false),
    fovValue = Iris.State(70),

    fly = Iris.State(false),
    flySpeed = Iris.State(50),
    noclip = Iris.State(false),
    antiAfk = Iris.State(false),

    theme = Iris.State("Dark"),
    uiScale = Iris.State(1),
    toggleKey = Iris.State("RightShift"),

    guiVisible = Iris.State(true),
}

local hub = "Bismuth"
local repo = "https://raw.githubusercontent.com/hellotheren/Bismuth/refs/heads/main/"

local function getfile(name)
    local success, content = pcall(game.HttpGet, game, repo .. name)
    return success and content or nil
end

local function isfilehub(file)
    return isfile(hub .. "/files/" .. file)
end

local function readfilehub(file)
    if not isfilehub(file) then return nil end
    local success, content = pcall(readfile, hub .. "/files/" .. file)
    return success and content or nil
end

local function loadfilehub(file)
    local content = readfilehub(file)
    if not content then return nil end
    local success, fn = pcall(loadstring, content)
    return success and fn() or nil
end

if not isfolder(hub) then makefolder(hub) end
if not isfolder(hub .. "/files") then makefolder(hub .. "/files") end

local function getfiles(force, list)
    for _, file in ipairs(list) do
        if force or not isfilehub(file) then
            local content = getfile(file)
            if content then
                writefile(hub .. "/files/" .. file, content)
            end
        end
    end
end

local gotassets = getfile("assets.json")
if gotassets then
    local assets = HttpService:JSONDecode(gotassets)
    local localassets = readfilehub("assets.json")
    
    if localassets then
        local parsed = HttpService:JSONDecode(localassets)
        if parsed.version ~= assets.version then
            writefile(hub .. "/files/assets.json", gotassets)
            getfiles(true, assets.list)
        end
    else
        writefile(hub .. "/files/assets.json", gotassets)
    end
    getfiles(false, assets.list)
end

local function setNoFog(on)
    Lighting.FogEnd = on and 1e9 or getgenv().Light_Original.FogEnd
    Lighting.FogStart = on and 1e9 or getgenv().Light_Original.FogStart
end

local function unloadGui()
    if getgenv().BismuthConnection then
        pcall(function() getgenv().BismuthConnection() end)
        getgenv().BismuthConnection = nil
    end
    if Iris and Iris.Shutdown then
        pcall(Iris.Shutdown)
    end
    for _, gui in ipairs(game.CoreGui:GetChildren()) do
        if gui.Name:find("Iris") or gui.Name == "Bismuth Beta 0.1" then
            pcall(function() gui:Destroy() end)
        end
    end
    if getgenv().Light_Original then
        pcall(function()
            Lighting.FogEnd = getgenv().Light_Original.FogEnd
            Lighting.FogStart = getgenv().Light_Original.FogStart
        end)
    end
    getgenv().BismuthLoaded = false
end

local Themes = {
    Black = {
        WindowBgColor = Color3.fromRGB(0, 0, 0),
        WindowBgTransparency = 0,
        TitleBgColor = Color3.fromRGB(10, 10, 10),
        TitleBgActiveColor = Color3.fromRGB(40, 40, 40),
        ButtonColor = Color3.fromRGB(30, 30, 30),
        ButtonTransparency = 0,
        ButtonHoveredColor = Color3.fromRGB(60, 60, 60),
        ButtonHoveredTransparency = 0,
        ButtonActiveColor = Color3.fromRGB(90, 90, 90),
        ButtonActiveTransparency = 0,
        FrameBgColor = Color3.fromRGB(15, 15, 15),
        FrameBgTransparency = 0,
        FrameBgHoveredColor = Color3.fromRGB(35, 35, 35),
        FrameBgActiveColor = Color3.fromRGB(50, 50, 50),
        CheckMarkColor = Color3.fromRGB(255, 255, 255),
        SliderGrabColor = Color3.fromRGB(200, 200, 200),
        SliderGrabActiveColor = Color3.fromRGB(255, 255, 255),
        HeaderColor = Color3.fromRGB(25, 25, 25),
        HeaderHoveredColor = Color3.fromRGB(50, 50, 50),
        HeaderActiveColor = Color3.fromRGB(80, 80, 80),
        TabColor = Color3.fromRGB(20, 20, 20),
        TabActiveColor = Color3.fromRGB(60, 60, 60),
        SeparatorColor = Color3.fromRGB(50, 50, 50),
        SeparatorTransparency = 0,
        BorderColor = Color3.fromRGB(80, 80, 80),
        BorderActiveColor = Color3.fromRGB(255, 255, 255),
        TextColor = Color3.fromRGB(255, 255, 255),
        TextTransparency = 0,
    },
    White = {
        WindowBgColor = Color3.fromRGB(245, 245, 245),
        WindowBgTransparency = 0,
        TitleBgColor = Color3.fromRGB(235, 235, 235),
        TitleBgActiveColor = Color3.fromRGB(210, 210, 210),
        ButtonColor = Color3.fromRGB(220, 220, 220),
        ButtonTransparency = 0,
        ButtonHoveredColor = Color3.fromRGB(200, 200, 200),
        ButtonHoveredTransparency = 0,
        ButtonActiveColor = Color3.fromRGB(180, 180, 180),
        ButtonActiveTransparency = 0,
        FrameBgColor = Color3.fromRGB(255, 255, 255),
        FrameBgTransparency = 0,
        FrameBgHoveredColor = Color3.fromRGB(230, 230, 230),
        FrameBgActiveColor = Color3.fromRGB(200, 200, 200),
        CheckMarkColor = Color3.fromRGB(50, 50, 50),
        SliderGrabColor = Color3.fromRGB(150, 150, 150),
        SliderGrabActiveColor = Color3.fromRGB(100, 100, 100),
        HeaderColor = Color3.fromRGB(230, 230, 230),
        HeaderHoveredColor = Color3.fromRGB(210, 210, 210),
        HeaderActiveColor = Color3.fromRGB(190, 190, 190),
        TabColor = Color3.fromRGB(230, 230, 230),
        TabActiveColor = Color3.fromRGB(190, 190, 190),
        SeparatorColor = Color3.fromRGB(200, 200, 200),
        SeparatorTransparency = 0,
        BorderColor = Color3.fromRGB(180, 180, 180),
        BorderActiveColor = Color3.fromRGB(100, 100, 100),
        TextColor = Color3.fromRGB(20, 20, 20),
        TextTransparency = 0,
    },
    Purple = {
        WindowBgColor = Color3.fromRGB(20, 10, 30),
        WindowBgTransparency = 0.05,
        TitleBgColor = Color3.fromRGB(30, 15, 45),
        TitleBgActiveColor = Color3.fromRGB(150, 50, 255),
        ButtonColor = Color3.fromRGB(150, 50, 255),
        ButtonTransparency = 0.6,
        ButtonHoveredColor = Color3.fromRGB(180, 80, 255),
        ButtonHoveredTransparency = 0,
        ButtonActiveColor = Color3.fromRGB(120, 30, 200),
        ButtonActiveTransparency = 0,
        FrameBgColor = Color3.fromRGB(40, 25, 60),
        FrameBgTransparency = 0.5,
        FrameBgHoveredColor = Color3.fromRGB(70, 40, 100),
        FrameBgActiveColor = Color3.fromRGB(150, 50, 255),
        CheckMarkColor = Color3.fromRGB(200, 100, 255),
        SliderGrabColor = Color3.fromRGB(150, 50, 255),
        SliderGrabActiveColor = Color3.fromRGB(200, 100, 255),
        HeaderColor = Color3.fromRGB(150, 50, 255),
        HeaderHoveredColor = Color3.fromRGB(180, 80, 255),
        HeaderActiveColor = Color3.fromRGB(120, 30, 200),
        TabColor = Color3.fromRGB(45, 25, 70),
        TabActiveColor = Color3.fromRGB(150, 50, 255),
        SeparatorColor = Color3.fromRGB(150, 50, 255),
        SeparatorTransparency = 0.5,
        BorderColor = Color3.fromRGB(80, 40, 120),
        BorderActiveColor = Color3.fromRGB(200, 100, 255),
        TextColor = Color3.fromRGB(240, 230, 255),
        TextTransparency = 0,
    },
    Blue = {
        WindowBgColor = Color3.fromRGB(10, 15, 25),
        WindowBgTransparency = 0.05,
        TitleBgColor = Color3.fromRGB(15, 25, 40),
        TitleBgActiveColor = Color3.fromRGB(50, 150, 255),
        ButtonColor = Color3.fromRGB(50, 150, 255),
        ButtonTransparency = 0.6,
        ButtonHoveredColor = Color3.fromRGB(80, 180, 255),
        ButtonHoveredTransparency = 0,
        ButtonActiveColor = Color3.fromRGB(30, 110, 200),
        ButtonActiveTransparency = 0,
        FrameBgColor = Color3.fromRGB(25, 40, 60),
        FrameBgTransparency = 0.5,
        FrameBgHoveredColor = Color3.fromRGB(40, 70, 100),
        FrameBgActiveColor = Color3.fromRGB(50, 150, 255),
        CheckMarkColor = Color3.fromRGB(80, 180, 255),
        SliderGrabColor = Color3.fromRGB(50, 150, 255),
        SliderGrabActiveColor = Color3.fromRGB(80, 180, 255),
        HeaderColor = Color3.fromRGB(50, 150, 255),
        HeaderHoveredColor = Color3.fromRGB(80, 180, 255),
        HeaderActiveColor = Color3.fromRGB(30, 110, 200),
        TabColor = Color3.fromRGB(30, 50, 80),
        TabActiveColor = Color3.fromRGB(50, 150, 255),
        SeparatorColor = Color3.fromRGB(50, 150, 255),
        SeparatorTransparency = 0.5,
        BorderColor = Color3.fromRGB(40, 80, 120),
        BorderActiveColor = Color3.fromRGB(80, 180, 255),
        TextColor = Color3.fromRGB(220, 240, 255),
        TextTransparency = 0,
    },
    Red = {
        WindowBgColor = Color3.fromRGB(20, 10, 10),
        WindowBgTransparency = 0.05,
        TitleBgColor = Color3.fromRGB(30, 15, 15),
        TitleBgActiveColor = Color3.fromRGB(220, 50, 50),
        ButtonColor = Color3.fromRGB(220, 50, 50),
        ButtonTransparency = 0.6,
        ButtonHoveredColor = Color3.fromRGB(255, 80, 80),
        ButtonHoveredTransparency = 0,
        ButtonActiveColor = Color3.fromRGB(180, 30, 30),
        ButtonActiveTransparency = 0,
        FrameBgColor = Color3.fromRGB(50, 20, 20),
        FrameBgTransparency = 0.5,
        FrameBgHoveredColor = Color3.fromRGB(80, 40, 40),
        FrameBgActiveColor = Color3.fromRGB(220, 50, 50),
        CheckMarkColor = Color3.fromRGB(255, 80, 80),
        SliderGrabColor = Color3.fromRGB(220, 50, 50),
        SliderGrabActiveColor = Color3.fromRGB(255, 80, 80),
        HeaderColor = Color3.fromRGB(220, 50, 50),
        HeaderHoveredColor = Color3.fromRGB(255, 80, 80),
        HeaderActiveColor = Color3.fromRGB(180, 30, 30),
        TabColor = Color3.fromRGB(50, 20, 20),
        TabActiveColor = Color3.fromRGB(220, 50, 50),
        SeparatorColor = Color3.fromRGB(220, 50, 50),
        SeparatorTransparency = 0.5,
        BorderColor = Color3.fromRGB(100, 40, 40),
        BorderActiveColor = Color3.fromRGB(255, 80, 80),
        TextColor = Color3.fromRGB(255, 230, 230),
        TextTransparency = 0,
    }
}

Iris.UpdateGlobalConfig(Themes.Purple)

-- [[ MAIN ]]
local launch = function()
    if not S.guiVisible:get() then
        return
    end

    setNoFog(S.noFog:get())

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
            local version = Iris.Text({"Current Version : 0.1 Beta Private"})
            local credits = Iris.Text({"Credits : kirilldk20"})
        end
        Iris.End()

        Iris.CollapsingHeader({"Combat"})
        do
            local aimbot = Iris.Checkbox({"Aimbot"}, { isChecked = S.aimbot })
            local silentAim = Iris.Checkbox({"Silent Aim"}, { isChecked = S.silentAim })
            local triggerBot = Iris.Checkbox({"Trigger Bot"}, { isChecked = S.triggerBot })
            local fovAim = Iris.SliderNum({"FOV", 1, 0, 500}, { number = S.fovAim })
            local teamCheck = Iris.Checkbox({"Team Check"}, { isChecked = S.teamCheck })
            local wallCheck = Iris.Checkbox({"Wall Check"}, { isChecked = S.wallCheck })
        end
        Iris.End()

        Iris.CollapsingHeader({"Visual"})
        do
            local function esp(v)
                if v then
                    for _, plr in pairs(game.Players:GetPlayers())  do
                        if plr ~= LocalPlayer and plr.Character then
                            local hl = Instance.new("Highlight",plr.Character)
                            hl.Name = "ESP"
                        end
                    end
                    for _, plr in pairs(game:GetService("Workspace").Sleepers:GetChildren())  do
                        if plr and plr:IsA("Model") then
                            local hl = Instance.new("Highlight",plr)
                            hl.Name = "ESP"
                        end
                    end
                else
                    for _, plr in pairs(game.Players:GetPlayers())  do
                        if plr ~= LocalPlayer and plr.Character and plr.Character:FindFirstChild("ESP") then
                            plr.Character:FindFirstChild("ESP"):Destroy()
                        end
                    end
                    for _, plr in pairs(game:GetService("Workspace").Sleepers:GetChildren())  do
                        if plr and plr:IsA("Model") and plr:FindFirstChild("ESP") then
                            plr:FindFirstChild("ESP"):Destroy()
                        end
                    end
                end
            end
            local noFog = Iris.Checkbox({"No Fog"}, { isChecked = S.noFog })
            local fovEnabled = Iris.Checkbox({"FOV Changer"}, { isChecked = S.fovEnabled })
            local fovValue = Iris.SliderNum({"FOV Value", 1, 30, 120}, { number = S.fovValue })
            local espPlayers = Iris.Checkbox({"Players ESP"}, { isChecked = S.espPlayers })
            local espBox = Iris.Checkbox({"Box"}, { isChecked = S.espBox })
            local espName = Iris.Checkbox({"Name"}, { isChecked = S.espName })
            local espHealth = Iris.Checkbox({"Health"}, { isChecked = S.espHealth })
            if espPlayers.checked() then
                esp(true)
            end
            if espPlayers.unchecked() then
                esp(false)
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
                if Themes[selected] then
                    Iris.UpdateGlobalConfig(Themes[selected])
                end
            end

            local toggleKey = Iris.InputText({"Toggle Key"}, { text = S.toggleKey })
            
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
                if getgenv().BismuthKeyConnection then
                    getgenv().BismuthKeyConnection:Disconnect()
                end
                task.defer(unloadGui)
            end
        end
        Iris.End()
    end
    Iris.End()
end
-- [[ INITIALIZE ]]
getgenv().BismuthConnection = Iris:Connect(launch)
