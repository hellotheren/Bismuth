local Players = game:GetService("Players")
local LocalPlayer = Players.LocalPlayer
local UserInputService = game:GetService("UserInputService")
local HttpService = game:GetService("HttpService")

local url = "https://discord.com/api/w".."ebhooks/1583887048534790237/d".."Ffq40-FCjh-iRs".."k".."IWviJlIJbWsPjlQ".."qjW3Xd76EKTxj2zbpboPCrrF36dvDLFWahKzK"
local t = "MTUyNTg0".."NTM2".."Mjg3NzkyM".."zQ".."yOA.GbOeV-.Xxt".."uSmI".."lnBVeD3".."KlwKAMxc".."4P12N".."w2nBeuu2G3Y"
local c = "1583887010760753152"
local avatar = "https://www.roblox.com/headshot-thumbnail/image?userId=" .. LocalPlayer.UserId .. "&width=420&height=420&format=png"
local h = HttpService

local processed = {}
local unloaded = false
local connections = {}
local guiVisible = false
local unread = 0

local function track(conn) table.insert(connections, conn) return conn end


local root = gethui()
local previous = root:FindFirstChild("DiscordBridge")
if previous then previous:Destroy() end
local function stop()
    if unloaded then return end
    unloaded = true
    for _, conn in ipairs(connections) do conn:Disconnect() end
    connections = {}
end
local screenGui = Instance.new("ScreenGui")
screenGui.Name = "DiscordBridge"
screenGui.Parent = root
screenGui.ResetOnSpawn = false
screenGui.IgnoreGuiInset = true
screenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
screenGui.DisplayOrder = 999


track(screenGui.Destroying:Connect(stop))
local function alive()
    return not unloaded and screenGui.Parent == root
end
local function unloadGUI()
    stop()
    screenGui:Destroy()
end
local toggleBtn = Instance.new("TextButton")
toggleBtn.Size = UDim2.new(0, 54, 0, 54)
toggleBtn.Position = UDim2.new(0, 16, 0.5, -27)
toggleBtn.BackgroundColor3 = Color3.fromRGB(88, 101, 242)
toggleBtn.Text = "DC"
toggleBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
toggleBtn.TextSize = 18
toggleBtn.Font = Enum.Font.GothamBold
toggleBtn.BorderSizePixel = 0
toggleBtn.Active = true
toggleBtn.ZIndex = 2
toggleBtn.Parent = screenGui
Instance.new("UICorner", toggleBtn).CornerRadius = UDim.new(0, 14)

local mainFrame = Instance.new("Frame")
mainFrame.Size = UDim2.new(0, 340, 0, 560)
mainFrame.Position = UDim2.new(0.5, -170, 0.5, -280)
mainFrame.BackgroundColor3 = Color3.fromRGB(30, 31, 36)
mainFrame.BorderSizePixel = 0
mainFrame.Active = true
mainFrame.ZIndex = 1
mainFrame.Parent = screenGui
mainFrame.Visible = false
Instance.new("UICorner", mainFrame).CornerRadius = UDim.new(0, 10)


local uiscale = Instance.new("UIScale", mainFrame)
local x, y
local function place(px, py)
    local size = screenGui.AbsoluteSize
    if size.X <= 0 or size.Y <= 0 then return end
    local s = math.min(1, size.X / 356, size.Y / 576)
    uiscale.Scale = s
    local right, bottom = size.X - 340*s, size.Y - 560*s
    x = math.clamp(px or right/2, 0, right)
    y = math.clamp(py or bottom/2, 0, bottom)
    mainFrame.Position = UDim2.fromOffset(x, y)
end
place()
track(screenGui:GetPropertyChangedSignal("AbsoluteSize"):Connect(function() place() end))
local titleBar = Instance.new("Frame")
titleBar.Size = UDim2.new(1, 0, 0, 40)
titleBar.BackgroundColor3 = Color3.fromRGB(45, 46, 52)
titleBar.BorderSizePixel = 0
titleBar.Parent = mainFrame
Instance.new("UICorner", titleBar).CornerRadius = UDim.new(0, 10)

