-- OG AFS pinned loader v103
-- Loads the immutable V103 collision-safe overhead lift, Palm melee, and Broli camera-aim source.

print("[OG AFS Loader v103] starting")

local SCRIPT_URL = "https://raw.githubusercontent.com/sera-spec/OG-AFS-Scripts/a39385e27db3d31bd3e8533f85163d28a24d4c67/releases/v103/OG_AFS_Panel_v103.lua"

local ok, source = pcall(function()
    return game:HttpGet(SCRIPT_URL)
end)

if not ok then
    warn("[OG AFS Loader v103] Download failed: " .. tostring(source))
    return
end

if type(source) ~= "string" or #source < 1000 then
    warn("[OG AFS Loader v103] Download returned empty or invalid script data.")
    return
end

print("[OG AFS Loader v103] downloaded source bytes=" .. tostring(#source))

local compiled, compileError = loadstring(source)
if not compiled then
    warn("[OG AFS Loader v103] Compilation failed: " .. tostring(compileError))
    return
end

print("[OG AFS Loader v103] compile succeeded; executing panel")

local ran, runtimeError = pcall(compiled)
if not ran then
    warn("[OG AFS Loader v103] Script runtime error: " .. tostring(runtimeError))
else
    print("[OG AFS Loader v103] script execution returned normally")
end
