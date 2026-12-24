-- OG AFS pinned loader v102
-- Loads the immutable V102 Palm melee approach and Broli camera-aim source.

print("[OG AFS Loader v102] starting")

local SCRIPT_URL = "https://raw.githubusercontent.com/sera-spec/OG-AFS-Scripts/2d67a7bd4800e108d4c8607f80fae4ae56ed1bce/releases/v102/OG_AFS_Panel_v102.lua"

local ok, source = pcall(function()
    return game:HttpGet(SCRIPT_URL)
end)

if not ok then
    warn("[OG AFS Loader v102] Download failed: " .. tostring(source))
    return
end

if type(source) ~= "string" or #source < 1000 then
    warn("[OG AFS Loader v102] Download returned empty or invalid script data.")
    return
end

print("[OG AFS Loader v102] downloaded source bytes=" .. tostring(#source))

local compiled, compileError = loadstring(source)
if not compiled then
    warn("[OG AFS Loader v102] Compilation failed: " .. tostring(compileError))
    return
end

print("[OG AFS Loader v102] compile succeeded; executing panel")

local ran, runtimeError = pcall(compiled)
if not ran then
    warn("[OG AFS Loader v102] Script runtime error: " .. tostring(runtimeError))
else
    print("[OG AFS Loader v102] script execution returned normally")
end
