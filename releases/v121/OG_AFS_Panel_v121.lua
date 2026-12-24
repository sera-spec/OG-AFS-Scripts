-- OG AFS Panel V121 Safe-Distance
-- Focused build: Kurama, Broly, Fruits, and Logs only.
-- Retains the active combat controllers, fruit collector, and useful HP/session logging.
-- Keeps overhead farming at safe distance while allowing cooldown Palm X in both Broly modes.



-- Stop a previously loaded OG AFS panel before starting this focused build.
if type(getgenv)=="function" then
    local ok,env=pcall(getgenv)
    local previousStop=ok and env and env.OGAFS_Stop
    if type(previousStop)=="function" then pcall(previousStop) end
end
local Players=game:GetService("Players")
local Workspace=game:GetService("Workspace")
local ReplicatedStorage=game:GetService("ReplicatedStorage")
local RunService=game:GetService("RunService")
local UserInputService=game:GetService("UserInputService")
local TweenService=game:GetService("TweenService")
local LP=Players.LocalPlayer
local THREADS,CONNS={},{}
local realTask,realRun=task,RunService
local task=setmetatable({spawn=function(...)
    local thread=realTask.spawn(...)
    THREADS[#THREADS+1]=thread
    return thread
end},{__index=realTask})
local RunService={Heartbeat={Connect=function(_,fn)
    local connection=realRun.Heartbeat:Connect(fn)
    CONNS[#CONNS+1]=connection
    return connection
end}}
local BROLY_V109_AUTO_REJOIN=true

local S={
    log={},logBox=nil,gui=nil,
    fruitAuto=false,fruitInterval=2.0,fruitMaxDistance=50000,
    fruitAttempted={},fruitStatusLabel=nil,fruitLastWaitLogAt=0,
    kuramaAuto=false,kuramaCooldown=12.0,kuramaCooldownAuto=true,
    kuramaCornerOffset=500,kuramaCornerInterval=1.25,kuramaMinDistance=500,
    kuramaCastDelay=1.5,kuramaStopHPPercent=0,
    kuramaEscapeVerifyDelay=0.18,kuramaEscapeSnapTolerance=35,
    kuramaAerialSkillsEnabled=true,kuramaAerialHeight=150,
    kuramaAerialOffset=150,kuramaAerialKeyGap=0.80,
    kuramaAerialSkillsToggleSet=nil,
    kuramaMasterEnabled=false,kuramaState="OFF",kuramaPhase="OFF",
    kuramaRuntimeErrorCount=0,kuramaMasterToggleSet=nil,
    kuramaStatsLabels={},kuramaStatsLastUiUpdate=0,
    kuramaStatusLabel=nil,kuramaToggleSet=nil,kuramaBusy=false,
    kuramaAutoJoin=false,kuramaJoinBusy=false,kuramaJoinEquipSent=false,
    kuramaJoinInterval=4.0,kuramaJoinToggleSet=nil,kuramaJoinStatusLabel=nil,
    kuramaJoinLastNoTargetLog=0,kuramaRepeatPending=false,
    kuramaJoinedAwaitingBoss=false,kuramaRespawnPending=false,
    kuramaDeadCharacter=nil,kuramaRespawnCharacter=nil,
    kuramaRespawnCharacterAt=0,kuramaRespawnLastLogAt=0,
    kuramaMustRejoinAfterRespawn=false,kuramaJoinConfirmedAt=0,
    kuramaJoinWaitLogAt=0,kuramaBossMissingSince=0,kuramaBossMissingLogAt=0,
    brolyLoopOn=false,brolyLoopGeneration=0,brolyLoopRestore=nil,
    brolyLoopLastStopReason=nil,brolyAutoEnabled=false,
    brolyAutoGeneration=0,brolyAutoToggleSet=nil,brolyAutoLastWaitLogAt=0,
    brolyJoinBusy=false,brolyJoinBusyAt=0,brolyJoinAttemptId=0,
    brolyLastJoinAttemptAt=0,brolyNoBossSince=0,brolyNoBossLogAt=0,
    brolyRejoinPending=false,brolyArenaLastWaitLogAt=0,brolyLoopPhase="OFF",
    brolyDamageMonitor=nil,brolyDamageGeneration=0,
    brolyFarmMode="DAMAGE_RESET",brolyRunFarmMode="DAMAGE_RESET",
    brolyFarmModeStatusLabel=nil,brolyDamageResetModeButton=nil,
    brolyNormalModeButton=nil,
    brolyCombatFreeze=nil,brolyCombatFreezeGeneration=0,
    brolyCombatFreezeWaitBoss=nil,brolyCombatFreezeWaitLogAt=0,
    brolyCombatFreezeGroundBoss=nil,brolyCombatFreezeGroundLastAt=0,
    brolyCombatFreezeGroundLastY=nil,brolyCombatFreezeGroundSamples=0,
    brolyPalmReadyAt=0,brolyPalmCooldown=12,brolyPalmCastDelay=1.5,
    brolyPalmMeleeDistance=4,brolyDamageTarget=200,
    brolyDamageAccumulated=0,brolyAwaitingDeathReset=false,
    brolyResetAt=nil,brolyLastObservedBossHP=nil,
    brolySkillsEnabled=true,brolyAerialHeight=60,brolyAerialKeyGap=0.45
}
local KS={
    sessionStartedAt=os.clock(),kills=0,totalBossDamage=0,totalCasts=0,
    successfulCasts=0,unsuccessfulCasts=0,completedRounds=0,
    totalRoundSeconds=0,totalPlayerHPLost=0,currentFightStartedAt=0,
    currentFightStartHP=nil,currentFightLastPlayerHP=nil,
    currentFightPlayerHPLost=0,currentFightDamage=0,currentFightCasts=0,
    currentFightLastBossHP=nil,lastRoundDamage=0,lastRoundSeconds=0,
    lastBossRef=nil,lastCooldownSource="not scanned",lastCooldownSeconds=nil,
    lastDamage=0
}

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


local function getMobHumanoid(model)
    if not model or not model:IsA("Model") then return nil end
    return model:FindFirstChildOfClass("Humanoid")
        or model:FindFirstChildWhichIsA("Humanoid", true)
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
        elseif keyName == "T" then
            enumKey = Enum.KeyCode.T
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
-- ============ BROLY AUTO FARM CONTROLLER ============
-- Diagnostics only. These routines do not join, move, equip, or attack.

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


local function scanBrolyBoss()
    local data = getPlayerData()
    addLog("== BROLY STATUS ==")
    addLog("DIMENSION: " .. tostring(data and data.SpawnDimension or "unavailable"))
    local boss = findBroliBoss()
    if not boss then
        addLog("BROLY STATUS: no live Broli model found under Workspace.BossArena")
        addLog("== END BROLY STATUS ==")
        return 0
    end
    local root = getBroliRoot(boss)
    local humanoid = getMobHumanoid(boss)
    local health = getMobHealthSnapshot(boss)
    addLog("BOSS: " .. boss:GetFullName())
    addLog("ROOT: " .. tostring(root and root.Position or "unavailable"))
    if humanoid then
        addLog(string.format("HUMANOID HP: %.2f / %.2f | state=%s",
            humanoid.Health, humanoid.MaxHealth, tostring(humanoid:GetState())))
    end
    if health then
        addLog(string.format("BOSS HP SOURCE: %s | %s / %s",
            tostring(health.source), fmt(health.current), fmt(health.maximum)))
    else
        addLog("BOSS HP: no readable health snapshot")
    end
    addLog("== END BROLY STATUS ==")
    return 1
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
    -- This controller is inside the Broly controller scope; the generic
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
        "BROLY V121 MOVEMENT FREEZE RESTORED: reason=%s | anchorOverwrites=%d | cframeCorrections=%d | maxLocalDrift=%.2f",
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
                "BROLY V121 MOVEMENT FREEZE WAIT: measured ground contact not stable | floor=%s state=%s | hit=%s | bottomGap=%.2f | verticalSpeed=%.2f | stableSamples=%d/3",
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

    addLog("BROLY V121 MOVEMENT FREEZE START: client-side movement lock only | root=" .. root:GetFullName()
        .. " | position=" .. tostring(record.startPosition)
        .. " | Anchored + zero WalkSpeed/Jump | animations and boss skill scripts untouched")
    addLog("BROLY V121 MOVEMENT FREEZE LIMIT: server replication may override this local freeze; it does not cancel boss skills or attacks")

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
                addLog("BROLY V121 MOVEMENT FREEZE WARNING: " .. tostring(err))
                return
            end

            if os.clock() - record.lastSampleAt >= 1 then
                record.lastSampleAt = os.clock()
                addLog(string.format(
                    "BROLY V121 MOVEMENT FREEZE SAMPLE: elapsed=%.1fs | maxLocalDrift=%.2f | anchorOverwrites=%d | cframeCorrections=%d",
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
            addLog("BROLY V121: boss round ended; automatic rejoin disabled for this run")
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
    addLog(equipSent and ("BROLY V121 EQUIP: slot 5 sent via " .. tostring(equipMethod))
        or ("BROLY V121 EQUIP WARNING: slot 5 input failed: " .. tostring(equipMethod)))
    task.wait(0.2)
    if not S.brolyAutoEnabled then
        addLog("BROLY V121 START ABORTED: controller was disabled during slot-5 equip wait")
        return false
    end
    if S.brolyRunFarmMode == "DAMAGE_RESET" then
        addLog("BROLY V121 MODE: overhead E/R/F/T plus Palm Rotation X whenever cooldown is ready; Palm uses a close melee approach; 200 confirmed damage triggers intentional death reset")
    else
        addLog("BROLY V121 MODE: normal E/R/F/T plus verified grounded Palm Rotation X; requires 4 stable ground samples before X; return after 0.3s; no 200-damage reset or intentional death approach")
    end

    local center,centerSource=getBrolyArenaCenter()
    if not center then
        addLog("BROLY AUTO FARM BLOCKED: BossSpawn and PlayerSpawn references unavailable")
        return false
    end
    local height=math.max(20,math.min(120,tonumber(S.brolyAerialHeight) or 60))
    local keyGap=math.max(0.25,math.min(1.5,tonumber(S.brolyAerialKeyGap) or 0.45))
    if S.brolyRunFarmMode == "DAMAGE_RESET" then
        -- Let the first overhead E/R/F/T cycle run before the first close-range Palm attempt.
        S.brolyPalmReadyAt=os.clock()+math.max(1.5,keyGap*4+0.2)
        addLog(string.format("BROLY V121 PALM OPENER: first Palm delayed %.2fs so one overhead E/R/F/T cycle runs first",
            S.brolyPalmReadyAt-os.clock()))
    end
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
    local initialBossDistance=Vector3.new(
        current.X-launchBossRoot.Position.X,0,current.Z-launchBossRoot.Position.Z
    ).Magnitude
    local launchClearance=math.max(150,initialBossDistance)
    -- Broli can move far from BossSpawn while remaining inside BossArena.
    -- Derive the allowed offset from the live boss position, with a hard cap.
    local arenaLaunchOffsetCap=420
    local function allowedLaunchOffset(bossRootForLaunch)
        local bossOffset=Vector3.new(
            bossRootForLaunch.Position.X-center.X,0,
            bossRootForLaunch.Position.Z-center.Z
        ).Magnitude
        return math.min(arenaLaunchOffsetCap,math.max(180,bossOffset+launchClearance+18))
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
        local away=referenceXZ-bossXZ
        if away.Magnitude>0.1 then
            local outwardXZ=bossXZ+away.Unit*launchClearance
            local outwardOffset=(outwardXZ-Vector3.new(center.X,0,center.Z)).Magnitude
            if outwardOffset<=candidateLimit then
                return Vector3.new(outwardXZ.X,referencePosition.Y,outwardXZ.Z),outwardOffset
            end
        end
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
        "BROLY V121 LIVE-BOSS CLEARANCE LAUNCH: bossRoot=%s | bossExtents=%s | launchClearance=%.1f | offsetFromBossSpawn=%.1f | allowedOffset=%.1f | selection=nearest-valid-ring-point",
        tostring(launchBossRoot.Position),tostring(bossExtents),launchClearance,plannedLaunchOffset,maxLaunchOffset))
    addLog(string.format("BROLY AUTO FARM PREFLIGHT OK: plannedRise=%.1f | launchOffset=%.1f | live-boss clearance ring selected",
        plannedRise,plannedLaunchOffset))
    local horizontalTarget=Vector3.new(safeLaunchPosition.X,current.Y,safeLaunchPosition.Z)

    local generation=(tonumber(S.brolyLoopGeneration) or 0)+1
    S.brolyLoopGeneration=generation
    S.brolyLoopOn=true
    S.brolyLoopPhase="POSITIONING"
    addLog("BROLY V121: client-only Broli anchoring disabled; server boss movement and attacks remain live")
    S.brolyLoopLastStopReason=nil
    local originalAutoRotate=humanoid.AutoRotate
    local hoverAttachment,hoverForce,hoverConnection=nil,nil,nil
    local overheadPosition=nil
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
            if hoverConnection then pcall(function() hoverConnection:Disconnect() end); hoverConnection=nil end
            if hoverForce then pcall(function() hoverForce:Destroy() end); hoverForce=nil end
            if hoverAttachment then pcall(function() hoverAttachment:Destroy() end); hoverAttachment=nil end
            -- Restore the pre-run anchor state after releasing the physics hold.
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
    startBrolyDamageMonitor("Broly overhead E/R/F/T loop including lift",nil)
    addLog("BROLY V121 HP MONITOR: armed before centering and lift; no percentage threshold")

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
        return string.format("BROLY V121 %s: t=%.3f pos=%s vel=%s hSpeed=%.2f xzFromCenter=%.2f unexplained=%.2f moveDir=%s walkSpeed=%.1f mass=%.3f anchored=%s state=%s bossDist=%s near=%s",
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
            traceRows[#traceRows+1]=ok and line or ("BROLY V121 TRACE ERROR: "..tostring(line))
        end)
    end
    local restoreRecord=S.brolyLoopRestore
    local baseRestore=restoreRecord.restore
    restoreRecord.restore=function() endTrace(); baseRestore() end

    local function moveToLaunchPoint(position,reason)
        local destination=Vector3.new(position.X,position.Y,position.Z)
        local initialDistance=Vector3.new(root.Position.X-destination.X,0,root.Position.Z-destination.Z).Magnitude
        if initialDistance<=3.5 then
            humanoid:Move(Vector3.zero,false)
            humanoid.AutoRotate=false
            return true,"already at launch point"
        end
        humanoid.AutoRotate=true
        local walkSpeed=math.max(8,tonumber(humanoid.WalkSpeed) or 16)
        local timeout=math.min(45,math.max(8,initialDistance/walkSpeed*2.25+5))
        local startedAt=os.clock()
        local nextMoveAt=0
        local nextLogAt=0
        addLog(string.format("BROLY V121 REPLICATED WALK START: %s | distance=%.1f | timeout=%.1fs | target=%s",
            tostring(reason or "launch"),initialDistance,timeout,tostring(destination)))
        while S.brolyLoopOn and S.brolyLoopGeneration==generation do
            if LP.Character~=character or not root.Parent or not humanoid.Parent then
                return false,"character/root changed during Humanoid MoveTo"
            end
            if humanoid.Health<=0 then return false,"player defeated during Humanoid MoveTo" end
            if root.Anchored then return false,"root became anchored during Humanoid MoveTo" end
            local now=os.clock()
            local distance=Vector3.new(root.Position.X-destination.X,0,root.Position.Z-destination.Z).Magnitude
            if distance<=3.5 then
                humanoid:Move(Vector3.zero,false)
                humanoid.AutoRotate=false
                addLog(string.format("BROLY V121 REPLICATED WALK ARRIVED: %s | distance=%.2f | elapsed=%.2fs",
                    tostring(reason or "launch"),distance,now-startedAt))
                return true,"Humanoid reached launch point"
            end
            if now>=nextMoveAt then
                local moveOK,moveError=pcall(function() humanoid:MoveTo(destination) end)
                if not moveOK then return false,"Humanoid MoveTo failed: "..tostring(moveError) end
                nextMoveAt=now+5.5
            end
            if now>=nextLogAt then
                addLog(string.format("BROLY V121 REPLICATED WALK: %s | remaining=%.1f | position=%s",
                    tostring(reason or "launch"),distance,tostring(root.Position)))
                nextLogAt=now+2.5
            end
            if now-startedAt>=timeout then
                return false,string.format("Humanoid MoveTo timed out after %.1fs with %.1f studs remaining",
                    timeout,distance)
            end
            task.wait(0.05)
        end
        return false,"farm stopped during Humanoid MoveTo"
    end

    addLog(movementLine("PRE-CENTER"))
    local posOK,posError=moveToLaunchPoint(horizontalTarget,"initial safe launch point")
    if not posOK then stopBrolyLoop("server-observable launch walk failed: "..tostring(posError)); return false end
    task.wait(0.1)
    if not S.brolyLoopOn or S.brolyLoopGeneration~=generation then return false end
    if LP.Character~=character or not root.Parent or humanoid.Health<=0 then
        stopBrolyLoop("character changed or defeated during safe launch walk"); return false
    end
    if root.Anchored then stopBrolyLoop("root became anchored during safe launch walk"); return false end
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
                "BROLY V121 LAUNCH REPOSITION BLOCKED: no valid clearance-ring point | liveClearance=%.1f | offsetFromBossSpawn=%.1f/%.1f",
                liveClearance,centeredError,maxLaunchOffset))
            break
        end
        horizontalTarget=Vector3.new(refreshedPosition.X,current.Y,refreshedPosition.Z)
        safeLaunchPosition=horizontalTarget
        local repositionOK,repositionError=moveToLaunchPoint(horizontalTarget,
            string.format("live-boss clearance reposition %d/3",launchPass))
        if not repositionOK then
            stopBrolyLoop("server-observable live-boss clearance reposition failed: "..tostring(repositionError))
            return false
        end
        addLog(string.format(
            "BROLY V121 LAUNCH REPOSITION: pass=%d/3 | selectedOffset=%.1f | priorClearance=%.1f | boss=%s",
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
        "BROLY V121 SAFE LAUNCH POSITION CONFIRMED: liveClearance=%.1f/%.1f | offsetFromBossSpawn=%.1f/%.1f | position=%s",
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
    addLog(string.format("BROLY V121 LIFT STABILIZATION: peakHorizontalSpeed=%.1f | finalHorizontalSpeed=%.1f",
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
        "BROLY V121 FINAL LAUNCH VALIDATION: clearance=%.1f/%.1f | offsetFromBossSpawn=%.1f/%.1f | horizontalSpeed=%.1f",
        stabilizedClearance,launchClearance,stabilizedCenterOffset,maxLaunchOffset,settledHorizontalSpeed))

    local startPosition=root.Position
    local launchReferenceXZ=Vector3.new(startPosition.X,0,startPosition.Z)
    local rise=targetY-startPosition.Y
    if rise < -5 or rise>400 then
        local reason=string.format("actual vertical rise %.1f outside supported range after centering",rise)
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
                addLog(string.format("BROLY V121 LIFT KNOCKBACK DAMPING: horizontalSpeed=%.1f | drift=%.1f",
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

    overheadPosition=Vector3.new(root.Position.X,targetY,root.Position.Z)
    local initialAimRoot=getBroliRoot(boss)
    local physicsHoldOK,physicsHoldError=pcall(function()
        humanoid.AutoRotate=false
        root.Anchored=false
        local facingPosition=initialAimRoot and initialAimRoot.Position or center
        root.CFrame=CFrame.lookAt(root.Position,facingPosition+Vector3.new(0,1,0),Vector3.new(0,0,-1))
        root.AssemblyAngularVelocity=Vector3.zero

        hoverAttachment=Instance.new("Attachment")
        hoverAttachment.Name="OGAFS_V121PhysicsHoldAttachment"
        hoverAttachment.Parent=root

        hoverForce=Instance.new("VectorForce")
        hoverForce.Name="OGAFS_V121UnanchoredHoverForce"
        hoverForce.Attachment0=hoverAttachment
        hoverForce.RelativeTo=Enum.ActuatorRelativeTo.World
        hoverForce.ApplyAtCenterOfMass=true
        hoverForce.Force=Vector3.zero
        hoverForce.Parent=root

        local lastForceErrorLogAt=0
        local lastAnchoredHoldState=false
        hoverConnection=realRun.Heartbeat:Connect(function()
            if not S.brolyLoopOn or S.brolyLoopGeneration~=generation then
                if hoverForce and hoverForce.Parent then hoverForce.Force=Vector3.zero end
                return
            end
            if not hoverForce or hoverForce.Parent~=root then return end
            if not hoverForce.Enabled then
                hoverForce.Force=Vector3.zero
                return
            end
            if root.Anchored then
                hoverForce.Force=Vector3.zero
                if not lastAnchoredHoldState then
                    lastAnchoredHoldState=true
                    addLog("BROLY V121 HOLD STATE: HumanoidRootPart anchored during a skill; pausing VectorForce while preserving the current position")
                end
                return
            elseif lastAnchoredHoldState then
                lastAnchoredHoldState=false
                addLog("BROLY V121 HOLD STATE: HumanoidRootPart unanchored; VectorForce hold resumed")
            end
            local currentMass=root.AssemblyMass
            if type(currentMass)~="number" or currentMass<=0 or currentMass==math.huge then
                hoverForce.Force=Vector3.zero
                return
            end

            local position=root.Position
            local velocity=root.AssemblyLinearVelocity
            local horizontalError=Vector3.new(
                overheadPosition.X-position.X,0,overheadPosition.Z-position.Z
            )
            local horizontalVelocity=Vector3.new(velocity.X,0,velocity.Z)
            local horizontalAcceleration=horizontalError*18-horizontalVelocity*10
            local horizontalMagnitude=horizontalAcceleration.Magnitude
            if horizontalMagnitude>180 then
                horizontalAcceleration=horizontalAcceleration.Unit*180
            end

            local gravityNow=Workspace.Gravity
            local effectiveTargetY=overheadPosition.Y-gravityNow/80
            local verticalAcceleration=gravityNow+(effectiveTargetY-position.Y)*80-velocity.Y*16
            verticalAcceleration=math.max(-gravityNow,math.min(gravityNow*2.5,verticalAcceleration))
            hoverForce.Force=Vector3.new(
                horizontalAcceleration.X,verticalAcceleration,horizontalAcceleration.Z
            )*currentMass

            if os.clock()-lastForceErrorLogAt>=4 then
                lastForceErrorLogAt=os.clock()
                addLog(string.format(
                    "BROLY V121 PHYSICS HOLD HEARTBEAT: anchored=false | forceXZ=(%.1f,%.1f) forceY=%.1f | posXZ=(%.2f,%.2f) targetXZ=(%.2f,%.2f) posY=%.2f targetY=%.2f | velocityXZ=(%.2f,%.2f) velocityY=%.2f",
                    hoverForce.Force.X,hoverForce.Force.Z,hoverForce.Force.Y,
                    position.X,position.Z,overheadPosition.X,overheadPosition.Z,
                    position.Y,overheadPosition.Y,velocity.X,velocity.Z,velocity.Y
                ))
            end
        end)
    end)
    if not physicsHoldOK then
        stopBrolyLoop("unanchored physics hold setup failed: "..tostring(physicsHoldError))
        return false
    end
    local cameraAimOK=aimBrolyCamera(getBroliRoot(boss))
    addLog(cameraAimOK and "BROLY V121 CAMERA AIM: Scriptable camera locked on live Broli"
        or "BROLY V121 CAMERA AIM WARNING: camera or live Broli root unavailable")

    S.brolyLoopPhase="HOLD"
    addLog(string.format("BROLY V121 PHYSICS HOLD START: height=%.0f targetY=%.2f actualY=%.2f anchored=%s holdMode=unanchored-VectorForce",
        height,targetY,root.Position.Y,tostring(root.Anchored)))
    addLog(S.brolyRunFarmMode == "NORMAL"
        and "BROLY V121 INPUTS: E -> R -> F -> T plus verified grounded Palm Rotation X; X is skipped unless floor ray, Humanoid state, clearance, and velocity all confirm ground contact; return via unanchored VectorForce"
        or "BROLY V121 INPUTS: overhead E -> R -> F -> T plus Palm Rotation X when cooldown is ready; X uses a close melee approach and returns to overhead; 200 confirmed damage triggers the intentional death reset")

    task.spawn(function()
        local sentCount,cycleCount,index=0,0,1
        local results={}
        local skills={{name="E",keyCode=0x45},{name="R",keyCode=0x52},{name="F",keyCode=0x46},{name="T",keyCode=0x54}}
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
                    addLog(string.format("BROLY V121 DAMAGE SAMPLE: +%s | accumulated=%s/%s",
                        fmt(observedDamage), fmt(S.brolyDamageAccumulated), fmt(S.brolyDamageTarget or 200)))
                end
                if (tonumber(S.brolyDamageAccumulated) or 0) >= 200 then
                    return false,"200 damage target reached"
                end
            end
            S.brolyLastObservedBossHP = liveHP and liveHP.current or nil
            if not hoverForce or hoverForce.Parent~=root then return false,"unanchored physics hold force disappeared" end
            local p=root.Position
            local xz=Vector3.new(p.X-overheadPosition.X,0,p.Z-overheadPosition.Z).Magnitude
            local dy=math.abs(p.Y-targetY)
            if xz>35 then return false,string.format("horizontal physics-hold drift exceeded 35 studs (%.1f)",xz) end
            if dy>25 then return false,string.format("vertical physics-hold drift exceeded 25 studs (%.1f)",dy) end

            local now=os.clock()
            if now-lastHoldSampleAt>=1.0 then
                addLog(string.format(
                    "BROLY V121 PHYSICS HOLD SAMPLE: position=(%.2f,%.2f,%.2f) target=(%.2f,%.2f,%.2f) xzError=%.2f anchored=%s forceY=%.1f velocity=(%.2f,%.2f,%.2f)",
                    p.X,p.Y,p.Z,overheadPosition.X,overheadPosition.Y,overheadPosition.Z,
                    xz,tostring(root.Anchored),hoverForce.Force.Y,
                    root.AssemblyLinearVelocity.X,root.AssemblyLinearVelocity.Y,root.AssemblyLinearVelocity.Z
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
                if root.Anchored then root.Anchored=false end
                humanoid.AutoRotate=false
                if not hoverForce or hoverForce.Parent~=root then
                    error("unanchored hover VectorForce is unavailable")
                end
                hoverForce.Enabled=true
            end)
            if not restoreOK then return false,restoreError end

            local returnDeadline=os.clock()+12
            local returnDistance=(root.Position-overheadPosition).Magnitude
            while os.clock()<returnDeadline do
                if not S.brolyLoopOn or S.brolyLoopGeneration~=generation
                    or LP.Character~=character or not root.Parent or humanoid.Health<=0 then
                    return false,"loop or character changed while returning to physics hold"
                end
                if root.Anchored then return false,"root became anchored while returning to physics hold" end
                returnDistance=(root.Position-overheadPosition).Magnitude
                local velocity=root.AssemblyLinearVelocity
                if returnDistance<=5 and math.abs(velocity.Y)<=18 then break end
                task.wait(0.05)
            end
            if returnDistance>8 then
                return false,string.format("physics hold did not recover overhead position; remaining error=%.1f studs",returnDistance)
            end
            S.brolyLoopPhase="HOLD"
            local currentBoss=getBrolyLiveBoss()
            aimBrolyCamera(currentBoss and getBroliRoot(currentBoss) or nil)
            addLog(string.format("BROLY V121 PALM RETURN: VectorForce recovered overhead position | error=%.2f | anchored=false",
                returnDistance))
            return true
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
                addLog(string.format("BROLY V121 PALM GROUND APPROACH: descending to ground beside Broli | offset=%.1f | targetFloorY=%.2f",
                    meleeDistance,groundHit.Position.Y))
            else
                palmPosition=liveBossRoot.Position+direction*meleeDistance+Vector3.new(0,1.5,0)
                S.brolyLoopPhase="PALM_MELEE_APPROACH"
                addLog(string.format("BROLY V121 PALM MELEE APPROACH: moving within %.1f studs of live Broli",
                    meleeDistance))
            end

            local palmCFrame=CFrame.lookAt(palmPosition,liveBossRoot.Position+Vector3.new(0,1.0,0))
            local moved,moveError=pcall(function()
                if hoverForce then
                    hoverForce.Enabled=false
                    hoverForce.Force=Vector3.zero
                end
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
                    addLog("BROLY V121 PALM GROUND REJECTED: stable ground contact not confirmed | "..tostring(lastGroundDetail))
                    local restored,restoreError=restoreBrolyOverheadAfterPalm()
                    return false,"Palm X skipped: player did not achieve stable ground contact"
                        ..(restored and "" or " | overhead restore failed: "..tostring(restoreError))
                end
                local stillGrounded,finalGroundDetail=inspectGroundContact()
                if not stillGrounded then
                    addLog("BROLY V121 PALM GROUND REJECTED AT CAST CHECK: "..tostring(finalGroundDetail))
                    local restored,restoreError=restoreBrolyOverheadAfterPalm()
                    return false,"Palm X skipped: ground contact was lost before cast"
                        ..(restored and "" or " | overhead restore failed: "..tostring(restoreError))
                end
                addLog("BROLY V121 PALM GROUND CONFIRMED: 4 stable samples | "..tostring(finalGroundDetail))
            else
                -- In Damage Reset, Broli can move between the initial CFrame approach
                -- and the range check. Re-target briefly instead of immediately failing
                -- the Palm attempt against a stale boss position.
                local approachCorrections=0
                task.wait(0.10)
                for attempt=1,3 do
                    if not S.brolyLoopOn or S.brolyLoopGeneration~=generation
                        or LP.Character~=character or humanoid.Health<=0 or not root.Parent then
                        break
                    end
                    local chaseBoss=getBrolyLiveBoss()
                    local chaseRoot=chaseBoss and getBroliRoot(chaseBoss)
                    if chaseBoss~=liveBoss or not (chaseRoot and chaseRoot.Parent) then
                        break
                    end
                    local chaseDistance=(root.Position-chaseRoot.Position).Magnitude
                    if chaseDistance<=8 then break end
                    local chaseToward=Vector3.new(
                        overheadPosition.X-chaseRoot.Position.X,0,
                        overheadPosition.Z-chaseRoot.Position.Z
                    )
                    if chaseToward.Magnitude<0.1 then
                        local look=chaseRoot.CFrame.LookVector
                        chaseToward=Vector3.new(-look.X,0,-look.Z)
                    end
                    if chaseToward.Magnitude<0.1 then chaseToward=Vector3.new(0,0,1) end
                    local chasePosition=chaseRoot.Position
                        +chaseToward.Unit*meleeDistance+Vector3.new(0,1.5,0)
                    local correctionOK=pcall(function()
                        if root.Anchored then root.Anchored=false end
                        root.CFrame=CFrame.lookAt(chasePosition,chaseRoot.Position+Vector3.new(0,1,0))
                        root.AssemblyLinearVelocity=Vector3.zero
                        root.AssemblyAngularVelocity=Vector3.zero
                    end)
                    if not correctionOK then break end
                    approachCorrections=approachCorrections+1
                    task.wait(0.12)
                end
                local verifyBoss=getBrolyLiveBoss()
                local verifyRoot=verifyBoss and getBroliRoot(verifyBoss)
                local verifyDistance=verifyRoot and (root.Position-verifyRoot.Position).Magnitude or math.huge
                addLog(string.format("BROLY V121 PALM APPROACH CHECK: corrections=%d/3 | distance=%.1f | rangeLimit=8.0",
                    approachCorrections,verifyDistance))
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
                    addLog("BROLY V121 PALM GROUND REJECTED IMMEDIATELY BEFORE X: "..tostring(groundDetail))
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
            addLog(string.format("BROLY V121 PALM CAST: mode=%s | X sent via %s | distance=%.1f | grounded=%s",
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
                addLog(string.format("BROLY V121 PALM RESULT: damage=%s | accumulated=%s/%s | HP=%s",
                    fmt(palmDamage),fmt(S.brolyDamageAccumulated or 0),
                    fmt(S.brolyDamageTarget or "no threshold"),fmt(afterHP.current)))
            end

            if S.brolyLoopOn and S.brolyLoopGeneration==generation
                and LP.Character==character and humanoid.Health>0 and root.Parent then
                local restored,restoreError=restoreBrolyOverheadAfterPalm()
                if not restored then
                    return false,"overhead restore failed after Palm Rotation: "..tostring(restoreError)
                end
                addLog(normalGroundPalm and "BROLY V121 PALM EXIT: returned to overhead hold 0.3s after grounded X"
                    or "BROLY V121 PALM RETURN: restored unanchored physics overhead position after X cooldown window")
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
                addLog("BROLY V121 DEATH RESET WARNING: live Broli/player references unavailable after restoring overhead hold")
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
                addLog("BROLY V121 DEATH RESET WARNING: no floor found at the grounded approach point; no local teleport attempted")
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
                addLog("BROLY V121 DEATH RESET WARNING: Humanoid MoveTo failed: "..tostring(moveError))
                return
            end

            addLog(string.format(
                "BROLY V121 DEATH RESET MOVE START: Humanoid MoveTo (no CFrame teleport) | start=%s | target=%s | startDistance=%.1f | targetFloorY=%.2f",
                tostring(startPosition),tostring(deathPosition),startDistance,groundHit.Position.Y
            ))

            local moveDeadline=os.clock()+12
            local lastMoveRefreshAt=0
            local lastMoveLogAt=0
            local reached=false
            while os.clock()<moveDeadline do
                if LP.Character~=resetCharacter or not resetHumanoid.Parent
                    or resetHumanoid.Health<=0 or not resetRoot.Parent then
                    addLog("BROLY V121 DEATH RESET MOVE STOP: player character changed or was defeated during approach")
                    return
                end

                local liveBoss,liveHP=getBrolyLiveBoss()
                local liveBossRoot=liveBoss and getBroliRoot(liveBoss)
                if liveBoss~=resetBoss or not liveBossRoot or not liveHP or liveHP.current<=0 then
                    addLog("BROLY V121 DEATH RESET MOVE STOP: Broli changed or boss round ended during approach")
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
                        "BROLY V121 DEATH RESET MOVE SAMPLE: distance=%.1f | verticalError=%.1f | floor=%s | position=%s",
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
                        "BROLY V121 DEATH RESET MOVE ARRIVED: grounded Humanoid movement reached Broli approach range | horizontalDistance=%.1f | position=%s | waiting for boss attack/death",
                        finalDistance,tostring(resetRoot.Position)
                    ))
                end
            else
                addLog("BROLY V121 DEATH RESET MOVE TIMEOUT: Humanoid did not reach grounded attack range; no local CFrame teleport was used")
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
                addLog("BROLY V121 HOLD MODE: skills disabled; waiting for manual stop")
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
                        local retryDelay=S.brolyRunFarmMode == "DAMAGE_RESET" and 6 or 2
                        S.brolyPalmReadyAt=os.clock()+retryDelay
                        addLog(string.format("BROLY V121 PALM RETRY BACKOFF: %.1fs | %s",
                            retryDelay,tostring(palmMethod)))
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
                    addLog("BROLY V121: completed E/R/F/T cycle "..tostring(cycleCount).."; continuing skill rotation")
                end
            end
        end)
        if S.brolyLoopGeneration==generation then
            stopBrolyLoop(ok and "farm worker ended" or ("runtime error: "..tostring(err)))
        elseif not ok then
            addLog("BROLY AUTO FARM ERROR after stop: "..tostring(err))
        end
        addLog("BROLY AUTO FARM SUMMARY: sent "..sentCount.." E/R/F/T inputs across "..cycleCount.." complete cycles")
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
    addLog("BROLY V121 AUTO FARM ON: mode="
        ..(S.brolyFarmMode == "NORMAL" and "NORMAL (E/R/F/T + grounded Palm X; no intentional death reset)"
            or "200 DAMAGE + DEATH RESET (overhead E/R/F/T + cooldown Palm X)")
        .." -> Dimension 2 -> native join -> overhead E/R/F/T + Palm X on cooldown -> auto rejoin after death/defeat")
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
                            addLog("BROLY V121 DEATH RESET TIMEOUT: player is still alive after 20s; damage counter reset and round/rejoin flow resumed")
                        else
                            if os.clock()-(S.brolyArenaLastWaitLogAt or 0)>=3 then
                                S.brolyArenaLastWaitLogAt=os.clock()
                                addLog("BROLY V121 DEATH RESET WAIT: remaining near Broli until the server defeats the current character")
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
                            addLog(string.format("BROLY V121 AUTO CONTROLLER POSITION RETRY: retry=%d/%d | reason=%s",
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
                            if root.Anchored then
                                if os.clock()-(S.brolyArenaLastWaitLogAt or 0)>=3 then
                                    S.brolyArenaLastWaitLogAt=os.clock()
                                    addLog("BROLY AUTO CONTROLLER WAIT: inside "..tostring(arenaAnchor)
                                        .." but HumanoidRootPart is anchored; no join retry will be sent")
                                end
                                task.wait(0.75)
                            else
                                addLog("BROLY AUTO CONTROLLER: live Broli confirmed inside BossArena; client-only boss freeze skipped; starting farm worker")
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
                                        addLog(string.format("BROLY V121 AUTO CONTROLLER START RETRY: retry=%d/%d | reason=%s",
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
    BROLY.setEnabled = setBrolyAutoEnabled
    BROLY.startLoop = function() setBrolyAutoEnabled(true) end
    BROLY.stopLoop = function() setBrolyAutoEnabled(false) end
    BROLY.samplePlayerHP = sampleBrolyPlayerHP
-- ============ END BROLY AUTO FARM CONTROLLER ============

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

local function countFruitInteractions(object)
    local prompts,clicks=0,0
    if object:IsA("ProximityPrompt") then prompts=prompts+1 end
    if object:IsA("ClickDetector") then clicks=clicks+1 end
    for _,child in ipairs(object:GetDescendants()) do
        if child:IsA("ProximityPrompt") then prompts=prompts+1
        elseif child:IsA("ClickDetector") then clicks=clicks+1 end
    end
    return prompts,clicks
end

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
        local prompts, clicks = countFruitInteractions(c.object)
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
        local movementBusy=S.brolyAutoEnabled or S.brolyLoopOn
            or S.kuramaMasterEnabled or S.kuramaAutoJoin
            or S.kuramaAuto or S.kuramaBusy or S.kuramaJoinBusy
        if S.fruitAuto and not movementBusy then
            local ok,err=pcall(collectNearestFruit,false,false)
            if not ok then addLog("FRUITS ERROR: "..tostring(err)) end
            task.wait(math.max(1.0,tonumber(S.fruitInterval) or 2.0))
        else
            if S.fruitAuto and movementBusy
                and os.clock()-(S.fruitLastWaitLogAt or 0)>=10 then
                S.fruitLastWaitLogAt=os.clock()
                addLog("FRUITS: waiting; Kurama or Broly currently owns character movement")
                if S.fruitStatusLabel and S.fruitStatusLabel.Parent then
                    S.fruitStatusLabel.Text="Waiting for Kurama/Broly automation to stop"
                end
            end
            task.wait(0.4)
        end
    end
end)

local function shutdown()
    S.brolyAutoEnabled=false
    S.brolyAutoGeneration=(tonumber(S.brolyAutoGeneration) or 0)+1
    S.kuramaMasterEnabled=false
    S.kuramaAutoJoin=false
    S.kuramaRepeatPending=false
    S.kuramaAuto=false
    S.fruitAuto=false
    S.brolyAwaitingDeathReset=false
    S.brolyResetAt=nil
    if BROLY and BROLY.stopLoop then pcall(BROLY.stopLoop) end
    pcall(stopKuramaEvasion)
    for _,connection in ipairs(CONNS) do
        pcall(function() connection:Disconnect() end)
    end
    for _,thread in ipairs(THREADS) do
        if thread~=coroutine.running() then pcall(task.cancel,thread) end
    end
    if S.gui then pcall(function() S.gui:Destroy() end) end
    if type(getgenv)=="function" then
        local ok,env=pcall(getgenv)
        if ok and env then env.OGAFS_Stop=nil end
    end
    print("[OGAFS Focused] closed")
end
if type(getgenv)=="function" then
    local ok,env=pcall(getgenv)
    if ok and env then env.OGAFS_Stop=shutdown end
end
local T={
    bg=Color3.fromRGB(17,13,12),side=Color3.fromRGB(23,17,15),
    card=Color3.fromRGB(32,24,21),line=Color3.fromRGB(58,42,35),
    hot=Color3.fromRGB(255,92,36),amber=Color3.fromRGB(255,176,66),
    text=Color3.fromRGB(245,236,231),muted=Color3.fromRGB(154,135,126)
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

local function buildUI()
    local W,H=440,380
    local playerGui=LP:WaitForChild("PlayerGui",10)
    if not playerGui then error("PlayerGui unavailable; cannot build OG AFS Focused panel") end
    for _,child in ipairs(playerGui:GetChildren()) do
        if child:IsA("ScreenGui") and (
            child.Name:match("^OGAFS_PanelV%d+$") or child.Name:match("^OGAFS_FocusedPanelV%d+$") or child.Name:match("^OGAFS_LitePanelV%d+$") or child.Name:match("^OGAFS_PhysicsHoldPanelV%d+$") or child.Name:match("^OGAFS_SafeDistancePanelV%d+$")
        ) then pcall(function() child:Destroy() end) end
    end
    local sg=make("ScreenGui",{Name="OGAFS_SafeDistancePanelV121",ResetOnSpawn=false,DisplayOrder=999999},playerGui)
    S.gui=sg
    local main=make("Frame",{
        Size=UDim2.new(0,W,0,H),AnchorPoint=Vector2.new(0.5,0.5),
        Position=UDim2.new(0.5,0,0.5,0),BackgroundColor3=T.bg,Active=true
    },sg)
    round(main,14);stroke(main)
    local scale=make("UIScale",{},main)
    local function fit()
        local size=sg.AbsoluteSize
        if size.X>0 then scale.Scale=math.min(1,(size.X-16)/W,(size.Y-16)/H) end
    end
    sg:GetPropertyChangedSignal("AbsoluteSize"):Connect(fit);fit()
    local function draggable(handle,target)
        local moved=false
        handle.InputBegan:Connect(function(input)
            if input.UserInputType~=Enum.UserInputType.Touch
                and input.UserInputType~=Enum.UserInputType.MouseButton1 then return end
            local from,pos=input.Position,target.Position
            moved=false
            local move,stop
            move=UserInputService.InputChanged:Connect(function(changed)
                if changed==input or changed.UserInputType==Enum.UserInputType.MouseMovement then
                    local delta=changed.Position-from
                    if delta.Magnitude>6 then moved=true end
                    target.Position=UDim2.new(pos.X.Scale,pos.X.Offset+delta.X,pos.Y.Scale,pos.Y.Offset+delta.Y)
                end
            end)
            stop=input.Changed:Connect(function()
                if input.UserInputState==Enum.UserInputState.End then move:Disconnect();stop:Disconnect() end
            end)
            CONNS[#CONNS+1]=move
        end)
        return function() return moved end
    end
    local header=make("Frame",{Size=UDim2.new(1,0,0,38),BackgroundTransparency=1,Active=true},main)
    draggable(header,main)
    local mark=make("Frame",{Position=UDim2.new(0,12,0,11),Size=UDim2.new(0,16,0,16),Rotation=45,BackgroundColor3=T.hot},header)
    round(mark,4)
    label(header,"OG AFS",38,0,72,38,14,T.text,true)
    local pageTitle=label(header,"Kurama",112,0,130,38,11,T.muted)
    label(header,"v118 FOCUSED",260,0,78,38,10,T.hot,true)
    local pill=button(sg,"OG AFS",0,0,96,36,nil,true)
    pill.Position=UDim2.new(0,12,0.3,0);pill.Visible=false
    local wasDragged=draggable(pill,pill)
    pill.Activated:Connect(function() if not wasDragged() then pill.Visible=false;main.Visible=true end end)
    button(header,"-",W-74,5,30,28,function() main.Visible=false;pill.Visible=true end)
    button(header,"X",W-39,5,30,28,shutdown,true)
    local side=make("ScrollingFrame",{
        Position=UDim2.new(0,0,0,38),Size=UDim2.new(0,84,1,-38),
        BackgroundColor3=T.side,BorderSizePixel=0,ClipsDescendants=true,
        Active=true,CanvasSize=UDim2.new(0,0,0,140),
        ScrollingDirection=Enum.ScrollingDirection.Y,ScrollBarThickness=3,
        ScrollBarImageColor3=T.hot
    },main)
    round(side,14)
    local pages,tabs={},{}
    local function show(name)
        for tabName,page in pairs(pages) do
            page.Visible=tabName==name
            tabs[tabName].BackgroundColor3=tabName==name and T.hot or T.card
            tabs[tabName].TextColor3=tabName==name and T.text or T.muted
        end
        pageTitle.Text=name
    end
    local navOrder={"Fruits","Kurama","Broly","Logs"}
    for i,name in ipairs(navOrder) do
        pages[name]=make("ScrollingFrame",{
            Position=UDim2.new(0,92,0,40),Size=UDim2.new(1,-98,1,-46),
            BackgroundTransparency=1,BorderSizePixel=0,ScrollBarThickness=3,
            ScrollBarImageColor3=T.hot,CanvasSize=UDim2.new(),
            AutomaticCanvasSize=Enum.AutomaticSize.Y,Visible=false
        },main)
        tabs[name]=button(side,name,7,5+(i-1)*30,70,28,function() show(name) end)
        local border=tabs[name]:FindFirstChildOfClass("UIStroke")
        if border then border:Destroy() end
    end
    local function card(pageName,x,y,w,h)
        local frame=make("Frame",{
            Position=UDim2.new(0,x,0,y),Size=UDim2.new(0,w,0,h),BackgroundColor3=T.card
        },pages[pageName])
        round(frame,10);stroke(frame)
        return frame
    end

    -- Fruits
    local fc=card("Fruits",1,2,336,166)
    label(fc,"Fruit special-power collector",12,8,250,24,13,T.text,true)
    toggle(fc,282,8,function(enabled)
        S.fruitAuto=enabled
        if enabled then
            S.fruitAttempted={};S.fruitLastWaitLogAt=0
            addLog("AUTO FRUITS ON: scans Workspace.FruitSpawners and name-matched fruit objects")
            addLog("AUTO FRUITS pauses while Kurama or Broly controls character movement")
        else
            addLog("AUTO FRUITS OFF: collector stopped")
            if S.fruitStatusLabel and S.fruitStatusLabel.Parent then S.fruitStatusLabel.Text="Stopped" end
        end
    end)
    label(fc,"Interval",12,43,48,24,9,T.muted)
    field(fc,62,40,74,"seconds",tostring(S.fruitInterval),function(v) S.fruitInterval=math.max(1,tonumber(v) or 2) end)
    label(fc,"Max dist",150,43,54,24,9,T.muted)
    field(fc,205,40,119,"studs",tostring(S.fruitMaxDistance),function(v) S.fruitMaxDistance=math.max(100,tonumber(v) or 50000) end)
    button(fc,"Scan fruits",12,78,94,30,scanFruitObjects,true)
    button(fc,"TP nearest",113,78,100,30,tpNearestFruit)
    button(fc,"Collect once",220,78,104,30,function() collectNearestFruit(true,true) end)
    S.fruitStatusLabel=label(fc,"Source: Workspace.FruitSpawners | waiting for scan",12,119,312,20,9,T.muted)
    local fi=card("Fruits",1,174,336,92)
    label(fi,"Collection method",12,7,160,18,11,T.text,true)
    label(fi,"Teleport + touch > ProximityPrompt > ClickDetector",12,28,312,16,9,T.amber)
    label(fi,"Auto collection pauses during Kurama/Broly automation.",12,49,312,16,9,T.muted)
    label(fi,"Use Scan fruits and inspect Logs if no fruit is found.",12,67,312,16,9,T.muted)

    -- Kurama
    local kc=card("Kurama",1,2,336,202)
    label(kc,"Unified Auto Boss Farm | Join + Fight + Repeat",12,7,264,22,11,T.text,true)
    S.kuramaMasterToggleSet=toggle(kc,282,7,function(enabled)
        if enabled and S.brolyAutoEnabled then
            BROLY.setEnabled(false)
            addLog("BROLY AUTO CONTROLLER: disarmed because Kurama automation was enabled")
        end
        S.kuramaMasterEnabled=enabled;S.kuramaAutoJoin=enabled;S.kuramaRepeatPending=enabled
        S.kuramaAuto=false;S.kuramaRuntimeErrorCount=0
        if enabled then
            S.kuramaRespawnPending=false;S.kuramaDeadCharacter=nil
            S.kuramaRespawnCharacter=nil;S.kuramaRespawnCharacterAt=0
            S.kuramaMustRejoinAfterRespawn=false;S.kuramaJoinEquipSent=false
            S.kuramaJoinLastNoTargetLog=0;S.kuramaBossMissingSince=0
            kuramaStatsReset();S.kuramaJoinedAwaitingBoss=false;S.kuramaJoinConfirmedAt=0
            S.kuramaPhase="STARTING";KS.sessionStartedAt=os.clock()
            addLog("KURAMA UNIFIED CONTROLLER ON: equip 5 -> join -> Palm Rotation -> validated escape -> repeat")
            S.kuramaJoinEquipSent=kuramaPressSlot5()
            if kuramaStartCycleForLiveBoss() then addLog("KURAMA UNIFIED CONTROLLER: active boss found; combat starting")
            else kuramaSetPhase("JOINING","Finding World Boss join prompt...") end
        else
            S.kuramaMasterEnabled=false;S.kuramaAutoJoin=false;S.kuramaRepeatPending=false
            S.kuramaAuto=false;S.kuramaRespawnPending=false;S.kuramaDeadCharacter=nil
            S.kuramaRespawnCharacter=nil;S.kuramaMustRejoinAfterRespawn=false
            S.kuramaJoinedAwaitingBoss=false;S.kuramaJoinConfirmedAt=0
            stopKuramaEvasion();S.kuramaPhase="OFF"
            addLog("KURAMA UNIFIED CONTROLLER OFF: join, combat and repeat mode disarmed")
            kuramaSetStatus("Stopped")
        end
        kuramaStatsUpdateUI()
    end)
    S.kuramaToggleSet=S.kuramaMasterToggleSet;S.kuramaJoinToggleSet=S.kuramaMasterToggleSet
    button(kc,"Scan boss",12,38,72,27,scanKurama,true)
    button(kc,"Press 5",90,38,65,27,kuramaPressSlot5)
    button(kc,"Test X",161,38,65,27,kuramaCastX)
    button(kc,"Scan CD",232,38,92,27,function() scanPalmRotationCooldownUI(true) end)
    field(kc,12,76,58,"fallback s",tostring(S.kuramaCooldown),function(v)
        S.kuramaCooldown=math.max(1,math.min(120,tonumber(v) or 12));addLog("KURAMA fallback cooldown set to "..tostring(S.kuramaCooldown).."s")
    end)
    field(kc,78,76,58,"offset",tostring(S.kuramaCornerOffset),function(v)
        S.kuramaCornerOffset=math.max(500,math.min(2000,tonumber(v) or 500));addLog("KURAMA corner offset set to "..tostring(S.kuramaCornerOffset).." studs per axis")
    end)
    field(kc,144,76,58,"TP sec",tostring(S.kuramaCornerInterval),function(v)
        S.kuramaCornerInterval=math.max(0.75,math.min(8,tonumber(v) or 1.25));addLog("KURAMA TP interval set to "..tostring(S.kuramaCornerInterval).."s")
    end)
    field(kc,210,76,58,"min dist",tostring(S.kuramaMinDistance),function(v)
        S.kuramaMinDistance=math.max(500,math.min(1800,tonumber(v) or 500));addLog("KURAMA minimum live distance set to "..tostring(S.kuramaMinDistance).." studs")
    end)
    field(kc,276,76,48,"stop %",tostring(S.kuramaStopHPPercent),function(v)
        S.kuramaStopHPPercent=math.max(0,math.min(90,tonumber(v) or 0))
        addLog(S.kuramaStopHPPercent<=0 and "KURAMA emergency HP percentage stop DISABLED (0%); player-defeated stop remains active"
            or "KURAMA emergency HP stop set to "..tostring(S.kuramaStopHPPercent).."%")
    end)
    S.kuramaStatusLabel=label(kc,"OFF | unified auto join + Palm Rotation",12,112,312,18,9,T.amber)
    label(kc,"Cooldown UI auto-detection is attempted; fallback seconds remain the minimum lockout.",12,134,312,28,8,T.muted)
    local ka=card("Kurama",1,212,336,106)
    label(ka,"Aerial skill burst | E -> R -> F",12,7,245,20,11,T.text,true)
    S.kuramaAerialSkillsToggleSet=toggle(ka,282,6,function(v)
        S.kuramaAerialSkillsEnabled=v;addLog("KURAMA AERIAL SKILLS = "..tostring(v))
    end,S.kuramaAerialSkillsEnabled)
    label(ka,"Height",12,38,42,22,9,T.muted)
    field(ka,54,35,68,"studs",tostring(S.kuramaAerialHeight),function(v)
        S.kuramaAerialHeight=math.max(50,math.min(400,tonumber(v) or 150));addLog("KURAMA aerial height set to "..tostring(S.kuramaAerialHeight).." studs")
    end)
    label(ka,"Offset",128,38,48,22,9,T.muted)
    field(ka,176,35,66,"studs",tostring(S.kuramaAerialOffset),function(v)
        S.kuramaAerialOffset=math.max(50,math.min(400,tonumber(v) or 150));addLog("KURAMA aerial horizontal offset set to "..tostring(S.kuramaAerialOffset).." studs")
    end)
    label(ka,"Gap",248,38,32,22,9,T.muted)
    field(ka,280,35,44,"sec",tostring(S.kuramaAerialKeyGap),function(v)
        S.kuramaAerialKeyGap=math.max(0.08,math.min(1.5,tonumber(v) or 0.80));addLog("KURAMA aerial key gap set to "..tostring(S.kuramaAerialKeyGap).."s")
    end)
    button(ka,"Test E/R/F",12,70,100,27,function()
        if S.kuramaAuto or S.kuramaBusy or S.kuramaMasterEnabled then addLog("KURAMA AERIAL TEST: stop Unified Auto Boss Farm before running a manual test");return end
        local testBoss=findKuramaBoss()
        if not testBoss then addLog("KURAMA AERIAL TEST: no live Kurama found");return end
        task.spawn(function() kuramaAerialSkillBurst(testBoss,false) end)
    end,true)
    label(ka,"NE: E -> W: R -> SE: F; each position aims down.",122,73,202,24,8,T.muted)
    local kj=card("Kurama",1,326,336,88)
    label(kj,"Manual controls / diagnostics",12,6,200,18,10,T.text,true)
    button(kj,"Scan join",12,29,72,27,scanWorldBossJoin,true)
    button(kj,"Join once",90,29,72,27,function()
        S.kuramaJoinEquipSent=false
        local ok,joined=pcall(runWorldBossJoinAttempt)
        if not ok then addLog("KURAMA JOIN ONCE ERROR: "..tostring(joined)) end
    end)
    button(kj,"Scan powers",168,29,88,27,inspectEquippedSpecialPowers)
    button(kj,"Reset stats",262,29,62,27,kuramaStatsReset)
    local ks=card("Kurama",1,420,336,150)
    label(ks,"Farming statistics | this execution session",12,6,300,18,10,T.text,true)
    S.kuramaStatsLabels.kills=label(ks,"Kills: 0",12,29,150,15,9,T.text)
    S.kuramaStatsLabels.damage=label(ks,"Boss damage: 0",174,29,150,15,9,T.text)
    S.kuramaStatsLabels.avgDamage=label(ks,"Avg damage/cast: 0",12,49,150,15,9,T.text)
    S.kuramaStatsLabels.casts=label(ks,"Casts: 0 | hit 0 | miss 0",174,49,150,15,8,T.text)
    S.kuramaStatsLabels.hitRate=label(ks,"Hit confirmation: 0.0%",12,69,150,15,9,T.text)
    S.kuramaStatsLabels.avgTime=label(ks,"Avg boss time: 0m 00s",174,69,150,15,9,T.text)
    S.kuramaStatsLabels.hpLost=label(ks,"Player HP lost: 0",12,89,312,15,9,T.text)
    S.kuramaStatsLabels.runtime=label(ks,"Session: 0m 00s",12,109,150,15,9,T.text)
    S.kuramaStatsLabels.state=label(ks,"Controller: OFF",174,109,150,15,9,T.amber)
    S.kuramaStatsLabels.avgAttempt=label(ks,"Avg damage/attempt: 0",12,129,150,15,9,T.text)
    S.kuramaStatsLabels.lastRound=label(ks,"Last round damage: 0",174,129,150,15,9,T.text)
    kuramaStatsUpdateUI()
    button(pages.Kurama,"Cooldown scan",1,578,105,27,function() scanPalmRotationCooldownUI(true) end,true)
    button(pages.Kurama,"Inspect powers",112,578,105,27,inspectEquippedSpecialPowers)
    button(pages.Kurama,"Reset metrics",223,578,112,27,kuramaStatsReset)
    task.spawn(function()
        while S.gui and S.gui.Parent do kuramaStatsUpdateUI();task.wait(1) end
    end)

    -- Broly
    local bc=card("Broly",1,2,336,212)
    label(bc,"Broly Unified Auto Farm",12,7,300,20,11,T.text,true)
    button(bc,"Scan Broli",12,34,94,29,BROLY.scanBoss,true)
    button(bc,"Start Auto Farm",112,34,102,29,BROLY.startLoop,true)
    button(bc,"Stop Auto Farm",220,34,104,29,BROLY.stopLoop)
    label(bc,"FARM MODE | Choose before starting",12,69,312,16,8,T.muted,true)
    S.brolyDamageResetModeButton=button(bc,"200 Damage + Reset",12,87,148,27,function()
        if S.brolyAutoEnabled or S.brolyLoopOn then addLog("BROLY FARM MODE: stop Auto Farm before changing modes");return end
        S.brolyFarmMode="DAMAGE_RESET"
        S.brolyDamageResetModeButton.BackgroundColor3=T.hot
        S.brolyNormalModeButton.BackgroundColor3=T.card
        if S.brolyFarmModeStatusLabel and S.brolyFarmModeStatusLabel.Parent then
            S.brolyFarmModeStatusLabel.Text="Overhead E/R/F/T + Palm X on cooldown. X uses close melee approach; 200 damage triggers death reset."
        end
        addLog("BROLY FARM MODE SELECTED: overhead E/R/F/T plus Palm X whenever cooldown is ready; 200 damage triggers death reset")
    end,S.brolyFarmMode~="NORMAL")
    S.brolyNormalModeButton=button(bc,"Normal | Verified Ground Palm X",172,87,152,27,function()
        if S.brolyAutoEnabled or S.brolyLoopOn then addLog("BROLY FARM MODE: stop Auto Farm before changing modes");return end
        S.brolyFarmMode="NORMAL"
        S.brolyDamageResetModeButton.BackgroundColor3=T.card
        S.brolyNormalModeButton.BackgroundColor3=T.hot
        if S.brolyFarmModeStatusLabel and S.brolyFarmModeStatusLabel.Parent then
            S.brolyFarmModeStatusLabel.Text="E/R/F/T + verified grounded Palm X; 4 stable ground samples required before X, then return after 0.3s. No intentional death reset."
        end
        addLog("BROLY FARM MODE SELECTED: normal E/R/F/T + verified grounded Palm Rotation X; no intentional death reset")
    end,S.brolyFarmMode=="NORMAL")
    S.brolyFarmModeStatusLabel=label(bc,
        S.brolyFarmMode=="NORMAL"
            and "E/R/F/T + verified grounded Palm X; 4 stable ground samples required before X, then return after 0.3s. No intentional death reset."
            or "Overhead E/R/F/T plus Palm X on cooldown until 200 damage, then intentional death reset.",
        12,117,312,22,7,T.amber)
    label(bc,"Center: Workspace.BossArena.BossSpawn (read dynamically)",12,142,312,15,8,T.muted)
    label(bc,"Target: 60 studs above BossSpawn | upright physics hold",12,158,312,15,8,T.muted)
    label(bc,"Reset mode: overhead E/R/F/T + close Palm X. Normal: grounded Palm X.",12,174,312,15,8,T.text)
    label(bc,"Auto rejoins after rounds. Stop releases the hold.",12,190,312,15,7,T.amber)
    local bd=card("Broly",1,222,336,78)
    label(bd,"Useful logs",12,7,180,18,10,T.text,true)
    button(bd,"Player HP log",12,31,104,27,function() BROLY.samplePlayerHP() end,true)
    label(bd,"Damage events and HP samples are recorded during the farm.",124,31,200,30,8,T.muted)

    -- Logs
    local lc=card("Logs",1,2,336,326)
    label(lc,"Session diagnostics",12,7,200,18,10,T.text,true)
    button(lc,"Copy",12,31,58,26,function()
        if type(setclipboard)=="function" then
            local ok,err=pcall(setclipboard,table.concat(S.log,"\n"))
            if not ok then addLog("LOGS COPY FAILED: "..tostring(err)) end
        else addLog("LOGS COPY: executor clipboard API unavailable") end
    end,true)
    button(lc,"Clear",76,31,58,26,function() S.log={} end)
    button(lc,"Kurama",140,31,58,26,scanKurama)
    button(lc,"Broli",204,31,58,26,BROLY.scanBoss)
    button(lc,"Fruits",268,31,58,26,scanFruitObjects)
    button(lc,"Join scan",12,64,96,26,scanWorldBossJoin)
    button(lc,"Player HP",114,64,96,26,BROLY.samplePlayerHP)
    S.logBox=make("TextBox",{
        Position=UDim2.new(0,12,0,98),Size=UDim2.new(0,312,0,214),
        BackgroundColor3=T.side,TextColor3=T.amber,Font=Enum.Font.Code,
        TextSize=9,Text="",TextWrapped=true,MultiLine=true,TextEditable=false,
        ClearTextOnFocus=false,ClipsDescendants=true,
        TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Bottom
    },lc)
    round(S.logBox);stroke(S.logBox)
    show("Kurama")
end

buildUI()
addLog("OG AFS SAFE-DISTANCE VERSION: V121 | Features: Kurama, Broly, Fruits, Logs")
addLog("Broly launch clearance is at least 150 studs; launch positioning uses Humanoid MoveTo.")
addLog("Overhead hold uses unanchored ApplyImpulse + VectorForce; Damage Reset and Normal modes both use Palm X, with close melee approach in Damage Reset and grounded approach in Normal.")
addLog("V121 Safe-Distance ready | four tabs loaded.")
