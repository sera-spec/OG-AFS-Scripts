# OG AFS Scripts

Versioned client-side scripts for **Original Anime Fighting Simulator (OG AFS)**.

## Current release: v74

Source: [OG AFS Panel v74](releases/v74/OG_AFS_Panel_v74.lua)

v74 raises the default fixed arena-anchor height for the Broli E/R/F loop from 120 to **220 studs above the scanned arena plane**. The configurable range is now 25-300 studs; the prior 150-stud cap has been removed from the loop and idle-hold test.

The v73 trace showed a 200×200×200 transparent, touch-enabled Block. A 220-stud anchor is a conservative local evasion test against the largest observed Ball volume, with additional vertical clearance above the scanned base plane. It does not cancel Broli's server-side attacks or guarantee immunity. The trace supplied for v73 was recorded near ground level, so the elevated anchor still needs a live test.

**Do not queue Palm Rotation X during the evasion test.** That action deliberately approaches Broli to about 6 studs and places the player back inside the observed danger zone.

All v73 damage-time Ball/HitPart geometry snapshots, compact damage-centered reports, and death-aware trace stop remain.

### v74 test procedure

1. Stop any older OG AFS execution, then run the pinned loader.
2. Confirm the panel header and Logs say **v74**.
3. Check the Height field is **220**. Leave it at 220 for the first test.
4. Do not press **Palm Rotation X**.
5. Press **Start E/R/F** and let it run while monitoring player HP.
6. If damage still occurs, stop the loop and send the Logs output, especially `BROLY PLAYER DAMAGE EVENT`, `BROLY LOOP START`, and any `BROLY LOOP HIT` lines.

## Execute

Use this loader command in the executor:

```lua
loadstring(game:HttpGet("https://raw.githubusercontent.com/sera-spec/OG-AFS-Scripts/main/loader_v74.lua"))()
```

The loader pins the script to immutable source commit:

`63e165129f074b20b08d9649742642ff0bca6894`

## Previous releases

- [OG AFS Panel v73](releases/v73/OG_AFS_Panel_v73.lua)
- [OG AFS Panel v72](releases/v72/OG_AFS_Panel_v72.lua)
- [OG AFS Panel v71](releases/v71/OG_AFS_Panel_v71.lua)
- [OG AFS Panel v70](releases/v70/OG_AFS_Panel_v70.lua)
- [OG AFS Panel v69](releases/v69/OG_AFS_Panel_v69.lua)
- [OG AFS Panel v68](releases/v68/OG_AFS_Panel_v68.lua)
- [OG AFS Panel v67](releases/v67/OG_AFS_Panel_v67.lua)
- [OG AFS Panel v66](releases/v66/OG_AFS_Panel_v66.lua)
- [OG AFS Panel v65](releases/v65/OG_AFS_Panel_v65.lua)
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

## Notes

- Stop an older OG AFS script execution before starting a new version.
- The loader reports download, compilation, and runtime errors.
- Hosting the script remotely does not reduce the amount of Lua code the executor must compile.
- The repository is public. Never place Roblox session cookies, passwords, access tokens, or other secrets in it.
