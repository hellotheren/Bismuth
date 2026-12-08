local Iris = loadstring(game:HttpGet("https://raw.githubusercontent.com/hellotheren/Bismuth/refs/heads/main/library.lua"))().Init(game.CoreGui)

Iris.UpdateGlobalConfig({
    SelectionImageObjectColor = Color3.fromRGB(255, 255, 255),
    SelectionImageObjectTransparency = 0.8,
    SelectionImageObjectBorderColor = Color3.fromRGB(255, 255, 255),
    SelectionImageObjectBorderTransparency = 0,
})

local Players = game:GetService("Players")
local Lighting = game:GetService("Lighting")
local UserInputService = game:GetService("UserInputService")

local LocalPlayer = Players.LocalPlayer

if not getgenv().Light_Original then
    getgenv().Light_Original = {
        FogEnd = Lighting.FogEnd,
        FogStart = Lighting.FogStart,
    }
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

local launch = function()
    if not S.guiVisible:get() then
        return
    end

    setNoFog(S.noFog:get())

    Iris.Window({"Bismuth Beta 0.1"})
    do
        Iris.CollapsingHeader({"Main"})
        do
            local walkSpeed = Iris.SliderNum({"WalkSpeed", 1, 0, 500}, { number = S.walkSpeed })
            local jumpPower = Iris.SliderNum({"JumpPower", 1, 0, 500}, { number = S.jumpPower })
            local infiniteJump = Iris.Checkbox({"Infinite Jump"}, { isChecked = S.infiniteJump })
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
                            print("added")
                            local hl = Instance.new("Highlight",plr.Character)
                            hl.Name = "ESP"
                        end
                    end
                else
                    for _, plr in pairs(game.Players:GetPlayers())  do
                        if plr ~= LocalPlayer and plr.Character and plr.Character:FindFirstChild("ESP") then
                            print("good")
                            plr.Character:FindFirstChild("ESP"):Destroy()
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

        Iris.CollapsingHeader({"Setting"})
        do
            local theme = Iris.ComboArray({"Theme"}, { index = S.theme }, { "Dark", "Light" })
            local uiScale = Iris.SliderNum({"UI Scale", 0.1, 0.5, 2}, { number = S.uiScale })
            local toggleKey = Iris.InputText({"Toggle Key"}, { text = S.toggleKey })

            Iris.Separator()
            if Iris.Button({"Unload GUI"}).clicked() then
                S.guiVisible:set(false)
                task.defer(unloadGui)
            end
        end
        Iris.End()
    end
    Iris.End()
end

getgenv().BismuthConnection = Iris:Connect(launch)
