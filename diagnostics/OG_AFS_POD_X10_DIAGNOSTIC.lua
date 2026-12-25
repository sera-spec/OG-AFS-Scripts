-- OG AFS POD / CHAMPION X10 DIAGNOSTIC
-- Read-only client observer. Does NOT activate pods, fire remotes, or alter roll results.
-- Steps: execute -> START CAPTURE -> open a Sayan/Saiyan Pod -> perform ONE normal X10 spin
-- -> wait for reveal to finish -> STOP + COPY -> paste the output here.

local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")
local LocalPlayer = Players.LocalPlayer

local CONFIG = {
    CaptureLimit = 180,
    MaxLines = 500,
    MaxInitialUIObjects = 350,
    KeywordMatchesPerContainer = 120,
}

local KEYWORDS = {
    "pod", "sayan", "saiyan", "champion", "summon", "spin", "roll",
    "x10", "10x", "capsule", "reveal", "luck", "banner", "gacha"
}

local startedAt = os.clock()
local logs = {}
local connections = {}
local watched = setmetatable({}, {__mode = "k"})
local propertyThrottle = setmetatable({}, {__mode = "k"})
local captureActive = false
local captureGeneration = 0
local captureStartTime = 0
local gui, panel, statusLabel, logLabel

local function clean(value, maxLength)
    local result = tostring(value or ""):gsub("[%c]", " ")
    maxLength = maxLength or 180
    if #result > maxLength then
        result = result:sub(1, maxLength) .. "..."
    end
    return result
end

local function containsKeyword(value)
    local lower = tostring(value or ""):lower()
    for _, keyword in ipairs(KEYWORDS) do
        if lower:find(keyword, 1, true) then
            return true
        end
    end
    return false
end

local function fullName(instance)
    local ok, result = pcall(function()
        return instance:GetFullName()
    end)
    return ok and result or tostring(instance)
end

local function isRelevant(instance)
    local current = instance
    local depth = 0
    while current and depth < 9 do
        if containsKeyword(current.Name) then
            return true
        end
        if current:IsA("TextLabel") or current:IsA("TextButton") or current:IsA("TextBox") then
            local ok, value = pcall(function()
                return current.Text
            end)
            if ok and containsKeyword(value) then
                return true
            end
        end
        current = current.Parent
        depth += 1
    end
    return false
end

