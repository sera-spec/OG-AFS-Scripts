-- OG AFS pinned loader v108
-- Loads immutable V108 source with lifecycle guards, reset recovery, and performance fixes.

print("[OG AFS Loader v108] starting")

local SCRIPT_URL = "https://raw.githubusercontent.com/sera-spec/OG-AFS-Scripts/29fc705bdff85d03ebaebf2e40ba1664c8216fc0/releases/v108/OG_AFS_Panel_v108.lua"

local ok, source = pcall(function()
    return game:HttpGet(SCRIPT_URL)
end)

if not ok then
    warn("[OG AFS Loader v108] Download failed: " .. tostring(source))
    return
end

if type(source) ~= "string" or #source < 1000 then
    warn("[OG AFS Loader v108] Download returned empty or invalid script data.")
    return
end

print("[OG AFS Loader v108] downloaded source bytes=" .. tostring(#source))

local compiled, compileError = loadstring(source)
if not compiled then
    warn("[OG AFS Loader v108] Compilation failed: " .. tostring(compileError))
    return
end

print("[OG AFS Loader v108] compile succeeded; executing panel")

local ran, runtimeError = pcall(compiled)
if not ran then
    warn("[OG AFS Loader v108] Script runtime error: " .. tostring(runtimeError))
else
    print("[OG AFS Loader v108] script execution returned normally")
end
