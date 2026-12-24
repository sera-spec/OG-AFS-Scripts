-- OG AFS version-specific pinned loader v100
-- Loads the immutable V100 overhead E/R/F auto-rejoin source.

print("[OG AFS Loader v100] starting")

local SCRIPT_URL = "https://raw.githubusercontent.com/sera-spec/OG-AFS-Scripts/7cc41bffbd803e34b573701a254ebf3915589eea/releases/v100/OG_AFS_Panel_v100.lua"

local ok, source = pcall(function()
    return game:HttpGet(SCRIPT_URL)
end)

if not ok then
    warn("[OG AFS Loader v100] Download failed: " .. tostring(source))
    return
end

if type(source) ~= "string" or #source < 1000 then
    warn("[OG AFS Loader v100] Download returned empty or invalid script data.")
    return
end

print("[OG AFS Loader v100] downloaded source bytes=" .. tostring(#source))

local compiled, compileError = loadstring(source)
if not compiled then
    warn("[OG AFS Loader v100] Compilation failed: " .. tostring(compileError))
    return
end

print("[OG AFS Loader v100] compile succeeded; executing panel")

local ran, runtimeError = pcall(compiled)
if not ran then
    warn("[OG AFS Loader v100] Script runtime error: " .. tostring(runtimeError))
else
    print("[OG AFS Loader v100] script execution returned normally")
end
