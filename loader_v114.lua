-- OG AFS pinned loader v114
-- Uses raycast-measured stable Broli ground contact instead of trusting NPC FloorMaterial.
-- Adapts the launch offset to live Broli's distance from BossSpawn, capped at 420 studs.
-- Retains the grounded Humanoid death-reset approach and V112 Normal-mode Palm ground checks.

print("[OG AFS Loader v114] starting")

local SCRIPT_URL = "https://raw.githubusercontent.com/sera-spec/OG-AFS-Scripts/57e81b5ac54aad70f0c9f0f78d4b21d3130459cd/releases/v114/OG_AFS_Panel_v114.lua"

local ok, source = pcall(function()
    return game:HttpGet(SCRIPT_URL)
end)

if not ok then
    warn("[OG AFS Loader v114] Download failed: " .. tostring(source))
    return
end

if type(source) ~= "string" or #source < 1000 then
    warn("[OG AFS Loader v114] Download returned empty or invalid script data.")
    return
end

print("[OG AFS Loader v114] downloaded source bytes=" .. tostring(#source))

local compiled, compileError = loadstring(source)
if not compiled then
    warn("[OG AFS Loader v114] Compilation failed: " .. tostring(compileError))
    return
end

print("[OG AFS Loader v114] compile succeeded; executing panel")

local ran, runtimeError = pcall(compiled)
if not ran then
    warn("[OG AFS Loader v114] Script runtime error: " .. tostring(runtimeError))
else
    print("[OG AFS Loader v114] script execution returned normally")
end
