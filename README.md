# OG AFS Scripts

Versioned client-side scripts for **Original Anime Fighting Simulator (OG AFS)**.

## Current release: v106 outer-side launch offset correction

Source: [OG AFS Panel v106](releases/v106/OG_AFS_Panel_v106.lua)

Previous release: [OG AFS Panel v105](releases/v105/OG_AFS_Panel_v105.lua)

Version loader: [loader_v106.lua](loader_v106.lua)

V106 fixes the latest preflight rejection. The log reported a valid outer-side launch point 61.7 studs from BossSpawn, but the previous maximum was 60 studs. The controller therefore stopped before moving, lifting, or starting E/R/F.

V106 raises the maximum outer-side launch offset to 90 studs and uses the same named limit in both preflight and post-teleport position verification. The collision clearance, outward launch direction, horizontal-velocity stabilization, ascent damping, and bounded retries remain unchanged. The lift-drift limit is not raised.

Palm Rotation X melee approach, camera tracking, 200-damage-per-life tracking, death-reset attempt, respawn detection, and automatic rejoin are retained.

### V106 procedure

1. Stop all previous OG AFS executions.
2. Run the pinned V106 loader below.
3. Confirm the panel and console identify **v106**.
4. Confirm the preflight accepts the 61.7-stud launch point and logs `allowedOffset=90.0`.
5. Look for `BROLY V106 SAFE LAUNCH POSITION CONFIRMED`, `BROLY V106 LIFT STABILIZATION`, and `BROLY AUTO FARM LIFT TARGET CAPTURE`.

```lua
loadstring(game:HttpGet("https://raw.githubusercontent.com/sera-spec/OG-AFS-Scripts/733276c0f896289ff5ce25322ff9be8fd278caf7/loader_v106.lua"))()
```

### Pinned V106 loader

[loader_v106.lua](loader_v106.lua)

## v90 verification

V87 should pass the previous v86 failure point and log `BROLY AUTO CONTROLLER FIRST TICK RESULT` with the player's `PlayerSpawn` distance and live-Broli status. If outside the arena, it should proceed to `BROLY JOIN ATTEMPT ENTERED` and `BROLY JOIN APPROACH`. A `TICK ERROR`, `FATAL ERROR`, or `SCHEDULE ERROR` line still identifies any later failing stage.

## Execute

Use the version-specific pinned loader:

```lua
loadstring(game:HttpGet("https://raw.githubusercontent.com/sera-spec/OG-AFS-Scripts/6d6a217f514caf7aeb0a81682ccf6a91a90ae0f9/loader_v100.lua"))()
```

The V100 loader uses immutable source commit:

7cc41bffbd803e34b573701a254ebf3915589eea

The default `loader.lua` also points to v100. Use `loader_v100.lua` to avoid stale executor caches.

## Previous releases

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
