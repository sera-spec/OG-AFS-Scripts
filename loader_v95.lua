-- OG AFS version-specific pinned loader v95
-- Emits explicit download, compile, and execution diagnostics.

print("[OG AFS Loader v95] starting")

local SCRIPT_URL = "https://raw.githubusercontent.com/sera-spec/OG-AFS-Scripts/97816870338b848ec74c0ec89f260a890be6b27b/releases/v95/OG_AFS_Panel_v95.lua"

local ok, source = pcall(function()
    return game:HttpGet(SCRIPT_URL)
end)

if not ok then
    warn("[OG AFS Loader v95] Download failed: " .. tostring(source))
    return
end

if type(source) ~= "string" or #source < 1000 then
    warn("[OG AFS Loader v95] Download returned empty or invalid script data.")
    return
end

print("[OG AFS Loader v95] downloaded source bytes=" .. tostring(#source))

local compiled, compileError = loadstring(source)
if not compiled then
    warn("[OG AFS Loader v95] Compilation failed: " .. tostring(compileError))
    return
end

print("[OG AFS Loader v95] compile succeeded; executing panel")

local ran, runtimeError = pcall(compiled)
if not ran then
    warn("[OG AFS Loader v95] Script runtime error: " .. tostring(runtimeError))
else
    print("[OG AFS Loader v95] script execution returned normally")
end
