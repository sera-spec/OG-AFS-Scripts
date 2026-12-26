-- OG AFS STANDALONE RESPAWN PLAYER TELEPORTER V3
-- Compact UI, robust player roster, username lookup, and respawn auto-TP.

local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")
local LocalPlayer = Players.LocalPlayer

if not LocalPlayer then
    warn("[RESPAWN TP V2] LocalPlayer is unavailable in this executor context.")
    return
end

local ENV = (type(getgenv) == "function" and getgenv()) or _G
if type(ENV.OGAFS_RespawnTP_Stop) == "function" then
    pcall(ENV.OGAFS_RespawnTP_Stop)
end

local CONFIG = {
    FrontOffset = 4,
    UpOffset = 1.5,
    RootWaitSeconds = 15,
    PlayerRefreshSeconds = 3,
}

local destroyed = false
local selectedUserId = nil
local selectedUsername = nil
local autoTeleportEnabled = true
local teleportGeneration = 0
local connections = {}
local rowButtons = {}

local gui, panel, content, inputBox, playerList
local targetLabel, statusLabel, rosterLabel, autoButton
local minimized = false

local function addConnection(signal, callback)
    local ok, connection = pcall(function()
        return signal:Connect(callback)
    end)
    if ok and connection then
        table.insert(connections, connection)
        return connection
    end
    return nil
end

local function log(message)
    if statusLabel and statusLabel.Parent then
        statusLabel.Text = tostring(message)
    end
    print("[RESPAWN TP V2] " .. tostring(message))
end

local function cleanup()
    if destroyed then return end
    destroyed = true
    teleportGeneration += 1

    for _, connection in ipairs(connections) do
        pcall(function() connection:Disconnect() end)
    end
    table.clear(connections)

    if gui and gui.Parent then
        pcall(function() gui:Destroy() end)
    end

    if ENV.OGAFS_RespawnTP_Stop then
        ENV.OGAFS_RespawnTP_Stop = nil
    end
end

ENV.OGAFS_RespawnTP_Stop = cleanup

local function trim(value)
    return tostring(value or ""):gsub("^%s+", ""):gsub("%s+$", "")
end

local function isLocalPlayer(player)
    if not player then return false end
    if player == LocalPlayer then return true end
    local localId = LocalPlayer.UserId
    return localId ~= nil and player.UserId == localId
end

local function getRoster()
    local found = {}
    local seen = {}

    local ok, list = pcall(function()
        return Players:GetPlayers()
    end)

    if ok and type(list) == "table" then
        for _, player in ipairs(list) do
            if typeof(player) == "Instance" and player:IsA("Player") then
                local key = player.UserId
                if key == nil then key = player end
                if not seen[key] then
                    seen[key] = true
                    table.insert(found, player)
                end
            end
        end
    end

    -- Fallback to direct service children if GetPlayers returned an incomplete list.
    local childOK, children = pcall(function()
        return Players:GetChildren()
    end)
    if childOK then
        for _, player in ipairs(children) do
            if player:IsA("Player") then
                local key = player.UserId
                if key == nil then key = player end
                if not seen[key] then
                    seen[key] = true
                    table.insert(found, player)
                end
            end
        end
    end

    table.sort(found, function(a, b)
        return a.Name:lower() < b.Name:lower()
    end)
    return found
end

local function getOtherPlayers()
    local all = getRoster()
    local others = {}
    for _, player in ipairs(all) do
        if not isLocalPlayer(player) then
            table.insert(others, player)
        end
    end
    return all, others
end

local function getTarget()
    if not selectedUserId then return nil end
    local all = getRoster()
    for _, player in ipairs(all) do
        if player.UserId == selectedUserId and not isLocalPlayer(player) then
            return player
        end
    end
    return nil
end

local function getRoot(character)
    if not character then return nil end
    local root = character:FindFirstChild("HumanoidRootPart")
    if root and root:IsA("BasePart") then return root end
    return nil
end

local function waitForRoot(character, timeout)
    local start = os.clock()
    while not destroyed and character and character.Parent
        and os.clock() - start < timeout do
        local root = getRoot(character)
        if root then return root end
        task.wait(0.1)
    end
    return nil
end

local function refreshTargetLabel()
    if not targetLabel then return end
    local target = getTarget()
    if target then
        targetLabel.Text = "TARGET  @" .. target.Name
    elseif selectedUsername then
        targetLabel.Text = "TARGET  @" .. selectedUsername .. "  (offline)"
    else
        targetLabel.Text = "TARGET  none"
    end
