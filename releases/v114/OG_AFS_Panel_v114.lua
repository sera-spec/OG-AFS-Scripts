-- OG AFS - Panel v114
-- V114 fixes Broli floor detection and adapts launch clearance to the live boss position.
-- Retains grounded Humanoid movement for the 200-damage death-reset approach.
-- V112 invalidates stale airborne FloorMaterial, then requires stable Humanoid state, floor raycast,
-- expected standing clearance, and low vertical velocity before Normal-mode Palm X.
-- V111 engages Broli movement lock as soon as the live boss is grounded, before player lift.
-- Normal mode descends to ground before Palm Rotation X, verifies player ground contact, then exits after 0.3 seconds.
-- V110 adds a reversible client-side, movement-only Broli freeze for both farm modes.
-- V110 adds Normal-mode Palm Rotation X from 10 studs above Broli, then returns after 0.3 seconds.
-- V109 selects a valid clearance-ring point around live Broli, rechecks after centering, then lifts overhead.
-- Retains Palm Rotation X melee approach, overhead return, and live-boss camera aiming.
-- Retains the 200-damage-per-life threshold, death-reset attempt, respawn detection, and automatic arena rejoin.
-- The Broly join flow uses Workspace.BossArena.ClickBox.Prompt and confirms Workspace.BossArena.PlayerSpawn.
-- It reads the arena center dynamically from Workspace.BossArena.BossSpawn.
-- E -> R -> F remains in an anchored overhead position facing the live Broli root.
-- Palm Rotation is separate: approach melee range, face Broli, cast X, wait, then restore overhead.
-- Camera aim is independent of avatar orientation and is restored when the loop stops.
-- The lift remains unanchored until target capture; the overhead attack hold is anchored.
-- The hold stops on character, dimension, boss, or position failures; there is no HP-percentage cutoff.
-- Client-side CFrame and camera control do not guarantee server acceptance, damage, or immunity.
-- Manual Stop remains available.
-- The height can be adjusted from 20 to 120 studs; the supported range is enforced by the controller.
-- This is local positioning/evasion, not server-side attack cancellation or damage immunity.
-- Retains v73 damage-time Ball/HitPart geometry and compact AoE diagnostics.
-- All diagnostics remain read-only: no remotes, hitbox edits, attack suppression, or protection claims.
-- Existing v69 HitPart, animation, Blast, HitBox, Explosion, and +/-3s diagnostics remain.
-- v69 adds read-only tracking for animation 5065109545, Broli.Head.Blast,
-- MouseIgnore.HitBox, and MouseIgnore.Ball.Explosion.
-- Adds synchronous contact snapshots, aggregated touch logs, and +/-3s damage timelines.
-- v67 adds an always-visible version label in the panel header and versioned startup diagnostics.
-- v66 narrows the read-only Broli AoE trace to the exact Workspace.MouseIgnore.HitPart.
--  1) Tracks HitPart creation, CFrame movement, parent/ancestry changes, and destruction.
--  2) Records position relative to the local player and Broli plus Size/CanTouch/
--     CanCollide/Transparency/Anchored property values and changes.
--  3) Observes Touched events involving the local character without changing collision.
--  4) Tracks only Woosh sounds parented beneath that exact HitPart.
--  5) Retains Action-animation and player-HP correlation; unrelated NPC HitParts are ignored.
--  6) Read-only diagnostics: no remotes invoked, no hitboxes modified, no attacks suppressed.
-- v64 adds a read-only 30-second Broli AoE/animation trace.
--  1) Captures Broli Animator AnimationPlayed events and animation IDs.
--  2) Tracks newly spawned workspace effects (particles, beams, trails, sounds,
--     explosions, and nearby named attack/effect objects).
--  3) On each local player HP loss, logs recent Broli animations/effects and
--     the currently playing Broli animation tracks.
--  4) The trace can run while the local Broli root-freeze test is active.
--  5) No remote is invoked or modified; this does not suppress server-side attacks.
-- v63 retains the reversible client-side Broli root-freeze experiment.
--  1) Temporarily anchors the locally replicated Broli HumanoidRootPart and sets
--     local Humanoid movement properties to zero for 10 seconds.
--  2) Monitors root CFrame drift and whether the Anchored property is overwritten.
--  3) Restores all changed local properties and original assembly velocities.
--  4) Does not claim server-side immobilization or prevent server damage.
-- v61 adds 350/500-stud stationary range tests and complete replicated remote inventory.
--  1) Tests the same idle/no-skill condition at fixed horizontal offsets of 350 or
--     500 studs from Broli's starting root position, 120 studs above the root.
--  2) Holds the resulting world position for 15 seconds, records damage, and restores
--     the original player position/movement state after completion or manual stop.
--  3) Lists every replicated RemoteEvent/RemoteFunction instead of name-filtering them.
--  4) Does not invoke unknown remotes or claim that any client-only object grants godmode.
-- v60 adds controlled idle testing and a read-only client damage/protection surface scan.
--  1) Adds a 15-second stationary hold at the same arena anchor/height as E/R/F,
--     with no skill inputs, to establish whether Broli damages an idle player.
--  2) Adds a read-only inventory of replicated damage/health/attack/shield remotes,
--     related ModuleScripts, and local character protection objects/attributes.
--  3) Does not invoke unknown remotes, hook damage handlers, or claim invulnerability.
--  4) Preserves v59 event-based damage monitoring and existing game systems.
-- v59 adds event-based Broli damage diagnostics without attempting client-side invulnerability.
--  1) Logs each player Humanoid health loss with timestamp, phase, anchored state,
--     player position, Broli distance/position, and Humanoid state.
--  2) Automatically monitors the complete E/R/F loop; a manual 15-second monitor
--     is available when testing outside the loop.
--  3) Separates death, character replacement, missing Humanoid, and missing root stops.
--  4) Corrects the fixed-anchor status text; Palm X remains a manual action.
-- v58 uses the Dimension 2 BossArena scan to set a provisional fixed combat anchor.
--  1) Horizontal center uses BossSpawn X/Z: (-1639.40, -2034.91).
--  2) Combat-plane Y uses the scanned live Broli root Y=860.15; 120 studs above = 980.15.
--  3) E/R/F holds this fixed position and faces straight down, independent of Broli.
--  4) Manual Palm Rotation X approaches Broli and returns to the fixed anchor.
--  5) Keeps scanner, manual stop, no HP percentage cutoff, and all other systems.
-- v47 Portal-aware Dimension Travel:
--  1) Scans Workspace for physical dimension portals, prompts, and click targets.
--  2) Matches destination labels/names/attributes to Dimension 1-6.
--  3) Approaches the matching portal and activates its native prompt/click/touch interaction.
--  4) Verifies travel using PlayerDataClient.Data.SpawnDimension.
--  5) Retains the native GUI travel-menu route as a fallback.
--  6) Adds portal diagnostics so unknown portal hierarchy can be identified safely.
-- v49 Portal confirmation fix:
--  1) Uses the physical portal's own ProximityPrompt parent as the approach point.
--  2) After activating a destination-labelled "Enter Portal" prompt, waits for
--     Main.Category.Frames.Portal.Container.Confirm.
--  3) Confirms only when the portal model and prompt both identify the requested dimension.
--  4) Logs the game's TeleportTo value and confirmation details before confirming.
--  5) Verifies the result through SpawnDimension; it does not guess remote names.
-- v48 Dimension targeting correction:
--  1) Excludes this script's own GUI from native destination/menu searches.
--  2) Restricts destination buttons to Main.Category.Frames.Portal.
--  3) Restricts menu opener searches to Main.Category navigation controls.
--  4) Adds a focused Portal UI tree/Confirm diagnostic and concise portal geometry output.
--  5) Never approaches or activates an unidentified portal part.
--
-- v45 Kurama diagonal aerial skill route:
--  1) Replaces the stationary overhead burst with three offset positions around Kurama.
--  2) E fires from the NorthEast diagonal, R from West, and F from SouthEast.
--  3) Keeps the configurable 150-stud vertical height and adds a horizontal offset.
--  4) Sets the default gap between skill keys to 0.8 seconds.
--  5) Repositions and aims downward before each skill, then restores player/camera state.
--  6) Preserves v44 input fallbacks, HP measurement, and all prior automation features.
-- v43 UI navigation fix:
--  1) Makes the left navigation scrollable on short/mobile screens.
--  2) Moves FRUITS to the second navigation position and highlights it.
--  3) Gives this version a unique ScreenGui name to prevent stale panel confusion.
-- v41 respawn-persistent unified farming:
--  1) Player death no longer disarms unified Auto Boss Farm when repeat mode is armed.
--  2) Waits for a new living character after respawn, then re-equips slot 5.
--  3) Forces a fresh World Boss join interaction after respawn before restarting combat.
--  4) Keeps the unified toggle ON and session metrics continuous across deaths.
--  5) Manual OFF, configured HP emergency stop, unavailable input, and shutdown still stop automation.
-- v40 cooldown regression fix:
--  1) Only scans timer nodes nested under the exact Palm Rotation UI entry.
--  2) Ignores generic Ready/Available labels and unrelated Palm abilities.
--  3) A pre-cast Ready state can no longer reduce the post-cast cooldown to 0.25s.
--  4) Enforces the configured fallback cooldown as a hard minimum lockout.
--  5) A valid UI timer may extend the lockout, but cannot shorten that minimum.
--  6) Preserves v39 four-corner combat, v38 optimizer/FPS, v36 metrics, and unified join.
--  7) Keeps the HP percentage stop disabled by default (0%) with the 0-HP stop intact.
--
-- Stop a previous OGAFS execution before starting this version. This prevents
-- two copies of the boss controller from fighting over the same character.
if getgenv then
    local previousStop = getgenv().OGAFS_Stop
    if type(previousStop) == "function" then
        pcall(previousStop)
    end
end

local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local VirtualUser = game:GetService("VirtualUser")
local TweenService = game:GetService("TweenService")

local LP = Players.LocalPlayer

local THREADS, CONNS = {}, {}
local realTask, realRun = task, RunService
local task = setmetatable({spawn = function(...)
    local t = realTask.spawn(...)
    THREADS[#THREADS + 1] = t
    return t
end}, {__index = realTask})
local RunService = {Heartbeat = {Connect = function(_, fn)
    local c = realRun.Heartbeat:Connect(fn)
    CONNS[#CONNS + 1] = c
    return c
end}}

local STAT_NAMES = {"Strength", "Chakra", "Durability", "Speed", "Agility", "Sword"}
local SHORT_STATS = {
    str = "Strength", stre = "Strength",
    chak = "Chakra", chakra = "Chakra",
    dur = "Durability", dura = "Durability",
    spd = "Speed", spee = "Speed",
    agi = "Agility", agil = "Agility",
    swd = "Sword", sword = "Sword",
}

local STAT_ALIASES = {
    {"physical strength", "Strength"},
    {"phys strength", "Strength"},
    {"physical str", "Strength"},
    {"phys str", "Strength"},
}
for _, sn in ipairs(STAT_NAMES) do
    STAT_ALIASES[#STAT_ALIASES + 1] = {sn:lower(), sn}
end
for short, full in pairs(SHORT_STATS) do
    STAT_ALIASES[#STAT_ALIASES + 1] = {short:lower(), full}
end
table.sort(STAT_ALIASES, function(a, b) return #a[1] > #b[1] end)

local BROLY_V109_AUTO_REJOIN = true

local S = {
    train = { Strength = false, Chakra = false, Durability = false,
              Speed = false, Agility = false, Sword = false },
    trainInterval = 1.0,
    farmOn = false, farmInterval = 0.5, farmName = "",
    boomOn = false, boomInterval = 2.5,
    questAuto = false, questInterval = 1.5,
    questGoal = nil, questGoalLabel = nil, questParsedLabel = nil,
    questFarm = false,
    caseAuto = false, caseInterval = 1.5, caseMaxDistance = 50000,
    caseAttempted = {}, caseStatusLabel = nil,
    fruitAuto = false, fruitInterval = 2.0, fruitMaxDistance = 50000,
    fruitAttempted = {}, fruitStatusLabel = nil, fruitLastWaitLogAt = 0,
    mobAuto = false, mobNameFilter = "", mobMaxHealth = 300,
    mobAttackInterval = 0.75, mobAdaptiveDelay = 0.75,
    mobMaxHitsPerTarget = 80,
    mobMaxDistance = 10000,
    mobSkippedTargets = setmetatable({}, {__mode = "k"}),
    mobNoTargetLogAt = 0, mobStatusLabel = nil, mobToggleSet = nil,
    kuramaAuto = false, kuramaCooldown = 12.0, kuramaCooldownAuto = true,
    kuramaCornerOffset = 500, kuramaCornerInterval = 1.25,
    kuramaMinDistance = 500, kuramaCastDelay = 1.5, kuramaStopHPPercent = 0,
    kuramaEscapeVerifyDelay = 0.18, kuramaEscapeSnapTolerance = 35,
    kuramaAerialSkillsEnabled = true, kuramaAerialHeight = 150, kuramaAerialOffset = 150, kuramaAerialKeyGap = 0.80,
    kuramaAerialSkillsToggleSet = nil,
    kuramaMasterEnabled = false, kuramaState = "OFF", kuramaRuntimeErrorCount = 0,
    kuramaMasterToggleSet = nil, kuramaStatsLabels = {}, kuramaStatsLastUiUpdate = 0,
    kuramaStatusLabel = nil, kuramaToggleSet = nil, kuramaBusy = false,
    kuramaAutoJoin = false, kuramaJoinBusy = false, kuramaJoinEquipSent = false,
    kuramaJoinInterval = 4.0, kuramaJoinToggleSet = nil, kuramaJoinStatusLabel = nil,
    kuramaJoinLastNoTargetLog = 0,
    kuramaRepeatPending = false, kuramaJoinedAwaitingBoss = false,
    kuramaRespawnPending = false, kuramaDeadCharacter = nil,
    kuramaRespawnCharacter = nil, kuramaRespawnCharacterAt = 0,
    kuramaRespawnLastLogAt = 0, kuramaMustRejoinAfterRespawn = false,
    kuramaJoinConfirmedAt = 0, kuramaJoinWaitLogAt = 0,
    kuramaBossMissingSince = 0, kuramaBossMissingLogAt = 0,
    espOn = false, espName = "", espDist = 1500,
    autoSword = true,
    log = {}, logBox = nil, gui = nil,
    statChips = {},
    tpEntries = {},
    gfxToggleSet = nil, gfxStatusLabel = nil, gfxFPSLabel = nil,
    dimensionBusy = false, dimensionStatusLabel = nil,
    brolyLoopOn = false, brolyLoopGeneration = 0, brolyLoopRestore = nil,
    brolyLoopLastStopReason = nil,
    brolyAutoEnabled = false, brolyAutoGeneration = 0, brolyAutoToggleSet = nil, brolyAutoLastWaitLogAt = 0,
    brolyJoinBusy = false, brolyJoinBusyAt = 0, brolyJoinAttemptId = 0,
    brolyLastJoinAttemptAt = 0, brolyNoBossSince = 0,
    brolyRejoinPending = false, brolyArenaLastWaitLogAt = 0,
    brolyLoopPhase = "OFF", brolyDamageMonitor = nil, brolyDamageGeneration = 0,
    brolyFarmMode = "DAMAGE_RESET", brolyRunFarmMode = "DAMAGE_RESET",
    brolyFarmModeStatusLabel = nil, brolyDamageResetModeButton = nil, brolyNormalModeButton = nil,
    brolyIdleTestRestore = nil, brolyReplicationMonitor = nil, brolyNudgeMonitor = nil,
    brolyLocalFreeze = nil, brolyLocalFreezeGeneration = 0,
    brolyCombatFreeze = nil, brolyCombatFreezeGeneration = 0,
    brolyCombatFreezeWaitBoss = nil, brolyCombatFreezeWaitLogAt = 0,
    brolyAoETrace = nil, brolyAoETraceGeneration = 0,
    brolyPalmReadyAt = 0,
    brolyPalmCooldown = 12, brolyPalmCastDelay = 1.5, brolyPalmMeleeDistance = 4,
    brolyDamageTarget = 200, brolyDamageAccumulated = 0,
    brolyAwaitingDeathReset = false,
    brolySkillsEnabled = true, brolyAerialHeight = 60, brolyAerialKeyGap = 0.45,
}

-- Session-only Kurama metrics. These are observational counters; they do not
-- alter damage, cooldowns, or server-side combat validation.
local KS = {
    sessionStartedAt = os.clock(),
    kills = 0,
    totalBossDamage = 0,
    totalCasts = 0,
    successfulCasts = 0,
    unsuccessfulCasts = 0,
    completedRounds = 0,
    totalRoundSeconds = 0,
    totalPlayerHPLost = 0,
    currentFightStartedAt = 0,
    currentFightStartHP = nil,
    currentFightLastPlayerHP = nil,
    currentFightPlayerHPLost = 0,
    currentFightDamage = 0,
    currentFightCasts = 0,
    currentFightLastBossHP = nil,
    lastRoundDamage = 0,
    lastRoundSeconds = 0,
    lastBossRef = nil,
    lastCooldownSource = "not scanned",
    lastCooldownSeconds = nil,
    lastDamage = 0,
}

local function getStatFunc()
    local rsp = ReplicatedStorage:FindFirstChild("RSPackage")
    local ev = rsp and rsp:FindFirstChild("Events")
    return ev and ev:FindFirstChild("StatFunction")
end

local function getGenEvent()
    local rsp = ReplicatedStorage:FindFirstChild("RSPackage")
    local ev = rsp and rsp:FindFirstChild("Events")
    return ev and ev:FindFirstChild("GeneralEvent")
end

local function getGF()
    local rsp = ReplicatedStorage:FindFirstChild("RSPackage")
    local ev = rsp and rsp:FindFirstChild("Events")
    return ev and ev:FindFirstChild("GeneralFunction")
end

local function getPlayerData()
    local pd = ReplicatedStorage:FindFirstChild("Client")
    pd = pd and pd:FindFirstChild("Game")
    pd = pd and pd:FindFirstChild("Interface")
    pd = pd and pd:FindFirstChild("PlayerDataClient")
    if not pd then return nil end
    local ok, mod = pcall(require, pd)
    if ok and type(mod) == "table" and type(mod.Data) == "table" then return mod.Data end
    return nil
end

local function getSwordsModule()
    local d = ReplicatedStorage:FindFirstChild("Dictionaries")
    local s = d and d:FindFirstChild("Swords")
    if not s then return nil end
    local ok, mod = pcall(require, s)
    if ok and type(mod) == "table" then return mod end
    return nil
end

local function addLog(s)
    local line = tostring(s)
    S.log[#S.log + 1] = line
    if #S.log > 600 then
        local t = {}
        for i = #S.log - 400, #S.log do t[#t + 1] = S.log[i] end
        S.log = t
    end
    print("[OGAFS] " .. line)
end

task.spawn(function()
    while true do
        task.wait(0.3)
        if S.logBox and S.logBox.Parent then
            pcall(function()
                local first = math.max(1, #S.log - 20)
                local visible = {}
                for i = first, #S.log do
                    visible[#visible + 1] = " " .. tostring(S.log[i]):sub(1, 58)
                end
                S.logBox.Text = table.concat(visible, "\n")
            end)
        end
    end
end)

local function hrp()
    local c = LP.Character
    return c and c:FindFirstChild("HumanoidRootPart")
end

local function fmt(v)
    if type(v) ~= "number" then return tostring(v) end
    if v >= 1e27 then return string.format("%.2foc", v / 1e27) end
    if v >= 1e24 then return string.format("%.2fSp", v / 1e24) end
    if v >= 1e18 then return string.format("%.2fQn", v / 1e18) end
    if v >= 1e15 then return string.format("%.2fqd", v / 1e15) end
    if v >= 1e12 then return string.format("%.2fT", v / 1e12) end
    if v >= 1e9 then return string.format("%.2fB", v / 1e9) end
    if v >= 1e6 then return string.format("%.2fM", v / 1e6) end
    if v >= 1e3 then return string.format("%.1fK", v / 1e3) end
    return tostring(math.floor(v * 100) / 100)
end

local function parseNum(s)
    if not s then return nil end
    s = tostring(s):gsub(",", "")
    local num, suf = s:match("([%d%.]+)%s*([%a]*)")
    if not num then return nil end
    local v = tonumber(num)
    if not v then return nil end
    local u = (suf or ""):lower()
    if u == "k" then v = v * 1e3
    elseif u == "m" then v = v * 1e6
    elseif u == "b" then v = v * 1e9
    elseif u == "t" then v = v * 1e12
    elseif u == "qd" then v = v * 1e15
    elseif u == "qn" then v = v * 1e18
    elseif u == "sp" then v = v * 1e24
    elseif u == "oc" then v = v * 1e27
    end
    return v
end

local function parseProgressPair(s)
    if not s then return nil, nil end
    local currentRaw, targetRaw = tostring(s):match(
        "([%d,%.]+%s*[%a]*)%s*/%s*([%d,%.]+%s*[%a]*)"
    )
    if not currentRaw or not targetRaw then return nil, nil end
    return parseNum(currentRaw), parseNum(targetRaw)
end

local function getPads(statName)
    local mi = Workspace:FindFirstChild("MouseIgnore")
    local out = {}
    if not mi then return out end
    for _, d in ipairs(mi:GetChildren()) do
        if d:IsA("BasePart") and d.Name == statName then
            out[#out + 1] = d
        end
    end
    return out
end

local function padInfo(pad)
    local req, mult, area = nil, nil, nil
    local r = pad:FindFirstChild("Requires")
    if r and r:IsA("ValueBase") and type(r.Value) == "number" then req = r.Value end
    local m = pad:FindFirstChild("Multiply")
    if m and m:IsA("ValueBase") and type(m.Value) == "number" then mult = m.Value end
    local a = pad:FindFirstChild("AreaName")
    if a and a:IsA("ValueBase") then area = tostring(a.Value) end
    return {pad = pad, req = req, mult = mult, area = area}
end

local function deepScan(tbl, depth, out, seen)
    if type(tbl) ~= "table" or depth > 3 then return end
    if seen[tbl] then return end
    seen[tbl] = true
    local n = 0
    for k, v in pairs(tbl) do
        n = n + 1
        if n > 300 then break end
        if type(k) == "string" then
            local kl = k:lower()
            for _, sn in ipairs(STAT_NAMES) do
                if kl:find(sn:lower(), 1, true) and type(v) == "number" then
                    out[sn] = math.max(out[sn] or 0, v)
                end
            end
        end
        if type(v) == "table" then deepScan(v, depth + 1, out, seen) end
    end
end

local function tryReadStats()
    local found = {}
    local d = getPlayerData()
    if d and type(d.Stats) == "table" then
        for _, sn in ipairs(STAT_NAMES) do
            local entry = d.Stats[sn]
            if type(entry) == "table" and type(entry[1]) == "number" then
                found[sn] = entry[1]
            end
        end
    end

    local function allStatsFound()
        for _, sn in ipairs(STAT_NAMES) do
            if found[sn] == nil then return false end
        end
        return true
    end

    if not allStatsFound() then
        local pg = LP:FindFirstChild("PlayerGui")
        if pg then
            local n = 0
            for _, dd in ipairs(pg:GetDescendants()) do
                n = n + 1
                if n > 4000 then break end
                local okT, txt = pcall(function()
                    if dd:IsA("TextLabel") or dd:IsA("TextButton") or dd:IsA("TextBox") then
                        return dd.Text
                    end
                end)
                if okT and txt and #txt > 0 and #txt < 60 and not (S.gui and dd:IsDescendantOf(S.gui)) then
                    local low = txt:lower()
                    for _, sn in ipairs(STAT_NAMES) do
                        if found[sn] == nil then
                            local idx = low:find(sn:lower(), 1, true)
                            if idx then
                                local rest = txt:sub(1, idx - 1) .. " " .. txt:sub(idx + #sn)
                                local v = parseNum(rest)
                                if v and v > 0 then found[sn] = v end
                            end
                        end
                    end
                end
            end
        end
    end

    local function grab(container)
        if not container then return end
        local okA, attrs = pcall(function() return container:GetAttributes() end)
        if okA and type(attrs) == "table" then
            for k, v in pairs(attrs) do
                if type(v) == "number" then
                    for _, sn in ipairs(STAT_NAMES) do
                        if found[sn] == nil and tostring(k):lower():find(sn:lower(), 1, true) then
                            found[sn] = v
                        end
                    end
                end
            end
        end
        local okC, kids = pcall(function() return container:GetChildren() end)
        if okC then
            for _, c in ipairs(kids) do
                if c:IsA("ValueBase") and type(c.Value) == "number" then
                    for _, sn in ipairs(STAT_NAMES) do
                        if found[sn] == nil and c.Name:lower():find(sn:lower(), 1, true) then
                            found[sn] = c.Value
                        end
                    end
                end
            end
        end
    end

    if not allStatsFound() then
        grab(LP)
        grab(LP.Character)
    end
    if not allStatsFound() then
        local rsp = ReplicatedStorage:FindFirstChild("RSPackage")
        if rsp then
            local vs = rsp:FindFirstChild("VariableStorage")
            local mods = {}
            if vs then
                mods[#mods + 1] = vs:FindFirstChild("RSService")
                mods[#mods + 1] = vs:FindFirstChild("ServicesModule")
            end
            mods[#mods + 1] = rsp:FindFirstChild("ReplicaController")
            for _, mod in ipairs(mods) do
                if mod and mod:IsA("ModuleScript") then
                    local ok, res = pcall(require, mod)
                    if ok and type(res) == "table" then
                        local extra = {}
                        deepScan(res, 0, extra, {})
                        for sn, value in pairs(extra) do
                            if found[sn] == nil then found[sn] = value end
                        end
                    end
                end
            end
        end
    end
    return found
end

local statsCache = {t = -999, vals = {}}
local function readStatsCached()
    if os.clock() - statsCache.t < 2 then return statsCache.vals end
    local ok, vals = pcall(tryReadStats)
    statsCache = {t = os.clock(), vals = (ok and type(vals) == "table") and vals or {}}
    return statsCache.vals
end

local padChoice = {}

local function chooseBestPad(stat, force)
    local cache = padChoice[stat]
    if not force and cache and os.clock() - cache.t < 5 and cache.pad and cache.pad.Parent then
        return cache.pad, cache
    end
    if force then statsCache.t = -999 end
    local pads = getPads(stat)
    if #pads == 0 then padChoice[stat] = nil; return nil end
    local infos = {}
    for _, p in ipairs(pads) do infos[#infos + 1] = padInfo(p) end
    local cur = readStatsCached()[stat] or 0
    local qualified, rest = {}, {}
    for _, inf in ipairs(infos) do
        if inf.req and inf.req <= cur + 0.5 then
            qualified[#qualified + 1] = inf
        else
            rest[#rest + 1] = inf
        end
    end
    local chosen, why
    if #qualified > 0 then
        table.sort(qualified, function(a, b)
            if a.req ~= b.req then return a.req > b.req end
            return (a.mult or 0) > (b.mult or 0)
        end)
        chosen = qualified[1]
        why = string.format("req %s <= cur %s", fmt(chosen.req), fmt(cur))
    elseif #rest > 0 then
        table.sort(rest, function(a, b)
            local ar = a.req or math.huge
            local br = b.req or math.huge
            return ar < br
        end)
        chosen = rest[1]
        why = string.format("starter - lowest req %s (cur %s)",
            chosen.req and fmt(chosen.req) or "?", fmt(cur))
    else
        chosen = infos[1]
        why = "no pad info"
    end
    local res = {t = os.clock(), pad = chosen.pad, req = chosen.req,
                 mult = chosen.mult, area = chosen.area, why = why, cur = cur}
    padChoice[stat] = res
    return chosen.pad, res
end

local function nearestDummy(maxDist, filter)
    local dums = Workspace:FindFirstChild("Dummies")
    if not dums then return nil end
    local h = hrp()
    if not h then return nil end
    local best, bestD = nil, maxDist or 1500
    for _, d in ipairs(dums:GetChildren()) do
        if d:IsA("Model") and d:FindFirstChildOfClass("Humanoid") then
            if filter == "" or d.Name:lower():find(filter:lower(), 1, true) then
                local r = d:FindFirstChild("HumanoidRootPart")
                local hum = d:FindFirstChildOfClass("Humanoid")
                if r and hum and hum.Health > 0 then
                    local dist = (r.Position - h.Position).Magnitude
                    if dist < bestD then best, bestD = d, dist end
                end
            end
        end
    end
    return best
end

local function nearestQuestTarget(maxDist, filter)
    local h = hrp()
    if not h then return nil end
    local folders = {}
    local dummies = Workspace:FindFirstChild("Dummies")
    if dummies then folders[#folders + 1] = dummies end
    local scriptable = Workspace:FindFirstChild("Scriptable")
    local spawned = scriptable and scriptable:FindFirstChild("SpawnedMobs")
    if spawned then folders[#folders + 1] = spawned end
    local npcs = Workspace:FindFirstChild("NPCs")
    if npcs then folders[#folders + 1] = npcs end

    local best, bestD = nil, maxDist or 2000
    local wanted = (filter or ""):lower()
    for _, folder in ipairs(folders) do
        for _, model in ipairs(folder:GetChildren()) do
            if model:IsA("Model") then
                local hum = model:FindFirstChildOfClass("Humanoid")
                local root = model:FindFirstChild("HumanoidRootPart") or model.PrimaryPart
                local nameMatch = wanted == "" or model.Name:lower():find(wanted, 1, true)
                if hum and hum.Health > 0 and root and root:IsA("BasePart") and nameMatch then
                    local dist = (root.Position - h.Position).Magnitude
                    if dist < bestD then best, bestD = model, dist end
                end
            end
        end
    end
    return best
end

local function swordHitPart()
    local char = LP.Character
    if not char then return nil end
    local sw = char:FindFirstChild("SWORD", true)
    if not sw then return nil end
    local hp = sw:FindFirstChild("HitPart", true)
    if hp and hp:IsA("BasePart") then return hp end
    return nil
end

local function touchPart(a, b)
    if not (a and b and firetouchinterest) then return end
    pcall(function()
        firetouchinterest(a, b, 0)
        task.wait(0.03)
        firetouchinterest(a, b, 1)
    end)
end

local function trainSwordViaDummy()
    local dummy = nearestDummy(6000, "")
    if not dummy then return false end
    local h = hrp()
    local root = dummy:FindFirstChild("HumanoidRootPart") or dummy.PrimaryPart
    if not (h and root) then return false end
    if (h.Position - root.Position).Magnitude > 6 then
        h.Anchored = false
        h.CFrame = CFrame.new(root.Position + Vector3.new(0, 0, 4))
    end
    h.CFrame = CFrame.lookAt(h.Position, root.Position)
    local hp = swordHitPart()
    if hp then
        for _, nm in ipairs({"HumanoidRootPart", "UpperTorso", "LowerTorso", "Head"}) do
            local p = dummy:FindFirstChild(nm)
            if p and p:IsA("BasePart") then touchPart(hp, p) end
        end
    end
    local ge = getGenEvent()
    if ge then pcall(function() ge:FireServer("SpecialAction", {Request = "Click"}) end) end
    return true
end

local function bestOwnedSword()
    local d = getPlayerData()
    if not d or type(d.SwordID) ~= "table" then return nil end
    local mod = getSwordsModule()
    if not mod or type(mod.Stats) ~= "table" then return nil end
    local best, bestMult = nil, -1
    for name, st in pairs(mod.Stats) do
        if type(st) == "table" and type(st.Multiplier) == "number" then
            local id = st.ID and tostring(st.ID)
            if id then
                local owned = d.SwordID[id] or d.SwordID[tonumber(id)]
                if owned and st.Multiplier > bestMult then
                    best = {name = name, id = id, mult = st.Multiplier}
                    bestMult = st.Multiplier
                end
            end
        end
    end
    return best
end

local lastEquipTry = 0
local function equipBestSword(forceLog)
    local best = bestOwnedSword()
    if not best then return nil end
    local d = getPlayerData()
    local cur = d and d.Sword
    if cur == best.name and not forceLog then return best end
    if os.clock() - lastEquipTry < 1.5 then return best end
    lastEquipTry = os.clock()
    local gf = getGF()
    if not gf then return best end
    local ok, res = pcall(function() return gf:InvokeServer("ES", best.id) end)
    addLog(string.format("auto sword -> %s (x%s) ok=%s res=%s", best.name, fmt(best.mult), tostring(ok), tostring(res)))
    return best
end

task.spawn(function()
    while true do
        task.wait(5)
        if S.autoSword then pcall(equipBestSword) end
    end
end)

local function tpBestForStat(stat)
    if stat == "Sword" then
        local dummy = nearestDummy(6000, "")
        local h0 = hrp()
        if dummy and h0 then
            local r = dummy:FindFirstChild("HumanoidRootPart") or dummy.PrimaryPart
            if r then
                h0.Anchored = false
                h0.CFrame = CFrame.new(r.Position + Vector3.new(0, 0, 4))
                addLog("TP Sword -> nearest dummy (no Sword pad)")
                return true
            end
        end
        addLog("no dummies for Sword")
        return false
    end
    local pad, info = chooseBestPad(stat, true)
    if not pad then addLog("no pads for " .. stat); return false end
    local h = hrp()
    if h then
        h.Anchored = false
        h.CFrame = CFrame.new(pad.Position + Vector3.new(0, 2.5, 0))
    else
        addLog("TP failed: HumanoidRootPart missing")
        return false
    end
    addLog(string.format("TP best %s [%s x%s] @(%.0f,%.0f,%.0f) req=%s cur=%s [%s]",
        stat, tostring(info.area), tostring(info.mult),
        pad.Position.X, pad.Position.Y, pad.Position.Z,
        info.req and fmt(info.req) or "?",
        info.cur and fmt(info.cur) or "?",
        info.why))
    return true
end

local function scanPadTiers()
    addLog("== PAD TIERS SCAN ==")
    local cur = readStatsCached()
    for _, stat in ipairs(STAT_NAMES) do
        local pads = getPads(stat)
        if #pads > 0 then
            local cs = cur[stat] or 0
            addLog(string.format("%s pads: %d | cur=%s", stat, #pads, fmt(cs)))
            local infos = {}
            for _, p in ipairs(pads) do infos[#infos + 1] = padInfo(p) end
            table.sort(infos, function(a, b)
                return (a.req or math.huge) < (b.req or math.huge)
            end)
            for i, inf in ipairs(infos) do
                local p = inf.pad
                local ok = inf.req and inf.req <= cs + 0.5
                addLog(string.format("  #%d [%s x%s] @(%.0f,%.0f,%.0f) req=%s %s",
                    i, tostring(inf.area), tostring(inf.mult),
                    p.Position.X, p.Position.Y, p.Position.Z,
                    inf.req and fmt(inf.req) or "?",
                    ok and "ELIGIBLE" or ""))
            end
        else
            addLog(stat .. " pads: 0" .. (stat == "Sword" and " (trains via Dummies)" or ""))
        end
    end
end

local function trainOnce(statName)
    if statName == "Sword" then
        if S.autoSword then equipBestSword() end
        return trainSwordViaDummy()
    end
    local f = getStatFunc()
    if not f then
        addLog("train " .. statName .. " ERR: StatFunction missing")
        return false
    end
    local ok, ret = pcall(function() return f:InvokeServer("Stat", statName) end)
    addLog(string.format("train %s -> %s", statName, ok and tostring(ret) or ("ERR " .. tostring(ret))))
    return ok
end

-- Normal stat training yields while Auto Quest controls movement.
task.spawn(function()
    while true do
        if S.questAuto or S.caseAuto or S.fruitAuto or S.mobAuto or S.kuramaAuto or S.kuramaAutoJoin or S.brolyAutoEnabled then
            task.wait(0.4)
        else
            local any = false
            for _, stat in ipairs(STAT_NAMES) do
                if S.train[stat] then
                    any = true
                    if stat == "Sword" then
                        if S.autoSword then equipBestSword() end
                        trainSwordViaDummy()
                    else
                        local pad = chooseBestPad(stat)
                        if pad then
                            local h = hrp()
                            if h and (h.Position - pad.Position).Magnitude > 20 then
                                h.Anchored = false
                                h.CFrame = CFrame.new(pad.Position + Vector3.new(0, 2.5, 0))
                            end
                        end
                        trainOnce(stat)
                    end
                    task.wait(S.trainInterval)
                end
            end
            if not any then task.wait(0.3) end
        end
    end
end)

local function farmOnce(questMode)
    local dummy
    if questMode then
        dummy = nearestQuestTarget(2000, S.farmName)
    else
        dummy = nearestDummy(2000, S.farmName)
    end
    if not dummy then return false end
    local h = hrp()
    local root = dummy:FindFirstChild("HumanoidRootPart") or dummy.PrimaryPart
    if not (h and root) then return false end
    if (h.Position - root.Position).Magnitude > 6 then
        h.Anchored = false
        h.CFrame = CFrame.new(root.Position + Vector3.new(0, 0, 4))
    end
    h.CFrame = CFrame.lookAt(h.Position, root.Position)
    local hp = swordHitPart()
    if hp then
        for _, nm in ipairs({"HumanoidRootPart", "UpperTorso", "LowerTorso", "Head"}) do
            local p = dummy:FindFirstChild(nm)
            if p and p:IsA("BasePart") then touchPart(hp, p) end
        end
    end
    local ge = getGenEvent()
    if ge then pcall(function() ge:FireServer("SpecialAction", {Request = "Click"}) end) end
    return true
end

-- ============ SPAWNED MOB DIAGNOSTICS ============
-- v21: the game's visible mob HP can differ from Humanoid.Health.
-- Read a health fraction or custom health ValueBase under the mob first.
-- Humanoid.Health is retained as a fallback and is explicitly marked as such.
local function getSpawnedMobsFolder()
    local scriptable = Workspace:FindFirstChild("Scriptable")
    return scriptable and scriptable:FindFirstChild("SpawnedMobs")
end

local function getMobHumanoid(model)
    if not model or not model:IsA("Model") then return nil end
    return model:FindFirstChildOfClass("Humanoid")
        or model:FindFirstChildWhichIsA("Humanoid", true)
end

local function getMobRoot(model)
    if not model or not model:IsA("Model") then return nil end
    local root = model:FindFirstChild("HumanoidRootPart") or model.PrimaryPart
    if root and root:IsA("BasePart") then return root end
    return model:FindFirstChildWhichIsA("BasePart", true)
end

local function parseMobHealthFraction(raw)
    if type(raw) ~= "string" then return nil end
    raw = raw:gsub("<[^>]->", ""):gsub("[%c]", " ")
    local currentRaw, maxRaw = raw:match(
        "([%d,%.]+%s*[%a]*)%s*/%s*([%d,%.]+%s*[%a]*)"
    )
    if not currentRaw or not maxRaw then return nil end
    local current, maximum = parseNum(currentRaw), parseNum(maxRaw)
    if not current or not maximum or maximum <= 0 or current < 0 then
        return nil
    end
    return current, maximum
end

local function getMobHealthSnapshot(model)
    local hum = getMobHumanoid(model)
    local best = nil
    local ok, descendants = pcall(function() return model:GetDescendants() end)

    if ok then
        for _, d in ipairs(descendants) do
            if d:IsA("TextLabel") or d:IsA("TextButton") or d:IsA("TextBox") then
                local current, maximum = parseMobHealthFraction(tostring(d.Text or ""))
                if current and maximum then
                    local lowerName = d.Name:lower()
                    local priority = 5
                    if lowerName == "health" or lowerName == "hp" then
                        priority = 8
                    elseif lowerName:find("health", 1, true) or lowerName:find("hp", 1, true) then
                        priority = 7
                    elseif d.Parent and (d.Parent.Name:lower():find("health", 1, true)
                        or d.Parent.Name:lower():find("info", 1, true)) then
                        priority = 6
                    end
                    if not best or priority > best.priority then
                        best = {
                            current = current,
                            maximum = maximum,
                            source = "UI " .. d:GetFullName(),
                            raw = tostring(d.Text),
                            priority = priority,
                            isDisplay = true,
                        }
                    end
                end
            elseif d:IsA("ValueBase") and type(d.Value) == "number" then
                local n = d.Name:lower()
                if n == "health" or n == "currenthealth" or n == "hp" then
                    local maxObj = model:FindFirstChild("MaxHealth", true)
                        or model:FindFirstChild("MaxHP", true)
                    local maximum = maxObj and maxObj:IsA("ValueBase")
                        and type(maxObj.Value) == "number" and maxObj.Value or nil
                    if maximum and maximum > 0 and (not best or best.priority < 3) then
                        best = {
                            current = d.Value,
                            maximum = maximum,
                            source = "ValueBase " .. d:GetFullName(),
                            raw = tostring(d.Value) .. "/" .. tostring(maximum),
                            priority = 3,
                            isDisplay = true,
                        }
                    end
                end
            end
        end
    end

    if best then return best end
    if hum then
        return {
            current = hum.Health,
            maximum = hum.MaxHealth,
            source = "Humanoid.Health (fallback only)",
            raw = tostring(hum.Health) .. "/" .. tostring(hum.MaxHealth),
            isDisplay = false,
        }
    end
    return nil
end

local function mobHealthSummary(model)
    local snap = getMobHealthSnapshot(model)
    local hum = getMobHumanoid(model)
    local humText = hum and string.format(" Humanoid=%s/%s", fmt(hum.Health), fmt(hum.MaxHealth)) or " Humanoid=missing"
    if not snap then return "HP=unreadable" .. humText end
    return string.format("HP=%s/%s source=%s%s",
        fmt(snap.current), fmt(snap.maximum), snap.source, humText)
end

local function logMobHealthSources(model)
    local count = 0
    for _, d in ipairs(model:GetDescendants()) do
        if d:IsA("TextLabel") or d:IsA("TextButton") or d:IsA("TextBox") then
            local raw = tostring(d.Text or "")
            local lowerName = d.Name:lower()
            if raw:find("/", 1, true) or lowerName:find("health", 1, true)
                or lowerName == "hp" then
                addLog(string.format("MOBS HP SOURCE: %s text=%q", d:GetFullName(), raw:sub(1, 90)))
                count = count + 1
                if count >= 12 then break end
            end
        elseif d:IsA("ValueBase") then
            local lowerName = d.Name:lower()
            if lowerName:find("health", 1, true) or lowerName == "hp" then
                addLog(string.format("MOBS HP VALUE: %s value=%s", d:GetFullName(), tostring(d.Value)))
                count = count + 1
                if count >= 12 then break end
            end
        end
    end
    if count == 0 then addLog("MOBS HP SOURCE: no health text/value objects found under target model") end
end

local function collectSpawnedMobModels()
    local folder = getSpawnedMobsFolder()
    local models, seen = {}, {}
    if not folder then return models, nil end

    for _, d in ipairs(folder:GetDescendants()) do
        if d:IsA("Model") and not seen[d] then
            local hum = getMobHumanoid(d)
            local root = getMobRoot(d)
            if hum and root then
                seen[d] = true
                models[#models + 1] = d
            end
        end
    end

    for _, d in ipairs(folder:GetChildren()) do
        if d:IsA("Model") and not seen[d] then
            local hum = getMobHumanoid(d)
            local root = getMobRoot(d)
            if hum and root then
                seen[d] = true
                models[#models + 1] = d
            end
        end
    end

    return models, folder
end

local function nearestSpawnedMob(maxDist, requireDisplayHealth, maxHealth, nameFilter, skipped, preferLowHP)
    local h = hrp()
    if not h then return nil end

    local models = collectSpawnedMobModels()
    local limit = maxDist or 10000
    local nearest, nearestDist = nil, limit
    local lowHPBest, lowHPDist, lowHPValue = nil, math.huge, math.huge
    local priorityRadius = math.min(limit, 1200)
    local wanted = tostring(nameFilter or ""):lower()
    local hpCap = tonumber(maxHealth) or 0

    for _, model in ipairs(models) do
        if not (skipped and skipped[model])
            and (wanted == "" or model.Name:lower():find(wanted, 1, true)) then
            local hum = getMobHumanoid(model)
            local root = getMobRoot(model)
            local snap = getMobHealthSnapshot(model)
            local hasDisplay = snap and snap.isDisplay == true
            local alive

            -- The visible custom HP display is authoritative for these mobs.
            if hasDisplay then
                alive = snap.current > 0
            elseif requireDisplayHealth then
                alive = false
            else
                alive = hum and hum.Health > 0
            end

            local hpAllowed = hpCap <= 0 or (hasDisplay and snap.maximum <= hpCap)
            if alive and hpAllowed and root and root.Parent then
                local dist = (root.Position - h.Position).Magnitude
                if dist < nearestDist then
                    nearest, nearestDist = model, dist
                end

                -- Auto grinder prefers the lowest current HP among targets
                -- in the nearby priority radius; this reduces hits per kill.
                if preferLowHP and hasDisplay and dist <= priorityRadius then
                    if snap.current < lowHPValue
                        or (snap.current == lowHPValue and dist < lowHPDist) then
                        lowHPBest, lowHPDist, lowHPValue = model, dist, snap.current
                    end
                end
            end
        end
    end

    if preferLowHP and lowHPBest then
        return lowHPBest, lowHPDist
    end
    return nearest, nearestDist
end

local function scanSpawnedMobs()
    addLog("== SPAWNED MOB SCAN v24 ==")
    local models, folder = collectSpawnedMobModels()
    if not folder then
        addLog("Workspace.Scriptable.SpawnedMobs NOT FOUND")
        return
    end
    addLog("folder=" .. folder:GetFullName()
        .. " directChildren=" .. #folder:GetChildren()
        .. " descendants=" .. #folder:GetDescendants()
        .. " humanoidModels=" .. #models)

    local h = hrp()
    local rows = {}
    for _, model in ipairs(models) do
        local hum = getMobHumanoid(model)
        local root = getMobRoot(model)
        local snap = getMobHealthSnapshot(model)
        if hum and root then
            local dist = h and (root.Position - h.Position).Magnitude or math.huge
            rows[#rows + 1] = {model = model, hum = hum, root = root, dist = dist, snap = snap}
        end
    end
    table.sort(rows, function(a, b) return a.dist < b.dist end)

    for i = 1, math.min(35, #rows) do
        local row = rows[i]
        local hpText = row.snap and string.format("%s/%s [%s]",
            fmt(row.snap.current), fmt(row.snap.maximum), row.snap.isDisplay and "display" or "Humanoid fallback") or "unreadable"
        addLog(string.format(
            "#%d %s HP=%s Humanoid=%s/%s dist=%s root=%s path=%s",
            i, row.model.Name, hpText,
            fmt(row.hum.Health), fmt(row.hum.MaxHealth),
            row.dist < math.huge and fmt(row.dist) or "?",
            row.root.Name, row.model:GetFullName()))
    end
    if #rows == 0 then addLog("No mob models with Humanoid + BasePart root found") end
end

local function teleportToNearestSpawnedMob()
    local model, dist = nearestSpawnedMob(10000)
    if not model then
        addLog("MOBS TP: no living spawned mobs found within 10,000 studs")
        return false
    end
    local root, h = getMobRoot(model), hrp()
    if not (root and h) then
        addLog("MOBS TP: character root or mob root missing")
        return false
    end
    h.Anchored = false
    h.CFrame = CFrame.new(root.Position + Vector3.new(0, 0, 4))
    h.CFrame = CFrame.lookAt(h.Position, root.Position)
    addLog(string.format("MOBS TP: %s %s dist=%s", model.Name, mobHealthSummary(model), fmt(dist or 0)))
    return true
end

local mobTestBusy = false
local function testOneSpawnedMobHit()
    if mobTestBusy then
        addLog("MOBS TEST: already running")
        return false
    end
    mobTestBusy = true

    local ok, err = pcall(function()
        local model, dist = nearestSpawnedMob(10000)
        if not model then
            addLog("MOBS TEST: no living spawned mob found")
            return
        end
        local hum, root, h = getMobHumanoid(model), getMobRoot(model), hrp()
        local ge, sf = getGenEvent(), getStatFunc()
        if not (hum and root and h) then
            addLog("MOBS TEST: missing Humanoid, BasePart root, or player root")
            return
        end
        if not (ge and sf) then
            addLog("MOBS TEST: GeneralEvent or StatFunction missing")
            return
        end

        local before = getMobHealthSnapshot(model)
        addLog(string.format("MOBS TEST TARGET: %s %s initialDist=%s",
            model.Name, mobHealthSummary(model), fmt(dist or 0)))
        if not before or not before.isDisplay then
            addLog("MOBS TEST WARNING: no custom display-health source found; Humanoid.Health may not reflect the visible bar")
            logMobHealthSources(model)
        end

        h.Anchored = false
        h.CFrame = CFrame.new(root.Position + Vector3.new(0, 0, 4))
        h.CFrame = CFrame.lookAt(h.Position, root.Position)
        task.wait(0.2)
        local liveDist = (h.Position - root.Position).Magnitude
        if liveDist > 8 then
            addLog("MOBS TEST ABORT: target still out of range dist=" .. fmt(liveDist))
            return
        end
        if S.autoSword then pcall(equipBestSword) end

        local attackOk, attackErr = pcall(function()
            ge:FireServer("SpecialAction", {Request = "Click"})
            ge:FireServer("SE", true)
            ge:FireServer("HE", root)
            sf:InvokeServer("Stat", "Sword")
        end)
        pcall(function() ge:FireServer("SE", false) end)
        if not attackOk then
            addLog("MOBS TEST REMOTE ERROR: " .. tostring(attackErr))
            return
        end

        -- Allow the custom overhead health UI time to receive its update.
        local after = nil
        for _ = 1, 8 do
            task.wait(0.2)
            after = getMobHealthSnapshot(model)
            if before and after and before.source == after.source
                and after.current < before.current then
                break
            end
            if not model.Parent then break end
        end

        if before and after and before.source == after.source and before.isDisplay and after.isDisplay then
            local delta = math.max(0, before.current - after.current)
            if delta > 0 then
                addLog(string.format("MOBS TEST HIT REGISTERED: %s damage=%s displayedHP=%s->%s source=%s",
                    model.Name, fmt(delta), fmt(before.current), fmt(after.current), after.source))
            elseif after.current <= 0 then
                addLog("MOBS TEST KILL CONFIRMED: " .. model.Name)
            else
                addLog(string.format("MOBS TEST DISPLAY HP UNCHANGED: %s %s", model.Name, mobHealthSummary(model)))
            end
        else
            addLog("MOBS TEST INCONCLUSIVE: no stable custom display-health fraction was readable before and after hit")
            addLog("MOBS TEST HUMANOID READ: " .. mobHealthSummary(model))
            logMobHealthSources(model)
        end

        if not model.Parent or not hum.Parent then
            addLog("MOBS TEST RESULT: target model or Humanoid removed")
        else
            addLog("MOBS TEST RESULT: " .. model.Name .. " " .. mobHealthSummary(model))
        end
    end)

    mobTestBusy = false
    if not ok then addLog("MOBS TEST ERROR: " .. tostring(err)) end
    return ok
end
-- ============ AUTO SPAWNED-MOB GRINDER v24 ============
-- Uses the combat sequence that the user's live test confirmed deals damage.
-- It reads the custom displayed HP, not Humanoid.Health, to decide when a
-- target is dead. Default target HP cap is 300 to avoid spending hours on
-- high-HP crystals/boss-like mobs. Set Max HP to 0 to remove that cap.

local mobGrindBusy = false

local function setMobStatus(message)
    if S.mobStatusLabel and S.mobStatusLabel.Parent then
        S.mobStatusLabel.Text = tostring(message):sub(1, 66)
    end
end

local function sendSpawnedMobAttack(model)
    local ge, sf = getGenEvent(), getStatFunc()
    local root, h = getMobRoot(model), hrp()
    if not (ge and sf and root and h) then
        return false, "missing GeneralEvent / StatFunction / root"
    end

    local distance = (h.Position - root.Position).Magnitude
    if distance > 8 then
        h.Anchored = false
        h.CFrame = CFrame.new(root.Position + Vector3.new(0, 0, 4))
        h.CFrame = CFrame.lookAt(h.Position, root.Position)
        task.wait(0.2)
        distance = (h.Position - root.Position).Magnitude
    end
    if distance > 8 then
        return false, "target out of attack range: " .. fmt(distance)
    end

    -- Best sword is equipped once when Auto Mobs is enabled, not on every hit.
    local attackOk, attackErr = pcall(function()
        ge:FireServer("SpecialAction", {Request = "Click"})
        ge:FireServer("SE", true)
        ge:FireServer("HE", root)
        sf:InvokeServer("Stat", "Sword")
    end)
    pcall(function() ge:FireServer("SE", false) end)

    if not attackOk then
        return false, tostring(attackErr)
    end
    return true
end

local function grindOneSpawnedMob(model)
    if not (model and model.Parent) then return "gone" end

    local hum = getMobHumanoid(model)
    local root = getMobRoot(model)
    local h = hrp()
    local before = getMobHealthSnapshot(model)
    if not (hum and root and h) then
        addLog("AUTO MOBS: target missing Humanoid/root/player root")
        return "skip"
    end
    if not (before and before.isDisplay) then
        addLog("AUTO MOBS: skipped " .. model.Name .. " because displayed HP is unreadable")
        return "skip"
    end
    if before.current <= 0 then return "killed" end

    h.Anchored = false
    h.CFrame = CFrame.new(root.Position + Vector3.new(0, 0, 4))
    h.CFrame = CFrame.lookAt(h.Position, root.Position)
    task.wait(0.2)

    local hits, consecutiveMisses = 0, 0
    local maxHits = math.max(1, math.floor(tonumber(S.mobMaxHitsPerTarget) or 80))
    -- Each target starts at the user's requested base interval. v23 carried
    -- an increased adaptive delay into later targets, so one missed swing on
    -- one mob made every subsequent mob progressively slower.
    local requestedDelay = math.max(0.5, tonumber(S.mobAttackInterval) or 0.75)
    local baseDelay = requestedDelay
    local effectiveDelay = baseDelay
    S.mobAdaptiveDelay = baseDelay

    local startHrp = hrp()
    local startDist = startHrp and (startHrp.Position - root.Position).Magnitude or math.huge
    addLog(string.format("AUTO MOBS: target %s HP=%s/%s dist=%s maxHits=%d",
        model.Name, fmt(before.current), fmt(before.maximum),
        startDist < math.huge and fmt(startDist) or "?", maxHits))
    setMobStatus("Target: " .. model.Name .. " " .. fmt(before.current) .. "/" .. fmt(before.maximum))

    while S.mobAuto and not S.kuramaAuto and not S.kuramaAutoJoin and not S.fruitAuto do
        if not model.Parent or not hum.Parent then
            addLog("AUTO MOBS: KILL CONFIRMED " .. model.Name .. " (model removed)")
            return "killed"
        end

        local current = getMobHealthSnapshot(model)
        if not (current and current.isDisplay) then
            addLog("AUTO MOBS: stopped target " .. model.Name .. " because displayed HP became unreadable")
            return "skip"
        end
        if current.current <= 0 then
            addLog(string.format("AUTO MOBS: KILL CONFIRMED %s after %d hits (HP=0)", model.Name, hits))
            return "killed"
        end
        if hits >= maxHits then
            addLog(string.format("AUTO MOBS: skipping %s after maxHits=%d; remaining HP=%s/%s",
                model.Name, maxHits, fmt(current.current), fmt(current.maximum)))
            return "skip"
        end

        root = getMobRoot(model)
        h = hrp()
        if not (root and h) then
            addLog("AUTO MOBS: target/player root disappeared")
            return "skip"
        end

        local dist = (h.Position - root.Position).Magnitude
        if dist > 8 then
            h.Anchored = false
            h.CFrame = CFrame.new(root.Position + Vector3.new(0, 0, 4))
            h.CFrame = CFrame.lookAt(h.Position, root.Position)
            task.wait(0.2)
            dist = (h.Position - root.Position).Magnitude
        end
        if dist > 8 then
            addLog("AUTO MOBS: could not get in range of " .. model.Name .. " dist=" .. fmt(dist))
            return "skip"
        end

        local attackStarted = os.clock()
        local hitBefore = current.current
        local sent, reason = sendSpawnedMobAttack(model)
        if not sent then
            addLog("AUTO MOBS: attack failed on " .. model.Name .. " | " .. tostring(reason))
            return "skip"
        end
        hits = hits + 1

        -- Poll the same visible HP label used by the v21 diagnostic. A
        -- successful remote call alone is not treated as a landed hit.
        local after = current
        for _ = 1, 8 do
            task.wait(0.08)
            if not S.mobAuto or S.kuramaAuto or S.fruitAuto then return "stopped" end
            if not model.Parent or not hum.Parent then
                addLog("AUTO MOBS: KILL CONFIRMED " .. model.Name .. " (model removed)")
                return "killed"
            end
            after = getMobHealthSnapshot(model)
            if not (after and after.isDisplay) then break end
            if after.current < hitBefore or after.current <= 0 then break end
        end

        if not (after and after.isDisplay) then
            addLog("AUTO MOBS: HP read failed after attack on " .. model.Name)
            return "skip"
        end

        if after.current < hitBefore then
            local damage = hitBefore - after.current
            consecutiveMisses = 0

            -- Recover toward the requested interval after every registered
            -- hit. This prevents one temporary miss from slowing the whole run.
            local previousDelay = effectiveDelay
            effectiveDelay = math.max(baseDelay, effectiveDelay - 0.15)
            S.mobAdaptiveDelay = effectiveDelay

            if effectiveDelay < previousDelay then
                addLog(string.format(
                    "AUTO MOBS: pacing recovered %.2fs -> %.2fs after registered hit",
                    previousDelay, effectiveDelay))
            end

            addLog(string.format("AUTO MOBS: HIT %s damage=%s HP=%s->%s (%d hits; interval %.2fs)",
                model.Name, fmt(damage), fmt(hitBefore), fmt(after.current), hits, effectiveDelay))
            setMobStatus(model.Name .. " HP " .. fmt(after.current) .. "/" .. fmt(after.maximum)
                .. " | " .. string.format("%.2fs", effectiveDelay))
            if after.current <= 0 then
                addLog(string.format("AUTO MOBS: KILL CONFIRMED %s totalHits=%d", model.Name, hits))
                return "killed"
            end
        else
            consecutiveMisses = consecutiveMisses + 1

            -- Ignore a single isolated miss. Only back off after two
            -- consecutive misses, and use a small step rather than v23's
            -- 35% jump. Five consecutive misses still skip the target.
            if consecutiveMisses % 2 == 0 then
                local previousDelay = effectiveDelay
                effectiveDelay = math.min(1.35, effectiveDelay + 0.15)
                S.mobAdaptiveDelay = effectiveDelay
                addLog(string.format(
                    "AUTO MOBS: %d consecutive misses; backing off %.2fs -> %.2fs",
                    consecutiveMisses, previousDelay, effectiveDelay))
            else
                addLog(string.format(
                    "AUTO MOBS: isolated miss on %s (%d/5); keeping %.2fs interval",
                    model.Name, consecutiveMisses, effectiveDelay))
            end

            if consecutiveMisses >= 5 then
                addLog("AUTO MOBS: skipping target after 5 unregistered hits: " .. model.Name)
                return "skip"
            end
        end

        local remainingDelay = effectiveDelay - (os.clock() - attackStarted)
        if remainingDelay > 0 then task.wait(remainingDelay) end
    end

    return "stopped"
end

local function runMobGrindCycle()
    if not S.mobAuto or S.kuramaAuto or S.fruitAuto then return end

    local maxHealth = tonumber(S.mobMaxHealth) or 300
    local nameFilter = tostring(S.mobNameFilter or "")
    local target, distance = nearestSpawnedMob(
        tonumber(S.mobMaxDistance) or 10000,
        true,
        maxHealth,
        nameFilter,
        S.mobSkippedTargets,
        true -- prefer lowest displayed HP within 1,200 studs
    )

    if not target then
        if os.clock() - (S.mobNoTargetLogAt or 0) >= 5 then
            local capText = maxHealth > 0 and fmt(maxHealth) or "unlimited"
            addLog("AUTO MOBS: no eligible living targets; maxHP=" .. capText
                .. " filter=" .. (nameFilter ~= "" and nameFilter or "*")
                .. " (waiting for mobs/respawns)")
            S.mobNoTargetLogAt = os.clock()
        end
        setMobStatus("Waiting for eligible mobs...")
        task.wait(1)
        return
    end

    local result = grindOneSpawnedMob(target)
    if result == "killed" then
        S.mobSkippedTargets[target] = nil
        setMobStatus("Killed: " .. target.Name .. " | finding next")
        task.wait(0.25)
    elseif result == "skip" then
        S.mobSkippedTargets[target] = true
        setMobStatus("Skipped: " .. target.Name .. " | finding next")
        task.wait(0.25)
    elseif result == "stopped" then
        setMobStatus("Stopped")
    else
        task.wait(0.25)
    end
end

task.spawn(function()
    while true do
        if S.mobAuto and not S.brolyAutoEnabled and not S.kuramaAuto and not S.kuramaAutoJoin and not S.fruitAuto and not mobGrindBusy then
            mobGrindBusy = true
            local ok, err = pcall(runMobGrindCycle)
            mobGrindBusy = false
            if not ok then
                addLog("AUTO MOBS ERROR: " .. tostring(err))
                S.mobAuto = false
                if S.mobToggleSet then S.mobToggleSet(false) end
                setMobStatus("Stopped: error")
            end
        else
            task.wait(0.35)
        end
    end
end)

-- ============ END AUTO SPAWNED-MOB GRINDER ============

-- ============ KURAMA PALM ROTATION CYCLE ============
-- OG AFS only. This does not use AFS Remastered Auto Cast features.
-- Equip the desired special manually with key 5 before enabling the cycle.
-- The Palm Rotation cooldown default is a starting value, not a verified game constant.

local function findKuramaBoss()
    local arena = Workspace:FindFirstChild("BossArena")
    if not arena then return nil end

    for _, name in ipairs({"Broly Fox", "Kurama"}) do
        local found = arena:FindFirstChild(name, true)
        if found and found:IsA("Model") then return found end
    end

    for _, d in ipairs(arena:GetDescendants()) do
        if d:IsA("Model") then
            local low = d.Name:lower()
            if low:find("kurama", 1, true) or low == "broly fox" then
                return d
            end
        end
    end
    return nil
end

local function getKuramaRoot(model)
    if not model then return nil end
    local r = model:FindFirstChild("HumanoidRootPart") or model.PrimaryPart
    if r and r:IsA("BasePart") then return r end
    return model:FindFirstChildWhichIsA("BasePart", true)
end

local function readKuramaHealth(model)
    if not model then return nil end

    local root = model:FindFirstChild("HumanoidRootPart")
    local info = root and root:FindFirstChild("Info")
    local frame = info and info:FindFirstChild("Frame")
    local healthLabel = frame and frame:FindFirstChild("Health")
    if healthLabel and (healthLabel:IsA("TextLabel") or healthLabel:IsA("TextButton")) then
        local current, maximum = parseMobHealthFraction(healthLabel.Text)
        if current and maximum then
            return {current = current, maximum = maximum, source = healthLabel:GetFullName()}
        end
    end

    -- Fallback: search visible-looking text values within this boss model.
    for _, d in ipairs(model:GetDescendants()) do
        if d:IsA("TextLabel") or d:IsA("TextButton") then
            local current, maximum = parseMobHealthFraction(d.Text)
            if current and maximum then
                return {current = current, maximum = maximum, source = d:GetFullName()}
            end
        end
    end

    local hum = model:FindFirstChildOfClass("Humanoid")
    if hum then
        return {current = hum.Health, maximum = hum.MaxHealth, source = "Humanoid.Health fallback"}
    end
    return nil
end

local function getLocalHumanoid()
    local char = LP.Character
    return char and char:FindFirstChildOfClass("Humanoid")
end

local function readLocalHealth()
    local hum = getLocalHumanoid()
    if not hum then return nil, nil end
    return hum.Health, hum.MaxHealth
end

local function kuramaSetStatus(message)
    S.kuramaState = tostring(message or S.kuramaState)
    if S.kuramaStatusLabel and S.kuramaStatusLabel.Parent then
        S.kuramaStatusLabel.Text = tostring(message)
    end
end

local function kuramaSetPhase(phase, message)
    S.kuramaPhase = phase
    if message then kuramaSetStatus(message) end
end

local function formatDuration(seconds)
    seconds = math.max(0, math.floor(tonumber(seconds) or 0))
    local h = math.floor(seconds / 3600)
    local m = math.floor((seconds % 3600) / 60)
    local sec = seconds % 60
    if h > 0 then return string.format("%dh %02dm", h, m) end
    return string.format("%dm %02ds", m, sec)
end

local function kuramaStatsUpdateUI()
    local labels = S.kuramaStatsLabels
    if not labels then return end
    local elapsed = os.clock() - (KS.sessionStartedAt or os.clock())
    local avgDamage = KS.successfulCasts > 0 and (KS.totalBossDamage / KS.successfulCasts) or 0
    local avgAttemptDamage = KS.totalCasts > 0 and (KS.totalBossDamage / KS.totalCasts) or 0
    local avgRound = KS.completedRounds > 0 and (KS.totalRoundSeconds / KS.completedRounds) or 0
    local castRate = KS.totalCasts > 0 and (KS.successfulCasts / KS.totalCasts * 100) or 0
    local values = {
        kills = "Kills: " .. tostring(KS.kills),
        damage = "Boss damage: " .. fmt(KS.totalBossDamage),
        avgDamage = "Avg successful hit: " .. fmt(avgDamage),
        casts = string.format("Casts: %d | hit %d | miss %d", KS.totalCasts, KS.successfulCasts, KS.unsuccessfulCasts),
        hitRate = string.format("Hit confirmation: %.1f%%", castRate),
        avgTime = "Avg boss time: " .. formatDuration(avgRound),
        hpLost = "Player HP lost: " .. fmt(KS.totalPlayerHPLost),
        runtime = "Session: " .. formatDuration(elapsed),
        state = "Controller: " .. tostring(S.kuramaPhase or "OFF") .. " | CD: " .. tostring(KS.lastCooldownSource or "unknown"),
        avgAttempt = "Avg damage/attempt: " .. fmt(avgAttemptDamage),
        lastRound = "Last round damage: " .. fmt(KS.lastRoundDamage or 0),
    }
    for key, value in pairs(values) do
        local item = labels[key]
        if item and item.Parent then item.Text = value end
    end
end

local kuramaStatsFinishFight

local function kuramaStatsBeginFight(boss, hp)
    if KS.currentFightStartedAt > 0 and KS.lastBossRef == boss then return end
    if KS.currentFightStartedAt > 0 and KS.lastBossRef ~= boss then
        addLog("KURAMA STATS: previous boss instance replaced without explicit zero-HP confirmation")
        if kuramaStatsFinishFight then
            kuramaStatsFinishFight("boss instance replaced", false, KS.currentFightLastBossHP)
        end
    end
    KS.currentFightStartedAt = os.clock()
    KS.currentFightStartHP = hp and hp.current or nil
    KS.currentFightLastPlayerHP = select(1, readLocalHealth())
    KS.currentFightPlayerHPLost = 0
    KS.currentFightDamage = 0
    KS.currentFightCasts = 0
    KS.currentFightLastBossHP = hp and hp.current or nil
    KS.lastBossRef = boss
    addLog("KURAMA STATS: tracking new boss round")
end

local function kuramaStatsRecordCast(damage, readable, resultingBossHP)
    KS.totalCasts = KS.totalCasts + 1
    KS.currentFightCasts = KS.currentFightCasts + 1
    if type(resultingBossHP) == "number" then
        KS.currentFightLastBossHP = resultingBossHP
    end
    if readable and type(damage) == "number" and damage > 0 then
        KS.successfulCasts = KS.successfulCasts + 1
        KS.totalBossDamage = KS.totalBossDamage + damage
        KS.currentFightDamage = KS.currentFightDamage + damage
        KS.lastDamage = damage
    else
        KS.unsuccessfulCasts = KS.unsuccessfulCasts + 1
    end
    kuramaStatsUpdateUI()
end

local function kuramaStatsSamplePlayerHP(hp)
    hp = hp or select(1, readLocalHealth())
    if type(hp) ~= "number" then return end
    local last = KS.currentFightLastPlayerHP
    if last and hp < last then
        local loss = last - hp
        KS.totalPlayerHPLost = KS.totalPlayerHPLost + loss
        KS.currentFightPlayerHPLost = KS.currentFightPlayerHPLost + loss
    end
    KS.currentFightLastPlayerHP = hp
    kuramaStatsUpdateUI()
end

kuramaStatsFinishFight = function(reason, confirmedKill, finalBossHP)
    if KS.currentFightStartedAt <= 0 then return end
    local duration = os.clock() - KS.currentFightStartedAt
    local observedFinalHP = type(finalBossHP) == "number" and finalBossHP or KS.currentFightLastBossHP
    if type(KS.currentFightStartHP) == "number" and type(observedFinalHP) == "number" then
        local observedDrop = math.max(0, KS.currentFightStartHP - observedFinalHP)
        if observedDrop > KS.currentFightDamage then
            local backfill = observedDrop - KS.currentFightDamage
            KS.currentFightDamage = observedDrop
            KS.totalBossDamage = KS.totalBossDamage + backfill
            addLog(string.format("KURAMA STATS: backfilled %.2f boss damage from round-start/final HP snapshots", backfill))
        end
    end
    KS.completedRounds = KS.completedRounds + 1
    KS.totalRoundSeconds = KS.totalRoundSeconds + duration
    KS.lastRoundDamage = KS.currentFightDamage
    KS.lastRoundSeconds = duration
    if confirmedKill then KS.kills = KS.kills + 1 end
    addLog(string.format(
        "KURAMA STATS ROUND: result=%s duration=%s bossDamage=%s casts=%d playerHPLost=%s",
        confirmedKill and "KILL" or "ROUND ENDED", formatDuration(duration),
        fmt(KS.currentFightDamage), KS.currentFightCasts, fmt(KS.currentFightPlayerHPLost)
    ))
    KS.currentFightStartedAt = 0
    KS.currentFightStartHP = nil
    KS.currentFightLastPlayerHP = nil
    KS.currentFightPlayerHPLost = 0
    KS.currentFightDamage = 0
    KS.currentFightCasts = 0
    KS.currentFightLastBossHP = nil
    KS.lastBossRef = nil
    kuramaStatsUpdateUI()
end

local function kuramaStatsReset()
    KS.sessionStartedAt = os.clock()
    KS.kills, KS.totalBossDamage, KS.totalCasts = 0, 0, 0
    KS.successfulCasts, KS.unsuccessfulCasts = 0, 0
    KS.completedRounds, KS.totalRoundSeconds = 0, 0
    KS.totalPlayerHPLost = 0
    KS.currentFightStartedAt = 0
    KS.currentFightStartHP = nil
    KS.currentFightLastPlayerHP = nil
    KS.currentFightPlayerHPLost = 0
    KS.currentFightDamage = 0
    KS.currentFightCasts = 0
    KS.currentFightLastBossHP = nil
    KS.lastRoundDamage = 0
    KS.lastRoundSeconds = 0
    KS.lastBossRef = nil
    KS.lastDamage = 0
    addLog("KURAMA STATS: session counters reset")
    kuramaStatsUpdateUI()
end

local function getCooldownTextSeconds(text, allowBareNumber)
    local value = tostring(text or ""):lower():gsub(",", " ")
    local mm, ss = value:match("(%d+)%s*:%s*(%d%d)")
    if mm and ss then
        local total = tonumber(mm) * 60 + tonumber(ss)
        if total >= 0 and total <= 300 then return total end
    end
    local withSuffix = value:match("([%d%.]+)%s*s%f[%A]") or value:match("([%d%.]+)%s*sec")
    local n = tonumber(withSuffix)
    if n and n >= 0 and n <= 300 then return n end
    if allowBareNumber then
        n = tonumber(value:match("^%s*(%d+%.?%d*)%s*$"))
        if n and n >= 0 and n <= 300 then return n end
    end
    return nil
end

-- Inspect the actual OG AFS PlayerGui for a Palm Rotation cooldown label/value.
-- The detector is conservative: it only trusts a visible UI element whose own
-- text/ancestry identifies Palm Rotation or a cooldown under the special UI.
local function scanPalmRotationCooldownUI(logDetails)
    local pg = LP:FindFirstChild("PlayerGui")
    if not pg then return nil end

    local roots, rootNames = {}, {}
    local function normalizePowerName(value)
        return tostring(value or ""):lower():gsub("[%[%]]", ""):gsub("%s+", " "):match("^%s*(.-)%s*$")
    end
    local function isVisible(inst)
        local node = inst
        while node and node ~= pg do
            if node:IsA("GuiObject") and not node.Visible then return false end
            if node:IsA("LayerCollector") and not node.Enabled then return false end
            node = node.Parent
        end
        return true
    end

    -- Identify the two exact UI entries that name Palm Rotation. Do not use a
    -- broad ancestry search for the word "palm": Air Palm is a different skill.
    for _, d in ipairs(pg:GetDescendants()) do
        if (d:IsA("TextLabel") or d:IsA("TextButton") or d:IsA("TextBox"))
            and normalizePowerName(d.Text) == "palm rotation" then
            local root = d.Parent
            if root and root ~= pg then
                roots[root] = true
                rootNames[#rootNames + 1] = root:GetFullName()
            end
        end
    end

    local best, diagnostics, timerCount = nil, {}, 0
    local function hasTimerPath(node, root)
        local cursor = node
        while cursor and cursor ~= root do
            local name = tostring(cursor.Name or ""):lower()
            if name:find("cooldown", 1, true) or name:find("cool_down", 1, true)
                or name:find("timer", 1, true) or name:find("remaining", 1, true)
                or name == "cd" then
                return true
            end
            cursor = cursor.Parent
        end
        return false
    end

    for root in pairs(roots) do
        for _, d in ipairs(root:GetDescendants()) do
            if isVisible(d) and hasTimerPath(d, root) then
                local isText = d:IsA("TextLabel") or d:IsA("TextButton") or d:IsA("TextBox")
                local valueObject = d:IsA("ValueBase")
                local text = isText and tostring(d.Text or "") or ""
                local lowerText = text:lower()
                local saysNotReady = lowerText:find("not ready", 1, true) ~= nil
                local saysReady = not saysNotReady and (
                    lowerText:find("ready", 1, true) ~= nil
                    or lowerText:find("available", 1, true) ~= nil
                )
                local remaining = nil

                if isText then
                    remaining = getCooldownTextSeconds(text, true)
                elseif valueObject and type(d.Value) == "number" and d.Value >= 0 and d.Value <= 300 then
                    remaining = d.Value
                end

                if isText or valueObject then
                    timerCount = timerCount + 1
                    if #diagnostics < 20 then
                        diagnostics[#diagnostics + 1] = string.format(
                            "%s text=%s value=%s",
                            d:GetFullName(), text:sub(1, 55),
                            valueObject and tostring(d.Value) or "-"
                        )
                    end
                end

                if saysReady then
                    best = {ready = true, remaining = 0, source = d:GetFullName(), text = text}
                elseif remaining ~= nil and (not best or not best.ready) then
                    if not best or best.remaining == nil or remaining < best.remaining then
                        best = {
                            ready = remaining <= 0.05,
                            remaining = remaining,
                            source = d:GetFullName(),
                            text = isText and text or tostring(d.Value),
                        }
                    end
                end
            end
        end
    end

    if logDetails then
        addLog(string.format(
            "KURAMA COOLDOWN SCAN: exact Palm Rotation roots=%d timer nodes=%d",
            #rootNames, timerCount
        ))
        for _, name in ipairs(rootNames) do
            if #diagnostics < 20 then diagnostics[#diagnostics + 1] = "Palm root: " .. name end
        end
        if #diagnostics == 0 then
            addLog("KURAMA COOLDOWN SCAN: no timer-specific descendants found; generic Ready labels ignored")
        else
            for _, line in ipairs(diagnostics) do addLog("  " .. line) end
        end
        if best then
            addLog(string.format(
                "KURAMA COOLDOWN SCAN RESULT: ready=%s remaining=%s source=%s text=%s",
                tostring(best.ready), best.remaining ~= nil and tostring(best.remaining) or "unreadable",
                tostring(best.source), tostring(best.text):sub(1, 70)
            ))
        else
            addLog("KURAMA COOLDOWN SCAN RESULT: no trustworthy Palm Rotation timer")
        end
    end
    return best
end

local function getKuramaCooldownPlan()
    local fallback = math.max(1, math.min(120, tonumber(S.kuramaCooldown) or 12))
    if S.kuramaCooldownAuto then
        local ui = scanPalmRotationCooldownUI(false)
        if ui and ui.ready then
            KS.lastCooldownSource = "fallback minimum lockout"
            KS.lastCooldownSeconds = fallback
            addLog(string.format(
                "KURAMA COOLDOWN GUARD: pre-cast Ready signal ignored; enforcing %.2fs after X",
                fallback
            ))
            return fallback, "fallback-guarded"
        elseif ui and ui.remaining ~= nil and ui.remaining > fallback then
            KS.lastCooldownSource = "Palm Rotation timer (extended)"
            KS.lastCooldownSeconds = ui.remaining
            addLog(string.format(
                "KURAMA COOLDOWN: exact Palm Rotation timer reports %.2fs; fallback minimum is %.2fs",
                ui.remaining, fallback
            ))
            return ui.remaining, "ui"
        elseif ui and ui.remaining ~= nil then
            KS.lastCooldownSource = "fallback minimum lockout"
            KS.lastCooldownSeconds = fallback
            addLog(string.format(
                "KURAMA COOLDOWN GUARD: UI estimate %.2fs is below the %.2fs minimum; enforcing fallback",
                ui.remaining, fallback
            ))
            return fallback, "fallback-guarded"
        end
    end
    KS.lastCooldownSource = "configured fallback"
    KS.lastCooldownSeconds = fallback
    addLog(string.format("KURAMA COOLDOWN: no trustworthy Palm timer; enforcing %.2fs fallback", fallback))
    return fallback, "fallback"
end

local function inspectEquippedSpecialPowers()
    addLog("== EQUIPPED SPECIAL / POWER INSPECTION ==")
    local data = getPlayerData()
    local powers = data and data.Powers
    if type(powers) == "table" then
        for _, key in ipairs({"E", "R", "Q", "F"}) do
            addLog("POWER " .. key .. " ID=" .. tostring(powers[key]))
        end
    else
        addLog("POWER IDS unavailable in PlayerDataClient.Data.Powers")
    end
    local pg = LP:FindFirstChild("PlayerGui")
    local found, count = {}, 0
    if pg then
        for _, d in ipairs(pg:GetDescendants()) do
            if d:IsA("TextLabel") or d:IsA("TextButton") then
                local txt = tostring(d.Text or "")
                local low = txt:lower()
                if low:find("palm rotation", 1, true) or low:find("special", 1, true)
                    or low:find("cooldown", 1, true) or low:find("ability", 1, true) then
                    count = count + 1
                    if #found < 25 then found[#found + 1] = d:GetFullName() .. " | " .. txt:sub(1, 90) end
                end
            end
        end
    end
    addLog("SPECIAL UI candidates=" .. tostring(count))
    for _, line in ipairs(found) do addLog("  " .. line) end
    addLog("No unknown power was activated; this is inspection only.")
end

local function tapExecutorKey(keyCode, keyName)
    -- Avoid typing X/5 into an active panel input field.
    local focusedBox = UserInputService:GetFocusedTextBox()
    if focusedBox then
        return false, "a TextBox is focused; press Enter or click outside the field first"
    end

    -- Delta and other executors commonly expose these input functions.
    if type(keypress) == "function" and type(keyrelease) == "function" then
        local downOK, downErr = pcall(keypress, keyCode)
        task.wait(0.06)
        local upOK, upErr = pcall(keyrelease, keyCode)
        if downOK and upOK then
            return true, "keypress/keyrelease"
        end
        addLog("KURAMA INPUT: keypress/keyrelease failed: " .. tostring(downErr or upErr))
    end

    if type(keytap) == "function" then
        local ok, err = pcall(keytap, keyCode)
        if ok then return true, "keytap" end
        addLog("KURAMA INPUT: keytap failed: " .. tostring(err))
    end

    -- Last fallback. Some clients permit VirtualInputManager key events; others reject them.
    local okService, vim = pcall(function()
        return game:GetService("VirtualInputManager")
    end)
    if okService and vim then
        local enumKey = Enum.KeyCode.Five
        if keyName == "X" then
            enumKey = Enum.KeyCode.X
        elseif keyName == "E" then
            enumKey = Enum.KeyCode.E
        elseif keyName == "R" then
            enumKey = Enum.KeyCode.R
        elseif keyName == "F" then
            enumKey = Enum.KeyCode.F
        end
        local ok, err = pcall(function()
            vim:SendKeyEvent(true, enumKey, false, game)
            task.wait(0.06)
            vim:SendKeyEvent(false, enumKey, false, game)
        end)
        if ok then return true, "VirtualInputManager" end
        addLog("KURAMA INPUT: VirtualInputManager failed: " .. tostring(err))
    end

    return false, "no supported key-input API"
end

-- Restored attack-position helper from the previously working v25 cycle.
-- v28 accidentally removed this function while replacing the cooldown movement,
-- leaving runKuramaCycle calling a nil global/local and stopping before X.
local function moveToKuramaAttackPosition(model)
    local bossRoot = getKuramaRoot(model)
    local playerRoot = hrp()
    if not (bossRoot and playerRoot and bossRoot.Parent and playerRoot.Parent) then
        addLog("KURAMA ATTACK POSITION ERROR: boss root or player root missing")
        return false
    end

    -- Use the same close-range position that the earlier Palm Rotation cycle used.
    -- The four-corner evasion starts immediately after the cast and HP check.
    local target = bossRoot.Position + Vector3.new(0, 2.5, 6)
    local ok, err = pcall(function()
        playerRoot.Anchored = false
        playerRoot.CFrame = CFrame.lookAt(target, bossRoot.Position)
        playerRoot.AssemblyLinearVelocity = Vector3.zero
        playerRoot.AssemblyAngularVelocity = Vector3.zero
    end)
    if not ok then
        addLog("KURAMA ATTACK POSITION ERROR: " .. tostring(err))
        return false
    end

    task.wait(0.25)
    local currentRoot = hrp()
    if not (currentRoot and bossRoot.Parent) then
        addLog("KURAMA ATTACK POSITION ERROR: character or boss disappeared after positioning")
        return false
    end

    local distance = (currentRoot.Position - bossRoot.Position).Magnitude
    addLog(string.format("KURAMA ATTACK POSITION: moved within %.1f studs; facing boss", distance))
    return true
end

-- Four-corner teleport evasion. The previous close orbit kept the player only
-- a few studs from Kurama. This version teleports to four distant ground positions
-- around the boss and changes corners at a configurable interval.
local kuramaDodgeHumanoid = nil
local kuramaCornerIndex = 1
local kuramaCornerDirection = 1
local kuramaNextCornerAt = 0
local kuramaLastCornerTPAt = 0
-- Snapshot the boss position once when cooldown evasion starts. The four escape
-- points remain fixed for that cooldown instead of chasing Kurama as he follows.
local kuramaDodgeOrigin = nil
local kuramaLastResolveLogAt = 0

local KURAMA_CORNERS = {
    {x =  1, z =  1, name = "Corner A"},
    {x = -1, z =  1, name = "Corner B"},
    {x = -1, z = -1, name = "Corner C"},
    {x =  1, z = -1, name = "Corner D"},
}

local function stopKuramaEvasion()
    local hum = kuramaDodgeHumanoid
    if hum and hum.Parent then
        pcall(function() hum:Move(Vector3.zero, false) end)
    end
    local root = hrp()
    if root then
        pcall(function() root.Anchored = false end)
    end
    kuramaDodgeHumanoid = nil
    kuramaDodgeOrigin = nil
end

local function kuramaGroundAt(x, z, bossRoot, bossModel, playerRoot, hum)
    local character = LP.Character
    local params = RaycastParams.new()
    params.FilterType = Enum.RaycastFilterType.Exclude
    params.IgnoreWater = true

    local exclusions = {character, bossModel}
    local originY = math.max(bossRoot.Position.Y, playerRoot.Position.Y) + 1400
    local origin = Vector3.new(x, originY, z)
    local rootClearance = 3.5
    if hum and playerRoot then
        rootClearance = math.max(3, hum.HipHeight + playerRoot.Size.Y * 0.5)
    end

    for attempt = 1, 20 do
        params.FilterDescendantsInstances = exclusions
        local result = Workspace:Raycast(origin, Vector3.new(0, -3200, 0), params)
        if not result then break end

        local inst = result.Instance
        local name = inst and tostring(inst.Name):lower() or ""
        local materialName = tostring(result.Material):lower()
        local normalY = result.Normal and result.Normal.Y or 0
        local heightDelta = result.Position.Y - bossRoot.Position.Y
        local isNamedUnsafe = name:find("wall", 1, true)
            or name:find("seafloor", 1, true)
            or name:find("sea floor", 1, true)
            or name:find("ocean", 1, true)
            or name:find("void", 1, true)
        local isWater = materialName:find("water", 1, true) ~= nil
        local canCollide = true
        if inst and inst:IsA("BasePart") then
            canCollide = inst.CanCollide
        end
        local valid = inst ~= nil
            and not isNamedUnsafe
            and not isWater
            and normalY >= 0.78
            and math.abs(heightDelta) <= 150
            and canCollide

        if valid then
            return result.Position.Y + rootClearance,
                string.format("validated-floor:%s normalY=%.2f deltaY=%.1f", inst.Name, normalY, heightDelta)
        end

        -- A Terrain hit may represent the sea floor itself. Excluding Terrain
        -- would hide all other terrain, so fail this candidate instead.
        if inst == Workspace.Terrain then
            return nil, string.format("rejected-terrain:%s normalY=%.2f deltaY=%.1f", materialName, normalY, heightDelta)
        end
        if inst then
            exclusions[#exclusions + 1] = inst
        else
            break
        end
    end

    return nil, "no validated floor within arena height band"
end

local function kuramaEffectiveCornerOffset()
    local requested = tonumber(S.kuramaCornerOffset) or 500
    local effective = math.max(500, math.min(2000, requested))
    if requested < 500 and not S.kuramaOffsetClampLogged then
        addLog(string.format(
            "KURAMA CONFIG: corner offset %.0f too small; enforcing 500 studs per axis",
            requested
        ))
        S.kuramaOffsetClampLogged = true
    elseif requested >= 500 then
        S.kuramaOffsetClampLogged = false
    end
    return effective
end

local function kuramaNextCornerIndex()
    local index = kuramaCornerIndex
    if kuramaCornerDirection < 0 then index = 5 - index end
    kuramaCornerIndex = kuramaCornerIndex + 1
    if kuramaCornerIndex > 4 then
        kuramaCornerIndex = 1
        kuramaCornerDirection = -kuramaCornerDirection
        addLog("KURAMA DODGE: completed four-corner route; reversing order")
    end
    return index
end

local function kuramaHorizontalDistance(a, b)
    return (Vector3.new(a.X, 0, a.Z) - Vector3.new(b.X, 0, b.Z)).Magnitude
end

local kuramaUnsafeCornerUntil = {}

local function teleportToKuramaCorner(model)
    if not model or not model.Parent or not getKuramaRoot(model) then
        model = findKuramaBoss() or model
    end
    local liveBoss = findKuramaBoss() or model
    local bossRoot = getKuramaRoot(liveBoss)
    local character = LP.Character
    local playerRoot = hrp()
    local hum = character and character:FindFirstChildOfClass("Humanoid")
    if hum and hum.Health > 0 then kuramaDodgeHumanoid = hum end
    hum = kuramaDodgeHumanoid
    if not (bossRoot and playerRoot and hum and hum.Parent and hum.Health > 0) then
        return false, nil
    end

    local baseOffset = kuramaEffectiveCornerOffset()
    local minDistance = math.max(300, math.min(1800, tonumber(S.kuramaMinDistance) or 500))
    local origin = kuramaDodgeOrigin or bossRoot.Position
    local now = os.clock()
    local reasons = {}

    -- Evaluate all four corners before moving. Unsafe/no-floor corners are
    -- skipped; an invalid landing is never treated as a successful escape.
    for attempt = 1, 4 do
        local index = kuramaNextCornerIndex()
        local corner = KURAMA_CORNERS[index]
        if (kuramaUnsafeCornerUntil[index] or 0) > now then
            reasons[#reasons + 1] = corner.name .. ": temporarily blacklisted"
        else
            local chosen = nil
            local offsets = {baseOffset, math.min(2000, baseOffset * 1.25), math.min(2000, baseOffset * 1.5)}
            for _, offset in ipairs(offsets) do
                local x = origin.X + corner.x * offset
                local z = origin.Z + corner.z * offset
                local groundY, groundSource = kuramaGroundAt(x, z, bossRoot, liveBoss, playerRoot, hum)
                if groundY then
                    local target = Vector3.new(x, groundY, z)
                    local plannedDistance = kuramaHorizontalDistance(target, bossRoot.Position)
                    if plannedDistance >= minDistance + 60 then
                        chosen = {
                            target = target,
                            offset = offset,
                            ground = groundSource,
                            plannedDistance = plannedDistance,
                            corner = corner,
                            index = index,
                        }
                        break
                    else
                        reasons[#reasons + 1] = string.format("%s: planned distance %.1f < %.1f", corner.name, plannedDistance, minDistance + 60)
                    end
                else
                    reasons[#reasons + 1] = corner.name .. ": " .. tostring(groundSource)
                end
            end

            if chosen then
                local target = chosen.target
                local moved, moveErr = pcall(function()
                    playerRoot.Anchored = false
                    hum:Move(Vector3.zero, false)
                    playerRoot.CFrame = CFrame.lookAt(target, target + Vector3.new(chosen.corner.x, 0, chosen.corner.z))
                    playerRoot.AssemblyLinearVelocity = Vector3.zero
                    playerRoot.AssemblyAngularVelocity = Vector3.zero
                end)
                if moved then
                    kuramaLastCornerTPAt = os.clock()
                    task.wait(0.12)
                    local actualRoot = hrp()
                    local refreshedBoss = findKuramaBoss() or liveBoss
                    local refreshedBossRoot = getKuramaRoot(refreshedBoss)
                    if actualRoot and refreshedBossRoot then
                        local actualDistance = kuramaHorizontalDistance(actualRoot.Position, refreshedBossRoot.Position)
                        local snapError = (actualRoot.Position - target).Magnitude
                        addLog(string.format(
                            "KURAMA DODGE TP: %s planned=(%.0f,%.0f,%.0f) actual=(%.0f,%.0f,%.0f) snapError=%.1f distance=%.1f offset=%d ground=%s",
                            chosen.corner.name,
                            target.X, target.Y, target.Z,
                            actualRoot.Position.X, actualRoot.Position.Y, actualRoot.Position.Z,
                            snapError, actualDistance, chosen.offset, chosen.ground
                        ))
                        if snapError > 35 or actualDistance < minDistance then
                            kuramaUnsafeCornerUntil[chosen.index] = os.clock() + 5
                            addLog(string.format(
                                "KURAMA DODGE REJECTED: %s landing invalid (snapError=%.1f, liveDistance=%.1f, minimum=%.1f); trying another corner",
                                chosen.corner.name, snapError, actualDistance, minDistance
                            ))
                            -- Try remaining candidate corners immediately.
                        else
                            kuramaNextCornerAt = os.clock() + math.max(0.75, math.min(8, tonumber(S.kuramaCornerInterval) or 1.25))
                            return true, actualDistance
                        end
                    else
                        kuramaUnsafeCornerUntil[chosen.index] = os.clock() + 2
                        reasons[#reasons + 1] = chosen.corner.name .. ": references lost after landing"
                    end
                else
                    kuramaUnsafeCornerUntil[chosen.index] = os.clock() + 5
                    reasons[#reasons + 1] = chosen.corner.name .. ": teleport error " .. tostring(moveErr)
                end
            end
        end
    end

    kuramaNextCornerAt = os.clock() + 0.45
    addLog("KURAMA DODGE: no validated safe corner available; will rescan shortly | " .. table.concat(reasons, " ; "))
    return false, nil
end

local function startKuramaDodge(model)
    local bossRoot = getKuramaRoot(model)
    local playerRoot = hrp()
    local character = LP.Character
    local hum = character and character:FindFirstChildOfClass("Humanoid")
    if not (bossRoot and playerRoot and hum and hum.Health > 0) then
        addLog("KURAMA DODGE ERROR: player root, Humanoid, or boss root missing")
        return false
    end

    stopKuramaEvasion()
    playerRoot.Anchored = false
    kuramaDodgeHumanoid = hum
    kuramaDodgeOrigin = bossRoot.Position
    kuramaCornerIndex = 1
    kuramaCornerDirection = 1
    kuramaNextCornerAt = 0
    kuramaLastCornerTPAt = 0
    kuramaLastResolveLogAt = 0
    kuramaUnsafeCornerUntil = {}

    local offset = kuramaEffectiveCornerOffset()
    local diagonal = math.sqrt(2) * offset
    local interval = math.max(0.75, math.min(8, tonumber(S.kuramaCornerInterval) or 1.25))
    addLog(string.format(
        "KURAMA DODGE: validated escape started; origin=(%.0f,%.0f,%.0f) offset=%d per axis; planned diagonal=%.1f; min live distance=%.1f; switch every %.2fs",
        kuramaDodgeOrigin.X, kuramaDodgeOrigin.Y, kuramaDodgeOrigin.Z, offset, diagonal,
        tonumber(S.kuramaMinDistance) or 500, interval
    ))

    local ok = teleportToKuramaCorner(model)
    if not ok then
        -- Keep the controller alive. It will retry validated destinations during
        -- the cooldown instead of disarming the complete repeat-run controller.
        addLog("KURAMA DODGE: initial corner unavailable; keeping cooldown controller armed for retry")
    end
    return true
end

local function updateKuramaDodge(model)
    local latestBoss = findKuramaBoss()
    if latestBoss and (not model or not model.Parent or not getKuramaRoot(model)) then
        if latestBoss ~= model then addLog("KURAMA DODGE: refreshed boss model reference -> " .. latestBoss:GetFullName()) end
        model = latestBoss
    elseif latestBoss and latestBoss ~= model then
        model = latestBoss
    end

    local bossRoot = getKuramaRoot(model)
    local playerRoot = hrp()
    local character = LP.Character
    local currentHum = character and character:FindFirstChildOfClass("Humanoid")
    if currentHum and currentHum.Health > 0 then
        if currentHum ~= kuramaDodgeHumanoid then
            addLog("KURAMA DODGE: refreshed player Humanoid reference")
            kuramaDodgeHumanoid = currentHum
        end
    elseif currentHum and currentHum.Health <= 0 then
        return false, nil, model
    end
    local hum = kuramaDodgeHumanoid
    if not (bossRoot and playerRoot and hum and hum.Parent and hum.Health > 0) then
        if os.clock() - (kuramaLastResolveLogAt or 0) >= 2 then
            kuramaLastResolveLogAt = os.clock()
            addLog("KURAMA DODGE: temporary character/boss reference gap; retrying")
        end
        return nil, nil, model
    end

    playerRoot.Anchored = false
    local distance = kuramaHorizontalDistance(playerRoot.Position, bossRoot.Position)
    local minDistance = math.max(300, math.min(1800, tonumber(S.kuramaMinDistance) or 500))
    local sinceLastTP = os.clock() - (kuramaLastCornerTPAt or 0)

    if distance < minDistance and sinceLastTP >= 0.25 then
        addLog(string.format("KURAMA DODGE: live distance %.1f < %.1f; urgent validated escape", distance, minDistance))
        local ok, newDistance = teleportToKuramaCorner(model)
        if not ok then return nil, distance, model end
        return true, newDistance, model
    end

    if os.clock() >= kuramaNextCornerAt then
        local ok, newDistance = teleportToKuramaCorner(model)
        if not ok then return nil, distance, model end
        return true, newDistance, model
    end
    return true, distance, model
end

local function scanKurama()
    local boss = findKuramaBoss()
    if not boss then
        addLog("KURAMA SCAN: no Broly Fox/Kurama model found under Workspace.BossArena")
        return false
    end
    local root = getKuramaRoot(boss)
    local hp = readKuramaHealth(boss)
    local pHP, pMax = readLocalHealth()
    addLog("KURAMA SCAN: " .. boss:GetFullName()
        .. " root=" .. tostring(root and root.Name or "nil")
        .. " pos=" .. tostring(root and root.Position or "nil"))
    if hp then
        addLog(string.format("KURAMA HP: %s/%s source=%s", fmt(hp.current), fmt(hp.maximum), hp.source))
    else
        addLog("KURAMA HP: unreadable")
    end
    addLog("PLAYER HP: " .. (pHP and (fmt(pHP) .. "/" .. fmt(pMax)) or "unreadable"))
    return true
end

local BROLY = {}
do
-- ============ DIMENSION 2 BROLY BOSS RECONNAISSANCE ============
-- Diagnostics only. These routines do not join, move, equip, or attack.

local function brolyIsInterestingModel(model)
    if not model or not model:IsA("Model") then return false end
    local name = tostring(model.Name or ""):lower()
    if name:find("broly", 1, true) or name:find("boss", 1, true) then
        return true
    end
    local parent = model.Parent
    for _ = 1, 5 do
        if not parent or parent == Workspace then break end
        local parentName = tostring(parent.Name or ""):lower()
        if parentName == "bossarena" or parentName == "boss arena" then
            -- The arena may name the boss with a generic model name.
            return true
        end
        parent = parent.Parent
    end
    return false
end

local function brolyModelDistance(model)
    local root = getMobRoot(model)
    local playerRoot = hrp()
    if root and playerRoot then
        return (root.Position - playerRoot.Position).Magnitude, root
    end
    return math.huge, root
end

local function brolyDescribeAttributes(instance, prefix)
    if not instance then return end
    local ok, attrs = pcall(function() return instance:GetAttributes() end)
    if not ok or type(attrs) ~= "table" then return end
    local keys = {}
    for key in pairs(attrs) do keys[#keys + 1] = tostring(key) end
    table.sort(keys)
    for _, key in ipairs(keys) do
        local value = attrs[key]
        addLog(string.format("  %s ATTR %s=%s", prefix, key, tostring(value):sub(1, 100)))
    end
end

local function scanBrolyBoss()
    addLog("== BROLY BOSS SCAN ==")
    local data = getPlayerData()
    addLog("PLAYER DIMENSION: SpawnDimension=" .. tostring(data and data.SpawnDimension or "unavailable"))
    if not data or tostring(data.SpawnDimension) ~= "Dimension 2" then
        addLog("WARNING: this reconnaissance module targets Dimension 2. Current dimension does not match.")
    end

    local playerRoot = hrp()
    local playerHum = getLocalHumanoid()
    if playerRoot then
        addLog(string.format("PLAYER POSITION: (%.1f, %.1f, %.1f)",
            playerRoot.Position.X, playerRoot.Position.Y, playerRoot.Position.Z))
    else
        addLog("PLAYER POSITION: HumanoidRootPart unavailable")
    end
    if playerHum then
        addLog(string.format("PLAYER HUMANOID: HP=%.2f/%.2f state=%s", playerHum.Health,
            playerHum.MaxHealth, tostring(playerHum:GetState())))
    end

    local arena = Workspace:FindFirstChild("BossArena")
    addLog("WORKSPACE.BossArena=" .. tostring(arena ~= nil)
        .. (arena and (" path=" .. arena:GetFullName() .. " directChildren=" .. tostring(#arena:GetChildren())) or ""))
    if arena then
        for index, child in ipairs(arena:GetChildren()) do
            if index > 30 then
                addLog("  BossArena direct-child list capped at 30")
                break
            end
            addLog(string.format("  ARENA CHILD #%d %s <%s>", index, child.Name, child.ClassName))
        end
    end

    local ok, descendants = pcall(function() return Workspace:GetDescendants() end)
    if not ok then
        addLog("BROLY SCAN ERROR: Workspace descendants unavailable")
        return 0
    end

    local candidates, seen = {}, {}
    for _, object in ipairs(descendants) do
        if object:IsA("Model") and brolyIsInterestingModel(object) and not seen[object] then
            seen[object] = true
            local distance, root = brolyModelDistance(object)
            candidates[#candidates + 1] = {model = object, distance = distance, root = root}
        end
    end
    table.sort(candidates, function(a, b) return a.distance < b.distance end)
    addLog("BROLY/BOSS MODEL CANDIDATES=" .. tostring(#candidates))

    for index, row in ipairs(candidates) do
        if index > 25 then
            addLog("BROLY/BOSS MODEL output capped at 25")
            break
        end
        local model = row.model
        local hum = getMobHumanoid(model)
        local hp = getMobHealthSnapshot(model)
        local root = row.root
        local partCount, promptCount = 0, 0
        local promptLines = {}
        local descendantsOK, modelDescendants = pcall(function() return model:GetDescendants() end)
        if descendantsOK then
            for _, child in ipairs(modelDescendants) do
                if child:IsA("BasePart") then partCount = partCount + 1 end
                if child:IsA("ProximityPrompt") then
                    promptCount = promptCount + 1
                    if #promptLines < 8 then
                        promptLines[#promptLines + 1] = string.format("%s/%s enabled=%s maxDist=%.1f path=%s",
                            tostring(child.ActionText), tostring(child.ObjectText), tostring(child.Enabled),
                            tonumber(child.MaxActivationDistance) or 0, child:GetFullName())
                    end
                end
            end
        end
        addLog(string.format("BROLY MODEL #%d: %s | name=%s | dist=%s | parts=%d | prompts=%d",
            index, model:GetFullName(), model.Name,
            row.distance < math.huge and fmt(row.distance) or "?", partCount, promptCount))
        addLog("  ROOT: " .. tostring(root and (root:GetFullName() .. " pos=" .. tostring(root.Position)) or "none"))
        addLog("  HUMANOID: " .. tostring(hum and string.format("HP=%.2f/%.2f WalkSpeed=%.1f", hum.Health, hum.MaxHealth, hum.WalkSpeed) or "none"))
        if hp then
            addLog(string.format("  HEALTH SOURCE: %s | %s/%s | raw=%s",
                hp.source, fmt(hp.current), fmt(hp.maximum), tostring(hp.raw)))
        else
            addLog("  HEALTH SOURCE: no readable health label/value/humanoid")
        end
        brolyDescribeAttributes(model, "MODEL")
        if root then brolyDescribeAttributes(root, "ROOT") end
        for _, line in ipairs(promptLines) do addLog("  MODEL PROMPT: " .. line) end
        if descendantsOK then
            local valueCount = 0
            for _, child in ipairs(modelDescendants) do
                if child:IsA("ValueBase") and valueCount < 16 then
                    valueCount = valueCount + 1
                    local valueText = tostring(child.Value)
                    addLog(string.format("  VALUE #%d %s <%s> = %s", valueCount,
                        child:GetFullName(), child.ClassName, valueText:sub(1, 100)))
                end
            end
        end
    end

    if #candidates == 0 then
        addLog("BROLY SCAN: no model name/path matched Broly, Boss, or BossArena")
        addLog("Move into Dimension 2 and into the active boss area, then run this scan again")
    end
    addLog("== END BROLY BOSS SCAN ==")
    return #candidates
end

local function scanBrolyInteractions()
    addLog("== BROLY / ARENA INTERACTION SCAN ==")
    local root = hrp()
    local ok, descendants = pcall(function() return Workspace:GetDescendants() end)
    if not ok then
        addLog("BROLY INTERACTION SCAN: Workspace descendants unavailable")
        return 0
    end

    local rows = {}
    local keywords = {"broly", "boss", "fight", "join", "enter", "battle", "arena", "challenge"}
    local function relevant(text)
        text = tostring(text or ""):lower()
        for _, word in ipairs(keywords) do
            if text:find(word, 1, true) then return true end
        end
        return false
    end

    for _, object in ipairs(descendants) do
        if object:IsA("ProximityPrompt") or object:IsA("ClickDetector") then
            local part = nil
            local node = object.Parent
            for _ = 1, 8 do
                if not node or node == Workspace then break end
                if node:IsA("BasePart") then part = node break end
                node = node.Parent
            end
            local context = tostring(object.Name) .. " " .. object:GetFullName()
            if object:IsA("ProximityPrompt") then
                context = context .. " " .. tostring(object.ActionText) .. " " .. tostring(object.ObjectText)
            end
            if relevant(context) then
                local distance = root and part and (root.Position - part.Position).Magnitude or math.huge
                rows[#rows + 1] = {object = object, part = part, distance = distance}
            end
        end
    end
    table.sort(rows, function(a, b) return a.distance < b.distance end)
    addLog("MATCHING INTERACTIONS=" .. tostring(#rows))
    for index, row in ipairs(rows) do
        if index > 30 then
            addLog("BROLY INTERACTION output capped at 30")
            break
        end
        local object = row.object
        if object:IsA("ProximityPrompt") then
            addLog(string.format("PROMPT #%d action=%s object=%s enabled=%s hold=%.2f maxDist=%.1f dist=%s path=%s",
                index, tostring(object.ActionText), tostring(object.ObjectText), tostring(object.Enabled),
                tonumber(object.HoldDuration) or 0, tonumber(object.MaxActivationDistance) or 0,
                row.distance < math.huge and fmt(row.distance) or "?", object:GetFullName()))
        else
            addLog(string.format("CLICK #%d maxDist=%.1f dist=%s path=%s",
                index, tonumber(object.MaxActivationDistance) or 0,
                row.distance < math.huge and fmt(row.distance) or "?", object:GetFullName()))
        end
    end
    if #rows == 0 then
        addLog("No named Broly/Boss/Fight/Join/Enter/Battle/Arena prompt or ClickDetector found")
    end
    addLog("== END BROLY / ARENA INTERACTION SCAN ==")
    return #rows
end

local function findBroliBoss()
    local arena = Workspace:FindFirstChild("BossArena")
    if not arena then return nil end

    -- The live model is named "Broli" in the observed Workspace hierarchy.
    local exact = arena:FindFirstChild("Broli", true)
    if exact and exact:IsA("Model") then return exact end

    -- Fallback for a spelling change or a renamed model in a later round.
    for _, object in ipairs(arena:GetDescendants()) do
        if object:IsA("Model") then
            local name = tostring(object.Name or ""):lower()
            if name == "broli" or name == "broly" then return object end
        end
    end
    return nil
end

local function getBroliRoot(model)
    if not model then return nil end
    local root = model:FindFirstChild("HumanoidRootPart") or model.PrimaryPart
    if root and root:IsA("BasePart") then return root end
    return nil
end

local function scanBrolyArenaCoordinates()
    addLog("== BROLY ARENA COORDINATE SCAN ==")
    local data = getPlayerData()
    addLog("PLAYER DIMENSION: " .. tostring(data and data.SpawnDimension or "unavailable"))

    local arena = Workspace:FindFirstChild("BossArena")
    if not arena then
        addLog("ARENA SCAN ERROR: Workspace.BossArena not found")
        addLog("== END BROLY ARENA COORDINATE SCAN ==")
        return false
    end

    addLog("ARENA PATH: " .. arena:GetFullName() .. " | class=" .. arena.ClassName)
    local playerRoot = hrp()
    if playerRoot then
        local p = playerRoot.Position
        addLog(string.format("PLAYER ROOT: X=%.2f Y=%.2f Z=%.2f", p.X, p.Y, p.Z))
    else
        addLog("PLAYER ROOT: unavailable")
    end

    local boss = findBroliBoss()
    local bossRoot = getBroliRoot(boss)
    if bossRoot then
        local p = bossRoot.Position
        addLog(string.format("BROLI ROOT: X=%.2f Y=%.2f Z=%.2f | path=%s",
            p.X, p.Y, p.Z, bossRoot:GetFullName()))
    else
        addLog("BROLI ROOT: unavailable")
    end

    local ok, descendants = pcall(function() return arena:GetDescendants() end)
    if not ok then
        addLog("ARENA SCAN ERROR: unable to read BossArena descendants")
        addLog("== END BROLY ARENA COORDINATE SCAN ==")
        return false
    end

    local minX, minY, minZ = math.huge, math.huge, math.huge
    local maxX, maxY, maxZ = -math.huge, -math.huge, -math.huge
    local staticParts, skippedParts = 0, 0
    local markers, largestParts = {}, {}

    local function includePoint(point)
        minX = math.min(minX, point.X)
        minY = math.min(minY, point.Y)
        minZ = math.min(minZ, point.Z)
        maxX = math.max(maxX, point.X)
        maxY = math.max(maxY, point.Y)
        maxZ = math.max(maxZ, point.Z)
    end

    local function isRigPart(part)
        local model = part:FindFirstAncestorOfClass("Model")
        while model and model ~= arena do
            if model:FindFirstChildOfClass("Humanoid") then
                return true
            end
            model = model.Parent and model.Parent:FindFirstAncestorOfClass("Model") or nil
        end
        return false
    end

    for _, object in ipairs(descendants) do
        if object:IsA("BasePart") then
            local excluded = (boss and object:IsDescendantOf(boss))
                or (LP.Character and object:IsDescendantOf(LP.Character))
                or isRigPart(object)
            if excluded then
                skippedParts = skippedParts + 1
            else
                local partOK = pcall(function()
                    local cf, size = object.CFrame, object.Size
                    for sx = -1, 1, 2 do
                        for sy = -1, 1, 2 do
                            for sz = -1, 1, 2 do
                                includePoint(cf:PointToWorldSpace(Vector3.new(
                                    size.X * 0.5 * sx,
                                    size.Y * 0.5 * sy,
                                    size.Z * 0.5 * sz
                                )))
                            end
                        end
                    end
                    local volume = math.abs(size.X * size.Y * size.Z)
                    largestParts[#largestParts + 1] = {
                        part = object,
                        volume = volume,
                    }
                    local lowerName = tostring(object.Name):lower()
                    if lowerName:find("spawn", 1, true)
                        or lowerName:find("floor", 1, true)
                        or lowerName:find("ground", 1, true)
                        or lowerName:find("platform", 1, true) then
                        markers[#markers + 1] = object
                    end
                    staticParts = staticParts + 1
                end)
                if not partOK then
                    skippedParts = skippedParts + 1
                end
            end
        end
    end

    addLog(string.format("ARENA STATIC GEOMETRY: parts=%d | skipped rigs/boss/player=%d",
        staticParts, skippedParts))
    if staticParts == 0 or minX == math.huge then
        addLog("ARENA BOUNDS: no static BaseParts found under Workspace.BossArena")
        addLog("Check the arena hierarchy with Scan Broly and send those logs.")
        addLog("== END BROLY ARENA COORDINATE SCAN ==")
        return false
    end

    local centerX, centerY, centerZ = (minX + maxX) * 0.5, (minY + maxY) * 0.5, (minZ + maxZ) * 0.5
    addLog(string.format("ARENA BOUNDS X: %.2f .. %.2f | width=%.2f", minX, maxX, maxX - minX))
    addLog(string.format("ARENA BOUNDS Y: %.2f .. %.2f | height=%.2f", minY, maxY, maxY - minY))
    addLog(string.format("ARENA BOUNDS Z: %.2f .. %.2f | depth=%.2f", minZ, maxZ, maxZ - minZ))
    addLog(string.format("ARENA GEOMETRIC CENTER: X=%.2f Y=%.2f Z=%.2f", centerX, centerY, centerZ))
    addLog(string.format("ARENA XZ CENTER CANDIDATE: X=%.2f Z=%.2f | lowest geometry Y=%.2f",
        centerX, centerZ, minY))
    addLog("NOTE: bounds center is geometric; lowest geometry Y is not guaranteed to be the walkable floor.")

    table.sort(markers, function(a, b)
        return tostring(a.Name) < tostring(b.Name)
    end)
    addLog("ARENA SPAWN/FLOOR MARKERS=" .. tostring(#markers))
    for index, part in ipairs(markers) do
        if index > 20 then
            addLog("ARENA MARKER output capped at 20")
            break
        end
        local p = part.Position
        addLog(string.format("MARKER #%d %s | pos=(%.2f, %.2f, %.2f) | size=(%.2f, %.2f, %.2f)",
            index, part:GetFullName(), p.X, p.Y, p.Z,
            part.Size.X, part.Size.Y, part.Size.Z))
    end

    table.sort(largestParts, function(a, b) return a.volume > b.volume end)
    addLog("LARGEST STATIC ARENA PARTS:")
    for index, row in ipairs(largestParts) do
        if index > 10 then break end
        local part, p = row.part, row.part.Position
        addLog(string.format("PART #%d %s | volume=%.1f | pos=(%.2f, %.2f, %.2f) | size=(%.2f, %.2f, %.2f)",
            index, part:GetFullName(), row.volume, p.X, p.Y, p.Z,
            part.Size.X, part.Size.Y, part.Size.Z))
    end

    addLog("== END BROLY ARENA COORDINATE SCAN ==")
    return true
end

local function restoreBrolyLoopPlayer(generation)
    local record = S.brolyLoopRestore
    if not record then return end
    if generation ~= nil and record.generation ~= generation then return end
    S.brolyLoopRestore = nil
    if type(record.restore) == "function" then
        pcall(record.restore)
    end
end

local function brolyDamageContext()
    local playerHumanoid = getLocalHumanoid()
    local playerRoot = hrp()
    local boss = findBroliBoss()
    local bossRoot = getBroliRoot(boss)
    local distance = nil
    if playerRoot and bossRoot then
        distance = (playerRoot.Position - bossRoot.Position).Magnitude
    end
    return playerHumanoid, playerRoot, boss, bossRoot, distance
end

local function brolyDamagePosition(part)
    if not part then return "missing" end
    local p = part.Position
    return string.format("(%.1f, %.1f, %.1f)", p.X, p.Y, p.Z)
end

local function finishBrolyDamageMonitor(monitor, reason)
    if not monitor or monitor.summaryLogged then return end
    monitor.summaryLogged = true
    monitor.active = false
    if monitor.connection then
        pcall(function() monitor.connection:Disconnect() end)
        monitor.connection = nil
    end
    if S.brolyDamageMonitor == monitor then
        S.brolyDamageMonitor = nil
    end
    addLog(string.format(
        "BROLY DAMAGE MONITOR END: %s | duration=%.2fs | events=%d | totalLoss=%.2f | HP=%.2f->%.2f",
        tostring(reason or "stopped"), math.max(0, os.clock() - monitor.startedAt),
        monitor.damageEvents, monitor.totalDamage, monitor.startHP, monitor.lastHP
    ))
end

local function stopBrolyDamageMonitor(reason)
    local monitor = S.brolyDamageMonitor
    if monitor then finishBrolyDamageMonitor(monitor, reason or "stopped") end
end

local function startBrolyDamageMonitor(scope, duration)
    local existing = S.brolyDamageMonitor
    if existing and existing.active then
        if duration == nil then
            finishBrolyDamageMonitor(existing, "replaced by full-loop monitor")
        else
            addLog("BROLY DAMAGE MONITOR: already active (" .. tostring(existing.scope) .. ")")
            return false
        end
    end

    local monitoredHumanoid = getLocalHumanoid()
    if not monitoredHumanoid then
        addLog("BROLY DAMAGE MONITOR BLOCKED: player Humanoid unavailable")
        return false
    end

    local generation = (tonumber(S.brolyDamageGeneration) or 0) + 1
    S.brolyDamageGeneration = generation
    local startHP = monitoredHumanoid.Health
    local monitor = {
        generation = generation,
        scope = tostring(scope or "manual"),
        active = true,
        startedAt = os.clock(),
        startHP = startHP,
        lastHP = startHP,
        minHP = startHP,
        damageEvents = 0,
        totalDamage = 0,
        connection = nil,
        summaryLogged = false,
    }
    S.brolyDamageMonitor = monitor

    addLog(string.format(
        "BROLY DAMAGE MONITOR START: %s | duration=%s | HP=%.2f/%.2f",
        monitor.scope, duration and (tostring(duration) .. "s") or "while loop runs",
        startHP, monitoredHumanoid.MaxHealth
    ))

    monitor.connection = monitoredHumanoid.HealthChanged:Connect(function(newHealth)
        if not monitor.active or S.brolyDamageMonitor ~= monitor then return end
        if type(newHealth) ~= "number" then return end

        local oldHealth = monitor.lastHP or newHealth
        monitor.lastHP = newHealth
        monitor.minHP = math.min(monitor.minHP, newHealth)

        local lost = oldHealth - newHealth
        if lost > 0.01 then
            monitor.damageEvents = monitor.damageEvents + 1
            monitor.totalDamage = monitor.totalDamage + lost

            local playerHumanoid, playerRoot, _, bossRoot, distance = brolyDamageContext()
            local state = "unknown"
            if playerHumanoid then
                pcall(function() state = tostring(playerHumanoid:GetState()) end)
            end
            local anchored = playerRoot and tostring(playerRoot.Anchored) or "n/a"
            local distanceText = distance and string.format("%.1f", distance) or "n/a"
            addLog(string.format(
                "BROLY PLAYER DAMAGE EVENT: t=%.3fs | loss=%.2f | HP=%.2f->%.2f | phase=%s | anchored=%s | player=%s | bossDist=%s | boss=%s | state=%s",
                os.clock() - monitor.startedAt, lost, oldHealth, newHealth,
                tostring(S.brolyLoopPhase or "IDLE"), anchored,
                brolyDamagePosition(playerRoot), distanceText,
                brolyDamagePosition(bossRoot), state
            ))
        end
    end)

    task.spawn(function()
        local nextSampleAt = 0
        while monitor.active and S.brolyDamageMonitor == monitor do
            task.wait(0.2)
            if not monitor.active or S.brolyDamageMonitor ~= monitor then break end

            local elapsed = os.clock() - monitor.startedAt
            if duration and elapsed >= duration then
                finishBrolyDamageMonitor(monitor, "duration complete")
                break
            end

            if elapsed >= nextSampleAt then
                local currentHumanoid, playerRoot, _, bossRoot, distance = brolyDamageContext()
                if currentHumanoid ~= monitoredHumanoid then
                    finishBrolyDamageMonitor(monitor, "player Humanoid changed")
                    break
                end
                local state = "unknown"
                pcall(function() state = tostring(currentHumanoid:GetState()) end)
                local anchored = playerRoot and tostring(playerRoot.Anchored) or "n/a"
                local distanceText = distance and string.format("%.1f", distance) or "n/a"
                addLog(string.format(
                    "BROLY PLAYER HP SAMPLE: t=%.1fs | HP=%.2f/%.2f | delta=%+.2f | phase=%s | anchored=%s | player=%s | bossDist=%s | state=%s",
                    elapsed, currentHumanoid.Health, currentHumanoid.MaxHealth,
                    currentHumanoid.Health - monitor.startHP,
                    tostring(S.brolyLoopPhase or "IDLE"), anchored,
                    brolyDamagePosition(playerRoot), distanceText, state
                ))
                nextSampleAt = elapsed + 1.0
            end
        end
        if monitor.active and S.brolyDamageMonitor == monitor then
            finishBrolyDamageMonitor(monitor, "monitor task ended")
        end
    end)

    return true
end

local function sampleBrolyPlayerHP()
    if S.brolyLoopOn then
        addLog("BROLY HP SAMPLE: full-loop damage monitor is already active")
        return
    end
    startBrolyDamageMonitor("manual 15-second test", 15)
end

local function brolyTraceObjectPosition(object)
    if not object then return nil end
    local ok, position = pcall(function()
        if object:IsA("BasePart") then return object.Position end
        if object:IsA("Attachment") then return object.WorldPosition end
        if object:IsA("Model") then return object:GetPivot().Position end
        local parent = object.Parent
        while parent and parent ~= Workspace do
            if parent:IsA("BasePart") then return parent.Position end
            if parent:IsA("Model") then return parent:GetPivot().Position end
            parent = parent.Parent
        end
        return nil
    end)
    return ok and position or nil
end

local function brolyTraceAppend(list, item, cap)
    list[#list + 1] = item
    while #list > cap do table.remove(list, 1) end
end

local function brolyTraceAnimationInfo(track)
    local animationId = "unknown"
    local animationName = "unknown"
    local priority = "unknown"
    local timePosition = 0
    local length = 0
    local looped = false
    pcall(function()
        local anim = track.Animation
        if anim then
            animationId = tostring(anim.AnimationId)
            animationName = tostring(anim.Name)
        end
        priority = tostring(track.Priority)
        timePosition = tonumber(track.TimePosition) or 0
        length = tonumber(track.Length) or 0
        looped = track.Looped
    end)
    return string.format("id=%s name=%s priority=%s time=%.2f/%.2f looped=%s",
        animationId, animationName, priority, timePosition, length, tostring(looped))
end

local function brolyTraceActiveAnimations(animator)
    local output = {}
    if not animator then return output end
    local ok, tracks = pcall(function() return animator:GetPlayingAnimationTracks() end)
    if not ok or type(tracks) ~= "table" then return output end
    for _, track in ipairs(tracks) do
        local priority = ""
        pcall(function() priority = tostring(track.Priority) end)
        if priority:find("Action", 1, true) then
            if #output >= 12 then break end
            output[#output + 1] = brolyTraceAnimationInfo(track)
        end
    end
    return output
end

local function finishBrolyAoETrace(trace, reason)
    if not trace or trace.finished then return end
    local aggregate = trace.touchAggregate
    if aggregate and aggregate.count > 0 then
        local names = {}
        for name in pairs(aggregate.names) do
            if #names >= 12 then break end
            names[#names + 1] = name
        end
        table.sort(names)
        addLog(string.format(
            "BROLY AOE TOUCH AGGREGATE FINAL: events=%d uniqueContactParts=%d names=%s sample={%s}",
            aggregate.count, #names, table.concat(names, ","), tostring(aggregate.lastSample)
        ))
    end
    if trace.ballTouchAggregate and trace.ballTouchAggregate.count > 0 then
        local ballAggregate = trace.ballTouchAggregate
        local names = {}
        for name in pairs(ballAggregate.names) do
            if #names >= 12 then break end
            names[#names + 1] = name
        end
        table.sort(names)
        addLog(string.format(
            "BROLY AOE BALL CONTACT AGGREGATE FINAL: events=%d uniqueContactParts=%d names=%s sample={%s}",
            ballAggregate.count, #names, table.concat(names, ","), tostring(ballAggregate.lastSample)
        ))
        ballAggregate.count, ballAggregate.names, ballAggregate.lastSample = 0, {}, ""
    end
    trace.finished = true
    trace.active = false
    for _, connection in ipairs(trace.connections) do
        pcall(function() connection:Disconnect() end)
    end
    trace.connections = {}
    if S.brolyAoETrace == trace then S.brolyAoETrace = nil end
    addLog(string.format(
        "BROLY AOE TRACE END: reason=%s | duration=%.2fs | damageEvents=%d | animations=%d | HitParts=%d | HitPartTouches=%d | Balls=%d | BallContacts=%d",
        tostring(reason or "stopped"), os.clock() - trace.startedAt,
        trace.damageEvents, trace.animationCount, trace.hitPartCount or 0, trace.touchEvents or 0,
        trace.ballCount or 0, trace.ballTouchEvents or 0
    ))
end

local function stopBrolyAoETrace(reason)
    local trace = S.brolyAoETrace
    if not trace then
        addLog("BROLY AOE TRACE: no trace is active")
        return
    end
    finishBrolyAoETrace(trace, reason or "manual stop")
end

local function startBrolyAoETrace()
    if S.brolyAoETrace then
        addLog("BROLY AOE TRACE: already active; use Stop AoE Trace first")
        return
    end
    local data = getPlayerData()
    if not data or tostring(data.SpawnDimension) ~= "Dimension 2" then
        addLog("BROLY AOE TRACE BLOCKED: enter Dimension 2 first")
        return
    end

    -- The boss model and local character can replicate/respawn at different times.
    -- Wait briefly for both Humanoids instead of failing on the first button press.
    addLog("BROLY AOE TRACE: checking Broli/player Humanoid readiness (max wait 10s)")
    local boss, bossHumanoid, animator, playerHumanoid
    local waitStarted = os.clock()
    local lastReadiness = ""
    repeat
        boss = findBroliBoss()
        bossHumanoid = boss and boss:FindFirstChildOfClass("Humanoid")
        animator = bossHumanoid and bossHumanoid:FindFirstChildOfClass("Animator")
        playerHumanoid = getLocalHumanoid()

        local missing = {}
        if not (boss and boss.Parent) then missing[#missing + 1] = "Broli model" end
        if not (bossHumanoid and bossHumanoid.Parent) then missing[#missing + 1] = "Broli Humanoid" end
        if not (playerHumanoid and playerHumanoid.Parent) then missing[#missing + 1] = "player Humanoid" end
        local state = #missing > 0 and table.concat(missing, ", ") or "ready"
        if state ~= lastReadiness then
            addLog("BROLY AOE TRACE READINESS: " .. state)
            lastReadiness = state
        end
        if #missing == 0 then break end
        task.wait(0.25)
    until os.clock() - waitStarted >= 10

    if not (boss and boss.Parent and bossHumanoid and bossHumanoid.Parent
        and playerHumanoid and playerHumanoid.Parent) then
        local missing = {}
        if not (boss and boss.Parent) then missing[#missing + 1] = "Broli model" end
        if not (bossHumanoid and bossHumanoid.Parent) then missing[#missing + 1] = "Broli Humanoid" end
        if not (playerHumanoid and playerHumanoid.Parent) then missing[#missing + 1] = "player Humanoid" end
        addLog("BROLY AOE TRACE BLOCKED after 10s: missing " .. table.concat(missing, ", "))
        addLog("BROLY AOE TRACE HINT: confirm Dimension 2 is fully loaded and your character has finished spawning")
        return
    end
    if not animator then
        addLog("BROLY AOE TRACE WARNING: Broli Animator unavailable; HitPart/HP monitoring will continue without animation events")
    end

    local trace = {
        active = true,
        finished = false,
        startedAt = os.clock(),
        startPlayerHP = playerHumanoid.Health,
        lastPlayerHP = playerHumanoid.Health,
        damageEvents = 0,
        animationCount = 0,
        hitPartCount = 0,
        touchEvents = 0,
        animationEvents = {},
        effectEvents = {},
        targetEvents = {},
        seenAnimations = {},
        seenHitParts = {},
        seenWooshSounds = {},
        seenTargets = setmetatable({}, {__mode = "k"}),
        seenBalls = setmetatable({}, {__mode = "k"}),
        instanceIds = setmetatable({}, {__mode = "k"}),
        instanceCounters = {},
        contactEvents = {},
        watchedFolders = {},
        watchedHeads = setmetatable({}, {__mode = "k"}),
        touchDebounce = setmetatable({}, {__mode = "k"}),
        touchAggregate = {count = 0, names = {}, lastSample = "", lastInstanceId = "unknown", lastLoggedAt = os.clock()},
        ballCount = 0,
        ballTouchEvents = 0,
        ballTouchAggregate = {count = 0, names = {}, lastSample = "", lastLoggedAt = os.clock()},
        ballObjects = {},
        hitPartObjects = {},
        connections = {},
        boss = boss,
        bossHumanoid = bossHumanoid,
        animator = animator,
        playerHumanoid = playerHumanoid,
    }
    S.brolyAoETraceGeneration = (tonumber(S.brolyAoETraceGeneration) or 0) + 1
    trace.generation = S.brolyAoETraceGeneration
    S.brolyAoETrace = trace

    local function addConnection(connection)
        if connection then trace.connections[#trace.connections + 1] = connection end
    end

    local function safePath(object)
        local path = "unknown"
        if object then pcall(function() path = object:GetFullName() end) end
        return path
    end

    local function distanceText(a, b)
        if not a or not b then return "n/a" end
        local ok, distance = pcall(function() return (a - b).Magnitude end)
        return ok and string.format("%.1f", distance) or "n/a"
    end

    local function distanceNumber(a, b)
        if not a or not b then return nil end
        local ok, distance = pcall(function() return (a - b).Magnitude end)
        return ok and distance or nil
    end

    local function traceObjectId(object, kind)
        if not object then return tostring(kind or "OBJECT") .. "-UNKNOWN" end
        local existing = trace.instanceIds[object]
        if existing then return existing end
        local category = tostring(kind or "OBJECT"):upper()
        trace.instanceCounters[category] = (trace.instanceCounters[category] or 0) + 1
        local assigned = string.format("%s-%02d", category, trace.instanceCounters[category])
        trace.instanceIds[object] = assigned
        return assigned
    end

    local function hitPartSnapshot(part)
        local position, size = nil, "unknown"
        local canTouch, canCollide, transparency, anchored = "?", "?", "?", "?"
        pcall(function()
            position = part.Position
            size = tostring(part.Size)
            canTouch = tostring(part.CanTouch)
            canCollide = tostring(part.CanCollide)
            transparency = string.format("%.3f", part.Transparency)
            anchored = tostring(part.Anchored)
        end)
        local playerRoot = hrp()
        local bossRoot = getBroliRoot(findBroliBoss())
        local parentPath = part.Parent and safePath(part.Parent) or "nil"
        return {
            position = position,
            size = size,
            canTouch = canTouch,
            canCollide = canCollide,
            transparency = transparency,
            anchored = anchored,
            playerDistance = distanceText(position, playerRoot and playerRoot.Position),
            bossDistance = distanceText(position, bossRoot and bossRoot.Position),
            parentPath = parentPath,
        }
    end

    local function recordHitPartEvent(part, eventName, extra)
        if not trace.active or not part then return end
        local now = os.clock()
        local snap = hitPartSnapshot(part)
        local instanceId = traceObjectId(part, "HITPART")
        local positionText = snap.position and tostring(snap.position) or "missing"
        local extraText = extra and (" | detail=" .. tostring(extra)) or ""
        local line = string.format(
            "BROLY AOE HITPART: id=%s | t=%.3fs | event=%s | pos=%s | playerDist=%s | bossDist=%s | size=%s | CanTouch=%s | CanCollide=%s | Transparency=%s | Anchored=%s | parent=%s%s",
            instanceId, now - trace.startedAt, tostring(eventName), positionText,
            snap.playerDistance, snap.bossDistance, snap.size,
            snap.canTouch, snap.canCollide, snap.transparency,
            snap.anchored, snap.parentPath, extraText
        )
        brolyTraceAppend(trace.effectEvents, {
            t = now,
            instanceId = instanceId,
            event = tostring(eventName),
            class = "BasePart",
            name = "HitPart",
            path = safePath(part),
            position = positionText,
            playerDistance = snap.playerDistance,
            bossDistance = snap.bossDistance,
            properties = string.format("Size=%s CanTouch=%s CanCollide=%s Transparency=%s Anchored=%s",
                snap.size, snap.canTouch, snap.canCollide, snap.transparency, snap.anchored),
            detail = tostring(extra or ""),
        }, 180)
        -- Stored for the compact damage-centered report; no per-change log spam.
    end

    local function recordWooshEvent(part, sound, source)
        local now = os.clock()
        local soundInfo = "unknown"
        pcall(function()
            soundInfo = string.format("Playing=%s TimePosition=%.2f Volume=%.2f PlaybackSpeed=%.2f SoundId=%s",
                tostring(sound.Playing), sound.TimePosition, sound.Volume,
                sound.PlaybackSpeed, tostring(sound.SoundId))
        end)
        local position = brolyTraceObjectPosition(sound)
        local playerRoot = hrp()
        local bossRoot = getBroliRoot(findBroliBoss())
        local positionText = position and tostring(position) or "unknown"
        local eventName = "Woosh playback/" .. tostring(source)
        brolyTraceAppend(trace.effectEvents, {
            t = now,
            event = eventName,
            class = "Sound",
            name = "Woosh",
            path = safePath(sound),
            position = positionText,
            playerDistance = distanceText(position, playerRoot and playerRoot.Position),
            bossDistance = distanceText(position, bossRoot and bossRoot.Position),
            properties = soundInfo,
        }, 180)
        -- Woosh playback is retained in effectEvents and summarized near damage.
    end

    local function recordTargetEvent(object, targetLabel, eventName, extra)
        if not trace.active or not object then return end
        local now = os.clock()
        local position = brolyTraceObjectPosition(object)
        local playerRoot = hrp()
        local bossRoot = getBroliRoot(findBroliBoss())
        local properties = {}
        local className = "unknown"
        pcall(function() className = object.ClassName end)
        if object:IsA("BasePart") then
            pcall(function()
                properties[#properties + 1] = "Size=" .. tostring(object.Size)
                properties[#properties + 1] = "CanTouch=" .. tostring(object.CanTouch)
                properties[#properties + 1] = "CanCollide=" .. tostring(object.CanCollide)
                properties[#properties + 1] = "Transparency=" .. string.format("%.3f", object.Transparency)
                properties[#properties + 1] = "Anchored=" .. tostring(object.Anchored)
                properties[#properties + 1] = "Velocity=" .. tostring(object.AssemblyLinearVelocity)
            end)
        end
        if object:IsA("Sound") then
            pcall(function()
                properties[#properties + 1] = "Playing=" .. tostring(object.Playing)
                properties[#properties + 1] = "TimePosition=" .. string.format("%.2f", object.TimePosition)
                properties[#properties + 1] = "Volume=" .. string.format("%.2f", object.Volume)
                properties[#properties + 1] = "PlaybackSpeed=" .. string.format("%.2f", object.PlaybackSpeed)
                properties[#properties + 1] = "SoundId=" .. tostring(object.SoundId)
            end)
        end
        pcall(function()
            if object:IsA("Explosion") then
                properties[#properties + 1] = "BlastRadius=" .. tostring(object.BlastRadius)
                properties[#properties + 1] = "BlastPressure=" .. tostring(object.BlastPressure)
                properties[#properties + 1] = "DestroyJointRadiusPercent=" .. tostring(object.DestroyJointRadiusPercent)
                properties[#properties + 1] = "Position=" .. tostring(object.Position)
            end
        end)
        local path = safePath(object)
        local positionText = position and tostring(position) or "unknown"
        local propertyText = #properties > 0 and table.concat(properties, " | ") or "no class-specific properties"
        local labelText = tostring(targetLabel)
        local objectKind = "OBJECT"
        if labelText:find("Ball.Explosion", 1, true) then
            objectKind = "EXPLOSION"
        elseif labelText:find("Ball", 1, true) then
            objectKind = "BALL"
        elseif labelText:find("HitBox", 1, true) then
            objectKind = "HITBOX"
        elseif labelText:find("Blast", 1, true) then
            objectKind = "BLAST"
        end
        local instanceId = traceObjectId(object, objectKind)
        brolyTraceAppend(trace.targetEvents, {
            t = now, target = tostring(targetLabel), event = tostring(eventName),
            instanceId = instanceId, path = path, className = className, position = positionText,
            playerDistance = distanceText(position, playerRoot and playerRoot.Position),
            bossDistance = distanceText(position, bossRoot and bossRoot.Position),
            properties = propertyText, detail = tostring(extra or ""),
        }, 240)
        -- Lifecycle/property records stay in memory; damage reports select only useful events.
    end

    local function watchTargetObject(object, targetLabel)
        if not object or trace.seenTargets[object] then return end
        trace.seenTargets[object] = true
        recordTargetEvent(object, targetLabel, "observed/created")
        local ancestryOK, ancestryConnection = pcall(function()
            return object.AncestryChanged:Connect(function(_, parent)
                if trace.active then
                    recordTargetEvent(object, targetLabel, "ancestry changed",
                        parent and safePath(parent) or "parent=nil")
                end
            end)
        end)
        if ancestryOK then addConnection(ancestryConnection) end
        local destroyingOK, destroyingConnection = pcall(function()
            return object.Destroying:Connect(function()
                if trace.active then recordTargetEvent(object, targetLabel, "Destroying") end
            end)
        end)
        if destroyingOK then addConnection(destroyingConnection) end

        local props = {}
        pcall(function()
            if object:IsA("BasePart") then
                if tostring(targetLabel):find("MouseIgnore.Ball", 1, true) then
                    -- Ball geometry is sampled at a controlled cadence below.
                    props = {"CanTouch", "CanCollide", "Anchored"}
                else
                    props = {"CFrame", "Size", "CanTouch", "CanCollide", "Transparency", "Anchored"}
                end
            elseif object:IsA("Sound") then
                props = {"Playing", "SoundId", "Volume", "PlaybackSpeed"}
            elseif object:IsA("Explosion") then
                props = {"Position", "BlastRadius", "BlastPressure", "DestroyJointRadiusPercent"}
            end
        end)
        local lastTargetPosition = brolyTraceObjectPosition(object)
        local lastTargetMoveLogAt = os.clock()
        for _, propertyName in ipairs(props) do
            local propertyOK, propertyConnection = pcall(function()
                return object:GetPropertyChangedSignal(propertyName):Connect(function()
                    if not trace.active then return end
                    if propertyName == "CFrame" then
                        local currentPosition = brolyTraceObjectPosition(object)
                        if currentPosition and lastTargetPosition then
                            local moved = (currentPosition - lastTargetPosition).Magnitude
                            local now = os.clock()
                            lastTargetPosition = currentPosition
                            if moved < 2 and (moved < 0.5 or now - lastTargetMoveLogAt < 0.20) then
                                return
                            end
                            lastTargetMoveLogAt = now
                        end
                    end
                    recordTargetEvent(object, targetLabel, propertyName .. " changed")
                end)
            end)
            if propertyOK then addConnection(propertyConnection) end
        end
        if object:IsA("Sound") then
            local playing = false
            pcall(function() playing = object.Playing end)
            if playing then recordTargetEvent(object, targetLabel, "already playing at observation") end
        end
    end

    local function flushBallTouchAggregate(final)
        local aggregate = trace.ballTouchAggregate
        if not aggregate or aggregate.count <= 0 then return end
        local names = {}
        for name in pairs(aggregate.names) do
            if #names >= 12 then break end
            names[#names + 1] = name
        end
        table.sort(names)
        local summary = string.format(
            "events=%d uniqueContactParts=%d names=%s sample={%s}",
            aggregate.count, #names, table.concat(names, ","), tostring(aggregate.lastSample)
        )
        addLog("BROLY AOE BALL CONTACT AGGREGATE" .. (final and " FINAL" or "") .. ": " .. summary)
        aggregate.count, aggregate.names, aggregate.lastSample = 0, {}, ""
        aggregate.lastLoggedAt = os.clock()
    end

    local function watchBallForExplosion(ball, source)
        if not ball or not ball:IsA("BasePart") or ball.Name ~= "Ball" then return end
        if trace.seenBalls[ball] then return end
        trace.seenBalls[ball] = true
        trace.ballCount = trace.ballCount + 1
        local targetLabel = "MouseIgnore.Ball (" .. tostring(source) .. ")"
        local instanceId = traceObjectId(ball, "BALL")
        trace.ballObjects[#trace.ballObjects + 1] = {
            object = ball, instanceId = instanceId, seenAt = os.clock(),
        }
        watchTargetObject(ball, targetLabel)

        -- Observe local-character contacts only. This does not change CanTouch,
        -- collision groups, position, size, or any server-side state.
        local perBallDebounce = setmetatable({}, {__mode = "k"})
        local touchedOK, touchedConnection = pcall(function()
            return ball.Touched:Connect(function(otherPart)
                if not trace.active or not otherPart then return end
                local character = LP.Character
                if not character or not otherPart:IsDescendantOf(character) then return end
                local now = os.clock()
                local lastTouch = perBallDebounce[otherPart] or 0
                if now - lastTouch < 0.25 then return end
                perBallDebounce[otherPart] = now

                local ballPosition, contactPosition, rootPosition
                pcall(function() ballPosition = ball.Position end)
                pcall(function() contactPosition = otherPart.Position end)
                local playerRoot = hrp()
                pcall(function() rootPosition = playerRoot and playerRoot.Position end)
                local size, transparency, canTouch, canCollide = "unknown", "?", "?", "?"
                pcall(function()
                    size = tostring(ball.Size)
                    transparency = string.format("%.3f", ball.Transparency)
                    canTouch = tostring(ball.CanTouch)
                    canCollide = tostring(ball.CanCollide)
                end)

                local hitToContact = distanceText(ballPosition, contactPosition)
                local contactToRoot = distanceText(contactPosition, rootPosition)
                local ballToRoot = distanceText(ballPosition, rootPosition)
                local detail = string.format(
                    "id=%s | other=%s | ball=%s | contact=%s | playerRoot=%s | ballToContact=%s | contactToRoot=%s | ballToRoot=%s | Size=%s | CanTouch=%s | CanCollide=%s | Transparency=%s",
                    instanceId, safePath(otherPart), tostring(ballPosition), tostring(contactPosition),
                    tostring(rootPosition), hitToContact, contactToRoot, ballToRoot,
                    size, canTouch, canCollide, transparency
                )

                trace.ballTouchEvents = trace.ballTouchEvents + 1
                local aggregate = trace.ballTouchAggregate
                aggregate.count = aggregate.count + 1
                aggregate.names[tostring(otherPart.Name)] = true
                aggregate.lastSample = detail
                brolyTraceAppend(trace.contactEvents, {
                    t = now, kind = "BALL", instanceId = instanceId,
                    contactName = tostring(otherPart.Name),
                    centerDistance = distanceNumber(ballPosition, rootPosition),
                    contactDistance = distanceNumber(ballPosition, contactPosition),
                    detail = detail,
                }, 480)

                -- Raw callbacks are retained for correlation, but only aggregate summaries are logged.
                if now - aggregate.lastLoggedAt >= 0.60 then
                    flushBallTouchAggregate(false)
                end
            end)
        end)
        if touchedOK then addConnection(touchedConnection) end
        if not touchedOK then
            addLog("BROLY AOE BALL CONTACT WATCH WARNING: Touched observer could not be attached")
        end

        for _, descendant in ipairs(ball:GetDescendants()) do
            if descendant.Name == "Explosion" then
                watchTargetObject(descendant, "MouseIgnore.Ball.Explosion")
            end
        end
        local childOK, childConnection = pcall(function()
            return ball.DescendantAdded:Connect(function(descendant)
                if trace.active and descendant.Name == "Explosion" then
                    watchTargetObject(descendant, "MouseIgnore.Ball.Explosion")
                end
            end)
        end)
        if childOK then addConnection(childConnection) end

        local milestones = {50, 100, 150, 200}
        local milestoneLogged = {}
        local initialSize = ball.Size
        local previousMax = math.max(initialSize.X, initialSize.Y, initialSize.Z)
        local previousSize = initialSize
        local previousTransparency = nil
        local previousPosition = nil
        local lastSampleLogAt = 0
        local sampleCount = 0
        task.spawn(function()
            while trace.active and ball.Parent do
                task.wait(0.15)
                if not trace.active or not ball.Parent then break end

                local ok, size, transparency, position, velocity, canTouch, canCollide, anchored =
                    pcall(function()
                        return ball.Size, ball.Transparency, ball.Position,
                            ball.AssemblyLinearVelocity, ball.CanTouch, ball.CanCollide, ball.Anchored
                    end)
                if not ok or not size or not position then break end

                sampleCount = sampleCount + 1
                local maxSize = math.max(size.X, size.Y, size.Z)
                local sizeDelta = previousSize and (size - previousSize).Magnitude or 0
                local transparencyDelta = previousTransparency and math.abs(transparency - previousTransparency) or 0
                local movement = previousPosition and (position - previousPosition).Magnitude or 0
                local now = os.clock()
                local sampleReasons = {}

                for _, milestone in ipairs(milestones) do
                    if not milestoneLogged[milestone] and previousMax < milestone and maxSize >= milestone then
                        milestoneLogged[milestone] = true
                        local milestoneText = string.format(
                            "size milestone %d reached | currentSize=%s | transparency=%.3f | position=%s",
                            milestone, tostring(size), transparency, tostring(position)
                        )
                        recordTargetEvent(ball, "MouseIgnore.Ball", "size milestone " .. tostring(milestone), milestoneText)
                        sampleReasons[#sampleReasons + 1] = "milestone=" .. tostring(milestone)
                    end
                end

                if sizeDelta >= 6 then sampleReasons[#sampleReasons + 1] = string.format("sizeDelta=%.2f", sizeDelta) end
                if transparencyDelta >= 0.08 then
                    sampleReasons[#sampleReasons + 1] = string.format("transparencyDelta=%.3f", transparencyDelta)
                end
                if movement >= 6 then sampleReasons[#sampleReasons + 1] = string.format("movement=%.2f", movement) end

                -- A heartbeat sample is emitted at most twice per second when the
                -- Ball is changing, while milestones are always emitted immediately.
                local changing = sizeDelta >= 1 or transparencyDelta >= 0.02 or movement >= 1
                if #sampleReasons > 0 or (changing and now - lastSampleLogAt >= 0.50) then
                    local reason = #sampleReasons > 0 and table.concat(sampleReasons, ",")
                        or "controlled interval sample"
                    local sampleDetail = string.format(
                        "%s | sample=%d | Size=%s | maxAxis=%.2f | Transparency=%.3f | Position=%s | Velocity=%s | CanTouch=%s | CanCollide=%s | Anchored=%s",
                        reason, sampleCount, tostring(size), maxSize, transparency,
                        tostring(position), tostring(velocity), tostring(canTouch),
                        tostring(canCollide), tostring(anchored)
                    )
                    recordTargetEvent(ball, "MouseIgnore.Ball", "controlled sample", sampleDetail)
                    lastSampleLogAt = now
                end

                previousMax = maxSize
                previousSize = size
                previousTransparency = transparency
                previousPosition = position

                if trace.ballTouchAggregate.count > 0
                    and now - trace.ballTouchAggregate.lastLoggedAt >= 0.60 then
                    flushBallTouchAggregate(false)
                end
            end
            if trace.active then
                recordTargetEvent(ball, "MouseIgnore.Ball", "sampling ended",
                    "samples=" .. tostring(sampleCount) .. " | parent=" .. (ball.Parent and safePath(ball.Parent) or "nil"))
            end
        end)
        addLog(string.format(
            "BROLY AOE BALL WATCH START: source=%s | path=%s | initialSize=%s | CanTouch=%s | CanCollide=%s",
            tostring(source), safePath(ball), tostring(ball.Size),
            tostring(ball.CanTouch), tostring(ball.CanCollide)
        ))
    end

    local function watchBroliHead(head, source)
        if not head or trace.watchedHeads[head] then return end
        trace.watchedHeads[head] = true
        for _, descendant in ipairs(head:GetDescendants()) do
            if descendant.Name == "Blast" then
                watchTargetObject(descendant, "Broli.Head.Blast")
            end
        end
        local ok, connection = pcall(function()
            return head.DescendantAdded:Connect(function(descendant)
                if trace.active and descendant.Name == "Blast" then
                    watchTargetObject(descendant, "Broli.Head.Blast")
                end
            end)
        end)
        if ok then addConnection(connection) end
        addLog("BROLY AOE TARGET WATCH: Broli.Head descendants armed (" .. tostring(source) .. ")")
    end

    local function watchWooshSound(part, sound, source)
        if not sound or not sound:IsA("Sound") or tostring(sound.Name):lower() ~= "woosh" then return end
        if trace.seenWooshSounds[sound] then return end
        trace.seenWooshSounds[sound] = true
        local lastPlaying = false
        local function checkPlaying()
            if not trace.active or not sound.Parent then return end
            local playing = false
            pcall(function() playing = sound.Playing end)
            if playing and not lastPlaying then
                recordWooshEvent(part, sound, source)
            end
            lastPlaying = playing
        end
        local ok, connection = pcall(function()
            return sound:GetPropertyChangedSignal("Playing"):Connect(checkPlaying)
        end)
        if ok then addConnection(connection) end
        checkPlaying()
    end

    local function watchHitPart(part, source)
        if not part or not part:IsA("BasePart") or tostring(part.Name) ~= "HitPart" then return end
        local mouseIgnore = Workspace:FindFirstChild("MouseIgnore")
        if not mouseIgnore or part.Parent ~= mouseIgnore then return end
        if trace.seenHitParts[part] then return end
        trace.seenHitParts[part] = true
        trace.hitPartCount = trace.hitPartCount + 1
        trace.hitPartObjects[#trace.hitPartObjects + 1] = {
            object = part, instanceId = traceObjectId(part, "HITPART"), seenAt = os.clock(),
        }
        recordHitPartEvent(part, "observed/" .. tostring(source))

        local lastPosition = part.Position
        local lastLoggedAt = os.clock()
        local cframeOK, cframeConnection = pcall(function()
            return part:GetPropertyChangedSignal("CFrame"):Connect(function()
                if not trace.active or not part.Parent then return end
                local currentPosition = part.Position
                local moved = (currentPosition - lastPosition).Magnitude
                local now = os.clock()
                lastPosition = currentPosition
                if moved >= 2 or (moved >= 0.5 and now - lastLoggedAt >= 0.20) then
                    lastLoggedAt = now
                    recordHitPartEvent(part, string.format("CFrame moved %.2f studs", moved))
                end
            end)
        end)
        if cframeOK then addConnection(cframeConnection) end

        for _, propertyName in ipairs({"Size", "CanTouch", "CanCollide", "Transparency", "Anchored"}) do
            local propertyOK, propertyConnection = pcall(function()
                return part:GetPropertyChangedSignal(propertyName):Connect(function()
                    if trace.active then
                        recordHitPartEvent(part, propertyName .. " changed")
                    end
                end)
            end)
            if propertyOK then addConnection(propertyConnection) end
        end

        local ancestryOK, ancestryConnection = pcall(function()
            return part.AncestryChanged:Connect(function(_, parent)
                if trace.active then
                    recordHitPartEvent(part, "Parent/ancestry changed",
                        parent and safePath(parent) or "parent=nil")
                end
            end)
        end)
        if ancestryOK then addConnection(ancestryConnection) end

        local destroyingOK, destroyingConnection = pcall(function()
            return part.Destroying:Connect(function()
                if trace.active then recordHitPartEvent(part, "Destroying") end
            end)
        end)
        if destroyingOK then addConnection(destroyingConnection) end

        local touchedOK, touchedConnection = pcall(function()
            return part.Touched:Connect(function(otherPart)
                if not trace.active or not otherPart then return end
                local character = LP.Character
                if not character or not otherPart:IsDescendantOf(character) then return end
                local now = os.clock()
                local lastTouch = trace.touchDebounce[otherPart] or 0
                if now - lastTouch < 0.20 then return end
                trace.touchDebounce[otherPart] = now
                trace.touchEvents = trace.touchEvents + 1

                -- Capture HitPart, contacted character part, and HRP synchronously.
                local hitPosition, contactPosition, rootPosition
                pcall(function() hitPosition = part.Position end)
                pcall(function() contactPosition = otherPart.Position end)
                local playerRoot = hrp()
                pcall(function() rootPosition = playerRoot and playerRoot.Position end)
                local aggregate = trace.touchAggregate
                local contactName = tostring(otherPart.Name)
                local instanceId = traceObjectId(part, "HITPART")
                aggregate.count = aggregate.count + 1
                aggregate.names[contactName] = true
                aggregate.lastInstanceId = instanceId
                aggregate.lastSample = string.format(
                    "id=%s HitPart=%s contactPart=%s root=%s hitToContact=%s contactToRoot=%s hitToRoot=%s",
                    instanceId, tostring(hitPosition), tostring(contactPosition), tostring(rootPosition),
                    distanceText(hitPosition, contactPosition),
                    distanceText(contactPosition, rootPosition),
                    distanceText(hitPosition, rootPosition)
                )
                brolyTraceAppend(trace.contactEvents, {
                    t = now, kind = "HITPART", instanceId = instanceId,
                    contactName = contactName,
                    centerDistance = distanceNumber(hitPosition, rootPosition),
                    contactDistance = distanceNumber(hitPosition, contactPosition),
                    detail = aggregate.lastSample,
                }, 480)

                if now - aggregate.lastLoggedAt >= 0.75 then
                    local names = {}
                    for name in pairs(aggregate.names) do
                        if #names >= 12 then break end
                        names[#names + 1] = name
                    end
                    table.sort(names)
                    local summary = string.format("id=%s events=%d uniqueContactParts=%d names=%s sample={%s}",
                        tostring(aggregate.lastInstanceId or "unknown"),
                        aggregate.count, #names, table.concat(names, ","), aggregate.lastSample)
                    addLog(string.format("BROLY AOE TOUCH AGGREGATE: t=%.3fs | %s",
                        now - trace.startedAt, summary))
                    brolyTraceAppend(trace.targetEvents, {
                        t = now, target = "MouseIgnore.HitPart", event = "Touched local character aggregate",
                        path = safePath(part), position = tostring(hitPosition), properties = summary,
                    }, 240)
                    aggregate.count, aggregate.names, aggregate.lastSample = 0, {}, ""
                    aggregate.lastInstanceId = "unknown"
                    aggregate.lastLoggedAt = now
                end
            end)
        end)
        if touchedOK then addConnection(touchedConnection) end

        local function inspectHitPartChild(child, childSource)
            if child:IsA("Sound") and tostring(child.Name):lower() == "woosh" then
                watchWooshSound(part, child, childSource)
            end
        end
        for _, child in ipairs(part:GetDescendants()) do
            inspectHitPartChild(child, "existing under HitPart")
        end
        local childOK, childConnection = pcall(function()
            return part.DescendantAdded:Connect(function(child)
                if trace.active then inspectHitPartChild(child, "added under HitPart") end
            end)
        end)
        if childOK then addConnection(childConnection) end
    end

    local function watchMouseIgnore(folder)
        if not folder or folder.Parent ~= Workspace or trace.watchedFolders[folder] then return end
        trace.watchedFolders[folder] = true
        for _, child in ipairs(folder:GetChildren()) do
            watchHitPart(child, "trace start")
            if child.Name == "HitBox" then
                watchTargetObject(child, "MouseIgnore.HitBox")
            elseif child.Name == "Ball" then
                watchBallForExplosion(child, "trace start")
            end
        end
        local childOK, childConnection = pcall(function()
            return folder.ChildAdded:Connect(function(child)
                if not trace.active then return end
                if child.Name == "HitPart" then
                    watchHitPart(child, "MouseIgnore.ChildAdded")
                elseif child.Name == "HitBox" then
                    watchTargetObject(child, "MouseIgnore.HitBox")
                elseif child.Name == "Ball" then
                    watchBallForExplosion(child, "MouseIgnore.ChildAdded")
                end
            end)
        end)
        if childOK then addConnection(childConnection) end
    end

    local function addAnimation(track, source)
        if not trace.active then return end
        local info = brolyTraceAnimationInfo(track)
        if not info:find("priority=Enum.AnimationPriority.Action", 1, true) then return end
        local now = os.clock()
        local lastStart = trace.seenAnimations[track]
        if lastStart and now - lastStart < 0.25 then return end
        trace.seenAnimations[track] = now
        trace.animationCount = trace.animationCount + 1
        local isRangedCandidate = info:find("5065109545", 1, true) ~= nil
        local animationLabel = isRangedCandidate and "RANGED CANDIDATE 5065109545" or "Action"
        brolyTraceAppend(trace.animationEvents, {
            t = now, info = info, source = source, track = track,
            candidate = isRangedCandidate
        }, 80)
        brolyTraceAppend(trace.targetEvents, {
            t = now, target = "Broli animation", event = "Animation start",
            path = "Workspace.BossArena.Broli.Humanoid.Animator",
            properties = animationLabel .. " | " .. info,
        }, 240)
        if isRangedCandidate then
            addLog(string.format("BROLY AOE RANGED CANDIDATE ANIMATION START: t=%.3fs | source=%s | %s",
                now - trace.startedAt, tostring(source), info))
        else
            addLog(string.format("BROLY AOE ACTION ANIMATION START: t=%.3fs | source=%s | %s",
                now - trace.startedAt, tostring(source), info))
        end
        local stoppedOK, stoppedConnection = pcall(function()
            return track.Stopped:Connect(function()
                if not trace.active then return end
                local stoppedAt = os.clock()
                local stoppedInfo = brolyTraceAnimationInfo(track)
                brolyTraceAppend(trace.animationEvents, {
                    t = stoppedAt, info = stoppedInfo, source = "Stopped",
                    candidate = stoppedInfo:find("5065109545", 1, true) ~= nil
                }, 80)
                brolyTraceAppend(trace.targetEvents, {
                    t = stoppedAt, target = "Broli animation", event = "Animation stopped",
                    path = "Workspace.BossArena.Broli.Humanoid.Animator",
                    properties = stoppedInfo,
                }, 240)
                local isRangedCandidate = stoppedInfo:find("5065109545", 1, true) ~= nil
                local stopLabel = isRangedCandidate and "RANGED CANDIDATE ANIMATION STOP" or "ACTION ANIMATION STOP"
                addLog(string.format(
                    "BROLY AOE %s: t=%.3fs | elapsed=%.3fs | %s",
                    stopLabel, stoppedAt - trace.startedAt, stoppedAt - now, stoppedInfo
                ))
            end)
        end)
        if stoppedOK then addConnection(stoppedConnection) end
    end

    if animator then
        local ok, connection = pcall(function()
            return animator.AnimationPlayed:Connect(function(track)
                addAnimation(track, "AnimationPlayed")
            end)
        end)
        if ok then addConnection(connection) end
        local playingOK, playingTracks = pcall(function() return animator:GetPlayingAnimationTracks() end)
        if playingOK and type(playingTracks) == "table" then
            for _, track in ipairs(playingTracks) do
                addAnimation(track, "already playing")
            end
        end
    else
        addLog("BROLY AOE TRACE WARNING: Broli Animator not found; monitoring exact MouseIgnore.HitPart and player damage only")
    end

    local mouseIgnore = Workspace:FindFirstChild("MouseIgnore")
    if mouseIgnore then
        watchMouseIgnore(mouseIgnore)
    else
        addLog("BROLY AOE TRACE NOTE: Workspace.MouseIgnore not present at trace start; waiting for it")
    end

    local initialHead = boss:FindFirstChild("Head")
    if initialHead then
        watchBroliHead(initialHead, "trace start")
    else
        addLog("BROLY AOE TARGET WATCH NOTE: Broli.Head not present at trace start")
    end

    local workspaceConnection = Workspace.DescendantAdded:Connect(function(object)
        if not trace.active then return end
        if object.Name == "MouseIgnore" and object.Parent == Workspace then
            watchMouseIgnore(object)
            return
        end

        local currentFolder = Workspace:FindFirstChild("MouseIgnore")
        if currentFolder and object.Parent == currentFolder then
            if object.Name == "HitPart" then
                watchHitPart(object, "Workspace.DescendantAdded")
            elseif object.Name == "HitBox" then
                watchTargetObject(object, "MouseIgnore.HitBox")
            elseif object.Name == "Ball" then
                watchBallForExplosion(object, "Workspace.DescendantAdded")
            end
        end
        if currentFolder and object.Name == "Explosion" then
            local parent = object.Parent
            if parent and parent.Name == "Ball" and parent.Parent == currentFolder then
                watchTargetObject(object, "MouseIgnore.Ball.Explosion")
            end
        end

        local liveBoss = findBroliBoss()
        local liveHead = liveBoss and liveBoss:FindFirstChild("Head")
        if liveBoss and object.Name == "Head" and object.Parent == liveBoss then
            watchBroliHead(object, "Head added")
        elseif liveHead and object.Name == "Blast" and object:IsDescendantOf(liveHead) then
            watchTargetObject(object, "Broli.Head.Blast")
        end
    end)
    addConnection(workspaceConnection)

    local function geometryPointToPartBoxDistance(point, part)
        local ok, distance = pcall(function()
            local cf = part.CFrame
            local half = part.Size * 0.5
            local localPoint = cf:PointToObjectSpace(point)
            local closestLocal = Vector3.new(
                math.max(-half.X, math.min(half.X, localPoint.X)),
                math.max(-half.Y, math.min(half.Y, localPoint.Y)),
                math.max(-half.Z, math.min(half.Z, localPoint.Z))
            )
            local closestWorld = cf:PointToWorldSpace(closestLocal)
            return (point - closestWorld).Magnitude
        end)
        return ok and distance or nil
    end

    local function captureDamageGeometry(records, kind, now, playerRoot)
        local character = LP.Character
        local bodyParts = {}
        if character then
            for _, child in ipairs(character:GetChildren()) do
                if child:IsA("BasePart") and child.Name ~= "HitPart" then
                    bodyParts[#bodyParts + 1] = child
                end
            end
        end

        local snapshots = {}
        for _, record in ipairs(records) do
            local object = record.object
            local active = object and object.Parent ~= nil
            local recent = record.seenAt and (now - record.seenAt <= 2.0)
            if object and (active or recent) then
                local ok, snapshot = pcall(function()
                    local position = object.Position
                    local size = object.Size
                    local className = object.ClassName
                    local shapeName = "n/a"
                    pcall(function()
                        local shape = tostring(object.Shape)
                        shapeName = shape:match("%.([^%.]+)$") or shape
                    end)
                    local canTouch = tostring(object.CanTouch)
                    local canCollide = tostring(object.CanCollide)
                    local transparency = string.format("%.3f", object.Transparency)
                    local anchored = tostring(object.Anchored)
                    local rootDistance = playerRoot and (position - playerRoot.Position).Magnitude or nil

                    local nearestBodyName, nearestBodyCenter, minSphereGap, minSphereGapPartName, sphereRadius
                    local x, y, z = size.X, size.Y, size.Z
                    local uniformSize = math.abs(x-y) <= 0.05 and math.abs(y-z) <= 0.05
                    if kind == "BALL" and shapeName == "Ball" and uniformSize then
                        sphereRadius = math.max(x, y, z) * 0.5
                    end

                    for _, bodyPart in ipairs(bodyParts) do
                        local centerDistance = (position - bodyPart.Position).Magnitude
                        if not nearestBodyCenter or centerDistance < nearestBodyCenter then
                            nearestBodyCenter = centerDistance
                            nearestBodyName = bodyPart.Name
                        end
                        if sphereRadius then
                            local boxDistance = geometryPointToPartBoxDistance(position, bodyPart)
                            if boxDistance then
                                local gap = boxDistance - sphereRadius
                                if minSphereGap == nil or gap < minSphereGap then
                                    minSphereGap = gap
                                    minSphereGapPartName = bodyPart.Name
                                end
                            end
                        end
                    end

                    return {
                        id = tostring(record.instanceId or kind .. "-UNKNOWN"),
                        state = active and "active" or "removed/recent",
                        path = object.Parent and object:GetFullName() or "Parent=nil",
                        className = className,
                        shape = shapeName,
                        size = tostring(size),
                        position = tostring(position),
                        rootDistance = rootDistance,
                        nearestBodyName = nearestBodyName or "none",
                        nearestBodyCenter = nearestBodyCenter,
                        sphereRadius = sphereRadius,
                        minSphereGap = minSphereGap,
                        minSphereGapPartName = minSphereGapPartName,
                        canTouch = canTouch,
                        canCollide = canCollide,
                        transparency = transparency,
                        anchored = anchored,
                    }
                end)
                if ok and snapshot then
                    snapshot.score = snapshot.minSphereGap
                        or snapshot.rootDistance or math.huge
                    snapshots[#snapshots + 1] = snapshot
                end
            end
        end

        table.sort(snapshots, function(a, b)
            if a.score == b.score then return a.id < b.id end
            return a.score < b.score
        end)
        return snapshots
    end

    local function formatDamageGeometry(snapshot, kind)
        local rootDistance = snapshot.rootDistance
            and string.format("%.1f", snapshot.rootDistance) or "n/a"
        local nearestCenter = snapshot.nearestBodyCenter
            and string.format("%.1f", snapshot.nearestBodyCenter) or "n/a"
        local sphereText = "sphereRadius=n/a | sphereBoxGap=n/a"
        if snapshot.sphereRadius and snapshot.minSphereGap ~= nil then
            sphereText = string.format("sphereRadius=%.1f | minSphereBoxGap=%+.1f@%s",
                snapshot.sphereRadius, snapshot.minSphereGap,
                tostring(snapshot.minSphereGapPartName or "unknown"))
        elseif snapshot.sphereRadius then
            sphereText = string.format("sphereRadius=%.1f | minSphereBoxGap=n/a", snapshot.sphereRadius)
        end
        return string.format(
            "BROLY AOE GEOMETRY: %s/%s | state=%s | class=%s | shape=%s | size=%s | rootCenterDist=%s | nearestBody=%s@%s | %s | CanTouch=%s | CanCollide=%s | Transparency=%s | Anchored=%s | pos=%s",
            kind, snapshot.id, snapshot.state, snapshot.className, snapshot.shape,
            snapshot.size, rootDistance, snapshot.nearestBodyName, nearestCenter,
            sphereText, snapshot.canTouch, snapshot.canCollide,
            snapshot.transparency, snapshot.anchored, snapshot.position
        )
    end

    local healthConnection = playerHumanoid.HealthChanged:Connect(function(newHealth)
        if not trace.active or type(newHealth) ~= "number" then return end
        local oldHealth = trace.lastPlayerHP or newHealth
        trace.lastPlayerHP = newHealth
        local lost = oldHealth - newHealth
        if lost <= 0.01 then return end

        trace.damageEvents = trace.damageEvents + 1
        local now = os.clock()
        local bossRoot = getBroliRoot(findBroliBoss())
        local playerRoot = hrp()
        local distance = playerRoot and bossRoot and (playerRoot.Position - bossRoot.Position).Magnitude or -1
        addLog(string.format(
            "BROLY AOE DAMAGE CORRELATION: t=%.3fs | loss=%.2f | HP=%.2f->%.2f | bossDist=%.1f | bossPos=%s | playerPos=%s",
            now - trace.startedAt, lost, oldHealth, newHealth, distance,
            bossRoot and tostring(bossRoot.Position) or "missing",
            playerRoot and tostring(playerRoot.Position) or "missing"
        ))

        local damageMarkerAt = now
        local damageSequence = trace.damageEvents
        local damageSnapshot = {
            at = now, loss = lost, oldHP = oldHealth, newHP = newHealth,
            bossDistance = distance, playerPosition = playerRoot and tostring(playerRoot.Position) or "missing",
            bossPosition = bossRoot and tostring(bossRoot.Position) or "missing",
            ballGeometry = captureDamageGeometry(trace.ballObjects, "BALL", now, playerRoot),
            hitPartGeometry = captureDamageGeometry(trace.hitPartObjects, "HITPART", now, playerRoot),
        }
        task.spawn(function()
            -- Keep a short post-damage window because replicated HitParts/contacts can arrive late.
            task.wait(0.60)
            if trace.finished then return end
            local rows = {}
            local function push(t, label, detail)
                rows[#rows + 1] = {t = t, label = label, detail = detail}
            end

            for _, event in ipairs(trace.animationEvents) do
                local delta = event.t - damageMarkerAt
                if delta >= -1.0 and delta <= 0.55 then
                    push(event.t, "ANIM/" .. tostring(event.source),
                        string.format("delta=%+.3fs | %s", delta, tostring(event.info)))
                end
            end

            for _, event in ipairs(trace.effectEvents) do
                local delta = event.t - damageMarkerAt
                if delta >= -1.0 and delta <= 0.55 then
                    local label = tostring(event.instanceId or "EFFECT") .. "/" .. tostring(event.event)
                    local keep = true
                    if tostring(event.name) == "HitPart" then
                        keep = tostring(event.event):find("observed/created", 1, true) ~= nil
                            or tostring(event.event):find("Destroy", 1, true) ~= nil
                            or tostring(event.event):find("ancestry", 1, true) ~= nil
                    elseif tostring(event.name) == "Woosh" then
                        keep = true
                    end
                    if keep then
                        push(event.t, label, string.format("delta=%+.3fs | pos=%s | playerDist=%s | bossDist=%s | %s",
                            delta, tostring(event.position), tostring(event.playerDistance),
                            tostring(event.bossDistance), tostring(event.properties or event.detail or "")))
                    end
                end
            end

            -- Keep Ball lifecycle/milestones and only the nearest controlled sample per Ball.
            local nearestBallSample = {}
            for _, event in ipairs(trace.targetEvents) do
                local delta = event.t - damageMarkerAt
                if delta >= -1.0 and delta <= 0.55 then
                    local isBall = tostring(event.target):find("Ball", 1, true) ~= nil
                    local eventName = tostring(event.event)
                    local keep = not isBall
                        or eventName == "observed/created"
                        or eventName == "Destroying"
                        or eventName:find("size milestone", 1, true) ~= nil
                        or eventName:find("Playing changed", 1, true) ~= nil
                    if isBall and eventName == "controlled sample" then
                        local old = nearestBallSample[event.instanceId]
                        local score = math.abs(delta)
                        if not old or score < old.score then
                            nearestBallSample[event.instanceId] = {event = event, score = score}
                        end
                        keep = false
                    end
                    if keep then
                        push(event.t, tostring(event.instanceId or event.target) .. "/" .. eventName,
                            string.format("delta=%+.3fs | pos=%s | playerDist=%s | bossDist=%s | %s",
                                delta, tostring(event.position), tostring(event.playerDistance),
                                tostring(event.bossDistance), tostring(event.properties or event.detail or "")))
                    end
                end
            end
            for instanceId, sample in pairs(nearestBallSample) do
                local event = sample.event
                local delta = event.t - damageMarkerAt
                push(event.t, tostring(instanceId) .. "/nearest Ball sample",
                    string.format("delta=%+.3fs | pos=%s | playerDist=%s | %s",
                        delta, tostring(event.position), tostring(event.playerDistance),
                        tostring(event.properties or event.detail or "")))
            end

            -- Aggregate contacts by object, not body part, to keep one concise row per instance.
            local grouped = {}
            for _, contact in ipairs(trace.contactEvents) do
                local delta = contact.t - damageMarkerAt
                if delta >= -1.0 and delta <= 0.55 then
                    local key = tostring(contact.kind) .. "|" .. tostring(contact.instanceId)
                    local group = grouped[key]
                    if not group then
                        group = {kind=contact.kind, id=contact.instanceId, count=0,
                            first=contact.t, last=contact.t, names={}, minCenter=contact.centerDistance}
                        grouped[key] = group
                    end
                    group.count = group.count + 1
                    group.first = math.min(group.first, contact.t)
                    group.last = math.max(group.last, contact.t)
                    group.names[tostring(contact.contactName)] = true
                    if contact.centerDistance and (not group.minCenter or contact.centerDistance < group.minCenter) then
                        group.minCenter = contact.centerDistance
                    end
                end
            end
            for _, group in pairs(grouped) do
                local names = {}
                for name in pairs(group.names) do
                    if #names >= 6 then break end
                    names[#names + 1] = name
                end
                table.sort(names)
                push(group.last, "CONTACT/" .. tostring(group.kind) .. "/" .. tostring(group.id),
                    string.format("count=%d | first=%+.3fs | last=%+.3fs | minCenterToRoot=%s | parts=%s",
                        group.count, group.first-damageMarkerAt, group.last-damageMarkerAt,
                        group.minCenter and string.format("%.1f", group.minCenter) or "n/a",
                        table.concat(names, ",")))
            end

            table.sort(rows, function(a,b)
                if a.t == b.t then return a.label < b.label end
                return a.t < b.t
            end)
            addLog(string.format(
                "BROLY AOE DAMAGE REPORT #%d: t=%.3fs | loss=%.2f | HP=%.2f->%.2f | bossDist=%.1f | rows=%d",
                damageSequence, damageSnapshot.at-trace.startedAt, damageSnapshot.loss,
                damageSnapshot.oldHP, damageSnapshot.newHP, damageSnapshot.bossDistance, #rows))
            addLog("BROLY AOE DAMAGE CONTEXT: player=" .. damageSnapshot.playerPosition
                .. " | boss=" .. damageSnapshot.bossPosition)
            local ballLimit = math.min(#damageSnapshot.ballGeometry, 4)
            for index = 1, ballLimit do
                addLog(formatDamageGeometry(damageSnapshot.ballGeometry[index], "BALL"))
            end
            if #damageSnapshot.ballGeometry > ballLimit then
                addLog(string.format("BROLY AOE GEOMETRY: BALL omitted=%d", #damageSnapshot.ballGeometry-ballLimit))
            end
            local hitPartLimit = math.min(#damageSnapshot.hitPartGeometry, 4)
            for index = 1, hitPartLimit do
                addLog(formatDamageGeometry(damageSnapshot.hitPartGeometry[index], "HITPART"))
            end
            if #damageSnapshot.hitPartGeometry > hitPartLimit then
                addLog(string.format("BROLY AOE GEOMETRY: HITPART omitted=%d",
                    #damageSnapshot.hitPartGeometry-hitPartLimit))
            end
            local limit = math.min(#rows, 12)
            for index=1,limit do
                local event=rows[index]
                addLog(string.format("BROLY AOE DETAIL: %+0.3fs | %s | %s",
                    event.t-damageMarkerAt, event.label, event.detail))
            end
            if #rows > limit then
                addLog(string.format("BROLY AOE DETAIL: omitted=%d lower-priority records", #rows-limit))
            elseif #rows == 0 then
                addLog("BROLY AOE DETAIL: no nearby animation/effect/contact records")
            end
        end)

        if newHealth <= 0 then
            task.spawn(function()
                task.wait(0.75)
                if trace.active and S.brolyAoETrace == trace then
                    finishBrolyAoETrace(trace, "player defeated")
                end
            end)
        end

        local active = brolyTraceActiveAnimations(animator)
        addLog("BROLY AOE ACTIVE ANIMATION TRACKS=" .. tostring(#active))
        for i, info in ipairs(active) do
            addLog("BROLY AOE ACTIVE TRACK #" .. tostring(i) .. ": " .. info)
        end
    end)
    addConnection(healthConnection)

    addLog(string.format(
        "BROLY AOE TRACE START: 30s | boss=%s | animator=%s | playerHP=%.2f | localFreeze=%s",
        boss:GetFullName(), tostring(animator ~= nil), playerHumanoid.Health,
        tostring(S.brolyLocalFreeze ~= nil)
    ))
    addLog("BROLY AOE TRACE: damage-time Ball/HitPart geometry, sphere-to-body-box gap, contacts, compact reports; read-only")

    task.spawn(function()
        while trace.active and S.brolyAoETrace == trace and os.clock() - trace.startedAt < 30 do
            task.wait(0.25)
            if not trace.active or S.brolyAoETrace ~= trace then break end
        end
        if trace.active and S.brolyAoETrace == trace then
            finishBrolyAoETrace(trace, "30-second trace complete")
        end
    end)
end

local function restoreBrolyLocalFreeze(reason)
    local record = S.brolyLocalFreeze
    if not record then
        addLog("BROLY LOCAL FREEZE: no local freeze test is active")
        return
    end
    S.brolyLocalFreeze = nil

    if record.root and record.root.Parent then
        pcall(function()
            record.root.Anchored = record.originalAnchored
            record.root.AssemblyLinearVelocity = record.originalLinearVelocity
            record.root.AssemblyAngularVelocity = record.originalAngularVelocity
        end)
    end
    if record.humanoid and record.humanoid.Parent then
        pcall(function()
            record.humanoid.WalkSpeed = record.walkSpeed
            record.humanoid.AutoRotate = record.autoRotate
            if record.useJumpPower ~= nil then record.humanoid.UseJumpPower = record.useJumpPower end
            if record.jumpPower ~= nil then record.humanoid.JumpPower = record.jumpPower end
            if record.jumpHeight ~= nil then record.humanoid.JumpHeight = record.jumpHeight end
        end)
    end

    local finalPosition = record.root and record.root.Parent and record.root.Position or nil
    local finalDrift = finalPosition and (finalPosition - record.startPosition).Magnitude or math.huge
    addLog(string.format(
        "BROLY LOCAL FREEZE END: reason=%s | duration=%.2fs | maxRootDrift=%.2f | finalRootDrift=%.2f | anchorOverwrites=%d | finalPosition=%s",
        tostring(reason or "complete"), os.clock() - record.startedAt,
        record.maxDrift, finalDrift, record.anchorOverwrites,
        finalPosition and tostring(finalPosition) or "missing"
    ))
    addLog("BROLY LOCAL FREEZE RESTORED: local root/Humanoid properties returned to their saved values")
end

local function runBrolyLocalFreezeTest()
    if S.brolyLoopOn or S.brolyIdleTestRestore then
        addLog("BROLY LOCAL FREEZE BLOCKED: stop the Broli player loop/hold test first")
        return
    end
    if S.brolyLocalFreeze then
        addLog("BROLY LOCAL FREEZE: already running; use Restore Broli")
        return
    end

    local data = getPlayerData()
    if not data or tostring(data.SpawnDimension) ~= "Dimension 2" then
        addLog("BROLY LOCAL FREEZE BLOCKED: enter Dimension 2 first")
        return
    end

    local boss = findBroliBoss()
    local root = getBroliRoot(boss)
    local humanoid = boss and boss:FindFirstChildOfClass("Humanoid")
    if not (boss and boss.Parent and root and root.Parent) then
        addLog("BROLY LOCAL FREEZE BLOCKED: active Workspace.BossArena.Broli root unavailable")
        return
    end

    local record = {
        boss = boss,
        root = root,
        humanoid = humanoid,
        originalAnchored = root.Anchored,
        originalLinearVelocity = root.AssemblyLinearVelocity,
        originalAngularVelocity = root.AssemblyAngularVelocity,
        startCFrame = root.CFrame,
        startPosition = root.Position,
        walkSpeed = humanoid and humanoid.WalkSpeed or nil,
        autoRotate = humanoid and humanoid.AutoRotate or nil,
        useJumpPower = humanoid and humanoid.UseJumpPower or nil,
        jumpPower = humanoid and humanoid.JumpPower or nil,
        jumpHeight = humanoid and humanoid.JumpHeight or nil,
        startedAt = os.clock(),
        maxDrift = 0,
        anchorOverwrites = 0,
        lastDriftLogAt = 0,
    }
    S.brolyLocalFreezeGeneration = (tonumber(S.brolyLocalFreezeGeneration) or 0) + 1
    record.generation = S.brolyLocalFreezeGeneration
    S.brolyLocalFreeze = record

    local ok, err = pcall(function()
        if humanoid then
            humanoid.WalkSpeed = 0
            humanoid.AutoRotate = false
            if humanoid.UseJumpPower then humanoid.JumpPower = 0 else humanoid.JumpHeight = 0 end
        end
        root.AssemblyLinearVelocity = Vector3.zero
        root.AssemblyAngularVelocity = Vector3.zero
        root.Anchored = true
    end)
    if not ok then
        restoreBrolyLocalFreeze("could not apply local freeze: " .. tostring(err))
        addLog("BROLY LOCAL FREEZE ERROR: " .. tostring(err))
        return
    end

    addLog("BROLY LOCAL FREEZE START: 10s client-side test only | root=" .. root:GetFullName()
        .. " | startPosition=" .. tostring(record.startPosition)
        .. " | originalAnchored=" .. tostring(record.originalAnchored))
    addLog("WARNING: server AI/attacks may continue even if this client view appears frozen")

    task.spawn(function()
        local deadline = record.startedAt + 10
        while S.brolyLocalFreeze == record and os.clock() < deadline do
            task.wait(0.1)
            if S.brolyLocalFreeze ~= record then return end
            if not root.Parent then
                restoreBrolyLocalFreeze("Broli root removed")
                return
            end

            if not root.Anchored then
                record.anchorOverwrites = record.anchorOverwrites + 1
                if record.anchorOverwrites == 1 or record.anchorOverwrites % 5 == 0 then
                    addLog("BROLY LOCAL FREEZE: Anchored was reset by replication/another local script | count="
                        .. tostring(record.anchorOverwrites))
                end
            end

            local drift = (root.Position - record.startPosition).Magnitude
            record.maxDrift = math.max(record.maxDrift, drift)
            if drift > 2 and os.clock() - record.lastDriftLogAt >= 0.5 then
                record.lastDriftLogAt = os.clock()
                addLog(string.format(
                    "BROLY LOCAL FREEZE DRIFT: %.2f studs | anchored=%s | current=%s",
                    drift, tostring(root.Anchored), tostring(root.Position)
                ))
            end
        end

        if S.brolyLocalFreeze == record then
            local finalDrift = root.Parent and (root.Position - record.startPosition).Magnitude or math.huge
            local result
            if record.anchorOverwrites > 0 then
                result = "Anchored property was overwritten during the test"
            elseif finalDrift <= 2 then
                result = "local root stayed within 2 studs; server-side freeze is NOT proven"
            else
                result = "root continued moving; local freeze did not hold"
            end
            addLog("BROLY LOCAL FREEZE RESULT: " .. result)
            restoreBrolyLocalFreeze("10-second test complete")
        end
    end)
end

local function restoreBrolyIdleHoldTest(reason)
    local record = S.brolyIdleTestRestore
    if not record then return end
    S.brolyIdleTestRestore = nil

    local sameCharacter = LP.Character == record.character
    if sameCharacter and record.root and record.root.Parent then
        pcall(function()
            if record.humanoid and record.humanoid.Parent and record.humanoid.Health > 0 then
                record.root.CFrame = record.cframe
            end
            record.root.AssemblyLinearVelocity = Vector3.zero
            record.root.AssemblyAngularVelocity = Vector3.zero
            record.root.Anchored = record.anchored
        end)
    end
    if sameCharacter and record.humanoid and record.humanoid.Parent then
        pcall(function() record.humanoid.AutoRotate = record.autoRotate end)
    end

    if S.brolyLoopPhase == "IDLE_HOLD_TEST" then
        S.brolyLoopPhase = "OFF"
    end
    addLog("BROLY IDLE HOLD: restored original player state | reason=" .. tostring(reason or "complete"))
end

local function runBrolyIdleHoldTest(horizontalDistance)
    if S.brolyLoopOn then
        addLog("BROLY IDLE HOLD BLOCKED: stop E/R/F loop first")
        return
    end
    if S.brolyIdleTestRestore then
        addLog("BROLY IDLE HOLD: test already running")
        return
    end

    local dimensionData = getPlayerData()
    if not dimensionData or tostring(dimensionData.SpawnDimension) ~= "Dimension 2" then
        addLog("BROLY IDLE HOLD BLOCKED: this test only runs in Dimension 2")
        return
    end

    local character = LP.Character
    local humanoid = getLocalHumanoid()
    local root = hrp()
    local boss = findBroliBoss()
    local bossRoot = getBroliRoot(boss)
    if not (character and humanoid and humanoid.Health > 0 and root and boss and bossRoot) then
        addLog("BROLY IDLE HOLD BLOCKED: player or active Broli references unavailable")
        return
    end

    local height = math.max(25, math.min(300, tonumber(S.brolyAerialHeight) or 220))
    local anchorBase = Vector3.new(-1639.40, 860.15, -2034.91)
    local targetPosition
    local testLabel = "fixed arena anchor"
    if horizontalDistance then
        local away = Vector3.new(root.Position.X - bossRoot.Position.X, 0,
            root.Position.Z - bossRoot.Position.Z)
        if away.Magnitude < 1 then away = Vector3.new(0, 0, 1) end
        targetPosition = Vector3.new(bossRoot.Position.X, bossRoot.Position.Y + height,
            bossRoot.Position.Z) + away.Unit * math.max(250, math.min(1000, tonumber(horizontalDistance) or 350))
        testLabel = string.format("%.0f-stud horizontal range from Broli's starting position",
            math.max(250, math.min(1000, tonumber(horizontalDistance) or 350)))
    else
        targetPosition = anchorBase + Vector3.new(0, height, 0)
    end
    local targetCFrame = CFrame.lookAt(targetPosition, targetPosition + Vector3.new(0, -1, 0),
        Vector3.new(0, 0, -1))
    local initialDistance = (targetPosition - bossRoot.Position).Magnitude

    local record = {
        character = character,
        humanoid = humanoid,
        root = root,
        cframe = root.CFrame,
        anchored = root.Anchored,
        autoRotate = humanoid.AutoRotate,
        startedAt = os.clock(),
    }
    S.brolyIdleTestRestore = record
    S.brolyLoopPhase = "IDLE_HOLD_TEST"

    local moved, moveError = pcall(function()
        root.Anchored = true
        humanoid.AutoRotate = false
        root.CFrame = targetCFrame
        root.AssemblyLinearVelocity = Vector3.zero
        root.AssemblyAngularVelocity = Vector3.zero
    end)
    if not moved then
        restoreBrolyIdleHoldTest("positioning failed: " .. tostring(moveError))
        addLog("BROLY IDLE HOLD ERROR: " .. tostring(moveError))
        return
    end

    local startPrefix = horizontalDistance and "BROLY RANGE HOLD START" or "BROLY IDLE HOLD START"
    addLog(string.format(
        "%s: 15s | mode=%s | no E/R/F or Palm inputs | anchor=(%.1f, %.1f, %.1f) | verticalOffset=%.0f | initialBossDistance=%.1f",
        startPrefix, testLabel, targetPosition.X, targetPosition.Y, targetPosition.Z, height, initialDistance
    ))
    stopBrolyDamageMonitor("replaced by stationary hold monitor")
    startBrolyDamageMonitor(horizontalDistance and (testLabel .. ", no skill inputs") or "idle hold, no skill inputs", 15)

    task.spawn(function()
        local deadline = os.clock() + 15
        while S.brolyIdleTestRestore == record and os.clock() < deadline do
            if LP.Character ~= character then
                stopBrolyDamageMonitor("character changed during idle hold")
                restoreBrolyIdleHoldTest("character changed")
                return
            end
            if not humanoid.Parent or humanoid.Health <= 0 then
                stopBrolyDamageMonitor("defeated during idle hold")
                restoreBrolyIdleHoldTest("player defeated")
                return
            end
            task.wait(0.2)
        end

        if S.brolyIdleTestRestore == record then
            stopBrolyDamageMonitor("idle hold test complete")
            restoreBrolyIdleHoldTest("15 seconds complete")
            addLog((horizontalDistance and "BROLY RANGE HOLD RESULT" or "BROLY IDLE HOLD RESULT")
                .. ": completed without sending any combat skill inputs")
        end
    end)
end


local function brolyReplicationProbe(root)
    local ownerText = "unavailable"
    local okOwner, owner = pcall(function() return root:GetNetworkOwner() end)
    if okOwner then
        if owner == nil then
            ownerText = "nil-return"
        elseif owner == LP then
            ownerText = "LocalPlayer"
        else
            ownerText = tostring(owner.Name or owner)
        end
    else
        ownerText = "blocked"
    end

    local autoText = "unavailable"
    local okAuto, autoValue = pcall(function() return root:GetNetworkOwnershipAuto() end)
    if okAuto then autoText = tostring(autoValue) end

    local pingText = "unavailable"
    local okPing, pingValue = pcall(function() return LP:GetNetworkPing() end)
    if okPing and type(pingValue) == "number" then
        pingText = string.format("%.0fms", pingValue * 1000)
    end

    return ownerText, autoText, pingText
end

local function finishBrolyReplicationDiagnostic(record, reason)
    if not record or S.brolyReplicationMonitor ~= record then return end
    record.active = false
    S.brolyReplicationMonitor = nil

    local moved = record.maxDisplacement > 2 or record.totalTravel > 5
    local inputSeen = record.inputSamples > 0
    addLog(string.format(
        "BROLY REPLICATION DIAGNOSTIC RESULT: reason=%s | duration=%.1fs | samples=%d | maxDisplacement=%.2f | totalTravel=%.2f | maxStep=%.2f | movementInputSamples=%d | anchoredChanges=%d | localMovement=%s",
        tostring(reason or "complete"), os.clock() - record.startedAt,
        record.samples, record.maxDisplacement, record.totalTravel,
        record.maxStep, record.inputSamples, record.anchoredChanges,
        moved and "observed" or "not observed"
    ))
    if not inputSeen then
        addLog("BROLY REPLICATION DIAGNOSTIC NOTE: no Humanoid.MoveDirection input was observed; the walk/jump portion may not have been performed")
    end
    addLog("BROLY REPLICATION DIAGNOSTIC LIMIT: this client cannot read the second client's avatar position or prove server receipt; compare the other account's live view")
end

local function runBrolyReplicationDiagnostic()
    if S.brolyLoopOn or S.brolyIdleTestRestore or S.brolyLocalFreeze or S.brolyNudgeMonitor then
        addLog("BROLY REPLICATION TEST BLOCKED: stop E/R/F, idle hold, local-freeze, and nudge tests first")
        return
    end
    if S.brolyReplicationMonitor then
        addLog("BROLY REPLICATION TEST: already running; use Stop Replication")
        return
    end

    local character = LP.Character
    local humanoid = getLocalHumanoid()
    local root = hrp()
    if not (character and humanoid and humanoid.Health > 0 and root and root.Parent) then
        addLog("BROLY REPLICATION TEST BLOCKED: live character, Humanoid, or HumanoidRootPart unavailable")
        return
    end
    if root.Anchored then
        addLog("BROLY REPLICATION TEST BLOCKED: HumanoidRootPart is already Anchored; restore normal movement before testing")
        return
    end

    local ownerText, autoText, pingText = brolyReplicationProbe(root)
    local record = {
        active = true,
        character = character,
        humanoid = humanoid,
        root = root,
        startedAt = os.clock(),
        startPosition = root.Position,
        previousPosition = root.Position,
        maxDisplacement = 0,
        totalTravel = 0,
        maxStep = 0,
        samples = 0,
        inputSamples = 0,
        anchoredChanges = 0,
        lastAnchored = root.Anchored,
    }
    S.brolyReplicationMonitor = record

    addLog("BROLY REPLICATION DIAGNOSTIC START: 15s | passive observation only | walk and jump normally using game controls | have the second account watch your avatar")
    addLog("BROLY REPLICATION BASELINE: position=" .. tostring(root.Position)
        .. " | anchored=" .. tostring(root.Anchored)
        .. " | WalkSpeed=" .. tostring(humanoid.WalkSpeed)
        .. " | networkOwnerProbe=" .. ownerText
        .. " | ownershipAutoProbe=" .. autoText
        .. " | pingProbe=" .. pingText)
    addLog("BROLY REPLICATION SAFETY: this test does not write CFrame, Anchored, velocity, WalkSpeed, JumpPower, or JumpHeight")

    task.spawn(function()
        local nextSampleAt = 0
        while S.brolyReplicationMonitor == record and record.active do
            task.wait(0.1)
            if S.brolyReplicationMonitor ~= record or not record.active then break end

            if LP.Character ~= character or not root.Parent or not humanoid.Parent then
                finishBrolyReplicationDiagnostic(record, "character or root changed")
                return
            end
            if humanoid.Health <= 0 then
                finishBrolyReplicationDiagnostic(record, "player defeated")
                return
            end

            local elapsed = os.clock() - record.startedAt
            if elapsed >= 15 then
                finishBrolyReplicationDiagnostic(record, "15 seconds complete")
                return
            end

            if elapsed >= nextSampleAt then
                local position = root.Position
                local displacement = (position - record.startPosition).Magnitude
                local stepDistance = (position - record.previousPosition).Magnitude
                local moveDirection = humanoid.MoveDirection
                local anchored = root.Anchored
                local stateText = "unknown"
                local floorText = "unknown"
                pcall(function() stateText = tostring(humanoid:GetState()) end)
                pcall(function() floorText = tostring(humanoid.FloorMaterial) end)

                record.samples = record.samples + 1
                record.maxDisplacement = math.max(record.maxDisplacement, displacement)
                record.totalTravel = record.totalTravel + stepDistance
                record.maxStep = math.max(record.maxStep, stepDistance)
                if moveDirection.Magnitude > 0.05 then
                    record.inputSamples = record.inputSamples + 1
                end
                if anchored ~= record.lastAnchored then
                    record.anchoredChanges = record.anchoredChanges + 1
                    record.lastAnchored = anchored
                end

                addLog(string.format(
                    "BROLY REPLICATION SAMPLE: t=%.1fs | localPos=%s | fromStart=%.2f | step=%.2f | anchored=%s | moveDir=%s | velocity=%s | state=%s | floor=%s",
                    elapsed, tostring(position), displacement, stepDistance,
                    tostring(anchored), tostring(moveDirection),
                    tostring(root.AssemblyLinearVelocity), stateText, floorText
                ))
                record.previousPosition = position
                nextSampleAt = elapsed + 1
            end
        end
    end)
end

local function stopBrolyReplicationDiagnostic()
    local record = S.brolyReplicationMonitor
    if not record then
        addLog("BROLY REPLICATION TEST: no test is running")
        return
    end
    finishBrolyReplicationDiagnostic(record, "manual stop")
end


local function finishBrolyNudgeProbe(record, reason)
    if not record or S.brolyNudgeMonitor ~= record then return end
    record.active = false
    S.brolyNudgeMonitor = nil

    local finalPosition = nil
    if record.root and record.root.Parent then
        pcall(function() finalPosition = record.root.Position end)
    end
    local finalDisplacement = finalPosition and (finalPosition - record.startPosition).Magnitude or math.huge
    local targetError = finalPosition and (finalPosition - record.targetPosition).Magnitude or math.huge
    local prefix = record.logPrefix or "BROLY UNANCHORED NUDGE"
    local maxVerticalRise = record.maxVerticalRise or 0
    local corrections = record.correctionCount or 0
    local maxCorrection = record.maxCorrection or 0
    local minVerticalRise = record.minVerticalRise or 0
    local holdDuration = record.holdDuration or 0
    local holdMaxDrift = record.holdMaxDrift or 0
    local holdMaxAbsVelocity = record.holdMaxAbsVelocity or 0
    if record.vectorForce then pcall(function() record.vectorForce:Destroy() end); record.vectorForce = nil end
    if record.attachment then pcall(function() record.attachment:Destroy() end); record.attachment = nil end
    addLog(string.format(
        "%s RESULT: reason=%s | duration=%.2fs | start=%s | target=%s | final=%s | finalDisplacement=%.2f | targetError=%.2f | maxTargetError=%.2f | maxVerticalRise=%.2f | minVerticalRise=%.2f | corrections=%d | maxCorrection=%.2f | holdDuration=%.2f | holdMaxDrift=%.2f | holdMaxAbsVelocity=%.2f | anchoredChanges=%d",
        prefix, tostring(reason or "complete"), os.clock() - record.startedAt,
        tostring(record.startPosition), tostring(record.targetPosition),
        finalPosition and tostring(finalPosition) or "missing",
        finalDisplacement, targetError, record.maxTargetError,
        maxVerticalRise, minVerticalRise, corrections, maxCorrection,
        holdDuration, holdMaxDrift, holdMaxAbsVelocity, record.anchoredChanges
    ))
    addLog(prefix .. " LIMIT: client-side physics results are not proof of server acceptance; use the second account's live view")
end

local function runBrolyUnanchoredNudgeProbe()
    if S.brolyLoopOn or S.brolyIdleTestRestore or S.brolyLocalFreeze
        or S.brolyReplicationMonitor or S.brolyNudgeMonitor then
        addLog("BROLY UNANCHORED NUDGE BLOCKED: stop all other Broly movement/replication tests first")
        return
    end

    local character = LP.Character
    local humanoid = getLocalHumanoid()
    local root = hrp()
    if not (character and humanoid and humanoid.Health > 0 and root and root.Parent) then
        addLog("BROLY UNANCHORED NUDGE BLOCKED: live character, Humanoid, or HumanoidRootPart unavailable")
        return
    end
    if root.Anchored then
        addLog("BROLY UNANCHORED NUDGE BLOCKED: HumanoidRootPart is Anchored; this test requires normal unanchored movement")
        return
    end

    local startCFrame = root.CFrame
    local startPosition = root.Position
    local horizontalRight = Vector3.new(startCFrame.RightVector.X, 0, startCFrame.RightVector.Z)
    if horizontalRight.Magnitude < 0.1 then horizontalRight = Vector3.new(1, 0, 0) end
    local targetPosition = startPosition + horizontalRight.Unit * 6
    local targetCFrame = startCFrame + (targetPosition - startPosition)

    local record = {
        active = true,
        character = character,
        humanoid = humanoid,
        root = root,
        startPosition = startPosition,
        targetPosition = targetPosition,
        startedAt = os.clock(),
        previousAnchored = root.Anchored,
        anchoredChanges = 0,
        maxTargetError = 0,
        samples = 0,
        logPrefix = "BROLY UNANCHORED NUDGE",
        maxVerticalRise = 0,
    }
    S.brolyNudgeMonitor = record

    addLog("BROLY UNANCHORED NUDGE START: one 6-stud horizontal CFrame request | root remains unanchored | second account should watch your avatar")
    addLog("BROLY UNANCHORED NUDGE BEFORE: position=" .. tostring(startPosition)
        .. " | anchored=" .. tostring(root.Anchored)
        .. " | WalkSpeed=" .. tostring(humanoid.WalkSpeed))
    addLog("BROLY UNANCHORED NUDGE REQUEST: target=" .. tostring(targetPosition)
        .. " | requestedDelta=" .. tostring(targetPosition - startPosition))

    local moved, moveError = pcall(function()
        root.CFrame = targetCFrame
    end)
    if not moved then
        finishBrolyNudgeProbe(record, "CFrame request rejected locally: " .. tostring(moveError))
        return
    end

    local immediatePosition = root.Position
    addLog("BROLY UNANCHORED NUDGE IMMEDIATE: localPosition=" .. tostring(immediatePosition)
        .. " | targetError=" .. string.format("%.2f", (immediatePosition - targetPosition).Magnitude)
        .. " | anchored=" .. tostring(root.Anchored))

    task.spawn(function()
        local nextSampleAt = 0
        while S.brolyNudgeMonitor == record and record.active do
            task.wait(0.1)
            if S.brolyNudgeMonitor ~= record or not record.active then break end

            if LP.Character ~= character or not root.Parent or not humanoid.Parent then
                finishBrolyNudgeProbe(record, "character or root changed")
                return
            end
            if humanoid.Health <= 0 then
                finishBrolyNudgeProbe(record, "player defeated")
                return
            end

            local elapsed = os.clock() - record.startedAt
            if elapsed >= 3 then
                finishBrolyNudgeProbe(record, "3-second observation complete")
                return
            end

            if elapsed >= nextSampleAt then
                local position = root.Position
                local targetError = (position - targetPosition).Magnitude
                local anchored = root.Anchored
                record.samples = record.samples + 1
                record.maxTargetError = math.max(record.maxTargetError, targetError)
                if anchored ~= record.previousAnchored then
                    record.anchoredChanges = record.anchoredChanges + 1
                    record.previousAnchored = anchored
                end
                addLog(string.format(
                    "BROLY UNANCHORED NUDGE SAMPLE: t=%.2fs | localPos=%s | displacement=%.2f | targetError=%.2f | anchored=%s | velocity=%s",
                    elapsed, tostring(position), (position - startPosition).Magnitude,
                    targetError, tostring(anchored), tostring(root.AssemblyLinearVelocity)
                ))
                nextSampleAt = elapsed + 0.25
            end
        end
    end)
end

local function stopBrolyUnanchoredNudgeProbe()
    local record = S.brolyNudgeMonitor
    if not record then
        addLog("BROLY UNANCHORED NUDGE: no probe is running")
        return
    end
    finishBrolyNudgeProbe(record, "manually stopped")
end


local function runBrolyVerticalProbe()
    if S.brolyLoopOn or S.brolyIdleTestRestore or S.brolyLocalFreeze
        or S.brolyReplicationMonitor or S.brolyNudgeMonitor then
        addLog("BROLY UNANCHORED VERTICAL BLOCKED: stop all other Broly movement/replication tests first")
        return
    end

    local character = LP.Character
    local humanoid = getLocalHumanoid()
    local root = hrp()
    if not (character and humanoid and humanoid.Health > 0 and root and root.Parent) then
        addLog("BROLY UNANCHORED VERTICAL BLOCKED: live character, Humanoid, or HumanoidRootPart unavailable")
        return
    end
    if root.Anchored then
        addLog("BROLY UNANCHORED VERTICAL BLOCKED: HumanoidRootPart is Anchored; this test requires normal unanchored movement")
        return
    end

    local startCFrame = root.CFrame
    local startPosition = root.Position
    local targetPosition = startPosition + Vector3.new(0, 10, 0)
    local targetCFrame = startCFrame + Vector3.new(0, 10, 0)

    local record = {
        active = true,
        character = character,
        humanoid = humanoid,
        root = root,
        startPosition = startPosition,
        targetPosition = targetPosition,
        startedAt = os.clock(),
        previousAnchored = root.Anchored,
        anchoredChanges = 0,
        maxTargetError = 0,
        maxVerticalRise = 0,
        samples = 0,
        logPrefix = "BROLY UNANCHORED VERTICAL",
    }
    S.brolyNudgeMonitor = record

    addLog("BROLY UNANCHORED VERTICAL START: one 10-stud upward CFrame request | root remains unanchored | normal gravity/physics continues | second account should watch your avatar")
    addLog("BROLY UNANCHORED VERTICAL BEFORE: position=" .. tostring(startPosition)
        .. " | anchored=" .. tostring(root.Anchored)
        .. " | WalkSpeed=" .. tostring(humanoid.WalkSpeed))
    addLog("BROLY UNANCHORED VERTICAL REQUEST: target=" .. tostring(targetPosition)
        .. " | requestedDelta=" .. tostring(targetPosition - startPosition))

    local moved, moveError = pcall(function()
        root.CFrame = targetCFrame
    end)
    if not moved then
        finishBrolyNudgeProbe(record, "CFrame request rejected locally: " .. tostring(moveError))
        return
    end

    local immediatePosition = root.Position
    local immediateRise = immediatePosition.Y - startPosition.Y
    record.maxVerticalRise = math.max(0, immediateRise)
    addLog("BROLY UNANCHORED VERTICAL IMMEDIATE: localPosition=" .. tostring(immediatePosition)
        .. " | verticalRise=" .. string.format("%.2f", immediateRise)
        .. " | targetError=" .. string.format("%.2f", (immediatePosition - targetPosition).Magnitude)
        .. " | anchored=" .. tostring(root.Anchored))

    task.spawn(function()
        local nextSampleAt = 0
        while S.brolyNudgeMonitor == record and record.active do
            task.wait(0.1)
            if S.brolyNudgeMonitor ~= record or not record.active then break end

            if LP.Character ~= character or not root.Parent or not humanoid.Parent then
                finishBrolyNudgeProbe(record, "character or root changed")
                return
            end
            if humanoid.Health <= 0 then
                finishBrolyNudgeProbe(record, "player defeated")
                return
            end

            local elapsed = os.clock() - record.startedAt
            if elapsed >= 3 then
                finishBrolyNudgeProbe(record, "3-second observation complete")
                return
            end

            if elapsed >= nextSampleAt then
                local position = root.Position
                local targetError = (position - targetPosition).Magnitude
                local verticalRise = position.Y - startPosition.Y
                local anchored = root.Anchored
                record.samples = record.samples + 1
                record.maxTargetError = math.max(record.maxTargetError, targetError)
                record.maxVerticalRise = math.max(record.maxVerticalRise, verticalRise)
                if anchored ~= record.previousAnchored then
                    record.anchoredChanges = record.anchoredChanges + 1
                    record.previousAnchored = anchored
                end
                addLog(string.format(
                    "BROLY UNANCHORED VERTICAL SAMPLE: t=%.2fs | localPos=%s | displacement=%.2f | verticalRise=%.2f | targetError=%.2f | anchored=%s | velocity=%s",
                    elapsed, tostring(position), (position - startPosition).Magnitude,
                    verticalRise, targetError, tostring(anchored),
                    tostring(root.AssemblyLinearVelocity)
                ))
                nextSampleAt = elapsed + 0.25
            end
        end
    end)
end


local function runBrolyVerticalLiftHoldProbe()
    if S.brolyLoopOn or S.brolyIdleTestRestore or S.brolyLocalFreeze
        or S.brolyReplicationMonitor or S.brolyNudgeMonitor then
        addLog("BROLY UNANCHORED LIFT-HOLD BLOCKED: stop all other Broly movement/replication tests first")
        return
    end

    local character = LP.Character
    local humanoid = getLocalHumanoid()
    local root = hrp()
    if not (character and humanoid and humanoid.Health > 0 and root and root.Parent) then
        addLog("BROLY UNANCHORED LIFT-HOLD BLOCKED: live character, Humanoid, or HumanoidRootPart unavailable")
        return
    end
    if root.Anchored then
        addLog("BROLY UNANCHORED LIFT-HOLD BLOCKED: HumanoidRootPart is Anchored; this test requires normal unanchored movement")
        return
    end

    local startCFrame = root.CFrame
    local startPosition = root.Position
    local targetPosition = startPosition + Vector3.new(0, 10, 0)
    local targetCFrame = startCFrame + Vector3.new(0, 10, 0)

    local record = {
        active = true,
        character = character,
        humanoid = humanoid,
        root = root,
        startPosition = startPosition,
        targetPosition = targetPosition,
        startedAt = os.clock(),
        previousAnchored = root.Anchored,
        anchoredChanges = 0,
        maxTargetError = 0,
        maxVerticalRise = 0,
        minVerticalRise = 0,
        correctionCount = 0,
        maxCorrection = 0,
        samples = 0,
        logPrefix = "BROLY UNANCHORED LIFT-HOLD",
    }
    S.brolyNudgeMonitor = record

    addLog("BROLY UNANCHORED LIFT-HOLD START: 10-stud rise | unanchored | 1.5s correction window | correction interval=0.05s | max correction step=5 studs | no velocity or Humanoid-setting writes | second account should watch")
    addLog("BROLY UNANCHORED LIFT-HOLD BEFORE: position=" .. tostring(startPosition)
        .. " | anchored=" .. tostring(root.Anchored)
        .. " | WalkSpeed=" .. tostring(humanoid.WalkSpeed))
    addLog("BROLY UNANCHORED LIFT-HOLD REQUEST: target=" .. tostring(targetPosition)
        .. " | requestedDelta=0, 10, 0")

    local moved, moveError = pcall(function()
        root.CFrame = targetCFrame
    end)
    if not moved then
        finishBrolyNudgeProbe(record, "initial CFrame request rejected locally: " .. tostring(moveError))
        return
    end

    local immediatePosition = root.Position
    local immediateRise = immediatePosition.Y - startPosition.Y
    record.maxVerticalRise = math.max(0, immediateRise)
    record.minVerticalRise = immediateRise
    addLog("BROLY UNANCHORED LIFT-HOLD IMMEDIATE: localPosition=" .. tostring(immediatePosition)
        .. " | verticalRise=" .. string.format("%.2f", immediateRise)
        .. " | anchored=" .. tostring(root.Anchored))

    task.spawn(function()
        local startedAt = os.clock()
        local nextSampleAt = 0
        local nextCorrectionAt = 0
        while S.brolyNudgeMonitor == record and record.active do
            task.wait(0.025)
            if S.brolyNudgeMonitor ~= record or not record.active then break end

            if LP.Character ~= character or not root.Parent or not humanoid.Parent then
                finishBrolyNudgeProbe(record, "character or root changed")
                return
            end
            if humanoid.Health <= 0 then
                finishBrolyNudgeProbe(record, "player defeated")
                return
            end

            local elapsed = os.clock() - startedAt
            if elapsed >= 1.5 then
                finishBrolyNudgeProbe(record, "1.5-second correction window complete")
                return
            end

            local position = root.Position
            local verticalRise = position.Y - startPosition.Y
            local targetError = targetPosition.Y - position.Y
            local anchored = root.Anchored

            record.maxVerticalRise = math.max(record.maxVerticalRise, verticalRise)
            record.minVerticalRise = math.min(record.minVerticalRise, verticalRise)
            record.maxTargetError = math.max(record.maxTargetError, math.abs(targetError))
            if anchored ~= record.previousAnchored then
                record.anchoredChanges = record.anchoredChanges + 1
                record.previousAnchored = anchored
                addLog("BROLY UNANCHORED LIFT-HOLD WARNING: Anchored changed to " .. tostring(anchored))
            end

            if elapsed >= nextCorrectionAt and targetError > 0.35 then
                local correction = math.min(targetError, 5)
                local corrected, correctionError = pcall(function()
                    root.CFrame = root.CFrame + Vector3.new(0, correction, 0)
                end)
                if corrected then
                    record.correctionCount = record.correctionCount + 1
                    record.maxCorrection = math.max(record.maxCorrection, correction)
                    if record.correctionCount <= 10 or record.correctionCount % 5 == 0 then
                        addLog(string.format(
                            "BROLY UNANCHORED LIFT-HOLD CORRECTION: t=%.2fs | step=+%.2f | count=%d | beforeRise=%.2f",
                            elapsed, correction, record.correctionCount, verticalRise
                        ))
                    end
                else
                    addLog("BROLY UNANCHORED LIFT-HOLD CORRECTION ERROR: " .. tostring(correctionError))
                end
                nextCorrectionAt = elapsed + 0.05
            end

            if elapsed >= nextSampleAt then
                local samplePosition = root.Position
                local sampleRise = samplePosition.Y - startPosition.Y
                local sampleError = targetPosition.Y - samplePosition.Y
                local velocity = root.AssemblyLinearVelocity
                record.samples = record.samples + 1
                addLog(string.format(
                    "BROLY UNANCHORED LIFT-HOLD SAMPLE: t=%.2fs | localPos=%s | verticalRise=%.2f | targetError=%.2f | corrections=%d | velocityY=%.2f | anchored=%s",
                    elapsed, tostring(samplePosition), sampleRise, sampleError,
                    record.correctionCount, velocity.Y, tostring(root.Anchored)
                ))
                nextSampleAt = elapsed + 0.1
            end
        end
    end)
end


local function runBrolyPhysicsLiftProbe()
    if S.brolyLoopOn or S.brolyIdleTestRestore or S.brolyLocalFreeze
        or S.brolyReplicationMonitor or S.brolyNudgeMonitor then
        addLog("BROLY PHYSICS LIFT BLOCKED: stop all other Broly movement/replication tests first")
        return
    end

    local character = LP.Character
    local humanoid = getLocalHumanoid()
    local root = hrp()
    if not (character and humanoid and humanoid.Health > 0 and root and root.Parent) then
        addLog("BROLY PHYSICS LIFT BLOCKED: live character, Humanoid, or HumanoidRootPart unavailable")
        return
    end
    if root.Anchored then
        addLog("BROLY PHYSICS LIFT BLOCKED: HumanoidRootPart is Anchored; normal unanchored physics is required")
        return
    end

    local mass = root.AssemblyMass
    local gravity = Workspace.Gravity
    if type(mass) ~= "number" or mass <= 0 or mass == math.huge or gravity <= 0 then
        addLog("BROLY PHYSICS LIFT BLOCKED: invalid assembly mass or Workspace.Gravity")
        return
    end

    local targetHeight = 20
    local targetHoldDuration = 5
    local launchSpeed = math.sqrt(2 * gravity * targetHeight)
    local initialVelocityY = root.AssemblyLinearVelocity.Y
    local deltaVelocity = launchSpeed - initialVelocityY
    if deltaVelocity <= 0 then
        addLog(string.format(
            "BROLY PHYSICS LIFT BLOCKED: current vertical velocity %.2f already meets/exceeds the %.2f target launch speed",
            initialVelocityY, launchSpeed
        ))
        return
    end

    local startCFrame = root.CFrame
    local startPosition = root.Position
    local targetPosition = startPosition + Vector3.new(0, targetHeight, 0)
    local record = {
        active = true,
        character = character,
        humanoid = humanoid,
        root = root,
        startPosition = startPosition,
        targetPosition = targetPosition,
        startedAt = os.clock(),
        previousAnchored = root.Anchored,
        anchoredChanges = 0,
        maxTargetError = 0,
        maxVerticalRise = 0,
        minVerticalRise = 0,
        correctionCount = 0,
        maxCorrection = 0,
        samples = 0,
        logPrefix = "BROLY PHYSICS LIFT",
        holdDuration = 0,
        holdMaxDrift = 0,
        holdMaxAbsVelocity = 0,
        mass = mass,
        gravity = gravity,
        launchSpeed = launchSpeed,
    }
    S.brolyNudgeMonitor = record

    addLog(string.format(
        "BROLY PHYSICS LIFT START: targetPeak=%.1f studs | unanchored | impulse-based launch | apex detection <= 0.8s | gravity compensation hold=%.1fs | mass=%.3f | gravity=%.2f | launchSpeed=%.2f",
        targetHeight, targetHoldDuration, mass, gravity, launchSpeed
    ))
    addLog("BROLY PHYSICS LIFT BEFORE: position=" .. tostring(startPosition)
        .. " | anchored=" .. tostring(root.Anchored)
        .. " | initialVelocityY=" .. string.format("%.2f", initialVelocityY))
    addLog("BROLY PHYSICS LIFT REQUEST: targetPeak=" .. tostring(targetPosition)
        .. " | deltaVelocity=" .. string.format("%.2f", deltaVelocity)
        .. " | impulseY=" .. string.format("%.2f", mass * deltaVelocity))

    local impulseOK, impulseError = pcall(function()
        root:ApplyImpulse(Vector3.new(0, mass * deltaVelocity, 0))
    end)
    if not impulseOK then
        finishBrolyNudgeProbe(record, "ApplyImpulse failed: " .. tostring(impulseError))
        return
    end

    addLog("BROLY PHYSICS LIFT IMPULSE SENT: ApplyImpulse used; no direct AssemblyLinearVelocity assignment")
    local launchStartedAt = os.clock()
    local apexReached = false
    local launchObserved = false
    local nextSampleAt = 0

    task.spawn(function()
        while S.brolyNudgeMonitor == record and record.active do
            task.wait(0.02)
            if S.brolyNudgeMonitor ~= record or not record.active then break end

            if LP.Character ~= character or not root.Parent or not humanoid.Parent then
                finishBrolyNudgeProbe(record, "character or root changed during launch")
                return
            end
            if humanoid.Health <= 0 then
                finishBrolyNudgeProbe(record, "player defeated during launch")
                return
            end

            local elapsed = os.clock() - launchStartedAt
            local position = root.Position
            local rise = position.Y - startPosition.Y
            local velocityY = root.AssemblyLinearVelocity.Y
            record.maxVerticalRise = math.max(record.maxVerticalRise, rise)
            record.minVerticalRise = math.min(record.minVerticalRise, rise)
            record.maxTargetError = math.max(record.maxTargetError, math.abs(targetHeight - rise))
            if rise >= 1.5 and velocityY > 2 then
                launchObserved = true
            end

            if elapsed >= nextSampleAt then
                addLog(string.format(
                    "BROLY PHYSICS LIFT ASCENT: t=%.2fs | verticalRise=%.2f | velocityY=%.2f | anchored=%s",
                    elapsed, rise, velocityY, tostring(root.Anchored)
                ))
                nextSampleAt = elapsed + 0.08
            end

            if launchObserved and velocityY <= 1.0 then
                apexReached = true
                addLog(string.format(
                    "BROLY PHYSICS LIFT APEX: t=%.2fs | rise=%.2f | velocityY=%.2f",
                    elapsed, rise, velocityY
                ))
                break
            end

            if elapsed >= 0.8 then
                local reason = launchObserved
                    and "upward movement observed but apex not reached within 0.8s"
                    or "no upward movement observed; impulse may not control this assembly"
                finishBrolyNudgeProbe(record, reason)
                return
            end
        end

        if S.brolyNudgeMonitor ~= record or not record.active then return end
        if not apexReached then
            finishBrolyNudgeProbe(record, "apex detection ended without apex")
            return
        end

        local currentVelocityY = root.AssemblyLinearVelocity.Y
        if math.abs(currentVelocityY) > 12 then
            finishBrolyNudgeProbe(record, "apex velocity outside safe hold threshold: " .. string.format("%.2f", currentVelocityY))
            return
        end

        local counterImpulseOK, counterImpulseError = pcall(function()
            root:ApplyImpulse(Vector3.new(0, -mass * currentVelocityY, 0))
        end)
        if not counterImpulseOK then
            finishBrolyNudgeProbe(record, "apex velocity correction failed: " .. tostring(counterImpulseError))
            return
        end

        local attachment, vectorForce
        local forceOK, forceError = pcall(function()
            attachment = Instance.new("Attachment")
            attachment.Name = "OGAFS_V83PhysicsLiftAttachment"
            attachment.Parent = root

            vectorForce = Instance.new("VectorForce")
            vectorForce.Name = "OGAFS_V83GravityCompensation"
            vectorForce.Attachment0 = attachment
            vectorForce.RelativeTo = Enum.ActuatorRelativeTo.World
            vectorForce.ApplyAtCenterOfMass = true
            vectorForce.Force = Vector3.new(0, mass * gravity, 0)
            vectorForce.Parent = root
        end)
        if not forceOK then
            if vectorForce then pcall(function() vectorForce:Destroy() end) end
            if attachment then pcall(function() attachment:Destroy() end) end
            finishBrolyNudgeProbe(record, "VectorForce setup failed: " .. tostring(forceError))
            return
        end

        record.attachment = attachment
        record.vectorForce = vectorForce
        record.apexPosition = root.Position
        record.holdStartedAt = os.clock()
        addLog("BROLY PHYSICS LIFT HOLD START: temporary VectorForce counters gravity at assembly center of mass | forceY="
            .. string.format("%.2f", mass * gravity) .. " | duration=" .. string.format("%.1f", targetHoldDuration) .. "s | root anchored=false")

        local holdNextSampleAt = 0
        while S.brolyNudgeMonitor == record and record.active do
            task.wait(0.05)
            if S.brolyNudgeMonitor ~= record or not record.active then break end

            if LP.Character ~= character or root.Parent ~= character or humanoid.Parent ~= character then
                finishBrolyNudgeProbe(record, "character, Humanoid, or root changed during hold")
                return
            end
            if humanoid.Health <= 0 then
                finishBrolyNudgeProbe(record, "player defeated during hold")
                return
            end
            if not record.vectorForce or record.vectorForce.Parent ~= root
                or not record.attachment or record.attachment.Parent ~= root then
                finishBrolyNudgeProbe(record, "gravity-compensation force or attachment was removed")
                return
            end

            local holdElapsed = os.clock() - record.holdStartedAt
            local holdPosition = root.Position
            local holdRise = holdPosition.Y - startPosition.Y
            local holdDrift = record.apexPosition and (holdPosition - record.apexPosition).Magnitude or math.huge
            local holdVelocityY = root.AssemblyLinearVelocity.Y

            record.holdDuration = holdElapsed
            record.holdMaxAbsVelocity = math.max(record.holdMaxAbsVelocity, math.abs(holdVelocityY))
            record.holdMaxDrift = math.max(record.holdMaxDrift, holdDrift)
            record.maxVerticalRise = math.max(record.maxVerticalRise, holdRise)
            record.minVerticalRise = math.min(record.minVerticalRise, holdRise)

            if root.Anchored ~= record.previousAnchored then
                record.anchoredChanges = record.anchoredChanges + 1
                record.previousAnchored = root.Anchored
                addLog("BROLY PHYSICS LIFT WARNING: Anchored changed to " .. tostring(root.Anchored))
                if root.Anchored then
                    finishBrolyNudgeProbe(record, "root became anchored during gravity-compensation hold")
                    return
                end
            end
            if holdDrift > 3 then
                finishBrolyNudgeProbe(record, "hold drift exceeded 3 studs")
                return
            end

            if holdElapsed >= holdNextSampleAt then
                addLog(string.format(
                    "BROLY PHYSICS LIFT HOLD SAMPLE: t=%.2fs | verticalRise=%.2f | velocityY=%.2f | anchored=%s",
                    holdElapsed, holdRise, holdVelocityY, tostring(root.Anchored)
                ))
                holdNextSampleAt = holdElapsed + 0.1
            end

            if holdElapsed >= targetHoldDuration then
                finishBrolyNudgeProbe(record, string.format("%.1f-second gravity-compensation hold complete", targetHoldDuration))
                return
            end
        end
    end)
end

local function scanBrolyDamageSurface()
    addLog("== BROLY DAMAGE/PROTECTION SURFACE SCAN (READ ONLY) ==")
    local tokens = {
        "damage", "health", "hit", "attack", "combat", "shield",
        "protect", "invinc", "forcefield", "defense", "defence",
        "block", "boss", "skill", "ability"
    }
    local function matches(text)
        local low = tostring(text or ""):lower()
        for _, token in ipairs(tokens) do
            if low:find(token, 1, true) then return true end
        end
        return false
    end

    local replicated = ReplicatedStorage:GetDescendants()
    local remoteRows, moduleRows = {}, {}
    for _, object in ipairs(replicated) do
        if object:IsA("RemoteEvent") or object:IsA("RemoteFunction") then
            remoteRows[#remoteRows + 1] = {
                path = object:GetFullName(),
                class = object.ClassName,
            }
        elseif object:IsA("ModuleScript") and matches(object.Name) then
            moduleRows[#moduleRows + 1] = object:GetFullName()
        end
    end

    table.sort(remoteRows, function(a, b) return a.path < b.path end)
    table.sort(moduleRows)
    addLog("REPLICATED REMOTE ENDPOINTS (ALL, NOT NAME-FILTERED)=" .. tostring(#remoteRows))
    for i, row in ipairs(remoteRows) do
        if i > 80 then
            addLog("REMOTE CANDIDATE OUTPUT CAPPED AT 80")
            break
        end
        addLog(string.format("REMOTE #%d <%s> %s", i, row.class, row.path))
    end
    addLog("REPLICATED MODULE CANDIDATES=" .. tostring(#moduleRows))
    for i, path in ipairs(moduleRows) do
        if i > 60 then
            addLog("MODULE CANDIDATE OUTPUT CAPPED AT 60")
            break
        end
        addLog(string.format("MODULE #%d %s", i, path))
    end

    local eventFolder = ReplicatedStorage:FindFirstChild("RSPackage")
    eventFolder = eventFolder and eventFolder:FindFirstChild("Events")
    if eventFolder then
        addLog("RSPackage.Events DIRECT CHILDREN=" .. tostring(#eventFolder:GetChildren()))
        for i, object in ipairs(eventFolder:GetChildren()) do
            if i > 40 then
                addLog("EVENTS CHILD OUTPUT CAPPED AT 40")
                break
            end
            addLog(string.format("EVENT CHILD #%d <%s> %s", i, object.ClassName, object:GetFullName()))
        end
    else
        addLog("RSPackage.Events: not found")
    end

    local character = LP.Character
    local humanoid = getLocalHumanoid()
    local playerRoot = hrp()
    addLog("LOCAL PLAYER HP=" .. tostring(humanoid and humanoid.Health or "unavailable")
        .. "/" .. tostring(humanoid and humanoid.MaxHealth or "unavailable")
        .. " | anchored=" .. tostring(playerRoot and playerRoot.Anchored or "n/a"))
    if character then
        local protectionCount = 0
        for _, object in ipairs(character:GetDescendants()) do
            local lowName = tostring(object.Name):lower()
            if object:IsA("ForceField") or matches(lowName) then
                if object:IsA("ForceField") or object:IsA("BoolValue")
                    or object:IsA("NumberValue") or object:IsA("IntValue")
                    or object:IsA("StringValue") then
                    protectionCount = protectionCount + 1
                    if protectionCount <= 50 then
                        local valueText = ""
                        if object:IsA("ValueBase") then
                            valueText = " value=" .. tostring(object.Value)
                        end
                        addLog(string.format("LOCAL PROTECTION CANDIDATE #%d <%s> %s%s",
                            protectionCount, object.ClassName, object:GetFullName(), valueText))
                    end
                end
            end
        end
        local okAttrs, attrs = pcall(function() return character:GetAttributes() end)
        if okAttrs then
            for name, value in pairs(attrs) do
                if matches(name) then
                    addLog("CHARACTER ATTRIBUTE CANDIDATE: " .. tostring(name) .. "=" .. tostring(value))
                end
            end
        end
        addLog("LOCAL PROTECTION OBJECT CANDIDATES=" .. tostring(protectionCount))
    else
        addLog("LOCAL CHARACTER: unavailable")
    end

    addLog("SCAN LIMIT: replicated client-visible objects only; server Script source and server-side handlers are not exposed by this scan")
    addLog("NO REMOTE WAS INVOKED OR MODIFIED")
    addLog("== END BROLY DAMAGE/PROTECTION SURFACE SCAN ==")
end

-- Keep these helpers initialized in the same lexical scope as the Broly
-- controller. A forward declaration followed by an assignment inside a nested
-- block leaves the controller's local upvalue nil in Luau.
local function getBossArenaPlayerSpawnPart()
    local arena = Workspace:FindFirstChild("BossArena")
    local spawn = arena and arena:FindFirstChild("PlayerSpawn")
    if not spawn then return nil end
    if spawn:IsA("BasePart") then return spawn end
    return spawn:FindFirstChildWhichIsA("BasePart", true)
end

local function isPlayerAtBossArenaSpawn()
    local root = hrp()
    if not root then return false end
    local spawnPart = getBossArenaPlayerSpawnPart()
    return spawnPart ~= nil and (root.Position - spawnPart.Position).Magnitude <= 180
end

local function getBossArenaBossSpawnPart()
    local arena = Workspace:FindFirstChild("BossArena")
    local spawn = arena and arena:FindFirstChild("BossSpawn")
    if not spawn then return nil end
    if spawn:IsA("BasePart") then return spawn end
    return spawn:FindFirstChildWhichIsA("BasePart", true)
end

-- Join confirmation stays strict to PlayerSpawn. Ongoing arena membership also
-- recognizes the BossSpawn combat area, including the conservative aerial hold.
local function isPlayerInsideBossArena()
    local root = hrp()
    if not root then return false, "no player root", math.huge end
    local position = root.Position
    local playerSpawn = getBossArenaPlayerSpawnPart()
    local bossSpawn = getBossArenaBossSpawnPart()
    local playerDistance = playerSpawn and (position - playerSpawn.Position).Magnitude or math.huge
    if playerDistance <= 180 then
        return true, "PlayerSpawn", playerDistance
    end
    if bossSpawn then
        local horizontal = Vector3.new(position.X - bossSpawn.Position.X, 0, position.Z - bossSpawn.Position.Z).Magnitude
        local vertical = math.abs(position.Y - bossSpawn.Position.Y)
        if horizontal <= 260 and vertical <= 360 then
            return true, "BossSpawn", math.sqrt(horizontal * horizontal + vertical * vertical)
        end
    end
    return false, "outside arena anchors", math.min(playerDistance, math.huge)
end

local function waitForWorldBossJoin(beforePosition, prompt, timeout)
    local finishAt = os.clock() + (timeout or 2.5)
    while os.clock() < finishAt do
        if isPlayerAtBossArenaSpawn() then
            return true, "Workspace.BossArena.PlayerSpawn"
        end
        local root = hrp()
        if root and beforePosition and (root.Position - beforePosition).Magnitude >= 200 then
            return true, "character moved to a new area"
        end
        if prompt and not prompt.Parent then
            return true, "join prompt removed after interaction"
        end
        task.wait(0.15)
    end
    return false, "no arena teleport or character transition detected"
end

local function getBrolyLiveBoss()
    local boss=findBroliBoss()
    if not boss or not boss.Parent or not getBroliRoot(boss) then return nil,nil end
    local hp=readKuramaHealth(boss)
    if hp and hp.current>0 then return boss,hp end
    return nil,hp
end

local function getBrolyArenaCenter()
    local arena=Workspace:FindFirstChild("BossArena")
    if not arena then return nil,nil end
    local bossSpawn=arena:FindFirstChild("BossSpawn")
    if bossSpawn and bossSpawn:IsA("BasePart") then
        return bossSpawn.Position,"Workspace.BossArena.BossSpawn"
    end
    local playerSpawn=getBossArenaPlayerSpawnPart()
    if playerSpawn then return playerSpawn.Position,"Workspace.BossArena.PlayerSpawn fallback" end
    return nil,nil
end

local function runBrolyJoinAttemptBody()
    addLog("BROLY JOIN STAGE: reading Dimension 2 state")
    local data=getPlayerData()
    if not data or tostring(data.SpawnDimension)~="Dimension 2" then
        addLog("BROLY JOIN BLOCKED: SpawnDimension="..tostring(data and data.SpawnDimension or "unavailable"))
        return false,"not in Dimension 2"
    end
    local character=LP.Character
    local humanoid=getLocalHumanoid()
    local root=hrp()
    if not (character and humanoid and humanoid.Health>0 and root and root.Parent) then
        return false,"living character/root unavailable"
    end
    local liveBoss=getBrolyLiveBoss()
    if isPlayerInsideBossArena() and liveBoss then
        addLog("BROLY JOIN: already inside BossArena with a live Broli")
        return true,"already inside active arena"
    end

    -- Use the exact native join object confirmed by the user's live scan.
    -- This controller is inside a nested reconnaissance scope; the generic
    -- scanner is declared outside that scope and is not a visible local here.
    local arena=Workspace:FindFirstChild("BossArena")
    local clickBox=arena and arena:FindFirstChild("ClickBox")
    local prompt=clickBox and clickBox:FindFirstChild("Prompt")
    if prompt and not prompt:IsA("ProximityPrompt") then
        prompt=clickBox:FindFirstChildWhichIsA("ProximityPrompt",true)
    end
    if not prompt and clickBox then
        prompt=clickBox:FindFirstChildWhichIsA("ProximityPrompt",true)
    end
    if not (clickBox and clickBox:IsA("BasePart") and prompt and prompt:IsA("ProximityPrompt")) then
        addLog("BROLY JOIN WAIT: exact Workspace.BossArena.ClickBox.Prompt is unavailable")
        return false,"native ClickBox ProximityPrompt unavailable"
    end

    local part=clickBox
    addLog("BROLY JOIN TARGET: "..part:GetFullName().."."..prompt.Name
        .." | ActionText="..tostring(prompt.ActionText)
        .." | ObjectText="..tostring(prompt.ObjectText)
        .." | enabled="..tostring(prompt.Enabled))
    local maxDistance=prompt and tonumber(prompt.MaxActivationDistance) or 10
    if not maxDistance or maxDistance<=0 then maxDistance=10 end
    local standOff=math.max(2,math.min(4,maxDistance-1))
    local target=part.Position+part.CFrame.LookVector*standOff+Vector3.new(0,1.5,0)
    local moveOK,moveError=pcall(function()
        root.Anchored=false
        root.CFrame=CFrame.lookAt(target,part.Position)
        root.AssemblyLinearVelocity=Vector3.zero
        root.AssemblyAngularVelocity=Vector3.zero
    end)
    if not moveOK then
        addLog("BROLY JOIN ERROR: approach failed: "..tostring(moveError))
        return false,"approach failed"
    end
    task.wait(0.3)
    root=hrp()
    if not root then return false,"root disappeared before E input" end
    local beforeInteract=root.Position
    addLog("BROLY JOIN APPROACH: "..part:GetFullName()
        .." | distance="..string.format("%.1f",(root.Position-part.Position).Magnitude)
        .." | promptMaxDistance="..string.format("%.1f",maxDistance))
    local sent,method=tapExecutorKey(0x45,"E")
    if sent then addLog("BROLY JOIN INPUT: E via "..tostring(method))
    else addLog("BROLY JOIN INPUT WARNING: "..tostring(method)) end

    local confirmed,confirmSource=waitForWorldBossJoin(beforeInteract,prompt,2.0)
    if not confirmed and prompt and type(fireproximityprompt)=="function" then
        local fireOK,fireError=pcall(function() fireproximityprompt(prompt) end)
        addLog(fireOK and "BROLY JOIN FALLBACK: ProximityPrompt fired; verifying"
            or ("BROLY JOIN FALLBACK ERROR: "..tostring(fireError)))
        confirmed,confirmSource=waitForWorldBossJoin(beforeInteract,prompt,2.5)
    end
    if not confirmed then
        addLog("BROLY JOIN UNCONFIRMED: "..tostring(confirmSource))
        return false,confirmSource
    end
    if not isPlayerAtBossArenaSpawn() then
        addLog("BROLY JOIN UNCONFIRMED: character moved, but PlayerSpawn proximity could not be verified")
        return false,"PlayerSpawn verification failed after interaction"
    end
    addLog("BROLY JOIN CONFIRMED: "..tostring(confirmSource).." | PlayerSpawn proximity verified")
    return true,"native ClickBox prompt + PlayerSpawn verified"
end

local function runBrolyJoinAttempt()
    addLog("BROLY JOIN ATTEMPT ENTERED")
    if S.brolyJoinBusy then
        local busyAt = tonumber(S.brolyJoinBusyAt)
        local busyAge = busyAt and math.max(0, os.clock() - busyAt) or math.huge
        if not busyAt or busyAge > 15 then
            addLog("BROLY JOIN LOCK RECOVERY: reclaiming stale lock | age="
                .. (busyAge < math.huge and string.format("%.1fs", busyAge) or "unknown"))
            S.brolyJoinBusy = false
            S.brolyJoinBusyAt = 0
        else
            addLog("BROLY JOIN ATTEMPT SKIPPED: another attempt is active | age="
                .. string.format("%.1fs", busyAge))
            return false, "join already running"
        end
    end

    S.brolyJoinBusy = true
    S.brolyJoinBusyAt = os.clock()
    S.brolyJoinAttemptId = (tonumber(S.brolyJoinAttemptId) or 0) + 1
    local attemptId = S.brolyJoinAttemptId
    addLog("BROLY JOIN LOCK ACQUIRED: attempt=" .. tostring(attemptId))

    -- Always release the single-flight lock, including when a helper throws.
    local callOK, joined, reason = pcall(runBrolyJoinAttemptBody)
    if S.brolyJoinAttemptId == attemptId then
        S.brolyJoinBusy = false
        S.brolyJoinBusyAt = 0
        addLog("BROLY JOIN LOCK RELEASED: attempt=" .. tostring(attemptId))
    end
    if not callOK then
        addLog("BROLY JOIN ATTEMPT ERROR: " .. tostring(joined))
        return false, "join runtime error: " .. tostring(joined)
    end
    return joined, reason
end
S.restoreBrolyCombatFreeze = function(reason)
    local record = S.brolyCombatFreeze
    if not record then return end
    S.brolyCombatFreeze = nil

    if record.root and record.root.Parent then
        pcall(function()
            record.root.Anchored = record.originalAnchored
            record.root.AssemblyLinearVelocity = record.originalLinearVelocity
            record.root.AssemblyAngularVelocity = record.originalAngularVelocity
        end)
    end
    if record.humanoid and record.humanoid.Parent then
        pcall(function()
            record.humanoid.WalkSpeed = record.walkSpeed
            record.humanoid.AutoRotate = record.autoRotate
            if record.useJumpPower ~= nil then record.humanoid.UseJumpPower = record.useJumpPower end
            if record.jumpPower ~= nil then record.humanoid.JumpPower = record.jumpPower end
            if record.jumpHeight ~= nil then record.humanoid.JumpHeight = record.jumpHeight end
        end)
    end

    addLog(string.format(
        "BROLY V114 MOVEMENT FREEZE RESTORED: reason=%s | anchorOverwrites=%d | cframeCorrections=%d | maxLocalDrift=%.2f",
        tostring(reason or "loop ended"), record.anchorOverwrites, record.cframeCorrections, record.maxDrift
    ))
end

S.startBrolyCombatFreeze = function(boss)
    if S.brolyCombatFreeze and S.brolyCombatFreeze.boss == boss then
        return true, "already active"
    end
    if S.brolyCombatFreeze then
        S.restoreBrolyCombatFreeze("live Broli instance changed")
    end

    local root = getBroliRoot(boss)
    local humanoid = boss and boss:FindFirstChildOfClass("Humanoid")
    if not (boss and boss.Parent and root and root.Parent) then
        return false, "live Broli root unavailable"
    end

    -- Do not trust NPC FloorMaterial as the sole source of truth.
    -- Measure the model's actual lower bound against a fresh world raycast.
    local groundParams = RaycastParams.new()
    groundParams.FilterType = Enum.RaycastFilterType.Exclude
    local excluded = {boss}
    if LP.Character then table.insert(excluded, LP.Character) end
    groundParams.FilterDescendantsInstances = excluded
    local groundHit = Workspace:Raycast(
        root.Position + Vector3.new(0, 4, 0),
        Vector3.new(0, -40, 0),
        groundParams
    )
    local grounded = false
    local bottomGap = math.huge
    local verticalSpeed = math.abs(root.AssemblyLinearVelocity.Y)
    local hitName = "none"
    local floorMaterial = Enum.Material.Air
    local humanoidState = "unavailable"
    pcall(function()
        if humanoid and humanoid.Parent then
            floorMaterial = humanoid.FloorMaterial
            humanoidState = tostring(humanoid:GetState())
        end
    end)
    if groundHit then
        hitName = groundHit.Instance and groundHit.Instance:GetFullName() or "unknown"
        local boundsOK, boundsCFrame, boundsSize = pcall(function()
            return boss:GetBoundingBox()
        end)
        if boundsOK and boundsCFrame and boundsSize then
            local modelBottomY = boundsCFrame.Position.Y - boundsSize.Y * 0.5
            bottomGap = modelBottomY - groundHit.Position.Y
            grounded = bottomGap >= -5.0 and bottomGap <= 3.5 and verticalSpeed <= 4
        end
    end
    if S.brolyCombatFreezeGroundBoss ~= boss then
        S.brolyCombatFreezeGroundBoss = boss
        S.brolyCombatFreezeGroundSamples = 0
        S.brolyCombatFreezeGroundLastY = nil
        S.brolyCombatFreezeGroundLastAt = 0
    end
    if grounded then
        local now = os.clock()
        if now - (tonumber(S.brolyCombatFreezeGroundLastAt) or 0) >= 0.12 then
            local previousY = tonumber(S.brolyCombatFreezeGroundLastY)
            if previousY and math.abs(root.Position.Y - previousY) <= 0.9 then
                S.brolyCombatFreezeGroundSamples = (tonumber(S.brolyCombatFreezeGroundSamples) or 0) + 1
            else
                S.brolyCombatFreezeGroundSamples = 1
            end
            S.brolyCombatFreezeGroundLastY = root.Position.Y
            S.brolyCombatFreezeGroundLastAt = now
        end
    else
        S.brolyCombatFreezeGroundSamples = 0
        S.brolyCombatFreezeGroundLastY = nil
        S.brolyCombatFreezeGroundLastAt = 0
    end
    local stableGroundSamples = tonumber(S.brolyCombatFreezeGroundSamples) or 0
    if not grounded or stableGroundSamples < 3 then
        if S.brolyCombatFreezeWaitBoss ~= boss
            or os.clock() - (tonumber(S.brolyCombatFreezeWaitLogAt) or 0) >= 2 then
            S.brolyCombatFreezeWaitBoss = boss
            S.brolyCombatFreezeWaitLogAt = os.clock()
            addLog(string.format(
                "BROLY V114 MOVEMENT FREEZE WAIT: measured ground contact not stable | floor=%s state=%s | hit=%s | bottomGap=%.2f | verticalSpeed=%.2f | stableSamples=%d/3",
                tostring(floorMaterial),tostring(humanoidState),tostring(hitName),
                bottomGap,verticalSpeed,stableGroundSamples
            ))
        end
        return false, "waiting for Broli to reach stable ground contact"
    end
    S.brolyCombatFreezeWaitBoss = nil
    S.brolyCombatFreezeGroundBoss = nil
    S.brolyCombatFreezeGroundSamples = nil
    S.brolyCombatFreezeGroundLastY = nil
    S.brolyCombatFreezeGroundLastAt = nil

    S.brolyCombatFreezeGeneration = (tonumber(S.brolyCombatFreezeGeneration) or 0) + 1
    local record = {
        boss = boss,
        root = root,
        humanoid = humanoid,
        originalAnchored = root.Anchored,
        originalLinearVelocity = root.AssemblyLinearVelocity,
        originalAngularVelocity = root.AssemblyAngularVelocity,
        freezeCFrame = root.CFrame,
        startPosition = root.Position,
        walkSpeed = humanoid and humanoid.WalkSpeed or nil,
        autoRotate = humanoid and humanoid.AutoRotate or nil,
        useJumpPower = humanoid and humanoid.UseJumpPower or nil,
        jumpPower = humanoid and humanoid.JumpPower or nil,
        jumpHeight = humanoid and humanoid.JumpHeight or nil,
        startedAt = os.clock(),
        lastSampleAt = 0,
        anchorOverwrites = 0,
        cframeCorrections = 0,
        maxDrift = 0,
    }
    record.generation = S.brolyCombatFreezeGeneration
    S.brolyCombatFreeze = record

    local function enforceMovementFreeze()
        if S.brolyCombatFreeze ~= record or not root.Parent then
            return false, "Broli root is no longer available"
        end
        local ok, err = pcall(function()
            if humanoid and humanoid.Parent then
                humanoid.WalkSpeed = 0
                humanoid.AutoRotate = false
                if humanoid.UseJumpPower then
                    humanoid.JumpPower = 0
                else
                    humanoid.JumpHeight = 0
                end
            end

            if not root.Anchored then
                record.anchorOverwrites = record.anchorOverwrites + 1
            end
            root.AssemblyLinearVelocity = Vector3.zero
            root.AssemblyAngularVelocity = Vector3.zero
            root.Anchored = true

            local drift = (root.Position - record.startPosition).Magnitude
            record.maxDrift = math.max(record.maxDrift, drift)
            if drift > 0.35 then
                root.CFrame = record.freezeCFrame
                root.AssemblyLinearVelocity = Vector3.zero
                root.AssemblyAngularVelocity = Vector3.zero
                record.cframeCorrections = record.cframeCorrections + 1
            end
        end)
        if not ok then return false, tostring(err) end
        return true
    end

    local applied, applyError = enforceMovementFreeze()
    if not applied then
        S.restoreBrolyCombatFreeze("initial movement freeze failed")
        return false, applyError
    end

    addLog("BROLY V114 MOVEMENT FREEZE START: client-side movement lock only | root=" .. root:GetFullName()
        .. " | position=" .. tostring(record.startPosition)
        .. " | Anchored + zero WalkSpeed/Jump | animations and boss skill scripts untouched")
    addLog("BROLY V114 MOVEMENT FREEZE LIMIT: server replication may override this local freeze; it does not cancel boss skills or attacks")

    task.spawn(function()
        while S.brolyCombatFreeze == record do
            task.wait(0.1)
            if S.brolyCombatFreeze ~= record then return end
            if not boss.Parent or not root.Parent then
                S.restoreBrolyCombatFreeze("Broli model or root removed")
                return
            end

            local ok, err = enforceMovementFreeze()
            if not ok then
                S.restoreBrolyCombatFreeze("movement freeze enforcement failed: " .. tostring(err))
                addLog("BROLY V114 MOVEMENT FREEZE WARNING: " .. tostring(err))
                return
            end

            if os.clock() - record.lastSampleAt >= 1 then
                record.lastSampleAt = os.clock()
                addLog(string.format(
                    "BROLY V114 MOVEMENT FREEZE SAMPLE: elapsed=%.1fs | maxLocalDrift=%.2f | anchorOverwrites=%d | cframeCorrections=%d",
                    os.clock() - record.startedAt, record.maxDrift, record.anchorOverwrites, record.cframeCorrections
                ))
            end
        end
    end)

    return true, "local movement freeze active"
end

local function stopBrolyLoop(reason)
    local wasRunning=S.brolyLoopOn
    local stopReason=tostring(reason or "manual stop")
    local lowerReason=stopReason:lower()
    if wasRunning and (lowerReason:find("boss hp reached zero",1,true)
        or lowerReason:find("broli disappeared",1,true)
        or lowerReason:find("broli instance changed",1,true)) then
        if BROLY_V109_AUTO_REJOIN then
            S.brolyRejoinPending=true
            addLog("BROLY AUTO CONTROLLER: boss round ended; next join is pending")
        else
            S.brolyRejoinPending=false
            addLog("BROLY V114: boss round ended; automatic rejoin disabled for this run")
        end
    end
    S.brolyLoopLastStopReason=stopReason
    S.brolyLoopOn=false
    S.brolyLoopPhase="OFF"
    S.brolyLoopGeneration=(tonumber(S.brolyLoopGeneration) or 0)+1
    if S.restoreBrolyCombatFreeze then S.restoreBrolyCombatFreeze(stopReason) end
    restoreBrolyLoopPlayer()
    stopBrolyDamageMonitor("auto farm stopped: "..stopReason)
    if wasRunning then addLog("BROLY AUTO FARM OFF: "..stopReason) end
end

local function startBrolyLoop()
    if S.brolyLoopOn then return false end
    S.brolyLoopLastStopReason=nil
    if S.kuramaMasterEnabled or S.kuramaAutoJoin or S.kuramaAuto then
        addLog("BROLY AUTO FARM BLOCKED: stop Kurama automation first")
        return false
    end
    if S.brolyIdleTestRestore or S.brolyLocalFreeze or S.brolyNudgeMonitor
        or S.brolyReplicationMonitor then
        addLog("BROLY AUTO FARM BLOCKED: stop other Broly movement/diagnostic tests first")
        return false
    end
    local data=getPlayerData()
    if not data or tostring(data.SpawnDimension)~="Dimension 2" then
        addLog("BROLY AUTO FARM BLOCKED: enter Dimension 2 first")
        return false
    end
    if not isPlayerInsideBossArena() then
        S.brolyLoopLastStopReason="BossArena membership is not confirmed"
        addLog("BROLY AUTO FARM BLOCKED: neither PlayerSpawn nor BossSpawn area is confirmed")
        return false
    end
    local character=LP.Character
    local humanoid=getLocalHumanoid()
    local root=hrp()
    local boss,hp=getBrolyLiveBoss()
    if not (character and humanoid and humanoid.Health>0 and root and root.Parent
        and boss and hp and hp.current>0) then
        addLog("BROLY AUTO FARM WAIT: living player or live Broli HP unavailable")
        return false
    end
    if root.Anchored then
        addLog("BROLY AUTO FARM BLOCKED: HumanoidRootPart is anchored")
        return false
    end

    S.brolyRunFarmMode = S.brolyFarmMode == "NORMAL" and "NORMAL" or "DAMAGE_RESET"
    S.brolyDamageTarget = S.brolyRunFarmMode == "DAMAGE_RESET" and 200 or nil
    S.brolyDamageAccumulated = 0
    S.brolyLastObservedBossHP = nil
    S.brolyAwaitingDeathReset = false
    S.brolyResetAt = nil
    S.brolyPalmReadyAt = 0
    local equipSent, equipMethod = tapExecutorKey(0x35, "5")
    addLog(equipSent and ("BROLY V114 EQUIP: slot 5 sent via " .. tostring(equipMethod))
        or ("BROLY V114 EQUIP WARNING: slot 5 input failed: " .. tostring(equipMethod)))
    task.wait(0.2)
    if not S.brolyAutoEnabled then
        addLog("BROLY V114 START ABORTED: controller was disabled during slot-5 equip wait")
        return false
    end
    if S.brolyRunFarmMode == "DAMAGE_RESET" then
        addLog("BROLY V114 MODE: 200 confirmed damage, then approach Broli for the intentional death reset; Palm Rotation X is enabled")
    else
        addLog("BROLY V114 MODE: normal E/R/F plus verified grounded Palm Rotation X; requires 4 stable ground samples before X; return after 0.3s; no 200-damage reset or intentional death approach")
    end

    local center,centerSource=getBrolyArenaCenter()
    if not center then
        addLog("BROLY AUTO FARM BLOCKED: BossSpawn and PlayerSpawn references unavailable")
        return false
    end
    local height=math.max(20,math.min(120,tonumber(S.brolyAerialHeight) or 60))
    local keyGap=math.max(0.25,math.min(1.5,tonumber(S.brolyAerialKeyGap) or 0.45))
    local mass=root.AssemblyMass
    local gravity=Workspace.Gravity
    if type(mass)~="number" or mass<=0 or mass==math.huge or type(gravity)~="number" or gravity<=0 then
        addLog("BROLY AUTO FARM BLOCKED: invalid assembly mass or Workspace.Gravity")
        return false
    end
    local targetY=center.Y+height
    local current=root.Position
    local horizontalOffset=Vector3.new(current.X-center.X,0,current.Z-center.Z).Magnitude
    local plannedRise=targetY-current.Y
    if plannedRise < -5 or plannedRise > 400 then
        local reason=string.format("planned vertical rise %.1f outside supported range -5..400",plannedRise)
        S.brolyLoopLastStopReason=reason
        addLog("BROLY AUTO FARM PREFLIGHT BLOCKED: "..reason.." | no movement was requested")
        return false
    end
    local launchBossRoot=getBroliRoot(boss)
    if not (launchBossRoot and launchBossRoot.Parent) then
        addLog("BROLY AUTO FARM PREFLIGHT BLOCKED: live Broli root unavailable for collision-safe lift path")
        return false
    end
    local bossExtents=Vector3.new(12,12,12)
    pcall(function() bossExtents=boss:GetExtentsSize() end)
    -- Select a launch point on a horizontal clearance ring around live Broli.
    -- This avoids forcing the player farther beyond the arena when Broli has moved
    -- toward the outer edge of BossArena.
    local launchClearance=math.max(36,math.min(44,math.max(bossExtents.X,bossExtents.Z)*0.5+28))
    -- Broli can move far from BossSpawn while remaining inside BossArena.
    -- Derive the allowed offset from the live boss position, with a hard cap.
    local arenaLaunchOffsetCap=420
    local function allowedLaunchOffset(bossRootForLaunch)
        local bossOffset=Vector3.new(
            bossRootForLaunch.Position.X-center.X,0,
            bossRootForLaunch.Position.Z-center.Z
        ).Magnitude
        return math.min(arenaLaunchOffsetCap,math.max(90,bossOffset+launchClearance+18))
    end
    local maxLaunchOffset=allowedLaunchOffset(launchBossRoot)
    local function chooseSafeLaunchPosition(referencePosition,bossRootForLaunch)
        if not (referencePosition and bossRootForLaunch and bossRootForLaunch.Parent) then
            return nil,nil
        end
        local bossXZ=Vector3.new(bossRootForLaunch.Position.X,0,bossRootForLaunch.Position.Z)
        local referenceXZ=Vector3.new(referencePosition.X,0,referencePosition.Z)
        local bestPosition,bestOffset=nil,nil
        local bestDistance=math.huge
        local candidateLimit=allowedLaunchOffset(bossRootForLaunch)
        for step=0,31 do
            local angle=(2*math.pi*step)/32
            local direction=Vector3.new(math.cos(angle),0,math.sin(angle))
            local candidateXZ=bossXZ+direction*launchClearance
            local candidateOffset=Vector3.new(candidateXZ.X-center.X,0,
                candidateXZ.Z-center.Z).Magnitude
            if candidateOffset<=candidateLimit then
                local candidateDistance=(candidateXZ-referenceXZ).Magnitude
                if candidateDistance<bestDistance then
                    bestDistance=candidateDistance
                    bestOffset=candidateOffset
                    bestPosition=Vector3.new(candidateXZ.X,referencePosition.Y,candidateXZ.Z)
                end
            end
        end
        return bestPosition,bestOffset
    end
    local safeLaunchPosition,plannedLaunchOffset=chooseSafeLaunchPosition(current,launchBossRoot)
    if not safeLaunchPosition or not plannedLaunchOffset then
        local reason=string.format(
            "no collision-safe launch point is available within adaptive arena-relative limit (bossOffset=%.1f maxOffset=%.1f)",
            Vector3.new(launchBossRoot.Position.X-center.X,0,launchBossRoot.Position.Z-center.Z).Magnitude,
            maxLaunchOffset
        )
        S.brolyLoopLastStopReason=reason
        addLog("BROLY AUTO FARM PREFLIGHT BLOCKED: "..reason)
        return false
    end
    addLog(string.format(
        "BROLY V114 LIVE-BOSS CLEARANCE LAUNCH: bossRoot=%s | bossExtents=%s | launchClearance=%.1f | offsetFromBossSpawn=%.1f | allowedOffset=%.1f | selection=nearest-valid-ring-point",
        tostring(launchBossRoot.Position),tostring(bossExtents),launchClearance,plannedLaunchOffset,maxLaunchOffset))
    addLog(string.format("BROLY AUTO FARM PREFLIGHT OK: plannedRise=%.1f | launchOffset=%.1f | live-boss clearance ring selected",
        plannedRise,plannedLaunchOffset))
    local horizontalTarget=Vector3.new(safeLaunchPosition.X,current.Y,safeLaunchPosition.Z)
    local upright=CFrame.lookAt(horizontalTarget,horizontalTarget+Vector3.new(0,0,-1),Vector3.new(0,1,0))
    local originalCFrame=root.CFrame

    local generation=(tonumber(S.brolyLoopGeneration) or 0)+1
    S.brolyLoopGeneration=generation
    S.brolyLoopOn=true
    S.brolyLoopPhase="POSITIONING"
    local freezeOK, freezeReason = S.startBrolyCombatFreeze(boss)
    if not freezeOK then
        addLog("BROLY V114 MOVEMENT FREEZE WARNING: could not apply local movement lock: " .. tostring(freezeReason))
    end
    S.brolyLoopLastStopReason=nil
    local originalAutoRotate=humanoid.AutoRotate
    local anchoredConnection
    local originalAnchored=root.Anchored
    local partAnchoredConnections={}
    local descendantAddedConnection
    local lastSkillName="none"
    local lastSkillInputAt=0
    local lastSkillMethod="not sent"
    local lastSkillInputPhase="POSITIONING"
    local loopStartedAt=os.clock()
    local camera=Workspace.CurrentCamera
    local originalCameraType=camera and camera.CameraType or nil
    local originalCameraSubject=camera and camera.CameraSubject or nil
    local originalCameraCFrame=camera and camera.CFrame or nil
    local originalCameraFocus=camera and camera.Focus or nil
    local function aimBrolyCamera(targetRoot)
        if not (camera and camera.Parent and root and root.Parent and targetRoot and targetRoot.Parent) then
            return false
        end
        local targetPosition=targetRoot.Position+Vector3.new(0,1.5,0)
        local cameraPosition=root.Position+Vector3.new(0,14,28)
        local aimOK=pcall(function()
            camera.CameraType=Enum.CameraType.Scriptable
            camera.CFrame=CFrame.lookAt(cameraPosition,targetPosition)
            camera.Focus=CFrame.new(targetPosition)
        end)
        return aimOK
    end
    S.brolyLoopRestore={
        generation=generation,
        restore=function()
            if anchoredConnection then pcall(function() anchoredConnection:Disconnect() end) end
            if descendantAddedConnection then pcall(function() descendantAddedConnection:Disconnect() end) end
            for _,connection in ipairs(partAnchoredConnections) do
                pcall(function() connection:Disconnect() end)
            end
            partAnchoredConnections={}
            -- Restore the pre-run anchor state after releasing the overhead hold.
            if root and root.Parent then
                pcall(function()
                    root.Anchored=originalAnchored
                    if not originalAnchored then
                        root.AssemblyLinearVelocity=Vector3.zero
                        root.AssemblyAngularVelocity=Vector3.zero
                    end
                end)
            end
            if humanoid and humanoid.Parent then pcall(function() humanoid.AutoRotate=originalAutoRotate end) end
            if camera and camera.Parent then
                pcall(function()
                    if originalCameraSubject then camera.CameraSubject=originalCameraSubject end
                    if originalCameraCFrame then camera.CFrame=originalCameraCFrame end
                    if originalCameraFocus then camera.Focus=originalCameraFocus end
                    if originalCameraType then camera.CameraType=originalCameraType end
                end)
            end
        end
    }

    -- HP monitoring begins before centering and lift. It records damage but does not stop at a percentage.
    startBrolyDamageMonitor("Broly overhead E/R/F loop including lift",nil)
    addLog("BROLY V114 HP MONITOR: armed before centering and lift; no percentage threshold")

    local anchorMonitorOK,anchorMonitorError=pcall(function()
        anchoredConnection=root:GetPropertyChangedSignal("Anchored"):Connect(function()
            pcall(function()
                local p=root.Position
                local v=root.AssemblyLinearVelocity
                local anchoredNames={}
                for _,obj in ipairs(character:GetDescendants()) do
                    if obj:IsA("BasePart") and obj.Anchored then
                        anchoredNames[#anchoredNames+1]=obj.Name
                        if #anchoredNames>=8 then break end
                    end
                end
                local inputAge=lastSkillInputAt>0
                    and string.format("%.3fs",math.max(0,os.clock()-lastSkillInputAt)) or "n/a"
                addLog(string.format(
                    "BROLY ROOT ANCHORED CHANGE: anchored=%s | t=%.3f | phase=%s | position=(%.2f,%.2f,%.2f) | velocity=(%.2f,%.2f,%.2f) | forceY=%s | anchoredParts=%s | humanoidState=%s | lastInput=%s | inputPhase=%s | inputMethod=%s | sinceInput=%s",
                    tostring(root.Anchored),os.clock()-loopStartedAt,tostring(S.brolyLoopPhase),
                    p.X,p.Y,p.Z,v.X,v.Y,v.Z,
                    "overhead-anchor (no VectorForce)",
                    #anchoredNames>0 and table.concat(anchoredNames,",") or "none",
                    tostring(humanoid:GetState()),lastSkillName,lastSkillInputPhase,lastSkillMethod,inputAge
                ))
            end)
        end)
    end)
    if not anchorMonitorOK then
        addLog("BROLY ROOT ANCHORED MONITOR UNAVAILABLE: "..tostring(anchorMonitorError))
    end

    local function watchBrolyCharacterPart(part)
        if not part or not part:IsA("BasePart") or part==root then return end
        local watchOK,connection=pcall(function()
            return part:GetPropertyChangedSignal("Anchored"):Connect(function()
                pcall(function()
                    local p=part.Position
                    local v=root.AssemblyLinearVelocity
                    local inputAge=lastSkillInputAt>0
                        and string.format("%.3fs",math.max(0,os.clock()-lastSkillInputAt)) or "n/a"
                    addLog(string.format(
                        "BROLY CHARACTER PART ANCHORED CHANGE: part=%s | anchored=%s | t=%.3f | phase=%s | position=(%.2f,%.2f,%.2f) | rootVelocity=(%.2f,%.2f,%.2f) | rootAnchored=%s | lastInput=%s | inputPhase=%s | inputMethod=%s | sinceInput=%s",
                        part:GetFullName(),tostring(part.Anchored),os.clock()-loopStartedAt,tostring(S.brolyLoopPhase),
                        p.X,p.Y,p.Z,v.X,v.Y,v.Z,tostring(root.Anchored),
                        lastSkillName,lastSkillInputPhase,lastSkillMethod,inputAge
                    ))
                end)
            end)
        end)
        if watchOK and connection then
            partAnchoredConnections[#partAnchoredConnections+1]=connection
        elseif not watchOK then
            addLog("BROLY CHARACTER PART ANCHOR WATCH FAILED: "..part:GetFullName().." | "..tostring(connection))
        end
    end
    for _,part in ipairs(character:GetDescendants()) do
        watchBrolyCharacterPart(part)
    end
    descendantAddedConnection=character.DescendantAdded:Connect(function(inst)
        watchBrolyCharacterPart(inst)
    end)
    addLog("BROLY ANCHORED OBSERVER READY: root=true otherBaseParts="..tostring(#partAnchoredConnections))

    -- V97: read-only per-frame movement trace, buffered and printed when it ends.
    local trace,traceRows,traceStart,traceLast=nil,{},0,nil
    local function xyz(v) return string.format("(%.2f,%.2f,%.2f)",v.X,v.Y,v.Z) end
    local function movementLine(tag,dt)
        local p,v=root.Position,root.AssemblyLinearVelocity
        -- unexplained = movement not accounted for by velocity (snap or CFrame write)
        local unexplained=traceLast and dt and (p-traceLast-v*dt).Magnitude or 0
        traceLast=p
        local near={}
        local params=OverlapParams.new()
        params.FilterType=Enum.RaycastFilterType.Exclude
        params.FilterDescendantsInstances={character}
        for _,part in ipairs(Workspace:GetPartBoundsInBox(root.CFrame,Vector3.new(6,8,6),params)) do
            if part.CanCollide then near[#near+1]=part:GetFullName() end
            if #near>=4 then break end
        end
        local _,bossNow=nil,getBroliRoot(findBroliBoss())
        return string.format("BROLY V114 %s: t=%.3f pos=%s vel=%s hSpeed=%.2f xzFromCenter=%.2f unexplained=%.2f moveDir=%s walkSpeed=%.1f mass=%.3f anchored=%s state=%s bossDist=%s near=%s",
            tag,os.clock()-loopStartedAt,xyz(p),xyz(v),Vector3.new(v.X,0,v.Z).Magnitude,
            Vector3.new(p.X-center.X,0,p.Z-center.Z).Magnitude,unexplained,
            xyz(humanoid.MoveDirection),humanoid.WalkSpeed,root.AssemblyMass,tostring(root.Anchored),
            tostring(humanoid:GetState()),bossNow and string.format("%.1f",(bossNow.Position-p).Magnitude) or "n/a",
            #near>0 and table.concat(near,";") or "none")
    end
    local function endTrace()
        if not trace then return end
        trace:Disconnect(); trace=nil
        for _,row in ipairs(traceRows) do addLog(row) end
        traceRows={}
    end
    local function startTrace()
        traceStart,traceLast=os.clock(),nil
        trace=realRun.Heartbeat:Connect(function(dt)
            if os.clock()-traceStart>5 or #traceRows>=180 or not root.Parent then return end
            local ok,line=pcall(movementLine,"FRAME",dt)
            traceRows[#traceRows+1]=ok and line or ("BROLY V114 TRACE ERROR: "..tostring(line))
        end)
    end
    local restoreRecord=S.brolyLoopRestore
    local baseRestore=restoreRecord.restore
    restoreRecord.restore=function() endTrace(); baseRestore() end

    addLog(movementLine("PRE-CENTER"))
    local posOK,posError=pcall(function()
        -- One horizontal move to BossSpawn, preserving Y. Keep the rig upright.
        root.CFrame=upright
        humanoid.AutoRotate=false
        if humanoid:GetState()==Enum.HumanoidStateType.FallingDown then
            humanoid:ChangeState(Enum.HumanoidStateType.GettingUp)
        end
    end)
    if not posOK then stopBrolyLoop("BossSpawn centering request failed: "..tostring(posError)); return false end
    task.wait(0.35)
    if not S.brolyLoopOn or S.brolyLoopGeneration~=generation then return false end
    if LP.Character~=character or not root.Parent or humanoid.Health<=0 then
        stopBrolyLoop("character changed or defeated during BossSpawn centering"); return false
    end
    if root.Anchored then stopBrolyLoop("root became anchored during BossSpawn centering"); return false end
    addLog(movementLine("POST-CENTER"))
    -- Broli can move and hit the player while the centering request settles.
    -- Re-evaluate against the live root and choose another valid ring point if needed.
    local launchReady=false
    for launchPass=1,3 do
        if not S.brolyLoopOn or S.brolyLoopGeneration~=generation then return false end
        local liveBossNow,liveHPNow=getBrolyLiveBoss()
        local liveBossRootNow=liveBossNow and getBroliRoot(liveBossNow)
        if liveBossNow~=boss or not (liveBossRootNow and liveBossRootNow.Parent) then
            stopBrolyLoop("live Broli changed or disappeared during launch positioning")
            return false
        end
        current=root.Position
        maxLaunchOffset=allowedLaunchOffset(liveBossRootNow)
        local playerXZ=Vector3.new(current.X,0,current.Z)
        local bossXZ=Vector3.new(liveBossRootNow.Position.X,0,liveBossRootNow.Position.Z)
        local liveClearance=(playerXZ-bossXZ).Magnitude
        local centeredError=Vector3.new(current.X-center.X,0,current.Z-center.Z).Magnitude
        if liveClearance>=launchClearance-5 and centeredError<=maxLaunchOffset then
            launchReady=true
            break
        end

        local refreshedPosition,refreshedOffset=chooseSafeLaunchPosition(current,liveBossRootNow)
        if not refreshedPosition or not refreshedOffset then
            addLog(string.format(
                "BROLY V114 LAUNCH REPOSITION BLOCKED: no valid clearance-ring point | liveClearance=%.1f | offsetFromBossSpawn=%.1f/%.1f",
                liveClearance,centeredError,maxLaunchOffset))
            break
        end
        horizontalTarget=Vector3.new(refreshedPosition.X,current.Y,refreshedPosition.Z)
        safeLaunchPosition=horizontalTarget
        upright=CFrame.lookAt(horizontalTarget,horizontalTarget+Vector3.new(0,0,-1),Vector3.new(0,1,0))
        local repositionOK,repositionError=pcall(function()
            root.CFrame=upright
            local velocity=root.AssemblyLinearVelocity
            root.AssemblyLinearVelocity=Vector3.new(0,velocity.Y,0)
            root.AssemblyAngularVelocity=Vector3.zero
        end)
        if not repositionOK then
            stopBrolyLoop("live-boss clearance reposition failed: "..tostring(repositionError))
            return false
        end
        addLog(string.format(
            "BROLY V114 LAUNCH REPOSITION: pass=%d/3 | selectedOffset=%.1f | priorClearance=%.1f | boss=%s",
            launchPass,refreshedOffset,liveClearance,tostring(liveBossRootNow.Position)))
        task.wait(0.12)
        if not S.brolyLoopOn or S.brolyLoopGeneration~=generation then return false end
    end

    if not S.brolyLoopOn or S.brolyLoopGeneration~=generation then return false end
    local finalLaunchBoss,finalLaunchHP=getBrolyLiveBoss()
    local finalLaunchBossRoot=finalLaunchBoss and getBroliRoot(finalLaunchBoss)
    current=root.Position
    local centeredError=Vector3.new(current.X-center.X,0,current.Z-center.Z).Magnitude
    local finalLiveClearance=finalLaunchBossRoot
        and (Vector3.new(current.X,0,current.Z)
            -Vector3.new(finalLaunchBossRoot.Position.X,0,finalLaunchBossRoot.Position.Z)).Magnitude
        or 0
    if finalLaunchBoss~=boss or not finalLaunchBossRoot then
        stopBrolyLoop("live Broli unavailable after bounded launch repositioning")
        return false
    end
    maxLaunchOffset=allowedLaunchOffset(finalLaunchBossRoot)
    if not launchReady and finalLiveClearance>=launchClearance-5
        and centeredError<=maxLaunchOffset then
        launchReady=true
    end
    if not launchReady then
        stopBrolyLoop(string.format(
            "live Broli closed launch clearance during bounded repositioning (clearance=%.1f target=%.1f offset=%.1f/%.1f)",
            finalLiveClearance,launchClearance,centeredError,maxLaunchOffset))
        return false
    end
    addLog(string.format(
        "BROLY V114 SAFE LAUNCH POSITION CONFIRMED: liveClearance=%.1f/%.1f | offsetFromBossSpawn=%.1f/%.1f | position=%s",
        finalLiveClearance,launchClearance,centeredError,maxLaunchOffset,tostring(current)))

    -- Clear knockback/teleport momentum and require a short stable window before vertical launch.
    local settleDeadline=os.clock()+1.25
    local stableSince=nil
    local peakHorizontalSpeed=0
    while os.clock()<settleDeadline do
        if not S.brolyLoopOn or S.brolyLoopGeneration~=generation then return false end
        if LP.Character~=character or not root.Parent or humanoid.Health<=0 then
            stopBrolyLoop("character changed or defeated during lift stabilization")
            return false
        end
        local velocity=root.AssemblyLinearVelocity
        local horizontalVelocity=Vector3.new(velocity.X,0,velocity.Z)
        local horizontalSpeed=horizontalVelocity.Magnitude
        peakHorizontalSpeed=math.max(peakHorizontalSpeed,horizontalSpeed)
        if horizontalSpeed>8 then
            pcall(function()
                humanoid:Move(Vector3.zero,false)
                root.AssemblyLinearVelocity=Vector3.new(0,velocity.Y,0)
                root.AssemblyAngularVelocity=Vector3.zero
            end)
            stableSince=nil
        else
            stableSince=stableSince or os.clock()
        end
        if stableSince and os.clock()-stableSince>=0.16 then
            break
        end
        task.wait(0.04)
        if not S.brolyLoopOn or S.brolyLoopGeneration~=generation then return false end
    end
    if not S.brolyLoopOn or S.brolyLoopGeneration~=generation then return false end
    local settledVelocity=root.AssemblyLinearVelocity
    local settledHorizontalSpeed=Vector3.new(settledVelocity.X,0,settledVelocity.Z).Magnitude
    addLog(string.format("BROLY V114 LIFT STABILIZATION: peakHorizontalSpeed=%.1f | finalHorizontalSpeed=%.1f",
        peakHorizontalSpeed,settledHorizontalSpeed))
    if not stableSince or settledHorizontalSpeed>10 then
        stopBrolyLoop(string.format("horizontal velocity failed to settle before lift (final=%.1f)",settledHorizontalSpeed))
        return false
    end

    -- A final live-boss clearance check prevents a late knockback or boss movement
    -- during momentum stabilization from sending the vertical lift through Broli.
    local stabilizedBoss,stabilizedBossHP=getBrolyLiveBoss()
    local stabilizedBossRoot=stabilizedBoss and getBroliRoot(stabilizedBoss)
    local stabilizedPosition=root.Position
    local stabilizedCenterOffset=Vector3.new(stabilizedPosition.X-center.X,0,
        stabilizedPosition.Z-center.Z).Magnitude
    local stabilizedClearance=stabilizedBossRoot
        and (Vector3.new(stabilizedPosition.X,0,stabilizedPosition.Z)
            -Vector3.new(stabilizedBossRoot.Position.X,0,stabilizedBossRoot.Position.Z)).Magnitude
        or 0
    if stabilizedBoss~=boss or not stabilizedBossRoot then
        stopBrolyLoop("live Broli unavailable during final launch validation")
        return false
    end
    if stabilizedCenterOffset>maxLaunchOffset or stabilizedClearance<launchClearance-6 then
        stopBrolyLoop(string.format(
            "live Broli closed launch clearance during final stabilization (clearance=%.1f target=%.1f offset=%.1f/%.1f)",
            stabilizedClearance,launchClearance,stabilizedCenterOffset,maxLaunchOffset))
        return false
    end
    addLog(string.format(
        "BROLY V114 FINAL LAUNCH VALIDATION: clearance=%.1f/%.1f | offsetFromBossSpawn=%.1f/%.1f | horizontalSpeed=%.1f",
        stabilizedClearance,launchClearance,stabilizedCenterOffset,maxLaunchOffset,settledHorizontalSpeed))

    local startPosition=root.Position
    local launchReferenceXZ=Vector3.new(startPosition.X,0,startPosition.Z)
    local rise=targetY-startPosition.Y
    if rise < -5 or rise>400 then
        local reason=string.format("actual vertical rise %.1f outside supported range after centering",rise)
        pcall(function() root.CFrame=originalCFrame end)
        stopBrolyLoop(reason)
        return false
    end
    rise=math.max(0,rise)
    local initialVY=root.AssemblyLinearVelocity.Y
    local launchSpeed=math.sqrt(2*gravity*rise)
    local deltaV=launchSpeed-initialVY
    local targetDeadline=math.min(4.5,math.sqrt(2*math.max(rise,0.1)/gravity)+0.8)
    local targetCaptured=rise<=1
    local launchObserved=targetCaptured
    local captureTolerance=1.0
    local maxCaptureVelocity=100

    addLog(string.format(
        "BROLY AUTO FARM LIFT START: centerSource=%s | center=(%.2f,%.2f,%.2f) | targetY=%.2f | offsetBefore=%.2f | rise=%.2f | mass=%.3f | gravity=%.2f | launchSpeed=%.2f | targetHeight=%.0f",
        centerSource,center.X,center.Y,center.Z,targetY,horizontalOffset,rise,mass,gravity,launchSpeed,height
    ))
    addLog("BROLY AUTO FARM CENTERED: player="..tostring(startPosition).." | anchored=false | upright=true")
    addLog("BROLY AUTO FARM BOSS: "..boss:GetFullName().." | HP="..fmt(hp.current).."/"..fmt(hp.maximum))

    addLog(movementLine("PRE-IMPULSE"))
    if rise>1 then
        startTrace()
        local ok,err=pcall(function() root:ApplyImpulse(Vector3.new(0,mass*deltaV,0)) end)
        if not ok then stopBrolyLoop("launch impulse failed: "..tostring(err)); return false end
        addLog(string.format("BROLY AUTO FARM LIFT IMPULSE: deltaVelocity=%.2f | impulseY=%.2f",deltaV,mass*deltaV))
    elseif math.abs(initialVY)>0.25 then
        local ok,err=pcall(function() root:ApplyImpulse(Vector3.new(0,-mass*initialVY,0)) end)
        if not ok then stopBrolyLoop("vertical velocity cancellation failed: "..tostring(err)); return false end
    end

    if rise>1 then
        local launchAt=os.clock()
        local sampleAt=0
        while S.brolyLoopOn and S.brolyLoopGeneration==generation do
            task.wait(0.025)
            if not S.brolyLoopOn or S.brolyLoopGeneration~=generation then return false end
            if LP.Character~=character or not root.Parent or not humanoid.Parent then
                stopBrolyLoop("character changed during lift"); return false
            end
            if humanoid.Health<=0 then stopBrolyLoop("player defeated during lift"); return false end
            local currentBossRoot=getBroliRoot(findBroliBoss())
            if not (currentBossRoot and currentBossRoot.Parent) then
                stopBrolyLoop("live Broli root disappeared during collision-safe lift")
                return false
            end
            if root.Anchored then stopBrolyLoop("root unexpectedly became anchored during lift"); return false end
            local d=getPlayerData()
            if not d or tostring(d.SpawnDimension)~="Dimension 2" then
                stopBrolyLoop("player left Dimension 2 during lift"); return false
            end
            local live,liveHP=getBrolyLiveBoss()
            if not live then stopBrolyLoop("boss HP reached zero or Broli disappeared during lift"); return false end
            local elapsed=os.clock()-launchAt
            local velocity=root.AssemblyLinearVelocity
            local horizontalSpeed=Vector3.new(velocity.X,0,velocity.Z).Magnitude
            if horizontalSpeed>8 then
                pcall(function()
                    root.AssemblyLinearVelocity=Vector3.new(0,velocity.Y,0)
                    root.AssemblyAngularVelocity=Vector3.zero
                end)
            end
            local p=root.Position
            local riseNow=p.Y-startPosition.Y
            local vy=root.AssemblyLinearVelocity.Y
            local xz=(Vector3.new(p.X,0,p.Z)-launchReferenceXZ).Magnitude
            if horizontalSpeed>8 and (os.clock()-launchAt)<0.5 then
                addLog(string.format("BROLY V114 LIFT KNOCKBACK DAMPING: horizontalSpeed=%.1f | drift=%.1f",
                    horizontalSpeed,xz))
            end
            if xz>35 then
                stopBrolyLoop(string.format("horizontal drift exceeded 35 studs from collision-safe launch path (%.1f)",xz))
                return false
            end
            if riseNow>=1.5 and vy>2 then launchObserved=true end
            if elapsed>=sampleAt then
                addLog(string.format("BROLY AUTO FARM LIFT ASCENT: t=%.2f | rise=%.2f/%.2f | velocityY=%.2f | bossHP=%s",
                    elapsed,riseNow,rise,vy,liveHP and fmt(liveHP.current) or "?"))
                sampleAt=elapsed+0.12
            end

            -- Capture the requested height while still ascending. A large
            -- downward velocity is not an apex and must never start E/R/F.
            if riseNow>=rise-captureTolerance then
                if vy < -15 or vy > maxCaptureVelocity then
                    stopBrolyLoop(string.format(
                        "target height crossed with unsafe vertical velocity %.2f (rise=%.2f target=%.2f)",
                        vy,riseNow,rise))
                    return false
                end
                targetCaptured=true
                addLog(string.format("BROLY AUTO FARM LIFT TARGET CAPTURE: t=%.2f | rise=%.2f/%.2f | velocityY=%.2f",
                    elapsed,riseNow,rise,vy))
                break
            end

            if launchObserved and vy < -15 then
                stopBrolyLoop(string.format(
                    "vertical movement reversed before target (rise=%.2f/%.2f velocityY=%.2f)",
                    riseNow,rise,vy))
                return false
            end
            if elapsed>=targetDeadline then
                stopBrolyLoop(string.format(
                    "target height not reached in %.2fs (rise=%.2f/%.2f velocityY=%.2f)",
                    targetDeadline,riseNow,rise,vy))
                return false
            end
        end
    end
    endTrace()
    if not targetCaptured or not S.brolyLoopOn or S.brolyLoopGeneration~=generation then return false end

    local captureVY=root.AssemblyLinearVelocity.Y
    if math.abs(captureVY)>maxCaptureVelocity then
        stopBrolyLoop("target capture velocity outside safe threshold: "..string.format("%.2f",captureVY))
        return false
    end
    if math.abs(captureVY)>0.25 then
        local ok,err=pcall(function() root:ApplyImpulse(Vector3.new(0,-mass*captureVY,0)) end)
        if not ok then stopBrolyLoop("target capture counter-impulse failed: "..tostring(err)); return false end
    end
    task.wait(0.05)
    if not S.brolyLoopOn or S.brolyLoopGeneration~=generation then return false end
    if LP.Character~=character or not root.Parent or root.Anchored then
        stopBrolyLoop("character/root changed during target capture")
        return false
    end
    local holdReference=root.Position
    if math.abs(holdReference.Y-targetY)>10 then
        stopBrolyLoop(string.format("target capture missed (targetY=%.2f actualY=%.2f)",targetY,holdReference.Y))
        return false
    end

    local overheadPosition=Vector3.new(center.X,targetY,center.Z)
    local initialAimRoot=getBroliRoot(boss)
    local downwardCFrame=CFrame.lookAt(overheadPosition,initialAimRoot and initialAimRoot.Position or center,Vector3.new(0,0,-1))
    local anchorSetupOK,anchorSetupError=pcall(function()
        humanoid.AutoRotate=false
        root.CFrame=downwardCFrame
        root.AssemblyLinearVelocity=Vector3.zero
        root.AssemblyAngularVelocity=Vector3.zero
        root.Anchored=true
    end)
    if not anchorSetupOK then stopBrolyLoop("overhead anchor setup failed: "..tostring(anchorSetupError)); return false end
    local cameraAimOK=aimBrolyCamera(getBroliRoot(boss))
    addLog(cameraAimOK and "BROLY V114 CAMERA AIM: Scriptable camera locked on live Broli"
        or "BROLY V114 CAMERA AIM WARNING: camera or live Broli root unavailable")

    S.brolyLoopPhase="HOLD"
    addLog(string.format("BROLY V114 OVERHEAD HOLD START: height=%.0f targetY=%.2f actualY=%.2f anchored=%s facing=straight-down holdMode=fixed-CFrame",
        height,targetY,root.Position.Y,tostring(root.Anchored)))
    addLog(S.brolyRunFarmMode == "NORMAL"
        and "BROLY V114 INPUTS: E -> R -> F plus verified grounded Palm Rotation X; X is skipped unless floor ray, Humanoid state, clearance, and velocity all confirm ground contact; return 0.3s after X"
        or "BROLY V114 INPUTS: E -> R -> F rotation plus Palm Rotation X on cooldown; straight-down facing")

    task.spawn(function()
        local sentCount,cycleCount,index=0,0,1
        local results={}
        local skills={{name="E",keyCode=0x45},{name="R",keyCode=0x52},{name="F",keyCode=0x46}}
        local lastHoldSampleAt=0
        local function validate()
            if not S.brolyLoopOn or S.brolyLoopGeneration~=generation then return false,"manual stop" end
            if LP.Character~=character then return false,"character instance changed (respawn/replaced)" end
            if not humanoid.Parent then return false,"Humanoid missing" end
            if humanoid.Health<=0 then return false,"player defeated" end
            if not root.Parent or hrp()~=root then return false,"HumanoidRootPart missing or replaced" end
            local d=getPlayerData()
            if not d or tostring(d.SpawnDimension)~="Dimension 2" then return false,"player left Dimension 2" end
            local live,liveHP=getBrolyLiveBoss()
            if not live then return false,"boss HP reached zero or Broli disappeared" end
            if live~=boss then return false,"Broli instance changed for next round" end
            aimBrolyCamera(getBroliRoot(live))
            if S.brolyRunFarmMode == "DAMAGE_RESET" then
                local previousHP = tonumber(S.brolyLastObservedBossHP)
                if previousHP and liveHP and liveHP.current < previousHP then
                    local observedDamage = previousHP - liveHP.current
                    S.brolyDamageAccumulated = (tonumber(S.brolyDamageAccumulated) or 0) + observedDamage
                    addLog(string.format("BROLY V114 DAMAGE SAMPLE: +%s | accumulated=%s/%s",
                        fmt(observedDamage), fmt(S.brolyDamageAccumulated), fmt(S.brolyDamageTarget or 200)))
                end
                if (tonumber(S.brolyDamageAccumulated) or 0) >= 200 then
                    return false,"200 damage target reached"
                end
            end
            S.brolyLastObservedBossHP = liveHP and liveHP.current or nil
            local p=root.Position
            local xz=Vector3.new(p.X-center.X,0,p.Z-center.Z).Magnitude
            local dy=math.abs(p.Y-targetY)
            if xz>35 then return false,string.format("horizontal hold drift exceeded 35 studs (%.1f)",xz) end
            if dy>25 then return false,string.format("vertical hold drift exceeded 25 studs (%.1f)",dy) end

            local fixedPosition=Vector3.new(center.X,targetY,center.Z)
            local fixedAimRoot=getBroliRoot(live)
            local fixedDown=CFrame.lookAt(fixedPosition,fixedAimRoot and fixedAimRoot.Position or center,Vector3.new(0,0,-1))
            downwardCFrame=fixedDown
            if not root.Anchored then
                root.Anchored=true
                root.AssemblyLinearVelocity=Vector3.zero
                root.AssemblyAngularVelocity=Vector3.zero
                addLog("BROLY V114 HOLD: root was unanchored; overhead anchor re-applied")
            end
            local positionError=(root.Position-fixedPosition).Magnitude
            local facingDot=root.CFrame.LookVector:Dot(fixedDown.LookVector)
            if positionError>0.5 or facingDot<0.999 then
                root.CFrame=fixedDown
                root.AssemblyLinearVelocity=Vector3.zero
                root.AssemblyAngularVelocity=Vector3.zero
                addLog(string.format("BROLY V114 HOLD CORRECTION: positionError=%.2f facingDot=%.4f",positionError,facingDot))
            end

            local now=os.clock()
            if now-lastHoldSampleAt>=1.0 then
                addLog(string.format(
                    "BROLY V114 HOLD SAMPLE: position=(%.2f,%.2f,%.2f) targetY=%.2f xz=%.2f anchored=%s facingDownDot=%.4f",
                    root.Position.X,root.Position.Y,root.Position.Z,targetY,xz,tostring(root.Anchored),
                    root.CFrame.LookVector:Dot(fixedDown.LookVector)
                ))
                lastHoldSampleAt=now
            end
            return true,live,liveHP
        end

        local function restoreBrolyOverheadAfterPalm()
            if not S.brolyLoopOn or S.brolyLoopGeneration~=generation
                or LP.Character~=character or not root.Parent or humanoid.Health<=0 then
                return false,"loop or character changed during Palm Rotation"
            end
            local restoreOK,restoreError=pcall(function()
                root.Anchored=false
                humanoid.AutoRotate=false
                root.CFrame=downwardCFrame
                root.AssemblyLinearVelocity=Vector3.zero
                root.AssemblyAngularVelocity=Vector3.zero
                root.Anchored=true
            end)
            if restoreOK then
                local currentBoss=getBrolyLiveBoss()
                aimBrolyCamera(currentBoss and getBroliRoot(currentBoss) or nil)
                addLog("BROLY V114 PALM RETURN: restored anchored overhead position and camera aim")
            end
            return restoreOK,restoreError
        end

        local function castPalmMelee()
            local normalGroundPalm = S.brolyRunFarmMode == "NORMAL"
            local liveBoss,beforeHP=getBrolyLiveBoss()
            local liveBossRoot=liveBoss and getBroliRoot(liveBoss)
            if not (liveBoss and liveBoss==boss and liveBossRoot and beforeHP and beforeHP.current>0) then
                return false,"live Broli unavailable before Palm Rotation"
            end

            local toward=Vector3.new(overheadPosition.X-liveBossRoot.Position.X,0,
                overheadPosition.Z-liveBossRoot.Position.Z)
            if toward.Magnitude<0.1 then
                local look=liveBossRoot.CFrame.LookVector
                toward=Vector3.new(-look.X,0,-look.Z)
            end
            if toward.Magnitude<0.1 then toward=Vector3.new(0,0,1) end
            local direction=toward.Unit
            local meleeDistance=math.max(3,math.min(6,tonumber(S.brolyPalmMeleeDistance) or 4))

            local palmPosition
            local groundRayParams=nil
            local expectedGroundClearance=tonumber(humanoid.HipHeight) or 0
            if normalGroundPalm then
                groundRayParams=RaycastParams.new()
                groundRayParams.FilterType=Enum.RaycastFilterType.Exclude
                groundRayParams.FilterDescendantsInstances={liveBoss,character}

                local targetXZ=Vector3.new(
                    liveBossRoot.Position.X+direction.X*meleeDistance,
                    0,
                    liveBossRoot.Position.Z+direction.Z*meleeDistance
                )
                local groundHit=Workspace:Raycast(
                    Vector3.new(targetXZ.X,liveBossRoot.Position.Y+30,targetXZ.Z),
                    Vector3.new(0,-160,0),
                    groundRayParams
                )
                if not groundHit then
                    return false,"ground Palm skipped: no floor surface found under the player's intended landing position"
                end
                local playerGroundY=groundHit.Position.Y+expectedGroundClearance+root.Size.Y*0.5
                palmPosition=Vector3.new(targetXZ.X,playerGroundY,targetXZ.Z)
                S.brolyLoopPhase="PALM_GROUND_APPROACH"
                addLog(string.format("BROLY V114 PALM GROUND APPROACH: descending to ground beside Broli | offset=%.1f | targetFloorY=%.2f",
                    meleeDistance,groundHit.Position.Y))
            else
                palmPosition=liveBossRoot.Position+direction*meleeDistance+Vector3.new(0,1.5,0)
                S.brolyLoopPhase="PALM_MELEE_APPROACH"
                addLog(string.format("BROLY V114 PALM MELEE APPROACH: moving within %.1f studs of live Broli",
                    meleeDistance))
            end

            local palmCFrame=CFrame.lookAt(palmPosition,liveBossRoot.Position+Vector3.new(0,1.0,0))
            local moved,moveError=pcall(function()
                root.Anchored=false
                humanoid.AutoRotate=false
                if normalGroundPalm then
                    -- Clear the previous overhead/anchored floor state. Do not accept
                    -- stale FloorMaterial until the Humanoid lands again.
                    humanoid:ChangeState(Enum.HumanoidStateType.Freefall)
                end
                root.CFrame=palmCFrame
                root.AssemblyLinearVelocity=Vector3.zero
                root.AssemblyAngularVelocity=Vector3.zero
            end)
            if not moved then
                local restored,restoreError=restoreBrolyOverheadAfterPalm()
                return false,"Palm approach failed: "..tostring(moveError)
                    ..(restored and "" or " | overhead restore failed: "..tostring(restoreError))
            end
            aimBrolyCamera(liveBossRoot)

            local function inspectGroundContact()
                if not (root.Parent and humanoid.Parent) then
                    return false,"player root or Humanoid disappeared"
                end
                local rayLength=math.max(10,expectedGroundClearance+root.Size.Y+8)
                local hit=Workspace:Raycast(
                    root.Position+Vector3.new(0,0.5,0),
                    Vector3.new(0,-rayLength,0),
                    groundRayParams
                )
                if not hit then return false,"no ground ray hit beneath player" end

                local actualClearance=(root.Position.Y-root.Size.Y*0.5)-hit.Position.Y
                local clearanceError=math.abs(actualClearance-expectedGroundClearance)
                local verticalSpeed=math.abs(root.AssemblyLinearVelocity.Y)
                local floorMaterial=humanoid.FloorMaterial
                local humanoidState=humanoid:GetState()
                local groundedState=humanoidState==Enum.HumanoidStateType.Running
                    or humanoidState==Enum.HumanoidStateType.Landed
                local grounded=floorMaterial~=Enum.Material.Air
                    and groundedState
                    and clearanceError<=0.75
                    and verticalSpeed<=2.0
                return grounded,string.format(
                    "state=%s floor=%s clearance=%.2f expected=%.2f error=%.2f velocityY=%.2f",
                    tostring(humanoidState),tostring(floorMaterial),actualClearance,
                    expectedGroundClearance,clearanceError,root.AssemblyLinearVelocity.Y
                )
            end

            if normalGroundPalm then
                local groundDeadline=os.clock()+2.5
                local stableGroundSamples=0
                local lastGroundDetail="not sampled"
                while S.brolyLoopOn and S.brolyLoopGeneration==generation
                    and os.clock()<groundDeadline and stableGroundSamples<4 do
                    if LP.Character~=character or humanoid.Health<=0 or not root.Parent then break end
                    local grounded,detail=inspectGroundContact()
                    lastGroundDetail=detail
                    if grounded then
                        stableGroundSamples=stableGroundSamples+1
                    else
                        stableGroundSamples=0
                    end
                    task.wait(0.06)
                end
                if stableGroundSamples<4 then
                    addLog("BROLY V114 PALM GROUND REJECTED: stable ground contact not confirmed | "..tostring(lastGroundDetail))
                    local restored,restoreError=restoreBrolyOverheadAfterPalm()
                    return false,"Palm X skipped: player did not achieve stable ground contact"
                        ..(restored and "" or " | overhead restore failed: "..tostring(restoreError))
                end
                local stillGrounded,finalGroundDetail=inspectGroundContact()
                if not stillGrounded then
                    addLog("BROLY V114 PALM GROUND REJECTED AT CAST CHECK: "..tostring(finalGroundDetail))
                    local restored,restoreError=restoreBrolyOverheadAfterPalm()
                    return false,"Palm X skipped: ground contact was lost before cast"
                        ..(restored and "" or " | overhead restore failed: "..tostring(restoreError))
                end
                addLog("BROLY V114 PALM GROUND CONFIRMED: 4 stable samples | "..tostring(finalGroundDetail))
            else
                task.wait(0.18)
            end

            if not S.brolyLoopOn or S.brolyLoopGeneration~=generation then
                return false,"controller stopped during Palm approach"
            end
            if LP.Character~=character or humanoid.Health<=0 or not root.Parent then
                return false,"character changed during Palm approach"
            end
            local currentBoss,currentHP=getBrolyLiveBoss()
            if currentBoss~=liveBoss or not currentHP then
                local restored,restoreError=restoreBrolyOverheadAfterPalm()
                return false,"Broli changed before Palm cast"
                    ..(restored and "" or " | overhead restore failed: "..tostring(restoreError))
            end
            local palmDistance=(root.Position-liveBossRoot.Position).Magnitude
            if palmDistance>8 then
                local restored,restoreError=restoreBrolyOverheadAfterPalm()
                return false,string.format("Palm approach did not reach range (%.1f studs)",palmDistance)
                    ..(restored and "" or " | overhead restore failed: "..tostring(restoreError))
            end

            if normalGroundPalm then
                local stillGrounded,groundDetail=inspectGroundContact()
                if not stillGrounded then
                    addLog("BROLY V114 PALM GROUND REJECTED IMMEDIATELY BEFORE X: "..tostring(groundDetail))
                    local restored,restoreError=restoreBrolyOverheadAfterPalm()
                    return false,"Palm X cancelled because player was not stably grounded immediately before X"
                        ..(restored and "" or " | overhead restore failed: "..tostring(restoreError))
                end
            end

            local palmSent,palmMethod=tapExecutorKey(0x58,"X")
            if not palmSent then
                local restored,restoreError=restoreBrolyOverheadAfterPalm()
                return false,"X input failed: "..tostring(palmMethod)
                    ..(restored and "" or " | overhead restore failed: "..tostring(restoreError))
            end
            addLog(string.format("BROLY V114 PALM CAST: mode=%s | X sent via %s | distance=%.1f | grounded=%s",
                normalGroundPalm and "grounded Normal" or "melee Reset",
                tostring(palmMethod),palmDistance,tostring(humanoid.FloorMaterial~=Enum.Material.Air)))

            local castDelay
            if normalGroundPalm then
                castDelay=0.3
            else
                castDelay=math.max(0.5,math.min(4,tonumber(S.brolyPalmCastDelay) or 1.5))
            end
            local castDeadline=os.clock()+castDelay
            while S.brolyLoopOn and S.brolyLoopGeneration==generation and os.clock()<castDeadline do
                if LP.Character~=character or humanoid.Health<=0 or not root.Parent then break end
                local stillBoss=getBrolyLiveBoss()
                if stillBoss~=liveBoss then break end
                task.wait(0.05)
            end

            local afterBoss,afterHP=getBrolyLiveBoss()
            if afterBoss==liveBoss and afterHP then
                local palmDamage=math.max(0,beforeHP.current-afterHP.current)
                if palmDamage>0 then
                    S.brolyDamageAccumulated=(tonumber(S.brolyDamageAccumulated) or 0)+palmDamage
                end
                S.brolyLastObservedBossHP=afterHP.current
                addLog(string.format("BROLY V114 PALM RESULT: damage=%s | accumulated=%s/%s | HP=%s",
                    fmt(palmDamage),fmt(S.brolyDamageAccumulated or 0),
                    fmt(S.brolyDamageTarget or "no threshold"),fmt(afterHP.current)))
            end

            if S.brolyLoopOn and S.brolyLoopGeneration==generation
                and LP.Character==character and humanoid.Health>0 and root.Parent then
                local restored,restoreError=restoreBrolyOverheadAfterPalm()
                if not restored then
                    return false,"overhead restore failed after Palm Rotation: "..tostring(restoreError)
                end
                addLog(normalGroundPalm and "BROLY V114 PALM EXIT: returned to overhead hold 0.3s after grounded X"
                    or "BROLY V114 PALM RETURN: restored anchored overhead position after X cooldown window")
            end
            return true,palmMethod
        end

        local function beginBrolyDeathReset()
            S.brolyAwaitingDeathReset=true
            S.brolyResetAt=os.clock()

            local resetCharacter=LP.Character
            local resetHumanoid=getLocalHumanoid()
            local resetRoot=hrp()
            stopBrolyLoop("200 damage target reached; walking into Broli attack range for death reset")

            resetCharacter=LP.Character
            resetHumanoid=getLocalHumanoid()
            resetRoot=hrp()
            local resetBoss,resetBossHP=getBrolyLiveBoss()
            local resetBossRoot=resetBoss and getBroliRoot(resetBoss)
            if not (resetCharacter and resetHumanoid and resetHumanoid.Health>0
                and resetRoot and resetRoot.Parent and resetBoss and resetBossRoot and resetBossRoot.Parent
                and resetBossHP and resetBossHP.current>0) then
                addLog("BROLY V114 DEATH RESET WARNING: live Broli/player references unavailable after restoring overhead hold")
                return
            end

            -- Do not CFrame-teleport the character. That can move only the local
            -- view and leave server-side boss targeting at the previous position.
            -- Let the unanchored Humanoid fall and walk using normal character movement.
            local toward=Vector3.new(
                resetRoot.Position.X-resetBossRoot.Position.X,
                0,
                resetRoot.Position.Z-resetBossRoot.Position.Z
            )
            if toward.Magnitude<1 then
                local look=resetBossRoot.CFrame.LookVector
                toward=Vector3.new(-look.X,0,-look.Z)
            end
            if toward.Magnitude<0.1 then toward=Vector3.new(0,0,1) end
            local away=toward.Unit
            local approachDistance=9
            local targetXZ=Vector3.new(
                resetBossRoot.Position.X+away.X*approachDistance,
                0,
                resetBossRoot.Position.Z+away.Z*approachDistance
            )

            local groundParams=RaycastParams.new()
            groundParams.FilterType=Enum.RaycastFilterType.Exclude
            groundParams.FilterDescendantsInstances={resetCharacter,resetBoss}
            local groundHit=Workspace:Raycast(
                Vector3.new(targetXZ.X,resetBossRoot.Position.Y+40,targetXZ.Z),
                Vector3.new(0,-240,0),
                groundParams
            )
            if not groundHit then
                addLog("BROLY V114 DEATH RESET WARNING: no floor found at the grounded approach point; no local teleport attempted")
                return
            end

            local deathPosition=Vector3.new(
                targetXZ.X,
                groundHit.Position.Y+resetHumanoid.HipHeight+resetRoot.Size.Y*0.5,
                targetXZ.Z
            )
            local startPosition=resetRoot.Position
            local startDistance=(resetRoot.Position-resetBossRoot.Position).Magnitude
            local moveOK,moveError=pcall(function()
                resetRoot.Anchored=false
                resetHumanoid.AutoRotate=true
                resetHumanoid:ChangeState(Enum.HumanoidStateType.Freefall)
                resetHumanoid:MoveTo(deathPosition)
            end)
            if not moveOK then
                addLog("BROLY V114 DEATH RESET WARNING: Humanoid MoveTo failed: "..tostring(moveError))
                return
            end

            addLog(string.format(
                "BROLY V114 DEATH RESET MOVE START: Humanoid MoveTo (no CFrame teleport) | start=%s | target=%s | startDistance=%.1f | targetFloorY=%.2f",
                tostring(startPosition),tostring(deathPosition),startDistance,groundHit.Position.Y
            ))

            local moveDeadline=os.clock()+12
            local lastMoveRefreshAt=0
            local lastMoveLogAt=0
            local reached=false
            while os.clock()<moveDeadline do
                if LP.Character~=resetCharacter or not resetHumanoid.Parent
                    or resetHumanoid.Health<=0 or not resetRoot.Parent then
                    addLog("BROLY V114 DEATH RESET MOVE STOP: player character changed or was defeated during approach")
                    return
                end

                local liveBoss,liveHP=getBrolyLiveBoss()
                local liveBossRoot=liveBoss and getBroliRoot(liveBoss)
                if liveBoss~=resetBoss or not liveBossRoot or not liveHP or liveHP.current<=0 then
                    addLog("BROLY V114 DEATH RESET MOVE STOP: Broli changed or boss round ended during approach")
                    return
                end

                local horizontalDistance=Vector3.new(
                    resetRoot.Position.X-liveBossRoot.Position.X,
                    0,
                    resetRoot.Position.Z-liveBossRoot.Position.Z
                ).Magnitude
                local verticalError=math.abs(resetRoot.Position.Y-deathPosition.Y)
                local floorMaterial=resetHumanoid.FloorMaterial
                local nearGround=floorMaterial~=Enum.Material.Air
                if horizontalDistance<=11 and verticalError<=6 and nearGround then
                    reached=true
                    break
                end

                local now=os.clock()
                if now-lastMoveRefreshAt>=1.0 then
                    resetHumanoid:MoveTo(deathPosition)
                    lastMoveRefreshAt=now
                end
                if now-lastMoveLogAt>=1.5 then
                    addLog(string.format(
                        "BROLY V114 DEATH RESET MOVE SAMPLE: distance=%.1f | verticalError=%.1f | floor=%s | position=%s",
                        horizontalDistance,verticalError,tostring(floorMaterial),tostring(resetRoot.Position)
                    ))
                    lastMoveLogAt=now
                end
                task.wait(0.1)
            end

            if reached then
                local finalBoss,finalHP=getBrolyLiveBoss()
                local finalBossRoot=finalBoss and getBroliRoot(finalBoss)
                if finalBoss==resetBoss and finalHP and finalHP.current>0 and finalBossRoot then
                    local finalDistance=Vector3.new(
                        resetRoot.Position.X-finalBossRoot.Position.X,
                        0,
                        resetRoot.Position.Z-finalBossRoot.Position.Z
                    ).Magnitude
                    addLog(string.format(
                        "BROLY V114 DEATH RESET MOVE ARRIVED: grounded Humanoid movement reached Broli approach range | horizontalDistance=%.1f | position=%s | waiting for boss attack/death",
                        finalDistance,tostring(resetRoot.Position)
                    ))
                end
            else
                addLog("BROLY V114 DEATH RESET MOVE TIMEOUT: Humanoid did not reach grounded attack range; no local CFrame teleport was used")
            end
        end

        local function handleBrolyWorkerFailure(failure)
            if tostring(failure):find("200 damage target reached",1,true) then
                beginBrolyDeathReset()
            else
                stopBrolyLoop(failure)
            end
        end

        local ok,err=pcall(function()
            local settle=os.clock()+0.5
            while S.brolyLoopOn and S.brolyLoopGeneration==generation and os.clock()<settle do
                local valid,reason=validate()
                if not valid then handleBrolyWorkerFailure(reason); return end
                task.wait(0.08)
                if not S.brolyLoopOn or S.brolyLoopGeneration~=generation then return end
            end
            if not S.brolySkillsEnabled then
                addLog("BROLY V114 HOLD MODE: skills disabled; waiting for manual stop")
                while S.brolyLoopOn and S.brolyLoopGeneration==generation do
                    local valid,reason=validate()
                    if not valid then handleBrolyWorkerFailure(reason); return end
                    task.wait(0.08)
                    if not S.brolyLoopOn or S.brolyLoopGeneration~=generation then return end
                end
                return
            end
            while S.brolyLoopOn and S.brolyLoopGeneration==generation do
                local valid,bossNow,hpNow=validate()
                if not valid then
                    handleBrolyWorkerFailure(bossNow)
                    break
                end
                local skill=skills[index]
                local before=hpNow
                local nowForPalm=os.clock()
                if nowForPalm >= (tonumber(S.brolyPalmReadyAt) or 0) then
                    local palmSent,palmMethod=castPalmMelee()
                    if palmSent then
                        S.brolyPalmReadyAt=nowForPalm+math.max(1,tonumber(S.brolyPalmCooldown) or 12)
                    else
                        S.brolyPalmReadyAt=nowForPalm+2
                        addLog("BROLY V114 PALM ROTATION WARNING: "..tostring(palmMethod))
                    end
                    if not S.brolyLoopOn or S.brolyLoopGeneration~=generation then break end
                    local palmValid,palmBoss,palmHP=validate()
                    if not palmValid then
                        handleBrolyWorkerFailure(palmBoss)
                        break
                    end
                    before=palmHP
                    hpNow=palmHP
                end
                S.brolyLastObservedBossHP=hpNow and hpNow.current or S.brolyLastObservedBossHP
                S.brolyLoopPhase=skill.name.."_CAST"
                lastSkillName=skill.name
                lastSkillInputAt=os.clock()
                lastSkillMethod="tap initiated"
                lastSkillInputPhase=S.brolyLoopPhase
                addLog("BROLY AUTO FARM INPUT BEGIN: "..skill.name.." | phase="..tostring(S.brolyLoopPhase))
                local sent,method=tapExecutorKey(skill.keyCode,skill.name)
                if not sent then
                    lastSkillMethod="failed: "..tostring(method)
                    addLog("BROLY AUTO FARM INPUT END: "..skill.name.." | sent=false | method="..tostring(method))
                    stopBrolyLoop("input failed for "..skill.name..": "..tostring(method))
                    break
                end
                lastSkillMethod=tostring(method)
                sentCount=sentCount+1
                addLog("BROLY AUTO FARM INPUT END: "..skill.name.." | sent=true | method="..tostring(method))
                addLog("BROLY AUTO FARM CAST: "..skill.name.." via "..tostring(method).." | sent="..sentCount)
                S.brolyLoopPhase=skill.name.."_WAIT"

                local deadline=os.clock()+keyGap
                local failure=nil
                while S.brolyLoopOn and S.brolyLoopGeneration==generation and os.clock()<deadline do
                    local stillValid,reason=validate()
                    if not stillValid then failure=reason; break end
                    task.wait(0.08)
                end
                if failure then
                    handleBrolyWorkerFailure(failure)
                    break
                end
                if not S.brolyLoopOn or S.brolyLoopGeneration~=generation then break end

                local latest,after=getBrolyLiveBoss()
                if before and after then
                    local damage=before.current-after.current
                    if damage>0 then
                        addLog(string.format("BROLY AUTO FARM HIT: %s damage=%s HP=%s->%s",
                            skill.name,fmt(damage),fmt(before.current),fmt(after.current)))
                    else
                        addLog(string.format("BROLY AUTO FARM NO DAMAGE: %s HP=%s->%s",
                            skill.name,fmt(before.current),fmt(after.current)))
                    end
                    results[#results+1]=skill.name.."="..fmt(math.max(0,damage))
                    if after.current<=0 then stopBrolyLoop("boss HP reached zero"); break end
                else
                    addLog("BROLY AUTO FARM RESULT: "..skill.name.." | boss HP unavailable")
                    results[#results+1]=skill.name.."=?"
                end
                if not latest then stopBrolyLoop("boss HP reached zero or Broli disappeared"); break end
                index=index+1
                if index>#skills then
                    index=1
                    cycleCount=cycleCount+1
                    addLog("BROLY AUTO FARM CYCLE "..cycleCount..": "..table.concat(results," | "))
                    results={}
                    addLog("BROLY V114: completed E/R/F cycle "..tostring(cycleCount).."; continuing skill rotation")
                end
            end
        end)
        if S.brolyLoopGeneration==generation then
            stopBrolyLoop(ok and "farm worker ended" or ("runtime error: "..tostring(err)))
        elseif not ok then
            addLog("BROLY AUTO FARM ERROR after stop: "..tostring(err))
        end
        addLog("BROLY AUTO FARM SUMMARY: sent "..sentCount.." E/R/F inputs across "..cycleCount.." complete cycles")
    end)
    return true
end

local function setBrolyAutoEnabled(enabled)
    if not enabled then
        S.brolyAutoEnabled=false
        S.brolyRejoinPending=false
        S.brolyAutoGeneration=(tonumber(S.brolyAutoGeneration) or 0)+1
        if S.brolyLoopOn then stopBrolyLoop("manual stop from Auto Farm toggle") end
        if S.brolyAutoToggleSet then S.brolyAutoToggleSet(false) end
        addLog("BROLY AUTO CONTROLLER OFF: join/farm/repeat disarmed")
        return
    end
    if S.kuramaMasterEnabled or S.kuramaAutoJoin or S.kuramaAuto then
        if S.brolyAutoToggleSet then S.brolyAutoToggleSet(false) end
        addLog("BROLY AUTO CONTROLLER BLOCKED: turn off Kurama Unified Auto Boss Farm first")
        return
    end
    if S.brolyAutoEnabled then
        addLog("BROLY AUTO CONTROLLER: already armed; duplicate Start ignored")
        return
    end

    S.brolyAutoEnabled=true
    S.brolyAutoGeneration=(tonumber(S.brolyAutoGeneration) or 0)+1
    local generation=S.brolyAutoGeneration
    S.brolyLoopLastStopReason=nil
    S.brolyAutoLastWaitLogAt=0
    S.brolyNoBossSince=0
    S.brolyLastJoinAttemptAt=0
    S.brolyRejoinPending=false
    S.brolyArenaLastWaitLogAt=0
    addLog("BROLY V114 AUTO FARM ON: mode="
        ..(S.brolyFarmMode == "NORMAL" and "NORMAL (E/R/F + grounded Palm X; no intentional death reset)"
            or "200 DAMAGE + DEATH RESET (Palm X enabled)")
        .." -> Dimension 2 -> native join -> overhead E/R/F -> auto rejoin after death/defeat")
    addLog("BROLY JOIN: prefers Workspace.BossArena.ClickBox.Prompt; slot 5 is equipped before each run")
    addLog("BROLY AUTO CONTROLLER: scheduling worker generation "..tostring(generation))

    local function controllerWorker()
        addLog("BROLY AUTO CONTROLLER THREAD STARTED: generation "..tostring(generation))
        local failedJoinAttempts=0
        local failedPositionAttempts=0
        local maxPositionRetries=3
        local previousCharacter=LP.Character
        local waitingForRespawn=false
        local function isRetryablePositionFailure(reason)
            reason=tostring(reason or "")
            return reason:find("horizontal drift exceeded",1,true)~=nil
                or reason:find("horizontal velocity failed to settle",1,true)~=nil
                or reason:find("safe launch point was not retained",1,true)~=nil
                or reason:find("no collision-safe launch point",1,true)~=nil
                or reason:find("live Broli closed launch clearance",1,true)~=nil
                or reason:find("target height not reached",1,true)~=nil
                or reason:find("vertical movement reversed before target",1,true)~=nil
                or reason:find("target height crossed with unsafe vertical velocity",1,true)~=nil
        end
        local noBossLogAt=0
        local tickCount=0
        local consecutiveErrors=0

        while S.brolyAutoEnabled and S.brolyAutoGeneration==generation do
            tickCount=tickCount+1
            local tickOK,tickError=pcall(function()
                if S.kuramaMasterEnabled or S.kuramaAutoJoin or S.kuramaAuto then
                    S.brolyAutoEnabled=false
                    S.brolyAutoGeneration=S.brolyAutoGeneration+1
                    if S.brolyAutoToggleSet then S.brolyAutoToggleSet(false) end
                    if S.brolyLoopOn then stopBrolyLoop("Kurama automation enabled") end
                    addLog("BROLY AUTO CONTROLLER OFF: Kurama automation was enabled")
                    return
                end

                local character=LP.Character
                local humanoid=getLocalHumanoid()
                local root=hrp()
                if tickCount==1 then
                    addLog("BROLY AUTO CONTROLLER FIRST TICK: character="..tostring(character~=nil)
                        .." humanoid="..tostring(humanoid~=nil)
                        .." hp="..tostring(humanoid and humanoid.Health or "n/a")
                        .." root="..tostring(root~=nil))
                end

                if not (character and humanoid and humanoid.Health>0 and root and root.Parent) then
                    if not waitingForRespawn then
                        waitingForRespawn=true
                        previousCharacter=character
                        addLog("BROLY AUTO CONTROLLER: waiting for a new living character after defeat")
                    end
                    task.wait(0.5)
                elseif waitingForRespawn then
                    if character~=previousCharacter then
                        task.wait(1)
                        local h=getLocalHumanoid()
                        local r=hrp()
                        if LP.Character==character and h and h.Health>0 and r then
                            waitingForRespawn=false
                            S.brolyAwaitingDeathReset=false
                            S.brolyResetAt=nil
                            S.brolyDamageAccumulated=0
                            S.brolyLastObservedBossHP=nil
                            failedJoinAttempts=0
                            failedPositionAttempts=0
                            S.brolyLoopLastStopReason=nil
                            S.brolyNoBossSince=0
                            S.brolyRejoinPending=true
                            S.brolyLastJoinAttemptAt=0
                            addLog("BROLY AUTO CONTROLLER: respawn ready; will rejoin Dimension 2 boss arena")
                        end
                    end
                    task.wait(0.5)
                else
                    if tickCount==1 then
                        addLog("BROLY AUTO CONTROLLER FIRST TICK: reading PlayerDataClient")
                    end
                    local data=getPlayerData()
                    local dimension=tostring(data and data.SpawnDimension or "unavailable")
                    if tickCount==1 then
                        addLog("BROLY AUTO CONTROLLER FIRST TICK: SpawnDimension="..dimension)
                    end

                    if not data or dimension~="Dimension 2" then
                        if os.clock()-(S.brolyAutoLastWaitLogAt or 0)>=5 then
                            S.brolyAutoLastWaitLogAt=os.clock()
                            addLog("BROLY AUTO CONTROLLER WAIT: enter Dimension 2; current="..dimension)
                        end
                        task.wait(2)
                    elseif S.brolyAwaitingDeathReset then
                        if os.clock()-(tonumber(S.brolyResetAt) or os.clock())>=20 then
                            S.brolyAwaitingDeathReset=false
                            S.brolyResetAt=nil
                            S.brolyDamageAccumulated=0
                            S.brolyLastObservedBossHP=nil
                            S.brolyRejoinPending=true
                            addLog("BROLY V114 DEATH RESET TIMEOUT: player is still alive after 20s; damage counter reset and round/rejoin flow resumed")
                        else
                            if os.clock()-(S.brolyArenaLastWaitLogAt or 0)>=3 then
                                S.brolyArenaLastWaitLogAt=os.clock()
                                addLog("BROLY V114 DEATH RESET WAIT: remaining near Broli until the server defeats the current character")
                            end
                            task.wait(0.5)
                        end
                    elseif S.brolyLoopOn then
                        if S.brolyLoopPhase=="HOLD" then failedPositionAttempts=0 end
                        task.wait(0.35)
                    elseif S.brolyLoopLastStopReason and not S.brolyRejoinPending then
                        local reason=tostring(S.brolyLoopLastStopReason)
                        if isRetryablePositionFailure(reason) and failedPositionAttempts<maxPositionRetries then
                            failedPositionAttempts=failedPositionAttempts+1
                            S.brolyLoopLastStopReason=nil
                            addLog(string.format("BROLY V114 AUTO CONTROLLER POSITION RETRY: retry=%d/%d | reason=%s",
                                failedPositionAttempts,maxPositionRetries,reason))
                            task.wait(1.25)
                        else
                            S.brolyAutoEnabled=false
                            S.brolyAutoGeneration=S.brolyAutoGeneration+1
                            S.brolyRejoinPending=false
                            if S.brolyAutoToggleSet then S.brolyAutoToggleSet(false) end
                            addLog("BROLY AUTO CONTROLLER SUSPENDED AFTER FARM WORKER STOP: "..reason)
                            addLog("BROLY AUTO CONTROLLER: retries exhausted or failure is not classified as transient; inspect the failure before restarting")
                        end
                    else
                        if tickCount==1 then
                            addLog("BROLY AUTO CONTROLLER FIRST TICK: checking PlayerSpawn and live Broli")
                        end
                        local inArena,arenaAnchor,arenaDistance=isPlayerInsideBossArena()
                        local live,liveHP=getBrolyLiveBoss()
                        if tickCount==1 then
                            addLog("BROLY AUTO CONTROLLER FIRST TICK RESULT: inArena="..tostring(inArena)
                                .." anchor="..tostring(arenaAnchor)
                                .." anchorDistance="..(arenaDistance<math.huge and string.format("%.1f",arenaDistance) or "unavailable")
                                .." liveBroli="..tostring(live~=nil)
                                .." hp="..tostring(liveHP and liveHP.current or "unavailable"))
                        end

                        if inArena and live and liveHP and liveHP.current>0 then
                            S.brolyNoBossSince=0
                            S.brolyRejoinPending=false
                            local freezeReady,freezeReason=S.startBrolyCombatFreeze(live)
                            if not freezeReady then
                                if freezeReason~="waiting for Broli to land" then
                                    addLog("BROLY V114 MOVEMENT FREEZE WARNING: "..tostring(freezeReason))
                                end
                                task.wait(0.2)
                            elseif root.Anchored then
                                if os.clock()-(S.brolyArenaLastWaitLogAt or 0)>=3 then
                                    S.brolyArenaLastWaitLogAt=os.clock()
                                    addLog("BROLY AUTO CONTROLLER WAIT: inside "..tostring(arenaAnchor)
                                        .." but HumanoidRootPart is anchored; no join retry will be sent")
                                end
                                task.wait(0.75)
                            else
                                addLog("BROLY AUTO CONTROLLER: live Broli confirmed inside BossArena; starting farm worker")
                                local started=startBrolyLoop()
                                if started then
                                    failedJoinAttempts=0
                                    task.wait(0.35)
                                else
                                    if S.brolyCombatFreeze and S.brolyCombatFreeze.boss==live then
                                        S.restoreBrolyCombatFreeze("farm start rejected; release freeze before retry")
                                    end
                                    local reason=tostring(S.brolyLoopLastStopReason or "start rejected; no stop reason")
                                    if isRetryablePositionFailure(reason) and failedPositionAttempts<maxPositionRetries then
                                        failedPositionAttempts=failedPositionAttempts+1
                                        S.brolyLoopLastStopReason=nil
                                        addLog(string.format("BROLY V114 AUTO CONTROLLER START RETRY: retry=%d/%d | reason=%s",
                                            failedPositionAttempts,maxPositionRetries,reason))
                                        task.wait(1.25)
                                    else
                                        S.brolyAutoEnabled=false
                                        S.brolyAutoGeneration=S.brolyAutoGeneration+1
                                        S.brolyRejoinPending=false
                                        if S.brolyAutoToggleSet then S.brolyAutoToggleSet(false) end
                                        addLog("BROLY AUTO CONTROLLER SUSPENDED AFTER START FAILURE: "..reason)
                                        addLog("BROLY AUTO CONTROLLER: retries exhausted or failure is not classified as transient; inspect the failure before restarting")
                                    end
                                end
                            end
                        elseif inArena and not live then
                            if S.brolyRejoinPending then
                                if os.clock()-(S.brolyLastJoinAttemptAt or 0)>=3 then
                                    S.brolyLastJoinAttemptAt=os.clock()
                                    addLog("BROLY AUTO CONTROLLER: previous boss ended or player respawned; requesting next-round join")
                                    local joined,joinReason=runBrolyJoinAttempt()
                                    if joined then
                                        S.brolyRejoinPending=false
                                        failedJoinAttempts=0
                                        addLog("BROLY AUTO CONTROLLER: next-round join confirmed; waiting for live Broli")
                                    else
                                        S.brolyRejoinPending=true
                                        failedJoinAttempts=failedJoinAttempts+1
                                        addLog("BROLY AUTO JOIN WAIT: next-round join failed; will retry: "..tostring(joinReason))
                                    end
                                end
                                task.wait(1)
                            else
                                if not S.brolyNoBossSince or S.brolyNoBossSince<=0 then
                                    S.brolyNoBossSince=os.clock()
                                    addLog("BROLY AUTO CONTROLLER: inside BossArena; waiting for live Broli (no repeat join)")
                                end
                                if os.clock()-(S.brolyArenaLastWaitLogAt or 0)>=5 then
                                    S.brolyArenaLastWaitLogAt=os.clock()
                                    addLog("BROLY AUTO CONTROLLER WAIT: inside "..tostring(arenaAnchor)
                                        .."; waiting for live Broli without rejoining")
                                end
                                task.wait(1)
                            end
                        else
                            S.brolyNoBossSince=0
                            if os.clock()-(S.brolyLastJoinAttemptAt or 0)>=3 then
                                S.brolyLastJoinAttemptAt=os.clock()
                                addLog("BROLY AUTO CONTROLLER: outside BossArena; starting native join attempt")
                                local joined,joinReason=runBrolyJoinAttempt()
                                if joined then
                                    S.brolyRejoinPending=false
                                    failedJoinAttempts=0
                                    addLog("BROLY AUTO CONTROLLER: join confirmed; waiting for live Broli")
                                else
                                    S.brolyRejoinPending=true
                                    failedJoinAttempts=failedJoinAttempts+1
                                    if os.clock()-(S.brolyAutoLastWaitLogAt or 0)>=4 then
                                        S.brolyAutoLastWaitLogAt=os.clock()
                                        addLog("BROLY AUTO JOIN WAIT: "..tostring(joinReason).." | attempt="..failedJoinAttempts)
                                    end
                                end
                            end
                            task.wait(1)
                        end
                    end
                end
            end)

            if not tickOK then
                consecutiveErrors=consecutiveErrors+1
                addLog("BROLY AUTO CONTROLLER TICK ERROR #"..tostring(consecutiveErrors)..": "..tostring(tickError))
                if consecutiveErrors>=3 then
                    S.brolyAutoEnabled=false
                    S.brolyAutoGeneration=S.brolyAutoGeneration+1
                    if S.brolyAutoToggleSet then S.brolyAutoToggleSet(false) end
                    addLog("BROLY AUTO CONTROLLER STOPPED: three consecutive worker errors")
                    break
                end
                task.wait(1)
            else
                consecutiveErrors=0
            end
        end

        addLog("BROLY AUTO CONTROLLER THREAD EXITED: generation "..tostring(generation))
    end

    local scheduleOK,scheduleError=pcall(function()
        task.spawn(function()
            local workerOK,workerError=pcall(controllerWorker)
            if not workerOK then
                S.brolyAutoEnabled=false
                S.brolyAutoGeneration=(tonumber(S.brolyAutoGeneration) or 0)+1
                if S.brolyAutoToggleSet then S.brolyAutoToggleSet(false) end
                addLog("BROLY AUTO CONTROLLER FATAL ERROR: "..tostring(workerError))
            end
        end)
    end)
    if not scheduleOK then
        S.brolyAutoEnabled=false
        if S.brolyAutoToggleSet then S.brolyAutoToggleSet(false) end
        addLog("BROLY AUTO CONTROLLER SCHEDULE ERROR: "..tostring(scheduleError))
    else
        addLog("BROLY AUTO CONTROLLER THREAD SCHEDULED: generation "..tostring(generation))
    end
end
    BROLY.scanBoss = scanBrolyBoss
    BROLY.scanArenaCoordinates = scanBrolyArenaCoordinates
    BROLY.setEnabled = setBrolyAutoEnabled
    BROLY.startLoop = function() setBrolyAutoEnabled(true) end
    BROLY.stopLoop = function() setBrolyAutoEnabled(false) end
    BROLY.scanInteractions = scanBrolyInteractions
    BROLY.samplePlayerHP = sampleBrolyPlayerHP
    BROLY.idleHoldTest = function() runBrolyIdleHoldTest(nil) end
    BROLY.range350Test = function() runBrolyIdleHoldTest(350) end
    BROLY.range500Test = function() runBrolyIdleHoldTest(500) end
    BROLY.stopIdleHoldTest = function()
        if not S.brolyIdleTestRestore then
            addLog("BROLY IDLE HOLD: no test is running")
            return
        end
        stopBrolyDamageMonitor("manual idle-test stop")
        restoreBrolyIdleHoldTest("manual stop")
    end
    BROLY.startReplicationTest = runBrolyReplicationDiagnostic
    BROLY.stopReplicationTest = stopBrolyReplicationDiagnostic
    BROLY.unanchoredNudgeTest = runBrolyUnanchoredNudgeProbe
    BROLY.unanchoredVerticalTest = runBrolyVerticalProbe
    BROLY.unanchoredLiftHoldTest = runBrolyVerticalLiftHoldProbe
    BROLY.physicsLiftTest = runBrolyPhysicsLiftProbe
    BROLY.stopNudgeTest = stopBrolyUnanchoredNudgeProbe
    BROLY.scanDamageSurface = scanBrolyDamageSurface
    BROLY.localFreezeTest = runBrolyLocalFreezeTest
    BROLY.restoreLocalFreeze = function() restoreBrolyLocalFreeze("manual restore") end
    BROLY.startAoETrace = startBrolyAoETrace
    BROLY.stopAoETrace = function() stopBrolyAoETrace("manual stop") end
-- ============ END DIMENSION 2 BROLY BOSS RECONNAISSANCE ============

end

local function kuramaCastX()
    local sent, method = tapExecutorKey(0x58, "X")
    if sent then
        addLog("KURAMA CAST: X key sent via " .. method)
        return true
    end
    addLog("KURAMA CAST FAILED: " .. method .. ". Check Delta key-input support.")
    return false
end

local function kuramaPressSlot5()
    local sent, method = tapExecutorKey(0x35, "5")
    addLog(sent and ("KURAMA EQUIP: key 5 sent via " .. method)
        or ("KURAMA EQUIP FAILED: " .. method))
    return sent
end

-- Brief aerial burst for equipped E/R/F special powers.
-- The player is positioned above the live boss, faces down, and is held in place
-- only for the three input taps. The normal close-range X/Palm cycle follows.
local function kuramaAerialSkillBurst(model, recordStats)
    if not S.kuramaAerialSkillsEnabled then return "skipped", 0 end

    local character = LP.Character
    local humanoid = getLocalHumanoid()
    local root = hrp()
    local boss = findKuramaBoss() or model
    local bossRoot = getKuramaRoot(boss)
    if not (character and humanoid and humanoid.Health > 0 and root and boss and bossRoot) then
        addLog("KURAMA AERIAL SKILLS: skipped; player or boss references unavailable")
        return "unavailable", 0
    end

    local height = math.max(50, math.min(400, tonumber(S.kuramaAerialHeight) or 150))
    local horizontalOffset = math.max(50, math.min(400, tonumber(S.kuramaAerialOffset) or 150))
    local keyGap = math.max(0.08, math.min(1.5, tonumber(S.kuramaAerialKeyGap) or 0.80))
    local originalAnchored = root.Anchored
    local originalAutoRotate = humanoid.AutoRotate
    local camera = Workspace.CurrentCamera
    local originalCameraType = camera and camera.CameraType or nil
    local originalCameraSubject = camera and camera.CameraSubject or nil
    local originalCameraCFrame = camera and camera.CFrame or nil
    local sentCount = 0
    local status = "complete"

    -- Horizontal offsets are relative to the live boss root. North is -Z in Roblox.
    -- The route deliberately moves around the boss rather than staying directly overhead.
    local skills = {
        {name = "E", keyCode = 0x45, direction = "NorthEast", x = 0.70710678, z = -0.70710678},
        {name = "R", keyCode = 0x52, direction = "West",      x = -1.0,       z = 0.0},
        {name = "F", keyCode = 0x46, direction = "SouthEast", x = 0.70710678, z = 0.70710678},
    }

    local function aimAndHold(skill)
        if LP.Character ~= character or not humanoid.Parent or humanoid.Health <= 0 then
            return false, "player_defeated"
        end
        local activeBoss = findKuramaBoss() or boss
        local activeBossRoot = getKuramaRoot(activeBoss)
        local activeRoot = hrp()
        if not (activeBoss and activeBoss.Parent and activeBossRoot and activeRoot and activeRoot.Parent) then
            return false, "boss_or_root_missing"
        end

        local offset = Vector3.new(skill.x * horizontalOffset, height, skill.z * horizontalOffset)
        local targetPosition = activeBossRoot.Position + offset
        local aimPoint = activeBossRoot.Position + Vector3.new(0, 0.5, 0)
        activeRoot.Anchored = true
        activeRoot.CFrame = CFrame.lookAt(targetPosition, aimPoint)
        activeRoot.AssemblyLinearVelocity = Vector3.zero
        activeRoot.AssemblyAngularVelocity = Vector3.zero

        if camera then
            camera.CameraType = Enum.CameraType.Scriptable
            local cameraPosition = targetPosition + Vector3.new(0, 18, 22)
            camera.CFrame = CFrame.lookAt(cameraPosition, activeBossRoot.Position)
        end
        return true, activeBoss, activeBossRoot, targetPosition
    end

    local ok, err = pcall(function()
        humanoid.AutoRotate = false
        addLog(string.format(
            "KURAMA AERIAL SKILLS: diagonal route | height=%.0f horizontal offset=%.0f | E=NorthEast -> R=West -> F=SouthEast | key gap=%.2fs",
            height, horizontalOffset, keyGap
        ))

        for index, skill in ipairs(skills) do
            if recordStats and not S.kuramaAuto then
                status = "cancelled"
                break
            end

            local poseOK, poseBoss, poseBossRoot, targetPosition = aimAndHold(skill)
            if not poseOK then
                status = poseBoss
                break
            end

            addLog(string.format(
                "KURAMA AERIAL POSITION: %s for %s at (%.0f, %.0f, %.0f); aiming at Kurama",
                skill.direction, skill.name, targetPosition.X, targetPosition.Y, targetPosition.Z
            ))
            task.wait(0.08)

            local hpBefore = readKuramaHealth(poseBoss)
            local sent, method = tapExecutorKey(skill.keyCode, skill.name)
            if not sent then
                addLog("KURAMA AERIAL SKILL FAILED: " .. skill.name .. " | " .. tostring(method))
                status = "input_failed"
                break
            end

            sentCount = sentCount + 1
            addLog("KURAMA AERIAL SKILL: " .. skill.name .. " fired from " .. skill.direction .. " via " .. tostring(method))

            -- Wait exactly the configured inter-key gap before moving to the next side.
            if index < #skills then
                task.wait(keyGap)
            else
                task.wait(0.12)
            end

            local hpAfter = readKuramaHealth(poseBoss)
            if recordStats then
                if hpBefore and hpAfter then
                    local damage = hpBefore.current - hpAfter.current
                    kuramaStatsRecordCast(damage, damage > 0, hpAfter.current)
                    if damage > 0 then
                        addLog(string.format(
                            "KURAMA AERIAL HIT: %s damage=%s HP=%s->%s",
                            skill.name, fmt(damage), fmt(hpBefore.current), fmt(hpAfter.current)
                        ))
                    else
                        addLog(string.format(
                            "KURAMA AERIAL HIT UNCONFIRMED: %s HP=%s->%s",
                            skill.name, fmt(hpBefore.current), fmt(hpAfter.current)
                        ))
                    end
                else
                    kuramaStatsRecordCast(nil, false, hpAfter and hpAfter.current or nil)
                    addLog("KURAMA AERIAL HIT UNCONFIRMED: " .. skill.name .. " boss HP unreadable")
                end
            end

            if hpAfter and hpAfter.current <= 0 then
                status = "boss_defeated"
                break
            end
        end
    end)

    -- Always release the temporary aerial hold and restore the player's camera.
    if root and root.Parent then
        pcall(function()
            root.Anchored = originalAnchored
            root.AssemblyLinearVelocity = Vector3.zero
            root.AssemblyAngularVelocity = Vector3.zero
        end)
    end
    if humanoid and humanoid.Parent then
        pcall(function() humanoid.AutoRotate = originalAutoRotate end)
    end
    if camera and camera.Parent then
        pcall(function()
            if originalCameraSubject then camera.CameraSubject = originalCameraSubject end
            if originalCameraCFrame then camera.CFrame = originalCameraCFrame end
            if originalCameraType then camera.CameraType = originalCameraType end
        end)
    end

    if not ok then
        addLog("KURAMA AERIAL SKILLS ERROR: " .. tostring(err))
        return "error", sentCount
    end
    if status == "complete" then
        addLog(string.format("KURAMA AERIAL SKILLS: diagonal sequence finished; %d/3 keys sent", sentCount))
    elseif status == "boss_defeated" then
        addLog("KURAMA AERIAL SKILLS: boss HP reached zero during E/R/F sequence")
    elseif status == "player_defeated" then
        addLog("KURAMA AERIAL SKILLS: player defeated during diagonal sequence")
    elseif status == "cancelled" then
        addLog("KURAMA AERIAL SKILLS: cancelled because unified Auto Boss Farm was switched OFF")
    end
    return status, sentCount
end

-- World Boss join-point discovery. OG AFS exposes the join action as an
-- in-world E interaction. Prefer a matching ProximityPrompt, but also inspect
-- world-space text labels in case the prompt's ActionText is only "E".
local function nearestWorldBasePart(node)
    local current = node
    while current and current ~= Workspace do
        if current:IsA("BasePart") then return current end
        current = current.Parent
    end
    local model = node and node:FindFirstAncestorOfClass("Model")
    if model then
        return model.PrimaryPart or model:FindFirstChildWhichIsA("BasePart", true)
    end
    return nil
end

local function isWorldBossJoinText(value)
    local low = tostring(value or ""):lower()
    local compact = low:gsub("[^%w]", "")
    local hasWorld = low:find("world", 1, true) ~= nil
    local hasBoss = low:find("boss", 1, true) ~= nil
    local hasJoin = low:find("join", 1, true) ~= nil
    local hasFight = low:find("fight", 1, true) ~= nil
    return (hasWorld and hasBoss and hasJoin)
        or compact:find("joinbossfight", 1, true) ~= nil
        or (hasJoin and hasBoss and hasFight)
end

local function getPromptBasePart(prompt)
    if not prompt then return nil end
    local ok, adornee = pcall(function() return prompt.Adornee end)
    if ok and adornee and adornee:IsA("BasePart") then return adornee end
    return nearestWorldBasePart(prompt)
end

local function getWorldBossJoinTargets()
    local descendants = Workspace:GetDescendants()
    local textByPart = {}
    local prompts = {}

    for _, inst in ipairs(descendants) do
        if inst:IsA("ProximityPrompt") then
            prompts[#prompts + 1] = inst
        elseif inst:IsA("TextLabel") or inst:IsA("TextButton") or inst:IsA("TextBox") then
            local part = nearestWorldBasePart(inst)
            if part then
                textByPart[part] = (textByPart[part] or "") .. " " .. tostring(inst.Text or "")
            end
        end
    end

    local candidates, seen = {}, {}
    local playerRoot = hrp()
    local function addCandidate(part, prompt, source, context)
        if not part or not part:IsA("BasePart") then return end
        local key = prompt or part
        if seen[key] then return end
        seen[key] = true
        local dist = playerRoot and (playerRoot.Position - part.Position).Magnitude or math.huge
        candidates[#candidates + 1] = {
            part = part, prompt = prompt, source = source,
            context = tostring(context or ""), distance = dist
        }
    end

    for _, prompt in ipairs(prompts) do
        local part = getPromptBasePart(prompt)
        local action = tostring(prompt.ActionText or "")
        local object = tostring(prompt.ObjectText or "")
        local path = ""
        pcall(function() path = prompt:GetFullName() end)
        local relatedText = part and textByPart[part] or ""
        local context = table.concat({action, object, path, relatedText or ""}, " ")
        if isWorldBossJoinText(context) then
            addCandidate(part, prompt, "ProximityPrompt", context)
        end
    end

    -- Text-only fallback for custom E prompts. Associate any matching world
    -- label with a nearby ProximityPrompt on the same part/model when possible.
    for part, text in pairs(textByPart) do
        local context = tostring(part.Name) .. " " .. text
        local model = part:FindFirstAncestorOfClass("Model")
        if model then context = context .. " " .. model.Name end
        if isWorldBossJoinText(context) then
            local relatedPrompt = nil
            for _, prompt in ipairs(prompts) do
                local promptPart = getPromptBasePart(prompt)
                if promptPart and (promptPart == part
                    or promptPart.Parent == part.Parent
                    or (model and promptPart:IsDescendantOf(model))) then
                    relatedPrompt = prompt
                    break
                end
            end
            addCandidate(part, relatedPrompt, relatedPrompt and "WorldBoss text + prompt" or "WorldBoss world text", context)
        end
    end

    table.sort(candidates, function(a, b) return a.distance < b.distance end)
    return candidates, #prompts, (function()
        local count = 0
        for _ in pairs(textByPart) do count = count + 1 end
        return count
    end)(), prompts
end

local function scanWorldBossJoin()
    addLog("== WORLD BOSS JOIN SCAN ==")
    local candidates, promptCount, textPartCount, prompts = getWorldBossJoinTargets()
    addLog(string.format("Workspace ProximityPrompts=%d world-text parts=%d matching targets=%d",
        promptCount, textPartCount, #candidates))

    for i, candidate in ipairs(candidates) do
        if i > 12 then
            addLog("...candidate list capped at 12")
            break
        end
        local prompt = candidate.prompt
        addLog(string.format("#%d %s source=%s distance=%s ActionText=%s ObjectText=%s part=%s pos=(%.1f,%.1f,%.1f)",
            i, candidate.part:GetFullName(), candidate.source,
            candidate.distance < math.huge and fmt(candidate.distance) or "?",
            prompt and tostring(prompt.ActionText) or "(none)",
            prompt and tostring(prompt.ObjectText) or "(none)",
            candidate.part.Name,
            candidate.part.Position.X, candidate.part.Position.Y, candidate.part.Position.Z))
    end

    if #candidates == 0 then
        addLog("WORLD BOSS JOIN: no exact match; nearby prompt diagnostics follow")
        local root = hrp()
        local samples = {}
        for _, prompt in ipairs(prompts) do
            local part = getPromptBasePart(prompt)
            local dist = root and part and (root.Position - part.Position).Magnitude or math.huge
            samples[#samples + 1] = {prompt = prompt, part = part, distance = dist}
        end
        table.sort(samples, function(a, b) return a.distance < b.distance end)
        for i = 1, math.min(15, #samples) do
            local item = samples[i]
            local prompt = item.prompt
            addLog(string.format("PROMPT #%d Action=%s Object=%s dist=%s path=%s",
                i, tostring(prompt.ActionText), tostring(prompt.ObjectText),
                item.distance < math.huge and fmt(item.distance) or "?",
                prompt:GetFullName()))
        end
    end
    return #candidates > 0
end

getBossArenaPlayerSpawnPart = function()
    local arena = Workspace:FindFirstChild("BossArena")
    local spawn = arena and arena:FindFirstChild("PlayerSpawn")
    if not spawn then return nil end
    if spawn:IsA("BasePart") then return spawn end
    return spawn:FindFirstChildWhichIsA("BasePart", true)
end

isPlayerAtBossArenaSpawn = function()
    local root = hrp()
    if not root then return false end
    local spawnPart = getBossArenaPlayerSpawnPart()
    if spawnPart and (root.Position - spawnPart.Position).Magnitude <= 180 then
        return true
    end
    return false
end

waitForWorldBossJoin = function(beforePosition, prompt, timeout)
    local finishAt = os.clock() + (timeout or 2.5)
    while os.clock() < finishAt do
        if isPlayerAtBossArenaSpawn() then
            return true, "Workspace.BossArena.PlayerSpawn"
        end
        local root = hrp()
        if root and beforePosition and (root.Position - beforePosition).Magnitude >= 200 then
            return true, "character moved to a new area"
        end
        if prompt and not prompt.Parent then
            return true, "join prompt removed after interaction"
        end
        task.wait(0.15)
    end
    return false, "no arena teleport or character transition detected"
end

local function runWorldBossJoinAttempt()
    S.kuramaPhase = "JOINING"
    kuramaStatsUpdateUI()
    if not S.kuramaJoinEquipSent then
        local equipped = kuramaPressSlot5()
        if equipped then S.kuramaJoinEquipSent = true end
        task.wait(0.25)
    end

    if isPlayerAtBossArenaSpawn() then
        local activeBoss = findKuramaBoss()
        local activeHP = activeBoss and readKuramaHealth(activeBoss)
        if activeBoss and activeHP and activeHP.current > 0 then
            addLog("KURAMA JOIN: already inside an active BossArena round; key 5 has been sent")
            kuramaSetStatus("Inside active boss arena | slot 5 equipped")
            return true
        end
        -- No live boss is active. Do not treat spawn proximity alone as a
        -- successful repeat join; continue to find and activate the join prompt.
    end

    local candidates = getWorldBossJoinTargets()
    local candidate = candidates[1]
    if not candidate then
        if os.clock() - (S.kuramaJoinLastNoTargetLog or 0) >= 6 then
            S.kuramaJoinLastNoTargetLog = os.clock()
            addLog("KURAMA JOIN: World Boss / Join Boss Fight prompt not found; use Scan Join for diagnostics")
        end
        if S.kuramaJoinStatusLabel and S.kuramaJoinStatusLabel.Parent then
            S.kuramaJoinStatusLabel.Text = "Waiting for World Boss join prompt..."
        end
        return false
    end

    local part, prompt = candidate.part, candidate.prompt
    local root = hrp()
    if not (part and part.Parent and root) then
        addLog("KURAMA JOIN: target part or player root temporarily missing; retrying")
        return false
    end

    local maxDistance = prompt and tonumber(prompt.MaxActivationDistance) or 10
    if not maxDistance or maxDistance <= 0 then maxDistance = 10 end
    local standOff = math.max(2, math.min(4, maxDistance - 1))
    local targetPosition = part.Position + part.CFrame.LookVector * standOff + Vector3.new(0, 1.5, 0)
    local beforeTeleport = root.Position

    local moveOK, moveErr = pcall(function()
        root.Anchored = false
        root.CFrame = CFrame.lookAt(targetPosition, part.Position)
        root.AssemblyLinearVelocity = Vector3.zero
        root.AssemblyAngularVelocity = Vector3.zero
    end)
    if not moveOK then
        addLog("KURAMA JOIN: teleport to join point failed: " .. tostring(moveErr))
        return false
    end

    task.wait(0.3)
    root = hrp()
    if not root then
        addLog("KURAMA JOIN: character root disappeared before E input; retrying")
        return false
    end
    local promptDistance = (root.Position - part.Position).Magnitude
    addLog(string.format("KURAMA JOIN: approached %s via %s; distance=%.1f MaxActivationDistance=%.1f",
        part:GetFullName(), candidate.source, promptDistance, maxDistance))

    local beforeInteract = root.Position
    local sent, method = tapExecutorKey(0x45, "E")
    if sent then
        addLog("KURAMA JOIN: E key sent via " .. method)
    else
        addLog("KURAMA JOIN: E key unavailable: " .. tostring(method))
    end

    local joined, joinSource = waitForWorldBossJoin(beforeInteract, prompt, 1.8)
    if not joined and prompt and type(fireproximityprompt) == "function" then
        local ok, err = pcall(function() fireproximityprompt(prompt) end)
        addLog(ok and "KURAMA JOIN: ProximityPrompt fallback fired; verifying" or
            ("KURAMA JOIN: ProximityPrompt fallback failed: " .. tostring(err)))
        joined, joinSource = waitForWorldBossJoin(beforeInteract, prompt, 2.0)
    end

    if joined then
        addLog("KURAMA JOIN CONFIRMED: " .. tostring(joinSource))
        -- Re-send slot 5 after the transition in case the join sequence refreshed
        -- the character's selected special.
        kuramaPressSlot5()
        S.kuramaJoinEquipSent = true
        if S.kuramaJoinStatusLabel and S.kuramaJoinStatusLabel.Parent then
            S.kuramaJoinStatusLabel.Text = "Joined boss fight | slot 5 equipped"
        end
        kuramaSetPhase("WAITING_FOR_BOSS", "Joined | waiting for live Kurama")
        return true
    end

    addLog("KURAMA JOIN UNCONFIRMED: " .. tostring(joinSource) .. "; unified controller will retry")
    if S.kuramaJoinStatusLabel and S.kuramaJoinStatusLabel.Parent then
        S.kuramaJoinStatusLabel.Text = "Join not confirmed | retrying..."
    end
    return false
end

local function kuramaEmergencyCheck()
    local hp, maximum = readLocalHealth()
    local threshold = math.max(0, math.min(90, tonumber(S.kuramaStopHPPercent) or 0))
    -- A value of 0 disables the percentage-based emergency stop. The separate
    -- player-defeated check at 0 HP remains active in runKuramaCycle().
    if hp == nil or maximum == nil or maximum <= 0 or threshold <= 0 then
        return false, hp, maximum
    end
    local percent = hp / maximum * 100
    if percent <= threshold then
        addLog(string.format("KURAMA EMERGENCY STOP: player HP %.1f%% is at/below %.1f%%", percent, threshold))
        return true, hp, maximum
    end
    return false, hp, maximum
end

local function kuramaDisarmRepeat(reason)
    S.kuramaRepeatPending = false
    S.kuramaJoinedAwaitingBoss = false
    S.kuramaJoinConfirmedAt = 0
    S.kuramaAutoJoin = false
    S.kuramaMasterEnabled = false
    S.kuramaPhase = "STOPPED"
    if S.kuramaJoinToggleSet then S.kuramaJoinToggleSet(false) end
    if S.kuramaMasterToggleSet then S.kuramaMasterToggleSet(false) end
    addLog("KURAMA REPEAT DISARMED: " .. tostring(reason))
    kuramaStatsUpdateUI()
end

-- A death ends the current combat cycle, not the user's repeat-farm session.
-- The persistent controller waits for a different, fully loaded character,
-- re-equips slot 5, and explicitly rejoins the World Boss arena.
local function kuramaHandlePlayerDefeat(reason, deadCharacter)
    if S.kuramaRespawnPending then return true end

    S.kuramaAuto = false
    stopKuramaEvasion()
    if S.kuramaMasterEnabled and S.kuramaRepeatPending and S.kuramaAutoJoin then
        S.kuramaRespawnPending = true
        S.kuramaDeadCharacter = deadCharacter or LP.Character
        S.kuramaRespawnCharacter = nil
        S.kuramaRespawnCharacterAt = 0
        S.kuramaRespawnLastLogAt = 0
        S.kuramaMustRejoinAfterRespawn = true
        S.kuramaJoinedAwaitingBoss = false
        S.kuramaJoinConfirmedAt = 0
        S.kuramaJoinEquipSent = false
        if KS.currentFightStartedAt and KS.currentFightStartedAt > 0 and kuramaStatsFinishFight then
            kuramaStatsFinishFight("player defeated", false, KS.currentFightLastBossHP)
        end
        kuramaSetPhase("WAITING_FOR_RESPAWN", "Player defeated | auto farm armed, waiting for respawn...")
        addLog("KURAMA RESPAWN: " .. tostring(reason or "player defeated")
            .. "; unified Auto Boss Farm remains ON and will resume after respawn")
        kuramaStatsUpdateUI()
        return true
    end

    -- Preserve the old one-shot behavior when unified repeat mode is not armed.
    kuramaDisarmRepeat(reason or "player defeated")
    if S.kuramaToggleSet then S.kuramaToggleSet(false) end
    kuramaSetStatus("Stopped: player defeated")
    return false
end

local kuramaWatchedHumanoids = setmetatable({}, {__mode = "k"})
local function watchKuramaCharacter(character)
    if not character then return end
    task.spawn(function()
        local hum = character:FindFirstChildOfClass("Humanoid")
            or character:WaitForChild("Humanoid", 12)
        if not hum or kuramaWatchedHumanoids[hum] then return end
        kuramaWatchedHumanoids[hum] = true
        local connection = hum.Died:Connect(function()
            if S.kuramaMasterEnabled and S.kuramaRepeatPending and S.kuramaAutoJoin then
                kuramaHandlePlayerDefeat("Humanoid.Died", character)
            end
        end)
        CONNS[#CONNS + 1] = connection
    end)
end

watchKuramaCharacter(LP.Character)
CONNS[#CONNS + 1] = LP.CharacterAdded:Connect(function(character)
    if S.kuramaRespawnPending then
        S.kuramaRespawnCharacter = character
        S.kuramaRespawnCharacterAt = os.clock()
        addLog("KURAMA RESPAWN: new character spawned; waiting for Humanoid and root")
    end
    watchKuramaCharacter(character)
end)

local function kuramaPauseForNextRound(reason)
    S.kuramaAuto = false
    stopKuramaEvasion()
    S.kuramaJoinedAwaitingBoss = false
    S.kuramaJoinConfirmedAt = 0
    S.kuramaJoinEquipSent = false
    local confirmedKill = tostring(reason):lower():find("reached zero", 1, true) ~= nil
        or tostring(reason):lower():find("boss defeated", 1, true) ~= nil
    local finalBoss = findKuramaBoss()
    local finalSnapshot = nil
    -- Never backfill against a newly spawned boss instance from the next round.
    if finalBoss and finalBoss == KS.lastBossRef then
        finalSnapshot = readKuramaHealth(finalBoss)
    end
    kuramaStatsFinishFight(reason, confirmedKill, finalSnapshot and finalSnapshot.current)
    if S.kuramaAutoJoin and S.kuramaRepeatPending and S.kuramaMasterEnabled then
        kuramaSetPhase("WAITING_FOR_NEXT_ROUND", "Boss round ended | auto-rejoin armed")
        addLog("KURAMA AUTO LOOP: " .. tostring(reason) .. "; unified controller remains armed and will rejoin")
    else
        S.kuramaRepeatPending = false
        S.kuramaMasterEnabled = false
        S.kuramaPhase = "STOPPED"
        if S.kuramaToggleSet then S.kuramaToggleSet(false) end
        kuramaSetStatus("Boss round ended | automation stopped")
        addLog("KURAMA: " .. tostring(reason) .. "; repeat mode is not armed")
    end
    kuramaStatsUpdateUI()
end

local function kuramaGetLiveBoss()
    local boss = findKuramaBoss()
    if not boss or not boss.Parent then return nil end
    local hp = readKuramaHealth(boss)
    if hp and hp.current > 0 then return boss, hp end
    return nil, hp
end

local function kuramaStartCycleForLiveBoss()
    local boss, hp = kuramaGetLiveBoss()
    if not boss then return false end

    S.kuramaJoinedAwaitingBoss = false
    S.kuramaJoinConfirmedAt = 0
    S.kuramaBossMissingSince = 0
    if not S.kuramaJoinEquipSent then
        if not kuramaPressSlot5() then
            addLog("KURAMA AUTO LOOP: slot 5 input unavailable; join/farm controller will retry")
            return false
        end
        S.kuramaJoinEquipSent = true
        task.wait(0.25)
    end
    kuramaStatsBeginFight(boss, hp)
    S.kuramaAuto = true
    S.kuramaPhase = "FIGHTING"
    if S.kuramaToggleSet then S.kuramaToggleSet(true) end
    kuramaSetStatus("Live Kurama detected | Palm Rotation cycle starting")
    addLog("KURAMA AUTO LOOP: live boss detected; slot 5 equipped and Palm Rotation resumed")
    addLog("KURAMA AUTO LOOP: boss HP=" .. fmt(hp.current) .. "/" .. fmt(hp.maximum))
    kuramaStatsUpdateUI()
    return true
end

local function runKuramaCycle()
    if not S.kuramaAuto then return end
    S.kuramaPhase = "FIGHTING"
    local cycleCharacter = LP.Character

    local aliveHP = select(1, readLocalHealth())
    local startingHumanoid = getLocalHumanoid()
    if (aliveHP ~= nil and aliveHP <= 0) or not startingHumanoid or not cycleCharacter then
        kuramaHandlePlayerDefeat("player defeated before combat cycle", cycleCharacter)
        return
    end

    local boss = findKuramaBoss()
    if not boss or not boss.Parent then
        if S.kuramaAutoJoin and S.kuramaRepeatPending and S.kuramaMasterEnabled then
            if not S.kuramaBossMissingSince or S.kuramaBossMissingSince <= 0 then S.kuramaBossMissingSince = os.clock() end
            if os.clock() - S.kuramaBossMissingSince >= 4 then
                addLog("KURAMA AUTO LOOP: boss model absent; handing control to unified join controller")
                S.kuramaAuto = false
                stopKuramaEvasion()
                S.kuramaJoinedAwaitingBoss = false
                S.kuramaJoinEquipSent = false
                kuramaSetPhase("WAITING_FOR_NEXT_ROUND", "Boss absent | auto-join scanning")
            else
                kuramaSetPhase("CHECKING_BOSS", "Checking boss spawn...")
            end
            if os.clock() - (S.kuramaNoBossLogAt or 0) > 8 then
                addLog("KURAMA AUTO LOOP: waiting for next join / boss spawn")
                S.kuramaNoBossLogAt = os.clock()
            end
        else
            kuramaSetPhase("WAITING_FOR_BOSS", "Waiting for Kurama...")
        end
        task.wait(0.4)
        return
    end
    S.kuramaBossMissingSince = 0

    local bossRoot = getKuramaRoot(boss)
    local bossBefore = readKuramaHealth(boss)
    local playerBefore = select(1, readLocalHealth())
    if not bossRoot then
        addLog("KURAMA: boss root temporarily unavailable; retrying")
        task.wait(0.35)
        return
    end
    kuramaStatsBeginFight(boss, bossBefore)
    kuramaStatsSamplePlayerHP(playerBefore)

    local shouldStop = kuramaEmergencyCheck()
    if shouldStop then
        S.kuramaAuto = false
        kuramaDisarmRepeat("player HP emergency threshold")
        if S.kuramaToggleSet then S.kuramaToggleSet(false) end
        kuramaSetStatus("Emergency stop")
        return
    end

    if S.kuramaAerialSkillsEnabled then
        kuramaSetPhase("ATTACKING", "Aerial burst E/R/F...")
        local aerialStatus, aerialCount = kuramaAerialSkillBurst(boss, true)
        if aerialStatus == "player_defeated" or LP.Character ~= cycleCharacter
            or not getLocalHumanoid() or getLocalHumanoid().Health <= 0 then
            kuramaHandlePlayerDefeat("player defeated during aerial E/R/F burst", cycleCharacter)
            return
        end
        if aerialStatus == "boss_defeated" then
            kuramaPauseForNextRound("boss HP reached zero during aerial E/R/F burst")
            return
        end
        if not S.kuramaAuto then return end
        boss = findKuramaBoss() or boss
        bossBefore = readKuramaHealth(boss) or bossBefore
        if bossBefore and bossBefore.current <= 0 then
            addLog("KURAMA DEFEATED: boss HP reached zero during aerial E/R/F burst")
            kuramaPauseForNextRound("boss HP reached zero during aerial E/R/F burst")
            return
        end
        addLog("KURAMA: aerial burst phase ended; returning to close-range Palm Rotation position")
    end

    kuramaSetPhase("ATTACKING", "Approaching Kurama...")
    if not moveToKuramaAttackPosition(boss) then
        addLog("KURAMA: failed to move into attack position; retrying")
        task.wait(0.4)
        return
    end

    if not kuramaCastX() then
        S.kuramaAuto = false
        kuramaDisarmRepeat("X input unavailable")
        if S.kuramaToggleSet then S.kuramaToggleSet(false) end
        kuramaSetStatus("Stopped: X input unavailable")
        return
    end

    local castAt = os.clock()
    local castDelay = math.max(0.2, tonumber(S.kuramaCastDelay) or 1.5)
    task.wait(castDelay)
    local characterAfterCast = LP.Character
    local humanoidAfterCast = getLocalHumanoid()
    if characterAfterCast ~= cycleCharacter or not humanoidAfterCast or humanoidAfterCast.Health <= 0 then
        kuramaHandlePlayerDefeat("player defeated during cast", cycleCharacter)
        return
    end
    local latestBoss = findKuramaBoss() or boss
    local bossAfter = readKuramaHealth(latestBoss)
    if bossBefore and bossAfter then
        local damage = bossBefore.current - bossAfter.current
        kuramaStatsRecordCast(damage, damage > 0, bossAfter.current)
        if damage > 0 then
            addLog(string.format("KURAMA HIT CONFIRMED: damage=%s HP=%s->%s", fmt(damage), fmt(bossBefore.current), fmt(bossAfter.current)))
        else
            addLog(string.format("KURAMA HIT UNCONFIRMED: HP=%s->%s source=%s", fmt(bossBefore.current), fmt(bossAfter.current), bossAfter.source))
        end
        if bossAfter.current <= 0 then
            addLog("KURAMA DEFEATED: displayed boss HP reached zero")
            kuramaPauseForNextRound("boss HP reached zero")
            return
        end
    else
        kuramaStatsRecordCast(nil, false, bossAfter and bossAfter.current or nil)
        addLog("KURAMA HIT: boss HP could not be read before/after X")
    end
    kuramaStatsSamplePlayerHP(select(1, readLocalHealth()))

    if not S.kuramaAuto then return end
    if not startKuramaDodge(latestBoss) then
        -- A transient no-floor/no-safe-corner condition is retryable. Do not
        -- disarm repeat mode merely because one destination failed validation.
        addLog("KURAMA DODGE: route initialized without an immediate landing; will retry validated corners")
    end

    local fallbackCooldown = math.max(1, math.min(120, tonumber(S.kuramaCooldown) or 12))
    local detectedCooldown, cooldownMode = getKuramaCooldownPlan()
    local minimumCooldownUntil = castAt + fallbackCooldown
    local finishAt
    if cooldownMode == "ui" then
        finishAt = math.max(minimumCooldownUntil, os.clock() + detectedCooldown)
    else
        finishAt = minimumCooldownUntil
    end
    local lastPlayerHP = select(1, readLocalHealth())
    local lastSecond = -1
    local lastDistanceLog = 0
    local nextCooldownScanAt = os.clock() + 0.35
    local uiMissingSince = nil
    local prematureReadyLogged = false
    kuramaSetPhase("EVADING_COOLDOWN", string.format(
        "Escape route | minimum cooldown %.1fs (%s)",
        fallbackCooldown, cooldownMode == "ui" and "UI + minimum guard" or "fallback guard"
    ))
    addLog(string.format(
        "KURAMA COOLDOWN GUARD: cannot return to attack position before %.2fs after X (deadline in %.2fs)",
        fallbackCooldown, math.max(0, minimumCooldownUntil - os.clock())
    ))

    while S.kuramaAuto do
        local currentCharacter = LP.Character
        local currentHumanoid = getLocalHumanoid()
        if currentCharacter ~= cycleCharacter or not currentHumanoid or currentHumanoid.Health <= 0 then
            kuramaHandlePlayerDefeat("player defeated during cooldown", cycleCharacter)
            break
        end

        local liveBoss = findKuramaBoss()
        if not liveBoss or not liveBoss.Parent then
            addLog("KURAMA AUTO LOOP: boss model removed during cooldown")
            kuramaPauseForNextRound("boss model removed during cooldown")
            break
        end
        boss = liveBoss
        local cooldownBossHP = readKuramaHealth(boss)
        if cooldownBossHP and cooldownBossHP.current <= 0 then
            addLog("KURAMA DEFEATED: boss HP reached zero during cooldown")
            kuramaPauseForNextRound("boss HP reached zero during cooldown")
            break
        end

        local now = os.clock()
        if S.kuramaCooldownAuto and now >= nextCooldownScanAt then
            nextCooldownScanAt = now + 0.35
            local cooldownInfo = scanPalmRotationCooldownUI(false)
            if cooldownInfo then
                uiMissingSince = nil
                if cooldownInfo.ready then
                    if now >= minimumCooldownUntil then
                        finishAt = now
                        cooldownMode = "ui-confirmed"
                    else
                        finishAt = math.max(finishAt, minimumCooldownUntil)
                        cooldownMode = "fallback-guarded"
                        if not prematureReadyLogged then
                            prematureReadyLogged = true
                            addLog(string.format(
                                "KURAMA COOLDOWN GUARD: ignored early Ready signal; %.2fs minimum lockout remains",
                                math.max(0, minimumCooldownUntil - now)
                            ))
                        end
                    end
                elseif cooldownInfo.remaining ~= nil then
                    -- A timer may extend the lockout, never shorten the configured
                    -- cast-relative minimum. This prevents stale/early UI values
                    -- from pulling the character back into Kurama.
                    finishAt = math.max(minimumCooldownUntil, now + cooldownInfo.remaining)
                    cooldownMode = "ui-guarded"
                end
            elseif cooldownMode == "ui" or cooldownMode == "ui-guarded" or cooldownMode == "ui-confirmed" then
                if not uiMissingSince then uiMissingSince = now end
                if now - uiMissingSince >= 1.5 then
                    cooldownMode = "fallback-guarded"
                    finishAt = math.max(now, minimumCooldownUntil)
                    addLog(string.format(
                        "KURAMA COOLDOWN: exact Palm timer disappeared; holding until cast-relative %.1fs minimum",
                        fallbackCooldown
                    ))
                end
            end
        end

        local remaining = math.max(0, finishAt - now)
        if remaining <= 0 then break end
        local second = math.ceil(remaining)
        if second ~= lastSecond then
            lastSecond = second
            local modeLabel = (cooldownMode == "ui" or cooldownMode == "ui-guarded" or cooldownMode == "ui-confirmed")
                and "UI+min" or "min-lockout"
            kuramaSetStatus(string.format("Escape | Palm Rotation in %ds [%s]", second, modeLabel))
        end

        local dodgeOK, distance, refreshedBoss = updateKuramaDodge(boss)
        if refreshedBoss and refreshedBoss ~= boss then boss = refreshedBoss end
        if dodgeOK == false then
            addLog("KURAMA DODGE: player Humanoid is defeated; preserving repeat controller")
            kuramaHandlePlayerDefeat("player defeated during dodge", cycleCharacter)
            break
        end
        if distance and os.clock() - lastDistanceLog >= 2 then
            lastDistanceLog = os.clock()
            addLog(string.format("KURAMA DODGE: actual distance %.1f studs from live boss", distance))
        end

        local playerNow = select(1, readLocalHealth())
        if playerNow and lastPlayerHP and playerNow < lastPlayerHP then
            addLog(string.format("KURAMA DODGE DAMAGE: player HP %s->%s (lost %s)", fmt(lastPlayerHP), fmt(playerNow), fmt(lastPlayerHP - playerNow)))
        end
        if playerNow then lastPlayerHP = playerNow end
        kuramaStatsSamplePlayerHP(playerNow)

        local emergency = kuramaEmergencyCheck()
        if emergency then
            S.kuramaAuto = false
            kuramaDisarmRepeat("player HP emergency threshold during dodge")
            if S.kuramaToggleSet then S.kuramaToggleSet(false) end
            kuramaSetStatus("Emergency stop")
            break
        end
        task.wait(0.12)
    end

    stopKuramaEvasion()
    if S.kuramaAuto then
        local playerAfter = select(1, readLocalHealth())
        kuramaStatsSamplePlayerHP(playerAfter)
        if playerBefore and playerAfter then
            addLog(string.format("KURAMA CYCLE: player HP start=%s now=%s", fmt(playerBefore), fmt(playerAfter)))
        end
        addLog("KURAMA: cooldown complete; next Palm Rotation cycle")
        kuramaSetPhase("FIGHTING", "Cooldown complete | next Palm Rotation")
        task.wait(0.15)
    end
end

task.spawn(function()
    while true do
        if S.kuramaAuto and not S.kuramaBusy then
            S.kuramaBusy = true
            local ok, err = pcall(runKuramaCycle)
            S.kuramaBusy = false
            if not ok then
                addLog("KURAMA ERROR: " .. tostring(err))
                S.kuramaAuto = false
                stopKuramaEvasion()
                S.kuramaRuntimeErrorCount = (S.kuramaRuntimeErrorCount or 0) + 1
                if S.kuramaRespawnPending and S.kuramaMasterEnabled and S.kuramaRepeatPending then
                    kuramaSetPhase("WAITING_FOR_RESPAWN", "Auto farm ON | waiting for respawn...")
                    addLog("KURAMA RECOVERY: death detected; waiting for respawn instead of disarming")
                elseif S.kuramaMasterEnabled and S.kuramaRepeatPending and S.kuramaRuntimeErrorCount < 4 then
                    S.kuramaPhase = "RECOVERING"
                    kuramaSetStatus("Recovering after runtime error...")
                    addLog("KURAMA RECOVERY: keeping unified controller armed; retry " .. tostring(S.kuramaRuntimeErrorCount) .. "/3")
                else
                    kuramaDisarmRepeat("runtime error limit reached or controller not armed")
                    if S.kuramaToggleSet then S.kuramaToggleSet(false) end
                    kuramaSetStatus("Stopped: repeated error")
                end
            else
                S.kuramaRuntimeErrorCount = 0
            end
        else
            task.wait(0.25)
        end
    end
end)


-- Persistent repeat controller: join, wait for a live Kurama, farm, then rejoin after defeat.
task.spawn(function()
    while true do
        if S.kuramaMasterEnabled and S.kuramaAutoJoin and S.kuramaRepeatPending and not S.kuramaAuto and not S.kuramaJoinBusy then
            S.kuramaJoinBusy = true
            local ok, action = pcall(function()
                -- After death, wait for an entirely new character with a living
                -- HumanoidRootPart. Do not start movement or boss combat while the
                -- old character is dead or the new character is still loading.
                if S.kuramaRespawnPending then
                    local character = LP.Character
                    local hum = character and character:FindFirstChildOfClass("Humanoid")
                    local root = character and character:FindFirstChild("HumanoidRootPart")
                    local isNewCharacter = character and character ~= S.kuramaDeadCharacter
                    if not (isNewCharacter and hum and hum.Health > 0 and root and root:IsA("BasePart")) then
                        if os.clock() - (S.kuramaRespawnLastLogAt or 0) >= 5 then
                            S.kuramaRespawnLastLogAt = os.clock()
                            kuramaSetPhase("WAITING_FOR_RESPAWN", "Auto farm ON | waiting for respawn...")
                            addLog("KURAMA RESPAWN: waiting for new living character; repeat controller remains armed")
                        end
                        return "waiting_for_respawn"
                    end

                    local readyAt = S.kuramaRespawnCharacterAt or 0
                    if readyAt > 0 and os.clock() - readyAt < 0.9 then
                        task.wait(0.9 - (os.clock() - readyAt))
                    else
                        task.wait(0.25)
                    end
                    if LP.Character ~= character then return "waiting_for_respawn" end
                    hum = character:FindFirstChildOfClass("Humanoid")
                    root = character:FindFirstChild("HumanoidRootPart")
                    if not (hum and hum.Health > 0 and root and root:IsA("BasePart")) then
                        return "waiting_for_respawn"
                    end

                    S.kuramaRespawnPending = false
                    S.kuramaDeadCharacter = nil
                    S.kuramaRespawnCharacter = nil
                    S.kuramaRespawnCharacterAt = 0
                    S.kuramaRespawnLastLogAt = 0
                    S.kuramaMustRejoinAfterRespawn = true
                    S.kuramaJoinedAwaitingBoss = false
                    S.kuramaJoinConfirmedAt = 0
                    S.kuramaJoinEquipSent = false
                    kuramaSetPhase("RESPAWNED_REJOINING", "Respawned | rejoining World Boss...")
                    addLog("KURAMA RESPAWN: new character is alive; re-equipping slot 5 and resuming auto farm")
                    return "respawn_ready"
                end

                -- A respawn must perform a fresh join interaction before combat
                -- resumes, even if a stale boss model remains in Workspace.
                if S.kuramaMustRejoinAfterRespawn then
                    kuramaSetPhase("JOINING", "Respawned | rejoining World Boss...")
                    local joinedAfterRespawn = runWorldBossJoinAttempt()
                    if not joinedAfterRespawn then return "respawn_join_retry" end
                    S.kuramaMustRejoinAfterRespawn = false
                    S.kuramaJoinedAwaitingBoss = true
                    S.kuramaJoinConfirmedAt = os.clock()
                    S.kuramaJoinWaitLogAt = 0
                    addLog("KURAMA RESPAWN: World Boss rejoin confirmed; waiting for live Kurama")
                    if kuramaStartCycleForLiveBoss() then return "cycle_started" end
                    return "respawn_joined"
                end

                -- If a live boss already exists, start combat directly instead of
                -- walking back to the join prompt unnecessarily.
                local liveBoss = kuramaGetLiveBoss()
                if liveBoss then
                    if kuramaStartCycleForLiveBoss() then return "cycle_started" end
                end

                if S.kuramaJoinedAwaitingBoss then
                    local waitFor = math.max(8, (tonumber(S.kuramaJoinInterval) or 4) * 3)
                    if os.clock() - (S.kuramaJoinConfirmedAt or 0) < waitFor then
                        if os.clock() - (S.kuramaJoinWaitLogAt or 0) >= 5 then
                            S.kuramaJoinWaitLogAt = os.clock()
                            addLog("KURAMA AUTO LOOP: joined; waiting for next live boss to spawn")
                        end
                        kuramaSetPhase("WAITING_FOR_BOSS", "Joined | waiting for next Kurama...")
                        return "waiting_for_boss"
                    end
                    addLog("KURAMA AUTO LOOP: no live boss appeared after join; retrying World Boss interaction")
                    S.kuramaJoinedAwaitingBoss = false
                    S.kuramaJoinConfirmedAt = 0
                    S.kuramaJoinEquipSent = false
                end

                kuramaSetPhase("JOINING", "Finding World Boss join prompt...")
                local joined = runWorldBossJoinAttempt()
                if joined then
                    S.kuramaJoinedAwaitingBoss = true
                    S.kuramaJoinConfirmedAt = os.clock()
                    S.kuramaJoinWaitLogAt = 0
                    addLog("KURAMA AUTO LOOP: join confirmed; waiting for live Kurama")
                    if kuramaStartCycleForLiveBoss() then
                        return "cycle_started"
                    end
                    return "joined_waiting"
                end
                return "retry"
            end)
            S.kuramaJoinBusy = false

            if not ok then
                addLog("KURAMA AUTO JOIN ERROR: " .. tostring(action) .. "; repeat controller will retry")
            elseif action == "cycle_started" then
                addLog("KURAMA AUTO LOOP: Palm Rotation farming resumed")
            end
            local retryDelay = math.max(2, tonumber(S.kuramaJoinInterval) or 4)
            if action == "waiting_for_respawn" or action == "respawn_ready" then
                retryDelay = 0.5
            elseif action == "respawn_join_retry" then
                retryDelay = 1.5
            elseif action == "respawn_joined" then
                retryDelay = 0.75
            end
            task.wait(retryDelay)
        else
            task.wait(0.3)
        end
    end
end)

-- ============ END KURAMA PALM ROTATION CYCLE ============


-- ============ END SPAWNED MOB DIAGNOSTICS ============'' '


local farmAcc = 0
RunService.Heartbeat:Connect(function(dt)
    if not S.farmOn or S.questAuto or S.caseAuto or S.fruitAuto or S.mobAuto or S.kuramaAuto or S.kuramaAutoJoin or S.brolyAutoEnabled then
        farmAcc = 0
        return
    end
    farmAcc = farmAcc + dt
    if farmAcc < S.farmInterval then return end
    farmAcc = 0
    pcall(farmOnce)
end)

local function findNPC(name)
    local npcs = Workspace:FindFirstChild("NPCs")
    if not npcs then return nil end
    return npcs:FindFirstChild(name)
end

local function npcPosition(npc)
    if not npc then return nil end
    local r = npc:FindFirstChild("HumanoidRootPart") or npc.PrimaryPart
    if r and r:IsA("BasePart") then return r.Position end
    for _, d in ipairs(npc:GetDescendants()) do
        if d:IsA("BasePart") then return d.Position end
    end
    return nil
end

local function interactNPCByName(name)
    local npc = findNPC(name)
    if not npc then addLog("NPC not found: " .. name); return false end
    local pos = npcPosition(npc)
    if not pos then addLog(name .. " no position"); return false end
    local h = hrp()
    if not h then return false end
    h.Anchored = false
    h.CFrame = CFrame.new(pos + Vector3.new(0, 0, 5))
    task.wait(0.35)

    local promptFired = false
    local t0 = os.clock()
    while os.clock() - t0 < 2.0 and not promptFired do
        for _, d in ipairs(npc:GetDescendants()) do
            if d:IsA("ProximityPrompt") then
                local ok = pcall(function() fireproximityprompt(d) end)
                if ok then addLog(name .. " prompt fired"); promptFired = true end
            elseif d:IsA("ClickDetector") then
                local ok = pcall(function() fireclickdetector(d) end)
                if ok then addLog(name .. " click fired"); promptFired = true end
            end
        end
        if not promptFired then task.wait(0.15) end
    end

    if not promptFired then
        local rsp = ReplicatedStorage:FindFirstChild("RSPackage")
        local rem = rsp and rsp:FindFirstChild("Remotes")
        local io = rem and rem:FindFirstChild("InteractiveObjects")
        local rf = io and io:FindFirstChild("RemoteFunction")
        if rf and rf:IsA("RemoteFunction") then
            for _, args in ipairs({{name}, {"Talk", name}, {"Interact", name}, {"TalkTo", name}}) do
                pcall(function() rf:InvokeServer(table.unpack(args)) end)
            end
            addLog("tried InteractiveObjects.RF with " .. name)
        end
        local cam = Workspace.CurrentCamera
        local vp = (cam and cam.ViewportSize) or Vector2.new(800, 600)
        pcall(function()
            VirtualUser:CaptureController()
            VirtualUser:Button1Down(Vector2.new(vp.X / 2, vp.Y / 2))
            task.wait(0.05)
            VirtualUser:Button1Up(Vector2.new(vp.X / 2, vp.Y / 2))
        end)
    end
    return promptFired
end

task.spawn(function()
    while true do
        if S.boomOn and not S.questAuto and not S.caseAuto and not S.fruitAuto and not S.mobAuto and not S.kuramaAuto and not S.kuramaAutoJoin and not S.brolyAutoEnabled then
            pcall(interactNPCByName, "Boom")
            task.wait(S.boomInterval)
        else
            task.wait(0.3)
        end
    end
end)

local function isShown(d)
    local p = d
    while p do
        if p:IsA("GuiObject") and not p.Visible then return false end
        if p:IsA("LayerCollector") then return p.Enabled end
        p = p.Parent
    end
    return false
end

-- Collect every visible quest text object, excluding this panel.
local function collectQuestTexts()
    local pg = LP:FindFirstChild("PlayerGui")
    local out = {}
    if not pg then return out end
    for _, d in ipairs(pg:GetDescendants()) do
        if (d:IsA("TextLabel") or d:IsA("TextButton") or d:IsA("TextBox"))
            and not (S.gui and d:IsDescendantOf(S.gui)) and isShown(d) then
            local txt = tostring(d.Text or "")
            txt = txt:gsub("<[^>]->", "")
            txt = txt:gsub("[%c]", " ")
            txt = txt:gsub("%s+", " ")
            if #txt > 2 and #txt < 300 then
                out[#out + 1] = {text = txt, path = d:GetFullName()}
            end
        end
    end
    return out
end

-- Parses quest text such as:
-- "Train 1B Physical Strength 277.2k/1B"
-- The displayed progress fraction is authoritative when present.
local function parseQuestTexts(texts)
    local entries, seen, source = {}, {}, nil
    local killTarget = nil

    local function add(stat, target, progress)
        local key = stat .. ":" .. tostring(target or 0)
        local existing = seen[key]
        if not existing then
            local entry = {stat = stat, target = target, progress = progress}
            seen[key] = entry
            entries[#entries + 1] = entry
        elseif progress ~= nil then
            existing.progress = progress
        end
    end

    for _, t in ipairs(texts) do
        local original = tostring(t.text or "")
        local low = original:lower()
        local trainPos = low:find("train", 1, true)

        if trainPos then
            local after = original:sub(trainPos + 5)
            local lowAfter = after:lower()
            local displayedProgress, displayedTarget = parseProgressPair(after)

            for _, pat in ipairs(STAT_ALIASES) do
                local needle, stat = pat[1], pat[2]
                local pos = 1
                while true do
                    local i, j = lowAfter:find(needle, pos, true)
                    if not i then break end
                    local beforeC = i > 1 and lowAfter:sub(i - 1, i - 1) or " "
                    local afterC = j < #lowAfter and lowAfter:sub(j + 1, j + 1) or " "
                    local validStart = not beforeC:match("%a")
                    local validEnd = not afterC:match("%a")

                    if validStart and validEnd then
                        local target = displayedTarget
                        if not target then
                            local chunk = after:sub(1, i - 1)
                            local lastNum = nil
                            for m in chunk:gmatch("(%d[%d,%.]*%s*[%a]*)") do
                                lastNum = m
                            end
                            if lastNum then target = parseNum(lastNum) end
                        end
                        if not target then
                            local nextNumber = after:sub(j + 1):match("^%s*([%d,%.]+%s*[%a]*)")
                            if nextNumber then target = parseNum(nextNumber) end
                        end
                        if target and target > 0 then
                            add(stat, target, displayedProgress)
                            source = source or original
                        end
                    end
                    pos = j + 1
                end
            end
        end

        local foe = low:match("defeat%s+%d+%s+(.+)")
                 or low:match("kill%s+%d+%s+(.+)")
                 or low:match("beat%s+%d+%s+(.+)")
        if foe then
            foe = foe:gsub("%s*%d+/%d+.*$", "")
            foe = foe:gsub("[%p]+$", ""):gsub("%s+$", "")
            if foe:find("dumm", 1, true) then killTarget = "Dummy" end

            local folders = {}
            local npcs = Workspace:FindFirstChild("NPCs")
            local scriptable = Workspace:FindFirstChild("Scriptable")
            local mobs = scriptable and scriptable:FindFirstChild("SpawnedMobs")
            if npcs then folders[#folders + 1] = npcs end
            if mobs then folders[#folders + 1] = mobs end
            local dummies = Workspace:FindFirstChild("Dummies")
            if dummies then folders[#folders + 1] = dummies end

            for _, folder in ipairs(folders) do
                for _, model in ipairs(folder:GetChildren()) do
                    if foe:find(model.Name:lower(), 1, true) or model.Name:lower():find(foe, 1, true) then
                        killTarget = model.Name
                    end
                end
            end
            if not killTarget then killTarget = foe end
        end
    end

    if #entries > 0 then
        local flat = {}
        for _, e in ipairs(entries) do flat[#flat + 1] = e.stat end
        return {type = "train", entries = entries, stats = flat, sourceLine = source}
    end
    if killTarget then return {type = "kill", target = killTarget} end
    return nil
end

local QS = {key = nil, idx = 1, baseline = {}}

local function updateGoalLabel(goal)
    if not S.questGoalLabel then return end
    if not goal then
        S.questGoalLabel.Text = "goal: none parsed"
        if S.questParsedLabel then S.questParsedLabel.Text = "" end
        return
    end
    if goal.type == "train" then
        local parts = {}
        for _, e in ipairs(goal.entries) do
            parts[#parts + 1] = e.stat .. (e.target and (" " .. fmt(e.target)) or "")
        end
        local curEntry = goal.entries[QS.idx]
        S.questGoalLabel.Text = string.format("goal: %s  (%d/%d now %s)",
            table.concat(parts, " -> "), QS.idx, #goal.entries,
            curEntry and curEntry.stat or "?")
        if S.questParsedLabel then
            S.questParsedLabel.Text = "line: " .. (goal.sourceLine or "?"):sub(1, 60)
        end
    elseif goal.type == "kill" then
        S.questGoalLabel.Text = "goal: defeat " .. goal.target
        if S.questParsedLabel then S.questParsedLabel.Text = "" end
    end
end

local function runQuestCycle()
    local texts = collectQuestTexts()
    local goal = parseQuestTexts(texts)
    S.questGoal = goal

    if S.questFarm and not (goal and goal.type == "kill") then
        S.questFarm = false
        S.farmOn = false
        addLog("quest farm stopped")
    end

    if goal and goal.type == "train" and #goal.entries > 0 then
        local kp = {}
        for _, e in ipairs(goal.entries) do
            kp[#kp + 1] = e.stat .. ":" .. tostring(e.target or 0)
        end
        local key = table.concat(kp, ",")
        if QS.key ~= key then
            QS.key = key
            QS.idx = 1
            QS.baseline = {}
            addLog("quest sequence: " .. key)
        end
        if QS.idx > #goal.entries then
            QS.idx = 1
            QS.baseline = {}
        end

        local entry = goal.entries[QS.idx]
        local stat = entry.stat
        local target = entry.target
        statsCache.t = -999
        local cur = readStatsCached()[stat] or 0

        if QS.baseline[stat] == nil then QS.baseline[stat] = cur end

        local progress, progressSource
        if type(entry.progress) == "number" then
            progress = entry.progress
            progressSource = "UI"
        else
            progress = cur - QS.baseline[stat]
            progressSource = "stat delta"
        end

        local done
        if target then
            done = progress >= target - 0.5
        else
            done = progress >= 1
        end
        if done then
            addLog(string.format("QUEST COMPLETE: %s | %s / %s | %s",
                stat, fmt(progress), target and fmt(target) or "?", progressSource))
            QS.baseline[stat] = nil
            QS.idx = QS.idx + 1
            if QS.idx > #goal.entries then
                QS.idx = 1
                QS.baseline = {}
                addLog("quest sequence complete")
            end
            updateGoalLabel(goal)
            return true
        end

        if stat == "Sword" then
            if S.autoSword then equipBestSword() end
            if not trainSwordViaDummy() then
                addLog("quest Sword: no dummy or sword hit part")
            end
        else
            local moved = tpBestForStat(stat)
            if moved then
                task.wait(0.2)
                trainOnce(stat)
            else
                addLog("QUEST ERROR: no training pad or character root for " .. stat)
            end
        end

        local remaining = target and math.max(0, target - progress) or nil
        addLog(string.format("QUEST: %s | %d/%d | progress %s | remaining %s | source %s",
            stat, QS.idx, #goal.entries, fmt(progress),
            remaining and fmt(remaining) or "?", progressSource))
        updateGoalLabel(goal)
        return true

    elseif goal and goal.type == "kill" then
        addLog("quest -> defeat " .. goal.target)
        if not S.farmOn then S.questFarm = true end
        S.farmOn = true
        S.farmName = goal.target
        local ok = farmOnce(true)
        if not ok then addLog("quest kill target not found/alive: " .. goal.target) end
        updateGoalLabel(goal)
        return true
    end

    updateGoalLabel(goal)
    if not goal then
        addLog("quest: no supported quest line detected; use Dump text")
    end
    return false
end

task.spawn(function()
    local lastQuestError = nil
    while true do
        if S.questAuto and not S.caseAuto and not S.fruitAuto and not S.mobAuto and not S.kuramaAuto and not S.kuramaAutoJoin and not S.brolyAutoEnabled then
            local ok, err = pcall(runQuestCycle)
            if not ok then
                local message = tostring(err)
                if message ~= lastQuestError then
                    addLog("QUEST CYCLE ERROR: " .. message)
                    lastQuestError = message
                end
            else
                lastQuestError = nil
            end
            task.wait(math.max(0.5, tonumber(S.questInterval) or 1.5))
        else
            task.wait(0.4)
        end
    end
end)

local function dumpQuestTexts()
    local texts = collectQuestTexts()
    addLog("== QUEST TEXTS (" .. #texts .. ") ==")
    local n = 0
    for _, t in ipairs(texts) do
        local low = t.text:lower()
        local relevant = low:find("train") or low:find("defeat") or low:find("kill")
            or low:find("quest") or low:find("beat")
        if relevant then
            n = n + 1
            if n > 40 then addLog("...cap"); break end
            addLog("  [" .. t.path:sub(-55) .. "] " .. t.text:gsub("\n", " "):sub(1, 120))
        end
    end
    local goal = parseQuestTexts(texts)
    if goal and goal.type == "train" then
        local parts = {}
        for _, e in ipairs(goal.entries) do
            parts[#parts + 1] = e.stat .. (e.target and (" " .. fmt(e.target)) or " ?")
                .. (e.progress and (" [" .. fmt(e.progress) .. "/" .. fmt(e.target or 0) .. "]") or "")
        end
        addLog("PARSED train: " .. table.concat(parts, " -> ") .. " | src: " .. tostring(goal.sourceLine))
    elseif goal and goal.type == "kill" then
        addLog("PARSED kill: " .. goal.target)
    else
        addLog("PARSED: nil")
    end
end

-- ============ CHIKARA CASE COLLECTOR ============
-- Known crate layouts:
--   Workspace.Scriptable.ChikaraBoxes.ChikaraCrate.ClickBox
--   Workspace.MouseIgnore.ChikaraCrate.ClickBox (legacy layout)
-- ChikaraSpawners is retained as a fallback, but may be an empty folder.

local function compactCaseName(name)
    return tostring(name or ""):lower():gsub("[^%w]", "")
end

local function isCaseName(name)
    local n = compactCaseName(name)
    return n:find("chikaracrate", 1, true) ~= nil
        or n:find("chikarabox", 1, true) ~= nil
        or n:find("chikaracase", 1, true) ~= nil
end

local function getCaseFolder()
    local scriptable = Workspace:FindFirstChild("Scriptable")
    local boxes = scriptable and scriptable:FindFirstChild("ChikaraBoxes")
    if boxes then return boxes end

    local mouseIgnore = Workspace:FindFirstChild("MouseIgnore")
    local legacy = mouseIgnore and mouseIgnore:FindFirstChild("ChikaraCrate")
    if legacy then return mouseIgnore end

    return Workspace:FindFirstChild("ChikaraSpawners")
end

local function findClickBox(obj)
    if not obj then return nil end
    if obj.Name == "ClickBox" and obj:IsA("BasePart") then return obj end
    local clickBox = obj:FindFirstChild("ClickBox", true)
    if clickBox and clickBox:IsA("BasePart") then return clickBox end
    return nil
end

local function getCaseRoot(obj)
    if not obj then return nil end

    -- ClickBox is the actual interaction point used by Chikara crates.
    local clickBox = findClickBox(obj)
    if clickBox then return clickBox end

    if obj:IsA("BasePart") then return obj end

    if obj:IsA("Model") then
        local root = obj:FindFirstChild("HumanoidRootPart") or obj.PrimaryPart
        if root and root:IsA("BasePart") then return root end
    end

    for _, d in ipairs(obj:GetDescendants()) do
        if d:IsA("BasePart") then return d end
    end
    return nil
end

local function getCaseCandidates()
    local out, seen = {}, {}
    local h = hrp()

    local function addCandidate(obj, source)
        if not obj or seen[obj] or obj == LP.Character then return end
        if not (obj:IsA("Model") or obj:IsA("BasePart")) then return end

        local root = getCaseRoot(obj)
        if not (root and root.Parent) then return end

        seen[obj] = true
        local dist = h and (root.Position - h.Position).Magnitude or math.huge
        out[#out + 1] = {
            object = obj,
            root = root,
            distance = dist,
            source = source or "Workspace scan"
        }
    end

    -- Current known layout: Workspace.Scriptable.ChikaraBoxes.ChikaraCrate
    local scriptable = Workspace:FindFirstChild("Scriptable")
    local boxes = scriptable and scriptable:FindFirstChild("ChikaraBoxes")
    if boxes then
        for _, obj in ipairs(boxes:GetChildren()) do
            addCandidate(obj, "Workspace.Scriptable.ChikaraBoxes")
        end
    end

    -- Legacy layout: Workspace.MouseIgnore.ChikaraCrate
    local mouseIgnore = Workspace:FindFirstChild("MouseIgnore")
    if mouseIgnore then
        local legacy = mouseIgnore:FindFirstChild("ChikaraCrate")
        if legacy then addCandidate(legacy, "Workspace.MouseIgnore") end
        for _, obj in ipairs(mouseIgnore:GetDescendants()) do
            if isCaseName(obj.Name) then
                if obj:IsA("Model") or obj:IsA("BasePart") then
                    addCandidate(obj, "Workspace.MouseIgnore descendant")
                else
                    local parent = obj:FindFirstAncestorWhichIsA("Model")
                    if parent then addCandidate(parent, "Workspace.MouseIgnore descendant") end
                end
            end
        end
    end

    -- Recursive fallback for the previously assumed folder.
    local spawners = Workspace:FindFirstChild("ChikaraSpawners")
    if spawners then
        for _, obj in ipairs(spawners:GetDescendants()) do
            if isCaseName(obj.Name) then
                if obj:IsA("Model") or obj:IsA("BasePart") then
                    addCandidate(obj, "Workspace.ChikaraSpawners")
                else
                    local parent = obj:FindFirstAncestorWhichIsA("Model")
                    if parent then addCandidate(parent, "Workspace.ChikaraSpawners") end
                end
            end
        end
    end

    -- Last fallback: locate named crate objects anywhere in Workspace.
    for _, obj in ipairs(Workspace:GetDescendants()) do
        if isCaseName(obj.Name) then
            if obj:IsA("Model") or obj:IsA("BasePart") then
                addCandidate(obj, "Workspace full scan")
            else
                local parent = obj:FindFirstAncestorWhichIsA("Model")
                if parent then addCandidate(parent, "Workspace full scan") end
            end
        end
    end

    table.sort(out, function(a, b)
        return a.distance < b.distance
    end)
    return out, getCaseFolder()
end

local function countCaseInteractions(obj)
    local prompts, clicks = 0, 0
    if obj:IsA("ProximityPrompt") then prompts = prompts + 1 end
    if obj:IsA("ClickDetector") then clicks = clicks + 1 end
    for _, d in ipairs(obj:GetDescendants()) do
        if d:IsA("ProximityPrompt") then prompts = prompts + 1 end
        if d:IsA("ClickDetector") then clicks = clicks + 1 end
    end
    return prompts, clicks
end

local function logNearbyModels()
    local h = hrp()
    if not h then
        addLog("CASES DIAG: no HumanoidRootPart; cannot inspect nearby objects")
        return
    end

    local nearby = {}
    local character = LP.Character
    for _, obj in ipairs(Workspace:GetDescendants()) do
        if obj:IsA("Model") and not (character and obj:IsDescendantOf(character))
            and not (S.gui and obj:IsDescendantOf(S.gui)) then
            local root = getCaseRoot(obj)
            if root and root.Parent then
                local dist = (root.Position - h.Position).Magnitude
                if dist <= 80 then
                    nearby[#nearby + 1] = {
                        object = obj,
                        root = root,
                        distance = dist
                    }
                end
            end
        end
    end

    table.sort(nearby, function(a, b)
        return a.distance < b.distance
    end)

    addLog("CASES DIAG: nearest Workspace models within 80 studs:")
    local cap = math.min(#nearby, 15)
    for i = 1, cap do
        local c = nearby[i]
        local prompts, clicks = countCaseInteractions(c.object)
        addLog(string.format(
            "  near#%d %s <%s> path=%s dist=%.1f ClickBox=%s prompt=%d click=%d",
            i, c.object.Name, c.object.ClassName,
            c.object:GetFullName():sub(-100), c.distance,
            tostring(findClickBox(c.object) ~= nil), prompts, clicks
        ))
    end
    if #nearby == 0 then
        addLog("  no Model roots found within 80 studs")
    end
end

local function scanCaseObjects()
    local candidates = getCaseCandidates()
    local scriptable = Workspace:FindFirstChild("Scriptable")
    local boxes = scriptable and scriptable:FindFirstChild("ChikaraBoxes")
    local mouseIgnore = Workspace:FindFirstChild("MouseIgnore")
    local spawners = Workspace:FindFirstChild("ChikaraSpawners")

    addLog("== CHIKARA CASE SCAN v16 ==")
    addLog("Scriptable.ChikaraBoxes=" .. tostring(boxes ~= nil)
        .. " children=" .. tostring(boxes and #boxes:GetChildren() or 0))
    addLog("MouseIgnore=" .. tostring(mouseIgnore ~= nil)
        .. " ChikaraCrate=" .. tostring(mouseIgnore and mouseIgnore:FindFirstChild("ChikaraCrate") ~= nil))
    addLog("ChikaraSpawners=" .. tostring(spawners ~= nil)
        .. " children=" .. tostring(spawners and #spawners:GetChildren() or 0))
    addLog("Workspace named-case candidates=" .. tostring(#candidates))

    for i = 1, math.min(#candidates, 40) do
        local c = candidates[i]
        local prompts, clicks = countCaseInteractions(c.object)
        addLog(string.format(
            "  #%d %s <%s> via=%s path=%s root=%s dist=%s ClickBox=%s prompt=%d click=%d pos=(%.1f,%.1f,%.1f)",
            i, c.object.Name, c.object.ClassName, c.source,
            c.object:GetFullName():sub(-100), c.root.Name, fmt(c.distance),
            tostring(findClickBox(c.object) ~= nil), prompts, clicks,
            c.root.Position.X, c.root.Position.Y, c.root.Position.Z
        ))
    end

    if #candidates == 0 then
        addLog("CASES: no named ChikaraCrate found; v15 searched the wrong folder")
        logNearbyModels()
    end

    if S.caseStatusLabel and S.caseStatusLabel.Parent then
        S.caseStatusLabel.Text = string.format("Found %d crate candidate(s)", #candidates)
    end
    return #candidates
end

local function getExecutorEnvironment()
    local env = nil
    if type(getgenv) == "function" then
        local ok, result = pcall(getgenv)
        if ok and type(result) == "table" then
            env = result
        end
    end
    if not env then
        env = _G
    end
    return env
end

local function fireCaseScreenTap(root)
    if not (root and root.Parent) then
        return false, "ClickBox missing"
    end

    local cam = Workspace.CurrentCamera
    if not cam then
        return false, "CurrentCamera missing"
    end

    -- Turn the camera toward the ClickBox so its projected point is the
    -- actual visible crate target, not an arbitrary screen-center click.
    local camPos = cam.CFrame.Position
    local okAim, aimErr = pcall(function()
        cam.CFrame = CFrame.lookAt(camPos, root.Position)
    end)
    if not okAim then
        return false, "camera aim failed: " .. tostring(aimErr)
    end
    task.wait(0.2)

    -- Executor mousemoveabs uses screen coordinates. WorldToViewportPoint
    -- omits Roblox's top-bar/CoreGui inset, which can shift the click away
    -- from the visible ClickBox. Use WorldToScreenPoint for the input target.
    local point, onScreen = cam:WorldToScreenPoint(root.Position)
    local viewportPoint = cam:WorldToViewportPoint(root.Position)
    local insetTop, insetBottom = Vector2.zero, Vector2.zero
    pcall(function()
        insetTop, insetBottom = game:GetService("GuiService"):GetGuiInset()
    end)

    if not onScreen or point.Z <= 0 then
        return false, string.format(
            "ClickBox off-screen screen=(%.0f, %.0f, z=%.1f) viewport=(%.0f, %.0f)",
            point.X, point.Y, point.Z, viewportPoint.X, viewportPoint.Y
        )
    end

    addLog(string.format(
        "CASES TARGET: screen=(%.0f,%.0f) viewport=(%.0f,%.0f) guiInset=(%.0f,%.0f) view=%dx%d",
        point.X, point.Y,
        viewportPoint.X, viewportPoint.Y,
        insetTop.X, insetTop.Y,
        cam.ViewportSize.X, cam.ViewportSize.Y
    ))

    local env = getExecutorEnvironment()
    local moveAbs = env and env.mousemoveabs
    local click = env and env.mouse1click
    local press = env and env.mouse1press
    local release = env and env.mouse1release
    local isActive = env and env.isrbxactive

    -- These are executor input APIs. A successful pcall only means the
    -- executor accepted the input call; collection is verified separately.
    if type(isActive) == "function" then
        local okFocus, active = pcall(isActive)
        if okFocus and active == false then
            return false, "Roblox window is not focused; focus the game first"
        end
    end

    local x, y = math.floor(point.X + 0.5), math.floor(point.Y + 0.5)
    -- x/y are now screen-space coordinates, not viewport-space coordinates.

    if type(moveAbs) == "function" and
        (type(click) == "function" or
         (type(press) == "function" and type(release) == "function")) then

        local moved, moveErr = pcall(moveAbs, x, y)
        if not moved then
            return false, "mousemoveabs failed: " .. tostring(moveErr)
        end
        task.wait(0.12)

        if type(click) == "function" then
            local clicked, clickErr = pcall(click)
            if clicked then
                addLog(string.format(
                    "CASES INPUT: mousemoveabs(%d,%d) + mouse1click()",
                    x, y
                ))
                return true, "executor mouse1click"
            end
            return false, "mouse1click failed: " .. tostring(clickErr)
        end

        local pressed, pressErr = pcall(press)
        if not pressed then
            return false, "mouse1press failed: " .. tostring(pressErr)
        end
        task.wait(0.08)
        local released, releaseErr = pcall(release)
        if not released then
            return false, "mouse1release failed: " .. tostring(releaseErr)
        end
        addLog(string.format(
            "CASES INPUT: mousemoveabs(%d,%d) + mouse1press/release",
            x, y
        ))
        return true, "executor mouse1press/release"
    end

    -- A click API without a movement API would click wherever the user's
    -- cursor currently is, which is unsafe. Do not send that blind click.
    local apiState = string.format(
        "mousemoveabs=%s mouse1click=%s mouse1press=%s mouse1release=%s",
        type(moveAbs), type(click), type(press), type(release)
    )
    addLog("CASES INPUT APIs: " .. apiState)

    -- Legacy fallback. Previous testing did not confirm this path, but keep
    -- it available for executors that do not expose mouse input functions.
    if VirtualUser then
        local pos = Vector2.new(point.X, point.Y)
        local okTap, tapErr = pcall(function()
            VirtualUser:CaptureController()
            VirtualUser:Button1Down(pos)
            task.wait(0.08)
            VirtualUser:Button1Up(pos)
        end)
        if okTap then
            addLog("CASES INPUT: VirtualUser fallback sent")
            return true, "VirtualUser fallback"
        end
        return false, "VirtualUser failed: " .. tostring(tapErr) .. " | " .. apiState
    end

    return false, "executor mouse input API unavailable | " .. apiState
end

local function findCaseClickDetector(obj)
    if not obj then return nil end
    if obj:IsA("ClickDetector") then return obj end
    for _, d in ipairs(obj:GetDescendants()) do
        if d:IsA("ClickDetector") then return d end
    end
    return nil
end

local function findCasePrompt(obj)
    if not obj then return nil end
    if obj:IsA("ProximityPrompt") then return obj end
    for _, d in ipairs(obj:GetDescendants()) do
        if d:IsA("ProximityPrompt") then return d end
    end
    return nil
end

-- Each method is attempted separately so collection can be checked between
-- inputs. An error-free executor call is NOT treated as proof of collection.
local function interactWithCase(candidate, method)
    local obj, root = candidate.object, candidate.root
    if not (obj and obj.Parent and root and root.Parent) then
        return false, "case disappeared"
    end

    if method == "executor mouse click" then
        local ok, detail = fireCaseScreenTap(root)
        return ok, detail or (ok and "executor mouse click" or "mouse click unavailable")
    end

    if method == "ProximityPrompt" then
        local prompt = findCasePrompt(obj)
        if not prompt then return false, "no ProximityPrompt" end
        if type(fireproximityprompt) ~= "function" then
            return false, "fireproximityprompt unavailable"
        end
        local ok, err = pcall(function() fireproximityprompt(prompt) end)
        return ok, ok and "ProximityPrompt" or tostring(err)
    end

    if method == "ClickDetector" then
        local click = findCaseClickDetector(obj)
        if not click then return false, "no ClickDetector" end
        if type(fireclickdetector) ~= "function" then
            return false, "fireclickdetector unavailable"
        end
        local ok, err = pcall(function() fireclickdetector(click) end)
        return ok, ok and "ClickDetector" or tostring(err)
    end

    if method == "touch" then
        local h = hrp()
        if not (h and type(firetouchinterest) == "function") then
            return false, "touch interaction unavailable"
        end
        local ok, err = pcall(function()
            firetouchinterest(h, root, 0)
            task.wait(0.08)
            firetouchinterest(h, root, 1)
        end)
        return ok, ok and "touch" or tostring(err)
    end

    return false, "unknown interaction method"
end

local function getChikaraCount()
    local data = getPlayerData()
    if data and tonumber(data.Chikara) then
        return tonumber(data.Chikara)
    end
    return nil
end

local function checkCaseCollected(candidate, beforeChikara)
    local afterChikara = getChikaraCount()
    local currencyGain = beforeChikara and afterChikara
        and (afterChikara - beforeChikara) or nil
    local removed = not candidate.object.Parent
        or not candidate.root.Parent

    if removed or (currencyGain and currencyGain > 0) then
        return true, currencyGain, removed
    end
    return false, currencyGain, removed
end

local function waitForCaseCollection(candidate, beforeChikara, seconds)
    local deadline = os.clock() + (seconds or 1.25)
    repeat
        local collected, gain, removed = checkCaseCollected(candidate, beforeChikara)
        if collected then return true, gain, removed end
        task.wait(0.2)
    until os.clock() >= deadline

    local collected, gain, removed = checkCaseCollected(candidate, beforeChikara)
    return collected, gain, removed
end

local function getNearestCase(ignoreCooldown)
    local candidates = getCaseCandidates()
    local now = os.clock()

    for _, c in ipairs(candidates) do
        if c.distance <= (tonumber(S.caseMaxDistance) or 50000) then
            local last = S.caseAttempted[c.object]
            if ignoreCooldown or not last or now - last >= 5 then
                return c
            end
        end
    end

    if #candidates == 0 then
        return nil, "no ChikaraCrate found in known paths or Workspace"
    end
    return nil, "no unattempted crates in range"
end

local function teleportToCase(candidate)
    local h = hrp()
    local root = candidate and candidate.root
    if not (h and root and root.Parent) then
        addLog("CASES: character or crate ClickBox missing")
        return false
    end

    -- The older AFS crate collector teleported directly to ClickBox.CFrame.
    -- Match that interaction point instead of stopping several studs away.
    h.Anchored = false
    h.CFrame = root.CFrame
    addLog(string.format("CASES: TP -> %s via %s at (%.0f, %.0f, %.0f), dist=%s",
        candidate.object.Name, candidate.source or "Workspace scan",
        root.Position.X, root.Position.Y, root.Position.Z, fmt(candidate.distance)))
    return true
end

local function collectNearestCase(ignoreCooldown)
    local candidate, reason = getNearestCase(ignoreCooldown)
    if not candidate then
        addLog("CASES: " .. tostring(reason))
        return false
    end

    local beforeChikara = getChikaraCount()
    if not teleportToCase(candidate) then return false end
    task.wait(0.35)

    -- Manual clicking was confirmed to collect the crate. Use the executor's
    -- actual mouse input API at the projected ClickBox position first.
    local sequence = {"executor mouse click", "ClickDetector", "ProximityPrompt", "touch"}
    local attempted = {}
    local successfulMethod = nil
    local currencyGain = nil
    local removed = false

    for _, method in ipairs(sequence) do
        if not (candidate.object.Parent and candidate.root.Parent) then
            successfulMethod = successfulMethod or method
            removed = true
            break
        end

        local sent, detail = interactWithCase(candidate, method)
        if sent then
            attempted[#attempted + 1] = detail or method
            addLog("CASES: " .. method .. " sent to " .. candidate.object.Name
                .. "; checking collection")

            local collected, gain, wasRemoved =
                waitForCaseCollection(candidate, beforeChikara, 1.0)
            if collected then
                successfulMethod = method
                currencyGain = gain
                removed = wasRemoved
                break
            end
        else
            addLog("CASES: " .. method .. " skipped: " .. tostring(detail))
        end
    end

    S.caseAttempted[candidate.object] = os.clock()

    if successfulMethod then
        local gainText = currencyGain and currencyGain > 0
            and fmt(currencyGain) or "not reported"
        addLog(string.format("CASES: COLLECTED %s via %s | Chikara +%s%s",
            candidate.object.Name, successfulMethod, gainText,
            removed and " | crate removed" or ""))
        S.caseAttempted[candidate.object] = nil
    else
        addLog("CASES: no collection confirmed for " .. candidate.object.Name
            .. " | attempted: " .. (#attempted > 0 and table.concat(attempted, ", ") or "none")
            .. " | Chikara did not increase and crate remained")
    end

    if S.caseStatusLabel and S.caseStatusLabel.Parent then
        S.caseStatusLabel.Text = successfulMethod
            and ("Collected: " .. candidate.object.Name)
            or ("Tap attempted: " .. candidate.object.Name)
    end

    return successfulMethod ~= nil
end

local function tpNearestCase()
    local candidate, reason = getNearestCase(true)
    if not candidate then
        addLog("CASES TP: " .. tostring(reason))
        return false
    end
    return teleportToCase(candidate)
end

task.spawn(function()
    while true do
        if S.caseAuto and not S.brolyAutoEnabled and not S.fruitAuto and not S.mobAuto and not S.kuramaAuto and not S.kuramaAutoJoin then
            local ok, err = pcall(collectNearestCase, false)
            if not ok then addLog("CASES ERROR: " .. tostring(err)) end
            task.wait(math.max(1.0, tonumber(S.caseInterval) or 1.5))
        else
            task.wait(0.35)
        end
    end
end)

-- ============ END CHIKARA CASE COLLECTOR ============

-- ============ FRUIT COLLECTOR ============
-- The existing ESP source list includes Workspace.FruitSpawners. Treat direct
-- spawned Models/BaseParts in that folder as candidates, and use name-matched
-- Workspace descendants as a fallback. Collection is confirmed only if the
-- fruit object disappears; successful executor calls alone are not proof.

local function compactFruitName(name)
    return tostring(name or ""):lower():gsub("[^%w]", "")
end

local function isFruitName(name)
    return compactFruitName(name):find("fruit", 1, true) ~= nil
end

local function isFruitSpawnerMarker(name)
    local n = compactFruitName(name)
    return n == "fruitspawners" or n:find("spawner", 1, true) ~= nil
        or n:find("spawnpoint", 1, true) ~= nil
        or n:find("spawnlocation", 1, true) ~= nil
end

local function getFruitRoot(obj)
    if not obj then return nil end
    if obj:IsA("BasePart") then return obj end

    for _, name in ipairs({"ClickBox", "Handle", "TouchPart", "Hitbox", "HumanoidRootPart", "Root"}) do
        local part = obj:FindFirstChild(name, true)
        if part and part:IsA("BasePart") then return part end
    end
    if obj:IsA("Model") and obj.PrimaryPart and obj.PrimaryPart:IsA("BasePart") then
        return obj.PrimaryPart
    end
    for _, d in ipairs(obj:GetDescendants()) do
        if d:IsA("BasePart") then return d end
    end
    return nil
end

local function getFruitCandidates(fullWorkspaceScan)
    local out, seen = {}, {}
    local h = hrp()
    local folder = Workspace:FindFirstChild("FruitSpawners")

    local function addCandidate(obj, source, forceFolderChild)
        if not obj or seen[obj] or obj == LP.Character then return end
        if not (obj:IsA("Model") or obj:IsA("BasePart")) then return end
        if isFruitSpawnerMarker(obj.Name) then return end
        if not forceFolderChild and not isFruitName(obj.Name) then return end
        local root = getFruitRoot(obj)
        if not (root and root.Parent) then return end
        seen[obj] = true
        local dist = h and (root.Position - h.Position).Magnitude or math.huge
        out[#out + 1] = {
            object = obj,
            root = root,
            distance = dist,
            source = source or "Workspace fruit scan"
        }
    end

    if folder then
        for _, obj in ipairs(folder:GetChildren()) do
            -- FruitSpawners is the only known game-specific fruit container in
            -- the current script. Its live Model/BasePart children are treated
            -- as spawned fruit candidates even when named after the fruit type.
            addCandidate(obj, "Workspace.FruitSpawners", true)
            if obj:IsA("Folder") then
                for _, nested in ipairs(obj:GetChildren()) do
                    addCandidate(nested, "Workspace.FruitSpawners." .. obj.Name, true)
                end
            end
        end
    end

    if fullWorkspaceScan or not folder then
        for _, obj in ipairs(Workspace:GetDescendants()) do
            if isFruitName(obj.Name) then
                if obj:IsA("Model") or obj:IsA("BasePart") then
                    addCandidate(obj, "Workspace name fallback", false)
                else
                    local parent = obj:FindFirstAncestorWhichIsA("Model")
                    if parent then addCandidate(parent, "Workspace name fallback", false) end
                end
            end
        end
    end

    table.sort(out, function(a, b) return a.distance < b.distance end)
    return out, folder
end

local function getFruitPrompt(obj)
    if not obj then return nil end
    if obj:IsA("ProximityPrompt") then return obj end
    for _, d in ipairs(obj:GetDescendants()) do
        if d:IsA("ProximityPrompt") then return d end
    end
    return nil
end

local function getFruitClickDetector(obj)
    if not obj then return nil end
    if obj:IsA("ClickDetector") then return obj end
    for _, d in ipairs(obj:GetDescendants()) do
        if d:IsA("ClickDetector") then return d end
    end
    return nil
end

local function scanFruitObjects()
    local candidates, folder = getFruitCandidates(true)
    local childCount = folder and #folder:GetChildren() or 0
    addLog("== FRUIT SCAN ==")
    addLog("Workspace.FruitSpawners=" .. tostring(folder ~= nil)
        .. " direct children=" .. tostring(childCount)
        .. " candidates=" .. tostring(#candidates))

    for i = 1, math.min(#candidates, 40) do
        local c = candidates[i]
        local prompts, clicks = countCaseInteractions(c.object)
        addLog(string.format(
            "  #%d %s <%s> via=%s path=%s root=%s dist=%s prompt=%d click=%d pos=(%.1f,%.1f,%.1f)",
            i, c.object.Name, c.object.ClassName, c.source,
            c.object:GetFullName():sub(-110), c.root.Name, fmt(c.distance),
            prompts, clicks, c.root.Position.X, c.root.Position.Y, c.root.Position.Z
        ))
    end

    if #candidates == 0 then
        addLog("FRUITS: no fruit candidate found; nearby fruit-named Workspace instances:")
        local found, count = 0, 0
        for _, inst in ipairs(Workspace:GetDescendants()) do
            if isFruitName(inst.Name) then
                found = found + 1
                if count < 30 then
                    count = count + 1
                    addLog("  " .. inst.ClassName .. " " .. inst:GetFullName():sub(-110))
                end
            end
        end
        if found == 0 then addLog("  no instance names contained 'fruit'") end
    end

    if S.fruitStatusLabel and S.fruitStatusLabel.Parent then
        S.fruitStatusLabel.Text = string.format("Found %d fruit candidate(s)", #candidates)
    end
    return #candidates
end

local function getNearestFruit(ignoreCooldown, fullWorkspaceScan)
    local candidates = getFruitCandidates(fullWorkspaceScan)
    local now = os.clock()
    for _, c in ipairs(candidates) do
        if c.distance <= (tonumber(S.fruitMaxDistance) or 50000) then
            local last = S.fruitAttempted[c.object]
            if ignoreCooldown or not last or now - last >= 8 then
                return c
            end
        end
    end
    if #candidates == 0 then return nil, "no fruit found in Workspace.FruitSpawners or name fallback" end
    return nil, "no unattempted fruit in range"
end

local function teleportToFruit(candidate)
    local h = hrp()
    local root = candidate and candidate.root
    if not (h and root and root.Parent) then
        addLog("FRUITS: character root or fruit root missing")
        return false
    end
    h.Anchored = false
    h.CFrame = root.CFrame + Vector3.new(0, 2.5, 0)
    addLog(string.format("FRUITS: TP -> %s via %s at (%.0f, %.0f, %.0f), dist=%s",
        candidate.object.Name, candidate.source or "Workspace scan",
        root.Position.X, root.Position.Y, root.Position.Z, fmt(candidate.distance)))
    return true
end

local function fruitWasCollected(candidate)
    return not candidate or not candidate.object or not candidate.object.Parent
        or not candidate.root or not candidate.root.Parent
end

local function waitForFruitCollection(candidate, seconds)
    local deadline = os.clock() + (seconds or 0.9)
    repeat
        if fruitWasCollected(candidate) then return true end
        task.wait(0.15)
    until os.clock() >= deadline
    return fruitWasCollected(candidate)
end

local function collectNearestFruit(ignoreCooldown, fullWorkspaceScan)
    local candidate, reason = getNearestFruit(ignoreCooldown, fullWorkspaceScan)
    if not candidate then
        addLog("FRUITS: " .. tostring(reason))
        if S.fruitStatusLabel and S.fruitStatusLabel.Parent then
            S.fruitStatusLabel.Text = tostring(reason):sub(1, 48)
        end
        return false
    end

    if not teleportToFruit(candidate) then return false end
    task.wait(0.2)

    local attempted = {}
    local collected = fruitWasCollected(candidate)
    local h = hrp()
    if not collected and h and candidate.root and candidate.root.Parent
        and type(firetouchinterest) == "function" then
        local ok, err = pcall(function()
            firetouchinterest(h, candidate.root, 0)
            task.wait(0.08)
            firetouchinterest(h, candidate.root, 1)
        end)
        attempted[#attempted + 1] = ok and "touch" or ("touch error: " .. tostring(err))
        addLog("FRUITS: touch interaction " .. (ok and "sent" or "failed"))
        collected = waitForFruitCollection(candidate, 0.9)
    elseif not collected then
        -- The character has already been moved onto the fruit. If the executor
        -- lacks firetouchinterest, allow ordinary character contact to register.
        attempted[#attempted + 1] = "physical touch"
        collected = waitForFruitCollection(candidate, 0.9)
    end

    if not collected and candidate.object.Parent then
        local prompt = getFruitPrompt(candidate.object)
        if prompt and type(fireproximityprompt) == "function" then
            local ok, err = pcall(function() fireproximityprompt(prompt) end)
            attempted[#attempted + 1] = ok and "ProximityPrompt" or ("prompt error: " .. tostring(err))
            if ok then collected = waitForFruitCollection(candidate, 0.9) end
        end
    end

    if not collected and candidate.object.Parent then
        local click = getFruitClickDetector(candidate.object)
        if click and type(fireclickdetector) == "function" then
            local ok, err = pcall(function() fireclickdetector(click) end)
            attempted[#attempted + 1] = ok and "ClickDetector" or ("click error: " .. tostring(err))
            if ok then collected = waitForFruitCollection(candidate, 0.9) end
        end
    end

    S.fruitAttempted[candidate.object] = os.clock()
    if collected then
        S.fruitAttempted[candidate.object] = nil
        addLog("FRUITS: COLLECTED " .. candidate.object.Name)
        if S.fruitStatusLabel and S.fruitStatusLabel.Parent then
            S.fruitStatusLabel.Text = "Collected: " .. candidate.object.Name
        end
        return true
    end

    addLog("FRUITS: interaction attempted but collection was not confirmed for "
        .. candidate.object.Name .. " | methods="
        .. (#attempted > 0 and table.concat(attempted, ", ") or "no supported interaction found"))
    if S.fruitStatusLabel and S.fruitStatusLabel.Parent then
        S.fruitStatusLabel.Text = "Attempted: " .. candidate.object.Name
    end
    return false
end

local function tpNearestFruit()
    local candidate, reason = getNearestFruit(true, true)
    if not candidate then
        addLog("FRUITS TP: " .. tostring(reason))
        return false
    end
    return teleportToFruit(candidate)
end

task.spawn(function()
    while true do
        local trainBusy = false
        for _, enabled in pairs(S.train) do
            if enabled then trainBusy = true break end
        end
        local movementBusy = S.brolyAutoEnabled or S.caseAuto or S.mobAuto or S.kuramaAuto or S.kuramaAutoJoin
            or S.questAuto or S.farmOn or S.boomOn or trainBusy
        if S.fruitAuto and not movementBusy then
            local ok, err = pcall(collectNearestFruit, false, false)
            if not ok then addLog("FRUITS ERROR: " .. tostring(err)) end
            task.wait(math.max(1.0, tonumber(S.fruitInterval) or 2.0))
        else
            if S.fruitAuto and (S.kuramaAuto or S.kuramaAutoJoin)
                and os.clock() - (S.fruitLastWaitLogAt or 0) >= 10 then
                S.fruitLastWaitLogAt = os.clock()
                addLog("FRUITS: waiting; Kurama controller currently owns character movement")
                if S.fruitStatusLabel and S.fruitStatusLabel.Parent then
                    S.fruitStatusLabel.Text = "Waiting for Kurama automation to stop"
                end
            end
            task.wait(0.4)
        end
    end
end)

-- ============ END FRUIT COLLECTOR ============


local espFolder = Instance.new("Folder")
espFolder.Name = "OGAFS_ESP"
espFolder.Parent = Workspace

local espAcc = 0
RunService.Heartbeat:Connect(function(dt)
    espAcc = espAcc + dt
    if espAcc < 0.25 then return end
    espAcc = 0
    if not S.espOn then
        if #espFolder:GetChildren() > 0 then espFolder:ClearAllChildren() end
        return
    end
    espFolder:ClearAllChildren()
    local h = hrp()
    if not h then return end
    local cands = {}
    for _, fn in ipairs({"MouseIgnore", "Dummies", "NPCs", "Shops", "ObjectSpawners",
                         "FruitSpawners", "ChikaraSpawners"}) do
        local f = Workspace:FindFirstChild(fn)
        for _, d in ipairs(f and f:GetChildren() or {}) do
            if S.espName == "" or d.Name:lower():find(S.espName:lower(), 1, true) then
                local r = d
                if d:IsA("Model") then r = d:FindFirstChild("HumanoidRootPart") or d.PrimaryPart end
                if r and r:IsA("BasePart") then
                    local dist = (r.Position - h.Position).Magnitude
                    if dist < S.espDist then cands[#cands + 1] = {part = r, dist = dist} end
                end
            end
        end
    end
    table.sort(cands, function(a, b) return a.dist < b.dist end)
    for i = 1, math.min(20, #cands) do
        local p = cands[i].part
        local bb = Instance.new("BoxHandleAdornment")
        bb.Adornee = p
        bb.Size = p.Size + Vector3.new(0.3, 0.3, 0.3)
        bb.Transparency = 0.7
        bb.Color3 = Color3.fromRGB(255, 92, 36)
        bb.AlwaysOnTop = true
        bb.ZIndex = 5
        bb.Parent = espFolder
    end
end)

-- ============ REVERSIBLE CLIENT GRAPHICS OPTIMIZER ============
-- This only changes local visual properties. It never deletes Workspace
-- instances and never changes collision, CanTouch, CanQuery, humanoids,
-- ProximityPrompts, billboards, SurfaceGuis, or game combat state.
local GFX = {
    active = false,
    generation = 0,
    originals = setmetatable({}, {__mode = "k"}),
    connections = {},
    objectCount = 0,
}

local function gfxSet(inst, property, value)
    if not inst then return end
    local props = GFX.originals[inst]
    if not props then
        props = {}
        GFX.originals[inst] = props
        GFX.objectCount = GFX.objectCount + 1
    end
    if props[property] == nil then
        local ok, current = pcall(function() return inst[property] end)
        if not ok then return end
        props[property] = current
    end
    pcall(function() inst[property] = value end)
end

local function gfxOptimizeInstance(inst, generation)
    if not GFX.active or GFX.generation ~= generation or not inst then return end
    local ok, isBasePart = pcall(function() return inst:IsA("BasePart") end)
    if not ok then return end

    if isBasePart then
        gfxSet(inst, "CastShadow", false)
        gfxSet(inst, "Reflectance", 0)
        gfxSet(inst, "Material", Enum.Material.SmoothPlastic)
        if inst:IsA("MeshPart") then
            gfxSet(inst, "RenderFidelity", Enum.RenderFidelity.Performance)
            gfxSet(inst, "TextureID", "")
        end
        return
    end

    if inst:IsA("Decal") or inst:IsA("Texture") then
        gfxSet(inst, "Transparency", 1)
    elseif inst:IsA("SpecialMesh") then
        gfxSet(inst, "TextureId", "")
    elseif inst:IsA("ParticleEmitter") or inst:IsA("Trail") or inst:IsA("Beam")
        or inst:IsA("Fire") or inst:IsA("Smoke") or inst:IsA("Sparkles") then
        gfxSet(inst, "Enabled", false)
    elseif inst:IsA("PointLight") or inst:IsA("SpotLight") or inst:IsA("SurfaceLight") then
        gfxSet(inst, "Enabled", false)
    elseif inst:IsA("BloomEffect") or inst:IsA("BlurEffect")
        or inst:IsA("ColorCorrectionEffect") or inst:IsA("DepthOfFieldEffect")
        or inst:IsA("SunRaysEffect") then
        gfxSet(inst, "Enabled", false)
    elseif inst:IsA("Atmosphere") then
        gfxSet(inst, "Density", 0)
        gfxSet(inst, "Haze", 0)
        gfxSet(inst, "Glare", 0)
    end
end

local function gfxDisconnectWatchers()
    for _, connection in ipairs(GFX.connections) do
        pcall(function() connection:Disconnect() end)
    end
    GFX.connections = {}
end

local function gfxRestore(logResult)
    GFX.generation = GFX.generation + 1
    GFX.active = false
    gfxDisconnectWatchers()

    local snapshots = GFX.originals
    local restoredObjects = 0
    for inst, properties in pairs(snapshots) do
        local restoredAny = false
        for property, oldValue in pairs(properties) do
            local ok = pcall(function() inst[property] = oldValue end)
            if ok then restoredAny = true end
        end
        if restoredAny then restoredObjects = restoredObjects + 1 end
    end

    GFX.originals = setmetatable({}, {__mode = "k"})
    GFX.objectCount = 0
    if S.gfxStatusLabel and S.gfxStatusLabel.Parent then
        S.gfxStatusLabel.Text = "Off | original local visuals restored"
    end
    if logResult then
        addLog("FPS OPTIMIZER OFF: restored local visual properties on "
            .. tostring(restoredObjects) .. " objects")
    end
    return restoredObjects
end

local function setGraphicsOptimization(enabled)
    enabled = enabled and true or false
    if not enabled then
        if not GFX.active and next(GFX.originals) == nil then
            if S.gfxStatusLabel and S.gfxStatusLabel.Parent then
                S.gfxStatusLabel.Text = "Off | original local visuals restored"
            end
            return
        end
        gfxRestore(true)
        return
    end

    if GFX.active then return end
    GFX.active = true
    GFX.generation = GFX.generation + 1
    local generation = GFX.generation
    GFX.originals = setmetatable({}, {__mode = "k"})
    GFX.objectCount = 0

    local Lighting = game:GetService("Lighting")
    gfxSet(Lighting, "GlobalShadows", false)
    gfxSet(Lighting, "EnvironmentDiffuseScale", 0)
    gfxSet(Lighting, "EnvironmentSpecularScale", 0)

    local terrain = Workspace.Terrain
    if terrain then
        gfxSet(terrain, "Decoration", false)
        gfxSet(terrain, "WaterWaveSize", 0)
        gfxSet(terrain, "WaterWaveSpeed", 0)
        gfxSet(terrain, "WaterReflectance", 0)
        gfxSet(terrain, "WaterTransparency", 1)
    end

    local function watch(root)
        local connection = root.DescendantAdded:Connect(function(inst)
            if not GFX.active or GFX.generation ~= generation then return end
            task.defer(function()
                gfxOptimizeInstance(inst, generation)
            end)
        end)
        GFX.connections[#GFX.connections + 1] = connection
    end
    watch(Workspace)
    watch(Lighting)

    if S.gfxStatusLabel and S.gfxStatusLabel.Parent then
        S.gfxStatusLabel.Text = "Applying low-graphics preset..."
    end
    addLog("FPS OPTIMIZER ON: applying reversible low-graphics preset")

    task.spawn(function()
        local instances = Workspace:GetDescendants()
        local lightingInstances = Lighting:GetDescendants()
        for _, inst in ipairs(lightingInstances) do
            instances[#instances + 1] = inst
        end
        for index, inst in ipairs(instances) do
            if not GFX.active or GFX.generation ~= generation then return end
            gfxOptimizeInstance(inst, generation)
            if index % 300 == 0 then task.wait() end
        end
        if GFX.active and GFX.generation == generation then
            if S.gfxStatusLabel and S.gfxStatusLabel.Parent then
                S.gfxStatusLabel.Text = "ON | simplified " .. tostring(GFX.objectCount) .. " objects"
            end
            addLog("FPS OPTIMIZER: preset applied to " .. tostring(GFX.objectCount)
                .. " objects; geometry and gameplay systems preserved")
        end
    end)
end
-- ============ END REVERSIBLE CLIENT GRAPHICS OPTIMIZER ============

local function shutdown()
    S.dimensionBusy = false
    S.brolyAutoEnabled = false
    S.kuramaMasterEnabled = false
    S.brolyLoopOn = false
    S.brolyLoopPhase = "OFF"
    S.brolyLoopGeneration = (tonumber(S.brolyLoopGeneration) or 0) + 1
    local brolyRestore = S.brolyLoopRestore
    S.brolyLoopRestore = nil
    if brolyRestore and type(brolyRestore.restore) == "function" then
        pcall(brolyRestore.restore)
    end
    local aoeTrace = S.brolyAoETrace
    S.brolyAoETrace = nil
    if aoeTrace then
        aoeTrace.active = false
        for _, connection in ipairs(aoeTrace.connections or {}) do
            pcall(function() connection:Disconnect() end)
        end
        aoeTrace.connections = {}
    end
    local localFreeze = S.brolyLocalFreeze
    S.brolyLocalFreeze = nil
    if localFreeze then
        if localFreeze.root and localFreeze.root.Parent then
            pcall(function()
                localFreeze.root.Anchored = localFreeze.originalAnchored
                localFreeze.root.AssemblyLinearVelocity = localFreeze.originalLinearVelocity
                localFreeze.root.AssemblyAngularVelocity = localFreeze.originalAngularVelocity
            end)
        end
        if localFreeze.humanoid and localFreeze.humanoid.Parent then
            pcall(function()
                localFreeze.humanoid.WalkSpeed = localFreeze.walkSpeed
                localFreeze.humanoid.AutoRotate = localFreeze.autoRotate
                if localFreeze.useJumpPower ~= nil then localFreeze.humanoid.UseJumpPower = localFreeze.useJumpPower end
                if localFreeze.jumpPower ~= nil then localFreeze.humanoid.JumpPower = localFreeze.jumpPower end
                if localFreeze.jumpHeight ~= nil then localFreeze.humanoid.JumpHeight = localFreeze.jumpHeight end
            end)
        end
    end
    local idleTest = S.brolyIdleTestRestore
    S.brolyIdleTestRestore = nil
    if idleTest then
        if idleTest.root and idleTest.root.Parent then
            pcall(function()
                if idleTest.humanoid and idleTest.humanoid.Parent and idleTest.humanoid.Health > 0 then
                    idleTest.root.CFrame = idleTest.cframe
                end
                idleTest.root.AssemblyLinearVelocity = Vector3.zero
                idleTest.root.AssemblyAngularVelocity = Vector3.zero
                idleTest.root.Anchored = idleTest.anchored
            end)
        end
        if idleTest.humanoid and idleTest.humanoid.Parent then
            pcall(function() idleTest.humanoid.AutoRotate = idleTest.autoRotate end)
        end
    end
    local replicationMonitor = S.brolyReplicationMonitor
    S.brolyReplicationMonitor = nil
    if replicationMonitor then replicationMonitor.active = false end
    local nudgeMonitor = S.brolyNudgeMonitor
    S.brolyNudgeMonitor = nil
    if nudgeMonitor then
        nudgeMonitor.active = false
        if nudgeMonitor.vectorForce then pcall(function() nudgeMonitor.vectorForce:Destroy() end) end
        if nudgeMonitor.attachment then pcall(function() nudgeMonitor.attachment:Destroy() end) end
    end
    local damageMonitor = S.brolyDamageMonitor
    S.brolyDamageMonitor = nil
    if damageMonitor then
        damageMonitor.active = false
        if damageMonitor.connection then
            pcall(function() damageMonitor.connection:Disconnect() end)
            damageMonitor.connection = nil
        end
    end
    if GFX.active or next(GFX.originals) ~= nil then gfxRestore(false) end
    S.farmOn, S.boomOn, S.questAuto, S.caseAuto, S.fruitAuto, S.mobAuto, S.kuramaAuto, S.kuramaAutoJoin, S.espOn = false, false, false, false, false, false, false, false, false
    S.kuramaRepeatPending, S.kuramaJoinedAwaitingBoss = false, false
    S.kuramaRespawnPending, S.kuramaMustRejoinAfterRespawn = false, false
    S.kuramaDeadCharacter, S.kuramaRespawnCharacter = nil, nil
    stopKuramaEvasion()
    for k in pairs(S.train) do S.train[k] = false end
    for _, c in ipairs(CONNS) do pcall(function() c:Disconnect() end) end
    for _, t in ipairs(THREADS) do
        if t ~= coroutine.running() then pcall(task.cancel, t) end
    end
    if espFolder and espFolder.Parent then espFolder:Destroy() end
    if S.gui then S.gui:Destroy() end
    if getgenv then getgenv().OGAFS_Stop = nil end
    print("[OGAFS] closed")
end
if getgenv then getgenv().OGAFS_Stop = shutdown end

local T = {
    bg = Color3.fromRGB(17, 13, 12), side = Color3.fromRGB(23, 17, 15),
    card = Color3.fromRGB(32, 24, 21), line = Color3.fromRGB(58, 42, 35),
    hot = Color3.fromRGB(255, 92, 36), amber = Color3.fromRGB(255, 176, 66),
    text = Color3.fromRGB(245, 236, 231), muted = Color3.fromRGB(154, 135, 126),
}

local function make(class, props, parent)
    local o = Instance.new(class)
    for k, v in pairs(props) do o[k] = v end
    o.Parent = parent
    return o
end
local function round(o, r) make("UICorner", {CornerRadius = UDim.new(0, r or 8)}, o) end
local function stroke(o, col) make("UIStroke", {Color = col or T.line,
    ApplyStrokeMode = Enum.ApplyStrokeMode.Border}, o) end

local function label(parent, text, x, y, w, h, size, col, bold)
    return make("TextLabel", {Text = text, Position = UDim2.new(0, x, 0, y),
        Size = UDim2.new(0, w, 0, h), BackgroundTransparency = 1, TextSize = size or 11,
        TextColor3 = col or T.text, Font = bold and Enum.Font.GothamBold or Enum.Font.GothamMedium,
        TextXAlignment = Enum.TextXAlignment.Left}, parent)
end

local function button(parent, text, x, y, w, h, cb, primary)
    local b = make("TextButton", {Text = text, Position = UDim2.new(0, x, 0, y),
        Size = UDim2.new(0, w, 0, h), BackgroundColor3 = primary and T.hot or T.card,
        TextColor3 = T.text, Font = Enum.Font.GothamBold, TextSize = 11}, parent)
    round(b)
    if not primary then stroke(b) end
    if cb then
        b.Activated:Connect(function()
            task.spawn(function()
                local ok, err = pcall(cb)
                if not ok then addLog("btn err: " .. tostring(err)) end
            end)
        end)
    end
    return b
end

local function toggle(parent, x, y, cb, initial)
    local on = initial and true or false
    local pill = button(parent, "", x, y, 42, 24)
    local knob = make("Frame", {Size = UDim2.new(0, 18, 0, 18),
        Position = UDim2.new(0, on and 21 or 3, 0, 3), BackgroundColor3 = T.text}, pill)
    round(knob, 9)
    local function setVisual(value)
        on = value and true or false
        pill.BackgroundColor3 = on and T.hot or T.card
        TweenService:Create(knob, TweenInfo.new(0.12),
            {Position = UDim2.new(0, on and 21 or 3, 0, 3)}):Play()
    end
    pill.BackgroundColor3 = on and T.hot or T.card
    pill.Activated:Connect(function()
        setVisual(not on)
        cb(on)
    end)
    return setVisual
end

local function field(parent, x, y, w, ph, init, cb)
    local tf = make("TextBox", {Position = UDim2.new(0, x, 0, y), Size = UDim2.new(0, w, 0, 28),
        BackgroundColor3 = T.bg, Text = init, PlaceholderText = ph, PlaceholderColor3 = T.muted,
        TextColor3 = T.text, Font = Enum.Font.Gotham, TextSize = 11,
        ClearTextOnFocus = false}, parent)
    round(tf); stroke(tf)
    tf.FocusLost:Connect(function() cb(tf.Text) end)
end

-- ============ NATIVE DIMENSION QUICK-TRAVEL HELPERS ============
local DIM = {}
function DIM.getDimensionPlayerGui()
    local ok, gui = pcall(function() return LP:FindFirstChildOfClass("PlayerGui") end)
    if ok and gui then return gui end
    return nil
end

function DIM.readCurrentDimension()
    local data = getPlayerData()
    if type(data) == "table" and type(data.SpawnDimension) == "string" then
        return data.SpawnDimension
    end
    return "Unknown"
end

function DIM.dimensionButtonText(buttonObject)
    local pieces = {tostring(buttonObject.Name or "")}
    if buttonObject:IsA("TextButton") then
        pieces[#pieces + 1] = tostring(buttonObject.Text or "")
    end
    local ok, descendants = pcall(function() return buttonObject:GetDescendants() end)
    if ok then
        for _, child in ipairs(descendants) do
            if child:IsA("TextLabel") or child:IsA("TextButton") then
                local text = tostring(child.Text or "")
                if text ~= "" then pieces[#pieces + 1] = text end
            end
        end
    end
    pieces[#pieces + 1] = tostring(buttonObject:GetFullName() or "")
    return table.concat(pieces, " "):lower()
end

function DIM.isOwnPanelObject(object)
    if not object or not S.gui then return false end
    local ok, result = pcall(function()
        return object == S.gui or object:IsDescendantOf(S.gui)
    end)
    return ok and result == true
end

function DIM.getGameMain()
    local playerGui = DIM.getDimensionPlayerGui()
    if not playerGui then return nil end
    local ok, main = pcall(function() return playerGui:FindFirstChild("Main") end)
    return ok and main or nil
end

function DIM.getGameCategory()
    local main = DIM.getGameMain()
    if not main then return nil end
    local ok, category = pcall(function() return main:FindFirstChild("Category") end)
    return ok and category or nil
end

function DIM.getNativePortalFrame()
    local main = DIM.getGameMain()
    if not main then return nil end
    local category = main:FindFirstChild("Category")
    local frames = category and category:FindFirstChild("Frames")
    return frames and frames:FindFirstChild("Portal") or nil
end

function DIM.guiObjectVisible(object)
    local node = object
    while node do
        if node:IsA("GuiObject") and not node.Visible then return false end
        if node:IsA("LayerCollector") then
            local ok, enabled = pcall(function() return node.Enabled end)
            if ok and enabled == false then return false end
        end
        node = node.Parent
    end
    return true
end

function DIM.resolveGuiButton(object)
    local node = object
    while node do
        if node:IsA("GuiButton") then return node end
        node = node.Parent
    end
    return nil
end

function DIM.matchesDimensionText(text, dimensionNumber)
    local needle = "dimension%s*" .. tostring(dimensionNumber) .. "%f[%D]"
    return tostring(text or ""):lower():find(needle) ~= nil
end

function DIM.findDimensionGuiButton(dimensionNumber)
    -- Only inspect the game's native Portal frame. The previous PlayerGui-wide
    -- search matched this script's own Dimension 1-6 buttons and clicked itself.
    local portalFrame = DIM.getNativePortalFrame()
    if not portalFrame or DIM.isOwnPanelObject(portalFrame) then return nil end
    local ok, descendants = pcall(function() return portalFrame:GetDescendants() end)
    if not ok then return nil end

    for _, object in ipairs(descendants) do
        if not DIM.isOwnPanelObject(object) and (object:IsA("GuiButton") or object:IsA("TextLabel")) then
            local searchText
            if object:IsA("GuiButton") then
                searchText = DIM.dimensionButtonText(object)
            else
                searchText = (tostring(object.Name or "") .. " " .. tostring(object.Text or "")):lower()
            end
            if DIM.matchesDimensionText(searchText, dimensionNumber) then
                local buttonObject = DIM.resolveGuiButton(object)
                if buttonObject and buttonObject.Parent and buttonObject:IsDescendantOf(portalFrame)
                    and not DIM.isOwnPanelObject(buttonObject) and DIM.guiObjectVisible(buttonObject) then
                    return buttonObject
                end
            end
        end
    end
    return nil
end

function DIM.findTravelMenuButton(excluded)
    -- Search only the game's category/navigation controls, never arbitrary
    -- buttons elsewhere in PlayerGui (e.g. Dungeon TP or unrelated skills).
    local category = DIM.getGameCategory()
    if not category or DIM.isOwnPanelObject(category) then return nil end
    local frames = category:FindFirstChild("Frames")
    local ok, descendants = pcall(function() return category:GetDescendants() end)
    if not ok then return nil end

    local candidates = {}
    for _, object in ipairs(descendants) do
        if object:IsA("GuiButton") and object.Parent and DIM.guiObjectVisible(object)
            and not DIM.isOwnPanelObject(object)
            and not (excluded and excluded[object])
            and not (frames and object:IsDescendantOf(frames)) then
            local parts = {tostring(object.Name or "")}
            if object:IsA("TextButton") then parts[#parts + 1] = tostring(object.Text or "") end
            local okChildren, children = pcall(function() return object:GetDescendants() end)
            if okChildren then
                for _, child in ipairs(children) do
                    if child:IsA("TextLabel") or child:IsA("TextButton") then
                        parts[#parts + 1] = tostring(child.Text or "")
                    end
                end
            end
            local text = table.concat(parts, " "):lower()
            local score = 0
            if text:match("^%s*portal%s*$") or text:match("%f[%a]portal%f[%A]") then score = 100
            elseif text:find("quick%s*travel") then score = 90
            elseif text:find("dimension%s*menu") or text:find("dimensions") then score = 80 end

            local isDestination = false
            for n = 1, 6 do
                if DIM.matchesDimensionText(text, n) then isDestination = true break end
            end
            if isDestination then score = 0 end
            if score > 0 then
                candidates[#candidates + 1] = {button = object, score = score, text = text}
            end
        end
    end
    table.sort(candidates, function(a, b) return a.score > b.score end)
    return candidates[1] and candidates[1].button or nil
end

function DIM.activateNativeGuiButton(buttonObject)
    if not buttonObject or not buttonObject.Parent or not DIM.guiObjectVisible(buttonObject) then
        return false, "button is not visible"
    end
    local okActive, active = pcall(function() return buttonObject.Active end)
    if okActive and active == false then return false, "button is disabled" end

    if type(firesignal) == "function" then
        local ok = pcall(firesignal, buttonObject.Activated)
        if ok then return true, "firesignal Activated" end
        ok = pcall(firesignal, buttonObject.MouseButton1Click)
        if ok then return true, "firesignal MouseButton1Click" end
    end

    -- Last client-input fallback: click the center of the real visible UI button.
    local ok, err = pcall(function()
        local center = buttonObject.AbsolutePosition + (buttonObject.AbsoluteSize / 2)
        VirtualUser:CaptureController()
        VirtualUser:Button1Down(center)
        task.wait(0.05)
        VirtualUser:Button1Up(center)
    end)
    if ok then return true, "VirtualUser screen click" end
    return false, tostring(err)
end

function DIM.dimensionAutomationBusy()
    if S.brolyAutoEnabled or S.kuramaAutoJoin
        or S.kuramaMasterEnabled or S.kuramaAuto or S.kuramaBusy or S.kuramaJoinBusy
        or S.fruitAuto or S.caseAuto or S.mobAuto or S.farmOn or S.questAuto or S.questFarm or S.boomOn then
        return true
    end
    for _, enabled in pairs(S.train) do
        if enabled then return true end
    end
    return false
end

function DIM.scanDimensionTravelUI()
    addLog("DIMENSIONS SCAN: current=" .. tostring(DIM.readCurrentDimension()))
    local main = DIM.getGameMain()
    local category = DIM.getGameCategory()
    local portalFrame = DIM.getNativePortalFrame()
    addLog("DIMENSIONS SCAN: game Main=" .. tostring(main ~= nil)
        .. " Category=" .. tostring(category ~= nil)
        .. " PortalFrame=" .. tostring(portalFrame ~= nil))

    if portalFrame then
        addLog("DIMENSIONS SCAN: native Portal frame visible=" .. tostring(DIM.guiObjectVisible(portalFrame))
            .. " path=" .. portalFrame:GetFullName())
    else
        addLog("DIMENSIONS SCAN: native Portal frame not found at Main.Category.Frames.Portal")
    end

    local opener = DIM.findTravelMenuButton({})
    if opener then
        addLog("DIMENSIONS SCAN: Portal navigation candidate=" .. opener:GetFullName())
    else
        addLog("DIMENSIONS SCAN: no verified Portal navigation button found")
    end

    local count = 0
    if portalFrame then
        local ok, descendants = pcall(function() return portalFrame:GetDescendants() end)
        if ok then
            for _, object in ipairs(descendants) do
                if not DIM.isOwnPanelObject(object) and (object:IsA("GuiButton") or object:IsA("TextLabel") or object:IsA("TextBox")) then
                    local objectText = tostring(object.Name or "")
                    if object:IsA("TextLabel") or object:IsA("TextBox") or object:IsA("TextButton") then
                        objectText = tostring(object.Text or "")
                    end
                    local path = object:GetFullName()
                    addLog("  NATIVE UI | " .. object.ClassName .. " | visible=" .. tostring(DIM.guiObjectVisible(object))
                        .. " | text=" .. tostring(objectText):sub(1, 48) .. " | " .. path)
                    count = count + 1
                    if count >= 32 then
                        addLog("DIMENSIONS SCAN: native Portal UI output capped at 32 controls")
                        break
                    end
                end
            end
        end
    end
    if portalFrame and count == 0 then
        addLog("DIMENSIONS SCAN: Portal frame has no readable text controls; use Inspect Portal UI for full tree")
    end
end

function DIM.scanNativePortalUI()
    local portalFrame = DIM.getNativePortalFrame()
    if not portalFrame then
        addLog("NATIVE PORTAL UI: missing Main.Category.Frames.Portal")
        return
    end
    addLog("NATIVE PORTAL UI: path=" .. portalFrame:GetFullName()
        .. " visible=" .. tostring(DIM.guiObjectVisible(portalFrame)))

    local ok, descendants = pcall(function() return portalFrame:GetDescendants() end)
    if not ok then
        addLog("NATIVE PORTAL UI: could not read descendants")
        return
    end

    local count = 0
    for _, object in ipairs(descendants) do
        if object:IsA("GuiObject") then
            local textValue = ""
            if object:IsA("TextLabel") or object:IsA("TextButton") or object:IsA("TextBox") then
                textValue = tostring(object.Text or ""):gsub("\n", " ")
            end
            local active = object:IsA("GuiButton") and tostring(object.Active) or "n/a"
            local visible = tostring(DIM.guiObjectVisible(object))
            addLog(string.format("  PORTAL UI | %s | visible=%s | active=%s | text=%s | %s",
                object.ClassName, visible, active, textValue:sub(1, 42), object:GetFullName()))
            count = count + 1
        elseif object:IsA("ValueBase") then
            local valueText = tostring(object.Value)
            addLog("  PORTAL VALUE | " .. object.ClassName .. " | " .. object.Name
                .. "=" .. valueText:sub(1, 64) .. " | " .. object:GetFullName())
            count = count + 1
        end
        if count >= 55 then
            addLog("NATIVE PORTAL UI: output capped at 55 objects")
            break
        end
    end

    local container = portalFrame:FindFirstChild("Container", true)
    local confirm = container and container:FindFirstChild("Confirm", true)
    if confirm then
        local buttonObject = DIM.resolveGuiButton(confirm)
        addLog("NATIVE PORTAL CONFIRM: found=" .. tostring(true)
            .. " class=" .. confirm.ClassName
            .. " visible=" .. tostring(DIM.guiObjectVisible(confirm))
            .. " button=" .. tostring(buttonObject and buttonObject:GetFullName() or "none"))
    else
        addLog("NATIVE PORTAL CONFIRM: not found")
    end
end


function DIM.readPortalConfirmationState()
    local portalFrame = DIM.getNativePortalFrame()
    if not portalFrame then return nil, nil, nil, "Portal frame missing" end
    local container = portalFrame:FindFirstChild("Container")
    if not container then return nil, nil, nil, "Portal container missing" end

    local confirmObject = container:FindFirstChild("Confirm", true)
    local confirmButton = confirmObject and DIM.resolveGuiButton(confirmObject) or nil
    local teleportValue = container:FindFirstChild("TeleportTo", true)
    local detailsObject = container:FindFirstChild("Details", true)
    local detailsText = detailsObject and tostring(detailsObject.Text or "") or ""
    local teleportText = teleportValue and tostring(teleportValue.Value or "") or ""
    return confirmButton, teleportText, detailsText, nil
end

function DIM.confirmDestinationPortalTravel(dimensionNumber, row)
    local targetName = "Dimension " .. tostring(dimensionNumber)
    if not row or row.destination ~= dimensionNumber then
        return false, "portal row does not explicitly match " .. targetName
    end

    local prompt = row.prompt
    if not prompt or not prompt.Parent then
        return false, "destination portal has no associated ProximityPrompt"
    end
    local actionText = tostring(prompt.ActionText or ""):lower()
    local objectText = tostring(prompt.ObjectText or ""):lower()
    if not actionText:find("enter portal", 1, true)
        or not DIM.matchesDimensionText(objectText, dimensionNumber) then
        return false, "prompt label does not verify " .. targetName
    end

    local confirmButton, teleportText, detailsText
    local deadline = os.clock() + 6
    repeat
        confirmButton, teleportText, detailsText = DIM.readPortalConfirmationState()
        if confirmButton and confirmButton.Parent and DIM.guiObjectVisible(confirmButton) then break end
        task.wait(0.2)
    until os.clock() >= deadline

    if not confirmButton or not confirmButton.Parent or not DIM.guiObjectVisible(confirmButton) then
        return false, "native Confirm Travel button did not become visible"
    end

    local confirmText = ""
    if confirmButton:IsA("TextButton") then
        confirmText = tostring(confirmButton.Text or "")
    end
    if not confirmText:lower():find("confirm travel", 1, true) then
        return false, "native confirmation control text was not Confirm Travel"
    end

    addLog("PORTAL CONFIRM: prompt=" .. tostring(prompt.ActionText) .. "/" .. tostring(prompt.ObjectText)
        .. " | target=" .. targetName)
    addLog("PORTAL CONFIRM: TeleportTo=" .. (teleportText ~= "" and teleportText or "<blank>")
        .. " | details=" .. (detailsText ~= "" and detailsText:gsub("\n", " "):sub(1, 100) or "<blank>"))

    local clicked, method = DIM.activateNativeGuiButton(confirmButton)
    if not clicked then
        return false, "Confirm Travel activation failed: " .. tostring(method)
    end
    addLog("PORTAL CONFIRM: clicked Confirm Travel via " .. tostring(method)
        .. " | " .. confirmButton:GetFullName())
    return true, method
end

function DIM.openNativeDimensionMenu()
    local portalFrame = DIM.getNativePortalFrame()
    if portalFrame and DIM.guiObjectVisible(portalFrame) then
        addLog("DIMENSIONS MENU: native Portal frame is already visible")
        return true
    end

    local opener = DIM.findTravelMenuButton({})
    if not opener then
        addLog("DIMENSIONS MENU: no verified Portal navigation button; approach an in-world portal first")
        return false
    end
    local ok, method = DIM.activateNativeGuiButton(opener)
    addLog("DIMENSIONS MENU: " .. (ok and "opened via " or "open failed via ")
        .. tostring(method) .. " | " .. opener:GetFullName())
    if not ok then return false end
    task.wait(0.45)
    portalFrame = DIM.getNativePortalFrame()
    return portalFrame ~= nil and DIM.guiObjectVisible(portalFrame)
end

local function dimensionPortalAncestorNames(instance)
    local pieces = {}
    local node = instance
    for _ = 1, 6 do
        if not node or node == Workspace then break end
        pieces[#pieces + 1] = tostring(node.Name or "")
        node = node.Parent
    end
    return table.concat(pieces, " "):lower()
end

function DIM.portalDestinationFromText(text)
    local value = tostring(text or ""):lower()
    for n = 1, 6 do
        if DIM.matchesDimensionText(value, n)
            or value:find("dim%s*" .. tostring(n) .. "%f[%D]")
            or value:find("portal%s*" .. tostring(n) .. "%f[%D]") then
            return n
        end
    end
    return nil
end

local function dimensionPortalPartFor(instance)
    if not instance then return nil end
    if instance:IsA("BasePart") then return instance end
    local node = instance.Parent
    for _ = 1, 8 do
        if not node or node == Workspace then break end
        if node:IsA("BasePart") then return node end
        node = node.Parent
    end
    return nil
end

local function dimensionPortalContext(part)
    local pieces = {dimensionPortalAncestorNames(part)}
    local node = part
    local modelRoot = part
    for _ = 1, 5 do
        if not node or node == Workspace then break end
        if node:IsA("Model") then modelRoot = node end
        node = node.Parent
    end

    -- Portal destination labels commonly live on a BillboardGui/SurfaceGui
    -- attached to the portal model rather than on the visible portal part.
    local ok, descendants = pcall(function() return modelRoot:GetDescendants() end)
    if ok then
        local added = 0
        for _, child in ipairs(descendants) do
            if child:IsA("TextLabel") or child:IsA("TextButton") or child:IsA("TextBox") then
                local text = tostring(child.Text or "")
                if text ~= "" and added < 24 then
                    pieces[#pieces + 1] = text
                    added = added + 1
                end
            elseif child:IsA("ProximityPrompt") then
                pieces[#pieces + 1] = tostring(child.ActionText or "")
                pieces[#pieces + 1] = tostring(child.ObjectText or "")
            end
        end
    end

    -- Some maps store a destination number as a Model/BasePart attribute.
    local attributeNodes = {part, modelRoot}
    for _, target in ipairs(attributeNodes) do
        for _, key in ipairs({"Dimension", "Destination", "TargetDimension", "World", "DimensionNumber"}) do
            local success, attribute = pcall(function() return target:GetAttribute(key) end)
            if success and attribute ~= nil then pieces[#pieces + 1] = tostring(attribute) end
        end
    end
    return table.concat(pieces, " "):lower(), modelRoot
end

function DIM.scanWorldDimensionPortals()
    local ok, descendants = pcall(function() return Workspace:GetDescendants() end)
    if not ok then
        addLog("DIMENSIONS PORTAL SCAN: Workspace descendants unavailable")
        return {}
    end

    local byPart = {}
    local function addCandidate(part, interaction)
        if not part or not part:IsA("BasePart") or not part:IsDescendantOf(Workspace) then return end
        local context, modelRoot = dimensionPortalContext(part)
        if not context:find("portal", 1, true) and not context:find("dimension", 1, true)
            and not context:find("world gate", 1, true) then
            return
        end
        local row = byPart[part]
        if not row then
            row = {
                part = part,
                model = modelRoot,
                context = context,
                destination = DIM.portalDestinationFromText(context),
                prompt = nil,
                clickDetector = nil,
            }
            byPart[part] = row
        end
        if interaction and interaction:IsA("ProximityPrompt") then row.prompt = interaction end
        if interaction and interaction:IsA("ClickDetector") then row.clickDetector = interaction end
    end

    for _, object in ipairs(descendants) do
        if object:IsA("BasePart") then
            addCandidate(object, nil)
        elseif object:IsA("ProximityPrompt") or object:IsA("ClickDetector") then
            addCandidate(dimensionPortalPartFor(object), object)
        end
    end

    local candidates = {}
    for _, row in pairs(byPart) do
        if not row.prompt then
            local okPrompt, prompt = pcall(function() return row.model:FindFirstChildWhichIsA("ProximityPrompt", true) end)
            if okPrompt then row.prompt = prompt end
        end
        if not row.clickDetector then
            local okClick, click = pcall(function() return row.model:FindFirstChildWhichIsA("ClickDetector", true) end)
            if okClick then row.clickDetector = click end
        end
        candidates[#candidates + 1] = row
    end
    table.sort(candidates, function(a, b)
        local ar = hrp()
        local da = ar and (a.part.Position - ar.Position).Magnitude or math.huge
        local db = ar and (b.part.Position - ar.Position).Magnitude or math.huge
        return da < db
    end)

    addLog("DIMENSIONS PORTAL SCAN: found " .. tostring(#candidates) .. " portal-like parts")
    local portalRoot = Workspace:FindFirstChild("Portal")
    if portalRoot then
        local children = portalRoot:GetChildren()
        addLog("DIMENSIONS PORTAL ROOT: " .. portalRoot:GetFullName() .. " | direct children=" .. tostring(#children))
    end
    for index, row in ipairs(candidates) do
        if index > 10 then
            addLog("DIMENSIONS PORTAL SCAN: output capped at 10 nearest parts")
            break
        end
        local root = hrp()
        local distance = root and (row.part.Position - root.Position).Magnitude or -1
        local interaction = row.prompt and ("prompt=" .. tostring(row.prompt.ActionText) .. "/" .. tostring(row.prompt.ObjectText)
            .. " | promptPath=" .. row.prompt:GetFullName()
            .. " | maxDist=" .. tostring(row.prompt.MaxActivationDistance)
            .. " | key=" .. tostring(row.prompt.KeyboardKeyCode))
            or (row.clickDetector and "ClickDetector") or (row.part:FindFirstChild("TouchInterest") and "TouchInterest") or "touch candidate"
        local pos = row.part.Position
        local size = row.part.Size
        addLog(string.format("  PORTAL %02d | dest=%s | dist=%.1f | pos=(%.1f,%.1f,%.1f) | size=(%.1f,%.1f,%.1f) | CanTouch=%s | %s | %s",
            index, tostring(row.destination or "unknown"), distance,
            pos.X, pos.Y, pos.Z, size.X, size.Y, size.Z, tostring(row.part.CanTouch), interaction, row.part:GetFullName()))
    end
    if #candidates == 0 then
        addLog("DIMENSIONS PORTAL SCAN: no portal-named parts found; check whether the portal is streamed in or named differently")
    end
    return candidates
end

function DIM.findWorldDimensionPortal(dimensionNumber)
    local candidates = DIM.scanWorldDimensionPortals()
    local matches = {}
    for _, row in ipairs(candidates) do
        if row.destination == dimensionNumber then
            matches[#matches + 1] = row
        end
    end
    if #matches == 0 then
        addLog("DIMENSIONS PORTAL: no portal explicitly identified as Dimension " .. tostring(dimensionNumber))
        return nil
    end
    table.sort(matches, function(a, b)
        local root = hrp()
        local da = root and (a.part.Position - root.Position).Magnitude or math.huge
        local db = root and (b.part.Position - root.Position).Magnitude or math.huge
        return da < db
    end)
    if #matches > 1 then
        addLog("DIMENSIONS PORTAL: multiple candidates match Dimension " .. tostring(dimensionNumber)
            .. "; using nearest marked portal")
    end
    return matches[1]
end

function DIM.approachAndActivatePortal(row)
    if not row or not row.part or not row.part.Parent then return false, "portal part unavailable" end
    local character = LP.Character
    local root = hrp()
    local humanoid = character and character:FindFirstChildOfClass("Humanoid")
    if not (character and root and humanoid and humanoid.Health > 0) then
        return false, "living character/root unavailable"
    end

    local prompt = row.prompt
    local part = row.part
    if prompt and prompt.Parent then
        local promptNode = prompt.Parent
        for _ = 1, 5 do
            if not promptNode then break end
            if promptNode:IsA("BasePart") then
                part = promptNode
                break
            end
            promptNode = promptNode.Parent
        end
    end
    local maxDistance = prompt and tonumber(prompt.MaxActivationDistance) or 8
    if not maxDistance or maxDistance <= 0 then maxDistance = 8 end
    local standOff = math.max(2, math.min(5, maxDistance - 1))
    local targetPosition = part.Position + part.CFrame.LookVector * standOff + Vector3.new(0, 1.5, 0)
    local okMove, moveError = pcall(function()
        root.Anchored = false
        root.CFrame = CFrame.lookAt(targetPosition, part.Position)
        root.AssemblyLinearVelocity = Vector3.zero
        root.AssemblyAngularVelocity = Vector3.zero
    end)
    if not okMove then return false, "approach failed: " .. tostring(moveError) end

    task.wait(0.35)
    if not part.Parent or LP.Character ~= character or humanoid.Health <= 0 then
        return false, "portal/character changed during approach"
    end

    local attempts = {}
    if prompt and prompt.Parent and prompt.Enabled then
        if type(fireproximityprompt) == "function" then
            local fired, err = pcall(fireproximityprompt, prompt)
            attempts[#attempts + 1] = fired and "ProximityPrompt" or ("prompt failed: " .. tostring(err))
            if fired then return true, "fireproximityprompt" end
        end
        local keyCode = prompt.KeyboardKeyCode
        if keyCode and keyCode ~= Enum.KeyCode.Unknown then
            local okService, vim = pcall(function() return game:GetService("VirtualInputManager") end)
            if okService and vim then
                local fired = pcall(function()
                    vim:SendKeyEvent(true, keyCode, false, game)
                    task.wait(0.08)
                    vim:SendKeyEvent(false, keyCode, false, game)
                end)
                attempts[#attempts + 1] = fired and ("prompt key " .. keyCode.Name) or "prompt key failed"
                if fired then return true, "VirtualInputManager prompt key" end
            end
        end
    end

    local click = row.clickDetector
    if click and click.Parent and type(fireclickdetector) == "function" then
        local fired, err = pcall(fireclickdetector, click)
        attempts[#attempts + 1] = fired and "ClickDetector" or ("click failed: " .. tostring(err))
        if fired then return true, "fireclickdetector" end
    end

    if type(firetouchinterest) == "function" then
        local touched, err = pcall(function()
            firetouchinterest(root, part, 0)
            task.wait(0.10)
            firetouchinterest(root, part, 1)
        end)
        attempts[#attempts + 1] = touched and "touch" or ("touch failed: " .. tostring(err))
        if touched then return true, "firetouchinterest" end
    end

    return false, #attempts > 0 and table.concat(attempts, ", ") or "no supported prompt/click/touch interaction found"
end

function DIM.requestDimensionTravel(dimensionNumber)
    if S.dimensionBusy then
        addLog("DIMENSIONS: another travel request is already running")
        return
    end
    if DIM.dimensionAutomationBusy() then
        addLog("DIMENSIONS BLOCKED: stop Kurama, fruit, case, farm, quest, training, and other movement automation first")
        if S.dimensionStatusLabel and S.dimensionStatusLabel.Parent then
            S.dimensionStatusLabel.Text = "Blocked | stop active automation first"
        end
        return
    end

    S.dimensionBusy = true
    task.spawn(function()
        local ok,err=pcall(function()
            local targetName = "Dimension " .. tostring(dimensionNumber)
            local initialDimension = DIM.readCurrentDimension()
            if initialDimension == targetName then
                addLog("DIMENSIONS: already in " .. targetName)
                if S.dimensionStatusLabel and S.dimensionStatusLabel.Parent then
                    S.dimensionStatusLabel.Text = "Current: " .. targetName
                end
                S.dimensionBusy = false
                return
            end

            addLog("DIMENSIONS: requesting " .. targetName .. " from " .. tostring(initialDimension))

            -- Use the destination-labelled physical portal, then complete the game's
            -- own Confirm Travel step. The portal prompt and model must both match.
            local portal = DIM.findWorldDimensionPortal(dimensionNumber)
            if portal then
                addLog("DIMENSIONS PORTAL: approaching " .. portal.part:GetFullName())
                local activated, activationMethod = DIM.approachAndActivatePortal(portal)
                if activated then
                    addLog("DIMENSIONS PORTAL: prompt activated via " .. tostring(activationMethod))
                    if S.dimensionStatusLabel and S.dimensionStatusLabel.Parent then
                        S.dimensionStatusLabel.Text = "Portal opened | confirming " .. targetName .. "..."
                    end

                    local confirmStarted, confirmMethod = DIM.confirmDestinationPortalTravel(dimensionNumber, portal)
                    if confirmStarted then
                        local portalDeadline = os.clock() + 20
                        while os.clock() < portalDeadline do
                            task.wait(0.35)
                            if DIM.readCurrentDimension() == targetName then
                                addLog("DIMENSIONS CONFIRMED: portal travel reached " .. targetName)
                                if S.dimensionStatusLabel and S.dimensionStatusLabel.Parent then
                                    S.dimensionStatusLabel.Text = "Current: " .. targetName
                                end
                                S.dimensionBusy = false
                                return
                            end
                        end
                        addLog("DIMENSIONS NOT CONFIRMED: Confirm Travel was clicked via " .. tostring(confirmMethod)
                            .. " but SpawnDimension remains " .. tostring(DIM.readCurrentDimension()))
                        if S.dimensionStatusLabel and S.dimensionStatusLabel.Parent then
                            S.dimensionStatusLabel.Text = "Confirm clicked | not verified"
                        end
                        S.dimensionBusy = false
                        return
                    else
                        addLog("DIMENSIONS PORTAL: confirmation not attempted | " .. tostring(confirmMethod))
                        addLog("DIMENSIONS TIP: leave the portal dialog open and run Scan Portals + UI for diagnostics")
                        if S.dimensionStatusLabel and S.dimensionStatusLabel.Parent then
                            S.dimensionStatusLabel.Text = "Portal prompt fired | confirm not found"
                        end
                        S.dimensionBusy = false
                        return
                    end
                else
                    addLog("DIMENSIONS PORTAL ERROR: " .. tostring(activationMethod))
                    if S.dimensionStatusLabel and S.dimensionStatusLabel.Parent then
                        S.dimensionStatusLabel.Text = "Portal interaction failed"
                    end
                    S.dimensionBusy = false
                    return
                end
            else
                addLog("DIMENSIONS PORTAL: no destination-labelled portal found; checking native GUI fallback")
            end

            local targetButton = DIM.findDimensionGuiButton(dimensionNumber)
            if not targetButton then
                DIM.openNativeDimensionMenu()
                task.wait(0.25)
                targetButton = DIM.findDimensionGuiButton(dimensionNumber)
            end

            if not targetButton then
                DIM.scanNativePortalUI()
                addLog("DIMENSIONS ERROR: no verified " .. targetName
                    .. " destination control exists inside the game's native Portal frame")
                addLog("DIMENSIONS TIP: approach the physical portal and open its destination interface, then scan again")
                if S.dimensionStatusLabel and S.dimensionStatusLabel.Parent then
                    S.dimensionStatusLabel.Text = targetName .. " control not found | open Portal UI"
                end
                S.dimensionBusy = false
                return
            end

            local buttonText = DIM.dimensionButtonText(targetButton)
            if buttonText:find("locked") then
                addLog("DIMENSIONS BLOCKED: " .. targetName .. " is marked locked by the game")
                if S.dimensionStatusLabel and S.dimensionStatusLabel.Parent then
                    S.dimensionStatusLabel.Text = targetName .. " is locked by the game"
                end
                S.dimensionBusy = false
                return
            end

            local clicked, method = DIM.activateNativeGuiButton(targetButton)
            if not clicked then
                addLog("DIMENSIONS ERROR: could not activate " .. targetName .. " | " .. tostring(method))
                if S.dimensionStatusLabel and S.dimensionStatusLabel.Parent then
                    S.dimensionStatusLabel.Text = "Could not activate " .. targetName
                end
                S.dimensionBusy = false
                return
            end
            addLog("DIMENSIONS: selected " .. targetName .. " via " .. tostring(method)
                .. " | " .. targetButton:GetFullName())
            if S.dimensionStatusLabel and S.dimensionStatusLabel.Parent then
                S.dimensionStatusLabel.Text = "Travel requested: " .. targetName .. " | verifying..."
            end

            local confirmed = false
            local deadline = os.clock() + 12
            while os.clock() < deadline do
                task.wait(0.4)
                local current = DIM.readCurrentDimension()
                if current == targetName then
                    confirmed = true
                    break
                end
            end
            local finalDimension = DIM.readCurrentDimension()
            if confirmed then
                addLog("DIMENSIONS CONFIRMED: current dimension is now " .. targetName)
                if S.dimensionStatusLabel and S.dimensionStatusLabel.Parent then
                    S.dimensionStatusLabel.Text = "Current: " .. targetName
                end
            else
                addLog("DIMENSIONS NOT CONFIRMED: SpawnDimension still reads " .. tostring(finalDimension)
                    .. "; destination may be locked, or the native travel action was rejected")
                if S.dimensionStatusLabel and S.dimensionStatusLabel.Parent then
                    S.dimensionStatusLabel.Text = "Not confirmed | data says " .. tostring(finalDimension)
                end
            end
            S.dimensionBusy = false
        end)
        S.dimensionBusy = false
        if not ok then
            addLog("DIMENSIONS ERROR: protected travel worker failed: "..tostring(err))
            if S.dimensionStatusLabel and S.dimensionStatusLabel.Parent then
                S.dimensionStatusLabel.Text = "Travel error | see Logs"
            end
        end
    end)
end
-- ============ END NATIVE DIMENSION QUICK-TRAVEL HELPERS ============

local function buildUI()
    local W, H = 440, 360
    local playerGui = LP:WaitForChild("PlayerGui", 10)
    if not playerGui then error("PlayerGui unavailable; cannot build OG AFS v109 panel") end

    -- Remove any stale OG AFS panel left by an older executor-cached release.
    for _, child in ipairs(playerGui:GetChildren()) do
        if child:IsA("ScreenGui") and child.Name:match("^OGAFS_PanelV%d+$") then
            pcall(function() child:Destroy() end)
        end
    end

    local sg = make("ScreenGui", {Name = "OGAFS_PanelV109", ResetOnSpawn = false,
        DisplayOrder = 999999}, playerGui)
    S.gui = sg

    local main = make("Frame", {Size = UDim2.new(0, W, 0, H), AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.new(0.5, 0, 0.5, 0), BackgroundColor3 = T.bg, Active = true}, sg)
    round(main, 14); stroke(main)
    local scale = make("UIScale", {}, main)
    local function fit()
        local v = sg.AbsoluteSize
        if v.X > 0 then scale.Scale = math.min(1, (v.X - 16) / W, (v.Y - 16) / H) end
    end
    sg:GetPropertyChangedSignal("AbsoluteSize"):Connect(fit)
    fit()

    local function draggable(handle, target)
        local moved = false
        handle.InputBegan:Connect(function(i)
            if i.UserInputType ~= Enum.UserInputType.Touch
                and i.UserInputType ~= Enum.UserInputType.MouseButton1 then return end
            local from, pos = i.Position, target.Position
            moved = false
            local move, stop
            move = UserInputService.InputChanged:Connect(function(j)
                if j == i or j.UserInputType == Enum.UserInputType.MouseMovement then
                    local d = j.Position - from
                    if d.Magnitude > 6 then moved = true end
                    target.Position = UDim2.new(pos.X.Scale, pos.X.Offset + d.X,
                        pos.Y.Scale, pos.Y.Offset + d.Y)
                end
            end)
            stop = i.Changed:Connect(function()
                if i.UserInputState == Enum.UserInputState.End then
                    move:Disconnect(); stop:Disconnect()
                end
            end)
            CONNS[#CONNS + 1] = move
        end)
        return function() return moved end
    end

    local header = make("Frame", {Size = UDim2.new(1, 0, 0, 38), BackgroundTransparency = 1,
        Active = true}, main)
    draggable(header, main)
    local mark = make("Frame", {Position = UDim2.new(0, 12, 0, 11), Size = UDim2.new(0, 16, 0, 16),
        Rotation = 45, BackgroundColor3 = T.hot}, header)
    round(mark, 4)
    label(header, "OG AFS", 38, 0, 70, 38, 14, T.text, true)
    local page = label(header, "Home", 112, 0, 160, 38, 11, T.muted)
    label(header, "v109", 278, 0, 70, 38, 10, T.hot, true)

    local pill = button(sg, "OG AFS", 0, 0, 96, 36, nil, true)
    pill.Position = UDim2.new(0, 12, 0.3, 0)
    pill.Visible = false
    local wasDragged = draggable(pill, pill)
    pill.Activated:Connect(function()
        if not wasDragged() then pill.Visible = false; main.Visible = true end
    end)
    button(header, "-", W - 74, 5, 30, 28, function() main.Visible = false; pill.Visible = true end)
    button(header, "X", W - 39, 5, 30, 28, shutdown, true)

    -- Scrollable navigation. Fruits is deliberately placed near the top so it
    -- remains visible on short/mobile screens instead of being buried below tabs.
    local side = make("ScrollingFrame", {Position = UDim2.new(0, 0, 0, 38),
        Size = UDim2.new(0, 84, 1, -38), BackgroundColor3 = T.side,
        BorderSizePixel = 0, ClipsDescendants = true, Active = true,
        CanvasSize = UDim2.new(0, 0, 0, 380), ScrollingDirection = Enum.ScrollingDirection.Y,
        ScrollBarThickness = 3, ScrollBarImageColor3 = T.hot,
        ElasticBehavior = Enum.ElasticBehavior.WhenScrollable}, main)
    round(side, 14)

    local pages, tabs = {}, {}
    local function show(name)
        for n, p in pairs(pages) do
            p.Visible = n == name
            tabs[n].BackgroundColor3 = n == name and T.hot or T.card
            tabs[n].TextColor3 = n == name and T.text or T.muted
        end
        page.Text = name
    end
    local navOrder = {"Home", "Dimensions", "Fruits", "Train", "TP", "Farm", "Quest", "Cases", "Kurama", "Broly", "Optimize", "ESP", "Logs"}
    for i, name in ipairs(navOrder) do
        pages[name] = make("ScrollingFrame", {Position = UDim2.new(0, 92, 0, 40),
            Size = UDim2.new(1, -98, 1, -46), BackgroundTransparency = 1, BorderSizePixel = 0,
            ScrollBarThickness = 3, ScrollBarImageColor3 = T.hot, CanvasSize = UDim2.new(),
            AutomaticCanvasSize = Enum.AutomaticSize.Y, Visible = false}, main)
        local displayName = name == "Fruits" and "FRUITS" or (name == "Dimensions" and "DIMS" or name)
        tabs[name] = button(side, displayName, 7, 5 + (i - 1) * 30, 70, 28,
            function() show(name) end, name == "Fruits")
        local tabStroke = tabs[name]:FindFirstChildOfClass("UIStroke")
        if tabStroke then tabStroke:Destroy() end
        if name == "Fruits" then
            tabs[name].BackgroundColor3 = T.hot
            tabs[name].TextColor3 = T.text
        end
    end

    local function card(p, x, y, w, h)
        local c = make("Frame", {Position = UDim2.new(0, x, 0, y), Size = UDim2.new(0, w, 0, h),
            BackgroundColor3 = T.card}, pages[p])
        round(c, 10); stroke(c)
        return c
    end

    for i, stat in ipairs(STAT_NAMES) do
        local c = card("Home", ((i - 1) % 2) * 82 + 1, math.floor((i - 1) / 2) * 62 + 2, 76, 56)
        label(c, stat, 9, 7, 64, 12, 10, T.muted)
        S.statChips[stat] = label(c, "-", 9, 25, 64, 22, 17, T.text, true)
    end

    local radar = card("Home", 167, 2, 170, 180)
    label(radar, "Stat balance", 10, 6, 120, 14, 11, T.text, true)
    local CX, CY, R = 85, 100, 56
    local function point(i, r)
        local a = math.rad(-90 + (i - 1) * 60)
        return Vector2.new(CX + math.cos(a) * r, CY + math.sin(a) * r)
    end
    local function line(a, b, col, th, f)
        f = f or make("Frame", {AnchorPoint = Vector2.new(0.5, 0.5), BorderSizePixel = 0}, radar)
        local d, m = b - a, (a + b) / 2
        f.Position = UDim2.new(0, m.X, 0, m.Y)
        f.Size = UDim2.new(0, d.Magnitude, 0, th)
        f.Rotation = math.deg(math.atan2(d.Y, d.X))
        f.BackgroundColor3 = col
        return f
    end
    for i = 1, 6 do
        for ring = 1, 3 do line(point(i, R * ring / 3), point(i + 1, R * ring / 3), T.line, 1) end
        line(Vector2.new(CX, CY), point(i, R), T.line, 1)
        local p = point(i, R + 12)
        label(radar, STAT_NAMES[i]:sub(1, 3), p.X - 10, p.Y - 6, 22, 12, 9, T.muted)
    end
    local edges = {}
    for i = 1, 6 do edges[i] = line(point(i, 0), point(i + 1, 0), T.amber, 2) end

    task.spawn(function()
        while true do
            local vals, top = readStatsCached(), 0
            for _, v in pairs(vals) do top = math.max(top, v) end
            local pts = {}
            for i, stat in ipairs(STAT_NAMES) do
                local v = vals[stat]
                if S.statChips[stat] then S.statChips[stat].Text = v and fmt(v) or "-" end
                pts[i] = point(i, top > 0 and R * (v or 0) / top or 0)
            end
            for i = 1, 6 do line(pts[i], pts[i % 6 + 1], T.amber, 2, edges[i]) end
            task.wait(2.5)
        end
    end)

    button(pages.Train, "TP lowest stat", 1, 2, 110, 28, function()
        local chosen, low = "Strength", math.huge
        for stat, v in pairs(readStatsCached()) do
            if v < low then chosen, low = stat, v end
        end
        tpBestForStat(chosen)
    end, true)
    button(pages.Train, "Scan tiers", 117, 2, 90, 28, scanPadTiers)
    field(pages.Train, 213, 2, 80, "interval", tostring(S.trainInterval), function(v)
        S.trainInterval = math.max(0.1, tonumber(v) or 1)
    end)

    for i, stat in ipairs(STAT_NAMES) do
        local c = card("Train", 1, 36 + (i - 1) * 44, 336, 38)
        label(c, stat, 12, 0, 100, 38, 12, T.text, true)
        button(c, "TP", 160, 6, 46, 26, function() tpBestForStat(stat) end)
        button(c, "Fire", 212, 6, 56, 26, function() trainOnce(stat) end)
        toggle(c, 282, 7, function(v)
            S.train[stat] = v
            if v then
                if stat == "Sword" and S.autoSword then equipBestSword() end
                tpBestForStat(stat)
            end
        end)
    end

    local sc = card("Train", 1, 36 + 6 * 44, 336, 48)
    label(sc, "Auto best sword", 12, 2, 150, 18, 11, T.text, true)
    local swLbl = label(sc, "sword: -", 12, 20, 200, 16, 9, T.muted)
    button(sc, "Equip now", 212, 11, 60, 26, function()
        local b = equipBestSword(true)
        if b and swLbl.Parent then swLbl.Text = string.format("sword: %s x%s", b.name, fmt(b.mult)) end
    end)
    toggle(sc, 282, 12, function(v)
        S.autoSword = v
        addLog("auto sword = " .. tostring(v))
        if v then
            local b = equipBestSword(true)
            if b and swLbl.Parent then swLbl.Text = string.format("sword: %s x%s", b.name, fmt(b.mult)) end
        end
    end, S.autoSword)
    task.spawn(function()
        while true do
            task.wait(3)
            local b = bestOwnedSword()
            if b and swLbl and swLbl.Parent then
                swLbl.Text = string.format("sword: %s x%s", b.name, fmt(b.mult))
            end
        end
    end)

    -- ============ DIMENSIONS TAB ============
    do
    local dc = card("Dimensions", 1, 2, 336, 164)
    label(dc, "Native Dimension Travel | 1 through 6", 12, 7, 270, 22, 12, T.text, true)
    S.dimensionStatusLabel = label(dc, "Current: " .. tostring(DIM.readCurrentDimension()), 12, 31, 312, 18, 9, T.amber)
    local dimensionButtons = {1, 2, 3, 4, 5, 6}
    for index, dimensionNumber in ipairs(dimensionButtons) do
        local col = (index - 1) % 3
        local row = math.floor((index - 1) / 3)
        local targetDimension = dimensionNumber
        button(dc, "Dimension " .. tostring(targetDimension), 12 + col * 106, 58 + row * 38,
            98, 32, function()
                DIM.requestDimensionTravel(targetDimension)
            end, targetDimension == 1)
    end
    button(dc, "Open travel menu", 12, 136, 148, 24, function()
        task.spawn(function()
            if not DIM.openNativeDimensionMenu() then
                addLog("DIMENSIONS MENU: no visible Quick Travel / Teleport button found; open the game's menu manually")
            end
            DIM.scanDimensionTravelUI()
        end)
    end)
    button(dc, "Scan Portals + UI", 170, 136, 154, 24, function()
        DIM.scanWorldDimensionPortals()
        DIM.scanDimensionTravelUI()
        DIM.scanNativePortalUI()
    end)

    local di = card("Dimensions", 1, 174, 336, 98)
    label(di, "How this works", 12, 7, 180, 18, 11, T.text, true)
    label(di, "Uses the matching portal prompt, then Confirm Travel.", 12, 28, 312, 16, 9, T.muted)
    label(di, "Checks portal destination before confirming travel.", 12, 48, 312, 16, 9, T.amber)
    label(di, "Stop movement automation before changing dimensions.", 12, 68, 312, 16, 9, T.muted)

    task.spawn(function()
        while S.gui and S.gui.Parent do
            task.wait(2)
            if S.dimensionStatusLabel and S.dimensionStatusLabel.Parent and not S.dimensionBusy then
                S.dimensionStatusLabel.Text = "Current: " .. tostring(DIM.readCurrentDimension())
            end
        end
    end)
    -- ============ END DIMENSIONS TAB ============
    end

    -- TP TAB
    local function buildTPPage()
        for _, e in ipairs(S.tpEntries) do
            if e.card and e.card.Parent then e.card:Destroy() end
        end
        S.tpEntries = {}
        local y = 2

        local swordHdr = card("TP", 1, y, 336, 22)
        label(swordHdr, "Sword - trains via Dummy (no pad)", 8, 0, 320, 22, 11, T.hot, true)
        y = y + 24
        local swordRow = card("TP", 1, y, 336, 34)
        label(swordRow, "Dummy x5 -> hit to train Sword", 8, 0, 240, 34, 10, T.text)
        button(swordRow, "TP", 276, 4, 56, 26, function()
            local dummy = nearestDummy(99999, "")
            local h = hrp()
            if dummy and h then
                local r = dummy:FindFirstChild("HumanoidRootPart") or dummy.PrimaryPart
                if r then
                    h.Anchored = false
                    h.CFrame = CFrame.new(r.Position + Vector3.new(0, 0, 4))
                    addLog("TP Dummy (Sword)")
                end
            else
                addLog("no dummies found")
            end
        end, true)
        y = y + 38

        for _, stat in ipairs(STAT_NAMES) do
            if stat ~= "Sword" then
                local pads = getPads(stat)
                local hdr = card("TP", 1, y, 336, 22)
                label(hdr, stat .. " (" .. #pads .. " pads)", 8, 0, 320, 22, 11, T.hot, true)
                y = y + 24
                local infos = {}
                for _, p in ipairs(pads) do infos[#infos + 1] = padInfo(p) end
                table.sort(infos, function(a, b)
                    return (a.req or math.huge) < (b.req or math.huge)
                end)
                if #infos == 0 then
                    local c = card("TP", 1, y, 336, 24)
                    label(c, "no pads found", 8, 0, 320, 24, 10, T.muted)
                    y = y + 26
                else
                    for _, inf in ipairs(infos) do
                        local c = card("TP", 1, y, 336, 32)
                        local areaText = tostring(inf.area or "?")
                        local reqText = inf.req and fmt(inf.req) or "?"
                        local multText = inf.mult and ("x" .. fmt(inf.mult)) or "x?"
                        local lbl = label(c,
                            string.format("%s  req %s  %s", areaText, reqText, multText),
                            8, 0, 256, 32, 10, T.text)
                        button(c, "TP", 276, 3, 56, 26, function()
                            local h = hrp()
                            if h and inf.pad and inf.pad.Parent then
                                h.Anchored = false
                                h.CFrame = CFrame.new(inf.pad.Position + Vector3.new(0, 2.5, 0))
                                addLog(string.format("TP %s [req %s] @(%d,%d,%d)",
                                    areaText, reqText,
                                    math.floor(inf.pad.Position.X), math.floor(inf.pad.Position.Y), math.floor(inf.pad.Position.Z)))
                            else
                                addLog("TP failed: pad/character missing")
                            end
                        end, false)
                        S.tpEntries[#S.tpEntries + 1] = {
                            stat = stat, area = areaText, req = inf.req,
                            mult = inf.mult, label = lbl, card = c
                        }
                        y = y + 34
                    end
                end
                y = y + 4
            end
        end
    end
    buildTPPage()

    task.spawn(function()
        while true do
            task.wait(2)
            local vals = readStatsCached()
            for _, e in ipairs(S.tpEntries) do
                local cur = vals[e.stat] or 0
                local eligible = e.req and e.req <= cur + 0.5
                local status = eligible and "OK" or "LOCKED"
                if e.label and e.label.Parent then
                    e.label.Text = string.format("%s  req %s  x%s  [%s]",
                        e.area,
                        e.req and fmt(e.req) or "?",
                        e.mult and fmt(e.mult) or "?",
                        status)
                    e.label.TextColor3 = eligible and T.text or T.muted
                end
            end
        end
    end)

    local f = card("Farm", 1, 2, 336, 140)
    label(f, "Auto farm dummies", 12, 8, 200, 24, 13, T.text, true)
    toggle(f, 282, 8, function(v) S.farmOn = v end)
    field(f, 12, 48, 200, "name filter", "", function(v) S.farmName = v end)
    field(f, 220, 48, 104, "interval", "0.5", function(v)
        S.farmInterval = math.max(0.1, tonumber(v) or 0.5)
    end)
    button(f, "Attack now", 12, 92, 150, 34, function()
        addLog("farmOnce=" .. tostring(farmOnce()))
    end, true)
    button(f, "TP dummy", 174, 92, 150, 34, function()
        local d, h = nearestDummy(3000, S.farmName), hrp()
        local r = d and (d:FindFirstChild("HumanoidRootPart") or d.PrimaryPart)
        if h and r then
            h.Anchored = false
            h.CFrame = CFrame.new(r.Position + Vector3.new(0, 0, 4))
        end
    end)

    local mc = card("Farm", 1, 148, 336, 116)
    label(mc, "Spawned mobs (health-source test)", 12, 7, 250, 22, 12, T.text, true)
    button(mc, "Scan mobs", 12, 38, 96, 30, scanSpawnedMobs, true)
    button(mc, "TP nearest", 116, 38, 96, 30, teleportToNearestSpawnedMob)
    button(mc, "Test 1 hit", 220, 38, 104, 30, testOneSpawnedMobHit)
    label(mc, "One swing. Reads displayed HP, not just Humanoid.Health.", 12, 78, 312, 18, 9, T.amber)

    local mg = card("Farm", 1, 270, 336, 126)
    label(mg, "Auto spawned-mob grinder", 12, 7, 230, 22, 12, T.text, true)
    S.mobToggleSet = toggle(mg, 282, 7, function(v)
        S.mobAuto = v
        if v then
            S.mobSkippedTargets = setmetatable({}, {__mode = "k"})
            S.mobNoTargetLogAt = 0
            S.mobAdaptiveDelay = math.max(0.5, tonumber(S.mobAttackInterval) or 0.75)
            addLog("AUTO MOBS ON: lowest-HP target; base pacing per target; backoff after 2 consecutive misses")
            if S.autoSword then pcall(equipBestSword) end
        else
            addLog("AUTO MOBS OFF: grinder stopped")
            setMobStatus("Stopped")
        end
    end)
    field(mg, 12, 39, 112, "name filter", S.mobNameFilter, function(v)
        S.mobNameFilter = tostring(v or "")
        S.mobSkippedTargets = setmetatable({}, {__mode = "k"})
        addLog("AUTO MOBS filter = " .. (S.mobNameFilter ~= "" and S.mobNameFilter or "*"))
    end)
    field(mg, 132, 39, 55, "max HP", tostring(S.mobMaxHealth), function(v)
        S.mobMaxHealth = math.max(0, tonumber(v) or 300)
        S.mobSkippedTargets = setmetatable({}, {__mode = "k"})
        addLog("AUTO MOBS max target HP = " .. (S.mobMaxHealth > 0 and fmt(S.mobMaxHealth) or "unlimited"))
    end)
    field(mg, 195, 39, 58, "min sec", tostring(S.mobAttackInterval), function(v)
        S.mobAttackInterval = math.max(0.5, tonumber(v) or 0.75)
        S.mobAdaptiveDelay = S.mobAttackInterval
        addLog("AUTO MOBS requested minimum interval = " .. tostring(S.mobAttackInterval) .. "s")
    end)
    field(mg, 261, 39, 63, "max hits", tostring(S.mobMaxHitsPerTarget), function(v)
        S.mobMaxHitsPerTarget = math.max(1, math.floor(tonumber(v) or 80))
        addLog("AUTO MOBS max hits/target = " .. tostring(S.mobMaxHitsPerTarget))
    end)
    button(mg, "Clear skipped", 12, 77, 100, 28, function()
        S.mobSkippedTargets = setmetatable({}, {__mode = "k"})
        addLog("AUTO MOBS: skipped-target list cleared")
    end)
    S.mobStatusLabel = label(mg, "Off | max HP 300 | min delay 0.75s", 120, 78, 204, 26, 9, T.amber)
    label(mg, "Resets to base interval per target; backs off only after 2 consecutive misses.", 12, 106, 312, 14, 8, T.muted)

    local q = card("Quest", 1, 2, 336, 120)
    label(q, "Auto quest (sequential)", 12, 8, 170, 24, 13, T.text, true)
    field(q, 190, 6, 80, "interval", "1.5", function(v)
        S.questInterval = math.max(0.5, tonumber(v) or 1.5)
    end)
    toggle(q, 282, 8, function(v)
        S.questAuto = v
        if not v and S.questFarm then
            S.questFarm = false
            S.farmOn = false
        end
        addLog("Auto Quest = " .. tostring(v))
    end)
    S.questGoalLabel = label(q, "goal: -", 12, 40, 312, 14, 10, T.amber, true)
    S.questParsedLabel = label(q, "", 12, 58, 312, 12, 9, T.muted)
    button(q, "Read now", 12, 80, 150, 30, runQuestCycle, true)
    button(q, "Dump text", 174, 80, 150, 30, dumpQuestTexts)

    local b = card("Quest", 1, 128, 336, 80)
    label(b, "Auto Boom", 12, 8, 120, 24, 13, T.text, true)
    field(b, 190, 6, 80, "interval", "2.5", function(v)
        S.boomInterval = math.max(0.5, tonumber(v) or 2.5)
    end)
    toggle(b, 282, 8, function(v) S.boomOn = v end)
    button(b, "Interact Boom", 12, 42, 312, 28, function() interactNPCByName("Boom") end)

    -- ============ CASES TAB ============
    local cc = card("Cases", 1, 2, 336, 154)
    label(cc, "Chikara case collector", 12, 8, 220, 24, 13, T.text, true)
    toggle(cc, 282, 8, function(v)
        S.caseAuto = v
        addLog("Auto Cases = " .. tostring(v))
        if v then
            S.caseAttempted = {}
            addLog("Auto Cases owns character movement; Train/Farm/Quest/Boom movement is paused")
        end
    end)
    label(cc, "Interval", 12, 43, 48, 24, 9, T.muted)
    field(cc, 62, 40, 74, "seconds", tostring(S.caseInterval), function(v)
        S.caseInterval = math.max(0.75, tonumber(v) or 1.5)
    end)
    label(cc, "Max dist", 150, 43, 54, 24, 9, T.muted)
    field(cc, 205, 40, 119, "studs", tostring(S.caseMaxDistance), function(v)
        S.caseMaxDistance = math.max(100, tonumber(v) or 50000)
    end)
    button(cc, "Scan", 12, 78, 94, 30, scanCaseObjects, true)
    button(cc, "TP nearest", 113, 78, 100, 30, tpNearestCase)
    button(cc, "Collect once", 220, 78, 104, 30, function()
        collectNearestCase(true)
    end)
    S.caseStatusLabel = label(cc, "Sources: Scriptable.ChikaraBoxes / MouseIgnore.ChikaraCrate", 12, 119, 312, 20, 9, T.muted)

    local ci = card("Cases", 1, 164, 336, 76)
    label(ci, "Interaction order", 12, 7, 150, 18, 11, T.text, true)
    label(ci, "Mouse click  >  ClickDetector  >  Prompt  >  Touch", 12, 28, 312, 16, 9, T.amber)
    label(ci, "Use Scan first if the case is not detected or collected.", 12, 48, 312, 16, 9, T.muted)
    -- ============ END CASES TAB ============

    -- ============ FRUITS TAB ============
    local fc = card("Fruits", 1, 2, 336, 166)
    label(fc, "Fruit special-power collector", 12, 8, 250, 24, 13, T.text, true)
    toggle(fc, 282, 8, function(v)
        S.fruitAuto = v
        if v then
            S.fruitAttempted = {}
            S.fruitLastWaitLogAt = 0
            addLog("AUTO FRUITS ON: scans Workspace.FruitSpawners and name-matched fruit objects")
            addLog("AUTO FRUITS owns character movement; it waits while Kurama or another movement automation is active")
        else
            addLog("AUTO FRUITS OFF: collector stopped")
            if S.fruitStatusLabel and S.fruitStatusLabel.Parent then
                S.fruitStatusLabel.Text = "Stopped"
            end
        end
    end)
    label(fc, "Interval", 12, 43, 48, 24, 9, T.muted)
    field(fc, 62, 40, 74, "seconds", tostring(S.fruitInterval), function(v)
        S.fruitInterval = math.max(1.0, tonumber(v) or 2.0)
    end)
    label(fc, "Max dist", 150, 43, 54, 24, 9, T.muted)
    field(fc, 205, 40, 119, "studs", tostring(S.fruitMaxDistance), function(v)
        S.fruitMaxDistance = math.max(100, tonumber(v) or 50000)
    end)
    button(fc, "Scan fruits", 12, 78, 94, 30, scanFruitObjects, true)
    button(fc, "TP nearest", 113, 78, 100, 30, tpNearestFruit)
    button(fc, "Collect once", 220, 78, 104, 30, function()
        collectNearestFruit(true, true)
    end)
    S.fruitStatusLabel = label(fc, "Source: Workspace.FruitSpawners | waiting for scan", 12, 119, 312, 20, 9, T.muted)

    local fi = card("Fruits", 1, 174, 336, 92)
    label(fi, "Collection method", 12, 7, 160, 18, 11, T.text, true)
    label(fi, "Teleport + touch  >  ProximityPrompt  >  ClickDetector", 12, 28, 312, 16, 9, T.amber)
    label(fi, "Auto collection pauses while Kurama automation owns movement.", 12, 49, 312, 16, 9, T.muted)
    label(fi, "Use Scan fruits and send its Logs output if no fruit is found.", 12, 67, 312, 16, 9, T.muted)
    -- ============ END FRUITS TAB ============

    -- ============ KURAMA TAB ============
    local kc = card("Kurama", 1, 2, 336, 202)
    label(kc, "Unified Auto Boss Farm | Join + Fight + Repeat", 12, 7, 264, 22, 11, T.text, true)
    S.kuramaMasterToggleSet = toggle(kc, 282, 7, function(v)
        if v and S.brolyAutoEnabled then
            BROLY.setEnabled(false)
            addLog("BROLY AUTO CONTROLLER: disarmed because Kurama automation was enabled")
        end
        S.kuramaMasterEnabled = v
        S.kuramaAutoJoin = v
        S.kuramaRepeatPending = v
        S.kuramaAuto = false
        S.kuramaRuntimeErrorCount = 0
        if v then
            S.kuramaRespawnPending = false
            S.kuramaDeadCharacter = nil
            S.kuramaRespawnCharacter = nil
            S.kuramaRespawnCharacterAt = 0
            S.kuramaMustRejoinAfterRespawn = false
            S.kuramaJoinEquipSent = false
            S.kuramaJoinLastNoTargetLog = 0
            S.kuramaBossMissingSince = 0
            kuramaStatsReset()
            S.kuramaJoinedAwaitingBoss = false
            S.kuramaJoinConfirmedAt = 0
            S.kuramaPhase = "STARTING"
            KS.sessionStartedAt = os.clock()
            addLog("KURAMA UNIFIED CONTROLLER ON: equip 5 -> join -> detect live boss -> Palm Rotation -> validated escape -> repeat")
            S.kuramaJoinEquipSent = kuramaPressSlot5()
            if kuramaStartCycleForLiveBoss() then
                addLog("KURAMA UNIFIED CONTROLLER: active boss found; combat starting")
            else
                kuramaSetPhase("JOINING", "Finding World Boss join prompt...")
            end
        else
            S.kuramaMasterEnabled = false
            S.kuramaAutoJoin = false
            S.kuramaRepeatPending = false
            S.kuramaAuto = false
            S.kuramaRespawnPending = false
            S.kuramaDeadCharacter = nil
            S.kuramaRespawnCharacter = nil
            S.kuramaMustRejoinAfterRespawn = false
            S.kuramaJoinedAwaitingBoss = false
            S.kuramaJoinConfirmedAt = 0
            stopKuramaEvasion()
            S.kuramaPhase = "OFF"
            addLog("KURAMA UNIFIED CONTROLLER OFF: join, combat and repeat mode disarmed")
            kuramaSetStatus("Stopped")
        end
        kuramaStatsUpdateUI()
    end)
    -- Legacy control references now point to the unified toggle's visual setter.
    S.kuramaToggleSet = S.kuramaMasterToggleSet
    S.kuramaJoinToggleSet = S.kuramaMasterToggleSet

    button(kc, "Scan boss", 12, 38, 72, 27, scanKurama, true)
    button(kc, "Press 5", 90, 38, 65, 27, kuramaPressSlot5)
    button(kc, "Test X", 161, 38, 65, 27, kuramaCastX)
    button(kc, "Scan CD", 232, 38, 92, 27, function() scanPalmRotationCooldownUI(true) end)

    field(kc, 12, 76, 58, "fallback s", tostring(S.kuramaCooldown), function(v)
        S.kuramaCooldown = math.max(1, math.min(120, tonumber(v) or 12))
        addLog("KURAMA fallback cooldown set to " .. tostring(S.kuramaCooldown) .. "s")
    end)
    field(kc, 78, 76, 58, "offset", tostring(S.kuramaCornerOffset), function(v)
        local requested = tonumber(v) or 500
        S.kuramaCornerOffset = math.max(500, math.min(2000, requested))
        addLog("KURAMA corner offset set to " .. tostring(S.kuramaCornerOffset) .. " studs per axis")
    end)
    field(kc, 144, 76, 58, "TP sec", tostring(S.kuramaCornerInterval), function(v)
        S.kuramaCornerInterval = math.max(0.75, math.min(8, tonumber(v) or 1.25))
        addLog("KURAMA TP interval set to " .. tostring(S.kuramaCornerInterval) .. "s")
    end)
    field(kc, 210, 76, 58, "min dist", tostring(S.kuramaMinDistance), function(v)
        S.kuramaMinDistance = math.max(500, math.min(1800, tonumber(v) or 500))
        addLog("KURAMA minimum live distance set to " .. tostring(S.kuramaMinDistance) .. " studs")
    end)
    field(kc, 276, 76, 48, "stop %", tostring(S.kuramaStopHPPercent), function(v)
        S.kuramaStopHPPercent = math.max(0, math.min(90, tonumber(v) or 0))
        if S.kuramaStopHPPercent <= 0 then
            addLog("KURAMA emergency HP percentage stop DISABLED (0%); player-defeated stop remains active")
        else
            addLog("KURAMA emergency HP stop set to " .. tostring(S.kuramaStopHPPercent) .. "%")
        end
    end)
    S.kuramaStatusLabel = label(kc, "OFF | unified auto join + Palm Rotation", 12, 112, 312, 18, 9, T.amber)
    label(kc, "Cooldown UI auto-detection is attempted; fallback seconds apply when no reliable timer is visible.", 12, 134, 312, 28, 8, T.muted)
    label(kc, "Broly Auto Farm | overhead hold, continuous E/R/F", 12, 164, 270, 19, 8, T.text, true)
    S.brolyAutoToggleSet = toggle(kc, 282, 164, function(v)
        BROLY.setEnabled(v)
    end, S.brolyAutoEnabled)
    label(kc, "ClickBox join, overhead hold at BossSpawn+60, repeat E/R/F.", 12, 184, 312, 14, 7, T.muted)

    local ka = card("Kurama", 1, 212, 336, 106)
    label(ka, "Aerial skill burst | E -> R -> F", 12, 7, 245, 20, 11, T.text, true)
    S.kuramaAerialSkillsToggleSet = toggle(ka, 282, 6, function(v)
        S.kuramaAerialSkillsEnabled = v
        addLog("KURAMA AERIAL SKILLS = " .. tostring(v))
    end, S.kuramaAerialSkillsEnabled)
    label(ka, "Height", 12, 38, 42, 22, 9, T.muted)
    field(ka, 54, 35, 68, "studs", tostring(S.kuramaAerialHeight), function(v)
        S.kuramaAerialHeight = math.max(50, math.min(400, tonumber(v) or 150))
        addLog("KURAMA aerial height set to " .. tostring(S.kuramaAerialHeight) .. " studs")
    end)
    label(ka, "Offset", 128, 38, 48, 22, 9, T.muted)
    field(ka, 176, 35, 66, "studs", tostring(S.kuramaAerialOffset), function(v)
        S.kuramaAerialOffset = math.max(50, math.min(400, tonumber(v) or 150))
        addLog("KURAMA aerial horizontal offset set to " .. tostring(S.kuramaAerialOffset) .. " studs")
    end)
    label(ka, "Gap", 248, 38, 32, 22, 9, T.muted)
    field(ka, 280, 35, 44, "sec", tostring(S.kuramaAerialKeyGap), function(v)
        S.kuramaAerialKeyGap = math.max(0.08, math.min(1.5, tonumber(v) or 0.80))
        addLog("KURAMA aerial key gap set to " .. tostring(S.kuramaAerialKeyGap) .. "s")
    end)
    button(ka, "Test E/R/F", 12, 70, 100, 27, function()
        if S.kuramaAuto or S.kuramaBusy or S.kuramaMasterEnabled then
            addLog("KURAMA AERIAL TEST: stop Unified Auto Boss Farm before running a manual test")
            return
        end
        local testBoss = findKuramaBoss()
        if not testBoss then
            addLog("KURAMA AERIAL TEST: no live Kurama found")
            return
        end
        task.spawn(function() kuramaAerialSkillBurst(testBoss, false) end)
    end, true)
    label(ka, "NE: E  ->  W: R  ->  SE: F; each position aims down.", 122, 73, 202, 24, 8, T.muted)

    local kj = card("Kurama", 1, 326, 336, 88)
    label(kj, "Manual controls / diagnostics", 12, 6, 200, 18, 10, T.text, true)
    button(kj, "Scan join", 12, 29, 72, 27, scanWorldBossJoin, true)
    button(kj, "Join once", 90, 29, 72, 27, function()
        S.kuramaJoinEquipSent = false
        local ok, joined = pcall(runWorldBossJoinAttempt)
        if not ok then addLog("KURAMA JOIN ONCE ERROR: " .. tostring(joined)) end
    end)
    button(kj, "Scan powers", 168, 29, 88, 27, inspectEquippedSpecialPowers)
    button(kj, "Reset stats", 262, 29, 62, 27, kuramaStatsReset)

    local ks = card("Kurama", 1, 420, 336, 150)
    label(ks, "Farming statistics | this execution session", 12, 6, 300, 18, 10, T.text, true)
    S.kuramaStatsLabels.kills = label(ks, "Kills: 0", 12, 29, 150, 15, 9, T.text)
    S.kuramaStatsLabels.damage = label(ks, "Boss damage: 0", 174, 29, 150, 15, 9, T.text)
    S.kuramaStatsLabels.avgDamage = label(ks, "Avg damage/cast: 0", 12, 49, 150, 15, 9, T.text)
    S.kuramaStatsLabels.casts = label(ks, "Casts: 0 | hit 0 | miss 0", 174, 49, 150, 15, 8, T.text)
    S.kuramaStatsLabels.hitRate = label(ks, "Hit confirmation: 0.0%", 12, 69, 150, 15, 9, T.text)
    S.kuramaStatsLabels.avgTime = label(ks, "Avg boss time: 0m 00s", 174, 69, 150, 15, 9, T.text)
    S.kuramaStatsLabels.hpLost = label(ks, "Player HP lost: 0", 12, 89, 312, 15, 9, T.text)
    S.kuramaStatsLabels.runtime = label(ks, "Session: 0m 00s", 12, 109, 150, 15, 9, T.text)
    S.kuramaStatsLabels.state = label(ks, "Controller: OFF", 174, 109, 150, 15, 9, T.amber)
    S.kuramaStatsLabels.avgAttempt = label(ks, "Avg damage/attempt: 0", 12, 129, 150, 15, 9, T.text)
    S.kuramaStatsLabels.lastRound = label(ks, "Last round damage: 0", 174, 129, 150, 15, 9, T.text)
    kuramaStatsUpdateUI()

    button(pages.Kurama, "Cooldown scan", 1, 578, 105, 27, function() scanPalmRotationCooldownUI(true) end, true)
    button(pages.Kurama, "Inspect powers", 112, 578, 105, 27, inspectEquippedSpecialPowers)
    button(pages.Kurama, "Reset metrics", 223, 578, 112, 27, kuramaStatsReset)

    task.spawn(function()
        while true do
            kuramaStatsUpdateUI()
            task.wait(1)
        end
    end)
    -- ============ END KURAMA TAB ============

    -- ============ BROLY AUTO FARM TAB ============
    local bc = card("Broly", 1, 2, 336, 212)
    label(bc, "Broly Unified Auto Farm", 12, 7, 300, 20, 11, T.text, true)
    button(bc, "Scan Broli", 12, 34, 94, 29, BROLY.scanBoss, true)
    button(bc, "Start Auto Farm", 112, 34, 102, 29, BROLY.startLoop, true)
    button(bc, "Stop Auto Farm", 220, 34, 104, 29, BROLY.stopLoop)
    label(bc, "FARM MODE | Choose before starting", 12, 69, 312, 16, 8, T.muted, true)
    S.brolyDamageResetModeButton = button(bc, "200 Damage + Reset", 12, 87, 148, 27, function()
        if S.brolyAutoEnabled or S.brolyLoopOn then
            addLog("BROLY FARM MODE: stop Auto Farm before changing modes")
            return
        end
        S.brolyFarmMode = "DAMAGE_RESET"
        S.brolyDamageResetModeButton.BackgroundColor3 = T.hot
        S.brolyNormalModeButton.BackgroundColor3 = T.card
        if S.brolyFarmModeStatusLabel and S.brolyFarmModeStatusLabel.Parent then
            S.brolyFarmModeStatusLabel.Text = "200 damage, then intentional death reset. Palm Rotation X is enabled."
        end
        addLog("BROLY FARM MODE SELECTED: 200 damage + death reset; Palm Rotation X enabled")
    end, S.brolyFarmMode ~= "NORMAL")
    S.brolyNormalModeButton = button(bc, "Normal | Verified Ground Palm X", 172, 87, 152, 27, function()
        if S.brolyAutoEnabled or S.brolyLoopOn then
            addLog("BROLY FARM MODE: stop Auto Farm before changing modes")
            return
        end
        S.brolyFarmMode = "NORMAL"
        S.brolyDamageResetModeButton.BackgroundColor3 = T.card
        S.brolyNormalModeButton.BackgroundColor3 = T.hot
        if S.brolyFarmModeStatusLabel and S.brolyFarmModeStatusLabel.Parent then
            S.brolyFarmModeStatusLabel.Text = "E/R/F + verified grounded Palm X; 4 stable ground samples required before X, then return after 0.3s. No intentional death reset."
        end
        addLog("BROLY FARM MODE SELECTED: normal E/R/F + verified grounded Palm Rotation X; no intentional death reset")
    end, S.brolyFarmMode == "NORMAL")
    S.brolyFarmModeStatusLabel = label(bc,
        S.brolyFarmMode == "NORMAL"
            and "E/R/F + verified grounded Palm X; 4 stable ground samples required before X, then return after 0.3s. No intentional death reset."
            or "200 damage, then intentional death reset. Palm Rotation X is enabled.",
        12, 117, 312, 22, 7, T.amber)
    label(bc, "Center: Workspace.BossArena.BossSpawn (read dynamically)", 12, 142, 312, 15, 8, T.muted)
    label(bc, "Target: 60 studs above BossSpawn | upright physics hold", 12, 158, 312, 15, 8, T.muted)
    label(bc, "Joins via ClickBox; E/R/F overhead plus verified grounded cooldown Palm X.", 12, 174, 312, 15, 8, T.text)
    label(bc, "Auto rejoins after rounds. Stop releases the hold.", 12, 190, 312, 15, 7, T.amber)
    -- ============ END BROLY AUTO FARM TAB ============

    -- ============ OPTIMIZE TAB ============
    local oc = card("Optimize", 1, 2, 336, 154)
    label(oc, "Low-graphics FPS optimizer", 12, 7, 240, 22, 12, T.text, true)
    S.gfxToggleSet = toggle(oc, 282, 7, function(v)
        setGraphicsOptimization(v)
    end, false)
    S.gfxStatusLabel = label(oc, "Off | original local visuals preserved", 12, 37, 312, 18, 9, T.amber)
    S.gfxFPSLabel = label(oc, "Client FPS: measuring...", 12, 59, 312, 18, 10, T.text, true)
    button(oc, "Restore visuals", 12, 88, 145, 30, function()
        setGraphicsOptimization(false)
        if S.gfxToggleSet then S.gfxToggleSet(false) end
    end, true)
    button(oc, "Reapply preset", 168, 88, 156, 30, function()
        if GFX.active then
            gfxRestore(false)
        end
        setGraphicsOptimization(true)
        if S.gfxToggleSet then S.gfxToggleSet(true) end
    end)

    local on = card("Optimize", 1, 164, 336, 118)
    label(on, "What it changes", 12, 7, 150, 18, 10, T.text, true)
    label(on, "Hides textures; simplifies materials and meshes; disables shadows, particles, trails, lights and post effects.",
        12, 29, 312, 34, 9, T.muted)
    label(on, "What it does NOT change", 12, 67, 180, 18, 10, T.text, true)
    label(on, "No part deletion, collision edits, hitbox edits, prompt/UI removal, or server-side changes.",
        12, 88, 312, 24, 9, T.muted)

    local fpsFrames, fpsElapsed = 0, 0
    local fpsConnection = realRun.RenderStepped:Connect(function(dt)
        fpsFrames = fpsFrames + 1
        fpsElapsed = fpsElapsed + dt
        if fpsElapsed >= 1 then
            local fps = math.floor((fpsFrames / math.max(fpsElapsed, 0.001)) + 0.5)
            if S.gfxFPSLabel and S.gfxFPSLabel.Parent then
                S.gfxFPSLabel.Text = string.format("Client FPS: %d | Optimizer: %s", fps,
                    GFX.active and "ON" or "OFF")
            end
            fpsFrames, fpsElapsed = 0, 0
        end
    end)
    CONNS[#CONNS + 1] = fpsConnection
    -- ============ END OPTIMIZE TAB ============

    local e = card("ESP", 1, 2, 336, 90)
    label(e, "Object ESP (20 closest)", 12, 8, 200, 24, 13, T.text, true)
    toggle(e, 282, 8, function(v) S.espOn = v end)
    field(e, 12, 48, 200, "name filter", "", function(v) S.espName = v end)
    field(e, 220, 48, 104, "max dist", "1500", function(v)
        S.espDist = tonumber(v) or 1500
    end)

    button(pages.Logs, "Copy", 1, 2, 62, 28, function()
        if setclipboard then setclipboard(table.concat(S.log, "\n")) end
    end, true)
    button(pages.Logs, "Clear", 69, 2, 62, 28, function() S.log = {} end)
    button(pages.Logs, "Stats", 137, 2, 62, 28, function()
        for stat, v in pairs(readStatsCached()) do addLog(stat .. "=" .. fmt(v)) end
    end)
    button(pages.Logs, "Pads", 205, 2, 62, 28, function()
        for _, stat in ipairs(STAT_NAMES) do
            for _, p in ipairs(getPads(stat)) do
                local inf = padInfo(p)
                addLog(string.format("%s [%s x%s] %s", stat, tostring(inf.area), tostring(inf.mult), tostring(p.Position)))
            end
        end
    end)
    button(pages.Logs, "Sword", 273, 2, 64, 28, function()
        local d = getPlayerData()
        addLog("Sword=" .. tostring(d and d.Sword))
        local best = bestOwnedSword()
        addLog("best=" .. (best and (best.name .. " x" .. fmt(best.mult)) or "nil"))
        equipBestSword(true)
    end)
    S.logBox = make("TextBox", {Position = UDim2.new(0, 1, 0, 36), Size = UDim2.new(0, 336, 0, 230),
        BackgroundColor3 = T.side, TextColor3 = T.amber, Font = Enum.Font.Code, TextSize = 9,
        Text = "", TextWrapped = false, MultiLine = true, TextEditable = false,
        ClearTextOnFocus = false, ClipsDescendants = true,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextYAlignment = Enum.TextYAlignment.Bottom}, pages.Logs)
    round(S.logBox)

    show("Home")
end

buildUI()
addLog("OG AFS PANEL VERSION: v113 | live-boss clearance ring | bounded reposition | Palm melee X | camera aim")
addLog("v113 ready - grounded Normal Palm X verification; server-observable Humanoid death-reset approach; ground-triggered Broli freeze; live-boss clearance ring; bounded reposition; final launch validation; Palm melee X; auto rejoin")
