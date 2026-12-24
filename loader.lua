-- OG AFS pinned loader v117 Physics Hold
-- Contains only Kurama, Broly, Fruits, and Logs tabs.
-- Broly uses unanchored physics for the overhead hold.
-- Source is pinned to an immutable commit.

print("[OG AFS Loader v117 Physics Hold] starting")

local SCRIPT_URL = "https://raw.githubusercontent.com/sera-spec/OG-AFS-Scripts/8c561eb063184ab2c1d93449940c2b077b955957/releases/v117/OG_AFS_Panel_v117.lua"

local ok, source = pcall(function()
    return game:HttpGet(SCRIPT_URL)
end)

if not ok then
    warn("[OG AFS Loader v117 Physics Hold] Download failed: " .. tostring(source))
    return
end

if type(source) ~= "string" or #source < 1000 then
    warn("[OG AFS Loader v117 Physics Hold] Download returned empty or invalid script data.")
    return
end

print("[OG AFS Loader v117 Physics Hold] downloaded source bytes=" .. tostring(#source))

local compiled, compileError = loadstring(source)
if not compiled then
    warn("[OG AFS Loader v117 Physics Hold] Compilation failed: " .. tostring(compileError))
    return
end

print("[OG AFS Loader v117 Physics Hold] compile succeeded; executing panel")

local ran, runtimeError = pcall(compiled)
if not ran then
    warn("[OG AFS Loader v117 Physics Hold] Script runtime error: " .. tostring(runtimeError))
else
    print("[OG AFS Loader v117 Physics Hold] script execution returned normally")
end
