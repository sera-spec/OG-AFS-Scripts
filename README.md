# OG AFS Scripts

This repository hosts versioned OG AFS client-side scripts.

## Current release: v55

Source: [OG AFS Panel v55](releases/v55/OG_AFS_Panel_v55.lua)

v55 updates the Dimension 2 Broli controller:

- Sets the default overhead follow height to 100 studs. The player tracks directly above the live Broli root with no horizontal orbit.
- Keeps the repeating E -> R -> F sequence and the manual **Palm Rotation X** button. Palm X runs after the current E/R/F cycle, approaches Broli briefly, sends X, checks displayed boss HP, and returns overhead.
- Retains the configurable 12-second default Palm Rotation minimum cooldown.
- Removes the Broli player HP percentage threshold and automatic HP-percentage stop completely. There is no health-percentage cutoff.
- Keeps manual **Stop loop**, player-death/character-change, leaving Dimension 2, missing boss/root, and input-failure stop conditions.
- Existing Kurama and other automation systems are preserved.

The Broli controller does not auto-join the World Boss encounter. Palm Rotation is manually requested, not automatically inserted into every E/R/F cycle. A sent key does not prove that the server registered a hit. v55 records boss-health changes for E, R, F, and Palm Rotation X.

The loader pins the v55 source to immutable commit SHA:
`48e15bbdd511f8700a4168e3ec3409341bbaf987`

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
