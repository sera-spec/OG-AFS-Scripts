-- OG AFS BEAST KING FARM DIAGNOSTIC
-- Read-only discovery tool for the Beast King fight.
-- It does NOT join the fight, move the character, press skills, activate prompts,
-- invoke remotes, or change game state. Run SCAN in the lobby, then again in the fight.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")
local UserInputService = game:GetService("UserInputService")
local CollectionService = game:GetService("CollectionService")

local LocalPlayer = Players.LocalPlayer
local KEYWORDS = {
    "beast", "king", "boss", "raid", "arena", "fight", "battle",
    "join", "enter", "challenge", "summon", "transform", "skill",
    "hitbox", "hurtbox", "damage", "health"
}
local HITBOX_WORDS = {"hitbox", "hit_box", "hurtbox", "hurt_box", "collision", "rootpart", "primarypart"}
local MAX_REPORT_LINES = 900
local report = {}
local lastRefreshCount = 0
local watching = false
local watchConnections = {}
local scanned = {}
local guiName = "OGAFS_BeastKingDiagnostic"

local function safeString(value)
    local ok, result = pcall(function()
        return tostring(value)
    end)
    return ok and result or "<unreadable>"
end

local function hasKeyword(value, words)
    local lower = string.lower(safeString(value))
    for _, word in ipairs(words) do
        if string.find(lower, word, 1, true) then
            return true
        end
    end
    return false
end

local function getPath(instance)
    local parts = {}
    local current = instance
    for _ = 1, 12 do
        if not current or current == game then
            break
        end
        table.insert(parts, 1, current.Name)
        current = current.Parent
    end
    return "game." .. table.concat(parts, ".")
end

local function vectorText(value)
    if typeof(value) == "Vector3" then
        return string.format("(%.2f, %.2f, %.2f)", value.X, value.Y, value.Z)
    end
    return safeString(value)
end

local function addLine(line)
    line = safeString(line)
    if #report >= MAX_REPORT_LINES then
        table.remove(report, 1)
    end
    table.insert(report, line)
end

local function disconnectWatchers()
    for _, connection in ipairs(watchConnections) do
        pcall(function()
            connection:Disconnect()
        end)
    end
    table.clear(watchConnections)
    watching = false
end

local existing
pcall(function()
    local parent = gethui and gethui() or game:GetService("CoreGui")
    existing = parent:FindFirstChild(guiName)
    if existing then
        existing:Destroy()
    end
end)

local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = guiName
ScreenGui.ResetOnSpawn = false
ScreenGui.IgnoreGuiInset = true
ScreenGui.DisplayOrder = 999999
pcall(function()
    ScreenGui.Parent = gethui and gethui() or game:GetService("CoreGui")
end)
if not ScreenGui.Parent then
    ScreenGui.Parent = LocalPlayer:WaitForChild("PlayerGui")
end

local Main = Instance.new("Frame")
Main.Name = "Main"
Main.Size = UDim2.fromOffset(440, 455)
Main.Position = UDim2.new(0.5, -220, 0.5, -227)
Main.BackgroundColor3 = Color3.fromRGB(20, 23, 31)
Main.BorderSizePixel = 0
Main.Parent = ScreenGui
Instance.new("UICorner", Main).CornerRadius = UDim.new(0, 10)

local Stroke = Instance.new("UIStroke")
Stroke.Color = Color3.fromRGB(65, 78, 103)
Stroke.Thickness = 1
Stroke.Parent = Main

local Top = Instance.new("Frame")
Top.Size = UDim2.new(1, 0, 0, 38)
Top.BackgroundColor3 = Color3.fromRGB(31, 37, 50)
Top.BorderSizePixel = 0
Top.Parent = Main
Instance.new("UICorner", Top).CornerRadius = UDim.new(0, 10)

local Title = Instance.new("TextLabel")
Title.Size = UDim2.new(1, -16, 1, 0)
Title.Position = UDim2.fromOffset(12, 0)
Title.BackgroundTransparency = 1
Title.Text = "OG AFS | BEAST KING DIAGNOSTIC"
Title.TextColor3 = Color3.fromRGB(235, 240, 250)
Title.Font = Enum.Font.GothamBold
Title.TextSize = 13
Title.TextXAlignment = Enum.TextXAlignment.Left
Title.Parent = Top

local function makeButton(text, x, width, parent)
    local button = Instance.new("TextButton")
    button.Size = UDim2.fromOffset(width, 30)
    button.Position = UDim2.fromOffset(x, 45)
    button.BackgroundColor3 = Color3.fromRGB(48, 61, 83)
    button.BorderSizePixel = 0
    button.Text = text
    button.TextColor3 = Color3.fromRGB(245, 248, 255)
    button.Font = Enum.Font.GothamSemibold
    button.TextSize = 11
    button.AutoButtonColor = true
    button.Parent = parent
    Instance.new("UICorner", button).CornerRadius = UDim.new(0, 6)
    return button
