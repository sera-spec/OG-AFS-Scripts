# OG AFS Scripts

This repository hosts versioned OG AFS client-side scripts.

## Current release: v57

Source: [OG AFS Panel v57](releases/v57/OG_AFS_Panel_v57.lua)

v57 adds a read-only **Scan Arena XYZ** action to the Broly tab. Run it while the active Dimension 2 boss arena is loaded. It reports:

- Static BasePart world bounds under `Workspace.BossArena`, excluding the live Broli rig and character rigs.
- X/Y/Z min and max, dimensions, and the geometric center.
- Spawn/floor/platform marker coordinates and sizes.
- The largest static arena parts.
- The current player and Broli root coordinates.

The scanner does not move the player, teleport, attack, or modify the fixed-position controller. The geometric bounds center is only a candidate: the lowest geometry Y is not guaranteed to be the walkable floor. Use the results to choose the correct arena center and vertical anchor before changing the controller.

All v56 behavior remains intact: fixed map-center E/R/F position at the current provisional world-origin anchor, manual Palm Rotation X, no HP percentage cutoff, manual stop, and preserved Kurama/other systems.

The loader pins the v57 source to immutable commit SHA:
`0f77af0331249654ddf741e6cb5d115401c0992c`

## Previous releases

- [OG AFS Panel v56](releases/v56/OG_AFS_Panel_v56.lua)
- [OG AFS Panel v55](releases/v55/OG_AFS_Panel_v55.lua)
- [OG AFS Panel v54](releases/v54/OG_AFS_Panel_v54.lua)
- [OG AFS Panel v53](releases/v53/OG_AFS_Panel_v53.lua)
- [OG AFS Panel v52](releases/v52/OG_AFS_Panel_v52.lua)
- [OG AFS Panel v51](releases/v51/OG_AFS_Panel_v51.lua)
- [OG AFS Panel v50](releases/v50/OG_AFS_Panel_v50.lua)

## Execute

Run this in an executor that supports `game:HttpGet` and `loadstring`:

```lua
loadstring(game:HttpGet("https://raw.githubusercontent.com/sera-spec/OG-AFS-Scripts/main/loader.lua"))()
```

## Notes

- The loader checks download, compilation, and runtime errors.
- Hosting the script remotely does not reduce the amount of Lua code the executor must compile.
- The repository is public. Anyone can read or copy its contents.
- Never place Roblox session cookies, passwords, access tokens, or other secrets in this repository.
