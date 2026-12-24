-- OG AFS version-specific pinned loader v75
-- Loads the immutable v75 source revision. Use this path to avoid stale generic-loader caches.

local SCRIPT_URL = "https://raw.githubusercontent.com/sera-spec/OG-AFS-Scripts/9765d3d0b58cd4a3fff7608b87ef8c309a0640c6/releases/v75/OG_AFS_Panel_v75.lua"

local ok, source = pcall(function()
    return game:HttpGet(SCRIPT_URL)
end)

if not ok then
    warn("[OG AFS Loader v75] Download failed: " .. tostring(source))
    return
end

if type(source) ~= "string" or #source < 1000 then
    warn("[OG AFS Loader v75] Download returned empty or invalid script data.")
    return
end

local compiled, compileError = loadstring(source)
if not compiled then
    warn("[OG AFS Loader v75] Compilation failed: " .. tostring(compileError))
    return
end

local ran, runtimeError = pcall(compiled)
if not ran then
    warn("[OG AFS Loader v75] Script runtime error: " .. tostring(runtimeError))
end
