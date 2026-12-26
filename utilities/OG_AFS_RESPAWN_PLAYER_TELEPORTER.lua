-- OG AFS STANDALONE RESPAWN PLAYER TELEPORTER
-- Select a live player or enter their exact username.
-- Teleports only the local character, immediately and after each local respawn.

local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")
local LocalPlayer = Players.LocalPlayer

local ENV = (type(getgenv) == "function" and getgenv()) or _G
if type(ENV.OGAFS_RespawnTP_Stop) == "function" then
    pcall(ENV.OGAFS_RespawnTP_Stop)
end

local CONFIG = {
    OffsetBehind = 4,
    OffsetUp = 1.5,
    RootWaitSeconds = 20,
    TeleportVerifyDelay = 0.25,
    PlayerListRefreshSeconds = 5,
}

local gui
local panel
local content
local inputBox
local statusLabel
local playerList
local targetLabel
local autoButton
local minimizeButton

local selectedUserId = nil
local selectedUsername = nil
local autoTeleportEnabled = true
local minimized = false
local destroyed = false
local teleportGeneration = 0
local connections = {}
local playerButtons = {}

local function log(message)
    local line = "[RESPAWN TP] " .. tostring(message)
    print(line)
    if statusLabel and statusLabel.Parent then
        statusLabel.Text = tostring(message)
    end
end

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

local function getRoot(character)
    if not character then return nil end
    local root = character:FindFirstChild("HumanoidRootPart")
    if root and root:IsA("BasePart") then return root end
    return nil
end

local function waitForRoot(character, seconds)
    local started = os.clock()
    while not destroyed and character and character.Parent
        and os.clock() - started < seconds do
        local root = getRoot(character)
        if root then return root end
        task.wait(0.1)
    end
    return nil
end

local function findTargetPlayer()
    if not selectedUserId then return nil end
    for _, player in ipairs(Players:GetPlayers()) do
        if player.UserId == selectedUserId then
            return player
        end
    end
    return nil
end

local function refreshTargetLabel()
    if not targetLabel then return end
    local target = findTargetPlayer()
    if target then
        targetLabel.Text = "TARGET: " .. target.DisplayName .. " (@" .. target.Name .. ")"
    elseif selectedUsername then
        targetLabel.Text = "TARGET: " .. selectedUsername .. " (not in this server)"
    else
        targetLabel.Text = "TARGET: none selected"
    end
end

local function updateAutoButton()
    if not autoButton then return end
    autoButton.Text = autoTeleportEnabled and "AUTO TP: ON" or "AUTO TP: OFF"
    autoButton.BackgroundColor3 = autoTeleportEnabled
        and Color3.fromRGB(45, 125, 85)
        or Color3.fromRGB(130, 65, 65)
end

local function teleportToSelected(reason)
    if destroyed then return end
    if not selectedUserId then
        log("Select a target player first.")
        return
    end

    local targetPlayer = findTargetPlayer()
    if not targetPlayer then
        refreshTargetLabel()
        log("Target is not currently in this server.")
        return
    end
    if targetPlayer == LocalPlayer then
        log("You cannot select yourself.")
        return
    end

    teleportGeneration += 1
    local myGeneration = teleportGeneration

    task.spawn(function()
        local targetCharacter = targetPlayer.Character
        local targetRoot = waitForRoot(targetCharacter, CONFIG.RootWaitSeconds)
        if destroyed or teleportGeneration ~= myGeneration then return end

        if not targetRoot then
            log("Target character/root was not ready. Try again after they spawn.")
            return
        end

        local myCharacter = LocalPlayer.Character
        local myRoot = waitForRoot(myCharacter, CONFIG.RootWaitSeconds)
        if destroyed or teleportGeneration ~= myGeneration then return end

        if not myRoot then
            log("Your HumanoidRootPart was not ready.")
            return
        end

        -- Offset behind the target using their facing direction.
        local destination = targetRoot.CFrame * CFrame.new(
            0,
            CONFIG.OffsetUp,
            CONFIG.OffsetBehind
        )
        local targetPosition = destination.Position
        local lookAtPosition = targetRoot.Position

        local ok, err = pcall(function()
            myRoot.Anchored = false
            myRoot.AssemblyLinearVelocity = Vector3.zero
            myRoot.AssemblyAngularVelocity = Vector3.zero
            myRoot.CFrame = CFrame.lookAt(targetPosition, lookAtPosition)
        end)

        if not ok then
            log("Teleport failed: " .. tostring(err))
            return
        end

        task.wait(CONFIG.TeleportVerifyDelay)
        if destroyed or teleportGeneration ~= myGeneration then return end

        if not myRoot.Parent then
            log("Your character changed during teleport.")
            return
        end

        local distance = (myRoot.Position - targetRoot.Position).Magnitude
        log(string.format(
            "Teleported to %s | distance %.1f studs | reason: %s",
            targetPlayer.Name,
            distance,
            tostring(reason or "manual")
        ))
    end)
