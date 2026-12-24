-- OG AFS version-specific pinned loader v83
-- Loads the immutable v83 source revision. Use this path to avoid stale executor caches.

local SCRIPT_URL = "https://raw.githubusercontent.com/sera-spec/OG-AFS-Scripts/36eec842e838541de8ce7dc1ca53f532447f1e43/releases/v83/OG_AFS_Panel_v83.lua"

local ok, source = pcall(function()
    return game:HttpGet(SCRIPT_URL)
end)

if not ok then
    warn("[OG AFS Loader v83] Download failed: " .. tostring(source))
    return
end

if type(source) ~= "string" or #source < 1000 then
    warn("[OG AFS Loader v83] Download returned empty or invalid script data.")
    return
end

local compiled, compileError = loadstring(source)
if not compiled then
    warn("[OG AFS Loader v83] Compilation failed: " .. tostring(compileError))
    return
end

local ran, runtimeError = pcall(compiled)
if not ran then
    warn("[OG AFS Loader v83] Script runtime error: " .. tostring(runtimeError))
end
