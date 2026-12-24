# OG AFS Scripts

This repository hosts versioned OG AFS client-side scripts.

## Current release: v65

Source: [OG AFS Panel v65](releases/v65/OG_AFS_Panel_v65.lua)

v65 sharpens the Broli AoE trace around the signals observed in v64:

- Captures only Action-priority Broli animation starts and stops; movement-priority tracks are filtered from the trace.
- Watches both existing and newly created BaseParts named HitPart for CFrame movement and records the position/time of each significant move.
- Watches existing and newly created Sound instances named Woosh for transitions into playback.
- Records nearby Damage BillboardGui and other named/visual effect candidates as they are created.
- On player HP loss, reports only Action animation events from the previous 3 seconds and effects from the previous 1.5 seconds, reducing stale results.
- Start Trace AoE 30s first, then use Freeze Broli 10s if you want to reproduce the AoE while Broli's local root is frozen.
- Trace listeners are disconnected on manual stop, trace timeout, or panel shutdown. No remotes are invoked or modified.

The current logs suggest Animation ID 5069941901 and Animation ID 5070486517 are worth correlating with HitPart and Woosh events. Their exact move names have not been established.

Existing local freeze/restore, v61 range tests, full replicated remote inventory, player damage monitoring, arena scanner, E/R/F controller, Palm X, and Kurama systems are retained.

Loader pins v65 to immutable source commit:
`6530840ede4617168f5c239b9d57545d60315e4c`

## Previous releases

- [OG AFS Panel v64](releases/v64/OG_AFS_Panel_v64.lua)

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

## Execute

```lua
loadstring(game:HttpGet("https://raw.githubusercontent.com/sera-spec/OG-AFS-Scripts/main/loader.lua"))()
```

## Notes

- The loader checks download, compilation, and runtime errors.
- Hosting the script remotely does not reduce the amount of Lua code the executor must compile.
- The repository is public. Never place Roblox session cookies, passwords, access tokens, or other secrets in it.