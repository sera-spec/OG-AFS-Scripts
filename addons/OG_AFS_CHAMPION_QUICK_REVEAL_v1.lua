-- OG AFS CHAMPION QUICK REVEAL V1
-- Client-side visual optimization for:
-- Players.LocalPlayer.PlayerGui.Main.ObtainGranted.Champions
--
-- IMPORTANT:
-- * This only shortens local UI tweens created for the Champions reward panel.
-- * It does not change server roll timing, reward results, odds, currency, costs, or remotes.
-- * The observed ~4-second gaps between reward updates may remain. Those are not proven to be UI tweens.
-- * Executor support for hookfunction is required.
--
-- Run this alongside the existing OG AFS panel. Toggle QUICK REVEAL ON/OFF in this small panel.

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local CoreGui = game:GetService("CoreGui")
local LocalPlayer = Players.LocalPlayer

local ENV = _G
pcall(function()
    if type(getgenv) == "function" then
        ENV = getgenv()
    end
end)

-- Stop the previous copy's UI and disable its handler before reloading.
pcall(function()
    if type(ENV.OGAFS_QuickRevealStop) == "function" then
        ENV.OGAFS_QuickRevealStop()
    end
end)

local STATE = {
    enabled = true,
    duration = 0.08,
    intercepted = 0,
    totalCalls = 0,
    awardUpdates = 0,
    lastAward = "none",
    lastCounter = "none",
    status = "Initializing",
    hooked = false,
    stopped = false,
    connections = {},
    gui = nil,
    panel = nil,
    statusLabel = nil,
    statsLabel = nil,
    toggleButton = nil,
    durationBox = nil,
    minimized = false,
}

local function addConnection(signal, callback)
    local ok, connection = pcall(function()
        return signal:Connect(callback)
    end)
    if ok and connection then
        table.insert(STATE.connections, connection)
        return connection
    end
    return nil
end

local function findChampionsPanel()
    local playerGui = LocalPlayer:FindFirstChildOfClass("PlayerGui")
    if not playerGui then return nil end

    local main = playerGui:FindFirstChild("Main")
    local obtainGranted = main and main:FindFirstChild("ObtainGranted")
    return obtainGranted and obtainGranted:FindFirstChild("Champions") or nil
end

local function isChampionsTarget(instance)
    if typeof(instance) ~= "Instance" then return false end

    local panel = findChampionsPanel()
    if not panel then return false end

    if instance == panel then
        return true
    end

    local ok, result = pcall(function()
        return instance:IsDescendantOf(panel)
    end)
    return ok and result == true
end

local function refreshUI()
    if STATE.statusLabel and STATE.statusLabel.Parent then
        STATE.statusLabel.Text = STATE.status
    end

    if STATE.statsLabel and STATE.statsLabel.Parent then
        STATE.statsLabel.Text = string.format(
            "Shortened tweens: %d   |   Award updates: %d\nLast: %s  |  Counter: %s",
            STATE.intercepted,
            STATE.awardUpdates,
            tostring(STATE.lastAward),
            tostring(STATE.lastCounter)
        )
    end

    if STATE.toggleButton and STATE.toggleButton.Parent then
        STATE.toggleButton.Text = STATE.enabled and "QUICK REVEAL: ON" or "QUICK REVEAL: OFF"
        STATE.toggleButton.BackgroundColor3 = STATE.enabled
            and Color3.fromRGB(38, 125, 82)
            or Color3.fromRGB(105, 75, 75)
    end
end

local function setStatus(message)
    STATE.status = tostring(message)
    refreshUI()
    print("[OGAFS QUICK REVEAL] " .. STATE.status)
end

