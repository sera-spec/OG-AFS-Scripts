-- OG AFS CHIKARA CRATE AUTO COLLECTOR V13
-- V10 restores the original panel's direct HRP teleport path and verifies arrival.
-- V7 features remain: crates, multi-key Auto Skill, fruit scanner, entity list/teleporter.
-- Quick Spin only accelerates matching client-side tweens/animation tracks. It does not
-- change server roll requests, champion odds/results, currency, or server cooldowns.
-- Entity sources: live Humanoids in NPCs, Shops, Dummies, SpawnedMobs, and BossArena.
-- Entity teleport is an explicit client-side character reposition to a selected client-visible live entity.
-- StreamingEnabled limits the list to entities currently replicated to this client.
-- Existing crate collection, multi-key Auto Skill, fruit scanner, and draggable/minimizable UI are preserved.
-- Requires executor fireclickdetector for crate collection and keypress/keyrelease or keytap for Auto Skill.

local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local LocalPlayer = Players.LocalPlayer

if type(fireclickdetector) ~= "function" then
    warn("[CHIKARA] fireclickdetector is unavailable. Crate collection cannot run.")
end

local CONFIG = {
    ScanInterval = 2,
    ArrivalDelay = 0.5,
    VerifyDelay = 1.0,
    ClickAttempts = 3,
    ClickRetryDelay = 0.4,
    SkillPressDuration = 0.04,
    MinSkillDelay = 0.05,
    MaxSkillDelay = 60,
    FruitScanInterval = 2,
    FruitTeleportHeight = 4.5,
    EntityScanInterval = 4,
    EntityTeleportHeight = 4,
    TrainingScanInterval = 15,
    TrainingTeleportHeight = 2.5,
    AutoSpinDelay = 4.5,
    AutoSpinTeleportHeight = 3,
}

local running = false
local generation = 0
local skillRunning = false
local skillGeneration = 0
local fruitRunning = false
local fruitGeneration = 0
local fruitCandidatesCache = {}
local fruitTarget = nil
local fruitLastNotifiedObject = nil
local fruitLastNotifiedCount = -1
local entityCandidatesCache = {}
local entityListButtons = {}
local entityLastScanAt = 0
local trainingCandidatesCache = {}
local trainingListButtons = {}
local trainingLastScanAt = 0
local selectedKeys = {A = true}
local skillDelay = 0.5
local activeKeyCode = nil
local attempted = setmetatable({}, {__mode = "k"})
local logLines = {}

local gui
local frame
local collectorPage
local skillPage
local fruitPage
local entitiesPage
local trainingPage
local quickSpinPage
local autoSpinPage
local fruitBanner
local fruitNoticeLabel
local fruitTeleportButton
local fruitPageStatusLabel
local fruitDetailsLabel
local fruitStartStopButton
local fruitScanNowButton
local fruitPageTeleportButton
local statusLabel
local logLabel
local toggleButton
local skillStatusLabel
local skillKeyLabel
local delayValueLabel
local editDelayButton
local delayPad
local delayPadDisplay
local delayDraft = ""
local delayDraftFresh = false
local minimizeButton
local activePage = "collector"
local minimized = false
local skillStartButton
local skillStopButton
local letterButtons = {}
local collectorTab
local skillTab
local fruitTab
local entitiesTab
local trainingTab
local quickSpinTab
local autoSpinTab
local entityStatusLabel
local entitySearchBox
local entityRefreshButton
local entityScrollFrame
local entityListLayout
local entityEmptyLabel
local trainingStatusLabel
local trainingSearchBox
local trainingRefreshButton
local trainingScrollFrame
local trainingListLayout
local trainingEmptyLabel
local autoSpinStatusLabel
local autoSpinToggleButton
local autoSpinScanButton
local autoSpinDetailsLabel
local scanAutoSpinNow
local stopAutoSpin

local function log(message)
    table.insert(logLines, 1, os.date("%H:%M:%S") .. " | " .. tostring(message))
    while #logLines > 10 do table.remove(logLines) end
    print("[CHIKARA] " .. tostring(message))
    if logLabel and logLabel.Parent then
        logLabel.Text = table.concat(logLines, "\n")
    end
end

local function getRoot()
    local character = LocalPlayer.Character
    local humanoid = character and character:FindFirstChildOfClass("Humanoid")
    local root = character and character:FindFirstChild("HumanoidRootPart")
    if humanoid and humanoid.Health > 0 and root then return root end
    return nil
end

local function isCrateName(name)
    local n = tostring(name):lower():gsub("[^%w]", "")
    return n:find("chikaracrate", 1, true) ~= nil
        or n:find("chikarabox", 1, true) ~= nil
        or n:find("chikaracase", 1, true) ~= nil
end

local function getClickBox(object)
    if object:IsA("BasePart") and object.Name == "ClickBox" then return object end
    local part = object:FindFirstChild("ClickBox", true)
    return part and part:IsA("BasePart") and part or nil
end

local function getClickDetector(object)
    for _, item in ipairs(object:GetDescendants()) do
        if item:IsA("ClickDetector") then return item end
    end
    return nil
end

local function getInteractionPart(detector, fallbackBox)
    local parent = detector and detector.Parent
    if parent and parent:IsA("BasePart") then
        return parent
    end
    if parent and parent:IsA("Model") then
        if parent.PrimaryPart then return parent.PrimaryPart end
        local part = parent:FindFirstChildWhichIsA("BasePart", true)
        if part then return part end
    end
    return fallbackBox
end

local function scan()
    local root = getRoot()
    local results, seen = {}, {}
    for _, object in ipairs(Workspace:GetDescendants()) do
        if isCrateName(object.Name)
            and (object:IsA("Model") or object:IsA("BasePart"))
            and not seen[object] then
            local box = getClickBox(object)
            local detector = getClickDetector(object)
            local interactionPart = detector and getInteractionPart(detector, box)
            if box and detector and interactionPart then
                seen[object] = true
                table.insert(results, {
                    object = object,
                    box = box,
                    detector = detector,
                    interactionPart = interactionPart,
                    distance = root and (interactionPart.Position - root.Position).Magnitude or math.huge,
                })
            end
        end
    end
    table.sort(results, function(a, b) return a.distance < b.distance end)
    return results
end

local function exists(item)
    return item.object and item.object.Parent
        and item.box and item.box.Parent
        and item.detector and item.detector.Parent
        and item.interactionPart and item.interactionPart.Parent
end

local function getChikaraCounter()
    -- Only inspect replicated value objects. This is optional; crate removal remains
    -- the fallback success signal when the game does not expose a named counter.
    local ok, descendants = pcall(function()
        return LocalPlayer:GetDescendants()
    end)
    if not ok or not descendants then return nil end

    for _, item in ipairs(descendants) do
        local name = tostring(item.Name):lower()
        if name:find("chikara", 1, true)
            and (item:IsA("IntValue") or item:IsA("NumberValue")) then
            local value = tonumber(item.Value)
            if value then return value end
        end
    end
    return nil
end

local function collect(item)
    if type(fireclickdetector) ~= "function" then
        log("Cannot collect: executor fireclickdetector is unavailable.")
        return false
    end

    local root = getRoot()
    if not root or not exists(item) then return false end

    local last = attempted[item.object]
    if last and os.clock() - last < 8 then return false end
    attempted[item.object] = os.clock()

    local part = item.interactionPart
    local detector = item.detector
    local beforeChikara = getChikaraCounter()
    local maxDistance = 32
    pcall(function()
        maxDistance = tonumber(detector.MaxActivationDistance) or 32
    end)

    -- Stand close to the actual ClickDetector parent, not merely the named ClickBox.
    -- Keep the root-to-target distance within the detector's configured activation range.
    local height = math.max(0.6, math.min(2.5, part.Size.Y * 0.5 + 1.1))
    if maxDistance > 0 then
        height = math.min(height, math.max(0.4, maxDistance * 0.5))
    end
    local targetPosition = part.Position + Vector3.new(0, height, 0)
    local targetCFrame = CFrame.lookAt(targetPosition, part.Position)

    local ok, err = pcall(function()
        root.AssemblyLinearVelocity = Vector3.zero
        root.AssemblyAngularVelocity = Vector3.zero
        root.CFrame = targetCFrame
    end)
    if not ok then
        log("Teleport failed: " .. tostring(err))
        return false
    end

    task.wait(CONFIG.ArrivalDelay)
    if not exists(item) then
        log("Collected: " .. item.object.Name .. " (crate removed on arrival)")
        return true
    end

    local actualDistance = (root.Position - part.Position).Magnitude
    log(string.format(
        "At %s | detector distance %.1f / range %.1f",
        item.object.Name,
        actualDistance,
        maxDistance
    ))

    for attempt = 1, CONFIG.ClickAttempts do
        if not exists(item) then
            log("Collected: " .. item.object.Name .. " (crate removed)")
            return true
        end

        local clickOK, clickError
        if attempt == 1 then
            -- Supply the measured character-to-detector distance explicitly.
            clickOK, clickError = pcall(function()
                fireclickdetector(detector, actualDistance)
            end)
        else
            clickOK, clickError = pcall(function()
                fireclickdetector(detector)
            end)
        end

        if not clickOK then
            log("ClickDetector failed: " .. tostring(clickError))
            return false
        end

        task.wait(CONFIG.VerifyDelay)
        if not exists(item) then
            log("Collected: " .. item.object.Name .. " (crate removed)")
            return true
        end

        local afterChikara = getChikaraCounter()
        if beforeChikara ~= nil and afterChikara ~= nil and afterChikara > beforeChikara then
            log(string.format(
                "Collected: %s (Chikara increased: %s -> %s)",
                item.object.Name,
                tostring(beforeChikara),
                tostring(afterChikara)
            ))
            return true
        end

        if attempt < CONFIG.ClickAttempts then
            log("Click sent but not confirmed; retrying " .. item.object.Name .. ".")
            task.wait(CONFIG.ClickRetryDelay)
        end
    end

    log(string.format(
        "Not confirmed: %s remains. Check whether this crate uses a different interaction or whether the server accepted the click.",
        item.object.Name
    ))
    return false
end

-- ============ FRUIT SCANNER ============
-- Known layout from the existing OG AFS panel: Workspace.FruitSpawners contains
-- live fruit Models/BaseParts. If that folder has no live candidate, fall back to
-- Workspace descendants whose names contain "fruit".

local function compactFruitName(name)
    return tostring(name or ""):lower():gsub("[^%w]", "")
end

local function isFruitName(name)
    return compactFruitName(name):find("fruit", 1, true) ~= nil
end

local function isFruitSpawnerMarker(name)
    local n = compactFruitName(name)
    return n == "fruitspawners"
        or n:find("spawner", 1, true) ~= nil
        or n:find("spawnpoint", 1, true) ~= nil
        or n:find("spawnlocation", 1, true) ~= nil
end

local function getFruitRoot(object)
    if not object then return nil end
    if object:IsA("BasePart") then return object end

    for _, partName in ipairs({"ClickBox", "Handle", "TouchPart", "Hitbox", "HumanoidRootPart", "Root"}) do
        local part = object:FindFirstChild(partName, true)
        if part and part:IsA("BasePart") then return part end
    end

    if object:IsA("Model") and object.PrimaryPart and object.PrimaryPart:IsA("BasePart") then
        return object.PrimaryPart
    end

    for _, descendant in ipairs(object:GetDescendants()) do
        if descendant:IsA("BasePart") then return descendant end
    end
    return nil
end

local function getFruitCandidates()
    local results, seen = {}, {}
    local playerRoot = getRoot()
    local folder = Workspace:FindFirstChild("FruitSpawners")

    local function addCandidate(object, source, forceFolderChild)
        if not object or seen[object] or object == LocalPlayer.Character then return end
        if not (object:IsA("Model") or object:IsA("BasePart")) then return end
        if isFruitSpawnerMarker(object.Name) then return end
        if not forceFolderChild and not isFruitName(object.Name) then return end

        local fruitRoot = getFruitRoot(object)
        if not (fruitRoot and fruitRoot.Parent) then return end

        seen[object] = true
        local distance = playerRoot and (fruitRoot.Position - playerRoot.Position).Magnitude or math.huge
        table.insert(results, {
            object = object,
            root = fruitRoot,
            distance = distance,
            source = source or "Workspace fruit-name scan",
        })
    end

    if folder then
        for _, child in ipairs(folder:GetChildren()) do
            addCandidate(child, "Workspace.FruitSpawners", true)
            if child:IsA("Folder") then
                for _, nested in ipairs(child:GetChildren()) do
                    addCandidate(nested, "Workspace.FruitSpawners." .. child.Name, true)
                end
            end
        end
    end

    -- Avoid a full Workspace scan every cycle when the known fruit folder is populated.
    if #results == 0 then
        for _, object in ipairs(Workspace:GetDescendants()) do
            if isFruitName(object.Name) then
                if object:IsA("Model") or object:IsA("BasePart") then
                    addCandidate(object, "Workspace fruit-name fallback", false)
                else
                    local parentModel = object:FindFirstAncestorWhichIsA("Model")
                    if parentModel then
                        addCandidate(parentModel, "Workspace fruit-name fallback", false)
                    end
                end
            end
        end
    end

    table.sort(results, function(a, b)
        return a.distance < b.distance
    end)
    return results, folder
end

local function updateFruitUI()
    local target = fruitTarget
    local count = #fruitCandidatesCache
    local hasTarget = target ~= nil and target.object and target.object.Parent
        and target.root and target.root.Parent

    if fruitNoticeLabel then
        if hasTarget then
            fruitNoticeLabel.Text = string.format(
                "FRUIT FOUND: %s | %d total | %.0f studs",
                tostring(target.object.Name):sub(1, 24), count, target.distance
            )
            fruitNoticeLabel.TextColor3 = Color3.fromRGB(145, 235, 175)
        else
            fruitNoticeLabel.Text = fruitRunning
                and "FRUIT SCANNER ACTIVE | Searching the map..."
                or "FRUIT SCANNER PAUSED | No fruit detected"
            fruitNoticeLabel.TextColor3 = Color3.fromRGB(185, 195, 210)
        end
    end

    local function setTeleportButton(button)
        if not button then return end
        button.Active = hasTarget and true or false
        button.AutoButtonColor = hasTarget and true or false
        button.BackgroundColor3 = hasTarget
            and Color3.fromRGB(45, 125, 85)
            or Color3.fromRGB(65, 70, 80)
    end
    setTeleportButton(fruitTeleportButton)
    setTeleportButton(fruitPageTeleportButton)

    if fruitPageStatusLabel then
        fruitPageStatusLabel.Text = string.format(
            "Scanner: %s | Scan interval: %.1fs | Fruits found: %d",
            fruitRunning and "ACTIVE" or "STOPPED",
            CONFIG.FruitScanInterval,
            count
        )
    end
    if fruitStartStopButton then
        fruitStartStopButton.Text = fruitRunning and "STOP SCANNER" or "START SCANNER"
        fruitStartStopButton.BackgroundColor3 = fruitRunning
            and Color3.fromRGB(130, 65, 65)
            or Color3.fromRGB(45, 125, 85)
    end

    if fruitDetailsLabel then
        if count == 0 then
            fruitDetailsLabel.Text = "No fruit currently detected. The scanner checks FruitSpawners first, then searches fruit-named Workspace objects if needed."
        else
            local lines = {string.format("DETECTED FRUITS: %d", count)}
            for index = 1, math.min(count, 7) do
                local item = fruitCandidatesCache[index]
                table.insert(lines, string.format(
                    "%d. %s  |  %s studs",
                    index,
                    tostring(item.object.Name):sub(1, 34),
                    item.distance == math.huge and "?" or string.format("%.0f", item.distance)
                ))
            end
            fruitDetailsLabel.Text = table.concat(lines, "\n")
        end
    end
end

local function refreshFruitScan()
    local candidates = getFruitCandidates()
    fruitCandidatesCache = candidates
    fruitTarget = candidates[1]
    updateFruitUI()

    local targetObject = fruitTarget and fruitTarget.object or nil
    if targetObject ~= fruitLastNotifiedObject or #candidates ~= fruitLastNotifiedCount then
        if targetObject then
            log(string.format(
                "FRUIT DETECTED: %s | %d fruit(s) visible | nearest %.0f studs",
                targetObject.Name, #candidates, fruitTarget.distance
            ))
        elseif fruitLastNotifiedObject ~= nil or fruitLastNotifiedCount > 0 then
            log("Fruit scanner: no fruit currently detected.")
        end
        fruitLastNotifiedObject = targetObject
        fruitLastNotifiedCount = #candidates
    end
    return candidates
end

