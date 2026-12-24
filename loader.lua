-- OG AFS pinned loader v107
-- Loads immutable V107 source with live-Broli clearance-ring selection and bounded repositioning.

print("[OG AFS Loader v107] starting")

local SCRIPT_URL = "https://raw.githubusercontent.com/sera-spec/OG-AFS-Scripts/62e5a2a9b3c764c668c66cd3fb8d94a0eb33da68/releases/v107/OG_AFS_Panel_v107.lua"

local ok, source = pcall(function()
    return game:HttpGet(SCRIPT_URL)
end)

if not ok then
    warn("[OG AFS Loader v107] Download failed: " .. tostring(source))
    return
end

if type(source) ~= "string" or #source < 1000 then
    warn("[OG AFS Loader v107] Download returned empty or invalid script data.")
    return
end

print("[OG AFS Loader v107] downloaded source bytes=" .. tostring(#source))

local compiled, compileError = loadstring(source)
if not compiled then
    warn("[OG AFS Loader v107] Compilation failed: " .. tostring(compileError))
    return
end

print("[OG AFS Loader v107] compile succeeded; executing panel")

local ran, runtimeError = pcall(compiled)
if not ran then
    warn("[OG AFS Loader v107] Script runtime error: " .. tostring(runtimeError))
else
    print("[OG AFS Loader v107] script execution returned normally")
end
