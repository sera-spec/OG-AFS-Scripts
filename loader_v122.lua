-- OG AFS pinned loader v122 Stationary Launch
-- Contains only Kurama, Broly, Fruits, and Logs tabs.
-- Broly lift starts from the current position with at least 150 studs of live horizontal clearance.
-- No horizontal Humanoid:MoveTo or moving clearance-target chase is used for lift positioning.
-- Source is pinned to an immutable commit.

print("[OG AFS Loader v122 Stationary Launch] starting")

local SCRIPT_URL = "https://raw.githubusercontent.com/sera-spec/OG-AFS-Scripts/00efff3ea428b514cc8ce2e41a1aac7c57699484/releases/v122/OG_AFS_Panel_v122.lua"

local ok, source = pcall(function()
    return game:HttpGet(SCRIPT_URL)
end)

if not ok then
    warn("[OG AFS Loader v122 Stationary Launch] Download failed: " .. tostring(source))
    return
end

if type(source) ~= "string" or #source < 1000 then
    warn("[OG AFS Loader v122 Stationary Launch] Download returned empty or invalid script data.")
    return
end

print("[OG AFS Loader v122 Stationary Launch] downloaded source bytes=" .. tostring(#source))

local compiled, compileError = loadstring(source)
if not compiled then
    warn("[OG AFS Loader v122 Stationary Launch] Compilation failed: " .. tostring(compileError))
    return
end

print("[OG AFS Loader v122 Stationary Launch] compile succeeded; executing panel")

local ran, runtimeError = pcall(compiled)
if not ran then
    warn("[OG AFS Loader v122 Stationary Launch] Script runtime error: " .. tostring(runtimeError))
else
    print("[OG AFS Loader v122 Stationary Launch] script execution returned normally")
end
