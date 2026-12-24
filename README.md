# OG AFS Scripts

This repository hosts versioned OG AFS client-side scripts.

## Current release: v56

Source: [OG AFS Panel v56](releases/v56/OG_AFS_Panel_v56.lua)

v56 updates the Dimension 2 Broli controller:

- The E -> R -> F loop holds the player at a fixed point 120 studs above the world origin, assumed to be the map center at X=0, Z=0 and base Y=0.
- The player's facing direction points straight down. The controller no longer reads Broli's position to position the player, so Broli can move independently underneath.
- The player remains anchored at the fixed point during E/R/F. The position is not adjusted when Broli moves.
- The **Palm Rotation X** button remains manual. It briefly approaches Broli, sends X, checks displayed boss HP, then returns to the fixed map-center position.
- The default Palm Rotation minimum cooldown remains 12 seconds and is configurable.
- There is no Broli HP percentage cutoff. Manual **Stop loop**, player defeat/character change, leaving Dimension 2, missing Broli/root, and input failure remain stop conditions.
- Existing Kurama and other automation systems are preserved.

The map-center coordinates are currently the world origin `(0, 0, 0)`. If the game map is not centered there, the anchor will need its X/Z coordinates adjusted. A sent key does not prove that the server registered a hit. v56 records boss-health changes for E, R, F, and Palm Rotation X.

The loader pins the v56 source to immutable commit SHA:
`e6f4032238fd6e03d335559f47d51088782dbc52`

## Previous releases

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