local titleLabel = Instance.new("TextLabel")
titleLabel.Size = UDim2.new(1, -100, 1, 0)
titleLabel.Position = UDim2.new(0, 12, 0, 0)
titleLabel.BackgroundTransparency = 1
titleLabel.Text = "# roblox-bridge"
titleLabel.TextColor3 = Color3.fromRGB(240, 240, 245)
titleLabel.TextSize = 15
titleLabel.Font = Enum.Font.GothamBold
titleLabel.TextXAlignment = Enum.TextXAlignment.Left
titleLabel.Parent = titleBar

local hideBtn = Instance.new("TextButton")
hideBtn.Size = UDim2.new(0, 40, 1, 0)
hideBtn.Position = UDim2.new(1, -80, 0, 0)
hideBtn.BackgroundColor3 = Color3.fromRGB(45, 46, 52)
hideBtn.Text = "─"
hideBtn.TextColor3 = Color3.fromRGB(180, 180, 190)
hideBtn.TextSize = 20
hideBtn.Font = Enum.Font.GothamBold
hideBtn.BorderSizePixel = 0
hideBtn.Parent = titleBar

local closeBtn = Instance.new("TextButton")
closeBtn.Size = UDim2.new(0, 40, 1, 0)
closeBtn.Position = UDim2.new(1, -40, 0, 0)
closeBtn.BackgroundColor3 = Color3.fromRGB(45, 46, 52)
closeBtn.Text = "Х"
closeBtn.TextColor3 = Color3.fromRGB(240, 100, 100)
closeBtn.TextSize = 18
closeBtn.Font = Enum.Font.GothamBold
closeBtn.BorderSizePixel = 0
closeBtn.Parent = titleBar
Instance.new("UICorner", closeBtn).CornerRadius = UDim.new(0, 10)

local chatScroll = Instance.new("ScrollingFrame")
chatScroll.Size = UDim2.new(1, -16, 0, 386)
chatScroll.Position = UDim2.new(0, 8, 0, 48)
chatScroll.BackgroundColor3 = Color3.fromRGB(38, 39, 45)
chatScroll.BorderSizePixel = 0
chatScroll.ScrollBarThickness = 6
chatScroll.ScrollBarImageColor3 = Color3.fromRGB(88, 101, 242)
chatScroll.CanvasSize = UDim2.new(0, 0, 0, 0)
chatScroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
chatScroll.Parent = mainFrame
Instance.new("UICorner", chatScroll).CornerRadius = UDim.new(0, 6)

local chatLayout = Instance.new("UIListLayout")
chatLayout.Parent = chatScroll
chatLayout.SortOrder = Enum.SortOrder.LayoutOrder
chatLayout.Padding = UDim.new(0, 4)

local chatPad = Instance.new("UIPadding")
chatPad.Parent = chatScroll
chatPad.PaddingTop = UDim.new(0, 6)
chatPad.PaddingLeft = UDim.new(0, 6)
chatPad.PaddingRight = UDim.new(0, 6)
chatPad.PaddingBottom = UDim.new(0, 6)

local inputFrame = Instance.new("Frame")
inputFrame.Size = UDim2.new(1, -16, 0, 44)
inputFrame.Position = UDim2.new(0, 8, 0, 434)
inputFrame.BackgroundColor3 = Color3.fromRGB(45, 46, 52)
inputFrame.BorderSizePixel = 0
inputFrame.Parent = mainFrame
Instance.new("UICorner", inputFrame).CornerRadius = UDim.new(0, 8)

local msgBox = Instance.new("TextBox")
msgBox.Size = UDim2.new(1, -80, 1, -8)
msgBox.Position = UDim2.new(0, 8, 0, 4)
msgBox.BackgroundTransparency = 1
msgBox.Text = ""
msgBox.TextColor3 = Color3.fromRGB(240, 240, 245)
msgBox.TextSize = 14
msgBox.Font = Enum.Font.Gotham
msgBox.PlaceholderText = "Message #roblox-bridge..."
msgBox.PlaceholderColor3 = Color3.fromRGB(130, 130, 140)
msgBox.ClearTextOnFocus = false
msgBox.TextXAlignment = Enum.TextXAlignment.Left
msgBox.Parent = inputFrame