end

local function resolvePlayerName(query)
    local wanted = trim(query):lower()
    if wanted == "" then return nil, "Enter a username or select a player." end

    local exactUsername = {}
    local exactDisplay = {}
    local partialUsername = {}

    for _, player in ipairs(Players:GetPlayers()) do
        if player ~= LocalPlayer then
            if player.Name:lower() == wanted then
                table.insert(exactUsername, player)
            end
            if player.DisplayName:lower() == wanted then
                table.insert(exactDisplay, player)
            end
            if player.Name:lower():sub(1, #wanted) == wanted then
                table.insert(partialUsername, player)
            end
        end
    end

    if #exactUsername == 1 then return exactUsername[1] end
    if #exactDisplay == 1 then return exactDisplay[1] end
    if #exactUsername > 1 or #exactDisplay > 1 then
        return nil, "That name matches more than one player. Use their exact username."
    end
    if #partialUsername == 1 then return partialUsername[1] end
    if #partialUsername > 1 then
        return nil, "Several usernames start with that text. Enter the full username."
    end

    return nil, "No matching player is currently in this server."
end

local function setTarget(player)
    if not player or player == LocalPlayer then
        log("Choose another player, not yourself.")
        return
    end

    selectedUserId = player.UserId
    selectedUsername = player.Name
    inputBox.Text = player.Name
    refreshTargetLabel()
    autoTeleportEnabled = true
    updateAutoButton()
    log("Target set: " .. player.DisplayName .. " (@" .. player.Name .. "). Teleporting now.")
    teleportToSelected("target selected")
end

local function clearPlayerRows()
    for _, button in ipairs(playerButtons) do
        if button and button.Parent then
            button:Destroy()
        end
    end
    table.clear(playerButtons)
end

local function refreshPlayerList()
    if not playerList or not playerList.Parent then return end
    clearPlayerRows()

    local players = {}
    for _, player in ipairs(Players:GetPlayers()) do
        if player ~= LocalPlayer then
            table.insert(players, player)
        end
    end
    table.sort(players, function(a, b)
        return a.Name:lower() < b.Name:lower()
    end)

    local query = trim(inputBox and inputBox.Text or ""):lower()
    local shown = 0

    for _, player in ipairs(players) do
        local searchable = (player.Name .. " " .. player.DisplayName):lower()
        if query == "" or searchable:find(query, 1, true) then
            shown += 1
            local button = Instance.new("TextButton")
            button.Name = "Player_" .. tostring(player.UserId)
            button.Size = UDim2.new(1, -8, 0, 30)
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
            table.insert(playerButtons, button)
        end
    end

    playerList.CanvasSize = UDim2.fromOffset(0, shown * 34 + 6)
    if shown == 0 then
        log("No matching players found in the current server.")
    end
end

-- Build the UI in the executor UI layer where available.
local guiParent
pcall(function()
    if type(gethui) == "function" then
        guiParent = gethui()
    end
end)
if not guiParent then
    pcall(function()
        guiParent = game:GetService("CoreGui")
    end)
end
if not guiParent then
    guiParent = LocalPlayer:WaitForChild("PlayerGui")
end

pcall(function()
    local old = guiParent:FindFirstChild("OGAFSRespawnPlayerTeleporter")
    if old then old:Destroy() end
end)

gui = Instance.new("ScreenGui")
gui.Name = "OGAFSRespawnPlayerTeleporter"
gui.ResetOnSpawn = false
gui.DisplayOrder = 100020
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
gui.Parent = guiParent

local camera = Workspace.CurrentCamera
local viewport = camera and camera.ViewportSize or Vector2.new(1280, 720)
local compact = UserInputService.TouchEnabled or viewport.X < 700
local panelWidth = compact and math.max(300, math.min(340, viewport.X - 18)) or 390
local panelHeight = compact and 430 or 455

panel = Instance.new("Frame")
panel.Name = "Main"
panel.Size = UDim2.fromOffset(panelWidth, panelHeight)
panel.Position = UDim2.new(0.5, -panelWidth / 2, 0.5, -panelHeight / 2)
panel.BackgroundColor3 = Color3.fromRGB(24, 28, 36)
panel.BorderSizePixel = 0
panel.Active = true
panel.Parent = gui
Instance.new("UICorner", panel).CornerRadius = UDim.new(0, 9)

local titleBar = Instance.new("Frame")
titleBar.Size = UDim2.new(1, 0, 0, 34)
titleBar.BackgroundColor3 = Color3.fromRGB(32, 39, 50)
titleBar.BorderSizePixel = 0
titleBar.Parent = panel
titleBar.Active = true
Instance.new("UICorner", titleBar).CornerRadius = UDim.new(0, 9)

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, -82, 1, 0)
title.Position = UDim2.fromOffset(10, 0)
title.BackgroundTransparency = 1
title.Text = "OG AFS | RESPAWN PLAYER TP"
title.TextColor3 = Color3.fromRGB(240, 243, 248)
title.Font = Enum.Font.GothamBold
title.TextSize = compact and 10 or 12
title.TextXAlignment = Enum.TextXAlignment.Left
title.Parent = titleBar

