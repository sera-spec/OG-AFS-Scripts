# OG AFS Scripts

Versioned client-side scripts for **Original Anime Fighting Simulator (OG AFS)**.

## Current release: v96

Source: [OG AFS Panel v96](releases/v96/OG_AFS_Panel_v96.lua)

Version loader: [loader_v96.lua](loader_v96.lua)

v96 tightens the lift capture window from 5 studs to 1 stud and changes the vertical PD hold to track the requested `BossSpawn.Y + height` target rather than the position reached at capture. It adds read-only `Anchored` observers for every character BasePart and correlates root/part transitions with the latest E/R/F input, method, phase, and elapsed time. It does not force parts to unanchor or bypass game-controlled state changes.

### Broly unified auto farm

- Start it from **Kurama tab > Broly Unified Auto Farm**, or from **Broly tab > Start Auto Farm**.
- Requires the player to be in Dimension 2. It does not automatically switch dimensions.
- Prefers the observed `Workspace.BossArena.ClickBox.Prompt` native join prompt. It approaches the ClickBox, sends the normal E interaction, then uses `fireproximityprompt` only as a fallback when available.
- Confirms joining only after the player is within the verified `Workspace.BossArena.PlayerSpawn` proximity range. It does not equip slot 5.
- Reads the arena center dynamically from `Workspace.BossArena.BossSpawn`. The target height is 60 studs above that part's Y coordinate.
- Uses a single horizontal center request, a mass-scaled `ApplyImpulse` for vertical lift with a 1-stud capture window, and a bounded PD-controlled world-relative `VectorForce` that corrects toward the requested target height. `AlignOrientation` keeps the avatar upright. Read-only observers track `Anchored` changes on the root and other character parts and correlate them with the most recent E/R/F input.
- Repeats E -> R -> F only. No X/Palm or slot-equip input is sent.
- Reads Broli's displayed HP after casts. When HP reaches zero or the boss model changes/disappears, the farm stops its current worker and the outer controller waits/rejoins for the next round.
- If a farm worker aborts for any reason other than a confirmed boss defeat/disappearance, the controller disarms. Restart it manually after checking the failure; it does not relaunch or rejoin automatically.
- Temporary force/orientation objects are destroyed on stop, failure, defeat, or character replacement.
- Kurama Unified Auto Boss Farm and Broly Unified Auto Farm are mutually exclusive.

### Important constraints

- The automatic controller does not change dimensions. Enter Dimension 2 before enabling it.
- If the arena's `BossSpawn` horizontal move is rejected, the controller suspends. It also suspends after a post-start farm worker failure instead of relaunching.
- `ApplyImpulse`, `VectorForce`, and executor key input are client-side operations. The second account must verify that the lift and attacks replicate. A local log alone does not prove the server accepted the movement or damage.
- The script does not guarantee damage immunity or that every E/R/F cast will damage Broli. The logs report confirmed HP changes when the displayed HP source is readable.

### First test procedure

1. Stop the previous OG AFS execution and run the pinned v96 loader below.
2. Confirm the panel header and startup log say **v96**.
3. Enter Dimension 2. Enable **Broly Unified Auto Farm** in the Kurama tab.
4. Watch for `BROLY AUTO FARM HOLD SAMPLE`, `BROLY ROOT ANCHORED CHANGE`, and `BROLY CHARACTER PART ANCHORED CHANGE`.
5. Confirm the hold sample's `targetY` matches the requested BossSpawn+60 height, and that `error` trends toward zero.
6. If anchoring recurs, capture the first root/part transition including `lastInput`, `inputPhase`, `inputMethod`, and `sinceInput`. Do not manually unanchor parts.
7. Use **Stop Auto Farm** or switch off the Kurama-tab toggle to stop the controller.

### v90 verification

V87 should pass the previous v86 failure point and log `BROLY AUTO CONTROLLER FIRST TICK RESULT` with the player's `PlayerSpawn` distance and live-Broli status. If outside the arena, it should proceed to `BROLY JOIN ATTEMPT ENTERED` and `BROLY JOIN APPROACH`. A `TICK ERROR`, `FATAL ERROR`, or `SCHEDULE ERROR` line still identifies any later failing stage.

## Execute

Use the version-specific pinned loader:

```lua
loadstring(game:HttpGet("https://raw.githubusercontent.com/sera-spec/OG-AFS-Scripts/0b5f4a8acd37c18f848562eefb00708f6a672e9e/loader_v96.lua"))()
```

The pinned loader uses immutable source commit:

ef14dc31b79856c3e169cbdc14e616b85f56c1c5

The default `loader.lua` also points to v96. Use `loader_v96.lua` to avoid stale executor caches.

## Previous releases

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
