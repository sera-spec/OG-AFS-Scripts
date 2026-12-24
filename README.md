# OG AFS Scripts

Versioned client-side scripts for **Original Anime Fighting Simulator (OG AFS)**.

## Current release: v109 selectable Broly farming modes

Source: [OG AFS Panel v109](releases/v109/OG_AFS_Panel_v109.lua)

Previous release: [OG AFS Panel v108](releases/v108/OG_AFS_Panel_v108.lua)

Version loader: [loader_v109.lua](loader_v109.lua)

V109 adds two selectable Broly farming modes on the Broly tab. **200 Damage + Reset** preserves the existing 200-damage threshold, Palm Rotation X, and intentional approach for the death reset. **Normal | No Palm X** runs E/R/F only, does not apply the 200-damage reset threshold, and does not intentionally approach Broli to die. Both modes retain automatic rejoin after a boss defeat. Normal mode also retains the existing natural-death respawn/rejoin handling if the player is defeated by game damage.

Select the mode before enabling Auto Farm. The mode buttons are locked while the controller is armed, so stop Auto Farm before changing modes. The default remains **200 Damage + Reset** to preserve V108 behavior.

### V109 procedure

1. Stop older OG AFS executions.
2. Run the pinned V109 loader below.
3. On the Broly tab, select **Normal | No Palm X** for E/R/F-only farming, or **200 Damage + Reset** for the previous behavior.
4. Start Auto Farm and check the log for BROLY V109 MODE and BROLY V109 INPUTS.

Normal mode does not guarantee survival from server-side boss attacks. It only removes the script's intentional 200-damage approach and Palm X cast.

```lua
loadstring(game:HttpGet("https://raw.githubusercontent.com/sera-spec/OG-AFS-Scripts/ebf483a0ba7d052bd2f20b1a41e706386eb75aa7/loader_v109.lua"))()
```

### Pinned V109 loader

[loader_v109.lua](loader_v109.lua)

## v90 verification

V87 should pass the previous v86 failure point and log `BROLY AUTO CONTROLLER FIRST TICK RESULT` with the player's `PlayerSpawn` distance and live-Broli status. If outside the arena, it should proceed to `BROLY JOIN ATTEMPT ENTERED` and `BROLY JOIN APPROACH`. A `TICK ERROR`, `FATAL ERROR`, or `SCHEDULE ERROR` line still identifies any later failing stage.

## Execute

Use the pinned version loader above to avoid stale executor caches. The default `loader.lua` also points to V109.


## Previous releases
- [OG AFS Panel v109](releases/v109/OG_AFS_Panel_v109.lua)
- [OG AFS Panel v108](releases/v108/OG_AFS_Panel_v108.lua)
- [OG AFS Panel v108](releases/v108/OG_AFS_Panel_v108.lua)
- [OG AFS Panel v107](releases/v107/OG_AFS_Panel_v107.lua)

- [OG AFS Panel v99](releases/v99/OG_AFS_Panel_v99.lua)
- [OG AFS Panel v98](releases/v98/OG_AFS_Panel_v98.lua)
- [OG AFS Panel v97](releases/v97/OG_AFS_Panel_v97.lua)
- [OG AFS Panel v96](releases/v96/OG_AFS_Panel_v96.lua)
- [OG AFS Panel v95](releases/v95/OG_AFS_Panel_v95.lua)
- [OG AFS Panel v94](releases/v94/OG_AFS_Panel_v94.lua)
- [OG AFS Panel v93](releases/v93/OG_AFS_Panel_v93.lua)
- [OG AFS Panel v86](releases/v86/OG_AFS_Panel_v86.lua)

- [OG AFS Panel v85](releases/v85/OG_AFS_Panel_v85.lua)

- [OG AFS Panel v84](releases/v84/OG_AFS_Panel_v84.lua)
- [OG AFS Panel v83](releases/v83/OG_AFS_Panel_v83.lua)
- [OG AFS Panel v82](releases/v82/OG_AFS_Panel_v82.lua)
- [OG AFS Panel v81](releases/v81/OG_AFS_Panel_v81.lua)
- [OG AFS Panel v79](releases/v79/OG_AFS_Panel_v79.lua)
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
