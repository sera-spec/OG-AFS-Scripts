-- OG AFS pinned loader v55
-- Loads the exact v55 source revision recorded below.

local SCRIPT_URL = "https://raw.githubusercontent.com/sera-spec/OG-AFS-Scripts/48e15bbdd511f8700a4168e3ec3409341bbaf987/releases/v55/OG_AFS_Panel_v55.lua"

local ok, source = pcall(function()
    return game:HttpGet(SCRIPT_URL)
end)

if not ok then
    warn("[OG AFS Loader] Download failed: " .. tostring(source))
    return
end

if type(source) ~= "string" or #source < 1000 then
    warn("[OG AFS Loader] Download returned empty or invalid script data.")
    return
end

local compiled, compileError = loadstring(source)
if not compiled then
    warn("[OG AFS Loader] Compilation failed: " .. tostring(compileError))
    return
end

local ran, runtimeError = pcall(compiled)
if not ran then
    warn("[OG AFS Loader] Script runtime error: " .. tostring(runtimeError))
end