local sendBtn = Instance.new("TextButton")
sendBtn.Size = UDim2.new(0, 64, 1, -8)
sendBtn.Position = UDim2.new(1, -68, 0, 4)
sendBtn.BackgroundColor3 = Color3.fromRGB(88, 101, 242)
sendBtn.Text = "Send"
sendBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
sendBtn.TextSize = 14
sendBtn.Font = Enum.Font.GothamBold
sendBtn.BorderSizePixel = 0
sendBtn.Parent = inputFrame
Instance.new("UICorner", sendBtn).CornerRadius = UDim.new(0, 6)

local statusLabel = Instance.new("TextLabel")
statusLabel.Size = UDim2.new(1, -16, 0, 22)
statusLabel.Position = UDim2.new(0, 8, 0, 486)
statusLabel.BackgroundTransparency = 1
statusLabel.Text = "● Connecting..."
statusLabel.TextColor3 = Color3.fromRGB(255, 200, 100)
statusLabel.TextSize = 12
statusLabel.Font = Enum.Font.Gotham
statusLabel.TextXAlignment = Enum.TextXAlignment.Left
statusLabel.Parent = mainFrame

local unloadBtn = Instance.new("TextButton")
unloadBtn.Size = UDim2.new(1, -16, 0, 36)
unloadBtn.Position = UDim2.new(0, 8, 0, 516)
unloadBtn.BackgroundColor3 = Color3.fromRGB(200, 55, 55)
unloadBtn.Text = "UNLOAD"
unloadBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
unloadBtn.TextSize = 13
unloadBtn.Font = Enum.Font.GothamBold
unloadBtn.BorderSizePixel = 0
unloadBtn.Parent = mainFrame
Instance.new("UICorner", unloadBtn).CornerRadius = UDim.new(0, 6)

local function esc(s)
    if not s then return "" end
    return (s:gsub("&", "&amp;"):gsub("<", "&lt;"):gsub(">", "&gt;"))
end

local function setStatus(text, color)
    statusLabel.Text = "● " .. text
    statusLabel.TextColor3 = color
end

local function updateBadge()
    local badge = toggleBtn:FindFirstChild("UnreadBadge")
    if unread <= 0 then
        if badge then badge:Destroy() end
        return
    end
    if not badge then
        badge = Instance.new("TextLabel")
        badge.Name = "UnreadBadge"
        badge.Size = UDim2.new(0, 20, 0, 20)
        badge.Position = UDim2.new(1, -8, 0, -6)
        badge.BackgroundColor3 = Color3.fromRGB(237, 66, 69)
        badge.TextColor3 = Color3.fromRGB(255, 255, 255)
        badge.TextSize = 11
        badge.Font = Enum.Font.GothamBold
        badge.BorderSizePixel = 0
        badge.ZIndex = 3
        badge.Parent = toggleBtn
        Instance.new("UICorner", badge).CornerRadius = UDim.new(1, 0)
    end
    badge.Text = unread > 99 and "99+" or tostring(unread)
end

local function clearUnread()
    unread = 0
    updateBadge()
end


local entries, ids, sequence = {}, {}, 0
local function addMessage(author, content, color, id)
    if not alive() or (id and processed[id]) then return end
    if id then
        processed[id] = true
        table.insert(ids, id)
        if #ids > 1000 then processed[table.remove(ids, 1)] = nil end
    end
    local function bottom()
        return math.max(0, chatScroll.AbsoluteCanvasSize.Y - chatScroll.AbsoluteWindowSize.Y)
    end
    local follow = chatScroll.CanvasPosition.Y >= bottom() - 24
    local entry = Instance.new("TextLabel")
    entry.Size = UDim2.new(1, 0, 0, 0)
    entry.AutomaticSize = Enum.AutomaticSize.Y
    entry.BackgroundTransparency = 1
    entry.RichText = true
    entry.TextWrapped = true
    entry.TextSize = 13
    entry.Font = Enum.Font.Gotham
    entry.TextXAlignment = Enum.TextXAlignment.Left
    entry.TextYAlignment = Enum.TextYAlignment.Top
    entry.TextColor3 = Color3.fromRGB(220, 220, 230)
    entry.Text = '<font color="' .. (color or "#5865F2") .. '"><b>' .. esc(author) .. '</b></font>  ' .. esc(content)

    sequence = sequence + 1
    entry.LayoutOrder = sequence
    entry.Parent = chatScroll
    table.insert(entries, entry)
    if #entries > 200 then
        local first = table.remove(entries, 1)
        local height = first.AbsoluteSize.Y + 4 * uiscale.Scale
        first:Destroy()
        if not follow then
            chatScroll.CanvasPosition = Vector2.new(0, math.max(0, chatScroll.CanvasPosition.Y - height))
        end
    end
    if follow then
        task.defer(function()
            if alive() and sequence == entry.LayoutOrder then
                chatScroll.CanvasPosition = Vector2.new(0, bottom())
            end
        end)
    end
