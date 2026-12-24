-- OG AFS version-specific pinned loader v92
-- Emits explicit download, compile, and execution diagnostics.

print("[OG AFS Loader v92] starting")

local SCRIPT_URL = "https://raw.githubusercontent.com/sera-spec/OG-AFS-Scripts/b7b1beeba0e128b9ac31f99ec862ea906f294e27/releases/v92/OG_AFS_Panel_v92.lua"

local ok, source = pcall(function()
    return game:HttpGet(SCRIPT_URL)
end)

if not ok then
    warn("[OG AFS Loader v92] Download failed: " .. tostring(source))
    return
end

if type(source) ~= "string" or #source < 1000 then
    warn("[OG AFS Loader v92] Download returned empty or invalid script data.")
    return
end

print("[OG AFS Loader v92] downloaded source bytes=" .. tostring(#source))

local compiled, compileError = loadstring(source)
if not compiled then
    warn("[OG AFS Loader v92] Compilation failed: " .. tostring(compileError))
    return
end

print("[OG AFS Loader v92] compile succeeded; executing panel")

local ran, runtimeError = pcall(compiled)
if not ran then
    warn("[OG AFS Loader v92] Script runtime error: " .. tostring(runtimeError))
else
    print("[OG AFS Loader v92] script execution returned normally")
end
