-- OG AFS pinned loader v105
-- Loads the immutable V105 outer-side launch, stabilized lift, Palm melee, and camera-aim source.

print("[OG AFS Loader v105] starting")

local SCRIPT_URL = "https://raw.githubusercontent.com/sera-spec/OG-AFS-Scripts/43e89de5e21b292e21cf7fa4e1213ddc5afb01e4/releases/v105/OG_AFS_Panel_v105.lua"

local ok, source = pcall(function()
    return game:HttpGet(SCRIPT_URL)
end)

if not ok then
    warn("[OG AFS Loader v105] Download failed: " .. tostring(source))
    return
end

if type(source) ~= "string" or #source < 1000 then
    warn("[OG AFS Loader v105] Download returned empty or invalid script data.")
    return
end

print("[OG AFS Loader v105] downloaded source bytes=" .. tostring(#source))

local compiled, compileError = loadstring(source)
if not compiled then
    warn("[OG AFS Loader v105] Compilation failed: " .. tostring(compileError))
    return
end

print("[OG AFS Loader v105] compile succeeded; executing panel")

local ran, runtimeError = pcall(compiled)
if not ran then
    warn("[OG AFS Loader v105] Script runtime error: " .. tostring(runtimeError))
else
    print("[OG AFS Loader v105] script execution returned normally")
end
