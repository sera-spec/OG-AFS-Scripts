# OG AFS Scripts

Versioned client-side scripts for **Original Anime Fighting Simulator (OG AFS)**.

## Current release: v105 outer-side stabilized Broli lift

Source: [OG AFS Panel v105](releases/v105/OG_AFS_Panel_v105.lua)

Previous release: [OG AFS Panel v104](releases/v104/OG_AFS_Panel_v104.lua)

Version loader: [loader_v105.lua](loader_v105.lua)

V105 corrects the V104 launch-position direction. V104 calculated the horizontal direction as BossSpawn minus Broli, placing the launch point between Broli and the arena center. In the supplied log, this resulted in only 5.3 studs of offset from BossSpawn and a high horizontal velocity of 148 studs/s before the upward impulse.

V105 points from BossSpawn outward through Broli, placing the launch position on the outer side of the boss. It uses a 30-stud minimum clearance, permits up to 60 studs of launch offset from BossSpawn, and checks that the selected point is retained.

Before the vertical impulse, V105 repeatedly cancels horizontal velocity until it observes a stable low-speed window. During ascent, it also removes renewed horizontal velocity while preserving vertical velocity. The drift guard is measured from the stabilized launch position.

V105 also adds up to three retries for recognized transient lift-positioning failures. The controller still suspends for non-positioning failures or after the retry limit is exhausted. Palm Rotation X melee approach, live-boss camera aim, the 200-damage threshold, death-reset attempt, respawn detection, and automatic rejoin are retained.

### V105 procedure

1. Stop every previous OG AFS execution.
2. Run the pinned V105 loader below.
3. Confirm the panel and console identify **v105**.
4. Check for `BROLY V105 OUTER-SIDE LAUNCH`, `BROLY V105 SAFE LAUNCH POSITION CONFIRMED`, and `BROLY V105 LIFT STABILIZATION`.
5. Confirm the final overhead capture occurs before evaluating E/R/F and Palm Rotation.

```lua
loadstring(game:HttpGet("https://raw.githubusercontent.com/sera-spec/OG-AFS-Scripts/78bc32a0180bd5d1ce820d22dca996e15fa82822/loader_v105.lua"))()
```

### Pinned V105 loader

[loader_v105.lua](loader_v105.lua)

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
