-- OG AFS pinned loader v85
-- Loads the immutable v85 source revision. Use this path to avoid stale executor caches.

local SCRIPT_URL = "https://raw.githubusercontent.com/sera-spec/OG-AFS-Scripts/dfa09a99b404f278ca120cb382c97e6a6ea82834/releases/v85/OG_AFS_Panel_v85.lua"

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
