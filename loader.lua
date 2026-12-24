-- OG AFS pinned loader v121 Palm Opener Fix
-- Contains only Kurama, Broly, Fruits, and Logs tabs.
-- Damage Reset runs one overhead E/R/F/T cycle before first Palm X.
-- Palm retries retarget moving Broli and back off after missed approaches.
-- Source is pinned to an immutable commit.

print("[OG AFS Loader v121 Palm Opener Fix] starting")

local SCRIPT_URL = "https://raw.githubusercontent.com/sera-spec/OG-AFS-Scripts/9d3e1124040aec9e7f0edfdf89a2871b7ae7ee34/releases/v121/OG_AFS_Panel_v121.lua"

local ok, source = pcall(function()
    return game:HttpGet(SCRIPT_URL)
end)

if not ok then
    warn("[OG AFS Loader v121 Palm Opener Fix] Download failed: " .. tostring(source))
    return
end

if type(source) ~= "string" or #source < 1000 then
    warn("[OG AFS Loader v121 Palm Opener Fix] Download returned empty or invalid script data.")
    return
end

print("[OG AFS Loader v121 Palm Opener Fix] downloaded source bytes=" .. tostring(#source))

local compiled, compileError = loadstring(source)
if not compiled then
    warn("[OG AFS Loader v121 Palm Opener Fix] Compilation failed: " .. tostring(compileError))
    return
end

print("[OG AFS Loader v121 Palm Opener Fix] compile succeeded; executing panel")

local ran, runtimeError = pcall(compiled)
if not ran then
    warn("[OG AFS Loader v121 Palm Opener Fix] Script runtime error: " .. tostring(runtimeError))
else
    print("[OG AFS Loader v121 Palm Opener Fix] script execution returned normally")
end
