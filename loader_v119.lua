-- OG AFS pinned loader v119 Skill-Anchor Hold
-- Contains only Kurama, Broly, Fruits, and Logs tabs.
-- Broly Damage Reset rotates overhead E/R/F/T until 200 confirmed damage.
-- Temporary game-side character anchoring during skill casts is tolerated.
-- Source is pinned to an immutable commit.

print("[OG AFS Loader v119 Skill-Anchor Hold] starting")

local SCRIPT_URL = "https://raw.githubusercontent.com/sera-spec/OG-AFS-Scripts/df8f97590bb1771aa8f88022a1d394f3c7c40b64/releases/v119/OG_AFS_Panel_v119.lua"

local ok, source = pcall(function()
    return game:HttpGet(SCRIPT_URL)
end)

if not ok then
    warn("[OG AFS Loader v119 Skill-Anchor Hold] Download failed: " .. tostring(source))
    return
end

if type(source) ~= "string" or #source < 1000 then
    warn("[OG AFS Loader v119 Skill-Anchor Hold] Download returned empty or invalid script data.")
    return
end

print("[OG AFS Loader v119 Skill-Anchor Hold] downloaded source bytes=" .. tostring(#source))

local compiled, compileError = loadstring(source)
if not compiled then
    warn("[OG AFS Loader v119 Skill-Anchor Hold] Compilation failed: " .. tostring(compileError))
    return
end

print("[OG AFS Loader v119 Skill-Anchor Hold] compile succeeded; executing panel")

local ran, runtimeError = pcall(compiled)
if not ran then
    warn("[OG AFS Loader v119 Skill-Anchor Hold] Script runtime error: " .. tostring(runtimeError))
else
    print("[OG AFS Loader v119 Skill-Anchor Hold] script execution returned normally")
end
