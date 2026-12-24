-- OG AFS version-specific pinned loader v98
-- Loads the immutable V98 controlled E/R/F diagnostic source.

print("[OG AFS Loader v98] starting")

local SCRIPT_URL = "https://raw.githubusercontent.com/sera-spec/OG-AFS-Scripts/b30a4ce8fa39e08c5479ba7953e4d4e25e36bb7c/releases/v98/OG_AFS_Panel_v98.lua"

local ok, source = pcall(function()
    return game:HttpGet(SCRIPT_URL)
end)

if not ok then
    warn("[OG AFS Loader v98] Download failed: " .. tostring(source))
    return
end

if type(source) ~= "string" or #source < 1000 then
    warn("[OG AFS Loader v98] Download returned empty or invalid script data.")
    return
end

print("[OG AFS Loader v98] downloaded source bytes=" .. tostring(#source))

local compiled, compileError = loadstring(source)
if not compiled then
    warn("[OG AFS Loader v98] Compilation failed: " .. tostring(compileError))
    return
end

print("[OG AFS Loader v98] compile succeeded; executing panel")

local ran, runtimeError = pcall(compiled)
if not ran then
    warn("[OG AFS Loader v98] Script runtime error: " .. tostring(runtimeError))
else
    print("[OG AFS Loader v98] script execution returned normally")
end