local function teleportToNearestFruit()
    local candidates = getFruitCandidates()
    fruitCandidatesCache = candidates
    fruitTarget = candidates[1]
    updateFruitUI()

    local candidate = fruitTarget
    local playerRoot = getRoot()
    local fruitRoot = candidate and candidate.root
    if not (playerRoot and fruitRoot and fruitRoot.Parent and candidate.object and candidate.object.Parent) then
        log("Fruit teleport unavailable: no live fruit or character root was found.")
        return false
    end

    local targetPosition = fruitRoot.Position + Vector3.new(0, CONFIG.FruitTeleportHeight, 0)
    local ok, err = pcall(function()
        playerRoot.AssemblyLinearVelocity = Vector3.zero
        playerRoot.AssemblyAngularVelocity = Vector3.zero
        playerRoot.CFrame = CFrame.lookAt(targetPosition, fruitRoot.Position)
    end)
    if not ok then
        log("Fruit teleport failed: " .. tostring(err))
        return false
    end

    log(string.format(
        "FRUIT TELEPORT: %s | source=%s | position=(%.1f, %.1f, %.1f) | previous distance=%.0f studs",
        candidate.object.Name,
        candidate.source,
        fruitRoot.Position.X,
        fruitRoot.Position.Y,
        fruitRoot.Position.Z,
        candidate.distance
    ))
    return true
end

local function scanFruitsNow()
    local ok, result = pcall(refreshFruitScan)
    if not ok then
        log("Fruit scan error: " .. tostring(result))
        return 0
    end
    local count = #result
    log(string.format("Manual fruit scan complete: %d fruit candidate(s).", count))
    return count
end

local function stopFruitScanner()
    local wasRunning = fruitRunning
    fruitRunning = false
    fruitGeneration += 1
    updateFruitUI()
    if wasRunning then log("Fruit scanner stopped.") end
end

local function startFruitScanner()
    if fruitRunning then return end
    fruitRunning = true
    fruitGeneration += 1
    local myGeneration = fruitGeneration
    updateFruitUI()
    log("Fruit scanner started. Checking the map every " .. tostring(CONFIG.FruitScanInterval) .. " seconds.")

    task.spawn(function()
        while fruitRunning and fruitGeneration == myGeneration do
            local ok, err = pcall(refreshFruitScan)
            if not ok then log("Fruit scan error: " .. tostring(err)) end
            task.wait(CONFIG.FruitScanInterval)
        end
    end)
end

-- ============ ENTITY SCANNER / TELEPORTER ============
-- Only scans known live-entity containers. It deliberately excludes spawn markers,
-- player characters, static map parts, and the MobsSpawner marker folder.

local function getEntityRoot(entity)
    if not entity then return nil end
    if entity:IsA("BasePart") then return entity end

    for _, partName in ipairs({"HumanoidRootPart", "Root", "Torso", "UpperTorso", "LowerTorso", "Head"}) do
        local part = entity:FindFirstChild(partName, true)
        if part and part:IsA("BasePart") then return part end
    end

    if entity:IsA("Model") and entity.PrimaryPart and entity.PrimaryPart:IsA("BasePart") then
        return entity.PrimaryPart
    end

    for _, descendant in ipairs(entity:GetDescendants()) do
        if descendant:IsA("BasePart") then return descendant end
    end
    return nil
end

local function getEntityKindFromPath(path, fallback)
    local lower = tostring(path or ""):lower()
    if lower:find("spawnedmobs", 1, true) or lower:find("bossarena", 1, true) then
        return "MOB"
    elseif lower:find("dummies", 1, true) then
        return "DUMMY"
    elseif lower:find("shops", 1, true) then
        return "SHOP NPC"
    elseif lower:find("npcs", 1, true) then
        return "NPC"
    end
    return fallback or "ENTITY"
end

local function scanEntities()
    local results, seen = {}, {}
    local playerRoot = getRoot()
    local playerCharacters = {}
    for _, player in ipairs(Players:GetPlayers()) do
        if player.Character then playerCharacters[player.Character] = true end
    end

    local function addEntity(model, kind)
        if not model or seen[model] or model == LocalPlayer.Character or playerCharacters[model] then return end
        if not (model:IsA("Model") or model:IsA("BasePart")) then return end
        local humanoid = model:IsA("Model") and model:FindFirstChildOfClass("Humanoid") or nil
        if humanoid and humanoid.Health <= 0 then return end

        local root = getEntityRoot(model)
        if not (root and root.Parent) then return end

        seen[model] = true
        local distance = playerRoot and (root.Position - playerRoot.Position).Magnitude or math.huge
        local path = ""
        pcall(function() path = model:GetFullName() end)
        results[#results + 1] = {
            model = model,
            root = root,
            name = tostring(model.Name),
            kind = kind or getEntityKindFromPath(path),
            path = path,
            distance = distance,
        }
    end

    local function scanHumanoids(container, kind)
        if not container then return end
        for _, descendant in ipairs(container:GetDescendants()) do
            if descendant:IsA("Humanoid") then
                local model = descendant.Parent
                if not (model and model:IsA("Model")) then
                    model = descendant:FindFirstAncestorWhichIsA("Model")
                end
                if model then addEntity(model, kind) end
            end
        end
    end

    local function scanInteractableNPCs(container, kind)
        if not container then return end
        for _, descendant in ipairs(container:GetDescendants()) do
            if descendant:IsA("ProximityPrompt") or descendant:IsA("ClickDetector") then
                local model = descendant:FindFirstAncestorWhichIsA("Model")
                if model then addEntity(model, kind) end
            end
        end
    end

    local npcFolder = Workspace:FindFirstChild("NPCs")
    local shopsFolder = Workspace:FindFirstChild("Shops")
    local dummyFolder = Workspace:FindFirstChild("Dummies")
    local scriptable = Workspace:FindFirstChild("Scriptable")
    local spawnedMobs = scriptable and scriptable:FindFirstChild("SpawnedMobs")
    local bossArena = Workspace:FindFirstChild("BossArena")

    scanHumanoids(npcFolder, "NPC")
    scanInteractableNPCs(npcFolder, "NPC")
    scanHumanoids(shopsFolder, "SHOP NPC")
    scanInteractableNPCs(shopsFolder, "SHOP NPC")
    scanHumanoids(dummyFolder, "DUMMY")
    scanHumanoids(spawnedMobs, "MOB")
    scanHumanoids(bossArena, "BOSS")

    -- Some spawned mob variants may be represented by a Model without a Humanoid.
    -- Include only direct live children with a BasePart root, never the marker parts
    -- under Workspace.Scriptable.MobsSpawner.
    if spawnedMobs then
        for _, child in ipairs(spawnedMobs:GetChildren()) do
            if child:IsA("Model") and not child:FindFirstChildWhichIsA("Humanoid", true) then
                addEntity(child, "MOB")
            end
        end
    end

    table.sort(results, function(a, b)
        local an, bn = a.name:lower(), b.name:lower()
        if an == bn then return a.path:lower() < b.path:lower() end
        return an < bn
    end)
    return results
end

local function sameEntityRoster(oldList, newList)
    if #oldList ~= #newList then return false end
    for index = 1, #oldList do
        if oldList[index].model ~= newList[index].model
            or oldList[index].name ~= newList[index].name
            or oldList[index].kind ~= newList[index].kind then
            return false
        end
    end
    return true
end

local function teleportToEntity(candidate)
    if not candidate or not candidate.model or not candidate.model.Parent then
        log("Entity teleport unavailable: that entity is no longer present. Refresh the list.")
        return false
    end

    local characterRoot = getRoot()
    local entityRoot = getEntityRoot(candidate.model)
    if not (characterRoot and entityRoot and entityRoot.Parent) then
        log("Entity teleport failed: character or entity root is unavailable.")
        return false
    end

    local targetPosition = entityRoot.Position + Vector3.new(0, CONFIG.EntityTeleportHeight, 0)
    local ok, err = pcall(function()
        characterRoot.AssemblyLinearVelocity = Vector3.zero
        characterRoot.AssemblyAngularVelocity = Vector3.zero
        characterRoot.CFrame = CFrame.lookAt(targetPosition, entityRoot.Position)
    end)
    if not ok then
        log("Entity teleport failed: " .. tostring(err))
        return false
    end

    log(string.format(
        "ENTITY TELEPORT: %s [%s] | position=(%.1f, %.1f, %.1f)",
        candidate.name, candidate.kind,
        entityRoot.Position.X, entityRoot.Position.Y, entityRoot.Position.Z
    ))
    return true
end

local function renderEntityList()
    if not entityScrollFrame or not entityScrollFrame.Parent then return end

    for _, button in ipairs(entityListButtons) do
        if button and button.Parent then button:Destroy() end
    end
    table.clear(entityListButtons)

    local query = entitySearchBox and entitySearchBox.Text:lower() or ""
    local shown = 0
    for _, candidate in ipairs(entityCandidatesCache) do
        local searchable = (candidate.name .. " " .. candidate.kind .. " " .. candidate.path):lower()
        if query == "" or searchable:find(query, 1, true) then
            shown += 1
            local button = Instance.new("TextButton")            button.Name = "Entity_" .. tostring(shown)
            button.Size = UDim2.new(1, -8, 0, 29)
            button.BackgroundColor3 = shown % 2 == 0
                and Color3.fromRGB(37, 44, 55)
                or Color3.fromRGB(43, 50, 62)
            button.BorderSizePixel = 0
            button.TextColor3 = Color3.fromRGB(235, 240, 248)
            button.Font = Enum.Font.Gotham
            button.TextSize = 10
            button.TextXAlignment = Enum.TextXAlignment.Left
            button.TextTruncate = Enum.TextTruncate.AtEnd
            button.Text = string.format("  %s   [%s]", candidate.name, candidate.kind)
            button.LayoutOrder = shown
            button.Parent = entityScrollFrame
            Instance.new("UICorner", button).CornerRadius = UDim.new(0, 4)
            button.MouseButton1Click:Connect(function()
                teleportToEntity(candidate)
            end)
            table.insert(entityListButtons, button)
        end
    end

    if entityEmptyLabel then
        entityEmptyLabel.Visible = shown == 0
        entityEmptyLabel.Text = #entityCandidatesCache == 0
            and "No client-visible entities found. Press REFRESH or check StreamingEnabled."
            or "No entities match your search."
    end
    if entityStatusLabel then
        entityStatusLabel.Text = string.format(
            "Entities: %d visible | Showing: %d | Alphabetical | Auto-refresh: %ds",
            #entityCandidatesCache, shown, CONFIG.EntityScanInterval
        )
    end
    if entityListLayout then
        entityScrollFrame.CanvasSize = UDim2.fromOffset(0, entityListLayout.AbsoluteContentSize.Y + 8)
    end
end

local function refreshEntitiesNow()
    local ok, results = pcall(scanEntities)
    if not ok then
        log("Entity scan error: " .. tostring(results))
        if entityStatusLabel then entityStatusLabel.Text = "Entity scan error. See log." end
        return 0
    end

    local changed = not sameEntityRoster(entityCandidatesCache, results)
    local firstScan = entityLastScanAt == 0
    entityCandidatesCache = results
    entityLastScanAt = os.clock()
    if changed or firstScan then
        renderEntityList()
    elseif entityStatusLabel then
        local query = entitySearchBox and entitySearchBox.Text:lower() or ""
        local shown = 0
        for _, candidate in ipairs(entityCandidatesCache) do
            local searchable = (candidate.name .. " " .. candidate.kind .. " " .. candidate.path):lower()
            if query == "" or searchable:find(query, 1, true) then shown += 1 end
        end
        entityStatusLabel.Text = string.format(
            "Entities: %d visible | Showing: %d | Alphabetical | Auto-refresh: %ds",
            #entityCandidatesCache, shown, CONFIG.EntityScanInterval
        )
    end
    return #results
end

-- ============ END ENTITY SCANNER / TELEPORTER ============


-- ============ VERIFIED TRAINING PAD TELEPORTER ============
-- Reuses the original OG AFS panel's proven lookup:
-- Workspace.MouseIgnore direct children named Strength, Durability, or Chakra.
-- Each pad has Requires, Multiply, and AreaName ValueBase children.
-- This feature only repositions the local character. It does not Auto Train.

local TRAINING_STATS = {"Strength", "Durability", "Chakra"}

local function readTrainingValue(pad, childName)
    local valueObject = pad and pad:FindFirstChild(childName)
    if not valueObject then return nil end
    local ok, value = pcall(function() return valueObject.Value end)
    if ok and (type(value) == "number" or type(value) == "string") then
        return value
    end
    return nil
end

local function formatTrainingValue(value)
    local numberValue = tonumber(value)
    if not numberValue then return "?" end
    local absValue = math.abs(numberValue)
    if absValue >= 1e12 then return string.format("%.2fT", numberValue / 1e12) end
    if absValue >= 1e9 then return string.format("%.2fB", numberValue / 1e9) end
    if absValue >= 1e6 then return string.format("%.2fM", numberValue / 1e6) end
    if absValue >= 1e3 then return string.format("%.2fK", numberValue / 1e3) end
    return tostring(math.floor(numberValue * 100 + 0.5) / 100)
end

local function scanTrainingAreas()
    local results = {}
    local counts = {Strength = 0, Durability = 0, Chakra = 0}
    local mouseIgnore = Workspace:FindFirstChild("MouseIgnore")
    if not mouseIgnore then return results, counts end

    local directChildren = mouseIgnore:GetChildren()
    for _, statName in ipairs(TRAINING_STATS) do
        local statPads = {}
        for _, item in ipairs(directChildren) do
            if item:IsA("BasePart") and item.Name == statName then
                local areaValue = readTrainingValue(item, "AreaName")
                local requirement = tonumber(readTrainingValue(item, "Requires"))
                local multiplier = tonumber(readTrainingValue(item, "Multiply"))
                table.insert(statPads, {
                    stat = statName,
                    pad = item,
                    name = tostring(areaValue or item.Name),
                    area = tostring(areaValue or item.Name),
                    requirement = requirement,
                    multiplier = multiplier,
                })
            end
        end

        table.sort(statPads, function(a, b)
            local aReq = a.requirement or math.huge
            local bReq = b.requirement or math.huge
            if aReq ~= bReq then return aReq < bReq end
            return (a.multiplier or 0) > (b.multiplier or 0)
        end)

        counts[statName] = #statPads
        for _, candidate in ipairs(statPads) do
            table.insert(results, candidate)
        end
    end

    return results, counts
end

local function renderTrainingList()
    if not trainingScrollFrame or not trainingScrollFrame.Parent then return end

    for _, button in ipairs(trainingListButtons) do
        if button and button.Parent then button:Destroy() end
    end
    table.clear(trainingListButtons)

    local query = trainingSearchBox and trainingSearchBox.Text:lower() or ""
    local shown = 0
    local counts = {Strength = 0, Durability = 0, Chakra = 0}

    for _, candidate in ipairs(trainingCandidatesCache) do
        counts[candidate.stat] = (counts[candidate.stat] or 0) + 1
        local searchable = string.format(
            "%s %s %s %s %s",
            tostring(candidate.stat),
            tostring(candidate.area),
            formatTrainingValue(candidate.requirement),
            formatTrainingValue(candidate.multiplier),
            tostring(candidate.pad and candidate.pad:GetFullName() or "")
        ):lower()

        if query == "" or searchable:find(query, 1, true) then
            shown += 1
            local button = Instance.new("TextButton")
            button.Name = "TrainingPad_" .. tostring(shown)
            button.Size = UDim2.new(1, -8, 0, 32)
            button.BackgroundColor3 = shown % 2 == 0
                and Color3.fromRGB(37, 44, 55)
                or Color3.fromRGB(43, 50, 62)
            button.BorderSizePixel = 0
            button.TextColor3 = Color3.fromRGB(235, 240, 248)
            button.Font = Enum.Font.Gotham
            button.TextSize = 9
            button.TextXAlignment = Enum.TextXAlignment.Left
            button.TextTruncate = Enum.TextTruncate.AtEnd
            button.Text = string.format(
                "  %s | %s  [REQ %s | x%s]  [TP]",
                tostring(candidate.stat),
                tostring(candidate.area),
                formatTrainingValue(candidate.requirement),
                formatTrainingValue(candidate.multiplier)
            )
            button.LayoutOrder = shown
            button.Parent = trainingScrollFrame
            Instance.new("UICorner", button).CornerRadius = UDim.new(0, 4)

            button.MouseButton1Click:Connect(function()
                log("TRAIN ROW CLICKED: " .. tostring(candidate.stat) .. " / " .. tostring(candidate.area))
                teleportToTrainingArea(candidate)
            end)
            table.insert(trainingListButtons, button)
        end
    end

    if trainingEmptyLabel then
        trainingEmptyLabel.Visible = shown == 0
        if #trainingCandidatesCache == 0 then
            trainingEmptyLabel.Text = "No Strength, Durability, or Chakra pads found in Workspace.MouseIgnore. Press SCAN after the map loads."
        else
            trainingEmptyLabel.Text = "No training pads match your search."
        end
    end

    if trainingStatusLabel then
        trainingStatusLabel.Text = string.format(
            "Pads S:%d | D:%d | C:%d | Showing %d/%d",
            counts.Strength or 0,
            counts.Durability or 0,
            counts.Chakra or 0,
            shown,
            #trainingCandidatesCache
        )
    end

    if trainingListLayout then
        trainingScrollFrame.CanvasSize = UDim2.fromOffset(0, trainingListLayout.AbsoluteContentSize.Y + 8)
    end
end

