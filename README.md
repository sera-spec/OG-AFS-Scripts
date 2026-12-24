# OG AFS Scripts

This repository hosts versioned OG AFS client-side scripts.

## Current release: v64

Source: [OG AFS Panel v64](releases/v64/OG_AFS_Panel_v64.lua)

v64 adds a 30-second read-only Broli AoE trace:

- Captures Broli Animator AnimationPlayed events and animation IDs.
- Samples currently playing animation tracks once per second.
- Watches Workspace.DescendantAdded for nearby particle emitters, trails, beams, sounds, explosions, highlights, attachments, and named attack/effect objects.
- When the local player's Humanoid loses health, logs Broli's position/distance, the player's position, recent animation IDs, recent effect candidates, and currently playing tracks.
- Trace can run while the local Broli root-freeze test is active. Start Trace AoE 30s first, then Freeze Broli 10s.
- Stop AoE Trace disconnects the listeners. Panel shutdown also disconnects them.
- This is read-only instrumentation. It does not invoke remotes, disable server attack code, or claim to prevent damage.

Existing v63 local Broli freeze/restore controls, v61 350/500-stud idle tests and remote inventory, damage monitoring, arena scanner, E/R/F loop, Palm X, and Kurama systems are retained.

Loader pins v64 to immutable source commit:
`f91015be2661b2ab025a9facb6a5a402a313f90e`

## Previous releases

- [OG AFS Panel v63](releases/v63/OG_AFS_Panel_v63.lua)

- [OG AFS Panel v62](releases/v62/OG_AFS_Panel_v62.lua)

- [OG AFS Panel v61](releases/v61/OG_AFS_Panel_v61.lua)

- [OG AFS Panel v60](releases/v60/OG_AFS_Panel_v60.lua)

- [OG AFS Panel v59](releases/v59/OG_AFS_Panel_v59.lua)

- [OG AFS Panel v58](releases/v58/OG_AFS_Panel_v58.lua)

- [OG AFS Panel v57](releases/v57/OG_AFS_Panel_v57.lua)
- [OG AFS Panel v56](releases/v56/OG_AFS_Panel_v56.lua)
- [OG AFS Panel v55](releases/v55/OG_AFS_Panel_v55.lua)
- [OG AFS Panel v54](releases/v54/OG_AFS_Panel_v54.lua)
- [OG AFS Panel v53](releases/v53/OG_AFS_Panel_v53.lua)

## Execute

```lua
loadstring(game:HttpGet("https://raw.githubusercontent.com/sera-spec/OG-AFS-Scripts/main/loader.lua"))()
```

## Notes

- The loader checks download, compilation, and runtime errors.
- Hosting the script remotely does not reduce the amount of Lua code the executor must compile.
- The repository is public. Never place Roblox session cookies, passwords, access tokens, or other secrets in it.


## Execute

```lua
loadstring(game:HttpGet("https://raw.githubusercontent.com/sera-spec/OG-AFS-Scripts/main/loader.lua"))()
```

## Notes

- The loader checks download, compilation, and runtime errors.
- Hosting the script remotely does not reduce the amount of Lua code the executor must compile.
- The repository is public. Never place Roblox session cookies, passwords, access tokens, or other secrets in it.

## Execute

```lua
loadstring(game:HttpGet("https://raw.githubusercontent.com/sera-spec/OG-AFS-Scripts/main/loader.lua"))()
```

## Notes

- The loader checks download, compilation, and runtime errors.
- Hosting the script remotely does not reduce the amount of Lua code the executor must compile.
- The repository is public. Never place Roblox session cookies, passwords, access tokens, or other secrets in it.

## Execute

```lua
loadstring(game:HttpGet("https://raw.githubusercontent.com/sera-spec/OG-AFS-Scripts/main/loader.lua"))()
```

## Notes

- The loader checks download, compilation, and runtime errors.
- Hosting the script remotely does not reduce the amount of Lua code the executor must compile.
- The repository is public. Never place Roblox session cookies, passwords, access tokens, or other secrets in it.

## Execute

```lua
loadstring(game:HttpGet("https://raw.githubusercontent.com/sera-spec/OG-AFS-Scripts/main/loader.lua"))()
```

## Notes

- The loader checks download, compilation, and runtime errors.
- Hosting the script remotely does not reduce the amount of Lua code the executor must compile.
- The repository is public. Never place Roblox session cookies, passwords, access tokens, or other secrets in it.

## Execute

```lua
loadstring(game:HttpGet("https://raw.githubusercontent.com/sera-spec/OG-AFS-Scripts/main/loader.lua"))()
```

## Notes

- The loader checks download, compilation, and runtime errors.
- Hosting the script remotely does not reduce the amount of Lua code the executor must compile.
- The repository is public. Never place Roblox session cookies, passwords, access tokens, or other secrets in it.