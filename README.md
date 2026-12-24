# OG AFS Scripts

This repository hosts versioned OG AFS client-side scripts.

## Current release: v53

Source: [OG AFS Panel v53](releases/v53/OG_AFS_Panel_v53.lua)

v53 updates the Dimension 2 Broli controller based on the v52 test results:

- Holds the player directly above the live `Workspace.BossArena.Broli.HumanoidRootPart`, with a default vertical offset of 50 studs and no orbiting or horizontal offset.
- Re-centers above Broli while it moves, approximately every 0.08 seconds during the key interval.
- Repeats the equipped E -> R -> F key sequence with a default 0.45-second gap.
- Requires the user to start the loop manually and provides a Stop loop button.
- Stops on manual request, player death/character change, leaving Dimension 2, missing Broli/root, input failure, or when player HP reaches the default 50% safety threshold.
- Records whether Broli's displayed HP changes after each key.
- Restores the player's prior Anchored and AutoRotate settings when the loop stops or the panel closes.

The controller does not auto-join the World Boss encounter. Sending a key is not proof that the game registered a hit; v53 logs boss HP changes so hit registration can be evaluated. Actual live executor behavior remains unverified.

The loader pins the v53 source to immutable commit SHA:
`4f5b2a086f5bb39bf4b2b85ba01190f7df84130e`

## Previous releases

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
