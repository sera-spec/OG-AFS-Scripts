-- OG AFS CHAMPION POD MAP DIAGNOSTIC
-- Read-only map inventory. Does NOT teleport, open pods, fire prompts,
-- activate ClickDetectors, call remotes, or change game state.
-- Scans only objects currently replicated to this client.

local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local CollectionService = game:GetService("CollectionService")
local UserInputService = game:GetService("UserInputService")
local LocalPlayer = Players.LocalPlayer

local CONFIG = {
    MaxReportLines = 600,
    MaxCandidates = 180,
    MaxInteractionsPerCandidate = 18,
    MaxUiMatches = 160,
    WatchSeconds = 45,
    PanelWidth = 420,
    PanelHeight = 355,
}

local KEYWORDS = {
    "pod", "sayan", "saiyan", "champion", "capsule", "summon", "gacha",
}
local UI_KEYWORDS = {
    "pod", "sayan", "saiyan", "champion", "capsule", "summon",
    "spin", "roll", "open", "x10", "10x", "banner", "gacha",
}

local startedAt = os.clock()
local reportLines = {}
local connections = {}
local watchedInstances = setmetatable({}, {__mode = "k"})
local scanBusy = false
local watchActive = false
local watchGeneration = 0
local gui, panel, statusLabel, outputLabel
local scanButton, copyButton, watchButton

local function clean(value, maxLength)
    local result = tostring(value or ""):gsub("[%c]", " ")
    maxLength = maxLength or 180
    if #result > maxLength then
        result = result:sub(1, maxLength) .. "..."
    end
    return result
end

local function hasKeyword(value, list)
    local lower = tostring(value or ""):lower()
    for _, keyword in ipairs(list or KEYWORDS) do
        if lower:find(keyword, 1, true) then
            return true, keyword
        end
    end
    return false, nil
end

local function fullName(instance)
    local ok, path = pcall(function()
        return instance:GetFullName()
    end)
    return ok and path or tostring(instance)
end