minimizeButton = Instance.new("TextButton")
minimizeButton.Size = UDim2.fromOffset(28, 24)
minimizeButton.Position = UDim2.new(1, -34, 0, 5)
minimizeButton.BackgroundColor3 = Color3.fromRGB(65, 74, 89)
minimizeButton.Text = "_"
minimizeButton.TextColor3 = Color3.new(1, 1, 1)
minimizeButton.Font = Enum.Font.GothamBold
minimizeButton.TextSize = 14
minimizeButton.Parent = titleBar
Instance.new("UICorner", minimizeButton).CornerRadius = UDim.new(0, 4)

content = Instance.new("Frame")
content.Name = "Content"
content.Size = UDim2.new(1, 0, 1, -38)
content.Position = UDim2.fromOffset(0, 38)
content.BackgroundTransparency = 1
content.Parent = panel

local function makeLabel(text, y, height, size)
    local label = Instance.new("TextLabel")
    label.Size = UDim2.new(1, -20, 0, height)
    label.Position = UDim2.fromOffset(10, y)
    label.BackgroundTransparency = 1
    label.Text = text
    label.TextColor3 = Color3.fromRGB(195, 205, 220)
    label.Font = Enum.Font.Gotham
    label.TextSize = size or 10
    label.TextXAlignment = Enum.TextXAlignment.Left
    label.TextWrapped = true
    label.Parent = content
    return label
end

local promptLabel = makeLabel("Enter exact username or click a player below:", 2, 18, 9)

inputBox = Instance.new("TextBox")
inputBox.Name = "TargetUsername"
inputBox.Size = UDim2.new(1, -104, 0, 32)
inputBox.Position = UDim2.fromOffset(10, 23)
inputBox.BackgroundColor3 = Color3.fromRGB(14, 18, 24)
inputBox.TextColor3 = Color3.fromRGB(245, 245, 250)
inputBox.PlaceholderColor3 = Color3.fromRGB(130, 140, 155)
inputBox.PlaceholderText = "Username or display name"
inputBox.ClearTextOnFocus = false
inputBox.Font = Enum.Font.Gotham
inputBox.TextSize = 11
inputBox.TextXAlignment = Enum.TextXAlignment.Left
inputBox.Parent = content
Instance.new("UICorner", inputBox).CornerRadius = UDim.new(0, 5)

local enterButton = Instance.new("TextButton")
enterButton.Size = UDim2.fromOffset(84, 32)
enterButton.Position = UDim2.new(1, -94, 0, 23)
enterButton.BackgroundColor3 = Color3.fromRGB(45, 105, 170)
enterButton.Text = "ENTER"
enterButton.TextColor3 = Color3.new(1, 1, 1)
enterButton.Font = Enum.Font.GothamBold
enterButton.TextSize = 10
enterButton.Parent = content
Instance.new("UICorner", enterButton).CornerRadius = UDim.new(0, 5)

local function applyTypedTarget()
    local player, err = resolvePlayerName(inputBox.Text)
    if not player then
        log(err)
        return
    end
    setTarget(player)
end

enterButton.MouseButton1Click:Connect(applyTypedTarget)
inputBox.FocusLost:Connect(function(enterPressed)
    if enterPressed then applyTypedTarget() end
    refreshPlayerList()
end)

local selectedRow = makeLabel("Click a player to select and teleport:", 62, 18, 9)

targetLabel = makeLabel("TARGET: none selected", 83, 24, 9)

