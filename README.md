# OG AFS Scripts

This repository hosts versioned OG AFS client-side scripts.

## Current release: v58

Source: [OG AFS Panel v58](releases/v58/OG_AFS_Panel_v58.lua)

v58 updates the Dimension 2 Broli fixed-position controller using the v57 arena scan:

- Fixed horizontal anchor: X=-1639.40, Z=-2034.91. These coordinates are supported by BossSpawn and the main arena structure.
- Combat-plane reference Y=860.15, taken from the scanned live Broli root. This is provisional and is not claimed to be the exact floor elevation.
- Default height offset: 120 studs, giving player anchor Y=980.15.
- E/R/F remains stationary and faces straight down, independent of Broli movement.
- Manual Palm Rotation X still approaches Broli, casts, then returns to the fixed anchor.
- The read-only Scan Arena XYZ diagnostic remains available.
- No HP percentage cutoff. Manual Stop and existing hard stops remain.
- Existing Kurama and other systems are preserved.

The arena bounds' geometric center was deliberately not used because tall decorative geometry distorts it. The fixed X/Z uses BossSpawn and the main arena structure. The Y reference is provisional; test whether the player is positioned 120 studs above the active combat plane. If the vertical level is wrong, adjust only the base Y reference.

Loader pins v58 to immutable source commit:
`bcb6cfb1a44b972891ad59248aa4bc0c6a502ace`

## Previous releases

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
