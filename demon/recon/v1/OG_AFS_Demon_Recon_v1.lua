--[[
OG AFS DEMON RECON v1
Standalone, read-only reconnaissance utility for the Demon boss in Original Anime Fighting Simulator.

What it does:
  - Searches Workspace for Demon-named instances and Humanoid models under Demon/BossArena/WorldBoss context.
  - Inventories likely arena, spawn, join, and boss objects.
  - Reports ProximityPrompts and ClickDetectors without triggering them.
  - Inventories relevant RemoteEvents/RemoteFunctions without firing or invoking them.
  - Inspects candidate boss models, Humanoids, parts, attributes, and animation tracks.
  - Captures a short live telemetry window for player/boss positions, health, velocity, and state.

What it does NOT do:
  - Does not move, teleport, anchor, freeze, damage, or otherwise modify the player or boss.
  - Does not activate prompts, tools, skills, RemoteEvents, or RemoteFunctions.
  - Does not start farming or automate joining.

Send the full copied report back for analysis.
]]

local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local LocalPlayer = Players.LocalPlayer
local GUI_NAME = "OGAFS_DemonRecon_v1"
local MAX_LOG_LINES = 1200
local MAX_REPORT_CHARS = 90000

local logs = {}
local candidates = {}
local watchToken = 0
local watching = false
local scanBusy = false
local gui
local logLabel
local scrollFrame
local statusLabel

local function safeCall(fn, fallback)
    local ok, result = pcall(fn)
    if ok then
        return result
    end
    return fallback
end

local function safeFullName(instance)
    return safeCall(function()
        return instance:GetFullName()
    end, instance and instance.Name or "?")
end

local function safePosition(part)
    if not part or not part:IsA("BasePart") then
        return "n/a"
    end
    return safeCall(function()
        local p = part.Position
        return string.format("(%.1f, %.1f, %.1f)", p.X, p.Y, p.Z)
    end, "unavailable")
end

local function safeVector(vector)
    if typeof(vector) ~= "Vector3" then
        return "n/a"
    end
    return string.format("(%.1f, %.1f, %.1f)", vector.X, vector.Y, vector.Z)
end

local function safeNumber(value, decimals)
    if type(value) ~= "number" then
        return tostring(value)
    end
    return string.format("%." .. tostring(decimals or 2) .. "f", value)
end

local function safeProperty(instance, property, fallback)
    return safeCall(function()
        return instance[property]
    end, fallback)
end

local function pushLine(message)
    local line = string.format("[%s] %s", os.date("%H:%M:%S"), tostring(message))
    table.insert(logs, line)

    while #logs > MAX_LOG_LINES do
        table.remove(logs, 1)
    end

    if logLabel and logLabel.Parent then
        logLabel.Text = table.concat(logs, "\n")
        task.defer(function()
            if scrollFrame and scrollFrame.Parent then
                scrollFrame.CanvasPosition = Vector2.new(0, math.max(0, scrollFrame.AbsoluteCanvasSize.Y))
            end
        end)
    end

    print("[DEMON RECON] " .. tostring(message))
end

local function setStatus(message)
    if statusLabel and statusLabel.Parent then
        statusLabel.Text = tostring(message)
    end
end

local function clearReport()
    table.clear(logs)
    if logLabel then
        logLabel.Text = ""
    end
    pushLine("Report cleared.")
end

local function getCharacterInfo()
    local character = LocalPlayer and LocalPlayer.Character
    local humanoid = character and character:FindFirstChildOfClass("Humanoid")
    local root = character and (character:FindFirstChild("HumanoidRootPart") or (humanoid and humanoid.RootPart))
    return character, humanoid, root
end

local function findHumanoidModel(instance)
    local current = instance
    if current and not current:IsA("Model") then
        current = current:FindFirstAncestorOfClass("Model")
    end

    while current and current ~= Workspace do
        if current:IsA("Model") and current:FindFirstChildOfClass("Humanoid") then
            return current
        end
        local parent = current.Parent
        if not parent then
            break
        end
        current = parent:FindFirstAncestorOfClass("Model")
    end

    return nil
end