local function teleportToTrainingArea(candidate)
    -- Exact movement method from OG AFS Panel V102.
    local character = LocalPlayer.Character
    local root = character and character:FindFirstChild("HumanoidRootPart")
    local pad = candidate and candidate.pad

    if not root then
        log("TRAIN TP FAILED: HumanoidRootPart missing.")
        return false
    end
    if not pad or not pad:IsA("BasePart") or not pad.Parent then
        log("TRAIN TP FAILED: selected pad missing. Press SCAN.")
        return false
    end

    local destination = pad.Position + Vector3.new(0, 2.5, 0)
    local ok, err = pcall(function()
        root.Anchored = false
        root.CFrame = CFrame.new(destination)
    end)
    if not ok then
        log("TRAIN TP FAILED: " .. tostring(err))
        return false
    end

    log(string.format(
        "TRAIN TP: %s [%s x%s] @(%d,%d,%d)",
        tostring(candidate.area),
        formatTrainingValue(candidate.requirement),
        formatTrainingValue(candidate.multiplier),
        math.floor(pad.Position.X),
        math.floor(pad.Position.Y),
        math.floor(pad.Position.Z)
    ))
    return true
end

local function refreshTrainingNow()
    local ok, results, counts = pcall(scanTrainingAreas)
    if not ok then
        log("Training pad scan error: " .. tostring(results))
        if trainingStatusLabel then trainingStatusLabel.Text = "Training pad scan error. See Logs." end
        return 0
    end

    trainingCandidatesCache = results
    trainingLastScanAt = os.clock()
    renderTrainingList()

    log(string.format(
        "TRAIN PAD SCAN: %d total | Strength=%d | Durability=%d | Chakra=%d",
        #results,
        counts.Strength or 0,
        counts.Durability or 0,
        counts.Chakra or 0
    ))
    return #results
end

-- ============ END VERIFIED TRAINING PAD TELEPORTER ============


local function getSelectedKeys()
    local keys = {}
    for code = string.byte("A"), string.byte("Z") do
        local letter = string.char(code)
        if selectedKeys[letter] then
            table.insert(keys, letter)
        end
    end
    return keys
end

