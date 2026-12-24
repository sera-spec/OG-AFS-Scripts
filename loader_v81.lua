-- OG AFS version-specific pinned loader v81
-- Loads the immutable v81 source revision. Use this path to avoid stale executor caches.

local SCRIPT_URL = "https://raw.githubusercontent.com/sera-spec/OG-AFS-Scripts/c56ae6111d4fda774d22d42aad3adce722d0fbef/releases/v81/OG_AFS_Panel_v81.lua"

local ok, source = pcall(function()
    return game:HttpGet(SCRIPT_URL)
end)

if not ok then
    warn("[OG AFS Loader v81] Download failed: " .. tostring(source))
    return
end

if type(source) ~= "string" or #source < 1000 then
    warn("[OG AFS Loader v81] Download returned empty or invalid script data.")
    return
end

local compiled, compileError = loadstring(source)
if not compiled then
    warn("[OG AFS Loader v81] Compilation failed: " .. tostring(compileError))
    return
end

local ran, runtimeError = pcall(compiled)
if not ran then
    warn("[OG AFS Loader v81] Script runtime error: " .. tostring(runtimeError))
end
