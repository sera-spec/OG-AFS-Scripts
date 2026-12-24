-- OG AFS version-specific pinned loader v93
-- Emits explicit download, compile, and execution diagnostics.

print("[OG AFS Loader v93] starting")

local SCRIPT_URL = "https://raw.githubusercontent.com/sera-spec/OG-AFS-Scripts/f87ddf8af36ecfa95556bf9de9ffc27a10854189/releases/v93/OG_AFS_Panel_v93.lua"

local ok, source = pcall(function()
    return game:HttpGet(SCRIPT_URL)
end)

if not ok then
    warn("[OG AFS Loader v93] Download failed: " .. tostring(source))
    return
end

if type(source) ~= "string" or #source < 1000 then
    warn("[OG AFS Loader v93] Download returned empty or invalid script data.")
    return
end

print("[OG AFS Loader v93] downloaded source bytes=" .. tostring(#source))

local compiled, compileError = loadstring(source)
if not compiled then
    warn("[OG AFS Loader v93] Compilation failed: " .. tostring(compileError))
    return
end

print("[OG AFS Loader v93] compile succeeded; executing panel")

local ran, runtimeError = pcall(compiled)
if not ran then
    warn("[OG AFS Loader v93] Script runtime error: " .. tostring(runtimeError))
else
    print("[OG AFS Loader v93] script execution returned normally")
end
