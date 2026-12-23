# OG AFS Scripts

This repository hosts versioned OG AFS client-side scripts.

## Current release: v52

Source: [OG AFS Panel v52](releases/v52/OG_AFS_Panel_v52.lua)

v52 adds a Dimension 2 Broli single-burst test, targeting the exact observed model name `Workspace.BossArena.Broli`. It sends one E -> R -> F sequence from elevated positions, records boss HP before and after each key, restores the player's original movement/camera settings, and stops before the next key if player HP falls to the configured safety percentage.

The Broli test is manual only. It does not auto-join, repeat, or run unattended. Existing v51 reconnaissance plus the earlier Kurama and other systems are preserved.

The loader pins the v52 source to immutable commit SHA:
`c1446ded4eefde0fc3c2077ca4b06403c1b73cc9`

## Previous releases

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
