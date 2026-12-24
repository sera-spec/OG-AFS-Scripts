-- OG AFS version-specific pinned loader v91
-- Emits explicit download, compile, and execution diagnostics.

print("[OG AFS Loader v91] starting")

local SCRIPT_URL = "https://raw.githubusercontent.com/sera-spec/OG-AFS-Scripts/53332d005426d3cbaf7ce3af2bcbbe563abd86e1/releases/v91/OG_AFS_Panel_v91.lua"

local ok, source = pcall(function()
    return game:HttpGet(SCRIPT_URL)
end)

if not ok then
    warn("[OG AFS Loader v91] Download failed: " .. tostring(source))
    return
end

if type(source) ~= "string" or #source < 1000 then
    warn("[OG AFS Loader v91] Download returned empty or invalid script data.")
    return
end

print("[OG AFS Loader v91] downloaded source bytes=" .. tostring(#source))

local compiled, compileError = loadstring(source)
if not compiled then
    warn("[OG AFS Loader v91] Compilation failed: " .. tostring(compileError))
    return
end

print("[OG AFS Loader v91] compile succeeded; executing panel")

local ran, runtimeError = pcall(compiled)
if not ran then
    warn("[OG AFS Loader v91] Script runtime error: " .. tostring(runtimeError))
else
    print("[OG AFS Loader v91] script execution returned normally")
end
