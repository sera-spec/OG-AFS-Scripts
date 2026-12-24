# OG AFS Scripts

Versioned client-side scripts for **Original Anime Fighting Simulator (OG AFS)**.

## Current release: v114 ground-contact and adaptive launch fixes

Source: [OG AFS Panel v114](releases/v114/OG_AFS_Panel_v114.lua)

Previous release: [OG AFS Panel v113](releases/v113/OG_AFS_Panel_v113.lua)

Version loader: [loader_v114.lua](loader_v114.lua)

V114 fixes two restart blockers found in runtime logs. First, Broli ground detection no longer trusts `Humanoid.FloorMaterial` as the only check when an NPC Humanoid exists. It raycasts beneath the live model, measures the model's lower bound against the hit surface, requires low vertical speed, and confirms three stable samples before applying the client-side movement freeze. The wait log reports the detected floor, state, hit instance, bottom gap, vertical speed, and sample count. Second, the launch clearance point remains near live Broli, but the allowed distance from `BossSpawn` now expands with Broli's measured offset and is capped at 420 studs instead of rejecting every position beyond a fixed 90 studs. The 200 Damage + Reset mode retains its 200 confirmed-damage threshold, grounded `Humanoid:MoveTo` death-reset approach, and automatic rejoin. Normal mode retains V112's strict ground verification for Palm X. Client-side movement changes are not server-authoritative, so logs can confirm local movement and geometry but cannot prove what the server-side boss AI has registered.

Select the mode before enabling Auto Farm. The mode buttons are locked while the controller is armed, so stop Auto Farm before changing modes. The default remains **200 Damage + Reset** to preserve the prior default behavior.

### V114 procedure

1. Stop older OG AFS executions.
2. Run the pinned V114 loader below.
3. On the Broly tab, select **Normal | Verified Ground Palm X** for E/R/F plus strict ground-verified Palm X, or **200 Damage + Reset** for the 200-damage death-reset behavior.
4. For the 200-damage reset, check for `BROLY V114 DEATH RESET MOVE START` and subsequent movement samples. A character defeat during the approach is also a successful trigger for the existing rejoin flow. For ground gating, check `BROLY V114 MOVEMENT FREEZE WAIT: measured ground contact not stable` for raycast diagnostics, followed by `BROLY V114 MOVEMENT FREEZE START` once three stable samples pass. Check for `BROLY V114 LIVE-BOSS CLEARANCE LAUNCH` to confirm the adaptive launch point.

The local movement freeze may be overwritten by server replication. Broli can continue using skills and attacks. Normal mode removes only the script's intentional death approach and 200-damage reset.

```lua
loadstring(game:HttpGet("https://raw.githubusercontent.com/sera-spec/OG-AFS-Scripts/812cf766117f6bc7b78606482c5301c57cea59d2/loader_v114.lua"))()
```

### Pinned V114 loader

[loader_v114.lua](loader_v114.lua)

## v90 verification

V87 should pass the previous v86 failure point and log `BROLY AUTO CONTROLLER FIRST TICK RESULT` with the player's `PlayerSpawn` distance and live-Broli status. If outside the arena, it should proceed to `BROLY JOIN ATTEMPT ENTERED` and `BROLY JOIN APPROACH`. A `TICK ERROR`, `FATAL ERROR`, or `SCHEDULE ERROR` line still identifies any later failing stage.

## Execute

Use the pinned version loader above to avoid stale executor caches. The default `loader.lua` also points to V114.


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