local function log(message, force)
    local elapsed = os.clock() - startedAt
    local line = string.format("[+%07.2fs] %s", elapsed, clean(message, 420))
    table.insert(reportLines, line)
    while #reportLines > CONFIG.MaxReportLines do
        table.remove(reportLines, 1)
    end

    print("[CHAMPION POD DIAG] " .. line)

    if outputLabel and outputLabel.Parent then
        local recent = {}
        local first = math.max(1, #reportLines - 20)
        for index = first, #reportLines do
            recent[#recent + 1] = reportLines[index]
        end
        outputLabel.Text = table.concat(recent, "\n")
    end
end

local function setStatus(message)
    if statusLabel and statusLabel.Parent then
        statusLabel.Text = tostring(message)
    end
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

local function getPosition(instance)
    if not instance then return nil end
    if instance:IsA("BasePart") then
        return instance.Position
    end
    if instance:IsA("Model") then
        local ok, pivot = pcall(function() return instance:GetPivot() end)
        if ok then return pivot.Position end
    end
    if instance:IsA("Attachment") then
        return instance.WorldPosition
    end
    return nil
end

local function getPrimaryPart(instance)
    if not instance then return nil end
    if instance:IsA("BasePart") then return instance end
    if instance:IsA("Model") then
        if instance.PrimaryPart then return instance.PrimaryPart end
        for _, partName in ipairs({
            "Root", "Center", "Base", "Main", "Handle",
            "ClickBox", "InteractionPart", "PromptPart",
        }) do
            local part = instance:FindFirstChild(partName, true)
            if part and part:IsA("BasePart") then return part end
        end
        return instance:FindFirstChildWhichIsA("BasePart", true)
    end
    if instance:IsA("Folder") then
        return instance:FindFirstChildWhichIsA("BasePart", true)
    end
    return nil
end

local function getAttributes(instance)
    local ok, attributes = pcall(function()
        return instance:GetAttributes()
    end)
    if not ok or type(attributes) ~= "table" then return "" end

    local values = {}
    for key, value in pairs(attributes) do
        values[#values + 1] = tostring(key) .. "=" .. clean(value, 70)
    end
    table.sort(values)
    return table.concat(values, "; ")
end

local function getTags(instance)
    local ok, tags = pcall(function()
        return CollectionService:GetTags(instance)
    end)
    if not ok or type(tags) ~= "table" then return "" end
    table.sort(tags)
    return table.concat(tags, ",")
end

local function findKeywordAttribute(instance)
    local attrs = getAttributes(instance)
    local matched, keyword = hasKeyword(attrs)
    if matched then return true, keyword, attrs end
    return false, nil, attrs
end

local function getColorSummary(instance)
    local colors = {}
    local seen = {}
    local parts = {}

    if instance:IsA("BasePart") then
        parts[1] = instance
    elseif instance:IsA("Model") or instance:IsA("Folder") then
        for _, descendant in ipairs(instance:GetDescendants()) do
            if descendant:IsA("BasePart") then
                parts[#parts + 1] = descendant
            end
        end
    end

    local cyanCount = 0
    for _, part in ipairs(parts) do
        local color = part.Color
        local r = math.floor(color.R * 255 + 0.5)
        local g = math.floor(color.G * 255 + 0.5)
        local b = math.floor(color.B * 255 + 0.5)
        local key = string.format("%d,%d,%d", r, g, b)
        if not seen[key] and #colors < 8 then
            seen[key] = true
            colors[#colors + 1] = key
        end

        local ok, hue, saturation, value = pcall(function()
            return color:ToHSV()
        end)
        if ok and hue >= 0.43 and hue <= 0.56
            and saturation >= 0.28 and value >= 0.20 then
            cyanCount += 1
        end
    end

    return table.concat(colors, " | "), cyanCount, #parts
end

local function getDirectChildSummary(instance)
    local children = {}
    for _, child in ipairs(instance:GetChildren()) do
        children[#children + 1] = child.ClassName .. ":" .. child.Name
    end
    table.sort(children)
    if #children > 22 then
        local extra = #children - 22
        while #children > 22 do table.remove(children) end
        children[#children + 1] = "... +" .. tostring(extra) .. " more"
    end
    return table.concat(children, ", ")
end

local function getInteractionSummary(instance)
    local interactions = {}
    local list = {}

    if instance:IsA("ProximityPrompt") or instance:IsA("ClickDetector") then
        list[#list + 1] = instance
    end

    if instance:IsA("Model") or instance:IsA("Folder") or instance:IsA("BasePart") then
        for _, descendant in ipairs(instance:GetDescendants()) do
            if descendant:IsA("ProximityPrompt") or descendant:IsA("ClickDetector") then
                list[#list + 1] = descendant
            end
        end
    end

    for _, item in ipairs(list) do
        if #interactions >= CONFIG.MaxInteractionsPerCandidate then
            interactions[#interactions + 1] = "... interaction list truncated"
            break
        end

        local parentPath = item.Parent and fullName(item.Parent) or "?"
        if item:IsA("ProximityPrompt") then
            interactions[#interactions + 1] = string.format(
                "PROMPT | %s | Action=%q | Object=%q | Enabled=%s | Hold=%.2f | MaxDist=%.1f",
                fullName(item),
                clean(item.ActionText, 50),
                clean(item.ObjectText, 50),
                tostring(item.Enabled),
                item.HoldDuration,
                item.MaxActivationDistance
            )
        else
            interactions[#interactions + 1] = string.format(
                "CLICK | %s | MaxDist=%.1f",
                fullName(item),
                item.MaxActivationDistance
            )
        end
    end

    if #interactions == 0 then return "none found" end
    return table.concat(interactions, " || ")
end

local function isCandidateClass(instance)
    return instance:IsA("Model") or instance:IsA("Folder") or instance:IsA("BasePart")
end

local function makeCandidateSet()
    local candidates = {}
    local seen = {}

    local function add(instance, source, reason)
        if not instance or seen[instance] then return end
        if not isCandidateClass(instance) then return end
        seen[instance] = true
        candidates[#candidates + 1] = {
            instance = instance,
            source = source,
            reason = reason,
        }
    end

    local all = Workspace:GetDescendants()

    -- First pass: explicit pod/champion/summon naming and attributes.
    for _, instance in ipairs(all) do
        if isCandidateClass(instance) then
            local nameMatch, nameKeyword = hasKeyword(instance.Name)
            local attrMatch, attrKeyword = findKeywordAttribute(instance)

            if nameMatch then
                add(instance, "NAME", nameKeyword)
            elseif attrMatch then
                add(instance, "ATTRIBUTE", attrKeyword)
            end
        end
    end

    -- Second pass: named pod containers may hold children whose names are only
    -- numbers or generic model names. Include their direct Model/BasePart children.
    local containerSnapshot = table.clone(candidates)
    for _, candidate in ipairs(containerSnapshot) do
        local object = candidate.instance
        if object:IsA("Folder") or object:IsA("Model") then
            for _, child in ipairs(object:GetChildren()) do
                if child:IsA("Model") or child:IsA("BasePart") then
                    add(child, "CHILD_OF_POD_CONTAINER", fullName(object))
                end
            end
        end
    end

    -- Third pass: interaction objects that sit under a named pod ancestor.
    for _, instance in ipairs(all) do
        if instance:IsA("ProximityPrompt") or instance:IsA("ClickDetector") then
            local current = instance.Parent
            local depth = 0
            while current and current ~= Workspace and depth < 12 do
                local matched, keyword = hasKeyword(current.Name)
                if matched then
                    if current:IsA("Model") or current:IsA("BasePart") or current:IsA("Folder") then
                        add(current, "INTERACTION_ANCESTOR", keyword)
                    end
                    break
                end
                current = current.Parent
                depth += 1
            end
        end
    end

    table.sort(candidates, function(a, b)
        return fullName(a.instance):lower() < fullName(b.instance):lower()
    end)

    return candidates, #all
end

local function scanWorkspace()
    setStatus("Scanning client-visible Workspace...")
    log("========== WORKSPACE POD SCAN START ==========")
    log("PlaceId=" .. tostring(game.PlaceId)
        .. " | Player=" .. tostring(LocalPlayer and LocalPlayer.Name)
        .. " | StreamingEnabled=" .. tostring(Workspace.StreamingEnabled))

    local character = LocalPlayer and LocalPlayer.Character
    local root = character and character:FindFirstChild("HumanoidRootPart")
    if root then
        log(string.format("LOCAL POSITION | %.1f, %.1f, %.1f",
            root.Position.X, root.Position.Y, root.Position.Z))
    end

    local candidates, descendantCount = makeCandidateSet()
    log(string.format(
        "WORKSPACE SUMMARY | descendants=%d | candidate objects=%d",
        descendantCount, #candidates
    ))

    for index, candidate in ipairs(candidates) do
        if index > CONFIG.MaxCandidates then
            log("CANDIDATE OUTPUT TRUNCATED | additional candidates=" ..
                tostring(#candidates - CONFIG.MaxCandidates))
            break
        end

        local object = candidate.instance
        local path = fullName(object)
        local position = getPosition(object)
        local positionText = position and string.format(
            "(%.1f, %.1f, %.1f)", position.X, position.Y, position.Z
        ) or "?"

        local anchor = getPrimaryPart(object)
        local sizeText = "?"
        if anchor then
            sizeText = string.format("(%.1f, %.1f, %.1f)",
                anchor.Size.X, anchor.Size.Y, anchor.Size.Z)
        end

        local colors, cyanCount, partCount = getColorSummary(object)
        log(string.format(
            "POD CANDIDATE #%d | %s %s | source=%s:%s | pos=%s | anchorSize=%s",
            index, object.ClassName, path, candidate.source,
            clean(candidate.reason, 70), positionText, sizeText
        ))
        log("  DETAILS | colors=" .. (colors ~= "" and colors or "?")
            .. " | cyanParts=" .. tostring(cyanCount) .. "/" .. tostring(partCount)
            .. " | tags=" .. clean(getTags(object), 150)
            .. " | attrs=" .. clean(getAttributes(object), 220))
        log("  CHILDREN | " .. clean(getDirectChildSummary(object), 300))
        log("  INTERACTIONS | " .. clean(getInteractionSummary(object), 420))
    end

    if #candidates == 0 then
        log("NO NAMED POD CANDIDATES FOUND in currently replicated Workspace.")
        log("This does not prove that the map has no pods.")
    end

    log("========== WORKSPACE POD SCAN COMPLETE ==========")
    setStatus(string.format("Scan complete | %d candidates | %d Workspace descendants",
        #candidates, descendantCount))
    return candidates
end

local function scanRelevantUi()
    setStatus("Scanning PlayerGui for pod/champion UI...")
    log("========== PLAYERGUI POD UI SCAN START ==========")

    local playerGui = LocalPlayer and LocalPlayer:FindFirstChildOfClass("PlayerGui")
    if not playerGui then
        log("PLAYERGUI missing.")
        return
    end

    local matchCount = 0
    local total = playerGui:GetDescendants()

    for _, object in ipairs(total) do
        local text = ""
        if object:IsA("TextLabel") or object:IsA("TextButton")
            or object:IsA("TextBox") then
            pcall(function() text = object.Text end)
        end

        local nameMatch, nameKeyword = hasKeyword(object.Name, UI_KEYWORDS)
        local textMatch, textKeyword = hasKeyword(text, UI_KEYWORDS)

        if nameMatch or textMatch then
            matchCount += 1
            if matchCount <= CONFIG.MaxUiMatches then
                local details = ""
                if object:IsA("TextLabel") or object:IsA("TextButton")
                    or object:IsA("TextBox") then
                    details = " | Text=" .. string.format("%q", clean(text, 130))
                        .. " | Visible=" .. tostring(object.Visible)
                        .. " | Active=" .. tostring(object.Active)
                elseif object:IsA("ImageLabel") or object:IsA("ImageButton") then
                    details = " | Image=" .. clean(object.Image, 100)
                        .. " | Visible=" .. tostring(object.Visible)
                end
                log("UI MATCH | " .. object.ClassName .. " "
                    .. fullName(object) .. details
                    .. " | keyword=" .. tostring(nameKeyword or textKeyword))
            end
        end
    end

    log(string.format("PLAYERGUI SUMMARY | descendants=%d | keyword matches=%d",
        #total, matchCount))
    log("========== PLAYERGUI POD UI SCAN COMPLETE ==========")
end

local function scanReplicatedReferences()
    setStatus("Scanning ReplicatedStorage references...")
    log("========== REPLICATEDSTORAGE POD REFERENCE SCAN START ==========")

    local all = ReplicatedStorage:GetDescendants()
    local matches = 0
    for _, object in ipairs(all) do
        local nameMatch, keyword = hasKeyword(object.Name)
        if nameMatch then
            matches += 1
            if matches <= 180 then
                log("REPLICATED MATCH | " .. object.ClassName .. " "
                    .. fullName(object) .. " | keyword=" .. tostring(keyword))
            end
        end
    end

    log(string.format("REPLICATEDSTORAGE SUMMARY | descendants=%d | keyword matches=%d",
        #all, matches))
    log("No ModuleScripts were required. No RemoteEvents or RemoteFunctions were invoked.")
    log("========== REPLICATEDSTORAGE POD REFERENCE SCAN COMPLETE ==========")
end

local function runScan()
    if scanBusy then
        setStatus("A scan is already running.")
        return
    end

    scanBusy = true
    table.clear(reportLines)

    task.spawn(function()
        local ok, err = pcall(function()
            scanWorkspace()
            scanRelevantUi()
            scanReplicatedReferences()
        end)

        if ok then
            log("FULL SCAN FINISHED.")
            setStatus("Finished. Press COPY REPORT.")
        else
            log("SCAN ERROR | " .. tostring(err))
            setStatus("Scan error. Press COPY REPORT.")
        end
        scanBusy = false
    end)
end

local function getReport()
    local header = {
        "OG AFS CHAMPION POD MAP DIAGNOSTIC",
        "Date=" .. os.date("%Y-%m-%d %H:%M:%S"),
        "PlaceId=" .. tostring(game.PlaceId),
        "Player=" .. tostring(LocalPlayer and LocalPlayer.Name),
        "StreamingEnabled=" .. tostring(Workspace.StreamingEnabled),
        "LogLines=" .. tostring(#reportLines),
        "READ ONLY: no teleport, prompt/click activation, UI activation, or remote calls.",
        "============================================================",
    }
    for _, line in ipairs(reportLines) do
        header[#header + 1] = line
    end
    return table.concat(header, "\n")
end

local function copyReport()
    local report = getReport()
    local copied = false
    local method = "none"

    if type(setclipboard) == "function" then
        copied = pcall(setclipboard, report)
        if copied then method = "setclipboard" end
    end
    if not copied and type(toclipboard) == "function" then
        copied = pcall(toclipboard, report)
        if copied then method = "toclipboard" end
    end

    if copied then
        setStatus("Report copied. Paste it into ChatGPT.")
        print("[CHAMPION POD DIAG] Clipboard copied using " .. method)
    else
        setStatus("No clipboard API. Full report printed to executor console.")
        print("========== OG AFS CHAMPION POD MAP REPORT ==========")
        print(report)
        print("========== END CHAMPION POD MAP REPORT ==========")
    end
end

local function startWatch()
    if watchActive then
        watchActive = false
        watchGeneration += 1
        watchButton.Text = "WATCH NEW: OFF"
        setStatus("Live watch stopped.")
        return
    end

    watchActive = true
    watchGeneration += 1
    local generation = watchGeneration
    watchButton.Text = "WATCH NEW: ON"
    setStatus("Watching newly replicated pod-related objects for 45 seconds...")
    log("LIVE WATCH START | duration=" .. tostring(CONFIG.WatchSeconds) .. "s")

    local function watchInstance(instance, source)
        if watchedInstances[instance] then return end
        watchedInstances[instance] = true
        local nameMatch, keyword = hasKeyword(instance.Name)
        if nameMatch then
            log("NEW " .. source .. " POD OBJECT | "
                .. instance.ClassName .. " " .. fullName(instance)
                .. " | keyword=" .. tostring(keyword))
        end
    end

    local workspaceConnection
    workspaceConnection = Workspace.DescendantAdded:Connect(function(instance)
        if watchActive and generation == watchGeneration then
            watchInstance(instance, "WORKSPACE")
        end
    end)
    table.insert(connections, workspaceConnection)

    local replicatedConnection
    replicatedConnection = ReplicatedStorage.DescendantAdded:Connect(function(instance)
        if watchActive and generation == watchGeneration then
            watchInstance(instance, "REPLICATEDSTORAGE")
        end
    end)
    table.insert(connections, replicatedConnection)

    task.spawn(function()
        local started = os.clock()
        while watchActive and generation == watchGeneration
            and os.clock() - started < CONFIG.WatchSeconds do
            task.wait(0.2)
        end

        if generation == watchGeneration then
            watchActive = false
            watchButton.Text = "WATCH NEW: OFF"
            setStatus("Live watch finished. Press COPY REPORT.")
            log("LIVE WATCH STOPPED")
        end
    end)
end

-- UI parent selection.
local guiParent
pcall(function()
    if type(gethui) == "function" then guiParent = gethui() end
end)
if not guiParent then
    pcall(function() guiParent = game:GetService("CoreGui") end)
end
if not guiParent then
    guiParent = LocalPlayer:WaitForChild("PlayerGui")
end

pcall(function()
    local old = guiParent:FindFirstChild("OGAFSChampionPodMapDiagnostic")
    if old then old:Destroy() end
end)

gui = Instance.new("ScreenGui")
gui.Name = "OGAFSChampionPodMapDiagnostic"
gui.ResetOnSpawn = false
gui.DisplayOrder = 100050
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
gui.Parent = guiParent

local camera = Workspace.CurrentCamera
local viewport = camera and camera.ViewportSize or Vector2.new(1280, 720)
local compact = UserInputService.TouchEnabled or viewport.X < 700
local width = compact and math.max(290, math.min(350, viewport.X - 16)) or CONFIG.PanelWidth
local height = compact and 330 or CONFIG.PanelHeight

panel = Instance.new("Frame")
panel.Name = "DiagnosticPanel"
panel.Size = UDim2.fromOffset(width, height)
panel.Position = UDim2.new(0.5, -width / 2, 0.5, -height / 2)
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
title.Size = UDim2.new(1, -12, 1, 0)
title.Position = UDim2.fromOffset(9, 0)
title.BackgroundTransparency = 1
title.Text = "CHAMPION POD MAP DIAGNOSTIC"
title.TextColor3 = Color3.fromRGB(240, 243, 248)
title.Font = Enum.Font.GothamBold
title.TextSize = compact and 9 or 11
title.TextXAlignment = Enum.TextXAlignment.Left
title.Parent = titleBar

statusLabel = Instance.new("TextLabel")
statusLabel.Size = UDim2.new(1, -16, 0, 28)
statusLabel.Position = UDim2.fromOffset(8, 36)
statusLabel.BackgroundColor3 = Color3.fromRGB(14, 18, 24)
statusLabel.Text = "Ready. Press SCAN MAP."
statusLabel.TextColor3 = Color3.fromRGB(185, 210, 230)
statusLabel.Font = Enum.Font.Gotham
statusLabel.TextSize = 8
statusLabel.TextWrapped = true
statusLabel.Parent = panel
Instance.new("UICorner", statusLabel).CornerRadius = UDim.new(0, 4)

local function makeButton(text, x, buttonWidth, callback, color)
    local button = Instance.new("TextButton")
    button.Size = UDim2.fromOffset(buttonWidth, 27)
    button.Position = UDim2.fromOffset(x, 70)
    button.BackgroundColor3 = color
    button.Text = text
    button.TextColor3 = Color3.new(1, 1, 1)
    button.Font = Enum.Font.GothamBold
    button.TextSize = compact and 8 or 9
    button.Parent = panel
    Instance.new("UICorner", button).CornerRadius = UDim.new(0, 4)
    button.MouseButton1Click:Connect(callback)
    return button
end

local gap = 5
local buttonWidth = math.floor((width - 16 - gap * 2) / 3)
scanButton = makeButton("SCAN MAP", 8, buttonWidth, runScan, Color3.fromRGB(45, 105, 170))
copyButton = makeButton("COPY REPORT", 8 + buttonWidth + gap, buttonWidth, copyReport, Color3.fromRGB(45, 125, 85))
watchButton = makeButton("WATCH NEW: OFF", 8 + (buttonWidth + gap) * 2, buttonWidth, startWatch, Color3.fromRGB(75, 82, 96))

outputLabel = Instance.new("TextLabel")
outputLabel.Name = "RecentOutput"
outputLabel.Size = UDim2.new(1, -16, 1, -108)
outputLabel.Position = UDim2.fromOffset(8, 103)
outputLabel.BackgroundColor3 = Color3.fromRGB(12, 15, 20)
outputLabel.BorderSizePixel = 0
outputLabel.TextColor3 = Color3.fromRGB(205, 215, 225)
outputLabel.Font = Enum.Font.Code
outputLabel.TextSize = compact and 7 or 8
outputLabel.TextWrapped = true
outputLabel.TextXAlignment = Enum.TextXAlignment.Left
outputLabel.TextYAlignment = Enum.TextYAlignment.Top
outputLabel.Text = "Read-only scan.\n\nPress SCAN MAP to list pod candidates and interactions.\nPress COPY REPORT when complete."
outputLabel.Parent = panel
Instance.new("UICorner", outputLabel).CornerRadius = UDim.new(0, 4)

-- Drag the panel from its title bar on mouse or touch.
local dragging = false
local dragInput
local dragStart
local startPosition

titleBar.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Touch then
        dragging = true
        dragInput = input
        dragStart = input.Position
        startPosition = panel.Position
    end
end)

connect(UserInputService.InputChanged, function(input)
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

connect(UserInputService.InputEnded, function(input)
    if input == dragInput then
        dragging = false
        dragInput = nil
    end
end)

connect(gui.Destroying, function()
    watchActive = false
    watchGeneration += 1
    for _, connection in ipairs(connections) do
        pcall(function() connection:Disconnect() end)
    end
    table.clear(connections)
end)

log("Loaded. This diagnostic is read-only and only sees client-replicated objects.")
setStatus("Ready. Press SCAN MAP.");