end

local ScanButton = makeButton("SCAN", 10, 76, Main)
local CopyButton = makeButton("COPY REPORT", 92, 105, Main)
local WatchButton = makeButton("WATCH: OFF", 203, 104, Main)
local ClearButton = makeButton("CLEAR", 313, 70, Main)
local CloseButton = makeButton("X", 389, 40, Main)
CloseButton.BackgroundColor3 = Color3.fromRGB(116, 48, 55)

local Output = Instance.new("TextBox")
Output.Name = "Output"
Output.Position = UDim2.fromOffset(10, 84)
Output.Size = UDim2.new(1, -20, 1, -94)
Output.BackgroundColor3 = Color3.fromRGB(12, 15, 21)
Output.BorderSizePixel = 0
Output.ClearTextOnFocus = false
Output.MultiLine = true
Output.TextWrapped = true
Output.TextXAlignment = Enum.TextXAlignment.Left
Output.TextYAlignment = Enum.TextYAlignment.Top
Output.Font = Enum.Font.Code
Output.TextSize = 11
Output.TextColor3 = Color3.fromRGB(205, 216, 233)
Output.PlaceholderText = "Press SCAN. Scan once in the lobby and again after entering the Beast King fight."
Output.Text = ""
Output.Parent = Main
Instance.new("UICorner", Output).CornerRadius = UDim.new(0, 7)

local function refreshOutput()
    Output.Text = table.concat(report, "\n")
    Output.CursorPosition = -1
end

