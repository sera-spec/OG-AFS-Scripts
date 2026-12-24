# OG AFS Scripts

Versioned client-side scripts for **Original Anime Fighting Simulator (OG AFS)**.

## Current release: v113 server-observable death-reset approach

Source: [OG AFS Panel v113](releases/v113/OG_AFS_Panel_v113.lua)

Previous release: [OG AFS Panel v112](releases/v112/OG_AFS_Panel_v112.lua)

Version loader: [loader_v113.lua](loader_v113.lua)

V113 retains the pre-lift, client-side Broli movement lock and V112's strict Normal-mode ground checks. Normal Palm X clears the previous airborne state, descends to a floor point beneath the intended landing position, then requires four stable samples confirming a grounded Humanoid state, non-Air FloorMaterial, a ground raycast at standing clearance, and near-zero vertical velocity. It rechecks those conditions immediately before X; if contact is uncertain, X is skipped and the player returns overhead. The 0.3-second exit delay remains. For **200 Damage + Reset**, V113 removes the local-only CFrame teleport after the 200-damage threshold. It calculates a grounded approach point beside Broli and uses `Humanoid:MoveTo` with normal character movement, logging progress until the player is within attack range on the ground. If the approach does not complete, the script logs a timeout instead of pretending a local teleport succeeded. This makes the approach observable through normal player movement, but client code still cannot prove what the server-side boss AI has registered. Broli's skills remain enabled; the local movement freeze is not server-authoritative. Both modes retain automatic rejoin after boss defeat and natural player-death rejoin.

Select the mode before enabling Auto Farm. The mode buttons are locked while the controller is armed, so stop Auto Farm before changing modes. The default remains **200 Damage + Reset** to preserve the prior default behavior.

### V113 procedure

1. Stop older OG AFS executions.
2. Run the pinned V113 loader below.
3. On the Broly tab, select **Normal | Verified Ground Palm X** for E/R/F plus strict ground-verified Palm X, or **200 Damage + Reset** for the 200-damage death-reset behavior.
4. For the 200-damage reset, check for `BROLY V113 DEATH RESET MOVE START`, followed by movement samples and `BROLY V113 DEATH RESET MOVE ARRIVED`. For Normal mode, check for `BROLY V113 PALM GROUND CONFIRMED` before `BROLY V113 PALM CAST`.

The local movement freeze may be overwritten by server replication. Broli can continue using skills and attacks. Normal mode removes only the script's intentional death approach and 200-damage reset.

```lua
loadstring(game:HttpGet("https://raw.githubusercontent.com/sera-spec/OG-AFS-Scripts/89f2b855ae354cc3c75c82bb62c617edb44b827c/loader_v113.lua"))()
```

### Pinned V113 loader

[loader_v113.lua](loader_v113.lua)

## v90 verification

V87 should pass the previous v86 failure point and log `BROLY AUTO CONTROLLER FIRST TICK RESULT` with the player's `PlayerSpawn` distance and live-Broli status. If outside the arena, it should proceed to `BROLY JOIN ATTEMPT ENTERED` and `BROLY JOIN APPROACH`. A `TICK ERROR`, `FATAL ERROR`, or `SCHEDULE ERROR` line still identifies any later failing stage.

## Execute

Use the pinned version loader above to avoid stale executor caches. The default `loader.lua` also points to V113.


## Previous releases
- [OG AFS Panel v113](releases/v113/OG_AFS_Panel_v113.lua)
- [OG AFS Panel v112](releases/v112/OG_AFS_Panel_v112.lua)
- [OG AFS Panel v111](releases/v111/OG_AFS_Panel_v111.lua)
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
