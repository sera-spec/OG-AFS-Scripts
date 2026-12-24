-- OG AFS pinned loader v106
-- Loads the immutable V106 source with the corrected outer-side launch offset limit.

print("[OG AFS Loader v106] starting")

local SCRIPT_URL = "https://raw.githubusercontent.com/sera-spec/OG-AFS-Scripts/63610337a9c35ce120347f60dbb10eeb9e74e3b1/releases/v106/OG_AFS_Panel_v106.lua"

local ok, source = pcall(function()
    return game:HttpGet(SCRIPT_URL)
end)

if not ok then
    warn("[OG AFS Loader v106] Download failed: " .. tostring(source))
    return
end

if type(source) ~= "string" or #source < 1000 then
    warn("[OG AFS Loader v106] Download returned empty or invalid script data.")
    return
end

print("[OG AFS Loader v106] downloaded source bytes=" .. tostring(#source))

local compiled, compileError = loadstring(source)
if not compiled then
    warn("[OG AFS Loader v106] Compilation failed: " .. tostring(compileError))
    return
end

print("[OG AFS Loader v106] compile succeeded; executing panel")

local ran, runtimeError = pcall(compiled)
if not ran then
    warn("[OG AFS Loader v106] Script runtime error: " .. tostring(runtimeError))
else
    print("[OG AFS Loader v106] script execution returned normally")
end
