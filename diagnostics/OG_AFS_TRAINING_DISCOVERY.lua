-- OG AFS TRAINING DESTINATION DISCOVERY
-- For OG Anime Fighting Simulator, PlaceId 96421233158026.
-- READ-ONLY: scans client-visible map objects, tags, attributes, interaction markers,
-- and PlayerGui text/buttons. Does not teleport, activate prompts, or call remotes.
--
-- Recommended:
-- 1) Execute this in the OG AFS game.
-- 2) Press SCAN with the normal game UI closed.
-- 3) Open any compass / travel / training menu and press SCAN again.
-- 4) Press COPY REPORT and paste the result into ChatGPT.

local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local CollectionService = game:GetService("CollectionService")
local UserInputService = game:GetService("UserInputService")
local LocalPlayer = Players.LocalPlayer

local CONFIG = {
    MaxLines = 650,
    MaxMapCandidates = 180,
    MaxUiCandidates = 220,
    MaxInteractables = 120,
    MaxAttributes = 16,
}

local SEARCH_TERMS = {
    "training", "strength", "durability", "chakra", "stat",
    "teleport", "teleporter", "travel", "compass", "dimension",
    "dummy", "boulder", "gym", "trashbeach", "meteor", "lookout",
    "cellarena", "excalibur", "executor", "hotspring", "pirateship",
    "desertmansion", "snowyrock", "volcano", "planet", "timechamber",
    "chakratree", "ramen", "deathbook", "waterfall", "temple",
    "demonfox", "sakura", "meditation", "coffin", "shrine",
    "innerworld", "demoncastle", "kamehouse", "trainingspot",
    "trainingzone", "trainingarea", "beach", "lowerfiveweb",
    "mountain", "ironmountain", "prisonrealm", "dungeon",
    "evolution", "academy", "warship", "hotspring",
    "weight", "punch", "sparring", "benchpress", "treadmill",
    "island", "waterfall", "deathbook", "planet", "meteor",
    "tower", "coffinboat", "foxlair", "realm"
}

local lines = {}
local scanGeneration = 0
local scanBusy = false
local gui, panel, outputLabel, statusLabel
local reportText = ""

local function clean(value, maxLength)
    local s = tostring(value or ""):gsub("[%c]", " ")
    maxLength = maxLength or 180
    if #s > maxLength then
        s = s:sub(1, maxLength) .. "..."
    end
    return s
end

local function push(value)
    if #lines < CONFIG.MaxLines then
        table.insert(lines, clean(value, 420))
    end
end

local function normalize(value)
    return tostring(value or ""):lower():gsub("[^%w]", "")
end

local function hasSearchTerm(value)
    local lower = normalize(value)
    for _, term in ipairs(SEARCH_TERMS) do
        if lower:find(normalize(term), 1, true) then
            return true, term
        end
    end
    return false, nil
end

local function getPath(instance)
    local ok, path = pcall(function()
        return instance:GetFullName()
    end)
    return ok and path or tostring(instance)
end

local function getPosition(instance)
    if not instance then return nil end
    if instance:IsA("BasePart") then
        return instance.Position
    elseif instance:IsA("Model") then
        local ok, pivot = pcall(function()
            return instance:GetPivot()
        end)
        if ok then return pivot.Position end
    elseif instance:IsA("Attachment") then
        return instance.WorldPosition
    end
    return nil
end

local function getAnchor(instance)
    if not instance then return nil end
    if instance:IsA("BasePart") then return instance end
    if not instance:IsA("Model") then
        local model = instance:FindFirstAncestorWhichIsA("Model")
        if model then instance = model end
    end
    if instance:IsA("Model") then
        if instance.PrimaryPart then return instance.PrimaryPart end
        for _, partName in ipairs({
            "TeleportPart", "Teleport", "Center", "CenterPart", "ZonePart",
            "Trigger", "TouchPart", "Hitbox", "Platform", "Base", "Root"
        }) do
            local part = instance:FindFirstChild(partName, true)
            if part and part:IsA("BasePart") then return part end
        end
        return instance:FindFirstChildWhichIsA("BasePart", true)
    end
    return nil
