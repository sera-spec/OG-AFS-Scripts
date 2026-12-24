-- OG AFS version-specific pinned loader v78
-- Loads the immutable v78 source revision. Use this path to avoid stale executor caches.

local SCRIPT_URL = "https://raw.githubusercontent.com/sera-spec/OG-AFS-Scripts/613dd23c26a40f8445f0810f23fb9942e45279e6/releases/v78/OG_AFS_Panel_v78.lua"

local ok, source = pcall(function()
    return game:HttpGet(SCRIPT_URL)
end)

if not ok then
    warn("[OG AFS Loader v78] Download failed: " .. tostring(source))
    return
end

if type(source) ~= "string" or #source < 1000 then
    warn("[OG AFS Loader v78] Download returned empty or invalid script data.")
    return
end

local compiled, compileError = loadstring(source)
if not compiled then
    warn("[OG AFS Loader v78] Compilation failed: " .. tostring(compileError))
    return
end

local ran, runtimeError = pcall(compiled)
if not ran then
    warn("[OG AFS Loader v78] Script runtime error: " .. tostring(runtimeError))
end