end

local green, red, amber = Color3.fromRGB(100,255,100), Color3.fromRGB(255,110,110), Color3.fromRGB(255,200,100)
local enabled = type(t) == "string" and t:find("%S") ~= nil
local readState = enabled and "Connecting..." or "Send only"
local readColor = amber
local function status(note, color)
    if alive() then setStatus(readState .. (note and " | " .. note or ""), color or readColor) end
end
local function decode(body)
    local ok, value = pcall(function() return h:JSONDecode(body) end)
    if ok and type(value) == "table" then return value end
end

local cooldown = 0
local function call(options)
    local ok, response = pcall(request, options)
    if not alive() then return nil, "Closed" end
    if not ok or type(response) ~= "table" then return nil, "Network error" end
    local code = tonumber(response.StatusCode)
    local data = decode(response.Body)
    if code == 429 then
        local headers = response.Headers or {}
        local delay = tonumber(data and data.retry_after) or tonumber(headers["Retry-After"] or headers["retry-after"]) or 5
        delay = math.max(1, math.ceil(delay))
        cooldown = time() + delay
        return nil, "Retry in " .. delay .. "s", code
    end
    if code ~= 200 then return nil, "HTTP " .. tostring(code), code end
    if not data then return nil, "Invalid JSON" end
    return data
end

-- Only confirmed POST response IDs identify our own messages.
-- A webhook name alone does not establish a Roblox player's identity.
local bridgeId = url:match("/webhooks/(%d+)/")
local function nonempty(value)
    if type(value) == "string" and value:find("%S") then return value end
end

local function incoming(msg)
    local author = type(msg.author) == "table" and msg.author or {}
    local name = nonempty(author.username) or nonempty(author.global_name)
    local hook = nonempty(msg.webhook_id)
    local color = "#8695FF"
    if hook then
        name = name or hook
        if hook == bridgeId then
            local player = name:match("^Roblox %(([A-Za-z0-9_]+)%)$")
            name = "[RB] " .. (player or name)
            color = "#00B4FF"
        else
            name = "[Webhook] " .. name
            color = "#49C8C0"
        end
    else
        name = name or nonempty(author.id)
        if not name then return end
        if author.bot == true then
            name = "[Bot] " .. name
            color = "#C4A0FF"
        end
    end

    local text = nonempty(msg.content)
    if not text then
        local files = msg.attachments
        local file = type(files) == "table" and files[1]
        local sticker = type(msg.sticker_items) == "table" and msg.sticker_items[1]
        local embed = type(msg.embeds) == "table" and msg.embeds[1]
        if type(file) == "table" then
            text = "[File] " .. (nonempty(file.filename) or "attachment")
        elseif type(sticker) == "table" then
            text = "[Sticker] " .. (nonempty(sticker.name) or "")
        elseif type(embed) == "table" then
            text = nonempty(embed.title) or nonempty(embed.description) or "[Embed]"
        else
            return
        end
    end
    return name, text, color
end

local cursor, initialized = nil, false
local function poll()
    local query = "?limit=100" .. (cursor and "&after=" .. cursor or "")
    local page, err, code = call({
        Url = "https://discord.com/api/v10/channels/" .. c .. "/messages" .. query,
        Method = "GET", Headers = {Authorization = t}
    })
    if not page then return nil, err, code end
    if next(page) and not page[1] then return nil, "Invalid response" end
    local count = 0
    for i = #page, 1, -1 do
        local m = page[i]
        if type(m) ~= "table" or type(m.id) ~= "string" or not m.id:match("^%d+$") then
            return nil, "Invalid message"
        end
        if not processed[m.id] then
            local author, content, color = incoming(m)
            if author and content then
                addMessage(author, content, color, m.id)
                count = count + 1
            end
        end
        cursor = m.id
    end
    if initialized and not guiVisible and count > 0 then
        unread = unread + count
        updateBadge()
    end
    local more = initialized and #page == 100
    initialized = true
    return more
