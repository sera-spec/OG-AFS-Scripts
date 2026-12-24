-- OG AFS pinned loader v54
-- Loads the exact v54 source revision recorded below.

local SCRIPT_URL = "https://raw.githubusercontent.com/sera-spec/OG-AFS-Scripts/778954927ebfe772366c2d8c9b65c439029f61dc/releases/v54/OG_AFS_Panel_v54.lua"

local ok, source = pcall(function()
    return game:HttpGet(SCRIPT_URL)
end)

if not ok then
    warn("[OG AFS Loader] Download failed: " .. tostring(source))
    return
end

if type(source) ~= "string" or #source < 1000 then
    warn("[OG AFS Loader] Download returned empty or invalid script data.")
    return
end

local compiled, compileError = loadstring(source)
if not compiled then
    warn("[OG AFS Loader] Compilation failed: " .. tostring(compileError))
    return
end

local ran, runtimeError = pcall(compiled)
if not ran then
    warn("[OG AFS Loader] Script runtime error: " .. tostring(runtimeError))
end
