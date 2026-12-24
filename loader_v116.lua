-- OG AFS pinned loader v116 Focused
-- Contains only Kurama, Broly, Fruits, and Logs tabs.
-- Source is pinned to an immutable commit.

print("[OG AFS Loader v116 Focused] starting")

local SCRIPT_URL = "https://raw.githubusercontent.com/sera-spec/OG-AFS-Scripts/216a905a02ae67d4c2fb60fd2b74fedb658fa616/releases/v116/OG_AFS_Panel_v116.lua"

local ok, source = pcall(function()
    return game:HttpGet(SCRIPT_URL)
end)

if not ok then
    warn("[OG AFS Loader v116 Focused] Download failed: " .. tostring(source))
    return
end

if type(source) ~= "string" or #source < 1000 then
    warn("[OG AFS Loader v116 Focused] Download returned empty or invalid script data.")
    return
end

print("[OG AFS Loader v116 Focused] downloaded source bytes=" .. tostring(#source))

local compiled, compileError = loadstring(source)
if not compiled then
    warn("[OG AFS Loader v116 Focused] Compilation failed: " .. tostring(compileError))
    return
end

print("[OG AFS Loader v116 Focused] compile succeeded; executing panel")

local ran, runtimeError = pcall(compiled)
if not ran then
    warn("[OG AFS Loader v116 Focused] Script runtime error: " .. tostring(runtimeError))
else
    print("[OG AFS Loader v116 Focused] script execution returned normally")
end
