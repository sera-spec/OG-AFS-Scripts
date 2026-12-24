-- OG AFS version-specific pinned loader v99
-- Loads the immutable V99 anchored overhead E/R/F farm source.

print("[OG AFS Loader v99] starting")

local SCRIPT_URL = "https://raw.githubusercontent.com/sera-spec/OG-AFS-Scripts/1a016f480b8b9f1e7218dba4cd7e68557cdbee98/releases/v99/OG_AFS_Panel_v99.lua"

local ok, source = pcall(function()
    return game:HttpGet(SCRIPT_URL)
end)

if not ok then
    warn("[OG AFS Loader v99] Download failed: " .. tostring(source))
    return
end

if type(source) ~= "string" or #source < 1000 then
    warn("[OG AFS Loader v99] Download returned empty or invalid script data.")
    return
end

print("[OG AFS Loader v99] downloaded source bytes=" .. tostring(#source))

local compiled, compileError = loadstring(source)
if not compiled then
    warn("[OG AFS Loader v99] Compilation failed: " .. tostring(compileError))
    return
end

print("[OG AFS Loader v99] compile succeeded; executing panel")

local ran, runtimeError = pcall(compiled)
if not ran then
    warn("[OG AFS Loader v99] Script runtime error: " .. tostring(runtimeError))
else
    print("[OG AFS Loader v99] script execution returned normally")
end
