-- OG AFS version-specific pinned loader v94
-- Emits explicit download, compile, and execution diagnostics.

print("[OG AFS Loader v94] starting")

local SCRIPT_URL = "https://raw.githubusercontent.com/sera-spec/OG-AFS-Scripts/209bb37a921a8596beec743600677c05b44ae783/releases/v94/OG_AFS_Panel_v94.lua"

local ok, source = pcall(function()
    return game:HttpGet(SCRIPT_URL)
end)

if not ok then
    warn("[OG AFS Loader v94] Download failed: " .. tostring(source))
    return
end

if type(source) ~= "string" or #source < 1000 then
    warn("[OG AFS Loader v94] Download returned empty or invalid script data.")
    return
end

print("[OG AFS Loader v94] downloaded source bytes=" .. tostring(#source))

local compiled, compileError = loadstring(source)
if not compiled then
    warn("[OG AFS Loader v94] Compilation failed: " .. tostring(compileError))
    return
end

print("[OG AFS Loader v94] compile succeeded; executing panel")

local ran, runtimeError = pcall(compiled)
if not ran then
    warn("[OG AFS Loader v94] Script runtime error: " .. tostring(runtimeError))
else
    print("[OG AFS Loader v94] script execution returned normally")
end