end

local function getTags(instance)
    local ok, tags = pcall(function()
        return CollectionService:GetTags(instance)
    end)
    if not ok or not tags or #tags == 0 then return "" end
    return table.concat(tags, ",")
end

local function getAttributes(instance)
    local ok, attributes = pcall(function()
        return instance:GetAttributes()
    end)
    if not ok or type(attributes) ~= "table" then return "" end

    local out = {}
    for key, value in pairs(attributes) do
        if #out >= CONFIG.MaxAttributes then
            table.insert(out, "...")
            break
        end
        table.insert(out, tostring(key) .. "=" .. clean(value, 50))
    end
    table.sort(out)
    return table.concat(out, "; ")
end

local function getInteractionSummary(instance)
    local out = {}
    local descendants = {}
    pcall(function() descendants = instance:GetDescendants() end)

    local scanned = 0
    for _, child in ipairs(descendants) do
        scanned += 1
        if child:IsA("ProximityPrompt") then
            table.insert(out, string.format(
                "Prompt{%s | %s | Enabled=%s | Hold=%.2f | Dist=%.1f}",
                clean(child.ActionText, 45),
                clean(child.ObjectText, 45),
                tostring(child.Enabled),
                child.HoldDuration,
                child.MaxActivationDistance
            ))
        elseif child:IsA("ClickDetector") then
            table.insert(out, string.format(
                "ClickDetector{Distance=%.1f}",
                child.MaxActivationDistance
            ))
        end
        if #out >= 8 or scanned >= 500 then break end
    end

    if #out == 0 then return "none found" end
    return table.concat(out, " ; ")
end

