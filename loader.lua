-- OG AFS pinned loader v110
-- Applies a reversible client-side Broli movement freeze in both farm modes.
-- Normal mode uses Palm Rotation X from 10 studs above Broli, then returns after 0.3 seconds.

print("[OG AFS Loader v110] starting")

local SCRIPT_URL = "https://raw.githubusercontent.com/sera-spec/OG-AFS-Scripts/64e3abebccf3f2a81bf7602b0a9a22a9c37f0e7e/releases/v110/OG_AFS_Panel_v110.lua"

local ok, source = pcall(function()
    return game:HttpGet(SCRIPT_URL)
end)

if not ok then
    warn("[OG AFS Loader v110] Download failed: " .. tostring(source))
    return
end

if type(source) ~= "string" or #source < 1000 then
    warn("[OG AFS Loader v110] Download returned empty or invalid script data.")
    return
end

print("[OG AFS Loader v110] downloaded source bytes=" .. tostring(#source))

local compiled, compileError = loadstring(source)
if not compiled then
    warn("[OG AFS Loader v110] Compilation failed: " .. tostring(compileError))
    return
end

print("[OG AFS Loader v110] compile succeeded; executing panel")

local ran, runtimeError = pcall(compiled)
if not ran then
    warn("[OG AFS Loader v110] Script runtime error: " .. tostring(runtimeError))
else
    print("[OG AFS Loader v110] script execution returned normally")
end
