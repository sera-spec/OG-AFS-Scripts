-- OG AFS version-specific pinned loader v97
-- Loads the immutable V97 diagnostic source and reports each execution stage.

print("[OG AFS Loader v97] starting")

local SCRIPT_URL = "https://raw.githubusercontent.com/sera-spec/OG-AFS-Scripts/9059bc37b7a741ea65d37993a6ffb975ba6dacf8/releases/v97/OG_AFS_Panel_v97.lua"

local ok, source = pcall(function()
    return game:HttpGet(SCRIPT_URL)
end)

if not ok then
    warn("[OG AFS Loader v97] Download failed: " .. tostring(source))
    return
end

if type(source) ~= "string" or #source < 1000 then
    warn("[OG AFS Loader v97] Download returned empty or invalid script data.")
    return
end

print("[OG AFS Loader v97] downloaded source bytes=" .. tostring(#source))

local compiled, compileError = loadstring(source)
if not compiled then
    warn("[OG AFS Loader v97] Compilation failed: " .. tostring(compileError))
    return
end

print("[OG AFS Loader v97] compile succeeded; executing panel")

local ran, runtimeError = pcall(compiled)
if not ran then
    warn("[OG AFS Loader v97] Script runtime error: " .. tostring(runtimeError))
else
    print("[OG AFS Loader v97] script execution returned normally")
end