local function refreshLogView()
    if not logLabel or not logLabel.Parent then return end
    local lines = {}
    local first = math.max(1, #logs - 22)
    for index = first, #logs do
        lines[#lines + 1] = logs[index]
    end
    logLabel.Text = table.concat(lines, "\n")
end

local function log(message, force)
    if not force and not captureActive then return end
    local elapsed = os.clock() - startedAt
    local line = string.format("[+%07.2fs] %s", elapsed, clean(message, 260))
    table.insert(logs, line)
    while #logs > CONFIG.MaxLines do
        table.remove(logs, 1)
    end
    print("[POD-DIAG] " .. line)
    refreshLogView()
end

local function connect(signal, callback)
    local ok, connection = pcall(function()
        return signal:Connect(callback)
    end)
    if ok and connection then
        table.insert(connections, connection)
        return connection
    end
    return nil
end

local function describe(instance)
    local parts = {
        instance.ClassName .. " " .. fullName(instance)
    }

    if instance:IsA("TextLabel") or instance:IsA("TextButton") or instance:IsA("TextBox") then
        table.insert(parts, "Text=\"" .. clean(instance.Text, 120) .. "\"")
        table.insert(parts, "Visible=" .. tostring(instance.Visible))
    elseif instance:IsA("ImageLabel") or instance:IsA("ImageButton") then
        table.insert(parts, "Image=" .. clean(instance.Image, 100))
        table.insert(parts, "Visible=" .. tostring(instance.Visible))
    elseif instance:IsA("Animation") then
        table.insert(parts, "AnimationId=" .. clean(instance.AnimationId, 100))
    elseif instance:IsA("Sound") then
        table.insert(parts, "SoundId=" .. clean(instance.SoundId, 100))
    elseif instance:IsA("ProximityPrompt") then
        table.insert(parts, "ActionText=\"" .. clean(instance.ActionText, 70) .. "\"")
        table.insert(parts, "ObjectText=\"" .. clean(instance.ObjectText, 70) .. "\"")
        table.insert(parts, "Enabled=" .. tostring(instance.Enabled))
    elseif instance:IsA("ClickDetector") then
        table.insert(parts, "MaxActivationDistance=" .. tostring(instance.MaxActivationDistance))
    end

    return table.concat(parts, " | ")
end

local function logAnimation(humanoid, track)
    local animationId = "unknown"
    pcall(function()
        if track.Animation then
            animationId = track.Animation.AnimationId
        end
    end)

    log("ANIMATION PLAYED | Humanoid=" .. fullName(humanoid)
        .. " | AnimationId=" .. clean(animationId, 100)
        .. " | Length=" .. tostring(track.Length)
        .. " | Speed=" .. tostring(track.Speed)
        .. " | Priority=" .. tostring(track.Priority)
        .. " | Looped=" .. tostring(track.Looped))
end

local function watchInstance(instance, source)
    if watched[instance] then return end
    watched[instance] = true

    if instance:IsA("Humanoid") then
        connect(instance.AnimationPlayed, function(track)
            logAnimation(instance, track)
        end)
        if source == "PlayerGui" or isRelevant(instance) then
            log("HUMANOID WATCHED | " .. fullName(instance)
                .. " | Health=" .. tostring(instance.Health))
        end
        return
    end

    if instance:IsA("Sound") then
        if isRelevant(instance) then
            log("SOUND ASSET | " .. describe(instance))
        end
        connect(instance.Played, function()
            if isRelevant(instance) then
                log("SOUND PLAYED | " .. describe(instance))
            end
        end)
        return
    end

    if instance:IsA("Animation") then
        if isRelevant(instance) then
            log("ANIMATION ASSET | " .. describe(instance))
        end
        return
    end

    if instance:IsA("ProximityPrompt") or instance:IsA("ClickDetector") then
        if isRelevant(instance) then
            log("INTERACTION OBJECT | " .. describe(instance))
        end
        return
    end

    if instance:IsA("TextLabel") or instance:IsA("TextButton") or instance:IsA("TextBox") then
        if isRelevant(instance) then
            log("UI TEXT OBJECT | " .. describe(instance))
        end

        connect(instance:GetPropertyChangedSignal("Text"), function()
            if captureActive and (isRelevant(instance) or containsKeyword(instance.Text)) then
                log("UI TEXT CHANGE | " .. fullName(instance)
                    .. " | Text=\"" .. clean(instance.Text, 140) .. "\"")
            end
        end)

        connect(instance:GetPropertyChangedSignal("Visible"), function()
            if captureActive and isRelevant(instance) then
                log("UI VISIBLE CHANGE | " .. fullName(instance)
                    .. " | Visible=" .. tostring(instance.Visible)
                    .. " | Text=\"" .. clean(instance.Text, 100) .. "\"")
            end
        end)
    elseif instance:IsA("GuiObject") then
        if isRelevant(instance) then
            log("UI CONTAINER | " .. describe(instance))
            local properties = {"Visible", "Position", "Size", "Rotation", "BackgroundTransparency"}
            if instance:IsA("ImageLabel") or instance:IsA("ImageButton") then
                table.insert(properties, "ImageTransparency")
            end

            for _, propertyName in ipairs(properties) do
                connect(instance:GetPropertyChangedSignal(propertyName), function()
                    if not captureActive or not isRelevant(instance) then return end
                    local now = os.clock()
                    local instanceTable = propertyThrottle[instance]
                    if not instanceTable then
                        instanceTable = {}
                        propertyThrottle[instance] = instanceTable
                    end
                    local previous = instanceTable[propertyName] or 0
                    if now - previous >= 0.30 then
                        instanceTable[propertyName] = now
                        local value = "?"
                        pcall(function()
                            value = tostring(instance[propertyName])
                        end)
                        log("UI ANIMATION PROPERTY | " .. fullName(instance)
                            .. " | " .. propertyName .. "=" .. clean(value, 90))
                    end
                end)
            end
        end
    end
end

local function scanGuiSnapshot()
    local playerGui = LocalPlayer:FindFirstChildOfClass("PlayerGui")
    if not playerGui then
        log("SNAPSHOT | PlayerGui not found.")
        return
    end

    local uiCount = 0
    local relevantCount = 0

    for _, descendant in ipairs(playerGui:GetDescendants()) do
        if descendant:IsA("GuiObject") or descendant:IsA("Humanoid")
            or descendant:IsA("Sound") or descendant:IsA("Animation") then
            uiCount += 1
            if uiCount <= CONFIG.MaxInitialUIObjects then
                watchInstance(descendant, "PlayerGui")
                if isRelevant(descendant) then
                    relevantCount += 1
                    if descendant:IsA("TextLabel") or descendant:IsA("TextButton")
                        or descendant:IsA("TextBox") or descendant:IsA("ImageLabel")
                        or descendant:IsA("ImageButton") then
                        log("UI SNAPSHOT | " .. describe(descendant))
                    end
                end
            end
        end
    end

    log("PLAYERGUI SNAPSHOT | scanned=" .. tostring(math.min(uiCount, CONFIG.MaxInitialUIObjects))
        .. " | relevant=" .. tostring(relevantCount)
        .. " | total candidates=" .. tostring(uiCount))
    for _, child in ipairs(playerGui:GetChildren()) do
        if child:IsA("ScreenGui") then
            log("SCREEN GUI | " .. child.Name
                .. " | Enabled=" .. tostring(child.Enabled)
                .. " | DisplayOrder=" .. tostring(child.DisplayOrder))
        end
    end
end

local function scanContainer(container, label)
    local matches = 0
    for _, instance in ipairs(container:GetDescendants()) do
        if containsKeyword(instance.Name) or containsKeyword(fullName(instance)) then
            matches += 1
            if matches <= CONFIG.KeywordMatchesPerContainer then
                log(label .. " MATCH | " .. describe(instance))
                watchInstance(instance, label)
            end
        end
    end
    log(label .. " SCAN COMPLETE | keyword matches=" .. tostring(matches)
        .. " | only currently replicated/client-visible objects are inspectable")
end

local function watchContainer(container, label)
    connect(container.DescendantAdded, function(instance)
        if containsKeyword(instance.Name) or isRelevant(instance) then
            log("NEW " .. label .. " OBJECT | " .. describe(instance))
        end
        watchInstance(instance, label)
    end)

    connect(container.DescendantRemoving, function(instance)
        if containsKeyword(instance.Name) or isRelevant(instance) then
            log(label .. " OBJECT REMOVING | " .. describe(instance))
        end
    end)
end

local function watchCharacter(character)
    for _, descendant in ipairs(character:GetDescendants()) do
        if descendant:IsA("Humanoid") then
            watchInstance(descendant, "Character")
        end
    end
    connect(character.DescendantAdded, function(instance)
        if instance:IsA("Humanoid") then
            watchInstance(instance, "Character")
        end
    end)
end

local function getInputDescription(input)
    if input.UserInputType == Enum.UserInputType.Keyboard then
        return "Keyboard:" .. tostring(input.KeyCode)
    elseif input.UserInputType == Enum.UserInputType.MouseButton1 then
        return "MouseButton1"
    elseif input.UserInputType == Enum.UserInputType.MouseButton2 then
        return "MouseButton2"
    elseif input.UserInputType == Enum.UserInputType.Touch then
        return "Touch at " .. tostring(input.Position)
    end
    return tostring(input.UserInputType)
end

local function stopCapture(reason)
    if not captureActive then return end
    captureActive = false
    captureGeneration += 1
    log("========== CAPTURE STOPPED | " .. tostring(reason or "user") .. " ==========", true)
    if statusLabel then
        statusLabel.Text = "STOPPED | Press COPY LOG"
    end
end

local function startCapture()
    if captureActive then return end

    captureActive = true
    captureStartTime = os.clock()
    captureGeneration += 1
    local thisGeneration = captureGeneration

    log("========== CAPTURE STARTED ==========", true)
    log("Player=" .. LocalPlayer.Name
        .. " | UserId=" .. tostring(LocalPlayer.UserId)
        .. " | PlaceId=" .. tostring(game.PlaceId)
        .. " | JobId=" .. tostring(game.JobId)
        .. " | StreamingEnabled=" .. tostring(Workspace.StreamingEnabled), true)
    log("Test instruction: open one Sayan/Saiyan Pod and complete exactly ONE normal X10 Champion spin.", true)
    log("This script is read-only. It does not call remotes or activate any game controls.", true)

    scanGuiSnapshot()
    scanContainer(Workspace, "WORKSPACE")
    scanContainer(ReplicatedStorage, "REPLICATEDSTORAGE")

    if statusLabel then
        statusLabel.Text = "CAPTURING | Open pod and perform ONE X10 spin"
    end

    task.spawn(function()
        while captureActive and captureGeneration == thisGeneration do
            if os.clock() - captureStartTime >= CONFIG.CaptureLimit then
                stopCapture("180-second time limit")
                break
            end
            task.wait(1)
        end
    end)
end

local function getOutput()
    local lines = {
        "OG AFS POD / CHAMPION X10 DIAGNOSTIC",
        "Date=" .. os.date("%Y-%m-%d %H:%M:%S"),
        "PlaceId=" .. tostring(game.PlaceId),
        "Log line count=" .. tostring(#logs),
        "NOTE=Read-only client diagnostics. No remote calls or spin automation.",
        "============================================================"
    }
    for _, line in ipairs(logs) do
        lines[#lines + 1] = line
    end
    return table.concat(lines, "\n")
end

local function copyLog()
    local output = getOutput()
    local copied = false
    local method = "none"

    if type(setclipboard) == "function" then
        copied = pcall(setclipboard, output)
        if copied then method = "setclipboard" end
    end
    if not copied and type(toclipboard) == "function" then
        copied = pcall(toclipboard, output)
        if copied then method = "toclipboard" end
    end

    if copied then
        statusLabel.Text = "LOG COPIED | Paste it into ChatGPT"
        log("COPY SUCCESS | clipboard API=" .. method, true)
    else
        statusLabel.Text = "NO CLIPBOARD API | use executor console"
        warn("[POD-DIAG] No supported clipboard function. Full log follows in executor console.")
        print("========== POD DIAGNOSTIC FULL OUTPUT ==========")
        print(output)
        print("========== END POD DIAGNOSTIC FULL OUTPUT ==========")
    end
end

local function clearLog()
    if captureActive then
        statusLabel.Text = "Stop capture before clearing."
        return
    end
    table.clear(logs)
    log("Log cleared. Press START CAPTURE before opening the pod.", true)
end

-- Remove an earlier copy of this diagnostic panel.
pcall(function()
    local old = game:GetService("CoreGui"):FindFirstChild("OGAFSPodDiagnostic")
    if old then old:Destroy() end
end)

local parent
pcall(function()
    parent = game:GetService("CoreGui")
end)
if not parent then
    parent = LocalPlayer:WaitForChild("PlayerGui")
end

gui = Instance.new("ScreenGui")
gui.Name = "OGAFSPodDiagnostic"
gui.ResetOnSpawn = false
gui.DisplayOrder = 100001
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
gui.Parent = parent

local camera = Workspace.CurrentCamera
local viewport = camera and camera.ViewportSize or Vector2.new(1280, 720)
local compact = UserInputService.TouchEnabled or viewport.X < 700
local width = compact and math.max(290, math.min(350, viewport.X - 20)) or 440
local height = compact and 300 or 370

panel = Instance.new("Frame")
panel.Name = "DiagnosticPanel"
panel.Size = UDim2.fromOffset(width, height)
panel.Position = UDim2.new(0.5, -width / 2, 0.5, -height / 2)
panel.BackgroundColor3 = Color3.fromRGB(24, 28, 36)
panel.BorderSizePixel = 0
panel.Parent = gui
Instance.new("UICorner", panel).CornerRadius = UDim.new(0, 9)

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, -50, 0, 30)
title.Position = UDim2.fromOffset(10, 5)
title.BackgroundTransparency = 1
title.Text = "OG AFS | POD X10 DIAGNOSTIC"
title.TextColor3 = Color3.fromRGB(240, 243, 248)
title.Font = Enum.Font.GothamBold
title.TextSize = compact and 10 or 12
title.TextXAlignment = Enum.TextXAlignment.Left
title.Parent = panel

local closeButton = Instance.new("TextButton")
closeButton.Size = UDim2.fromOffset(30, 25)
closeButton.Position = UDim2.new(1, -38, 0, 7)
closeButton.BackgroundColor3 = Color3.fromRGB(75, 82, 96)
closeButton.Text = "X"
closeButton.TextColor3 = Color3.new(1, 1, 1)
closeButton.Font = Enum.Font.GothamBold
closeButton.TextSize = 12
closeButton.Parent = panel
Instance.new("UICorner", closeButton).CornerRadius = UDim.new(0, 5)

statusLabel = Instance.new("TextLabel")
statusLabel.Size = UDim2.new(1, -20, 0, 30)
statusLabel.Position = UDim2.fromOffset(10, 38)
statusLabel.BackgroundColor3 = Color3.fromRGB(15, 19, 25)
statusLabel.Text = "READY | Press START CAPTURE"
statusLabel.TextColor3 = Color3.fromRGB(190, 210, 230)
statusLabel.Font = Enum.Font.GothamBold
statusLabel.TextSize = 9
statusLabel.TextWrapped = true
statusLabel.Parent = panel
Instance.new("UICorner", statusLabel).CornerRadius = UDim.new(0, 5)

local function makeButton(text, x, y, buttonWidth, color, callback)
    local button = Instance.new("TextButton")
    button.Size = UDim2.fromOffset(buttonWidth, 30)
    button.Position = UDim2.fromOffset(x, y)
    button.BackgroundColor3 = color
    button.Text = text
    button.TextColor3 = Color3.new(1, 1, 1)
    button.Font = Enum.Font.GothamBold
    button.TextSize = 9
    button.TextWrapped = true
    button.Parent = panel
    Instance.new("UICorner", button).CornerRadius = UDim.new(0, 5)
    button.MouseButton1Click:Connect(callback)
    return button
end

local gap = 6
local buttonWidth = math.floor((width - 20 - gap * 2) / 3)
makeButton("START CAPTURE", 10, 76, buttonWidth, Color3.fromRGB(40, 125, 80), startCapture)
makeButton("STOP + COPY", 10 + buttonWidth + gap, 76, buttonWidth, Color3.fromRGB(45, 105, 170), function()
    stopCapture("user")
    copyLog()
end)
makeButton("COPY LOG", 10 + (buttonWidth + gap) * 2, 76, buttonWidth, Color3.fromRGB(80, 88, 105), copyLog)

local logFrame = Instance.new("ScrollingFrame")
logFrame.Size = UDim2.new(1, -20, 0, height - 155)
logFrame.Position = UDim2.fromOffset(10, 112)
logFrame.BackgroundColor3 = Color3.fromRGB(12, 15, 20)
logFrame.BorderSizePixel = 0
logFrame.ScrollBarThickness = 5
logFrame.CanvasSize = UDim2.fromOffset(0, 0)
logFrame.AutomaticCanvasSize = Enum.AutomaticSize.Y
logFrame.Parent = panel
Instance.new("UICorner", logFrame).CornerRadius = UDim.new(0, 5)

logLabel = Instance.new("TextLabel")
logLabel.Size = UDim2.new(1, -12, 0, 0)
logLabel.Position = UDim2.fromOffset(6, 5)
logLabel.AutomaticSize = Enum.AutomaticSize.Y
logLabel.BackgroundTransparency = 1
logLabel.TextColor3 = Color3.fromRGB(205, 215, 225)
logLabel.Font = Enum.Font.Code
logLabel.TextSize = compact and 7 or 8
logLabel.TextXAlignment = Enum.TextXAlignment.Left
logLabel.TextYAlignment = Enum.TextYAlignment.Top
logLabel.TextWrapped = true
logLabel.Text = "Diagnostic ready.\n1. START CAPTURE\n2. Open Sayan/Saiyan Pod\n3. Perform ONE X10 Champion spin\n4. STOP + COPY"
logLabel.Parent = logFrame

makeButton("CLEAR LOG", 10, height - 36, 100, Color3.fromRGB(95, 65, 65), clearLog)
local hint = Instance.new("TextLabel")
hint.Size = UDim2.new(1, -125, 0, 28)
hint.Position = UDim2.fromOffset(120, height - 35)
hint.BackgroundTransparency = 1
hint.Text = "Capture limit: 180 seconds"
hint.TextColor3 = Color3.fromRGB(145, 155, 170)
hint.Font = Enum.Font.Gotham
hint.TextSize = 8
hint.TextXAlignment = Enum.TextXAlignment.Left
hint.Parent = panel

-- Draggable title bar, including touch input.
local dragging = false
local dragStart = nil
local startPosition = nil

title.Active = true
title.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Touch then
        dragging = true
        dragStart = input.Position
        startPosition = panel.Position
        input.Changed:Connect(function()
            if input.UserInputState == Enum.UserInputState.End then
                dragging = false
            end
        end)
    end
end)

UserInputService.InputChanged:Connect(function(input)
    if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement
        or input.UserInputType == Enum.UserInputType.Touch) then
        local delta = input.Position - dragStart
        panel.Position = UDim2.new(
            startPosition.X.Scale, startPosition.X.Offset + delta.X,
            startPosition.Y.Scale, startPosition.Y.Offset + delta.Y
        )
    end
end)

-- Set up observers before capture so the script can see newly created pod UI.
local playerGui = LocalPlayer:FindFirstChildOfClass("PlayerGui")
if playerGui then
    watchContainer(playerGui, "PLAYERGUI")
    for _, descendant in ipairs(playerGui:GetDescendants()) do
        watchInstance(descendant, "PlayerGui")
    end
else
    log("WARNING | PlayerGui not found during initialization.", true)
end

watchContainer(Workspace, "WORKSPACE")
watchContainer(ReplicatedStorage, "REPLICATEDSTORAGE")

if LocalPlayer.Character then
    watchCharacter(LocalPlayer.Character)
end
connect(LocalPlayer.CharacterAdded, watchCharacter)

connect(UserInputService.InputBegan, function(input, gameProcessed)
    if captureActive then
        log("INPUT BEGAN | " .. getInputDescription(input)
            .. " | gameProcessed=" .. tostring(gameProcessed))
    end
end)

connect(UserInputService.InputEnded, function(input, gameProcessed)
    if captureActive and (input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Touch
        or input.UserInputType == Enum.UserInputType.Keyboard) then
        log("INPUT ENDED | " .. getInputDescription(input)
            .. " | gameProcessed=" .. tostring(gameProcessed))
    end
end)

closeButton.MouseButton1Click:Connect(function()
    stopCapture("panel closed")
    for _, connection in ipairs(connections) do
        pcall(function()
            connection:Disconnect()
        end)
    end
    gui:Destroy()
end)

log("Diagnostic loaded. Capture is OFF until START CAPTURE is pressed.", true)
log("PlaceId=" .. tostring(game.PlaceId)
    .. " | StreamingEnabled=" .. tostring(Workspace.StreamingEnabled), true)
log("Press START CAPTURE immediately before opening the pod.", true)