autoButton = Instance.new("TextButton")
autoButton.Size = UDim2.new(0.56, -12, 0, 30)
autoButton.Position = UDim2.fromOffset(10, 110)
autoButton.TextColor3 = Color3.new(1, 1, 1)
autoButton.Font = Enum.Font.GothamBold
autoButton.TextSize = 10
autoButton.Parent = content
Instance.new("UICorner", autoButton).CornerRadius = UDim.new(0, 5)
autoButton.MouseButton1Click:Connect(function()
    autoTeleportEnabled = not autoTeleportEnabled
    updateAutoButton()
    log(autoTeleportEnabled and "Auto TP enabled. It will run after each respawn."
        or "Auto TP disabled.")
end)

local refreshButton = Instance.new("TextButton")
refreshButton.Size = UDim2.new(0.44, -8, 0, 30)
refreshButton.Position = UDim2.new(0.56, 2, 0, 110)
refreshButton.BackgroundColor3 = Color3.fromRGB(65, 75, 92)
refreshButton.Text = "REFRESH PLAYERS"
refreshButton.TextColor3 = Color3.new(1, 1, 1)
refreshButton.Font = Enum.Font.GothamBold
refreshButton.TextSize = 9
refreshButton.Parent = content
Instance.new("UICorner", refreshButton).CornerRadius = UDim.new(0, 5)
refreshButton.MouseButton1Click:Connect(refreshPlayerList)

statusLabel = makeLabel("Ready. Select a target player.", 145, 32, 9)
statusLabel.TextColor3 = Color3.fromRGB(150, 205, 235)

local listTitle = makeLabel("PLAYERS IN THIS SERVER", 180, 18, 9)
listTitle.Font = Enum.Font.GothamBold

playerList = Instance.new("ScrollingFrame")
playerList.Name = "PlayerList"
playerList.Size = UDim2.new(1, -20, 0, compact and 160 or 185)
playerList.Position = UDim2.fromOffset(10, 202)
playerList.BackgroundColor3 = Color3.fromRGB(14, 18, 24)
playerList.BorderSizePixel = 0
playerList.ScrollBarThickness = 5
playerList.CanvasSize = UDim2.fromOffset(0, 0)
playerList.Parent = content
Instance.new("UICorner", playerList).CornerRadius = UDim.new(0, 5)

local listLayout = Instance.new("UIListLayout")
listLayout.Padding = UDim.new(0, 4)
listLayout.SortOrder = Enum.SortOrder.LayoutOrder
listLayout.Parent = playerList

local note = makeLabel(
    "Select a player to teleport now. AUTO TP repeats after your character respawns. Your target must remain in this server.",
    compact and 370 or 393,
    22,
    8
)
note.TextColor3 = Color3.fromRGB(135, 150, 168)

minimizeButton.MouseButton1Click:Connect(function()
    minimized = not minimized
    content.Visible = not minimized
    panel.Size = minimized and UDim2.fromOffset(panelWidth, 34)
        or UDim2.fromOffset(panelWidth, panelHeight)
    minimizeButton.Text = minimized and "+" or "_"
end)

-- Drag panel by the title bar on mouse or touch.
local dragging = false
local dragInput = nil
local dragStart = nil
local startPosition = nil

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
            startPosition.X.Scale,
            startPosition.X.Offset + delta.X,
            startPosition.Y.Scale,
            startPosition.Y.Offset + delta.Y
        )
    end
end)

addConnection(UserInputService.InputEnded, function(input)
    if input == dragInput then
        dragging = false
        dragInput = nil
    end
end)

-- Only teleport after the local character is newly spawned.
addConnection(LocalPlayer.CharacterAdded, function(character)
    if not autoTeleportEnabled or not selectedUserId then return end
    task.delay(0.8, function()
        if destroyed or not autoTeleportEnabled then return end
        if LocalPlayer.Character ~= character then return end
        teleportToSelected("your respawn")
    end)
end)

addConnection(Players.PlayerAdded, function()
    task.delay(0.25, function()
        if not destroyed then
            refreshPlayerList()
            refreshTargetLabel()
        end
    end)
end)

addConnection(Players.PlayerRemoving, function(player)
    if player.UserId == selectedUserId then
        log("Selected target left the server. Auto TP will resume if they rejoin this server.")
    end
    task.delay(0.25, function()
        if not destroyed then
            refreshPlayerList()
            refreshTargetLabel()
        end
    end)
end)

addConnection(inputBox:GetPropertyChangedSignal("Text"), function()
    refreshPlayerList()
end)

addConnection(gui.Destroying, function()
    cleanup()
end)

updateAutoButton()
refreshTargetLabel()
refreshPlayerList()
log("Loaded. Select a player or enter their exact username.")
