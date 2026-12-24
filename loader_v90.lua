-- OG AFS version-specific pinned loader v90
-- Emits explicit stage diagnostics so download, compile, and execution failures are visible.

print("[OG AFS Loader v90] starting")

local SCRIPT_URL = "https://raw.githubusercontent.com/sera-spec/OG-AFS-Scripts/b77cfcd1b95d2d3f1261d8c4f40449dc405fba45/releases/v90/OG_AFS_Panel_v90.lua"

local ok, source = pcall(function()
    return game:HttpGet(SCRIPT_URL)
end)

if not ok then
    warn("[OG AFS Loader v90] Download failed: " .. tostring(source))
    return
end

if type(source) ~= "string" or #source < 1000 then
    warn("[OG AFS Loader v90] Download returned empty or invalid script data.")
    return
end

print("[OG AFS Loader v90] downloaded source bytes=" .. tostring(#source))

local compiled, compileError = loadstring(source)
if not compiled then
    warn("[OG AFS Loader v90] Compilation failed: " .. tostring(compileError))
    return
end

print("[OG AFS Loader v90] compile succeeded; executing panel")

local ran, runtimeError = pcall(compiled)
if not ran then
    warn("[OG AFS Loader v90] Script runtime error: " .. tostring(runtimeError))
else
    print("[OG AFS Loader v90] script execution returned normally")
end
