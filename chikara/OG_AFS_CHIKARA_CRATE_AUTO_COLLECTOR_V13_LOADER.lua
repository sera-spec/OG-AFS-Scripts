-- OG AFS CHIKARA CRATE AUTO COLLECTOR V13 DIAGNOSTIC LOADER
-- This loader reports HTTP, compilation, and startup failures on-screen.

local SCRIPT_URL = "https://raw.githubusercontent.com/sera-spec/OG-AFS-Scripts/main/chikara/OG_AFS_CHIKARA_CRATE_AUTO_COLLECTOR_V13.lua"

local Players = game:GetService("Players")
local function report(message, isError)
    local prefix = isError and "[CHIKARA LOADER ERROR] " or "[CHIKARA LOADER] "
    pcall(function() print(prefix .. tostring(message)) end)
    pcall(function() warn(prefix .. tostring(message)) end)

    -- Keep an on-screen diagnostic available even when the main panel fails.
    pcall(function()
        local player = Players.LocalPlayer
        local playerGui = player and player:FindFirstChildOfClass("PlayerGui")
        if not playerGui then return end

        local oldGui = playerGui:FindFirstChild("ChikaraLoaderDiagnostic")
        if oldGui then oldGui:Destroy() end

        local screen = Instance.new("ScreenGui")
        screen.Name = "ChikaraLoaderDiagnostic"
        screen.ResetOnSpawn = false
        screen.DisplayOrder = 1000000
        screen.Parent = playerGui

        local label = Instance.new("TextLabel")
        label.Name = "Message"
        label.AnchorPoint = Vector2.new(0.5, 0)
        label.Position = UDim2.new(0.5, 0, 0, 18)
        label.Size = UDim2.new(0.92, 0, 0, 78)
        label.BackgroundColor3 = isError and Color3.fromRGB(105, 35, 35) or Color3.fromRGB(30, 75, 55)
        label.BackgroundTransparency = 0.08
        label.BorderSizePixel = 0
        label.TextColor3 = Color3.new(1, 1, 1)
        label.Font = Enum.Font.Code
        label.TextSize = 13
        label.TextWrapped = true
        label.Text = prefix .. tostring(message)
        label.Parent = screen
        Instance.new("UICorner", label).CornerRadius = UDim.new(0, 7)
    end)
end

local function getHttpSource()
    -- First try the common Roblox executor HttpGet method.
    local ok, body = pcall(function()
        return game:HttpGet(SCRIPT_URL)
    end)
    if ok and type(body) == "string" and #body > 1000 then
        return body, "game:HttpGet"
    end

    local firstError = ok and ("HttpGet returned an unexpected/empty response (" .. tostring(#(body or "")) .. " bytes)") or tostring(body)

    -- Fallbacks used by several executors.
    local requestFunction
    if type(request) == "function" then
        requestFunction = request
    elseif type(http_request) == "function" then
        requestFunction = http_request
    elseif type(syn) == "table" and type(syn.request) == "function" then
        requestFunction = syn.request
    elseif type(http) == "table" and type(http.request) == "function" then
        requestFunction = http.request
    end

    if requestFunction then
        local requestOK, response = pcall(function()
            return requestFunction({
                Url = SCRIPT_URL,
                Method = "GET",
                Headers = {["Cache-Control"] = "no-cache"}
            })
        end)

        if requestOK and type(response) == "table" then
            local status = tonumber(response.StatusCode or response.Status or response.status_code)
            local responseBody = response.Body or response.body
            if type(responseBody) == "string" and #responseBody > 1000
                and (not status or (status >= 200 and status < 300)) then
                return responseBody, "executor request API"
            end
            firstError = firstError .. " | request status=" .. tostring(status)
                .. " bodyBytes=" .. tostring(type(responseBody) == "string" and #responseBody or 0)
        elseif not requestOK then
            firstError = firstError .. " | request error=" .. tostring(response)
        end
    end

    return nil, firstError
end

report("Starting V13 loader...")

local source, httpMethodOrError = getHttpSource()
if not source then
    report("DOWNLOAD FAILED. " .. tostring(httpMethodOrError)
        .. ". Check executor HTTP support, then retry.", true)
    return
end
if not source:find("OG AFS CHIKARA CRATE AUTO COLLECTOR V13", 1, true) then
    report("DOWNLOAD FAILED. The response does not look like the V13 Lua source. First 120 chars: " .. tostring(source:sub(1, 120)), true)
    return
end
report("Downloaded V13 (" .. tostring(#source) .. " bytes) using " .. tostring(httpMethodOrError) .. ".")

if type(loadstring) ~= "function" then
    report("COMPILE FAILED. Executor does not expose loadstring.", true)
    return
end

local compileOK, compiledOrError, compileError = pcall(function()
    return loadstring(source)
end)
if not compileOK then
    report("COMPILE FAILED: loadstring threw an error: " .. tostring(compiledOrError), true)
    return
end
if type(compiledOrError) ~= "function" then
    report("COMPILE FAILED: " .. tostring(compileError or compiledOrError or "loadstring returned no function and no error text"), true)
    return
end
report("Compilation passed. Starting panel...")

local runOK, runError = xpcall(compiledOrError, function(err)
    local message = tostring(err)
    pcall(function()
        if debug and type(debug.traceback) == "function" then
            message = debug.traceback(message, 2)
        end
    end)
    return message
end)

if not runOK then
    report("STARTUP FAILED: " .. tostring(runError), true)
    return
end

report("V13 script started. Check for the OG AFS CHIKARA COLLECTOR panel.")
