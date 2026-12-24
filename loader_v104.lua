-- OG AFS pinned loader v104
-- Loads the immutable V104 source with corrected panel version labeling.

print("[OG AFS Loader v104] starting")

local SCRIPT_URL = "https://raw.githubusercontent.com/sera-spec/OG-AFS-Scripts/3a9840a744c4f07fb84f99beb933470f8d1b84b9/releases/v104/OG_AFS_Panel_v104.lua"

local ok, source = pcall(function()
    return game:HttpGet(SCRIPT_URL)
end)

if not ok then
    warn("[OG AFS Loader v104] Download failed: " .. tostring(source))
    return
end

if type(source) ~= "string" or #source < 1000 then
    warn("[OG AFS Loader v104] Download returned empty or invalid script data.")
    return
end

print("[OG AFS Loader v104] downloaded source bytes=" .. tostring(#source))

local compiled, compileError = loadstring(source)
if not compiled then
    warn("[OG AFS Loader v104] Compilation failed: " .. tostring(compileError))
    return
end

print("[OG AFS Loader v104] compile succeeded; executing panel")

local ran, runtimeError = pcall(compiled)
if not ran then
    warn("[OG AFS Loader v104] Script runtime error: " .. tostring(runtimeError))
else
    print("[OG AFS Loader v104] script execution returned normally")
end
