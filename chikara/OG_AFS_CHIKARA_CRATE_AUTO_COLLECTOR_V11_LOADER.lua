-- OG AFS CHIKARA CRATE AUTO COLLECTOR V11 LOADER
-- Paste this small loader into the executor. The full script is fetched from GitHub.

local SCRIPT_URL = "https://raw.githubusercontent.com/sera-spec/OG-AFS-Scripts/main/chikara/OG_AFS_CHIKARA_CRATE_AUTO_COLLECTOR_V11.lua"

local httpOK, source = pcall(function()
    return game:HttpGet(SCRIPT_URL)
end)

if not httpOK or type(source) ~= "string" or #source == 0 then
    warn("[CHIKARA V11 LOADER] Download failed: " .. tostring(source))
    return
end

if type(loadstring) ~= "function" then
    warn("[CHIKARA V11 LOADER] This executor does not expose loadstring.")
    return
end

local compileOK, compiled, compileError = pcall(loadstring, source)
if not compileOK or type(compiled) ~= "function" then
    warn("[CHIKARA V11 LOADER] Compilation failed: " .. tostring(compileError or compiled))
    return
end

local runOK, runError = pcall(compiled)
if not runOK then
    warn("[CHIKARA V11 LOADER] Script error: " .. tostring(runError))
end
