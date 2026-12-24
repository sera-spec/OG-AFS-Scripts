# OG AFS Scripts

Versioned client-side scripts for **Original Anime Fighting Simulator (OG AFS)**.

## Current release: v110 Broly movement freeze and aerial Palm mode

Source: [OG AFS Panel v110](releases/v110/OG_AFS_Panel_v110.lua)

Previous release: [OG AFS Panel v109](releases/v109/OG_AFS_Panel_v109.lua)

Version loader: [loader_v110.lua](loader_v110.lua)

V110 adds a reversible, client-side movement-only freeze for Broli in both modes. It anchors the locally replicated HumanoidRootPart, zeros Humanoid movement properties, and rechecks the lock while farming. The script does not disable Broli animations or skill scripts. Server replication may override this local freeze, so it is not a server-authoritative immobilization. **200 Damage + Reset** keeps the 200-damage threshold, melee Palm Rotation X, and intentional death reset. **Normal | Palm X** runs E/R/F and casts Palm Rotation X from 10 studs above Broli, then returns to the overhead hold 0.3 seconds after sending X. Normal mode has no 200-damage reset threshold and does not intentionally approach Broli to die. Both modes retain automatic rejoin after boss defeat; natural player-death rejoin remains active.

Select the mode before enabling Auto Farm. The mode buttons are locked while the controller is armed, so stop Auto Farm before changing modes. The default remains **200 Damage + Reset** to preserve the prior default behavior.

### V110 procedure

1. Stop older OG AFS executions.
2. Run the pinned V110 loader below.
3. On the Broly tab, select **Normal | Palm X** for aerial Palm X plus E/R/F, or **200 Damage + Reset** for the 200-damage death-reset behavior.
4. Start Auto Farm and check the log for BROLY V110 MOVEMENT FREEZE START, BROLY V110 MODE, and BROLY V110 INPUTS.

The local movement freeze may be overwritten by server replication. Broli can continue using skills and attacks. Normal mode removes only the script's intentional death approach and 200-damage reset.

```lua
loadstring(game:HttpGet("https://raw.githubusercontent.com/sera-spec/OG-AFS-Scripts/3a044afd9a3ac38cde5251d4344af53e9073d379/loader_v110.lua"))()
```

### Pinned V110 loader

[loader_v109.lua](loader_v109.lua)

## v90 verification

V87 should pass the previous v86 failure point and log `BROLY AUTO CONTROLLER FIRST TICK RESULT` with the player's `PlayerSpawn` distance and live-Broli status. If outside the arena, it should proceed to `BROLY JOIN ATTEMPT ENTERED` and `BROLY JOIN APPROACH`. A `TICK ERROR`, `FATAL ERROR`, or `SCHEDULE ERROR` line still identifies any later failing stage.

## Execute

Use the pinned version loader above to avoid stale executor caches. The default `loader.lua` also points to V110.


## Previous releases
- [OG AFS Panel v110](releases/v110/OG_AFS_Panel_v110.lua)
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
