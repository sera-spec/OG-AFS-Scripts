# OG AFS Scripts

Versioned client-side scripts for **Original Anime Fighting Simulator (OG AFS)**.

## Current release: v102 Palm melee + camera-aim farm

Source: [OG AFS Panel v102](releases/v102/OG_AFS_Panel_v102.lua)

Previous release: [OG AFS Panel v101](releases/v101/OG_AFS_Panel_v101.lua)

Version loader: [loader_v102.lua](loader_v102.lua)

V102 keeps V101's 200-damage-per-life threshold, death-reset attempt, respawn detection, and automatic arena rejoin. It corrects Palm Rotation X by treating it as a melee skill instead of casting it from overhead.

When X becomes available, the controller temporarily unanchors the character, moves within approximately 4 studs of live Broli, faces the boss, sends X, and waits for the configured cast delay. It then returns to the overhead position, re-anchors, and resumes E -> R -> F. Palm damage observed during the cast is added to the same 200-damage total.

V102 also takes control of the local camera during the farm. It uses a Scriptable camera aimed at Broli's live root and refreshes the view during the overhead hold and melee cast. The original camera type, subject, CFrame, and focus are restored when the loop stops.

Camera and character movement are client-side. A sent X key does not prove the server accepted the skill, and a local camera lock does not guarantee the game's server-side targeting or damage validation.

### Broly unified auto farm

- Start it from **Kurama tab > Broly Unified Auto Farm**, or from **Broly tab > Start Auto Farm**.
- Requires the player to be in Dimension 2. It does not automatically switch dimensions.
- Uses the native `Workspace.BossArena.ClickBox.Prompt` join flow and confirms arena proximity through `Workspace.BossArena.PlayerSpawn`.
- Reads the arena center dynamically from `Workspace.BossArena.BossSpawn`, lifts to 60 studs above it, and holds the avatar facing the live Broli root.
- Keeps E -> R -> F in the anchored overhead position.
- When X is ready, moves to melee range, faces Broli, sends Palm Rotation, waits for the cast delay, then restores overhead positioning.
- Tracks the camera independently of avatar orientation and restores the original camera settings on stop.
- Accumulates decreases in the displayed Broli HP value. The target is 200 total observed damage per life, including damage observed after Palm Rotation.
- At the target, it teleports beside Broli and waits for a server-recognized player defeat. It then waits for a new character, rejoins, and repeats.
- If Broli dies before the 200-damage target, the existing next-round rejoin flow remains active.
- Manual Stop remains available. Client-side CFrame changes do not guarantee server acceptance, damage, or immunity.

### V102 procedure

1. Stop all previous OG AFS executions.
2. Run the pinned V102 loader below and confirm the loader reports **v102**.
3. Enter Dimension 2 with sufficient health, then enable **Broly Unified Auto Farm**.
4. Check for `BROLY V102 CAMERA AIM`, `BROLY V102 PALM MELEE APPROACH`, `BROLY V102 PALM MELEE CAST`, `BROLY V102 PALM RESULT`, and `BROLY V102 PALM RETURN`.
5. Confirm that the camera centers Broli during the overhead loop and that X is sent only after the melee approach.
6. Check that E/R/F resumes overhead after Palm Rotation. The 200-damage death-reset and rejoin flow should remain unchanged.

```lua
loadstring(game:HttpGet("https://raw.githubusercontent.com/sera-spec/OG-AFS-Scripts/fc23ccbcca3805d4c2686688d981cbe1cafb8431/loader_v102.lua"))()
```

### Pinned V102 loader

[loader_v102.lua](loader_v102.lua)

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
