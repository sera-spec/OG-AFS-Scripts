-- OG AFS pinned loader v113
-- Uses grounded Humanoid movement for the 200-damage death-reset approach.
-- Does not locally CFrame-teleport the player beside Broli.
-- Includes V112 stable ground-contact verification for Normal-mode Palm X.

print("[OG AFS Loader v113] starting")

local SCRIPT_URL = "https://raw.githubusercontent.com/sera-spec/OG-AFS-Scripts/893fe3adb2cfac8aedde7cf9e4ef425df3da2975/releases/v113/OG_AFS_Panel_v113.lua"

local ok, source = pcall(function()
    return game:HttpGet(SCRIPT_URL)
end)

if not ok then
    warn("[OG AFS Loader v113] Download failed: " .. tostring(source))
    return
end

if type(source) ~= "string" or #source < 1000 then
    warn("[OG AFS Loader v113] Download returned empty or invalid script data.")
    return
end

print("[OG AFS Loader v113] downloaded source bytes=" .. tostring(#source))

local compiled, compileError = loadstring(source)
if not compiled then
    warn("[OG AFS Loader v113] Compilation failed: " .. tostring(compileError))
    return
end

print("[OG AFS Loader v113] compile succeeded; executing panel")

local ran, runtimeError = pcall(compiled)
if not ran then
    warn("[OG AFS Loader v113] Script runtime error: " .. tostring(runtimeError))
else
    print("[OG AFS Loader v113] script execution returned normally")
end