local function watchRewardText(instance)
    if not instance:IsA("TextLabel") and not instance:IsA("TextButton") and not instance:IsA("TextBox") then
        return
    end

    if instance.Name == "Award" then
        local function updateAward()
            local value = tostring(instance.Text or "")
            if value ~= "" and value ~= STATE.lastAward then
                STATE.lastAward = value
                STATE.awardUpdates += 1
                refreshUI()
                print("[OGAFS QUICK REVEAL] Award changed: " .. value)
            end
        end
        updateAward()
        addConnection(instance:GetPropertyChangedSignal("Text"), updateAward)
    elseif instance.Name == "TextLabel" then
        local function updateCounter()
            local value = tostring(instance.Text or "")
            if value:find("Auto%-sold") or value == "You obtained:" then
                STATE.lastCounter = value
                refreshUI()
            end
        end
        updateCounter()
        addConnection(instance:GetPropertyChangedSignal("Text"), updateCounter)
    end
end

local function attachRewardPanel(panel)
    if not panel then return end

    for _, descendant in ipairs(panel:GetDescendants()) do
        watchRewardText(descendant)
    end

    addConnection(panel.DescendantAdded, function(descendant)
        watchRewardText(descendant)
    end)

    setStatus("Reward panel found. Visual tween hook is active.")
end

-- The reward panel is created/used on demand, so watch PlayerGui for it.
local function installRewardWatcher()
    local playerGui = LocalPlayer:FindFirstChildOfClass("PlayerGui")
    if not playerGui then
        setStatus("Waiting for PlayerGui.")
        return
    end

    local existing = findChampionsPanel()
    if existing then
        attachRewardPanel(existing)
    end

    addConnection(playerGui.DescendantAdded, function(instance)
        if instance.Name == "Champions" and instance.Parent
            and instance.Parent.Name == "ObtainGranted" then
            task.defer(function()
                if instance.Parent then
                    attachRewardPanel(instance)
                end
            end)
        end
    end)
end

-- Hook TweenService:Create and shorten only tweens whose target is inside
-- the observed Champions reward panel.
local function installTweenHook()
    if type(hookfunction) ~= "function" then
        setStatus("UNSUPPORTED: this executor has no hookfunction().")
        return false
    end

    local originalCreate
    local ok, result = pcall(function()
        originalCreate = hookfunction(TweenService.Create, function(self, instance, tweenInfo, properties)
            if self == TweenService then
                STATE.totalCalls += 1

                if STATE.enabled
                    and isChampionsTarget(instance)
                    and typeof(tweenInfo) == "TweenInfo"
                    and tweenInfo.Time > STATE.duration then

                    local shortenedInfo = TweenInfo.new(
                        STATE.duration,
                        tweenInfo.EasingStyle,
                        tweenInfo.EasingDirection,
                        tweenInfo.RepeatCount,
                        tweenInfo.Reverses,
                        tweenInfo.DelayTime
                    )

                    STATE.intercepted += 1
                    if STATE.intercepted == 1 or STATE.intercepted % 10 == 0 then
                        print(string.format(
                            "[OGAFS QUICK REVEAL] Shortened Champions tween #%d: %.3fs -> %.3fs",
                            STATE.intercepted,
                            tweenInfo.Time,
                            STATE.duration
                        ))
                    end
                    refreshUI()
                    return originalCreate(self, instance, shortenedInfo, properties)
                end
            end

            return originalCreate(self, instance, tweenInfo, properties)
        end)
    end)

    if not ok or type(originalCreate) ~= "function" then
        setStatus("HOOK FAILED: " .. tostring(result))
        return false
    end

    STATE.hooked = true
    setStatus("Hook installed. Waiting for Champions reward tweens.")
    return true
end

local function stop()
    if STATE.stopped then return end
    STATE.stopped = true
    STATE.enabled = false

    for _, connection in ipairs(STATE.connections) do
        pcall(function()
            connection:Disconnect()
        end)
    end
    table.clear(STATE.connections)

    if STATE.gui then
        pcall(function()
            STATE.gui:Destroy()
        end)
    end

    print("[OGAFS QUICK REVEAL] Disabled. The hook remains installed but inactive until the executor session ends.")
end

ENV.OGAFS_QuickRevealStop = stop

