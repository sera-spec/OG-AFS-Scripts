# OG AFS Scripts

This repository hosts versioned OG AFS client-side scripts.

## Current release: v59

Source: [OG AFS Panel v59](releases/v59/OG_AFS_Panel_v59.lua)

v59 adds event-based player damage diagnostics for the Dimension 2 Broli controller:

- The full E/R/F loop automatically monitors the local Humanoid's health.
- Every health-loss event logs the amount lost, elapsed time, current combat phase, anchored state, player position, Broli distance and position, and Humanoid state.
- One-second snapshots provide context even when no damage event occurs.
- The Broly tab's manual monitor records the same details for 15 seconds when the E/R/F loop is off.
- Stop messages distinguish defeat, character replacement, missing Humanoid, and missing HumanoidRootPart.
- The fixed-anchor status message now correctly describes the arena coordinates instead of saying world origin.
- Existing scanner, E/R/F behavior, manual Palm X, Kurama features, and other systems are retained.

The diagnostics do not grant invulnerability or bypass the game's damage validation. They are intended to establish whether damage correlates with a skill phase, position, or distance from Broli.

Loader pins v59 to immutable source commit:
`1fe976f74e39792f1502ac8d20d7c2b13dedcd59`

## Previous releases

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
