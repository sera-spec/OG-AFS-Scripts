-- OG AFS pinned loader v111
-- Freezes Broli locally as soon as the live boss is grounded, before player lift.
-- Normal mode descends to ground before Palm Rotation X, verifies player ground contact,
-- waits 0.3 seconds after X, then returns to the overhead E/R/F hold.

print("[OG AFS Loader v111] starting")

local SCRIPT_URL = "https://raw.githubusercontent.com/sera-spec/OG-AFS-Scripts/fcfdda143e81979ce5e9e03e283a7cc620f7997e/releases/v111/OG_AFS_Panel_v111.lua"

local ok, source = pcall(function()
    return game:HttpGet(SCRIPT_URL)
end)

if not ok then
    warn("[OG AFS Loader v111] Download failed: " .. tostring(source))
    return
end

if type(source) ~= "string" or #source < 1000 then
    warn("[OG AFS Loader v111] Download returned empty or invalid script data.")
    return
end

print("[OG AFS Loader v111] downloaded source bytes=" .. tostring(#source))

local compiled, compileError = loadstring(source)
if not compiled then
    warn("[OG AFS Loader v111] Compilation failed: " .. tostring(compileError))
    return
end

print("[OG AFS Loader v111] compile succeeded; executing panel")

local ran, runtimeError = pcall(compiled)
if not ran then
    warn("[OG AFS Loader v111] Script runtime error: " .. tostring(runtimeError))
else
    print("[OG AFS Loader v111] script execution returned normally")
end