local function updateUI()
    if statusLabel then
        statusLabel.Text = running and "Collector: ACTIVE" or "Collector: STOPPED"
    end
    if toggleButton then
        toggleButton.Text = running and "PAUSE COLLECTOR" or "START COLLECTOR"
    end
    local keys = getSelectedKeys()
    if skillStatusLabel then
        skillStatusLabel.Text = skillRunning
            and string.format("Auto Skill: ACTIVE | %d key(s) | %.2fs interval", #keys, skillDelay)
            or "Auto Skill: STOPPED"
    end
    if skillKeyLabel then
        skillKeyLabel.Text = #keys > 0
            and ("Selected keys: " .. table.concat(keys, ", "))
            or "Selected keys: none"
    end
    if skillStartButton then skillStartButton.Text = "START AUTO SKILL" end
end

local function stopCollector()
    local wasRunning = running
    running = false
    generation += 1
    updateUI()
    if wasRunning then log("Collector stopped.") end
end

local function startCollector()
    if running then return end
    if type(fireclickdetector) ~= "function" then
        log("Cannot start collector: fireclickdetector is unavailable.")
        return
    end
    if not getRoot() then
        log("Cannot start collector: character is not alive.")
        return
    end

    running = true
    generation += 1
    local myGeneration = generation
    updateUI()
    log("Collector started. Scanning visible Chikara crates.")

    task.spawn(function()
        while running and generation == myGeneration do
            if not getRoot() then
                log("Waiting for character respawn...")
                task.wait(1)
            else
                local crates = scan()
                if #crates == 0 then
                    log("No visible crates found. Rescanning.")
                    task.wait(CONFIG.ScanInterval)
                else
                    log("Found " .. #crates .. " visible crate(s).")
                    for _, item in ipairs(crates) do
                        if not running or generation ~= myGeneration then break end
                        if exists(item) then collect(item) end
                    end
                    task.wait(CONFIG.ScanInterval)
                end
            end
        end
    end)
end

local function releaseActiveKey()
    if activeKeyCode ~= nil then
        if type(keyrelease) == "function" then
            pcall(keyrelease, activeKeyCode)
        end
        activeKeyCode = nil
    end
end

local function tapLetter(letter)
    local keyCode = string.byte(letter)

    if type(keypress) == "function" and type(keyrelease) == "function" then
        local ok, err = pcall(keypress, keyCode)
        if not ok then return false, err end
        activeKeyCode = keyCode
        task.wait(CONFIG.SkillPressDuration)
        pcall(keyrelease, keyCode)
        activeKeyCode = nil
        return true
    end

    if type(keytap) == "function" then
        local ok, err = pcall(keytap, keyCode)
        if not ok then return false, err end
        return true
    end

    return false, "No supported key input function. Need keypress + keyrelease, or keytap."
end

local function stopAutoSkill()
    local wasRunning = skillRunning
    skillRunning = false
    skillGeneration += 1
    releaseActiveKey()
    updateUI()
    if wasRunning then log("Auto Skill stopped.") end
end

local function startAutoSkill()
    if skillRunning then return end
    local keys = getSelectedKeys()
    if #keys == 0 then
        log("Auto Skill not started: select at least one letter key.")
        return
    end

    local hasPair = type(keypress) == "function" and type(keyrelease) == "function"
    local hasTap = type(keytap) == "function"
    if not hasPair and not hasTap then
        log("Auto Skill unavailable: executor has no keypress/keyrelease or keytap API.")
        if skillStatusLabel then skillStatusLabel.Text = "Auto Skill: executor input API missing" end
        return
    end

    skillRunning = true
    skillGeneration += 1
    local myGeneration = skillGeneration
    updateUI()
    log(string.format(
        "Auto Skill started: %s | %.2fs between key presses.",
        table.concat(keys, ", "),
        skillDelay
    ))

    task.spawn(function()
        while skillRunning and skillGeneration == myGeneration do
            local cycleKeys = getSelectedKeys()
            if #cycleKeys == 0 then
                log("Auto Skill stopped: no letter keys remain selected.")
                stopAutoSkill()
                break
            end

            for _, letter in ipairs(cycleKeys) do
                if not skillRunning or skillGeneration ~= myGeneration then break end
                if selectedKeys[letter] then
                    local ok, err = tapLetter(letter)
                    if not ok then
                        log("Auto Skill key press failed: " .. tostring(err))
                        stopAutoSkill()
                        break
                    end
                    local waitTime = skillDelay
                    local startedAt = os.clock()
                    while skillRunning and skillGeneration == myGeneration
                        and os.clock() - startedAt < waitTime do
                        task.wait(math.min(0.05, waitTime - (os.clock() - startedAt)))
                    end
                end
            end
        end
    end)
end

local function toggleSelectedKey(letter)
    if selectedKeys[letter] then
        selectedKeys[letter] = nil
    else
        selectedKeys[letter] = true
    end
    if letterButtons[letter] and letterButtons[letter].Parent then
        letterButtons[letter].BackgroundColor3 = selectedKeys[letter]
            and Color3.fromRGB(45, 125, 185)
            or Color3.fromRGB(43, 49, 60)
    end
    updateUI()
    log(string.format(
        "Key %s %s. Selected: %s",
        letter,
        selectedKeys[letter] and "enabled" or "disabled",
        #getSelectedKeys() > 0 and table.concat(getSelectedKeys(), ", ") or "none"
    ))
end

local function refreshDelayPad()
    if delayPadDisplay then
        delayPadDisplay.Text = delayDraft ~= "" and delayDraft or "0"
    end
end

local function openDelayPad()
    delayDraft = string.format("%.2f", skillDelay)
    delayDraftFresh = true
    refreshDelayPad()
    if delayPad then delayPad.Visible = true end
end

local function enterDelayCharacter(character)
    if delayDraftFresh then
        delayDraft = character == "." and "0." or character
        delayDraftFresh = false
    else
        if character == "." and delayDraft:find(".", 1, true) then return end
        if #delayDraft >= 6 then return end
        if character == "." and delayDraft == "" then
            delayDraft = "0."
        else
            delayDraft = delayDraft .. character
        end
    end
    refreshDelayPad()
end

local function backspaceDelay()
    if delayDraftFresh then
        delayDraft = ""
        delayDraftFresh = false
    else
        delayDraft = delayDraft:sub(1, math.max(0, #delayDraft - 1))
    end
    refreshDelayPad()
end

local function applyDelayDraft()
    local raw = tostring(delayDraft):gsub(",", "."):match("^%s*(.-)%s*$")
    local parsed = tonumber(raw)
    if not parsed or parsed ~= parsed or parsed == math.huge or parsed == -math.huge then
        log("Invalid delay. Use the on-screen number pad to enter a value, then press APPLY.")
        return
    end
    skillDelay = math.max(CONFIG.MinSkillDelay, math.min(CONFIG.MaxSkillDelay, parsed))
    delayDraft = string.format("%.2f", skillDelay)
    delayDraftFresh = true
    if delayPad then delayPad.Visible = false end
    updateUI()
    if delayValueLabel then
        delayValueLabel.Text = string.format("Current delay: %.2f seconds", skillDelay)
    end
    log(string.format("Auto Skill delay applied: %.2f seconds between presses.", skillDelay))
end

local function setMinimized(value)
    minimized = value
    if frame then
        frame.Size = minimized and UDim2.fromOffset(420, 40) or UDim2.fromOffset(420, 450)
    end
    if collectorTab then collectorTab.Visible = not minimized end
    if skillTab then skillTab.Visible = not minimized end
    if fruitTab then fruitTab.Visible = not minimized end
    if entitiesTab then entitiesTab.Visible = not minimized end
    if trainingTab then trainingTab.Visible = not minimized end
    if quickSpinTab then quickSpinTab.Visible = not minimized end
    if autoSpinTab then autoSpinTab.Visible = not minimized end
    if fruitBanner then fruitBanner.Visible = not minimized end
    if collectorPage then collectorPage.Visible = not minimized and activePage == "collector" end
    if skillPage then skillPage.Visible = not minimized and activePage == "skill" end
    if fruitPage then fruitPage.Visible = not minimized and activePage == "fruit" end
    if entitiesPage then entitiesPage.Visible = not minimized and activePage == "entities" end
    if trainingPage then trainingPage.Visible = not minimized and activePage == "training" end
    if quickSpinPage then quickSpinPage.Visible = not minimized and activePage == "quickspin" end
    if autoSpinPage then autoSpinPage.Visible = not minimized and activePage == "autospin" end
    if delayPad then delayPad.Visible = false end
    if minimizeButton then minimizeButton.Text = minimized and "+" or "_" end
end

-- Remove older collector versions from CoreGui/PlayerGui to prevent stacked panels.
local playerGui
pcall(function() playerGui = LocalPlayer:WaitForChild("PlayerGui") end)
pcall(function()
    local containers = {game:GetService("CoreGui"), playerGui}
    for _, container in ipairs(containers) do
        if container then
            for _, child in ipairs(container:GetChildren()) do
                if child:IsA("ScreenGui")
                    and child.Name:match("^OGAFSChikaraCollectorV%d+$") then
                    child:Destroy()
                end
            end
        end
    end
end)
local parent
pcall(function() parent = game:GetService("CoreGui") end)

gui = Instance.new("ScreenGui")
gui.Name = "OGAFSChikaraCollectorV13"
gui.ResetOnSpawn = false
gui.DisplayOrder = 100000
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
gui.Parent = parent or playerGui

frame = Instance.new("Frame")
frame.Size = UDim2.fromOffset(420, 450)
frame.Position = UDim2.new(0, 20, 0.5, -225)
frame.AnchorPoint = Vector2.new(0, 0)
frame.BackgroundColor3 = Color3.fromRGB(25, 28, 35)
frame.BorderSizePixel = 0
frame.Parent = gui
Instance.new("UICorner", frame).CornerRadius = UDim.new(0, 8)

-- UIScale keeps the existing, carefully laid-out desktop interface intact while
-- fitting the complete panel inside phone/tablet viewports. Touch targets scale
-- with the panel and the expanded panel is centered on compact screens.
local panelScale = Instance.new("UIScale")
panelScale.Scale = 1
panelScale.Parent = frame

local function updateResponsivePanel()
    local camera = Workspace.CurrentCamera
    if not camera then return end
    local viewport = camera.ViewportSize
    local compactTouch = UserInputService.TouchEnabled and viewport.X < 760
    if compactTouch then
        local widthScale = math.max(0.58, (viewport.X - 18) / 420)
        local heightScale = math.max(0.58, (viewport.Y - 36) / 450)
        panelScale.Scale = math.min(0.96, widthScale, heightScale)
        frame.AnchorPoint = Vector2.new(0.5, 0.5)
        frame.Position = UDim2.fromScale(0.5, 0.5)
    else
        panelScale.Scale = 1
        frame.AnchorPoint = Vector2.new(0, 0)
        frame.Position = UDim2.new(0, 20, 0.5, -225)
    end
end

local function bindViewportScale()
    local camera = Workspace.CurrentCamera
    if camera then
        camera:GetPropertyChangedSignal("ViewportSize"):Connect(updateResponsivePanel)
    end
    updateResponsivePanel()
end
bindViewportScale()
Workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(bindViewportScale)

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, -52, 0, 30)
title.Position = UDim2.fromOffset(8, 5)
title.BackgroundTransparency = 1
title.Text = "OG AFS | CHIKARA COLLECTOR V13"
title.TextColor3 = Color3.fromRGB(240, 240, 245)
title.Font = Enum.Font.GothamBold
title.TextSize = 12
title.TextXAlignment = Enum.TextXAlignment.Left
title.Parent = frame
title.Active = true

minimizeButton = Instance.new("TextButton")
minimizeButton.Size = UDim2.fromOffset(30, 25)
minimizeButton.Position = UDim2.new(1, -38, 0, 6)
minimizeButton.BackgroundColor3 = Color3.fromRGB(65, 72, 86)
minimizeButton.TextColor3 = Color3.new(1, 1, 1)
minimizeButton.Font = Enum.Font.GothamBold
minimizeButton.TextSize = 16
minimizeButton.Text = "_"
minimizeButton.Parent = frame
Instance.new("UICorner", minimizeButton).CornerRadius = UDim.new(0, 5)
minimizeButton.MouseButton1Click:Connect(function()
    setMinimized(not minimized)
end)

-- Drag the panel by its title area. Supports mouse and touch input.
local dragging = false
local dragInput = nil
local dragStart = nil
local startPosition = nil

title.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Touch then
        dragging = true
        dragStart = input.Position
        startPosition = frame.Position
        input.Changed:Connect(function()
            if input.UserInputState == Enum.UserInputState.End then dragging = false end
        end)
    end
end)
title.InputChanged:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseMovement
        or input.UserInputType == Enum.UserInputType.Touch then
        dragInput = input
    end
end)
UserInputService.InputChanged:Connect(function(input)
    if dragging and input == dragInput and dragStart and startPosition then
        local delta = input.Position - dragStart
        frame.Position = UDim2.new(
            startPosition.X.Scale, startPosition.X.Offset + delta.X,
            startPosition.Y.Scale, startPosition.Y.Offset + delta.Y
        )
    end
end)

collectorTab = Instance.new("TextButton")
collectorTab.Size = UDim2.fromOffset(54, 28)
collectorTab.Position = UDim2.fromOffset(8, 36)
collectorTab.BackgroundColor3 = Color3.fromRGB(45, 105, 170)
collectorTab.TextColor3 = Color3.new(1, 1, 1)
collectorTab.Font = Enum.Font.GothamBold
collectorTab.TextSize = 11
collectorTab.Text = "CRATES"
collectorTab.Parent = frame
Instance.new("UICorner", collectorTab).CornerRadius = UDim.new(0, 5)

skillTab = Instance.new("TextButton")
skillTab.Size = UDim2.fromOffset(54, 28)
skillTab.Position = UDim2.fromOffset(66, 36)
skillTab.BackgroundColor3 = Color3.fromRGB(43, 49, 60)
skillTab.TextColor3 = Color3.new(1, 1, 1)
skillTab.Font = Enum.Font.GothamBold
skillTab.TextSize = 11
skillTab.Text = "SKILLS"
skillTab.Parent = frame
Instance.new("UICorner", skillTab).CornerRadius = UDim.new(0, 5)

collectorPage = Instance.new("Frame")
collectorPage.Size = UDim2.new(1, -16, 1, -110)
collectorPage.Position = UDim2.fromOffset(8, 100)
collectorPage.BackgroundTransparency = 1
collectorPage.Parent = frame

skillPage = Instance.new("Frame")
skillPage.Size = collectorPage.Size
skillPage.Position = collectorPage.Position
skillPage.BackgroundTransparency = 1
skillPage.Visible = false
skillPage.Parent = frame

fruitPage = Instance.new("Frame")
fruitPage.Size = collectorPage.Size
fruitPage.Position = collectorPage.Position
fruitPage.BackgroundTransparency = 1
fruitPage.Visible = false
fruitPage.Parent = frame

fruitTab = Instance.new("TextButton")
fruitTab.Size = UDim2.fromOffset(54, 28)
fruitTab.Position = UDim2.fromOffset(124, 36)
fruitTab.BackgroundColor3 = Color3.fromRGB(43, 49, 60)
fruitTab.TextColor3 = Color3.new(1, 1, 1)
fruitTab.Font = Enum.Font.GothamBold
fruitTab.TextSize = 11
fruitTab.Text = "FRUITS"
fruitTab.Parent = frame
Instance.new("UICorner", fruitTab).CornerRadius = UDim.new(0, 5)

entitiesTab = Instance.new("TextButton")
entitiesTab.Size = UDim2.fromOffset(54, 28)
entitiesTab.Position = UDim2.fromOffset(182, 36)
entitiesTab.BackgroundColor3 = Color3.fromRGB(43, 49, 60)
entitiesTab.TextColor3 = Color3.new(1, 1, 1)
entitiesTab.Font = Enum.Font.GothamBold
entitiesTab.TextSize = 10
entitiesTab.Text = "ENTITIES"
entitiesTab.Parent = frame
Instance.new("UICorner", entitiesTab).CornerRadius = UDim.new(0, 5)

quickSpinTab = Instance.new("TextButton")
quickSpinTab.Name = "QuickSpinTab"
quickSpinTab.Size = UDim2.fromOffset(54, 28)
quickSpinTab.Position = UDim2.fromOffset(240, 36)
quickSpinTab.BackgroundColor3 = Color3.fromRGB(43, 49, 60)
quickSpinTab.TextColor3 = Color3.new(1, 1, 1)
quickSpinTab.Font = Enum.Font.GothamBold
quickSpinTab.TextSize = 8
quickSpinTab.Text = "QUICK SPIN"
quickSpinTab.Parent = frame
Instance.new("UICorner", quickSpinTab).CornerRadius = UDim.new(0, 5)

trainingTab = Instance.new("TextButton")
trainingTab.Name = "TrainingAreasTab"
trainingTab.Size = UDim2.fromOffset(54, 28)
trainingTab.Position = UDim2.fromOffset(298, 36)
trainingTab.BackgroundColor3 = Color3.fromRGB(43, 49, 60)
trainingTab.TextColor3 = Color3.new(1, 1, 1)
trainingTab.Font = Enum.Font.GothamBold
trainingTab.TextSize = 9
trainingTab.Text = "TRAIN"
trainingTab.Parent = frame
Instance.new("UICorner", trainingTab).CornerRadius = UDim.new(0, 5)

entitiesPage = Instance.new("Frame")
entitiesPage.Size = collectorPage.Size
entitiesPage.Position = collectorPage.Position
entitiesPage.BackgroundTransparency = 1
entitiesPage.Visible = false
entitiesPage.Parent = frame

quickSpinPage = Instance.new("Frame")
quickSpinPage.Name = "QuickSpinPage"
quickSpinPage.Size = collectorPage.Size
quickSpinPage.Position = collectorPage.Position
quickSpinPage.BackgroundTransparency = 1
quickSpinPage.Visible = false
quickSpinPage.Parent = frame

trainingPage = Instance.new("Frame")
trainingPage.Name = "TrainingAreasPage"
trainingPage.Size = collectorPage.Size
trainingPage.Position = collectorPage.Position
trainingPage.BackgroundTransparency = 1
trainingPage.Visible = false
trainingPage.Parent = frame

autoSpinTab = Instance.new("TextButton")
autoSpinTab.Name = "AutoSpinTab"
autoSpinTab.Size = UDim2.fromOffset(54, 28)
autoSpinTab.Position = UDim2.fromOffset(356, 36)
autoSpinTab.BackgroundColor3 = Color3.fromRGB(43, 49, 60)
autoSpinTab.TextColor3 = Color3.new(1, 1, 1)
autoSpinTab.Font = Enum.Font.GothamBold
autoSpinTab.TextSize = 8
autoSpinTab.Text = "A.SPIN"
autoSpinTab.Parent = frame
Instance.new("UICorner", autoSpinTab).CornerRadius = UDim.new(0, 5)

autoSpinPage = Instance.new("Frame")
autoSpinPage.Name = "AutoSpinPage"
autoSpinPage.Size = collectorPage.Size
autoSpinPage.Position = collectorPage.Position
autoSpinPage.BackgroundTransparency = 1
autoSpinPage.Visible = false
autoSpinPage.Parent = frame

-- Persistent fruit notice stays visible above every tab.
fruitBanner = Instance.new("Frame")
fruitBanner.Name = "FruitDetectionBanner"
fruitBanner.Size = UDim2.new(1, -16, 0, 27)
fruitBanner.Position = UDim2.fromOffset(8, 68)
fruitBanner.BackgroundColor3 = Color3.fromRGB(15, 22, 25)
fruitBanner.BorderSizePixel = 0
fruitBanner.Parent = frame
Instance.new("UICorner", fruitBanner).CornerRadius = UDim.new(0, 5)

fruitNoticeLabel = Instance.new("TextLabel")
fruitNoticeLabel.Size = UDim2.new(1, -104, 1, 0)
fruitNoticeLabel.Position = UDim2.fromOffset(8, 0)
fruitNoticeLabel.BackgroundTransparency = 1
fruitNoticeLabel.Text = "FRUIT SCANNER ACTIVE | Searching the map..."
fruitNoticeLabel.TextColor3 = Color3.fromRGB(185, 195, 210)
fruitNoticeLabel.Font = Enum.Font.GothamBold
fruitNoticeLabel.TextSize = 9
fruitNoticeLabel.TextXAlignment = Enum.TextXAlignment.Left
fruitNoticeLabel.TextTruncate = Enum.TextTruncate.AtEnd
fruitNoticeLabel.Parent = fruitBanner

fruitTeleportButton = Instance.new("TextButton")
fruitTeleportButton.Size = UDim2.fromOffset(88, 21)
fruitTeleportButton.Position = UDim2.new(1, -96, 0, 3)
fruitTeleportButton.BackgroundColor3 = Color3.fromRGB(65, 70, 80)
fruitTeleportButton.TextColor3 = Color3.new(1, 1, 1)
fruitTeleportButton.Font = Enum.Font.GothamBold
fruitTeleportButton.TextSize = 9
fruitTeleportButton.Text = "TP TO FRUIT"
fruitTeleportButton.Parent = fruitBanner
Instance.new("UICorner", fruitTeleportButton).CornerRadius = UDim.new(0, 4)
fruitTeleportButton.MouseButton1Click:Connect(teleportToNearestFruit)

local function setActivePage(pageName)
    activePage = pageName
    collectorPage.Visible = not minimized and pageName == "collector"
    skillPage.Visible = not minimized and pageName == "skill"
    fruitPage.Visible = not minimized and pageName == "fruit"
    entitiesPage.Visible = not minimized and pageName == "entities"
    quickSpinPage.Visible = not minimized and pageName == "quickspin"
    autoSpinPage.Visible = not minimized and pageName == "autospin"
    trainingPage.Visible = not minimized and pageName == "training"

    collectorTab.BackgroundColor3 = pageName == "collector"
        and Color3.fromRGB(45, 105, 170) or Color3.fromRGB(43, 49, 60)
    skillTab.BackgroundColor3 = pageName == "skill"
        and Color3.fromRGB(45, 105, 170) or Color3.fromRGB(43, 49, 60)
    fruitTab.BackgroundColor3 = pageName == "fruit"
        and Color3.fromRGB(45, 105, 170) or Color3.fromRGB(43, 49, 60)
    entitiesTab.BackgroundColor3 = pageName == "entities"
        and Color3.fromRGB(45, 105, 170) or Color3.fromRGB(43, 49, 60)
    quickSpinTab.BackgroundColor3 = pageName == "quickspin"
        and Color3.fromRGB(45, 105, 170) or Color3.fromRGB(43, 49, 60)
    trainingTab.BackgroundColor3 = pageName == "training"
        and Color3.fromRGB(45, 105, 170) or Color3.fromRGB(43, 49, 60)
    autoSpinTab.BackgroundColor3 = pageName == "autospin"
        and Color3.fromRGB(45, 105, 170) or Color3.fromRGB(43, 49, 60)

    if pageName == "entities" then
        refreshEntitiesNow()
    elseif pageName == "training" then
        refreshTrainingNow()
    elseif pageName == "autospin" then
        if scanAutoSpinNow then scanAutoSpinNow() end
    end
end

collectorTab.MouseButton1Click:Connect(function() setActivePage("collector") end)
skillTab.MouseButton1Click:Connect(function() setActivePage("skill") end)
fruitTab.MouseButton1Click:Connect(function() setActivePage("fruit") end)
entitiesTab.MouseButton1Click:Connect(function() setActivePage("entities") end)
quickSpinTab.MouseButton1Click:Connect(function() setActivePage("quickspin") end)
trainingTab.MouseButton1Click:Connect(function() setActivePage("training") end)
autoSpinTab.MouseButton1Click:Connect(function() setActivePage("autospin") end)

-- Fruit Scanner tab controls.
fruitPageStatusLabel = Instance.new("TextLabel")
fruitPageStatusLabel.Size = UDim2.new(1, -16, 0, 22)
fruitPageStatusLabel.Position = UDim2.fromOffset(8, 5)
fruitPageStatusLabel.BackgroundTransparency = 1
fruitPageStatusLabel.TextColor3 = Color3.fromRGB(175, 195, 215)
fruitPageStatusLabel.Font = Enum.Font.Gotham
fruitPageStatusLabel.TextSize = 10
fruitPageStatusLabel.TextXAlignment = Enum.TextXAlignment.Left
fruitPageStatusLabel.Parent = fruitPage

fruitStartStopButton = Instance.new("TextButton")
fruitStartStopButton.Size = UDim2.new(0.5, -12, 0, 32)
fruitStartStopButton.Position = UDim2.fromOffset(8, 34)
fruitStartStopButton.BackgroundColor3 = Color3.fromRGB(130, 65, 65)
fruitStartStopButton.TextColor3 = Color3.new(1, 1, 1)
fruitStartStopButton.Font = Enum.Font.GothamBold
fruitStartStopButton.TextSize = 10
fruitStartStopButton.Text = "STOP SCANNER"
fruitStartStopButton.Parent = fruitPage
Instance.new("UICorner", fruitStartStopButton).CornerRadius = UDim.new(0, 5)
fruitStartStopButton.MouseButton1Click:Connect(function()
    if fruitRunning then stopFruitScanner() else startFruitScanner() end
end)

fruitScanNowButton = Instance.new("TextButton")
fruitScanNowButton.Size = UDim2.new(0.5, -12, 0, 32)
fruitScanNowButton.Position = UDim2.new(0.5, 4, 0, 34)
fruitScanNowButton.BackgroundColor3 = Color3.fromRGB(45, 105, 170)
fruitScanNowButton.TextColor3 = Color3.new(1, 1, 1)
fruitScanNowButton.Font = Enum.Font.GothamBold
fruitScanNowButton.TextSize = 10
fruitScanNowButton.Text = "SCAN NOW"
fruitScanNowButton.Parent = fruitPage
Instance.new("UICorner", fruitScanNowButton).CornerRadius = UDim.new(0, 5)
fruitScanNowButton.MouseButton1Click:Connect(scanFruitsNow)

fruitPageTeleportButton = Instance.new("TextButton")
fruitPageTeleportButton.Size = UDim2.new(1, -16, 0, 32)
fruitPageTeleportButton.Position = UDim2.fromOffset(8, 72)
fruitPageTeleportButton.BackgroundColor3 = Color3.fromRGB(65, 70, 80)
fruitPageTeleportButton.TextColor3 = Color3.new(1, 1, 1)
fruitPageTeleportButton.Font = Enum.Font.GothamBold
fruitPageTeleportButton.TextSize = 10
fruitPageTeleportButton.Text = "TELEPORT TO NEAREST FRUIT"
fruitPageTeleportButton.Parent = fruitPage
Instance.new("UICorner", fruitPageTeleportButton).CornerRadius = UDim.new(0, 5)
fruitPageTeleportButton.MouseButton1Click:Connect(teleportToNearestFruit)

fruitDetailsLabel = Instance.new("TextLabel")
fruitDetailsLabel.Size = UDim2.new(1, -16, 0, 178)
fruitDetailsLabel.Position = UDim2.fromOffset(8, 112)
fruitDetailsLabel.BackgroundColor3 = Color3.fromRGB(15, 17, 22)
fruitDetailsLabel.TextColor3 = Color3.fromRGB(205, 215, 225)
fruitDetailsLabel.Font = Enum.Font.Code
fruitDetailsLabel.TextSize = 10
fruitDetailsLabel.TextXAlignment = Enum.TextXAlignment.Left
fruitDetailsLabel.TextYAlignment = Enum.TextYAlignment.Top
fruitDetailsLabel.TextWrapped = true
fruitDetailsLabel.Text = "Waiting for first scan..."
fruitDetailsLabel.Parent = fruitPage
Instance.new("UICorner", fruitDetailsLabel).CornerRadius = UDim.new(0, 5)

local fruitNote = Instance.new("TextLabel")
fruitNote.Size = UDim2.new(1, -16, 0, 28)
fruitNote.Position = UDim2.fromOffset(8, 296)
fruitNote.BackgroundTransparency = 1
fruitNote.Text = "Scanner only detects fruit objects. Teleport does not fire pickup interactions."
fruitNote.TextColor3 = Color3.fromRGB(145, 155, 170)
fruitNote.Font = Enum.Font.Gotham
fruitNote.TextSize = 9
fruitNote.TextXAlignment = Enum.TextXAlignment.Left
fruitNote.TextWrapped = true
fruitNote.Parent = fruitPage

-- Entities tab: alphabetical, searchable, and vertically scrollable.
entityStatusLabel = Instance.new("TextLabel")
entityStatusLabel.Size = UDim2.new(1, -16, 0, 22)
entityStatusLabel.Position = UDim2.fromOffset(8, 3)
entityStatusLabel.BackgroundTransparency = 1
entityStatusLabel.Text = "Entities: waiting for scan..."
entityStatusLabel.TextColor3 = Color3.fromRGB(175, 195, 215)
entityStatusLabel.Font = Enum.Font.Gotham
entityStatusLabel.TextSize = 9
entityStatusLabel.TextXAlignment = Enum.TextXAlignment.Left
entityStatusLabel.Parent = entitiesPage

entitySearchBox = Instance.new("TextBox")
entitySearchBox.Size = UDim2.new(1, -112, 0, 30)
entitySearchBox.Position = UDim2.fromOffset(8, 29)
entitySearchBox.BackgroundColor3 = Color3.fromRGB(15, 17, 22)
entitySearchBox.BorderSizePixel = 0
entitySearchBox.TextColor3 = Color3.fromRGB(240, 240, 245)
entitySearchBox.PlaceholderColor3 = Color3.fromRGB(130, 140, 155)
entitySearchBox.PlaceholderText = "Search NPCs, mobs, bosses..."
entitySearchBox.ClearTextOnFocus = false
entitySearchBox.Font = Enum.Font.Gotham
entitySearchBox.TextSize = 10
entitySearchBox.TextXAlignment = Enum.TextXAlignment.Left
entitySearchBox.Text = ""
entitySearchBox.Parent = entitiesPage
Instance.new("UICorner", entitySearchBox).CornerRadius = UDim.new(0, 5)
entitySearchBox:GetPropertyChangedSignal("Text"):Connect(renderEntityList)

entityRefreshButton = Instance.new("TextButton")
entityRefreshButton.Size = UDim2.fromOffset(96, 30)
entityRefreshButton.Position = UDim2.new(1, -104, 0, 29)
entityRefreshButton.BackgroundColor3 = Color3.fromRGB(45, 105, 170)
entityRefreshButton.TextColor3 = Color3.new(1, 1, 1)
entityRefreshButton.Font = Enum.Font.GothamBold
entityRefreshButton.TextSize = 9
entityRefreshButton.Text = "REFRESH"
entityRefreshButton.Parent = entitiesPage
Instance.new("UICorner", entityRefreshButton).CornerRadius = UDim.new(0, 5)
entityRefreshButton.MouseButton1Click:Connect(function()
    local count = refreshEntitiesNow()
    log(string.format("Entity list refreshed: %d live client-visible entity/entities.", count))
end)

entityScrollFrame = Instance.new("ScrollingFrame")
entityScrollFrame.Name = "EntityList"
entityScrollFrame.Size = UDim2.new(1, -16, 1, -103)
entityScrollFrame.Position = UDim2.fromOffset(8, 66)entityScrollFrame.BackgroundColor3 = Color3.fromRGB(15, 17, 22)
entityScrollFrame.BorderSizePixel = 0
entityScrollFrame.ScrollBarThickness = 6
entityScrollFrame.ScrollBarImageColor3 = Color3.fromRGB(90, 105, 125)
entityScrollFrame.CanvasSize = UDim2.fromOffset(0, 0)
entityScrollFrame.AutomaticCanvasSize = Enum.AutomaticSize.Y
entityScrollFrame.ScrollingDirection = Enum.ScrollingDirection.Y
entityScrollFrame.Parent = entitiesPage
Instance.new("UICorner", entityScrollFrame).CornerRadius = UDim.new(0, 5)

entityListLayout = Instance.new("UIListLayout")
entityListLayout.Padding = UDim.new(0, 4)
entityListLayout.SortOrder = Enum.SortOrder.LayoutOrder
entityListLayout.Parent = entityScrollFrame
entityListLayout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
    if entityScrollFrame and entityScrollFrame.Parent and entityListLayout then
        entityScrollFrame.CanvasSize = UDim2.fromOffset(0, entityListLayout.AbsoluteContentSize.Y + 8)
    end
end)

