# OG AFS Scripts

Versioned client-side scripts for **Original Anime Fighting Simulator (OG AFS)**.

## Current release: v103 collision-safe lift + Palm melee + camera aim

Source: [OG AFS Panel v103](releases/v103/OG_AFS_Panel_v103.lua)

Previous release: [OG AFS Panel v102](releases/v102/OG_AFS_Panel_v102.lua)

Version loader: [loader_v103.lua](loader_v103.lua)

V103 fixes the V102 lift failure. V102 centered the avatar directly on BossSpawn before launching. In the supplied run, this put the character within roughly 5 studs of Broli. During the vertical impulse, the avatar collided with the boss and was pushed sideways, exceeding the lift drift limit before reaching overhead position.

V103 reads Broli's live root and model extents, calculates a collision-safe horizontal launch point beside the boss, and lifts vertically from that offset. After reaching target height, it moves the avatar to the exact overhead BossSpawn position and anchors it. The lift drift check now measures movement relative to the safe launch point instead of treating the deliberate offset as drift.

V103 retains the Palm Rotation melee approach, Scriptable camera aim, original-camera restoration, 200-damage-per-life threshold, death-reset attempt, respawn detection, and automatic rejoin.

### Broly unified auto farm

- Requires the player to be in Dimension 2. It does not automatically switch dimensions.
- Uses the native `Workspace.BossArena.ClickBox.Prompt` join flow and confirms `Workspace.BossArena.PlayerSpawn`.
- Reads `Workspace.BossArena.BossSpawn` and the live Broli root dynamically.
- Launches from a safe offset beside Broli to avoid ascending through the boss collision body, then moves to the exact overhead position after reaching target height.
- Keeps E -> R -> F in the anchored overhead position.
- When X is ready, moves to melee range, faces Broli, sends Palm Rotation, waits for the cast delay, then restores overhead positioning.
- Tracks the camera independently of avatar orientation and restores original camera settings on stop.
- Accumulates observed Broli HP decreases to a 200-damage target per life.
- At the target, attempts the death-reset teleport and waits for respawn before rejoining.
- Manual Stop remains available. Client-side movement and input do not guarantee server acceptance or damage.

### V103 procedure

1. Stop all previous OG AFS executions.
2. Run the pinned V103 loader below and confirm the loader reports **v103**.
3. Enter Dimension 2 and enable **Broly Unified Auto Farm**.
4. Check for `BROLY V103 COLLISION-SAFE LIFT`, `BROLY V103 SAFE LAUNCH POSITION CONFIRMED`, and `BROLY V103 CAMERA AIM`.
5. Confirm it reaches the overhead hold before checking E/R/F and Palm Rotation X behavior.

```lua
loadstring(game:HttpGet("https://raw.githubusercontent.com/sera-spec/OG-AFS-Scripts/da6cbdeff37b8c519db84cd375c9ba23cd907966/loader_v103.lua"))()
```

### Pinned V103 loader

[loader_v103.lua](loader_v103.lua)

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
