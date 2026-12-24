-- OG AFS pinned loader v109
-- Adds selectable Broly modes: 200-damage death reset or normal E/R/F without Palm Rotation X.

print("[OG AFS Loader v109] starting")

local SCRIPT_URL = "https://raw.githubusercontent.com/sera-spec/OG-AFS-Scripts/1e2b5560c73625e8103a784031a96cbc6c07f484/releases/v109/OG_AFS_Panel_v109.lua"

local ok, source = pcall(function()
    return game:HttpGet(SCRIPT_URL)
end)

if not ok then
    warn("[OG AFS Loader v109] Download failed: " .. tostring(source))
    return
end

if type(source) ~= "string" or #source < 1000 then
    warn("[OG AFS Loader v109] Download returned empty or invalid script data.")
    return
end

print("[OG AFS Loader v109] downloaded source bytes=" .. tostring(#source))

local compiled, compileError = loadstring(source)
if not compiled then
    warn("[OG AFS Loader v109] Compilation failed: " .. tostring(compileError))
    return
end

print("[OG AFS Loader v109] compile succeeded; executing panel")

local ran, runtimeError = pcall(compiled)
if not ran then
    warn("[OG AFS Loader v109] Script runtime error: " .. tostring(runtimeError))
else
    print("[OG AFS Loader v109] script execution returned normally")
end