-- Create a compact, draggable, touch-compatible control panel.
local viewport = Vector2.new(1280, 720)
pcall(function()
    local camera = workspace.CurrentCamera
    if camera then viewport = camera.ViewportSize end
end)

local compact = UserInputService.TouchEnabled or viewport.X < 700
local panelWidth = compact and 300 or 340
local panelHeight = 174

local gui = Instance.new("ScreenGui")
gui.Name = "OGAFS_ChampionQuickReveal"
gui.ResetOnSpawn = false
gui.DisplayOrder = 100020
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
STATE.gui = gui

local parent
pcall(function()
    if type(gethui) == "function" then
        parent = gethui()
    end
end)
if not parent then
    pcall(function() parent = CoreGui end)
end
if not parent then
    parent = LocalPlayer:WaitForChild("PlayerGui")
end
gui.Parent = parent

local panel = Instance.new("Frame")
panel.Name = "Panel"
panel.Size = UDim2.fromOffset(panelWidth, panelHeight)
panel.Position = UDim2.new(0.5, -panelWidth / 2, 0.20, 0)
panel.BackgroundColor3 = Color3.fromRGB(24, 28, 36)
panel.BorderSizePixel = 0
panel.Parent = gui
STATE.panel = panel
Instance.new("UICorner", panel).CornerRadius = UDim.new(0, 9)

local header = Instance.new("TextLabel")
header.Size = UDim2.new(1, -72, 0, 30)
header.Position = UDim2.fromOffset(10, 4)
header.BackgroundTransparency = 1
header.Text = "OG AFS | CHAMPION QUICK REVEAL"
header.TextColor3 = Color3.fromRGB(240, 243, 248)
header.Font = Enum.Font.GothamBold
header.TextSize = compact and 9 or 10
header.TextXAlignment = Enum.TextXAlignment.Left
header.Parent = panel
header.Active = true

local function makeButton(text, size, position, color)
    local button = Instance.new("TextButton")
    button.Size = size
    button.Position = position
    button.BackgroundColor3 = color
    button.Text = text
    button.TextColor3 = Color3.new(1, 1, 1)
    button.Font = Enum.Font.GothamBold
    button.TextSize = 9
    button.TextWrapped = true
    button.Parent = panel
    Instance.new("UICorner", button).CornerRadius = UDim.new(0, 5)
    return button
end

local minimizeButton = makeButton("-", UDim2.fromOffset(26, 23), UDim2.new(1, -60, 0, 7), Color3.fromRGB(72, 82, 98))
local closeButton = makeButton("X", UDim2.fromOffset(26, 23), UDim2.new(1, -31, 0, 7), Color3.fromRGB(105, 64, 64))

local statusLabel = Instance.new("TextLabel")
statusLabel.Size = UDim2.new(1, -20, 0, 28)
statusLabel.Position = UDim2.fromOffset(10, 38)
statusLabel.BackgroundColor3 = Color3.fromRGB(14, 18, 24)
statusLabel.TextColor3 = Color3.fromRGB(195, 215, 235)
statusLabel.Text = "Initializing..."
statusLabel.Font = Enum.Font.Gotham
statusLabel.TextSize = 8
statusLabel.TextWrapped = true
statusLabel.Parent = panel
Instance.new("UICorner", statusLabel).CornerRadius = UDim.new(0, 5)
STATE.statusLabel = statusLabel

local toggleButton = makeButton(
    "QUICK REVEAL: ON",
    UDim2.new(1, -20, 0, 29),
    UDim2.fromOffset(10, 73),
    Color3.fromRGB(38, 125, 82)
)
STATE.toggleButton = toggleButton

local durationLabel = Instance.new("TextLabel")
durationLabel.Size = UDim2.fromOffset(100, 24)
durationLabel.Position = UDim2.fromOffset(10, 108)
durationLabel.BackgroundTransparency = 1
durationLabel.Text = "Tween duration (s)"
durationLabel.TextColor3 = Color3.fromRGB(200, 205, 215)
durationLabel.Font = Enum.Font.Gotham
durationLabel.TextSize = 8
durationLabel.TextXAlignment = Enum.TextXAlignment.Left
durationLabel.Parent = panel

