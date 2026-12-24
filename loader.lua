-- OG AFS pinned loader v115 Lite
-- Contains only Kurama, Broly, Fruits, and Logs tabs.
-- Source is pinned to an immutable commit.

print("[OG AFS Loader v115 Lite] starting")

local SCRIPT_URL = "https://raw.githubusercontent.com/sera-spec/OG-AFS-Scripts/ed56fbaa18b5a0e0ca03b71fd33e8daa83519462/releases/v115/OG_AFS_Panel_v115.lua"

local ok, source = pcall(function()
    return game:HttpGet(SCRIPT_URL)
end)

if not ok then
    warn("[OG AFS Loader v115 Lite] Download failed: " .. tostring(source))
    return
end

if type(source) ~= "string" or #source < 1000 then
    warn("[OG AFS Loader v115 Lite] Download returned empty or invalid script data.")
    return
end

print("[OG AFS Loader v115 Lite] downloaded source bytes=" .. tostring(#source))

local compiled, compileError = loadstring(source)
if not compiled then
    warn("[OG AFS Loader v115 Lite] Compilation failed: " .. tostring(compileError))
    return
end

print("[OG AFS Loader v115 Lite] compile succeeded; executing panel")

local ran, runtimeError = pcall(compiled)
if not ran then
    warn("[OG AFS Loader v115 Lite] Script runtime error: " .. tostring(runtimeError))
else
    print("[OG AFS Loader v115 Lite] script execution returned normally")
end