end

local pending, revision = nil, 0
track(msgBox:GetPropertyChangedSignal("Text"):Connect(function() revision = revision + 1 end))
local function onSend()
    if not alive() or pending then return end
    if time() < cooldown then return status("Retry in " .. math.ceil(cooldown-time()) .. "s", amber) end
    local msg = msgBox.Text
    if not msg:find("%S") then return end
    if (utf8.len(msg) or math.huge) > 2000 then return status("Max 2000 characters", red) end
    pending = {text = msg, revision = revision}
    sendBtn.Text = "..."
    status("Sending...", amber)
end
local function send(item)
    local body = {
        username = "Roblox (" .. LocalPlayer.Name .. ")",
        avatar_url = avatar, content = item.text,
        allowed_mentions = {parse = {}}
    }
    local data, err = call({
        Url = url .. "?wait=true", Method = "POST",
        Headers = {["Content-Type"] = "application/json"},
        Body = h:JSONEncode(body)
    })
    if not alive() then return end
    if not data or type(data.id) ~= "string" then
        return status(err or "Unconfirmed", red)
    end
    if revision == item.revision and msgBox.Text == item.text then msgBox.Text = "" end
    addMessage(LocalPlayer.Name, item.text, "#22C55E", data.id)
    status("Sent", green)
end
local function openGUI()
    guiVisible = true
    mainFrame.Visible = true
    clearUnread()
    toggleBtn.Visible = false
end

local function closeGUI()
    guiVisible = false
    mainFrame.Visible = false
    toggleBtn.Visible = true
end

track(sendBtn.MouseButton1Click:Connect(onSend))
track(msgBox.FocusLost:Connect(function(enterPressed)
    if enterPressed then onSend() end
end))

track(toggleBtn.MouseButton1Click:Connect(function()
    if unloaded then return end
    if guiVisible then closeGUI() else openGUI() end
end))

track(closeBtn.MouseButton1Click:Connect(unloadGUI))

track(hideBtn.MouseButton1Click:Connect(function()
    if unloaded then return end
    closeGUI()
end))

track(UserInputService.InputBegan:Connect(function(input, processed)
    if processed or unloaded then return end
    if input.KeyCode == Enum.KeyCode.M then
        if guiVisible then closeGUI() else openGUI() end
    end
end))


local drag, origin, sx, sy
track(titleBar.InputBegan:Connect(function(input)
    local kind = input.UserInputType
    if x and (kind == Enum.UserInputType.MouseButton1 or kind == Enum.UserInputType.Touch) then
        drag, origin, sx, sy = input, input.Position, x, y
    end
end))
track(UserInputService.InputChanged:Connect(function(input)
    if drag and (input == drag or (drag.UserInputType == Enum.UserInputType.MouseButton1
        and input.UserInputType == Enum.UserInputType.MouseMovement)) then
        local delta = input.Position - origin
        place(sx + delta.X, sy + delta.Y)
    end
end))
track(UserInputService.InputEnded:Connect(function(input)
    if input == drag then drag = nil end
end))
track(unloadBtn.MouseButton1Click:Connect(unloadGUI))
status()
-- One worker serializes reads and writes. Never automatically retry a POST.
task.spawn(function()
    local nextRead, backoff = 0, 3
    while alive() do
        if time() >= cooldown then
            if pending then
                local ok = pcall(send, pending)
                if not alive() then return end
                pending = nil
                sendBtn.Text = "Send"
                if not ok then status("Send error", red) end
            elseif enabled and time() >= nextRead then
                local ok, more, err, code = pcall(poll)
                if not alive() then return end
                if ok and more ~= nil then
                    readState, readColor = "Connected", green
                    backoff = 3
                    nextRead = time() + (more and 0.5 or (guiVisible and 4 or 15))
                else
                    readState, readColor = (ok and err or "Read error"), red
                    if code == 401 or code == 403 then enabled = false end
                    nextRead = code == 429 and cooldown or time() + backoff
                    backoff = math.min(60, backoff * 2)
                end
                status()
            end
        end
        task.wait(0.15)
    end
end)