end

local function updateAutoButton()
    if not autoButton then return end
    autoButton.Text = autoTeleportEnabled and "AUTO TP  ON" or "AUTO TP  OFF"
    autoButton.BackgroundColor3 = autoTeleportEnabled
        and Color3.fromRGB(38, 125, 82)
        or Color3.fromRGB(125, 62, 62)
end

local function teleportToSelected(reason)
    if destroyed or not selectedUserId then
        log("Select a player first.")
        return
    end

    local targetPlayer = getTarget()
    if not targetPlayer then
        refreshTargetLabel()
        log("Target is not in this server.")
        return
    end

    teleportGeneration += 1
    local generation = teleportGeneration

    task.spawn(function()
        local targetCharacter = targetPlayer.Character
        local targetRoot = waitForRoot(targetCharacter, CONFIG.RootWaitSeconds)
        if destroyed or generation ~= teleportGeneration then return end
        if not targetRoot then
            log("Target character has no HumanoidRootPart yet.")
            return
        end

        local ownCharacter = LocalPlayer.Character
        local ownRoot = waitForRoot(ownCharacter, CONFIG.RootWaitSeconds)
        if destroyed or generation ~= teleportGeneration then return end
        if not ownRoot then
            log("Your character root is not ready.")
            return
        end

        local destination = targetRoot.CFrame * CFrame.new(
            0,
            CONFIG.UpOffset,
            -CONFIG.FrontOffset
        )

        local ok, err = pcall(function()
            ownRoot.Anchored = false
            ownRoot.AssemblyLinearVelocity = Vector3.zero
            ownRoot.AssemblyAngularVelocity = Vector3.zero
            ownRoot.CFrame = CFrame.lookAt(destination.Position, targetRoot.Position)
        end)

        if not ok then
            log("Teleport failed: " .. tostring(err))
            return
        end

        task.wait(0.2)
        if destroyed or generation ~= teleportGeneration then return end

        if ownRoot.Parent and targetRoot.Parent then
            local distance = (ownRoot.Position - targetRoot.Position).Magnitude
            log(string.format("TP to @%s | %.1f studs | %s",
                targetPlayer.Name, distance, tostring(reason or "manual")))
        end
    end)
end