entityEmptyLabel = Instance.new("TextLabel")
entityEmptyLabel.Size = UDim2.new(1, -16, 0, 42)
entityEmptyLabel.Position = UDim2.fromOffset(8, 8)
entityEmptyLabel.BackgroundTransparency = 1
entityEmptyLabel.Text = "No client-visible entities found. Press REFRESH or check StreamingEnabled."
entityEmptyLabel.TextColor3 = Color3.fromRGB(145, 155, 170)
entityEmptyLabel.Font = Enum.Font.Gotham
entityEmptyLabel.TextSize = 10
entityEmptyLabel.TextWrapped = true
entityEmptyLabel.Visible = true
entityEmptyLabel.Parent = entityScrollFrame

-- ============ TRAINING AREAS TAB ============
trainingStatusLabel = Instance.new("TextLabel")
trainingStatusLabel.Size = UDim2.new(1, -16, 0, 22)
trainingStatusLabel.Position = UDim2.fromOffset(8, 3)
trainingStatusLabel.BackgroundTransparency = 1
trainingStatusLabel.Text = "Training areas: waiting for scan..."
trainingStatusLabel.TextColor3 = Color3.fromRGB(175, 195, 215)
trainingStatusLabel.Font = Enum.Font.Gotham
trainingStatusLabel.TextSize = 9
trainingStatusLabel.TextXAlignment = Enum.TextXAlignment.Left
trainingStatusLabel.Parent = trainingPage

trainingSearchBox = Instance.new("TextBox")
trainingSearchBox.Size = UDim2.new(1, -112, 0, 30)
trainingSearchBox.Position = UDim2.fromOffset(8, 29)
trainingSearchBox.BackgroundColor3 = Color3.fromRGB(15, 17, 22)
trainingSearchBox.BorderSizePixel = 0
trainingSearchBox.TextColor3 = Color3.fromRGB(240, 240, 245)
trainingSearchBox.PlaceholderColor3 = Color3.fromRGB(130, 140, 155)
trainingSearchBox.PlaceholderText = "Search training areas..."
trainingSearchBox.ClearTextOnFocus = false
trainingSearchBox.Font = Enum.Font.Gotham
trainingSearchBox.TextSize = 10
trainingSearchBox.TextXAlignment = Enum.TextXAlignment.Left
trainingSearchBox.Text = ""
trainingSearchBox.Parent = trainingPage
Instance.new("UICorner", trainingSearchBox).CornerRadius = UDim.new(0, 5)
trainingSearchBox:GetPropertyChangedSignal("Text"):Connect(renderTrainingList)

trainingRefreshButton = Instance.new("TextButton")
trainingRefreshButton.Size = UDim2.fromOffset(96, 30)
trainingRefreshButton.Position = UDim2.new(1, -104, 0, 29)
trainingRefreshButton.BackgroundColor3 = Color3.fromRGB(45, 105, 170)
trainingRefreshButton.TextColor3 = Color3.new(1, 1, 1)
trainingRefreshButton.Font = Enum.Font.GothamBold
trainingRefreshButton.TextSize = 9
trainingRefreshButton.Text = "SCAN"
trainingRefreshButton.Parent = trainingPage
Instance.new("UICorner", trainingRefreshButton).CornerRadius = UDim.new(0, 5)
trainingRefreshButton.MouseButton1Click:Connect(function()
    local count = refreshTrainingNow()
    log(string.format("Training area list refreshed: %d destination(s).", count))
end)

trainingScrollFrame = Instance.new("ScrollingFrame")
trainingScrollFrame.Name = "TrainingAreaList"
trainingScrollFrame.Size = UDim2.new(1, -16, 1, -130)
trainingScrollFrame.Position = UDim2.fromOffset(8, 66)
trainingScrollFrame.BackgroundColor3 = Color3.fromRGB(15, 17, 22)
trainingScrollFrame.BorderSizePixel = 0
trainingScrollFrame.ScrollBarThickness = 6
trainingScrollFrame.ScrollBarImageColor3 = Color3.fromRGB(90, 105, 125)
trainingScrollFrame.CanvasSize = UDim2.fromOffset(0, 0)
trainingScrollFrame.AutomaticCanvasSize = Enum.AutomaticSize.Y
trainingScrollFrame.ScrollingDirection = Enum.ScrollingDirection.Y
trainingScrollFrame.Parent = trainingPage
Instance.new("UICorner", trainingScrollFrame).CornerRadius = UDim.new(0, 5)

trainingListLayout = Instance.new("UIListLayout")
trainingListLayout.Padding = UDim.new(0, 4)
trainingListLayout.SortOrder = Enum.SortOrder.LayoutOrder
trainingListLayout.Parent = trainingScrollFrame
trainingListLayout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
    if trainingScrollFrame and trainingScrollFrame.Parent and trainingListLayout then
        trainingScrollFrame.CanvasSize = UDim2.fromOffset(0, trainingListLayout.AbsoluteContentSize.Y + 8)
    end
end)

trainingEmptyLabel = Instance.new("TextLabel")
trainingEmptyLabel.Size = UDim2.new(1, -16, 0, 46)
trainingEmptyLabel.Position = UDim2.fromOffset(8, 8)
trainingEmptyLabel.BackgroundTransparency = 1
trainingEmptyLabel.Text = "No training areas detected yet. Press SCAN."
trainingEmptyLabel.TextColor3 = Color3.fromRGB(145, 155, 170)
trainingEmptyLabel.Font = Enum.Font.Gotham
trainingEmptyLabel.TextSize = 10
trainingEmptyLabel.TextWrapped = true
trainingEmptyLabel.Visible = true
trainingEmptyLabel.Parent = trainingScrollFrame

local trainingNote = Instance.new("TextLabel")
trainingNote.Size = UDim2.new(1, -16, 0, 26)
trainingNote.Position = UDim2.fromOffset(8, 296)
trainingNote.BackgroundTransparency = 1
trainingNote.Text = "Strength / Durability / Chakra only. Every streamed tier is listed. TP does not start training."
trainingNote.TextColor3 = Color3.fromRGB(145, 155, 170)
trainingNote.Font = Enum.Font.Gotham
trainingNote.TextSize = 9
trainingNote.TextXAlignment = Enum.TextXAlignment.Left
trainingNote.TextWrapped = true
trainingNote.Parent = trainingPage

-- ============ QUICK SPIN ==========
-- Speeds up only local TweenService animations and AnimationTracks under
-- recognizable Sayan/Saiyan Pod, champion, summon, spin, or roll UI/objects.
-- Server remotes, roll requests, currency, odds, and server cooldowns are untouched.

local quickSpinStatusLabel, quickSpinToggleButton, quickSpinDetailsLabel
local quickSpinOptions, quickSpinSpeedButtons

local quickSpinEnabled = false
local quickSpinMultiplier = 10
local quickSpinInstant = false
local quickSpinHookStatus = "NOT INSTALLED"
local quickSpinOriginalTrackSpeeds = setmetatable({}, {__mode = "k"})
local quickSpinTargetAnimators = {}
local quickSpinAnimatorSeen = setmetatable({}, {__mode = "k"})

local function quickSpinHasToken(name)
    local lower = tostring(name or ""):lower()
    return lower:find("sayan", 1, true) ~= nil
        or lower:find("saiyan", 1, true) ~= nil
        or lower:find("pod", 1, true) ~= nil
        or lower:find("champion", 1, true) ~= nil
        or lower:find("summon", 1, true) ~= nil
        or lower:find("spin", 1, true) ~= nil
        or lower:find("roll", 1, true) ~= nil
end

local function quickSpinHasRelevantAncestor(instance)
    local current = instance
    local depth = 0
    while current and depth < 12 do
        if quickSpinHasToken(current.Name) then return true end
        current = current.Parent
        depth += 1
    end
    return false
end

-- The diagnostic confirmed this exact reward popup hierarchy:
-- PlayerGui.Main.ObtainGranted.Champions
local function quickSpinGetChampionRewardRoot()
    if not playerGui then return nil end
    local main = playerGui:FindFirstChild("Main")
    local obtainGranted = main and main:FindFirstChild("ObtainGranted")
    return obtainGranted and obtainGranted:FindFirstChild("Champions") or nil
end

local function quickSpinIsTarget(instance)
    if typeof(instance) ~= "Instance" then return false end

    -- Exact match for the reward popup observed in the diagnostic logs.
    local rewardRoot = quickSpinGetChampionRewardRoot()
    if rewardRoot then
        if instance == rewardRoot then return true end
        local isRewardDescendant = false
        pcall(function() isRewardDescendant = instance:IsDescendantOf(rewardRoot) end)
        if isRewardDescendant then return true end
    end

    -- Preserve support for the Pod viewport and other named summon UI objects.
    local inPlayerGui, inWorkspace = false, false
    pcall(function() inPlayerGui = instance:IsDescendantOf(playerGui) end)
    pcall(function() inWorkspace = instance:IsDescendantOf(Workspace) end)
    return (inPlayerGui or inWorkspace) and quickSpinHasRelevantAncestor(instance)
end

-- Preserve hook state if the whole V8 script is re-executed.
local quickSpinShared = _G
pcall(function()
    if type(getgenv) == "function" then quickSpinShared = getgenv() end
end)
local quickSpinHookState = quickSpinShared.__OGAFSQuickSpinHookState
if type(quickSpinHookState) ~= "table" then
    quickSpinHookState = {
        installed = false,
        active = false,
        multiplier = quickSpinMultiplier,
        instant = quickSpinInstant,
        guiMethodsInstalled = false,
        guiMethodCount = 0,
        interceptedTweens = 0,
        interceptedGuiTweens = 0,
    }
    quickSpinShared.__OGAFSQuickSpinHookState = quickSpinHookState
end
quickSpinHookState.active = false
quickSpinHookState.multiplier = quickSpinMultiplier
quickSpinHookState.instant = quickSpinInstant
quickSpinHookState.matchesTarget = quickSpinIsTarget
if quickSpinHookState.guiMethodsInstalled == nil then quickSpinHookState.guiMethodsInstalled = false end
if quickSpinHookState.guiMethodCount == nil then quickSpinHookState.guiMethodCount = 0 end
if quickSpinHookState.interceptedTweens == nil then quickSpinHookState.interceptedTweens = 0 end
if quickSpinHookState.interceptedGuiTweens == nil then quickSpinHookState.interceptedGuiTweens = 0 end

local function installQuickSpinTweenHook()
    if quickSpinHookState.installed then
        quickSpinHookStatus = "READY"
        return true
    end
    if type(hookfunction) ~= "function" or type(newcclosure) ~= "function" then
        quickSpinHookStatus = "UNAVAILABLE (executor hook API missing)"
        return false
    end

    local originalCreate
    local replacement = newcclosure(function(self, instance, tweenInfo, goals)
        if quickSpinHookState.active
            and self == TweenService
            and typeof(instance) == "Instance"
            and typeof(tweenInfo) == "TweenInfo"
            and type(quickSpinHookState.matchesTarget) == "function"
            and quickSpinHookState.matchesTarget(instance) then
            local divisor = math.max(1, tonumber(quickSpinHookState.multiplier) or 10)
            local newTime = quickSpinHookState.instant
                and 0.025
                or math.max(0.025, tweenInfo.Time / divisor)
            local newDelay = math.max(0, tweenInfo.DelayTime / divisor)
            local adjustedInfo = TweenInfo.new(
                newTime,
                tweenInfo.EasingStyle,
                tweenInfo.EasingDirection,
                tweenInfo.RepeatCount,
                tweenInfo.Reverses,
                newDelay
            )
            quickSpinHookState.interceptedTweens = (quickSpinHookState.interceptedTweens or 0) + 1
            return originalCreate(self, instance, adjustedInfo, goals)
        end
        return originalCreate(self, instance, tweenInfo, goals)
    end)

    local ok, result = pcall(function()
        originalCreate = hookfunction(TweenService.Create, replacement)
        return originalCreate
    end)
    if ok and type(result) == "function" then
        quickSpinHookState.installed = true
        quickSpinHookState.originalCreate = result
        quickSpinHookStatus = "READY"
        return true
    end
    quickSpinHookStatus = "FAILED TO INSTALL"
    log("Quick Spin TweenService hook failed: " .. tostring(result))
    return false
end

-- Some interfaces use GuiObject:TweenPosition/TweenSize instead of
-- TweenService:Create. Hook those APIs too, but only for the confirmed
-- Champions reward popup or the existing named Pod/summon targets.
local function installQuickSpinGuiTweenHooks()
    if quickSpinHookState.guiMethodsInstalled then
        return true
    end
    if type(hookfunction) ~= "function" or type(newcclosure) ~= "function" then
        return false
    end

    local probe = Instance.new("Frame")
    local hookedCount = 0

    local function adjustedDuration(self, duration)
        if quickSpinHookState.active
            and type(duration) == "number"
            and type(quickSpinHookState.matchesTarget) == "function"
            and quickSpinHookState.matchesTarget(self) then
            local divisor = math.max(1, tonumber(quickSpinHookState.multiplier) or 10)
            local newTime = quickSpinHookState.instant
                and 0.025
                or math.max(0.025, duration / divisor)
            quickSpinHookState.interceptedGuiTweens = (quickSpinHookState.interceptedGuiTweens or 0) + 1
            return newTime
        end
        return duration
    end

    local function tryHookTweenPosition()
        local method
        pcall(function() method = probe.TweenPosition end)
        if type(method) ~= "function" then return end
        local original
        local replacement = newcclosure(function(self, position, easingDirection, easingStyle, duration, override, callback)
            duration = adjustedDuration(self, duration)
            return original(self, position, easingDirection, easingStyle, duration, override, callback)
        end)
        local ok, result = pcall(function()
            original = hookfunction(method, replacement)
            return original
        end)
        if ok and type(result) == "function" then hookedCount += 1 end
    end

    local function tryHookTweenSize()
        local method
        pcall(function() method = probe.TweenSize end)
        if type(method) ~= "function" then return end
        local original
        local replacement = newcclosure(function(self, size, easingDirection, easingStyle, duration, override, callback)
            duration = adjustedDuration(self, duration)
            return original(self, size, easingDirection, easingStyle, duration, override, callback)
        end)
        local ok, result = pcall(function()
            original = hookfunction(method, replacement)
            return original
        end)
        if ok and type(result) == "function" then hookedCount += 1 end
    end

    local function tryHookTweenSizeAndPosition()
        local method
        pcall(function() method = probe.TweenSizeAndPosition end)
        if type(method) ~= "function" then return end
        local original
        local replacement = newcclosure(function(self, size, position, easingDirection, easingStyle, duration, override, callback)
            duration = adjustedDuration(self, duration)
            return original(self, size, position, easingDirection, easingStyle, duration, override, callback)
        end)
        local ok, result = pcall(function()
            original = hookfunction(method, replacement)
            return original
        end)
        if ok and type(result) == "function" then hookedCount += 1 end
    end

    tryHookTweenPosition()
    tryHookTweenSize()
    tryHookTweenSizeAndPosition()
    pcall(function() probe:Destroy() end)

    quickSpinHookState.guiMethodCount = hookedCount
    quickSpinHookState.guiMethodsInstalled = hookedCount > 0
    if hookedCount > 0 then
        log("Quick Spin hooked " .. tostring(hookedCount) .. " GuiObject tween method(s).")
    else
        log("Quick Spin could not hook legacy GuiObject tween methods on this executor.")
    end
    return hookedCount > 0
end

local function restoreQuickSpinTrackSpeeds()
    for track, originalSpeed in pairs(quickSpinOriginalTrackSpeeds) do
        pcall(function()
            if track then track:AdjustSpeed(originalSpeed) end
        end)
        quickSpinOriginalTrackSpeeds[track] = nil
    end
end

local function addQuickSpinAnimator(object)
    if object and object:IsA("Animator")
        and quickSpinHasRelevantAncestor(object)
        and not quickSpinAnimatorSeen[object] then
        quickSpinAnimatorSeen[object] = true
        table.insert(quickSpinTargetAnimators, object)
    end
end

