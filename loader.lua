-- OG AFS pinned loader v101
-- Loads the immutable V101 200-damage Palm Rotation death-reset source.

print("[OG AFS Loader v101] starting")

local SCRIPT_URL = "https://raw.githubusercontent.com/sera-spec/OG-AFS-Scripts/55f3452184fae59f5eeb890d87fdaf9bca510afc/releases/v101/OG_AFS_Panel_v101.lua"

local ok, source = pcall(function()
    return game:HttpGet(SCRIPT_URL)
end)

if not ok then
    warn("[OG AFS Loader v101] Download failed: " .. tostring(source))
    return
end

if type(source) ~= "string" or #source < 1000 then
    warn("[OG AFS Loader v101] Download returned empty or invalid script data.")
    return
end

print("[OG AFS Loader v101] downloaded source bytes=" .. tostring(#source))

local compiled, compileError = loadstring(source)
if not compiled then
    warn("[OG AFS Loader v101] Compilation failed: " .. tostring(compileError))
    return
end

print("[OG AFS Loader v101] compile succeeded; executing panel")

local ran, runtimeError = pcall(compiled)
if not ran then
    warn("[OG AFS Loader v101] Script runtime error: " .. tostring(runtimeError))
else
    print("[OG AFS Loader v101] script execution returned normally")
end
