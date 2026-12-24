-- OG AFS pinned loader v120 Palm Damage Reset
-- Contains only Kurama, Broly, Fruits, and Logs tabs.
-- Broly Damage Reset rotates overhead E/R/F/T and uses Palm Rotation X whenever cooldown is ready.
-- Source is pinned to an immutable commit.

print("[OG AFS Loader v120 Palm Damage Reset] starting")

local SCRIPT_URL = "https://raw.githubusercontent.com/sera-spec/OG-AFS-Scripts/3ff37d5d6e01dabf381a98b4e4f5a1ea537c9de7/releases/v120/OG_AFS_Panel_v120.lua"

local ok, source = pcall(function()
    return game:HttpGet(SCRIPT_URL)
end)

if not ok then
    warn("[OG AFS Loader v120 Palm Damage Reset] Download failed: " .. tostring(source))
    return
end

if type(source) ~= "string" or #source < 1000 then
    warn("[OG AFS Loader v120 Palm Damage Reset] Download returned empty or invalid script data.")
    return
end

print("[OG AFS Loader v120 Palm Damage Reset] downloaded source bytes=" .. tostring(#source))

local compiled, compileError = loadstring(source)
if not compiled then
    warn("[OG AFS Loader v120 Palm Damage Reset] Compilation failed: " .. tostring(compileError))
    return
end

print("[OG AFS Loader v120 Palm Damage Reset] compile succeeded; executing panel")

local ran, runtimeError = pcall(compiled)
if not ran then
    warn("[OG AFS Loader v120 Palm Damage Reset] Script runtime error: " .. tostring(runtimeError))
else
    print("[OG AFS Loader v120 Palm Damage Reset] script execution returned normally")
end