local function pathHasBossContext(instance)
    local current = instance
    local depth = 0
    while current and current ~= Workspace and depth < 12 do
        local lowerName = string.lower(current.Name)
        if string.find(lowerName, "demon", 1, true)
            or string.find(lowerName, "bossarena", 1, true)
            or string.find(lowerName, "demonarena", 1, true)
            or string.find(lowerName, "worldboss", 1, true) then
            return true
        end
        current = current.Parent
        depth = depth + 1
    end
    return false
end

local function collectCandidates()
    local found = {}
    local scanCount = 0
    local descendants = Workspace:GetDescendants()

    for _, instance in ipairs(descendants) do
        scanCount = scanCount + 1

        if instance:IsA("Model") and string.find(string.lower(instance.Name), "demon", 1, true) then
            local model = findHumanoidModel(instance)
            if model then
                found[model] = true
            end
        elseif instance:IsA("Humanoid") and pathHasBossContext(instance) then
            local model = findHumanoidModel(instance)
            if model then
                found[model] = true
            end
        end

        if scanCount % 1200 == 0 then
            task.wait()
        end
    end

    local result = {}
    for model in pairs(found) do
        table.insert(result, model)
    end

    table.sort(result, function(a, b)
        local aName = string.lower(a.Name)
        local bName = string.lower(b.Name)
        local aDemon = string.find(aName, "demon", 1, true) and 1 or 0
        local bDemon = string.find(bName, "demon", 1, true) and 1 or 0
        if aDemon ~= bDemon then
            return aDemon > bDemon
        end
        return safeFullName(a) < safeFullName(b)
    end)

    return result, #descendants
end

local function modelRoot(model, humanoid)
    return (humanoid and humanoid.RootPart)
        or model:FindFirstChild("HumanoidRootPart", true)
        or model.PrimaryPart
end

local function describeAttributes(instance, prefix)
    local attributes = safeCall(function()
        return instance:GetAttributes()
    end, nil)

    if not attributes then
        return
    end

    local keys = {}
    for key in pairs(attributes) do
        table.insert(keys, key)
    end
    table.sort(keys)

    if #keys == 0 then
        return
    end

    for _, key in ipairs(keys) do
        local value = attributes[key]
        pushLine(string.format("%s ATTRIBUTE: %s=%s", prefix, tostring(key), tostring(value)))
    end
end