local function emit(line, forceRefresh)
    addLine(line)
    if forceRefresh or (#report - lastRefreshCount >= 12) then
        refreshOutput()
        lastRefreshCount = #report
    end
end

local function inspectModel(model)
    local ok, result = pcall(function()
        local humanoid = model:FindFirstChildOfClass("Humanoid")
        local primary = model.PrimaryPart
        local pivot = model:GetPivot()
        local boxCFrame, boxSize = model:GetBoundingBox()
        emit("  MODEL " .. getPath(model))
        emit("    Pivot=" .. vectorText(pivot.Position) .. " BoundsCenter=" .. vectorText(boxCFrame.Position) .. " BoundsSize=" .. vectorText(boxSize))
        emit("    PrimaryPart=" .. (primary and getPath(primary) or "nil"))
        if humanoid then
            emit(string.format("    Humanoid Health=%.1f/%.1f MaxHealth=%.1f State=%s", humanoid.Health, humanoid.MaxHealth, humanoid.MaxHealth, safeString(humanoid:GetState())))
        else
            emit("    Humanoid=nil")
        end
        local count = 0
        for _, child in ipairs(model:GetDescendants()) do
            if child:IsA("BasePart") and (hasKeyword(child.Name, HITBOX_WORDS) or child.Name == "Head" or child.Name == "HumanoidRootPart") then
                count = count + 1
                emit("    PART " .. getPath(child) .. " Pos=" .. vectorText(child.Position) .. " Size=" .. vectorText(child.Size) .. " Transparency=" .. safeString(child.Transparency) .. " CanCollide=" .. safeString(child.CanCollide))
                if count >= 18 then
                    emit("    PART LIST CAPPED")
                    break
                end
            end
        end
    end)
    if not ok then
        emit("  MODEL INSPECT ERROR " .. safeString(result))
    end
end

local function scanWorkspace()
    emit("")
    emit("========== WORKSPACE SCAN ==========")
    emit("StreamingEnabled=" .. safeString(Workspace.StreamingEnabled))
    local descendants = Workspace:GetDescendants()
    emit("Workspace descendants=" .. tostring(#descendants))
    local candidateCount = 0
    local modelSeen = {}
    for _, instance in ipairs(descendants) do
        local shouldLog = hasKeyword(instance.Name, KEYWORDS)
        if instance:IsA("Model") then
            local humanoid = instance:FindFirstChildOfClass("Humanoid")
            if shouldLog or (humanoid and hasKeyword(instance.Name, {"npc", "enemy", "beast", "king", "boss"})) then
                local key = instance:GetFullName()
                if not modelSeen[key] then
                    modelSeen[key] = true
                    candidateCount = candidateCount + 1
                    inspectModel(instance)
                end
            end
        elseif shouldLog and (instance:IsA("BasePart") or instance:IsA("Folder") or instance:IsA("Attachment") or instance:IsA("ProximityPrompt") or instance:IsA("ClickDetector")) then
            candidateCount = candidateCount + 1
            local extra = ""
            if instance:IsA("BasePart") then
                extra = " Pos=" .. vectorText(instance.Position) .. " Size=" .. vectorText(instance.Size)
            elseif instance:IsA("ProximityPrompt") then
                extra = " ActionText=" .. instance.ActionText .. " ObjectText=" .. instance.ObjectText .. " Enabled=" .. safeString(instance.Enabled)
            end
            emit("  CANDIDATE " .. instance.ClassName .. " " .. getPath(instance) .. extra)
        end
        if instance:IsA("ProximityPrompt") or instance:IsA("ClickDetector") then
            local parentModel = instance:FindFirstAncestorOfClass("Model")
            if parentModel and hasKeyword(parentModel.Name, KEYWORDS) then
                emit("  INTERACTION " .. instance.ClassName .. " " .. getPath(instance))
            end
        end
        if candidateCount >= 130 then
            emit("Workspace candidate cap reached.")
            break
        end
    end
    emit("Workspace candidate groups/items logged=" .. tostring(candidateCount))
end

local function scanGui()
    emit("")
    emit("========== PLAYER GUI SCAN ==========")
    local playerGui = LocalPlayer:FindFirstChildOfClass("PlayerGui")
    if not playerGui then
        emit("PlayerGui not found.")
        return
    end
    local count = 0
    for _, instance in ipairs(playerGui:GetDescendants()) do
        if instance:IsA("GuiButton") or instance:IsA("TextLabel") or instance:IsA("TextBox") then
            local textValue = instance:IsA("TextLabel") or instance:IsA("TextBox") or instance:IsA("TextButton")
            local visibleText = textValue and instance.Text or ""
            if hasKeyword(instance.Name, KEYWORDS) or hasKeyword(visibleText, KEYWORDS) then
                count = count + 1
                local parent = instance.Parent
                local visible = true
                pcall(function()
                    visible = instance.Visible
                end)
                emit("  GUI " .. instance.ClassName .. " " .. getPath(instance) .. " Text=[" .. string.sub(safeString(visibleText), 1, 100) .. "] Visible=" .. safeString(visible))
                if parent then
                    emit("    Parent=" .. getPath(parent))
                end
                if count >= 100 then
                    emit("GUI candidate cap reached.")
                    break
                end
            end
        end
    end
    emit("GUI candidates logged=" .. tostring(count))
end

local function scanStorage()
    emit("")
    emit("========== REPLICATED STORAGE SCAN ==========")
    local count = 0
    for _, instance in ipairs(ReplicatedStorage:GetDescendants()) do
        if (instance:IsA("RemoteEvent") or instance:IsA("RemoteFunction") or instance:IsA("BindableEvent") or instance:IsA("BindableFunction")) and hasKeyword(instance.Name, KEYWORDS) then
            count = count + 1
            emit("  REMOTE/ BINDABLE " .. instance.ClassName .. " " .. getPath(instance))
        elseif hasKeyword(instance.Name, {"beast", "king", "boss", "transform", "skill", "fight", "arena", "raid"}) and (instance:IsA("Folder") or instance:IsA("ModuleScript")) then
            count = count + 1
            emit("  STORAGE OBJECT " .. instance.ClassName .. " " .. getPath(instance))
        end
        if count >= 100 then
            emit("ReplicatedStorage candidate cap reached.")
            break
        end
    end
    emit("ReplicatedStorage candidates logged=" .. tostring(count))
    emit("NOTE: No ModuleScripts are required and no Remote is fired by this diagnostic.")
end

local function runScan()
    table.clear(report)
    lastRefreshCount = 0
    table.clear(scanned)
    emit("OG AFS BEAST KING DIAGNOSTIC")
    emit("Player=" .. LocalPlayer.Name .. " UserId=" .. tostring(LocalPlayer.UserId))
    emit("PlaceId=" .. tostring(game.PlaceId) .. " JobId=" .. tostring(game.JobId))
    emit("Character=" .. (LocalPlayer.Character and LocalPlayer.Character:GetFullName() or "nil"))
    emit("Time=" .. os.date("%Y-%m-%d %H:%M:%S"))
    scanWorkspace()
    scanGui()
    scanStorage()
    emit("")
    emit("========== END SCAN ==========")
    emit("Run another scan after entering the boss fight. Compare lobby and fight reports.")
    emit("", true)
end

local function copyReport()
    local data = table.concat(report, "\n")
    local copied = false
    for _, method in ipairs({"setclipboard", "toclipboard", "writeclipboard"}) do
        local fn = _G[method]
        if type(fn) == "function" then
            local ok = pcall(fn, data)
            if ok then
                copied = true
                break
            end
        end
    end
    if not copied then
        pcall(function()
            if setclipboard then
                setclipboard(data)
                copied = true
            end
        end)
    end
    if copied then
        emit("[COPY] Report copied to clipboard.", true)
    else
        emit("[COPY] Clipboard API unavailable. Select the output text and copy it manually.")
    end
end

local function toggleWatch()
    if watching then
        disconnectWatchers()
        WatchButton.Text = "WATCH: OFF"
        emit("[WATCH] Disabled.")
        return
    end
    watching = true
    WatchButton.Text = "WATCH: ON"
    local function onAdded(instance, source)
        if hasKeyword(instance.Name, KEYWORDS) then
            emit("[WATCH] " .. source .. " " .. instance.ClassName .. " " .. getPath(instance))
            if instance:IsA("BasePart") then
                emit("  Pos=" .. vectorText(instance.Position) .. " Size=" .. vectorText(instance.Size))
            end
        end
        if instance:IsA("RemoteEvent") or instance:IsA("RemoteFunction") then
            if hasKeyword(instance.Name, KEYWORDS) then
                emit("[WATCH] REMOTE " .. instance.ClassName .. " " .. getPath(instance))
            end
        end
    end
    table.insert(watchConnections, Workspace.DescendantAdded:Connect(function(instance)
        onAdded(instance, "Workspace+")
    end))
    table.insert(watchConnections, ReplicatedStorage.DescendantAdded:Connect(function(instance)
        onAdded(instance, "ReplicatedStorage+")
    end))
    emit("[WATCH] Watching new Workspace and ReplicatedStorage descendants. Stop with WATCH: ON.")
end

ScanButton.MouseButton1Click:Connect(runScan)
CopyButton.MouseButton1Click:Connect(copyReport)
WatchButton.MouseButton1Click:Connect(toggleWatch)
ClearButton.MouseButton1Click:Connect(function()
    table.clear(report)
    lastRefreshCount = 0
    refreshOutput()
end)
CloseButton.MouseButton1Click:Connect(function()
    disconnectWatchers()
    ScreenGui:Destroy()
end)

-- Drag support for mouse and touch.
local dragging = false
local dragInput
local dragStart
local startPosition
Top.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        dragging = true
        dragStart = input.Position
        startPosition = Main.Position
        input.Changed:Connect(function()
            if input.UserInputState == Enum.UserInputState.End then
                dragging = false
            end
        end)
    end
end)
Top.InputChanged:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
        dragInput = input
    end
end)
UserInputService.InputChanged:Connect(function(input)
    if dragging and input == dragInput then
        local delta = input.Position - dragStart
        Main.Position = UDim2.new(startPosition.X.Scale, startPosition.X.Offset + delta.X, startPosition.Y.Scale, startPosition.Y.Offset + delta.Y)
    end
end)

local camera = Workspace.CurrentCamera
local viewport = camera and camera.ViewportSize or Vector2.new(0, 0)
-- Detect phones/tablets by touch capability and the shorter screen dimension.
-- Checking only ViewportSize.X misses phones held in landscape orientation.
local isMobile = UserInputService.TouchEnabled
    and (not UserInputService.KeyboardEnabled or math.min(viewport.X, viewport.Y) < 600)

if isMobile then
    -- Scale the original layout proportionally so it stays readable and fits a phone.
    Main.AnchorPoint = Vector2.new(0.5, 0.5)
    Main.Size = UDim2.fromOffset(440, 455)
    Main.Position = UDim2.new(0.5, 0, 0.5, 0)

    local MobileScale = Instance.new("UIScale")
    local widthScale = (viewport.X * 0.92) / 440
    local heightScale = (viewport.Y * 0.62) / 455
    MobileScale.Scale = math.clamp(math.min(widthScale, heightScale), 0.48, 0.68)
    MobileScale.Parent = Main

    Top.Size = UDim2.new(1, 0, 0, 34)
    Title.TextSize = 11
    Title.Position = UDim2.fromOffset(9, 0)

    -- Two compact button rows prevent crowding on narrow screens.
    local mobileButtons = {
        {ScanButton, 8, 78, 43},
        {CopyButton, 92, 104, 43},
        {WatchButton, 202, 104, 43},
        {ClearButton, 312, 54, 43},
        {CloseButton, 372, 58, 43},
    }
    for _, item in ipairs(mobileButtons) do
        local button, x, width, y = item[1], item[2], item[3], item[4]
        button.Position = UDim2.fromOffset(x, y)
        button.Size = UDim2.fromOffset(width, 27)
        button.TextSize = 10
    end

    Output.Position = UDim2.fromOffset(8, 78)
    Output.Size = UDim2.new(1, -16, 1, -86)
    Output.TextSize = 10
end

emit("Ready. Scan in lobby first, then enter Beast King and scan again.")
