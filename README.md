# OG AFS Scripts

This repository hosts versioned OG AFS client-side scripts.

## Current release: v61

Source: [OG AFS Panel v61](releases/v61/OG_AFS_Panel_v61.lua)

v61 adds two stationary, no-skill range tests and corrects the remote inventory:

- **Idle 350:** anchors the player 350 studs horizontally away from Broli's starting root, at the selected vertical offset, and monitors health for 15 seconds without sending E/R/F or Palm X.
- **Idle 500:** runs the same test at 500 horizontal studs.
- Both range tests restore the original player position, anchoring state, and AutoRotate setting after completion or manual stop.
- **Scan damage:** now lists every replicated RemoteEvent and RemoteFunction, regardless of its name, in addition to the previous relevant ModuleScript and local protection-object scan.
- The scan remains read-only. It does not invoke remotes. Server Script source and server-side handlers are not visible to this client scan.
- The v60 fixed-anchor idle hold, v59 event-based damage monitor, arena scanner, E/R/F controller, manual Palm X, Kurama automation, and other systems are retained.

The tests help distinguish a limited-range boss attack from damage that follows the player across a wider area. A lack of damage at a farther test point would not prove a godmode vulnerability; it would show that distance or position changes the incoming damage.

Loader pins v61 to immutable source commit:
`22f2ddf449f84982bc854791560a71797429bf9c`

## Previous releases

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