local function inspectBossModel(model, index)
    pushLine(string.rep("=", 66))
    pushLine(string.format("DEMON CANDIDATE %d: %s | class=%s", index, safeFullName(model), model.ClassName))

    local humanoid = model:FindFirstChildOfClass("Humanoid")
    local root = modelRoot(model, humanoid)
    local primary = model.PrimaryPart
    local descendants = safeCall(function()
        return model:GetDescendants()
    end, {})

    local partCount = 0
    local anchoredCount = 0
    local collidableCount = 0
    local touchableCount = 0
    local promptCount = 0
    local remoteCount = 0
    local animationCount = 0
    local valueCount = 0

    for _, item in ipairs(descendants) do
        if item:IsA("BasePart") then
            partCount = partCount + 1
            if item.Anchored then anchoredCount = anchoredCount + 1 end
            if item.CanCollide then collidableCount = collidableCount + 1 end
            if item.CanTouch then touchableCount = touchableCount + 1 end
        elseif item:IsA("ProximityPrompt") or item:IsA("ClickDetector") then
            promptCount = promptCount + 1
        elseif item:IsA("RemoteEvent") or item:IsA("RemoteFunction") then
            remoteCount = remoteCount + 1
        elseif item:IsA("Animation") then
            animationCount = animationCount + 1
        elseif item:IsA("ValueBase") then
            valueCount = valueCount + 1
        end
    end

    pushLine("MODEL: " .. safeFullName(model))
    pushLine(string.format(
        "MODEL COUNTS: descendants=%d BaseParts=%d anchored=%d canCollide=%d canTouch=%d prompts=%d remotes=%d animations=%d values=%d",
        #descendants, partCount, anchoredCount, collidableCount, touchableCount,
        promptCount, remoteCount, animationCount, valueCount
    ))
    pushLine("MODEL ROOT: " .. (root and safeFullName(root) or "not found"))
    pushLine("MODEL ROOT POSITION: " .. safePosition(root))
    pushLine("MODEL PRIMARY PART: " .. (primary and safeFullName(primary) or "none"))

    local boxOK, boxCFrame, boxSize = pcall(function()
        return model:GetBoundingBox()
    end)
    if boxOK and boxCFrame and boxSize then
        pushLine("MODEL BOUNDING BOX: center=" .. safeVector(boxCFrame.Position) .. " size=" .. safeVector(boxSize))
    else
        pushLine("MODEL BOUNDING BOX: unavailable")
    end

    if humanoid then
        pushLine(string.format(
            "HUMANOID: Health=%s MaxHealth=%s DisplayName=%s WalkSpeed=%s JumpPower=%s UseJumpPower=%s Sit=%s PlatformStand=%s State=%s",
            safeNumber(humanoid.Health, 2),
            safeNumber(humanoid.MaxHealth, 2),
            tostring(humanoid.DisplayName),
            safeNumber(humanoid.WalkSpeed, 2),
            safeNumber(humanoid.JumpPower, 2),
            tostring(humanoid.UseJumpPower),
            tostring(humanoid.Sit),
            tostring(humanoid.PlatformStand),
            tostring(safeCall(function() return humanoid:GetState() end, "unknown"))
        ))
        describeAttributes(humanoid, "HUMANOID")

        local animator = humanoid:FindFirstChildOfClass("Animator")
        if animator then
            local tracks = safeCall(function()
                return animator:GetPlayingAnimationTracks()
            end, {})
            pushLine("ACTIVE ANIMATION TRACKS: " .. tostring(#tracks))
            for trackIndex, track in ipairs(tracks) do
                if trackIndex > 20 then
                    pushLine("ACTIVE ANIMATION TRACKS: output capped at 20")
                    break
                end
                local animation = track.Animation
                pushLine(string.format(
                    "TRACK %d: id=%s name=%s time=%s length=%s speed=%s playing=%s priority=%s",
                    trackIndex,
                    animation and tostring(animation.AnimationId) or "n/a",
                    animation and tostring(animation.Name) or "n/a",
                    safeNumber(safeProperty(track, "TimePosition", 0), 2),
                    safeNumber(safeProperty(track, "Length", 0), 2),
                    safeNumber(safeProperty(track, "Speed", 0), 2),
                    tostring(safeProperty(track, "IsPlaying", false)),
                    tostring(safeProperty(track, "Priority", "unknown"))
                ))
            end
        else
            pushLine("ACTIVE ANIMATION TRACKS: Animator not found")
        end
    else
        pushLine("HUMANOID: not found in this model")
    end

    describeAttributes(model, "MODEL")
    if root then
        describeAttributes(root, "ROOT")
        pushLine(string.format(
            "ROOT PHYSICS: Anchored=%s CanCollide=%s CanTouch=%s AssemblyMass=%s LinearVelocity=%s AngularVelocity=%s",
            tostring(root.Anchored),
            tostring(root.CanCollide),
            tostring(root.CanTouch),
            safeNumber(safeProperty(root, "AssemblyMass", 0), 2),
            safeVector(safeProperty(root, "AssemblyLinearVelocity", Vector3.zero)),
            safeVector(safeProperty(root, "AssemblyAngularVelocity", Vector3.zero))
        ))
    end

    local shownParts = 0
    for _, item in ipairs(descendants) do
        if item:IsA("BasePart") then
            shownParts = shownParts + 1
            if shownParts <= 24 then
                pushLine(string.format(
                    "PART %d: %s | size=%s pos=%s anchored=%s collide=%s touch=%s massless=%s",
                    shownParts,
                    safeFullName(item),
                    safeVector(item.Size),
                    safePosition(item),
                    tostring(item.Anchored),
                    tostring(item.CanCollide),
                    tostring(item.CanTouch),
                    tostring(item.Massless)
                ))
            end
        end
    end
    if partCount > 24 then
        pushLine("PART INVENTORY: remaining " .. tostring(partCount - 24) .. " parts omitted from detailed output")
    end

    local shownValues = 0
    for _, item in ipairs(descendants) do
        if item:IsA("ValueBase") then
            shownValues = shownValues + 1
            if shownValues <= 30 then
                pushLine(string.format("VALUE %d: %s | %s=%s", shownValues, safeFullName(item), item.ClassName, tostring(item.Value)))
            end
        end
    end

    local shownAnimations = 0
    for _, item in ipairs(descendants) do
        if item:IsA("Animation") then
            shownAnimations = shownAnimations + 1
            if shownAnimations <= 30 then
                pushLine(string.format("ANIMATION %d: %s | AnimationId=%s", shownAnimations, safeFullName(item), tostring(item.AnimationId)))
            end
        end
    end
end

local function inspectPrompts()
    pushLine(string.rep("=", 66))
    pushLine("PROMPT / CLICK DETECTOR INVENTORY")

    local count = 0
    for _, item in ipairs(Workspace:GetDescendants()) do
        if item:IsA("ProximityPrompt") then
            count = count + 1
            if count <= 100 then
                pushLine(string.format(
                    "PROXIMITY PROMPT %d: %s | ActionText=%s ObjectText=%s Enabled=%s HoldDuration=%s MaxDistance=%s RequiresLineOfSight=%s KeyboardKeyCode=%s",
                    count,
                    safeFullName(item),
                    tostring(item.ActionText),
                    tostring(item.ObjectText),
                    tostring(item.Enabled),
                    safeNumber(item.HoldDuration, 2),
                    safeNumber(item.MaxActivationDistance, 2),
                    tostring(item.RequiresLineOfSight),
                    tostring(item.KeyboardKeyCode)
                ))
            end
        elseif item:IsA("ClickDetector") then
            count = count + 1
            if count <= 100 then
                pushLine(string.format(
                    "CLICK DETECTOR %d: %s | MaxActivationDistance=%s",
                    count,
                    safeFullName(item),
                    safeNumber(item.MaxActivationDistance, 2)
                ))
            end
        end
    end

    pushLine("PROMPT / CLICK DETECTOR TOTAL: " .. tostring(count))
    if count > 100 then
        pushLine("PROMPT INVENTORY: output capped at 100 entries")
    end
end

local function inspectRemotes()
    pushLine(string.rep("=", 66))
    pushLine("REPLICATED REMOTE / BINDABLE INVENTORY (READ-ONLY; NOTHING FIRED)")

    local roots = {
        {name = "ReplicatedStorage", instance = ReplicatedStorage},
        {name = "Workspace", instance = Workspace},
    }
    local total = 0
    local shown = 0
    local cap = 240
    local keywords = {"demon", "boss", "arena", "join", "palm", "skill", "dimension", "world", "attack", "damage"}

    for _, rootInfo in ipairs(roots) do
        for _, item in ipairs(rootInfo.instance:GetDescendants()) do
            local className = item.ClassName
            local isRemote = item:IsA("RemoteEvent") or item:IsA("RemoteFunction")
            local isBindable = item:IsA("BindableEvent") or item:IsA("BindableFunction")

            if isRemote or isBindable then
                total = total + 1
                if shown < cap then
                    shown = shown + 1
                    local lowerName = string.lower(item.Name)
                    local matched = false

                    for _, keyword in ipairs(keywords) do
                        if string.find(lowerName, keyword, 1, true) then
                            matched = true
                            break
                        end
                    end

                    pushLine(string.format(
                        "%s %d: root=%s path=%s | class=%s | keywordMatch=%s",
                        isRemote and "REMOTE" or "BINDABLE",
                        shown,
                        rootInfo.name,
                        safeFullName(item),
                        className,
                        tostring(matched)
                    ))
                end
            end
        end
    end

    pushLine(string.format("REMOTE/BINDABLE TOTAL: %d | entries shown=%d", total, shown))
    if total > shown then
        pushLine("REMOTE INVENTORY: output capped at " .. tostring(cap) .. " entries")
    end
end

local function inspectWorldNames()
    pushLine(string.rep("=", 66))
    pushLine("WORLD OBJECT NAME / ARENA GEOMETRY SEARCH")

    local keywords = {
        "demon", "arena", "boss", "spawn", "join", "clickbox",
        "worldboss", "portal", "dimension", "lava", "boundary"
    }

    local totalMatches = 0
    local shown = 0
    local matchedRoots = {}
    local partMatchesShown = 0

    for _, item in ipairs(Workspace:GetDescendants()) do
        local lowerName = string.lower(item.Name)
        local matched = false

        for _, keyword in ipairs(keywords) do
            if string.find(lowerName, keyword, 1, true) then
                matched = true
                break
            end
        end

        if matched then
            totalMatches = totalMatches + 1
            if shown < 180 then
                shown = shown + 1
                pushLine(string.format("WORLD MATCH %d: %s | class=%s", shown, safeFullName(item), item.ClassName))
            end

            if item:IsA("BasePart") and partMatchesShown < 80 then
                partMatchesShown = partMatchesShown + 1
                pushLine(string.format(
                    "NAMED WORLD PART %d: %s | pos=%s size=%s anchored=%s collide=%s transparency=%s",
                    partMatchesShown,
                    safeFullName(item),
                    safePosition(item),
                    safeVector(item.Size),
                    tostring(item.Anchored),
                    tostring(item.CanCollide),
                    safeNumber(item.Transparency, 2)
                ))
            end

            if item:IsA("Folder") or item:IsA("Model") then
                if string.find(lowerName, "arena", 1, true)
                    or string.find(lowerName, "demon", 1, true)
                    or string.find(lowerName, "boss", 1, true) then
                    matchedRoots[item] = true
                end
            end
        end
    end

    pushLine(string.format("WORLD NAME MATCHES: %d | shown=%d | named parts detailed=%d", totalMatches, shown, partMatchesShown))
    if totalMatches > shown then
        pushLine("WORLD SEARCH: output capped at 180 name matches")
    end

    local rootCount = 0
    for root in pairs(matchedRoots) do
        rootCount = rootCount + 1
        if rootCount <= 12 then
            local childNames = {}
            for _, child in ipairs(root:GetChildren()) do
                table.insert(childNames, child.Name .. " [" .. child.ClassName .. "]")
                if #childNames >= 30 then
                    break
                end
            end

            local descendants = safeCall(function()
                return root:GetDescendants()
            end, {})
            local partCount = 0
            local anchoredCount = 0
            local collidableCount = 0
            local sampleCount = 0

            pushLine("CONTAINER: " .. safeFullName(root) .. " | class=" .. root.ClassName)
            pushLine("CONTAINER DIRECT CHILDREN: " .. table.concat(childNames, " | "))
            for _, item in ipairs(descendants) do
                if item:IsA("BasePart") then
                    partCount = partCount + 1
                    if item.Anchored then anchoredCount = anchoredCount + 1 end
                    if item.CanCollide then collidableCount = collidableCount + 1 end

                    if sampleCount < 12 then
                        sampleCount = sampleCount + 1
                        pushLine(string.format(
                            "CONTAINER PART %d: %s | pos=%s size=%s anchored=%s collide=%s",
                            sampleCount,
                            safeFullName(item),
                            safePosition(item),
                            safeVector(item.Size),
                            tostring(item.Anchored),
                            tostring(item.CanCollide)
                        ))
                    end
                end
            end
            pushLine(string.format(
                "CONTAINER GEOMETRY: descendants=%d parts=%d anchoredParts=%d collidableParts=%d",
                #descendants, partCount, anchoredCount, collidableCount
            ))

            if root:IsA("Model") then
                local boxOK, boxCFrame, boxSize = pcall(function()
                    return root:GetBoundingBox()
                end)
                if boxOK and boxCFrame and boxSize then
                    pushLine("CONTAINER BOUNDING BOX: center=" .. safeVector(boxCFrame.Position) .. " size=" .. safeVector(boxSize))
                end
            end
        end
    end
end

local function inspectPlayer()
    pushLine(string.rep("=", 66))
    pushLine("LOCAL PLAYER / CHARACTER SNAPSHOT")

    if not LocalPlayer then
        pushLine("LOCAL PLAYER: unavailable")
        return
    end

    local character, humanoid, root = getCharacterInfo()
    pushLine("PLAYER: " .. LocalPlayer.Name .. " | UserId=" .. tostring(LocalPlayer.UserId))
    pushLine("CHARACTER: " .. (character and safeFullName(character) or "not spawned"))
    pushLine("PLAYER ROOT: " .. (root and safeFullName(root) or "not found"))
    pushLine("PLAYER POSITION: " .. safePosition(root))

    if humanoid then
        pushLine(string.format(
            "PLAYER HUMANOID: Health=%s MaxHealth=%s WalkSpeed=%s State=%s Sit=%s PlatformStand=%s",
            safeNumber(humanoid.Health, 2),
            safeNumber(humanoid.MaxHealth, 2),
            safeNumber(humanoid.WalkSpeed, 2),
            tostring(safeCall(function() return humanoid:GetState() end, "unknown")),
            tostring(humanoid.Sit),
            tostring(humanoid.PlatformStand)
        ))
    else
        pushLine("PLAYER HUMANOID: not found")
    end

    local dimensionValue = safeCall(function()
        local playerData = LocalPlayer:FindFirstChild("PlayerData")
        if playerData then
            return playerData:FindFirstChild("SpawnDimension", true)
        end
        return nil
    end, nil)

    if dimensionValue and dimensionValue:IsA("ValueBase") then
        pushLine("PLAYER SPAWN DIMENSION: " .. tostring(dimensionValue.Value) .. " | path=" .. safeFullName(dimensionValue))
    else
        pushLine("PLAYER SPAWN DIMENSION: not found under LocalPlayer.PlayerData")
    end
end

local function scanWorld()
    if scanBusy then
        pushLine("SCAN REQUEST IGNORED: a scan is already running")
        return
    end

    scanBusy = true
    setStatus("Scanning Workspace and ReplicatedStorage...")
    pushLine("")
    pushLine("########## DEMON RECON v1 FULL SCAN START ##########")
    pushLine("READ-ONLY MODE: no prompts/remotes/skills are activated.")

    local ok, err = pcall(function()
        inspectPlayer()
        local found, workspaceCount = collectCandidates()
        candidates = found

        pushLine(string.rep("=", 66))
        pushLine(string.format("WORKSPACE INVENTORY: descendants=%d | Demon/BossArena Humanoid candidates=%d", workspaceCount, #found))

        if #found == 0 then
            pushLine("DEMON CANDIDATES: none found by name/path. The boss may be unloaded, named differently, or outside Workspace.")
        else
            for index, model in ipairs(found) do
                inspectBossModel(model, index)
                task.wait()
            end
        end

        inspectWorldNames()
        inspectPrompts()
        inspectRemotes()

        pushLine("########## DEMON RECON v1 FULL SCAN END ##########")
    end)

    if not ok then
        pushLine("SCAN ERROR: " .. tostring(err))
    end

    scanBusy = false
    setStatus("Scan finished. Copy the report and send it back.")
end

local function liveBossSnapshot(model, index, elapsed)
    if not model or not model.Parent then
        pushLine(string.format("WATCH %.1fs: candidate %d no longer exists", elapsed, index))
        return
    end

    local humanoid = model:FindFirstChildOfClass("Humanoid")
    local root = modelRoot(model, humanoid)
    local _, _, playerRoot = getCharacterInfo()

    local distance = "n/a"
    if root and playerRoot then
        distance = safeNumber((root.Position - playerRoot.Position).Magnitude, 1)
    end

    local state = humanoid and safeCall(function()
        return humanoid:GetState()
    end, "unknown") or "no humanoid"

    pushLine(string.format(
        "WATCH %.1fs BOSS %d: name=%s hp=%s/%s pos=%s vel=%s anchored=%s state=%s playerDistance=%s",
        elapsed,
        index,
        model.Name,
        humanoid and safeNumber(humanoid.Health, 1) or "n/a",
        humanoid and safeNumber(humanoid.MaxHealth, 1) or "n/a",
        safePosition(root),
        root and safeVector(safeProperty(root, "AssemblyLinearVelocity", Vector3.zero)) or "n/a",
        root and tostring(root.Anchored) or "n/a",
        tostring(state),
        distance
    ))
end

local function startWatch()
    if watching then
        pushLine("WATCH REQUEST IGNORED: telemetry capture is already running")
        return
    end

    if #candidates == 0 then
        pushLine("WATCH: no cached Demon candidate. Run FULL SCAN first.")
        setStatus("Run FULL SCAN first.")
        return
    end

    watching = true
    watchToken = watchToken + 1
    local myToken = watchToken
    setStatus("Capturing 30-second live telemetry...")
    pushLine("")
    pushLine("########## 30-SECOND LIVE TELEMETRY START ##########")

    task.spawn(function()
        local start = os.clock()
        local lastReport = -1

        while watching and watchToken == myToken and (os.clock() - start) <= 30 do
            local elapsed = os.clock() - start
            local second = math.floor(elapsed)

            if second ~= lastReport then
                lastReport = second

                local _, playerHumanoid, playerRoot = getCharacterInfo()
                pushLine(string.format(
                    "WATCH %.1fs PLAYER: hp=%s/%s pos=%s vel=%s anchored=%s state=%s",
                    elapsed,
                    playerHumanoid and safeNumber(playerHumanoid.Health, 1) or "n/a",
                    playerHumanoid and safeNumber(playerHumanoid.MaxHealth, 1) or "n/a",
                    safePosition(playerRoot),
                    playerRoot and safeVector(safeProperty(playerRoot, "AssemblyLinearVelocity", Vector3.zero)) or "n/a",
                    playerRoot and tostring(playerRoot.Anchored) or "n/a",
                    playerHumanoid and tostring(safeCall(function() return playerHumanoid:GetState() end, "unknown")) or "n/a"
                ))

                for index, model in ipairs(candidates) do
                    if index <= 5 then
                        liveBossSnapshot(model, index, elapsed)
                    end
                end
            end

            task.wait(0.2)
        end

        if watchToken == myToken then
            watching = false
            pushLine("########## 30-SECOND LIVE TELEMETRY END ##########")
            setStatus("Telemetry finished. Copy the report.")
        end
    end)
end

local function stopWatch()
    if not watching then
        pushLine("WATCH: no active telemetry capture")
        return
    end

    watching = false
    watchToken = watchToken + 1
    pushLine("WATCH STOPPED BY USER")
    setStatus("Telemetry stopped.")
end

local function copyReport()
    local report = table.concat(logs, "\n")
    if #report > MAX_REPORT_CHARS then
        report = string.sub(report, #report - MAX_REPORT_CHARS + 1)
        report = "[REPORT TRIMMED TO MOST RECENT " .. tostring(MAX_REPORT_CHARS) .. " CHARACTERS]\n" .. report
    end

    local copied = false
    if type(setclipboard) == "function" then
        copied = safeCall(function()
            setclipboard(report)
            return true
        end, false)
    elseif type(toclipboard) == "function" then
        copied = safeCall(function()
            toclipboard(report)
            return true
        end, false)
    end

    if copied then
        pushLine("REPORT COPIED TO CLIPBOARD.")
    else
        pushLine("CLIPBOARD API NOT AVAILABLE. Report remains visible in this panel and in executor output.")
    end
end

local function makeButton(parent, name, text, position, size, callback)
    local button = Instance.new("TextButton")
    button.Name = name
    button.Size = size
    button.Position = position
    button.BackgroundColor3 = Color3.fromRGB(42, 49, 63)
    button.BorderSizePixel = 0
    button.Text = text
    button.TextColor3 = Color3.fromRGB(240, 243, 248)
    button.TextSize = 13
    button.Font = Enum.Font.GothamSemibold
    button.AutoButtonColor = true
    button.Parent = parent

    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 6)
    corner.Parent = button

    button.Activated:Connect(callback)
    return button
end

local function createGui()
    local old
    local parent

    if type(gethui) == "function" then
        parent = safeCall(function()
            return gethui()
        end, nil)
    end

    if not parent then
        parent = safeCall(function()
            return game:GetService("CoreGui")
        end, nil)
    end

    if not parent and LocalPlayer then
        parent = LocalPlayer:FindFirstChildOfClass("PlayerGui")
    end

    if not parent then
        pushLine("GUI ERROR: no supported UI parent found. Diagnostics will still print to executor output.")
        return
    end

    old = parent:FindFirstChild(GUI_NAME)
    if old then
        old:Destroy()
    end

    gui = Instance.new("ScreenGui")
    gui.Name = GUI_NAME
    gui.ResetOnSpawn = false
    gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    gui.Parent = parent

    local frame = Instance.new("Frame")
    frame.Name = "Main"
    frame.Size = UDim2.new(0, 720, 0, 470)
    frame.Position = UDim2.new(0.5, -360, 0.5, -235)
    frame.BackgroundColor3 = Color3.fromRGB(19, 23, 31)
    frame.BorderSizePixel = 0
    frame.Parent = gui

    local frameCorner = Instance.new("UICorner")
    frameCorner.CornerRadius = UDim.new(0, 10)
    frameCorner.Parent = frame

    local title = Instance.new("TextLabel")
    title.Name = "Title"
    title.Size = UDim2.new(1, -24, 0, 30)
    title.Position = UDim2.new(0, 12, 0, 8)
    title.BackgroundTransparency = 1
    title.Text = "OG AFS | DEMON RECON v1"
    title.TextColor3 = Color3.fromRGB(240, 243, 248)
    title.TextSize = 17
    title.Font = Enum.Font.GothamBold
    title.TextXAlignment = Enum.TextXAlignment.Left
    title.Parent = frame

    statusLabel = Instance.new("TextLabel")
    statusLabel.Name = "Status"
    statusLabel.Size = UDim2.new(1, -24, 0, 20)
    statusLabel.Position = UDim2.new(0, 12, 0, 39)
    statusLabel.BackgroundTransparency = 1
    statusLabel.Text = "Read-only diagnostic. No combat or movement actions."
    statusLabel.TextColor3 = Color3.fromRGB(167, 179, 198)
    statusLabel.TextSize = 11
    statusLabel.Font = Enum.Font.Gotham
    statusLabel.TextXAlignment = Enum.TextXAlignment.Left
    statusLabel.Parent = frame

    makeButton(frame, "ScanButton", "FULL SCAN", UDim2.new(0, 12, 0, 65), UDim2.new(0, 112, 0, 30), scanWorld)
    makeButton(frame, "WatchButton", "WATCH 30S", UDim2.new(0, 132, 0, 65), UDim2.new(0, 112, 0, 30), startWatch)
    makeButton(frame, "StopButton", "STOP WATCH", UDim2.new(0, 252, 0, 65), UDim2.new(0, 112, 0, 30), stopWatch)
    makeButton(frame, "CopyButton", "COPY REPORT", UDim2.new(0, 372, 0, 65), UDim2.new(0, 112, 0, 30), copyReport)
    makeButton(frame, "ClearButton", "CLEAR", UDim2.new(0, 492, 0, 65), UDim2.new(0, 82, 0, 30), clearReport)

    local closeButton = makeButton(frame, "CloseButton", "CLOSE", UDim2.new(1, -82, 0, 65), UDim2.new(0, 70, 0, 30), function()
        stopWatch()
        if gui then
            gui:Destroy()
        end
    end)
    closeButton.BackgroundColor3 = Color3.fromRGB(105, 47, 52)

    scrollFrame = Instance.new("ScrollingFrame")
    scrollFrame.Name = "LogScroll"
    scrollFrame.Position = UDim2.new(0, 12, 0, 106)
    scrollFrame.Size = UDim2.new(1, -24, 1, -118)
    scrollFrame.BackgroundColor3 = Color3.fromRGB(11, 14, 20)
    scrollFrame.BorderSizePixel = 0
    scrollFrame.ScrollBarThickness = 7
    scrollFrame.AutomaticCanvasSize = Enum.AutomaticSize.Y
    scrollFrame.CanvasSize = UDim2.new(0, 0, 0, 0)
    scrollFrame.Parent = frame

    local scrollCorner = Instance.new("UICorner")
    scrollCorner.CornerRadius = UDim.new(0, 6)
    scrollCorner.Parent = scrollFrame

    logLabel = Instance.new("TextLabel")
    logLabel.Name = "LogText"
    logLabel.Position = UDim2.new(0, 8, 0, 8)
    logLabel.Size = UDim2.new(1, -16, 0, 0)
    logLabel.AutomaticSize = Enum.AutomaticSize.Y
    logLabel.BackgroundTransparency = 1
    logLabel.Text = table.concat(logs, "\n")
    logLabel.TextColor3 = Color3.fromRGB(210, 220, 235)
    logLabel.TextSize = 12
    logLabel.Font = Enum.Font.Code
    logLabel.TextWrapped = true
    logLabel.TextXAlignment = Enum.TextXAlignment.Left
    logLabel.TextYAlignment = Enum.TextYAlignment.Top
    logLabel.Parent = scrollFrame
end

pushLine("OG AFS DEMON RECON v1 initialized.")
pushLine("Standalone build. No Broly modules or previous combat code are loaded.")
pushLine("Press FULL SCAN first. Then use WATCH 30S while the Demon is present.")
createGui()

if not gui then
    pushLine("GUI unavailable. You can still run _G.OGAFS_DEMON_RECON_V1.Scan() manually from the executor.")
end

_G.OGAFS_DEMON_RECON_V1 = {
    Scan = scanWorld,
    Watch = startWatch,
    StopWatch = stopWatch,
    Copy = copyReport,
    Clear = clearReport,
    Logs = logs,
}
