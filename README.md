# OG AFS Scripts

Versioned client-side scripts for **Original Anime Fighting Simulator (OG AFS)**.

## Current release: v101 200-damage Palm Rotation death-reset farm

Source: [OG AFS Panel v101](releases/v101/OG_AFS_Panel_v101.lua)

Previous release: [OG AFS Panel v100](releases/v100/OG_AFS_Panel_v100.lua)

Version loader: [loader_v101.lua](loader_v101.lua)

V101 builds on V100's overhead positioning and automatic rejoin. It equips slot 5, casts Palm Rotation with X on a cooldown, and continues the E -> R -> F rotation. It accumulates observed Broli HP loss until at least **200 damage** is confirmed.

When the threshold is reached, the worker stops the overhead hold, moves the unanchored character beside the live boss, and waits for Broli to defeat the character. After the server produces a new living character, the controller rejoins and starts a fresh overhead positioning sequence. The new character's CFrame is set again, so the downward-facing orientation is not assumed to persist across respawns.

The death-reset step is best-effort. It depends on the client-side position change being accepted by the server and Broli actually dealing lethal damage. If the game rejects the move or the boss does not attack, the controller waits rather than silently starting another damage cycle.

### Broly unified auto farm

- Start it from **Kurama tab > Broly Unified Auto Farm**, or from **Broly tab > Start Auto Farm**.
- Requires the player to be in Dimension 2. It does not automatically switch dimensions.
- Uses the native `Workspace.BossArena.ClickBox.Prompt` join flow and confirms arena proximity through `Workspace.BossArena.PlayerSpawn`.
- Reads the arena center dynamically from `Workspace.BossArena.BossSpawn`, lifts to 60 studs above it, and holds the avatar facing straight down.
- Equips slot 5 and sends Palm Rotation X on a 12-second cooldown, alongside the existing E -> R -> F rotation.
- Accumulates decreases in the displayed Broli HP value. The target is 200 total observed damage per life, not 200 damage per individual skill.
- At the target, it teleports beside Broli and waits for a server-recognized player defeat. It then waits for a new character, rejoins, and repeats.
- If Broli dies before the 200-damage target, the existing next-round rejoin flow remains active.
- Manual Stop remains available. Anchoring and CFrame changes are client-side and do not guarantee server acceptance, damage, or immunity.

### V101 procedure

1. Stop all previous OG AFS executions.
2. Run the pinned V101 loader below and confirm the panel header/startup log says **v101**.
3. Enter Dimension 2 with sufficient health, then enable **Broly Unified Auto Farm**.
4. Check for `BROLY V101 EQUIP`, `BROLY V101 PALM ROTATION`, `BROLY V101 DAMAGE SAMPLE`, and `BROLY V101 DEATH RESET` logs.
5. Confirm the server kills the character after the threshold, then check for `BROLY AUTO CONTROLLER: respawn ready`, a new native join confirmation, and a fresh overhead hold.
6. If the character stays alive beside Broli, the server did not complete the reset. Stop the controller and inspect the logs rather than letting it run indefinitely.

```lua
loadstring(game:HttpGet("https://raw.githubusercontent.com/sera-spec/OG-AFS-Scripts/256a4f29ce4be529d361b3a2aa8e78ef895a1425/loader_v101.lua"))()
```

### Pinned V101 loader

[loader_v101.lua](loader_v101.lua)

### v90 verification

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
