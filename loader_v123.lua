-- OG AFS pinned loader v123 Stationary Launch Offset Fix
-- Contains only Kurama, Broly, Fruits, and Logs tabs.
-- Keeps current X/Z; requires 150+ live horizontal studs from Broli.
-- BossSpawn offset is telemetry only, not an artificial 180-stud maximum.
-- Source is pinned to an immutable commit.

print("[OG AFS Loader v123 Stationary Launch Offset Fix] starting")

local SCRIPT_URL = "https://raw.githubusercontent.com/sera-spec/OG-AFS-Scripts/71be544a8ec960d148c0f182cf76d99e71c47697/releases/v123/OG_AFS_Panel_v123.lua"

local ok, source = pcall(function()
    return game:HttpGet(SCRIPT_URL)
end)

if not ok then
    warn("[OG AFS Loader v123 Stationary Launch Offset Fix] Download failed: " .. tostring(source))
    return
end

if type(source) ~= "string" or #source < 1000 then
    warn("[OG AFS Loader v123 Stationary Launch Offset Fix] Download returned empty or invalid script data.")
    return
end

print("[OG AFS Loader v123 Stationary Launch Offset Fix] downloaded source bytes=" .. tostring(#source))

local compiled, compileError = loadstring(source)
if not compiled then
    warn("[OG AFS Loader v123 Stationary Launch Offset Fix] Compilation failed: " .. tostring(compileError))
    return
end

print("[OG AFS Loader v123 Stationary Launch Offset Fix] compile succeeded; executing panel")

local ran, runtimeError = pcall(compiled)
if not ran then
    warn("[OG AFS Loader v123 Stationary Launch Offset Fix] Script runtime error: " .. tostring(runtimeError))
else
    print("[OG AFS Loader v123 Stationary Launch Offset Fix] script execution returned normally")
end
