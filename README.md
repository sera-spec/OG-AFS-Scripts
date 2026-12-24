# OG AFS Scripts

This repository hosts versioned OG AFS client-side scripts.

## Current release: v54

Source: [OG AFS Panel v54](releases/v54/OG_AFS_Panel_v54.lua)

v54 updates the Dimension 2 Broli controller:

- During the repeating E -> R -> F sequence, the player remains directly above the moving Broli root at a default height of 50 studs.
- The overhead controller follows Broli while the loop runs. There is no horizontal orbit.
- The **Palm Rotation X** button queues a manual X action. The loop finishes its current E/R/F cycle, briefly moves to close range, sends X, measures Broli's displayed HP, then returns overhead.
- Palm Rotation has a 12-second default minimum cooldown. The cooldown is configurable from the Broly tab.
- The normal **Stop loop** button remains available.
- The loop stops on manual request, player death/character change, leaving Dimension 2, missing Broli/root, input failure, or when player HP reaches the default 70% safety threshold.
- Existing Kurama and other automation systems are preserved.

The Broli controller does not auto-join the World Boss encounter. The Palm Rotation action is manually requested; it is not automatically inserted into every E/R/F cycle. A sent key does not prove that the server registered a hit. v54 records boss-health changes for E, R, F, and Palm Rotation X.

The loader pins the v54 source to immutable commit SHA:
`778954927ebfe772366c2d8c9b65c439029f61dc`

## Previous releases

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
