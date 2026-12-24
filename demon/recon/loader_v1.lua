--[[
OG AFS DEMON RECON v1 LOADER
Loads one immutable, standalone source revision.
This loader does not invoke remotes or perform combat/movement actions.
]]

local SOURCE_URL = "https://raw.githubusercontent.com/sera-spec/OG-AFS-Scripts/a6a36ec63b13a2e8c627df3fd534a6b6c9217ef9/demon/recon/v1/OG_AFS_Demon_Recon_v1.lua"

local ok, source = pcall(function()
    return game:HttpGet(SOURCE_URL)
end)

if not ok or type(source) ~= "string" or #source == 0 then
    warn("[DEMON RECON v1] Source download failed: " .. tostring(source))
    return
end

local compiler = loadstring or load
if type(compiler) ~= "function" then
    warn("[DEMON RECON v1] No supported Lua compiler is available in this executor.")
    return
end

local chunk, compileError = compiler(source)
if not chunk then
    warn("[DEMON RECON v1] Source compilation failed: " .. tostring(compileError))
    return
end

local ran, runtimeError = pcall(chunk)
if not ran then
    warn("[DEMON RECON v1] Runtime error: " .. tostring(runtimeError))
    return
end

print("[DEMON RECON v1] Standalone diagnostic loaded.")