local function resolvePlayer(query)
    local wanted = trim(query):lower()
    if wanted == "" then return nil, "Enter a username first." end

    local all, others = getOtherPlayers()
    local exactName, exactDisplay, prefix = {}, {}, {}

    for _, player in ipairs(others) do
        local username = player.Name:lower()
        local display = player.DisplayName:lower()

        if username == wanted then table.insert(exactName, player) end
        if display == wanted then table.insert(exactDisplay, player) end
        if username:sub(1, #wanted) == wanted then table.insert(prefix, player) end
    end

    if #exactName == 1 then return exactName[1] end
    if #exactDisplay == 1 then return exactDisplay[1] end
    if #exactName > 1 or #exactDisplay > 1 then
        return nil, "Name matches multiple players. Enter the exact username."
    end
    if #prefix == 1 then return prefix[1] end
    if #prefix > 1 then return nil, "Several usernames match. Enter the full username." end

    return nil, string.format("No match. Server roster: %d total, %d other.",
        #all, #others)
end

local function setTarget(player)
    if not player or isLocalPlayer(player) then
        log("Choose another player.")
        return
    end

    selectedUserId = player.UserId
    selectedUsername = player.Name
    inputBox.Text = player.Name
    refreshTargetLabel()
    autoTeleportEnabled = true
    updateAutoButton()
    log("Selected @" .. player.Name .. ". Teleporting...")
    teleportToSelected("selected")
end

local function clearRows()
    for _, button in ipairs(rowButtons) do
        if button and button.Parent then button:Destroy() end
    end
    table.clear(rowButtons)
end

local function refreshPlayerList()
    if destroyed or not playerList or not playerList.Parent then return end
    clearRows()

    local all, others = getOtherPlayers()
    local query = trim(inputBox and inputBox.Text or ""):lower()
    local shown = 0

    if rosterLabel then
        rosterLabel.Text = string.format("SERVER %d  |  OTHER PLAYERS %d",
            #all, #others)
    end

    for _, player in ipairs(others) do
        local searchable = (player.Name .. " " .. player.DisplayName):lower()
        if query == "" or searchable:find(query, 1, true) then
            shown += 1
            local button = Instance.new("TextButton")
            button.Name = "Player_" .. tostring(player.UserId)
            button.Size = UDim2.new(1, -6, 0, 26)
            button.BackgroundColor3 = Color3.fromRGB(39, 46, 58)
            button.BorderSizePixel = 0
            button.TextColor3 = Color3.fromRGB(235, 240, 248)
            button.Font = Enum.Font.Gotham
            button.TextSize = 10
            button.TextXAlignment = Enum.TextXAlignment.Left
            button.TextTruncate = Enum.TextTruncate.AtEnd
            button.Text = "  " .. player.DisplayName .. "  (@" .. player.Name .. ")"
            button.LayoutOrder = shown
            button.Parent = playerList
            Instance.new("UICorner", button).CornerRadius = UDim.new(0, 4)

            button.MouseButton1Click:Connect(function()
                setTarget(player)
            end)
            table.insert(rowButtons, button)
        end
    end

    playerList.CanvasSize = UDim2.fromOffset(0, shown * 29 + 4)

    if shown == 0 then
        local empty = Instance.new("TextLabel")
        empty.Name = "EmptyState"
        empty.Size = UDim2.new(1, -10, 0, 36)
        empty.Position = UDim2.fromOffset(5, 4)
        empty.BackgroundTransparency = 1
        empty.TextColor3 = Color3.fromRGB(145, 155, 170)
        empty.Font = Enum.Font.Gotham
        empty.TextSize = 9
        empty.TextWrapped = true
        empty.Text = #others == 0
            and ("No other players detected. Players service reports " .. #all .. " total.")
            or "No players match that filter. Clear the username field."
        empty.Parent = playerList
        table.insert(rowButtons, empty)
        playerList.CanvasSize = UDim2.fromOffset(0, 42)
    end

    refreshTargetLabel()
end

local function makeLabel(parent, text, x, y, width, height, size, color)
    local label = Instance.new("TextLabel")
    label.Position = UDim2.fromOffset(x, y)
    label.Size = UDim2.new(1, -x - 8, 0, height)
    label.BackgroundTransparency = 1
    label.Text = text
    label.TextColor3 = color or Color3.fromRGB(195, 205, 220)
    label.Font = Enum.Font.Gotham
    label.TextSize = size or 9
    label.TextXAlignment = Enum.TextXAlignment.Left
    label.TextWrapped = true
    label.Parent = parent
    return label
end

-- Remove any earlier copy.
local guiParent
pcall(function()
    if type(gethui) == "function" then guiParent = gethui() end
end)
if not guiParent then
    pcall(function() guiParent = game:GetService("CoreGui") end)
end
if not guiParent then guiParent = LocalPlayer:WaitForChild("PlayerGui") end

pcall(function()
    local old = guiParent:FindFirstChild("OGAFSRespawnPlayerTeleporterV2")
    if old then old:Destroy() end
end)

gui = Instance.new("ScreenGui")
gui.Name = "OGAFSRespawnPlayerTeleporterV2"
gui.ResetOnSpawn = false
gui.DisplayOrder = 100020
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
gui.Parent = guiParent

local camera = Workspace.CurrentCamera
local viewport = camera and camera.ViewportSize or Vector2.new(1280, 720)
local compact = UserInputService.TouchEnabled or viewport.X < 700
local panelWidth = compact and math.max(270, math.min(310, viewport.X - 12)) or 320
local panelHeight = compact and 300 or 310

panel = Instance.new("Frame")
panel.Name = "Main"
panel.Size = UDim2.fromOffset(panelWidth, panelHeight)
panel.Position = UDim2.new(0.5, -panelWidth / 2, 0.5, -panelHeight / 2)
panel.BackgroundColor3 = Color3.fromRGB(24, 28, 36)
panel.BorderSizePixel = 0
panel.Active = true
panel.Parent = gui
Instance.new("UICorner", panel).CornerRadius = UDim.new(0, 8)

local titleBar = Instance.new("Frame")
titleBar.Size = UDim2.new(1, 0, 0, 30)
titleBar.BackgroundColor3 = Color3.fromRGB(32, 39, 50)
titleBar.BorderSizePixel = 0
titleBar.Active = true
titleBar.Parent = panel
Instance.new("UICorner", titleBar).CornerRadius = UDim.new(0, 8)

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, -66, 1, 0)
title.Position = UDim2.fromOffset(9, 0)
title.BackgroundTransparency = 1
title.Text = "RESPAWN PLAYER TP V3"
title.TextColor3 = Color3.fromRGB(240, 243, 248)
title.Font = Enum.Font.GothamBold
title.TextSize = 10
title.TextXAlignment = Enum.TextXAlignment.Left
title.Parent = titleBar

local minimizeButton = Instance.new("TextButton")
minimizeButton.Size = UDim2.fromOffset(24, 22)
minimizeButton.Position = UDim2.new(1, -54, 0, 4)
minimizeButton.BackgroundColor3 = Color3.fromRGB(65, 74, 89)
minimizeButton.Text = "_"
minimizeButton.TextColor3 = Color3.new(1, 1, 1)
minimizeButton.Font = Enum.Font.GothamBold
minimizeButton.TextSize = 13
minimizeButton.Parent = titleBar
Instance.new("UICorner", minimizeButton).CornerRadius = UDim.new(0, 4)

local closeButton = Instance.new("TextButton")
closeButton.Size = UDim2.fromOffset(24, 22)
closeButton.Position = UDim2.new(1, -27, 0, 4)
closeButton.BackgroundColor3 = Color3.fromRGB(125, 62, 62)
closeButton.Text = "X"
closeButton.TextColor3 = Color3.new(1, 1, 1)
closeButton.Font = Enum.Font.GothamBold
closeButton.TextSize = 10
closeButton.Parent = titleBar
Instance.new("UICorner", closeButton).CornerRadius = UDim.new(0, 4)
closeButton.MouseButton1Click:Connect(cleanup)

content = Instance.new("Frame")
content.Name = "Content"
content.Size = UDim2.new(1, 0, 1, -32)
content.Position = UDim2.fromOffset(0, 32)
content.BackgroundTransparency = 1
content.Parent = panel

makeLabel(content, "USERNAME", 8, 1, 0, 13, 8, Color3.fromRGB(155, 170, 190))

inputBox = Instance.new("TextBox")
inputBox.Name = "TargetUsername"
inputBox.Size = UDim2.new(1, -82, 0, 27)
inputBox.Position = UDim2.fromOffset(8, 16)
inputBox.BackgroundColor3 = Color3.fromRGB(14, 18, 24)
inputBox.TextColor3 = Color3.fromRGB(245, 245, 250)
inputBox.PlaceholderColor3 = Color3.fromRGB(130, 140, 155)
inputBox.PlaceholderText = "Enter exact username"
inputBox.ClearTextOnFocus = false
inputBox.Font = Enum.Font.Gotham
inputBox.TextSize = 10
inputBox.TextXAlignment = Enum.TextXAlignment.Left
inputBox.Parent = content
Instance.new("UICorner", inputBox).CornerRadius = UDim.new(0, 4)

local enterButton = Instance.new("TextButton")
enterButton.Size = UDim2.fromOffset(66, 27)
enterButton.Position = UDim2.new(1, -74, 0, 16)
enterButton.BackgroundColor3 = Color3.fromRGB(45, 105, 170)
enterButton.Text = "SET"
enterButton.TextColor3 = Color3.new(1, 1, 1)
enterButton.Font = Enum.Font.GothamBold
enterButton.TextSize = 9
enterButton.Parent = content
Instance.new("UICorner", enterButton).CornerRadius = UDim.new(0, 4)

targetLabel = makeLabel(content, "TARGET  none", 8, 47, 0, 17, 9, Color3.fromRGB(190, 215, 235))

autoButton = Instance.new("TextButton")
autoButton.Size = UDim2.new(0.52, -10, 0, 25)
autoButton.Position = UDim2.fromOffset(8, 67)
autoButton.TextColor3 = Color3.new(1, 1, 1)
autoButton.Font = Enum.Font.GothamBold
autoButton.TextSize = 9
autoButton.Parent = content
Instance.new("UICorner", autoButton).CornerRadius = UDim.new(0, 4)
autoButton.MouseButton1Click:Connect(function()
    autoTeleportEnabled = not autoTeleportEnabled
    updateAutoButton()
    log(autoTeleportEnabled and "Auto TP enabled." or "Auto TP disabled.")
end)

local refreshButton = Instance.new("TextButton")
refreshButton.Size = UDim2.new(0.48, -6, 0, 25)
refreshButton.Position = UDim2.new(0.52, 2, 0, 67)
refreshButton.BackgroundColor3 = Color3.fromRGB(65, 75, 92)
refreshButton.Text = "REFRESH"
refreshButton.TextColor3 = Color3.new(1, 1, 1)
refreshButton.Font = Enum.Font.GothamBold
refreshButton.TextSize = 9
refreshButton.Parent = content
Instance.new("UICorner", refreshButton).CornerRadius = UDim.new(0, 4)
refreshButton.MouseButton1Click:Connect(refreshPlayerList)

statusLabel = makeLabel(content, "Ready.", 8, 96, 0, 22, 8, Color3.fromRGB(150, 205, 235))
rosterLabel = makeLabel(content, "SERVER 0  |  OTHER PLAYERS 0", 8, 120, 0, 14, 8, Color3.fromRGB(145, 160, 180))

playerList = Instance.new("ScrollingFrame")
playerList.Name = "PlayerList"
playerList.Size = UDim2.new(1, -16, 0, compact and 112 or 122)
playerList.Position = UDim2.fromOffset(8, 138)
playerList.BackgroundColor3 = Color3.fromRGB(14, 18, 24)
playerList.BorderSizePixel = 0
playerList.ScrollBarThickness = 4
playerList.CanvasSize = UDim2.fromOffset(0, 0)
playerList.Parent = content
Instance.new("UICorner", playerList).CornerRadius = UDim.new(0, 4)

local listLayout = Instance.new("UIListLayout")
listLayout.Padding = UDim.new(0, 3)
listLayout.SortOrder = Enum.SortOrder.LayoutOrder
listLayout.Parent = playerList

enterButton.MouseButton1Click:Connect(function()
    local player, err = resolvePlayer(inputBox.Text)
    if not player then
        log(err)
        refreshPlayerList()
        return
    end
    setTarget(player)
end)

inputBox.FocusLost:Connect(function(enterPressed)
    if enterPressed then
        local player = resolvePlayer(inputBox.Text)
        if player then setTarget(player) end
    end
    refreshPlayerList()
end)

inputBox:GetPropertyChangedSignal("Text"):Connect(refreshPlayerList)

minimizeButton.MouseButton1Click:Connect(function()
    minimized = not minimized
    content.Visible = not minimized
    panel.Size = minimized and UDim2.fromOffset(panelWidth, 30)
        or UDim2.fromOffset(panelWidth, panelHeight)
    minimizeButton.Text = minimized and "+" or "_"
end)

-- Drag panel by its header. Mouse and touch are supported.
local dragging = false
local dragInput, dragStart, startPosition

titleBar.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Touch then
        dragging = true
        dragInput = input
        dragStart = input.Position
        startPosition = panel.Position
    end
end)

addConnection(UserInputService.InputChanged, function(input)
    if not dragging then return end
    if input.UserInputType == Enum.UserInputType.MouseMovement
        or input.UserInputType == Enum.UserInputType.Touch then
        local delta = input.Position - dragStart
        panel.Position = UDim2.new(
            startPosition.X.Scale, startPosition.X.Offset + delta.X,
            startPosition.Y.Scale, startPosition.Y.Offset + delta.Y
        )
    end
end)

addConnection(UserInputService.InputEnded, function(input)
    if input == dragInput then
        dragging = false
        dragInput = nil
    end
end)

addConnection(LocalPlayer.CharacterAdded, function(character)
    if not autoTeleportEnabled or not selectedUserId then return end
    task.delay(0.75, function()
        if destroyed or not autoTeleportEnabled then return end
        if LocalPlayer.Character ~= character then return end
        teleportToSelected("respawn")
    end)
end)

addConnection(Players.PlayerAdded, function()
    task.delay(0.2, function()
        if not destroyed then refreshPlayerList() end
    end)
end)

addConnection(Players.PlayerRemoving, function(player)
    if player.UserId == selectedUserId then
        log("Target left. Auto TP will resume if they rejoin.")
    end
    task.delay(0.2, function()
        if not destroyed then refreshPlayerList() end
    end)
end)

addConnection(gui.Destroying, cleanup)

updateAutoButton()
refreshPlayerList()

-- Polling catches roster changes if the executor misses a PlayerAdded event.
task.spawn(function()
    while not destroyed and gui and gui.Parent do
        task.wait(CONFIG.PlayerRefreshSeconds)
        if not destroyed then refreshPlayerList() end
    end
end)

log("Loaded. Choose a player below or enter their username.")