local function scanQuickSpinTargets()
    local worldPods, guiRoots = {}, {}
    local worldPodSeen, guiSeen = {}, {}
    table.clear(quickSpinTargetAnimators)
    quickSpinAnimatorSeen = setmetatable({}, {__mode = "k"})

    for _, object in ipairs(Workspace:GetDescendants()) do
        if (object:IsA("Model") or object:IsA("BasePart"))
            and object.Name:lower():find("pod", 1, true)
            and (object:GetFullName():lower():find("sayan", 1, true)
                or object:GetFullName():lower():find("saiyan", 1, true)) then
            if not worldPodSeen[object] then
                worldPodSeen[object] = true
                table.insert(worldPods, object)
            end
        end
        if object:IsA("Animator") then addQuickSpinAnimator(object) end
    end

    for _, object in ipairs(playerGui:GetDescendants()) do
        if object:IsA("GuiObject") and quickSpinHasToken(object.Name) then
            local parentHasToken = false
            local ancestor = object.Parent
            local depth = 0
            while ancestor and ancestor ~= playerGui and depth < 12 do
                if quickSpinHasToken(ancestor.Name) then
                    parentHasToken = true
                    break
                end
                ancestor = ancestor.Parent
                depth += 1
            end
            if not parentHasToken and not guiSeen[object] then
                guiSeen[object] = true
                table.insert(guiRoots, object)
            end
        elseif object:IsA("Animator") then
            addQuickSpinAnimator(object)
        end
    end

    local rewardRoot = quickSpinGetChampionRewardRoot()
    local lines = {
        string.format("WORLD SAIYAN POD OBJECTS: %d", #worldPods),
        string.format("MATCHING GUI ROOTS: %d", #guiRoots),
        string.format("MATCHING ANIMATORS: %d", #quickSpinTargetAnimators),
        "CHAMPION REWARD UI: " .. (rewardRoot and "FOUND" or "NOT FOUND"),
        string.format("SHORTENED TWEEN CALLS: %d", tonumber(quickSpinHookState.interceptedTweens) or 0),
        string.format("SHORTENED GUI TWEEN CALLS: %d", tonumber(quickSpinHookState.interceptedGuiTweens) or 0),
        "",
    }
    if rewardRoot then
        local details = rewardRoot:FindFirstChild("Details")
        local counter = details and details:FindFirstChild("TextLabel")
        local award = details and details:FindFirstChild("Award")
        table.insert(lines, "REWARD COUNTER: " .. (counter and tostring(counter.Text) or "not present"))
        table.insert(lines, "LAST AWARD: " .. (award and tostring(award.Text) or "not present"))
    end
    for index = 1, math.min(#worldPods, 5) do
        local ok, path = pcall(function() return worldPods[index]:GetFullName() end)
        table.insert(lines, "POD: " .. (ok and path or worldPods[index].Name))
    end
    for index = 1, math.min(#guiRoots, 6) do
        local ok, path = pcall(function() return guiRoots[index]:GetFullName() end)
        table.insert(lines, "GUI: " .. (ok and path or guiRoots[index].Name))
    end
    if #worldPods == 0 and #guiRoots == 0 and #quickSpinTargetAnimators == 0 then
        table.insert(lines, "No named targets found in the current client view.")
        table.insert(lines, "Open a Sayan/Saiyan Pod menu, then scan again. Streaming may hide distant Pods.")
    end

    quickSpinDetailsLabel.Text = table.concat(lines, "\n")
    log(string.format(
        "Quick Spin scan: %d world Pod(s), %d GUI root(s), %d Animator(s).",
        #worldPods, #guiRoots, #quickSpinTargetAnimators
    ))
    return #worldPods, #guiRoots, #quickSpinTargetAnimators
end

local function updateQuickSpinUI()
    local modeText = quickSpinInstant and "0.03 SEC" or (tostring(quickSpinMultiplier) .. "X")
    local guiHookText = quickSpinHookState.guiMethodsInstalled
        and ("GUI:" .. tostring(quickSpinHookState.guiMethodCount))
        or "GUI:--"
    local rewardRoot = quickSpinGetChampionRewardRoot()
    quickSpinStatusLabel.Text = string.format(
        "Quick Spin: %s | %s | Tween:%s | %s | Reward UI:%s",
        quickSpinEnabled and "ON" or "OFF",
        modeText,
        quickSpinHookStatus,
        guiHookText,
        rewardRoot and "FOUND" or "WAIT"
    )
    quickSpinToggleButton.Text = quickSpinEnabled and "DISABLE QUICK SPIN" or "ENABLE QUICK SPIN"
    quickSpinToggleButton.BackgroundColor3 = quickSpinEnabled
        and Color3.fromRGB(130, 65, 65)
        or Color3.fromRGB(45, 125, 85)
    for index, option in ipairs(quickSpinOptions) do
        local selected = quickSpinMultiplier == option.multiplier
            and quickSpinInstant == option.instant
        quickSpinSpeedButtons[index].BackgroundColor3 = selected
            and Color3.fromRGB(45, 105, 170)
            or Color3.fromRGB(43, 49, 60)
    end
end

quickSpinStatusLabel = Instance.new("TextLabel")
quickSpinStatusLabel.Name = "QuickSpinStatus"
quickSpinStatusLabel.Size = UDim2.new(1, -16, 0, 28)
quickSpinStatusLabel.Position = UDim2.fromOffset(8, 4)
quickSpinStatusLabel.BackgroundTransparency = 1
quickSpinStatusLabel.TextColor3 = Color3.fromRGB(205, 215, 225)
quickSpinStatusLabel.Font = Enum.Font.GothamBold
quickSpinStatusLabel.TextSize = 9
quickSpinStatusLabel.TextXAlignment = Enum.TextXAlignment.Left
quickSpinStatusLabel.TextWrapped = true
quickSpinStatusLabel.Parent = quickSpinPage

quickSpinToggleButton = Instance.new("TextButton")
quickSpinToggleButton.Name = "QuickSpinToggle"
quickSpinToggleButton.Size = UDim2.new(1, -16, 0, 34)
quickSpinToggleButton.Position = UDim2.fromOffset(8, 36)
quickSpinToggleButton.BackgroundColor3 = Color3.fromRGB(45, 125, 85)
quickSpinToggleButton.TextColor3 = Color3.new(1, 1, 1)
quickSpinToggleButton.Font = Enum.Font.GothamBold
quickSpinToggleButton.TextSize = 11
quickSpinToggleButton.Text = "ENABLE QUICK SPIN"
quickSpinToggleButton.Parent = quickSpinPage
Instance.new("UICorner", quickSpinToggleButton).CornerRadius = UDim.new(0, 5)

local quickSpinSpeedTitle = Instance.new("TextLabel")
quickSpinSpeedTitle.Name = "QuickSpinSpeedTitle"
quickSpinSpeedTitle.Size = UDim2.new(1, -16, 0, 18)
quickSpinSpeedTitle.Position = UDim2.fromOffset(8, 78)
quickSpinSpeedTitle.BackgroundTransparency = 1
quickSpinSpeedTitle.Text = "LOCAL ANIMATION SPEED"
quickSpinSpeedTitle.TextColor3 = Color3.fromRGB(205, 215, 225)
quickSpinSpeedTitle.Font = Enum.Font.GothamBold
quickSpinSpeedTitle.TextSize = 9
quickSpinSpeedTitle.TextXAlignment = Enum.TextXAlignment.Left
quickSpinSpeedTitle.Parent = quickSpinPage

quickSpinOptions = {
    {label = "2X", multiplier = 2, instant = false},
    {label = "5X", multiplier = 5, instant = false},
    {label = "10X", multiplier = 10, instant = false},
    {label = "0.03 SEC", multiplier = 30, instant = true},
}
quickSpinSpeedButtons = {}
for index, option in ipairs(quickSpinOptions) do
    local button = Instance.new("TextButton")
    button.Name = "QuickSpinSpeed" .. tostring(index)
    button.Size = UDim2.fromOffset(92, 30)
    button.Position = UDim2.fromOffset(8 + (index - 1) * 99, 100)
    button.BackgroundColor3 = Color3.fromRGB(43, 49, 60)
    button.TextColor3 = Color3.new(1, 1, 1)
    button.Font = Enum.Font.GothamBold
    button.TextSize = 9
    button.Text = option.label
    button.Parent = quickSpinPage
    Instance.new("UICorner", button).CornerRadius = UDim.new(0, 5)
    quickSpinSpeedButtons[index] = button
end

local quickSpinScanButton = Instance.new("TextButton")
quickSpinScanButton.Name = "QuickSpinScan"
quickSpinScanButton.Size = UDim2.new(1, -16, 0, 32)
quickSpinScanButton.Position = UDim2.fromOffset(8, 140)
quickSpinScanButton.BackgroundColor3 = Color3.fromRGB(45, 105, 170)
quickSpinScanButton.TextColor3 = Color3.new(1, 1, 1)
quickSpinScanButton.Font = Enum.Font.GothamBold
quickSpinScanButton.TextSize = 10
quickSpinScanButton.Text = "SCAN VISIBLE PODS + UI"
quickSpinScanButton.Parent = quickSpinPage
Instance.new("UICorner", quickSpinScanButton).CornerRadius = UDim.new(0, 5)

quickSpinDetailsLabel = Instance.new("TextLabel")
quickSpinDetailsLabel.Name = "QuickSpinScanDetails"
quickSpinDetailsLabel.Position = UDim2.fromOffset(8, 180)
quickSpinDetailsLabel.Size = UDim2.new(1, -16, 0, 122)
quickSpinDetailsLabel.BackgroundColor3 = Color3.fromRGB(15, 17, 22)
quickSpinDetailsLabel.BorderSizePixel = 0
quickSpinDetailsLabel.TextColor3 = Color3.fromRGB(205, 215, 225)
quickSpinDetailsLabel.Font = Enum.Font.Code
quickSpinDetailsLabel.TextSize = 9
quickSpinDetailsLabel.TextXAlignment = Enum.TextXAlignment.Left
quickSpinDetailsLabel.TextYAlignment = Enum.TextYAlignment.Top
quickSpinDetailsLabel.TextWrapped = true
quickSpinDetailsLabel.Text = "No scan performed yet.\nOpen a Sayan/Saiyan Pod summon interface, then press SCAN."
quickSpinDetailsLabel.Parent = quickSpinPage
Instance.new("UICorner", quickSpinDetailsLabel).CornerRadius = UDim.new(0, 5)

local quickSpinNoteLabel = Instance.new("TextLabel")
quickSpinNoteLabel.Name = "QuickSpinNote"
quickSpinNoteLabel.Position = UDim2.fromOffset(8, 308)
quickSpinNoteLabel.Size = UDim2.new(1, -16, 0, 42)
quickSpinNoteLabel.BackgroundTransparency = 1
quickSpinNoteLabel.TextColor3 = Color3.fromRGB(145, 155, 170)
quickSpinNoteLabel.Font = Enum.Font.Gotham
quickSpinNoteLabel.TextSize = 9
quickSpinNoteLabel.TextXAlignment = Enum.TextXAlignment.Left
quickSpinNoteLabel.TextWrapped = true
quickSpinNoteLabel.Text = "Targets PlayerGui.Main.ObtainGranted.Champions plus Pod UI. Local tweens only. The observed ~4s reward-update gaps may remain; server roll timing/results are unchanged."
quickSpinNoteLabel.Parent = quickSpinPage

local function setQuickSpinSpeed(option)
    quickSpinMultiplier = option.multiplier
    quickSpinInstant = option.instant
    quickSpinHookState.multiplier = quickSpinMultiplier
    quickSpinHookState.instant = quickSpinInstant
    updateQuickSpinUI()
end

for index, option in ipairs(quickSpinOptions) do
    quickSpinSpeedButtons[index].MouseButton1Click:Connect(function()
        setQuickSpinSpeed(option)
    end)
end
quickSpinScanButton.MouseButton1Click:Connect(scanQuickSpinTargets)

quickSpinToggleButton.MouseButton1Click:Connect(function()
    if not quickSpinEnabled then
        installQuickSpinTweenHook()
        installQuickSpinGuiTweenHooks()
        quickSpinEnabled = true
        quickSpinHookState.active = true
        quickSpinHookState.multiplier = quickSpinMultiplier
        quickSpinHookState.instant = quickSpinInstant
        log("Quick Spin enabled. Local matching animations only.")
        scanQuickSpinTargets()
    else
        quickSpinEnabled = false
        quickSpinHookState.active = false
        restoreQuickSpinTrackSpeeds()
        log("Quick Spin disabled. Saved animation-track speeds restored where possible.")
    end
    updateQuickSpinUI()
end)

Workspace.DescendantAdded:Connect(function(object)
    if object:IsA("Animator") then
        task.defer(function() addQuickSpinAnimator(object) end)
    end
end)
playerGui.DescendantAdded:Connect(function(object)
    if object:IsA("Animator") then
        task.defer(function() addQuickSpinAnimator(object) end)
    end
    if object.Name == "Champions" and object.Parent and object.Parent.Name == "ObtainGranted" then
        task.defer(function()
            updateQuickSpinUI()
            if quickSpinEnabled then scanQuickSpinTargets() end
        end)
    end
end)

local function stopQuickSpin()
    quickSpinEnabled = false
    quickSpinHookState.active = false
    restoreQuickSpinTrackSpeeds()
    if quickSpinStatusLabel and quickSpinStatusLabel.Parent then updateQuickSpinUI() end
end

-- AnimationTrack fallback for viewport models and animations not driven by tweens.
task.spawn(function()
    while gui and gui.Parent and quickSpinPage and quickSpinPage.Parent do
        if quickSpinEnabled then
            quickSpinHookState.active = true
            quickSpinHookState.multiplier = quickSpinMultiplier
            quickSpinHookState.instant = quickSpinInstant
            for _, object in ipairs(quickSpinTargetAnimators) do
                if object and object.Parent and quickSpinHasRelevantAncestor(object) then
                    local tracksOK, tracks = pcall(function()
                        return object:GetPlayingAnimationTracks()
                    end)
                    if tracksOK and tracks then
                        for _, track in ipairs(tracks) do
                            if quickSpinOriginalTrackSpeeds[track] == nil then
                                local speedOK, speed = pcall(function() return track.Speed end)
                                quickSpinOriginalTrackSpeeds[track] = speedOK and type(speed) == "number" and speed or 1
                            end
                            pcall(function()
                                track:AdjustSpeed(quickSpinOriginalTrackSpeeds[track] * (quickSpinInstant and 30 or quickSpinMultiplier))
                            end)
                        end
                    end
                end
            end
        end
        task.wait(0.15)
    end
    quickSpinHookState.active = false
    restoreQuickSpinTrackSpeeds()
end)

-- ============ END QUICK SPIN ==========


-- ============ AUTO SPIN: DIMENSIONAL CYAN PADS ============
do
local PAD_CHOICES = {1, 2, 4, 5}
local selectedPadNumber = 1
local autoSpinRunning = false
local autoSpinGeneration = 0
local autoSpinLastOpenAttempt = 0
local autoSpinLastNoButtonLog = 0
local autoSpinCachedPads = {}
local autoSpinPadButtons = {}

local function autoSpinPath(instance)
    local ok, path = pcall(function() return instance:GetFullName() end)
    return ok and path or tostring(instance and instance.Name or "unknown")
end

local function autoSpinIsCyanColor(part)
    if not (part and part:IsA("BasePart")) then return false end
    local ok, hue, saturation, value = pcall(function()
        return part.Color:ToHSV()
    end)
    return ok and hue >= 0.43 and hue <= 0.56
        and saturation >= 0.30 and value >= 0.22
end

local function autoSpinHasCyanPart(object)
    if object:IsA("BasePart") and autoSpinIsCyanColor(object) then
        return true
    end
    for _, descendant in ipairs(object:GetDescendants()) do
        if descendant:IsA("BasePart") and autoSpinIsCyanColor(descendant) then
            return true
        end
    end
    return false
end

local function autoSpinExtractNumber(path)
    local normalized = tostring(path or ""):lower()
        :gsub("_", " ")
        :gsub("%-", " ")
        :gsub("%.", " ")

    local patterns = {
        "cyan%s*pad%s*(%d+)",
        "cyan%s*pod%s*(%d+)",
        "pad%s*(%d+)",
        "pod%s*(%d+)",
        "cyan%s*(%d+)",
        "dimension%s*(%d+)",
        "dim%s*(%d+)",
        "(%d+)%s*cyan%s*pad",
        "(%d+)%s*cyan%s*pod",
    }

    for _, pattern in ipairs(patterns) do
        local number = tonumber(normalized:match(pattern))
        if number then return number end
    end
    return nil
end

local function autoSpinHasPadContext(path)
    local lower = tostring(path or ""):lower()
    -- Require an actual Cyan/Pad/Pod name; do not treat every cyan object
    -- somewhere inside a whole Dimension model as a spin destination.
    return lower:find("cyan", 1, true) ~= nil
        or lower:find("pad", 1, true) ~= nil
        or lower:find("pod", 1, true) ~= nil
end

local function autoSpinGetPadRoot(instance)
    local current = instance
    local best = nil
    while current and current ~= Workspace do
        if current:IsA("Model") or current:IsA("BasePart") then
            local name = tostring(current.Name):lower()
            if name:find("cyan", 1, true)
                or name:find("pad", 1, true)
                or name:find("pod", 1, true) then
                best = current
                if current:IsA("Model") then return current end
            end
        end
        current = current.Parent
    end
    return best
end

local function autoSpinGetRootPart(object)
    if object:IsA("BasePart") then return object end
    for _, partName in ipairs({
        "ClickBox", "Handle", "PromptPart", "InteractionPart",
        "TeleportPart", "Center", "Root", "HumanoidRootPart", "Base"
    }) do
        local part = object:FindFirstChild(partName, true)
        if part and part:IsA("BasePart") then return part end
    end
    if object:IsA("Model") and object.PrimaryPart then
        return object.PrimaryPart
    end
    return object:FindFirstChildWhichIsA("BasePart", true)
end

local function autoSpinGetInteraction(object)
    local prompt = nil
    local detector = nil
    local promptPart = nil
    local detectorPart = nil

    if object:IsA("ProximityPrompt") then
        prompt = object
    elseif object:IsA("ClickDetector") then
        detector = object
    end

    for _, item in ipairs(object:GetDescendants()) do
        if not prompt and item:IsA("ProximityPrompt") then
            prompt = item
        elseif not detector and item:IsA("ClickDetector") then
            detector = item
        end
    end

    if prompt and prompt.Parent and prompt.Parent:IsA("BasePart") then
        promptPart = prompt.Parent
    end
    if detector and detector.Parent and detector.Parent:IsA("BasePart") then
        detectorPart = detector.Parent
    end

    local interactionPart = promptPart or detectorPart or autoSpinGetRootPart(object)
    return prompt, detector, interactionPart
end

local function autoSpinScanPads()
    local results = {}
    local seen = {}
    local descendants = Workspace:GetDescendants()

    for _, instance in ipairs(descendants) do
        if instance:IsA("Model") or instance:IsA("BasePart") then
            local path = autoSpinPath(instance)
            if autoSpinHasPadContext(path) then
                local padNumber = autoSpinExtractNumber(path)
                if padNumber and table.find(PAD_CHOICES, padNumber) then
                    local explicitCyan = path:lower():find("cyan", 1, true) ~= nil
                    local isCyan = explicitCyan or autoSpinHasCyanPart(instance)
                    if isCyan then
                        local root = autoSpinGetPadRoot(instance) or instance
                        if root and root.Parent and not seen[root] then
                            seen[root] = true
                            local part = autoSpinGetRootPart(root)
                            if part and part.Parent then
                                local prompt, detector, interactionPart = autoSpinGetInteraction(root)
                                local playerRoot = LocalPlayer.Character
                                    and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
                                local distance = playerRoot
                                    and (part.Position - playerRoot.Position).Magnitude or math.huge
                                table.insert(results, {
                                    number = padNumber,
                                    object = root,
                                    part = part,
                                    prompt = prompt,
                                    detector = detector,
                                    interactionPart = interactionPart or part,
                                    distance = distance,
                                    path = autoSpinPath(root),
                                })
                            end
                        end
                    end
                end
            end
        end
    end

    table.sort(results, function(a, b)
        if a.number ~= b.number then return a.number < b.number end
        return a.path:lower() < b.path:lower()
    end)
    autoSpinCachedPads = results
    return results
end

local function autoSpinGetSelectedTarget()
    local targets = autoSpinScanPads()
    local matches = {}
    for _, target in ipairs(targets) do
        if target.number == selectedPadNumber then
            table.insert(matches, target)
        end
    end
    if #matches == 0 then return nil, targets end

    -- Prefer a candidate with a real interaction, then the nearest replicated target.
    table.sort(matches, function(a, b)
        local aInteraction = (a.prompt and 1 or 0) + (a.detector and 1 or 0)
        local bInteraction = (b.prompt and 1 or 0) + (b.detector and 1 or 0)
        if aInteraction ~= bInteraction then return aInteraction > bInteraction end
        return a.distance < b.distance
    end)
    return matches[1], targets, #matches
end

local function autoSpinFindX10Button()
    if not playerGui then return nil end
    local matches = {}

    for _, object in ipairs(playerGui:GetDescendants()) do
        if (object:IsA("TextButton") or object:IsA("ImageButton"))
            and object.Visible and object.Active and not object:IsDescendantOf(gui) then
            local buttonText = object:IsA("TextButton") and tostring(object.Text) or ""
            local buttonName = tostring(object.Name)
            local combined = (buttonName .. " " .. buttonText):lower()
            local compact = combined:gsub("[%s%p]", "")
            local directX10 = compact:find("x10", 1, true) ~= nil
                or compact:find("10x", 1, true) ~= nil
                or compact:find("open10", 1, true) ~= nil
                or compact:find("10open", 1, true) ~= nil
                or compact:find("10times", 1, true) ~= nil
                or compact:find("10roll", 1, true) ~= nil
                or compact:find("10spin", 1, true) ~= nil
                or compact:find("tenopens", 1, true) ~= nil
            local compactText = buttonText:lower():gsub("[%s%p]", "")
            local compactName = buttonName:lower():gsub("[%s%p]", "")
            local plainTen = compactText == "10" or compactText == "ten"
                or compactName == "10" or compactName == "ten"

            local contextParts = {}
            local ancestor = object.Parent
            local depth = 0
            while ancestor and ancestor ~= playerGui and depth < 7 do
                table.insert(contextParts, tostring(ancestor.Name))
                if ancestor:IsA("TextLabel") or ancestor:IsA("TextButton") then
                    pcall(function() table.insert(contextParts, tostring(ancestor.Text)) end)
                end
                ancestor = ancestor.Parent
                depth += 1
            end
            local context = table.concat(contextParts, " "):lower()
            local relevantContext = context:find("pod", 1, true)
                or context:find("sayan", 1, true)
                or context:find("saiyan", 1, true)
                or context:find("cyan", 1, true)
                or context:find("champion", 1, true)
                or context:find("summon", 1, true)
                or context:find("dimension", 1, true)
                or context:find("open", 1, true)
                or context:find("roll", 1, true)
                or context:find("spin", 1, true)

            if directX10 or (plainTen and relevantContext) then
                local exactScore = directX10 and 100 or 50
                if context:find("pod", 1, true) or context:find("champion", 1, true)
                    or context:find("cyan", 1, true) then
                    exactScore += 15
                end
                table.insert(matches, {button = object, score = exactScore, path = autoSpinPath(object)})
            end
        end
    end

    table.sort(matches, function(a, b) return a.score > b.score end)
    return matches[1] and matches[1].button or nil, matches
end

local function autoSpinActivateButton(button)
    if not (button and button.Parent) then
        return false, "X10 button disappeared"
    end

    if type(firesignal) == "function" then
        local ok = pcall(function() firesignal(button.MouseButton1Click) end)
        if ok then return true end
        ok = pcall(function() firesignal(button.Activated) end)
        if ok then return true end
    end

    local ok = pcall(function() button.MouseButton1Click:Fire() end)
    if ok then return true end
    ok = pcall(function() button.Activated:Fire() end)
    if ok then return true end

    return false, "Executor cannot fire GuiButton signals"
end

local function autoSpinTeleportToPad(target)
    local character = LocalPlayer.Character
    local root = character and character:FindFirstChild("HumanoidRootPart")
    local part = target and target.interactionPart or (target and target.part)
    if not root then return false, "HumanoidRootPart missing" end
    if not (part and part.Parent) then return false, "Selected Cyan Pad part disappeared" end

    local destination = part.Position + Vector3.new(0, 2.5, 0)
    local ok, err = pcall(function()
        root.Anchored = false
        root.CFrame = CFrame.new(destination)
    end)
    if not ok then return false, "Teleport failed: " .. tostring(err) end

    task.wait(0.25)
    return true
end

local function autoSpinOpenPad(target)
    if not target or not target.object or not target.object.Parent then
        return false, "Selected Cyan Pad disappeared"
    end

    local prompt, detector = target.prompt, target.detector
    if prompt and prompt.Enabled and type(fireproximityprompt) == "function" then
        local ok, err = pcall(function() fireproximityprompt(prompt) end)
        if ok then
            log("AUTO SPIN: fired selected Cyan Pad " .. tostring(selectedPadNumber) .. " ProximityPrompt.")
            return true
        end
        return false, "ProximityPrompt failed: " .. tostring(err)
    end

    if detector and type(fireclickdetector) == "function" then
        local root = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
        local part = target.interactionPart or target.part
        local distance = root and part and (root.Position - part.Position).Magnitude or nil
        local ok, err = pcall(function()
            if distance then
                fireclickdetector(detector, distance)
            else
                fireclickdetector(detector)
            end
        end)
        if ok then
            log("AUTO SPIN: fired selected Cyan Pad " .. tostring(selectedPadNumber) .. " ClickDetector.")
            return true
        end
        return false, "ClickDetector failed: " .. tostring(err)
    end

    return false, "Selected Cyan Pad has no replicated ProximityPrompt or ClickDetector. See SCAN output."
end

local function scanAutoSpinNow()
    local ok, targets = pcall(autoSpinScanPads)
    if not ok then
        if autoSpinDetailsLabel then autoSpinDetailsLabel.Text = "Cyan Pad scan failed: " .. tostring(targets) end
        log("AUTO SPIN scan failed: " .. tostring(targets))
        return 0
    end

    local x10Button = autoSpinFindX10Button()
    local lines = {
        string.format("SELECTED: DIMENSIONAL CYAN PAD %d", selectedPadNumber),
        string.format("CYAN PAD CANDIDATES FOUND: %d", #targets),
        "X10 UI: " .. (x10Button and autoSpinPath(x10Button) or "not currently visible"),
        ""
    }

    for _, item in ipairs(targets) do
        local method = item.prompt and "ProximityPrompt"
            or (item.detector and "ClickDetector" or "NO INTERACTION")
        local distance = item.distance == math.huge and "?"
            or string.format("%.0f", item.distance)
        table.insert(lines, string.format(
            "PAD %d | %s | %s | %s studs",
            item.number, method, distance, item.path
        ))
    end

    if #targets == 0 then
        table.insert(lines, "No named/color-matched Dimensional Cyan Pads found in current client view.")
        table.insert(lines, "Check Workspace streaming or run the saved POD X10 diagnostic.")
    end

    local selectedCount = 0
    for _, item in ipairs(targets) do
        if item.number == selectedPadNumber then selectedCount += 1 end
    end
    table.insert(lines, "")
    table.insert(lines, selectedCount == 0
        and ("PAD " .. tostring(selectedPadNumber) .. " NOT DETECTED")
        or ("PAD " .. tostring(selectedPadNumber) .. " READY"))
    if autoSpinDetailsLabel then autoSpinDetailsLabel.Text = table.concat(lines, "\n") end

    if autoSpinStatusLabel then
        autoSpinStatusLabel.Text = string.format(
            "Auto Spin: %s | Selected Pad: %d | Candidates: %d",
            autoSpinRunning and "ACTIVE" or "STOPPED",
            selectedPadNumber,
            #targets
        )
    end
    log(string.format("AUTO SPIN scan: %d dimensional cyan pad candidate(s); selected=%d.",
        #targets, selectedPadNumber))
    return #targets
end

local function updateAutoSpinSelectionUI()
    for _, item in ipairs(autoSpinPadButtons) do
        if item.button and item.button.Parent then
            item.button.BackgroundColor3 = item.number == selectedPadNumber
                and Color3.fromRGB(45, 105, 170)
                or Color3.fromRGB(43, 49, 60)
        end
    end
    if autoSpinStatusLabel and autoSpinStatusLabel.Parent then
        autoSpinStatusLabel.Text = string.format(
            "Auto Spin: %s | Selected Dimensional Cyan Pad: %d",
            autoSpinRunning and "ACTIVE" or "STOPPED",
            selectedPadNumber
        )
    end
    scanAutoSpinNow()
end

stopAutoSpin = function()
    local wasRunning = autoSpinRunning
    autoSpinRunning = false
    autoSpinGeneration += 1
    if autoSpinToggleButton then
        autoSpinToggleButton.Text = "START AUTO SPIN"
        autoSpinToggleButton.BackgroundColor3 = Color3.fromRGB(45, 125, 85)
    end
    if wasRunning then log("Auto Spin stopped. Character remains at selected Cyan Pad.") end
end


local function startAutoSpin()
    if autoSpinRunning then return end

    local target, allTargets, matchCount = autoSpinGetSelectedTarget()
    local alreadyOpenX10 = autoSpinFindX10Button() ~= nil

    if target then
        local moved, moveError = autoSpinTeleportToPad(target)
        if not moved then
            log("Auto Spin not started: " .. tostring(moveError))
            return
        end
    elseif not alreadyOpenX10 then
        scanAutoSpinNow()
        log("Auto Spin not started: selected Pad " .. tostring(selectedPadNumber)
            .. " was not detected and no X10 menu is already open.")
        return
    else
        log("AUTO SPIN: selected pad not visible, using the already-open X10 menu.")
    end

    autoSpinRunning = true
    autoSpinGeneration += 1
    local myGeneration = autoSpinGeneration
    autoSpinLastOpenAttempt = 0
    autoSpinLastNoButtonLog = 0
    autoSpinToggleButton.Text = "STOP AUTO SPIN"
    autoSpinToggleButton.BackgroundColor3 = Color3.fromRGB(130, 65, 65)

    log(string.format(
        "AUTO SPIN STARTED | selected Dimensional Cyan Pad %d | %s",
        selectedPadNumber, target and target.path or "already-open X10 menu"
    ))
    if matchCount and matchCount > 1 then
        log(string.format("Pad %d has %d candidates. Chose the nearest candidate with an interaction.", selectedPadNumber, matchCount))
    end

    task.spawn(function()
        local firstOpen = true
        while autoSpinRunning and autoSpinGeneration == myGeneration do
            local x10Button = autoSpinFindX10Button()
            if x10Button then
                local buttonPath = autoSpinPath(x10Button)
                local ok, err = autoSpinActivateButton(x10Button)
                if ok then
                    log("AUTO SPIN X10 CLICK: " .. buttonPath)
                    firstOpen = false
                    local startAt = os.clock()
                    while autoSpinRunning and autoSpinGeneration == myGeneration
                        and os.clock() - startAt < CONFIG.AutoSpinDelay do
                        task.wait(0.1)
                    end
                else
                    log("AUTO SPIN X10 BUTTON FAILED: " .. tostring(err))
                    task.wait(1)
                end
            else
                if target and (firstOpen or os.clock() - autoSpinLastOpenAttempt >= 3) then
                    autoSpinLastOpenAttempt = os.clock()
                    local opened, openError = autoSpinOpenPad(target)
                    if not opened then log("AUTO SPIN OPEN PAD FAILED: " .. tostring(openError)) end
                end

                if os.clock() - autoSpinLastNoButtonLog >= 5 then
                    autoSpinLastNoButtonLog = os.clock()
                    log(target
                        and "AUTO SPIN: waiting for the exact X10 UI button."
                        or "AUTO SPIN: X10 menu was lost and the selected pad is not visible.")
                end
                task.wait(0.4)
            end
        end
    end)
end
autoSpinStatusLabel = Instance.new("TextLabel")
autoSpinStatusLabel.Name = "AutoSpinStatus"
autoSpinStatusLabel.Size = UDim2.new(1, -16, 0, 24)
autoSpinStatusLabel.Position = UDim2.fromOffset(8, 4)
autoSpinStatusLabel.BackgroundTransparency = 1
autoSpinStatusLabel.TextColor3 = Color3.fromRGB(175, 195, 215)
autoSpinStatusLabel.Font = Enum.Font.GothamBold
autoSpinStatusLabel.TextSize = 9
autoSpinStatusLabel.TextXAlignment = Enum.TextXAlignment.Left
autoSpinStatusLabel.TextWrapped = true
autoSpinStatusLabel.Parent = autoSpinPage

local autoSpinSelectTitle = Instance.new("TextLabel")
autoSpinSelectTitle.Size = UDim2.new(1, -16, 0, 18)
autoSpinSelectTitle.Position = UDim2.fromOffset(8, 28)
autoSpinSelectTitle.BackgroundTransparency = 1
autoSpinSelectTitle.Text = "SELECT DIMENSIONAL CYAN PAD"
autoSpinSelectTitle.TextColor3 = Color3.fromRGB(205, 215, 225)
autoSpinSelectTitle.Font = Enum.Font.GothamBold
autoSpinSelectTitle.TextSize = 9
autoSpinSelectTitle.TextXAlignment = Enum.TextXAlignment.Left
autoSpinSelectTitle.Parent = autoSpinPage

for index, number in ipairs(PAD_CHOICES) do
    local button = Instance.new("TextButton")
    button.Name = "CyanPadChoice" .. tostring(number)
    button.Size = UDim2.fromOffset(92, 28)
    button.Position = UDim2.fromOffset(8 + (index - 1) * 99, 49)
    button.BackgroundColor3 = Color3.fromRGB(43, 49, 60)
    button.TextColor3 = Color3.new(1, 1, 1)
    button.Font = Enum.Font.GothamBold
    button.TextSize = 10
    button.Text = "PAD " .. tostring(number)
    button.Parent = autoSpinPage
    Instance.new("UICorner", button).CornerRadius = UDim.new(0, 5)
    button.MouseButton1Click:Connect(function()
        if autoSpinRunning then
            log("Stop Auto Spin before changing the selected Cyan Pad.")
            return
        end
        selectedPadNumber = number
        updateAutoSpinSelectionUI()
    end)
    table.insert(autoSpinPadButtons, {number = number, button = button})
end

autoSpinToggleButton = Instance.new("TextButton")
autoSpinToggleButton.Name = "AutoSpinToggle"
autoSpinToggleButton.Size = UDim2.new(1, -16, 0, 32)
autoSpinToggleButton.Position = UDim2.fromOffset(8, 82)
autoSpinToggleButton.BackgroundColor3 = Color3.fromRGB(45, 125, 85)
autoSpinToggleButton.TextColor3 = Color3.new(1, 1, 1)
autoSpinToggleButton.Font = Enum.Font.GothamBold
autoSpinToggleButton.TextSize = 10
autoSpinToggleButton.Text = "START AUTO SPIN"
autoSpinToggleButton.Parent = autoSpinPage
Instance.new("UICorner", autoSpinToggleButton).CornerRadius = UDim.new(0, 5)
autoSpinToggleButton.MouseButton1Click:Connect(function()
    if autoSpinRunning then stopAutoSpin() else startAutoSpin() end
end)

autoSpinScanButton = Instance.new("TextButton")
autoSpinScanButton.Name = "AutoSpinScan"
autoSpinScanButton.Size = UDim2.new(1, -16, 0, 28)
autoSpinScanButton.Position = UDim2.fromOffset(8, 120)
autoSpinScanButton.BackgroundColor3 = Color3.fromRGB(45, 105, 170)
autoSpinScanButton.TextColor3 = Color3.new(1, 1, 1)
autoSpinScanButton.Font = Enum.Font.GothamBold
autoSpinScanButton.TextSize = 9
autoSpinScanButton.Text = "SCAN CYAN PADS + X10 BUTTON"
autoSpinScanButton.Parent = autoSpinPage
Instance.new("UICorner", autoSpinScanButton).CornerRadius = UDim.new(0, 5)
autoSpinScanButton.MouseButton1Click:Connect(scanAutoSpinNow)

autoSpinDetailsLabel = Instance.new("TextLabel")
autoSpinDetailsLabel.Name = "AutoSpinDetails"
autoSpinDetailsLabel.Position = UDim2.fromOffset(8, 154)
autoSpinDetailsLabel.Size = UDim2.new(1, -16, 0, 142)
autoSpinDetailsLabel.BackgroundColor3 = Color3.fromRGB(15, 17, 22)
autoSpinDetailsLabel.BorderSizePixel = 0
autoSpinDetailsLabel.TextColor3 = Color3.fromRGB(205, 215, 225)
autoSpinDetailsLabel.Font = Enum.Font.Code
autoSpinDetailsLabel.TextSize = 8
autoSpinDetailsLabel.TextXAlignment = Enum.TextXAlignment.Left
autoSpinDetailsLabel.TextYAlignment = Enum.TextYAlignment.Top
autoSpinDetailsLabel.TextWrapped = true
autoSpinDetailsLabel.Text = "Select a pad, then press SCAN."
autoSpinDetailsLabel.Parent = autoSpinPage
Instance.new("UICorner", autoSpinDetailsLabel).CornerRadius = UDim.new(0, 5)

local autoSpinNoteLabel = Instance.new("TextLabel")
autoSpinNoteLabel.Name = "AutoSpinNote"
autoSpinNoteLabel.Position = UDim2.fromOffset(8, 298)
autoSpinNoteLabel.Size = UDim2.new(1, -16, 0, 42)
autoSpinNoteLabel.BackgroundTransparency = 1
autoSpinNoteLabel.TextColor3 = Color3.fromRGB(145, 155, 170)
autoSpinNoteLabel.Font = Enum.Font.Gotham
autoSpinNoteLabel.TextSize = 8
autoSpinNoteLabel.TextXAlignment = Enum.TextXAlignment.Left
autoSpinNoteLabel.TextWrapped = true
autoSpinNoteLabel.Text = "X10 only. Stays at the selected pad while active. Stops with the button; scans client-visible cyan dimensional pads."
autoSpinNoteLabel.Parent = autoSpinPage

updateAutoSpinSelectionUI()

-- ============ END AUTO SPIN ============
end -- Isolated Auto Spin scope



-- Button-based numeric keypad: does not depend on Roblox TextBox keyboard focus.

-- Crate Collector tab
statusLabel = Instance.new("TextLabel")
statusLabel.Size = UDim2.new(1, -16, 0, 20)
statusLabel.Position = UDim2.fromOffset(8, 5)
statusLabel.BackgroundTransparency = 1
statusLabel.TextColor3 = Color3.fromRGB(175, 195, 215)
statusLabel.Font = Enum.Font.Gotham
statusLabel.TextSize = 11
statusLabel.TextXAlignment = Enum.TextXAlignment.Left
statusLabel.Parent = collectorPage

toggleButton = Instance.new("TextButton")
toggleButton.Size = UDim2.new(1, -16, 0, 34)
toggleButton.Position = UDim2.fromOffset(8, 30)
toggleButton.BackgroundColor3 = Color3.fromRGB(45, 105, 170)
toggleButton.TextColor3 = Color3.new(1, 1, 1)
toggleButton.Font = Enum.Font.GothamBold
toggleButton.TextSize = 12
toggleButton.Parent = collectorPage
Instance.new("UICorner", toggleButton).CornerRadius = UDim.new(0, 6)
toggleButton.MouseButton1Click:Connect(function()
    if running then stopCollector() else startCollector() end
end)

local stopButton = Instance.new("TextButton")
stopButton.Size = UDim2.new(1, -16, 0, 28)
stopButton.Position = UDim2.fromOffset(8, 70)
stopButton.BackgroundColor3 = Color3.fromRGB(130, 55, 55)
stopButton.TextColor3 = Color3.new(1, 1, 1)
stopButton.Font = Enum.Font.GothamBold
stopButton.TextSize = 11
stopButton.Text = "STOP COLLECTOR"
stopButton.Parent = collectorPage
Instance.new("UICorner", stopButton).CornerRadius = UDim.new(0, 6)
stopButton.MouseButton1Click:Connect(stopCollector)

logLabel = Instance.new("TextLabel")
logLabel.Size = UDim2.new(1, -16, 0, 190)
logLabel.Position = UDim2.fromOffset(8, 106)
logLabel.BackgroundColor3 = Color3.fromRGB(15, 17, 22)
logLabel.TextColor3 = Color3.fromRGB(205, 215, 225)
logLabel.Font = Enum.Font.Code
logLabel.TextSize = 9
logLabel.TextXAlignment = Enum.TextXAlignment.Left
logLabel.TextYAlignment = Enum.TextYAlignment.Top
logLabel.TextWrapped = true
logLabel.Text = "Ready. Press START COLLECTOR. Auto Skill delay is edited with the on-screen number pad."
logLabel.Parent = collectorPage
Instance.new("UICorner", logLabel).CornerRadius = UDim.new(0, 5)

-- Auto Skill tab
skillStatusLabel = Instance.new("TextLabel")
skillStatusLabel.Size = UDim2.new(1, -16, 0, 20)
skillStatusLabel.Position = UDim2.fromOffset(8, 5)
skillStatusLabel.BackgroundTransparency = 1
skillStatusLabel.TextColor3 = Color3.fromRGB(175, 195, 215)
skillStatusLabel.Font = Enum.Font.Gotham
skillStatusLabel.TextSize = 10
skillStatusLabel.TextXAlignment = Enum.TextXAlignment.Left
skillStatusLabel.Parent = skillPage

skillKeyLabel = Instance.new("TextLabel")
skillKeyLabel.Size = UDim2.new(1, -16, 0, 20)
skillKeyLabel.Position = UDim2.fromOffset(8, 28)
skillKeyLabel.BackgroundTransparency = 1
skillKeyLabel.Text = "Selected keys: A"
skillKeyLabel.TextColor3 = Color3.fromRGB(225, 230, 240)
skillKeyLabel.Font = Enum.Font.GothamBold
skillKeyLabel.TextSize = 9
skillKeyLabel.TextXAlignment = Enum.TextXAlignment.Left
skillKeyLabel.Parent = skillPage

local delayLabel = Instance.new("TextLabel")
delayLabel.Size = UDim2.fromOffset(220, 18)
delayLabel.Position = UDim2.fromOffset(8, 52)
delayLabel.BackgroundTransparency = 1
delayLabel.Text = "Delay between key presses"
delayLabel.TextColor3 = Color3.fromRGB(185, 195, 210)
delayLabel.Font = Enum.Font.Gotham
delayLabel.TextSize = 10
delayLabel.TextXAlignment = Enum.TextXAlignment.Left
delayLabel.Parent = skillPage

delayValueLabel = Instance.new("TextLabel")
delayValueLabel.Size = UDim2.fromOffset(170, 28)
delayValueLabel.Position = UDim2.fromOffset(8, 72)
delayValueLabel.BackgroundColor3 = Color3.fromRGB(15, 17, 22)
delayValueLabel.TextColor3 = Color3.fromRGB(240, 240, 245)
delayValueLabel.Font = Enum.Font.GothamBold
delayValueLabel.TextSize = 11
delayValueLabel.Text = string.format("Current delay: %.2f seconds", skillDelay)
delayValueLabel.Parent = skillPage
Instance.new("UICorner", delayValueLabel).CornerRadius = UDim.new(0, 5)

editDelayButton = Instance.new("TextButton")
editDelayButton.Size = UDim2.fromOffset(112, 28)
editDelayButton.Position = UDim2.fromOffset(186, 72)
editDelayButton.BackgroundColor3 = Color3.fromRGB(45, 105, 170)
editDelayButton.TextColor3 = Color3.new(1, 1, 1)
editDelayButton.Font = Enum.Font.GothamBold
editDelayButton.TextSize = 10
editDelayButton.Text = "EDIT DELAY"
editDelayButton.Parent = skillPage
Instance.new("UICorner", editDelayButton).CornerRadius = UDim.new(0, 5)
editDelayButton.MouseButton1Click:Connect(openDelayPad)

local keyHelp = Instance.new("TextLabel")
keyHelp.Size = UDim2.new(1, -16, 0, 18)
keyHelp.Position = UDim2.fromOffset(8, 104)
keyHelp.BackgroundTransparency = 1
keyHelp.Text = "Choose a letter:"
keyHelp.TextColor3 = Color3.fromRGB(185, 195, 210)
keyHelp.Font = Enum.Font.Gotham
keyHelp.TextSize = 10
keyHelp.TextXAlignment = Enum.TextXAlignment.Left
keyHelp.Parent = skillPage

local alphabet = "ABCDEFGHIJKLMNOPQRSTUVWXYZ"
for index = 1, #alphabet do
    local letter = alphabet:sub(index, index)
    local zeroIndex = index - 1
    local row = math.floor(zeroIndex / 6)
    local column = zeroIndex % 6

    local button = Instance.new("TextButton")
    button.Size = UDim2.fromOffset(58, 25)
    button.Position = UDim2.fromOffset(8 + column * 64, 124 + row * 29)
    button.BackgroundColor3 = selectedKeys[letter]
        and Color3.fromRGB(45, 125, 185)
        or Color3.fromRGB(43, 49, 60)
    button.TextColor3 = Color3.new(1, 1, 1)
    button.Font = Enum.Font.GothamBold
    button.TextSize = 11
    button.Text = letter
    button.Parent = skillPage
    Instance.new("UICorner", button).CornerRadius = UDim.new(0, 4)
    button.MouseButton1Click:Connect(function()
        toggleSelectedKey(letter)
    end)
    letterButtons[letter] = button
end

skillStartButton = Instance.new("TextButton")
skillStartButton.Size = UDim2.new(0.5, -12, 0, 32)
skillStartButton.Position = UDim2.fromOffset(8, 276)
skillStartButton.BackgroundColor3 = Color3.fromRGB(45, 125, 85)
skillStartButton.TextColor3 = Color3.new(1, 1, 1)
skillStartButton.Font = Enum.Font.GothamBold
skillStartButton.TextSize = 10
skillStartButton.Text = "START AUTO SKILL"
skillStartButton.Parent = skillPage
Instance.new("UICorner", skillStartButton).CornerRadius = UDim.new(0, 5)
skillStartButton.MouseButton1Click:Connect(startAutoSkill)

skillStopButton = Instance.new("TextButton")
skillStopButton.Size = UDim2.new(0.5, -12, 0, 32)
skillStopButton.Position = UDim2.new(0.5, 4, 0, 276)
skillStopButton.BackgroundColor3 = Color3.fromRGB(130, 55, 55)
skillStopButton.TextColor3 = Color3.new(1, 1, 1)
skillStopButton.Font = Enum.Font.GothamBold
skillStopButton.TextSize = 10
skillStopButton.Text = "STOP AUTO SKILL"
skillStopButton.Parent = skillPage
Instance.new("UICorner", skillStopButton).CornerRadius = UDim.new(0, 5)
skillStopButton.MouseButton1Click:Connect(stopAutoSkill)

local skillNote = Instance.new("TextLabel")
skillNote.Size = UDim2.new(1, -16, 0, 22)
skillNote.Position = UDim2.fromOffset(8, 312)
skillNote.BackgroundTransparency = 1
skillNote.Text = "Select letters, then EDIT DELAY and use the on-screen number pad. Drag title to move; _ minimizes."
skillNote.TextColor3 = Color3.fromRGB(145, 155, 170)
skillNote.Font = Enum.Font.Gotham
skillNote.TextSize = 9
skillNote.TextXAlignment = Enum.TextXAlignment.Left
skillNote.Parent = skillPage

-- Button-based numeric keypad: does not depend on Roblox TextBox keyboard focus.
delayPad = Instance.new("Frame")
delayPad.Name = "DelayNumericPad"
delayPad.Size = UDim2.fromOffset(330, 250)
delayPad.Position = UDim2.new(0.5, -165, 0, 92)
delayPad.BackgroundColor3 = Color3.fromRGB(22, 26, 34)
delayPad.BorderSizePixel = 0
delayPad.Visible = false
delayPad.ZIndex = 20
delayPad.Parent = frame
Instance.new("UICorner", delayPad).CornerRadius = UDim.new(0, 8)

local padTitle = Instance.new("TextLabel")
padTitle.Size = UDim2.new(1, -20, 0, 24)
padTitle.Position = UDim2.fromOffset(10, 7)
padTitle.BackgroundTransparency = 1
padTitle.Text = "SET SKILL DELAY (0.05 TO 60 SECONDS)"
padTitle.TextColor3 = Color3.fromRGB(235, 240, 248)
padTitle.Font = Enum.Font.GothamBold
padTitle.TextSize = 10
padTitle.ZIndex = 21
padTitle.Parent = delayPad

delayPadDisplay = Instance.new("TextLabel")
delayPadDisplay.Size = UDim2.new(1, -20, 0, 30)
delayPadDisplay.Position = UDim2.fromOffset(10, 34)
delayPadDisplay.BackgroundColor3 = Color3.fromRGB(12, 15, 20)
delayPadDisplay.TextColor3 = Color3.fromRGB(255, 255, 255)
delayPadDisplay.Font = Enum.Font.GothamBold
delayPadDisplay.TextSize = 16
delayPadDisplay.Text = string.format("%.2f", skillDelay)
delayPadDisplay.ZIndex = 21
delayPadDisplay.Parent = delayPad
Instance.new("UICorner", delayPadDisplay).CornerRadius = UDim.new(0, 4)

local function createPadButton(label, x, y, width, callback)
    local button = Instance.new("TextButton")
    button.Size = UDim2.fromOffset(width, 34)
    button.Position = UDim2.fromOffset(x, y)
    button.BackgroundColor3 = Color3.fromRGB(48, 58, 74)
    button.TextColor3 = Color3.fromRGB(250, 250, 250)
    button.Font = Enum.Font.GothamBold
    button.TextSize = 13
    button.Text = label
    button.ZIndex = 22
    button.Parent = delayPad
    Instance.new("UICorner", button).CornerRadius = UDim.new(0, 4)
    button.MouseButton1Click:Connect(callback)
    return button
end

local padX = {10, 90, 170, 250}
local padY = {72, 111, 150}
local digits = {
    {"1", "2", "3", "BACK"},
    {"4", "5", "6", "CLEAR"},
    {"7", "8", "9", "."},
}
for rowIndex, rowValues in ipairs(digits) do
    for columnIndex, value in ipairs(rowValues) do
        createPadButton(value, padX[columnIndex], padY[rowIndex], 70, function()
            if value == "BACK" then
                backspaceDelay()
            elseif value == "CLEAR" then
                delayDraft = ""
                delayDraftFresh = false
                refreshDelayPad()
            else
                enterDelayCharacter(value)
            end
        end)
    end
end

createPadButton("0", 10, 189, 150, function()
    enterDelayCharacter("0")
end)
createPadButton("CANCEL", 170, 189, 70, function()
    delayPad.Visible = false
end)
createPadButton("APPLY", 250, 189, 70, applyDelayDraft)

-- Stop both workers if the UI is destroyed.
gui.Destroying:Connect(function()
    stopCollector()
    stopAutoSkill()
    stopFruitScanner()
    stopQuickSpin()
    stopAutoSpin()
end)

updateUI()
updateFruitUI()
updateQuickSpinUI()
log("V13 ready. Original V102 training TP restored; selectable Cyan Pad 1/2/4/5 Auto Spin with X10 selection loaded.")
startFruitScanner()

-- Refresh the entity list only while its tab is open, keeping Workspace scans lightweight.
task.spawn(function()
    while gui and gui.Parent do
        if not minimized and activePage == "entities" then
            refreshEntitiesNow()
        end
        task.wait(CONFIG.EntityScanInterval)
    end
end)

-- Training areas are scanned less frequently because the map is comparatively static.
task.spawn(function()
    while gui and gui.Parent do
        if not minimized and activePage == "training" then
            if os.clock() - trainingLastScanAt >= CONFIG.TrainingScanInterval then
                refreshTrainingNow()
            end
        end
        task.wait(2)
    end
end)