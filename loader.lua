-- OG AFS pinned loader v118 Safe-Distance
-- Contains only Kurama, Broly, Fruits, and Logs tabs.
-- Broly Damage Reset uses overhead E/R/F only until 200 confirmed damage.
-- Source is pinned to an immutable commit.

print("[OG AFS Loader v118 Safe-Distance] starting")

local SCRIPT_URL = "https://raw.githubusercontent.com/sera-spec/OG-AFS-Scripts/cad8d0e70a9798e753fcc2b21a76c8f09279058b/releases/v118/OG_AFS_Panel_v118.lua"

local ok, source = pcall(function()
    return game:HttpGet(SCRIPT_URL)
end)

if not ok then
    warn("[OG AFS Loader v118 Safe-Distance] Download failed: " .. tostring(source))
    return
end

if type(source) ~= "string" or #source < 1000 then
    warn("[OG AFS Loader v118 Safe-Distance] Download returned empty or invalid script data.")
    return
end

print("[OG AFS Loader v118 Safe-Distance] downloaded source bytes=" .. tostring(#source))

local compiled, compileError = loadstring(source)
if not compiled then
    warn("[OG AFS Loader v118 Safe-Distance] Compilation failed: " .. tostring(compileError))
    return
end

print("[OG AFS Loader v118 Safe-Distance] compile succeeded; executing panel")

local ran, runtimeError = pcall(compiled)
if not ran then
    warn("[OG AFS Loader v118 Safe-Distance] Script runtime error: " .. tostring(runtimeError))
else
    print("[OG AFS Loader v118 Safe-Distance] script execution returned normally")
end