local durationBox = Instance.new("TextBox")
durationBox.Size = UDim2.fromOffset(66, 24)
durationBox.Position = UDim2.fromOffset(112, 108)
durationBox.BackgroundColor3 = Color3.fromRGB(45, 52, 64)
durationBox.TextColor3 = Color3.new(1, 1, 1)
durationBox.PlaceholderText = "0.08"
durationBox.Text = tostring(STATE.duration)
durationBox.ClearTextOnFocus = false
durationBox.Font = Enum.Font.Gotham
durationBox.TextSize = 9
durationBox.Parent = panel
Instance.new("UICorner", durationBox).CornerRadius = UDim.new(0, 4)
STATE.durationBox = durationBox

local applyButton = makeButton(
    "APPLY",
    UDim2.fromOffset(62, 24),
    UDim2.fromOffset(184, 108),
    Color3.fromRGB(65, 95, 145)
)

local statsLabel = Instance.new("TextLabel")
statsLabel.Size = UDim2.new(1, -20, 0, 30)
statsLabel.Position = UDim2.fromOffset(10, 138)
statsLabel.BackgroundTransparency = 1
statsLabel.Text = "Shortened tweens: 0 | Award updates: 0"
statsLabel.TextColor3 = Color3.fromRGB(155, 165, 180)
statsLabel.Font = Enum.Font.Code
statsLabel.TextSize = compact and 7 or 8
statsLabel.TextXAlignment = Enum.TextXAlignment.Left
statsLabel.TextYAlignment = Enum.TextYAlignment.Top
statsLabel.TextWrapped = true
statsLabel.Parent = panel
STATE.statsLabel = statsLabel

toggleButton.MouseButton1Click:Connect(function()
    STATE.enabled = not STATE.enabled
    setStatus(STATE.enabled and "Enabled. Waiting for Champions reward tweens." or "Disabled. Original local tween timing restored.")
end)

applyButton.MouseButton1Click:Connect(function()
    local value = tonumber(durationBox.Text)
    if not value or value < 0.03 or value > 1 then
        durationBox.Text = tostring(STATE.duration)
        setStatus("Invalid duration. Enter a value from 0.03 to 1.00 seconds.")
        return
    end

    STATE.duration = value
    setStatus(string.format("Tween duration set to %.2fs.", STATE.duration))
end)

minimizeButton.MouseButton1Click:Connect(function()
    STATE.minimized = not STATE.minimized
    statusLabel.Visible = not STATE.minimized
    toggleButton.Visible = not STATE.minimized
    durationLabel.Visible = not STATE.minimized
    durationBox.Visible = not STATE.minimized
    applyButton.Visible = not STATE.minimized
    statsLabel.Visible = not STATE.minimized
    panel.Size = UDim2.fromOffset(panelWidth, STATE.minimized and 36 or panelHeight)
    minimizeButton.Text = STATE.minimized and "+" or "-"
end)

closeButton.MouseButton1Click:Connect(stop)

-- Drag by the title text, with both mouse and touch.
local dragging = false
local dragStart
local startPosition

header.InputBegan:Connect(function(input)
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

addConnection(UserInputService.InputChanged, function(input)
    if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement
        or input.UserInputType == Enum.UserInputType.Touch) then
        local delta = input.Position - dragStart
        panel.Position = UDim2.new(
            startPosition.X.Scale, startPosition.X.Offset + delta.X,
            startPosition.Y.Scale, startPosition.Y.Offset + delta.Y
        )
    end
end)

installRewardWatcher()
installTweenHook()
refreshUI()

print("[OGAFS QUICK REVEAL] Loaded. Target: PlayerGui.Main.ObtainGranted.Champions")
print("[OGAFS QUICK REVEAL] Visual-only. Reward update intervals are not accelerated by this hook.")