local function scanTopLevel(root, label)
    push("----- " .. label .. " DIRECT CHILDREN -----")
    for _, child in ipairs(root:GetChildren()) do
        local position = getPosition(child)
        local posText = position and string.format(
            " (%.1f, %.1f, %.1f)", position.X, position.Y, position.Z
        ) or ""
        push(label .. " CHILD | " .. child.ClassName .. " " .. child.Name .. posText
            .. " | children=" .. tostring(#child:GetChildren()))
    end
end

local function scanMapRoot(root, label, generation)
    push("----- " .. label .. " NAMED / TAGGED / ATTRIBUTE CANDIDATES -----")
    local descendants = root:GetDescendants()
    local candidateCount = 0
    local interactableCount = 0
    local matchedTotal = 0

    for index, object in ipairs(descendants) do
        if generation ~= scanGeneration then return end

        local isContainer = object:IsA("Folder") or object:IsA("Model") or object:IsA("BasePart")
        if isContainer then
            local matched, matchedTerm = hasSearchTerm(object.Name .. " " .. getPath(object))
            local tags = getTags(object)
            local attributes = getAttributes(object)
            local tagged = tags ~= ""
            local attributed = attributes:lower():find("training", 1, true) ~= nil
                or attributes:lower():find("strength", 1, true) ~= nil
                or attributes:lower():find("durability", 1, true) ~= nil
                or attributes:lower():find("chakra", 1, true) ~= nil

            if matched or tagged or attributed then
                matchedTotal += 1
                if candidateCount < CONFIG.MaxMapCandidates then
                    candidateCount += 1
                    local position = getPosition(object) or getPosition(getAnchor(object))
                    local posText = position and string.format(
                        "pos=(%.1f, %.1f, %.1f)", position.X, position.Y, position.Z
                    ) or "pos=?"
                    push(string.format(
                        "%s CANDIDATE | %s %s | term=%s | %s | tags=%s | attrs=%s | interaction=%s",
                        label,
                        object.ClassName,
                        getPath(object),
                        tostring(matchedTerm or "-"),
                        posText,
                        clean(tags, 100),
                        clean(attributes, 150),
                        clean(getInteractionSummary(object), 240)
                    ))
                end
            end
        end

        if object:IsA("TextLabel") or object:IsA("TextButton") or object:IsA("TextBox") then
            local labelText = ""
            pcall(function() labelText = object.Text end)
            local textMatched, textTerm = hasSearchTerm(labelText)
            if textMatched and candidateCount < CONFIG.MaxMapCandidates then
                candidateCount += 1
                push(string.format(
                    "%s WORLD LABEL | %s | text=%s | term=%s",
                    label, getPath(object), clean(labelText, 150), tostring(textTerm)
                ))
            end
        end

        if object:IsA("ProximityPrompt") or object:IsA("ClickDetector") then
            interactableCount += 1
            local parent = object.Parent
            local parentName = parent and parent.Name or "?"
            local parentPath = parent and getPath(parent) or "?"
            local matched = hasSearchTerm(parentPath .. " " .. parentName)
            if matched and interactableCount <= CONFIG.MaxInteractables then
                if object:IsA("ProximityPrompt") then
                    push(string.format(
                        "%s INTERACTION | PROMPT %s | Action=%s | Object=%s | Enabled=%s | Dist=%.1f",
                        label, getPath(object), clean(object.ActionText, 60),
                        clean(object.ObjectText, 60), tostring(object.Enabled),
                        object.MaxActivationDistance
                    ))
                else
                    push(string.format(
                        "%s INTERACTION | CLICK %s | MaxDistance=%.1f",
                        label, getPath(object), object.MaxActivationDistance
                    ))
                end
            end
        end

        if index % 1500 == 0 then
            task.wait()
        end
    end

    push(label .. " SUMMARY | descendants=" .. tostring(#descendants)
        .. " | matched candidates=" .. tostring(matchedTotal)
        .. " | printed candidates=" .. tostring(candidateCount)
        .. " | interactables=" .. tostring(interactableCount))
end

local function scanPlayerGui(generation)
    push("----- PLAYERGUI TRAINING / TRAVEL UI -----")
    local playerGui = LocalPlayer:FindFirstChildOfClass("PlayerGui")
    if not playerGui then
        push("PlayerGui missing.")
        return
    end

    for _, screen in ipairs(playerGui:GetChildren()) do
        if screen:IsA("ScreenGui") then
            push("SCREEN GUI | " .. screen.Name .. " | Enabled=" .. tostring(screen.Enabled)
                .. " | DisplayOrder=" .. tostring(screen.DisplayOrder))
        end
    end

    local matches = 0
    local descendants = playerGui:GetDescendants()
    for index, object in ipairs(descendants) do
        if generation ~= scanGeneration then return end
        if object:IsA("TextLabel") or object:IsA("TextButton") or object:IsA("TextBox") then
            local text = ""
            pcall(function() text = object.Text end)
            local matchedText, matchedTerm = hasSearchTerm(text)
            local matchedPath, pathTerm = hasSearchTerm(getPath(object))
            if matchedText or matchedPath then
                matches += 1
                if matches <= CONFIG.MaxUiCandidates then
                    local visible = "?"
                    pcall(function() visible = tostring(object.Visible) end)
                    push(string.format(
                        "UI MATCH | %s | text=%s | visible=%s | term=%s",
                        getPath(object),
                        clean(text, 160),
                        visible,
                        tostring(matchedTerm or pathTerm or "-")
                    ))
                end
            end
        end
        if index % 1500 == 0 then
            task.wait()
        end
    end

    push("PLAYERGUI SUMMARY | descendants=" .. tostring(#descendants)
        .. " | matching text/path objects=" .. tostring(matches))
end

local function scanReplicatedStorage(generation)
    push("----- REPLICATEDSTORAGE TRAINING / STAT REFERENCES -----")
    local descendants = ReplicatedStorage:GetDescendants()
    local matches = 0
    for index, object in ipairs(descendants) do
        if generation ~= scanGeneration then return end
        local matched, term = hasSearchTerm(object.Name)
        if matched then
            matches += 1
            if matches <= 160 then
                push("REPLICATED MATCH | " .. object.ClassName .. " " .. getPath(object)
                    .. " | term=" .. tostring(term))
            end
        end
        if index % 2000 == 0 then task.wait() end
    end
    push("REPLICATEDSTORAGE SUMMARY | descendants=" .. tostring(#descendants)
        .. " | matching names=" .. tostring(matches))
end

local function buildReport()
    local header = {
        "OG AFS TRAINING DESTINATION DISCOVERY",
        "Date=" .. os.date("%Y-%m-%d %H:%M:%S"),
        "PlaceId=" .. tostring(game.PlaceId),
        "Player=" .. LocalPlayer.Name,
        "StreamingEnabled=" .. tostring(Workspace.StreamingEnabled),
        "Read-only scan. No teleports, prompt activations, or remote calls.",
        "============================================================"
    }
    local out = {}
    for _, value in ipairs(header) do table.insert(out, value) end
    for _, value in ipairs(lines) do table.insert(out, value) end
    return table.concat(out, "\n")
end

local function refreshOutput()
    reportText = buildReport()
    if outputLabel and outputLabel.Parent then
        local recent = {}
        local startIndex = math.max(1, #lines - 24)
        for i = startIndex, #lines do
            table.insert(recent, lines[i])
        end
        outputLabel.Text = table.concat(recent, "\n")
    end
end

local function runScan()
    if scanBusy then
        statusLabel.Text = "Scan already running..."
        return
    end

    scanBusy = true
    scanGeneration += 1
    local generation = scanGeneration
    table.clear(lines)
    statusLabel.Text = "Scanning client-visible map and UI..."
    push("SCAN STARTED | " .. os.date("%H:%M:%S"))
    refreshOutput()

    task.spawn(function()
        local ok, err = pcall(function()
            scanTopLevel(Workspace, "WORKSPACE")
            scanMapRoot(Workspace, "WORKSPACE", generation)
            if generation ~= scanGeneration then return end
            scanPlayerGui(generation)
            if generation ~= scanGeneration then return end
            scanReplicatedStorage(generation)
        end)

        if generation == scanGeneration then
            if ok then
                push("SCAN COMPLETE.")
                statusLabel.Text = "Scan complete. Press COPY REPORT."
            else
                push("SCAN ERROR | " .. tostring(err))
                statusLabel.Text = "Scan error. Press COPY REPORT."
            end
            scanBusy = false
            refreshOutput()
        end
    end)
end

local function copyReport()
    local output = buildReport()
    local copied = false
    if type(setclipboard) == "function" then
        copied = pcall(setclipboard, output)
    end
    if not copied and type(toclipboard) == "function" then
        copied = pcall(toclipboard, output)
    end

    if copied then
        statusLabel.Text = "Report copied. Paste it into ChatGPT."
    else
        statusLabel.Text = "No clipboard API. Full report is in executor console."
        print("========== OG AFS TRAINING DISCOVERY REPORT ==========")
        print(output)
        print("========== END REPORT ==========")
    end
end

-- Create a small draggable panel, compatible with touch screens.
local guiParent
pcall(function()
    if type(gethui) == "function" then guiParent = gethui() end
end)
if not guiParent then
    pcall(function() guiParent = game:GetService("CoreGui") end)
end
if not guiParent then guiParent = LocalPlayer:WaitForChild("PlayerGui") end

pcall(function()
    local old = guiParent:FindFirstChild("OGAFSTrainingDiscovery")
    if old then old:Destroy() end
end)

gui = Instance.new("ScreenGui")
gui.Name = "OGAFSTrainingDiscovery"
gui.ResetOnSpawn = false
gui.DisplayOrder = 100030
gui.Parent = guiParent

local camera = Workspace.CurrentCamera
local viewport = camera and camera.ViewportSize or Vector2.new(1280, 720)
local compact = UserInputService.TouchEnabled or viewport.X < 700
local width = compact and math.max(285, math.min(340, viewport.X - 18)) or 430
local height = compact and 300 or 360

panel = Instance.new("Frame")
panel.Size = UDim2.fromOffset(width, height)
panel.Position = UDim2.new(0.5, -width / 2, 0.5, -height / 2)
panel.BackgroundColor3 = Color3.fromRGB(24, 28, 36)
panel.BorderSizePixel = 0
panel.Parent = gui
Instance.new("UICorner", panel).CornerRadius = UDim.new(0, 8)

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, -16, 0, 30)
title.Position = UDim2.fromOffset(10, 5)
title.BackgroundTransparency = 1
title.Text = "OG AFS | TRAINING DISCOVERY"
title.TextColor3 = Color3.fromRGB(240, 243, 248)
title.Font = Enum.Font.GothamBold
title.TextSize = compact and 10 or 12
title.TextXAlignment = Enum.TextXAlignment.Left
title.Parent = panel
title.Active = true

statusLabel = Instance.new("TextLabel")
statusLabel.Size = UDim2.new(1, -20, 0, 28)
statusLabel.Position = UDim2.fromOffset(10, 38)
statusLabel.BackgroundColor3 = Color3.fromRGB(14, 18, 24)
statusLabel.Text = "Ready. Open the map, then press SCAN."
statusLabel.TextColor3 = Color3.fromRGB(195, 215, 235)
statusLabel.Font = Enum.Font.Gotham
statusLabel.TextSize = 8
statusLabel.TextWrapped = true
statusLabel.Parent = panel
Instance.new("UICorner", statusLabel).CornerRadius = UDim.new(0, 5)

local function makeButton(label, x, callback)
    local button = Instance.new("TextButton")
    local buttonWidth = math.floor((width - 26) / 2)
    button.Size = UDim2.fromOffset(buttonWidth, 30)
    button.Position = UDim2.fromOffset(x, 73)
    button.BackgroundColor3 = Color3.fromRGB(45, 105, 170)
    button.Text = label
    button.TextColor3 = Color3.new(1, 1, 1)
    button.Font = Enum.Font.GothamBold
    button.TextSize = 9
    button.Parent = panel
    Instance.new("UICorner", button).CornerRadius = UDim.new(0, 5)
    button.MouseButton1Click:Connect(callback)
    return button
end

local buttonWidth = math.floor((width - 26) / 2)
makeButton("SCAN", 10, runScan)
makeButton("COPY REPORT", 16 + buttonWidth, copyReport)

local outputFrame = Instance.new("ScrollingFrame")
outputFrame.Size = UDim2.new(1, -20, 1, -116)
outputFrame.Position = UDim2.fromOffset(10, 110)
outputFrame.BackgroundColor3 = Color3.fromRGB(12, 15, 20)
outputFrame.BorderSizePixel = 0
outputFrame.ScrollBarThickness = 5
outputFrame.CanvasSize = UDim2.fromOffset(0, 0)
outputFrame.AutomaticCanvasSize = Enum.AutomaticSize.Y
outputFrame.Parent = panel
Instance.new("UICorner", outputFrame).CornerRadius = UDim.new(0, 5)

outputLabel = Instance.new("TextLabel")
outputLabel.Size = UDim2.new(1, -12, 0, 0)
outputLabel.Position = UDim2.fromOffset(6, 5)
outputLabel.AutomaticSize = Enum.AutomaticSize.Y
outputLabel.BackgroundTransparency = 1
outputLabel.TextColor3 = Color3.fromRGB(205, 215, 225)
outputLabel.Font = Enum.Font.Code
outputLabel.TextSize = compact and 7 or 8
outputLabel.TextWrapped = true
outputLabel.TextXAlignment = Enum.TextXAlignment.Left
outputLabel.TextYAlignment = Enum.TextYAlignment.Top
outputLabel.Text = "This tool only observes the game.\n\nRun SCAN once with menus closed, then open the game's training or compass menu and scan again."
outputLabel.Parent = outputFrame

-- Drag by the title bar. Works with mouse and touch.
local dragging = false
local dragStart
local startPosition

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

print("[OG AFS TRAINING DISCOVERY] Loaded. Scan once with the menus closed, then scan with the training/travel menu open.")