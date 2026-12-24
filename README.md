# OG AFS Scripts

Versioned client-side scripts for **Original Anime Fighting Simulator (OG AFS)**.

## Current release: v99 overhead E/R/F farm

Source: [OG AFS Panel v99](releases/v99/OG_AFS_Panel_v99.lua)

Previous V97 original upload retained: [OG AFS Panel v97](releases/OG_AFS_Panel_v97.lua)

Version loader: [loader_v99.lua](loader_v99.lua)

V99 is the continuous overhead E/R/F build. It preserves the V98 native join and verified lift, then switches to a fixed CFrame hold at **60 studs above BossSpawn**, with the avatar facing straight down. The character is intentionally anchored during the attack loop, and the script reasserts the overhead position and facing between skill inputs to resist knockback.

HP monitoring begins before centering and lift. The run stops at 60% of starting HP, if horizontal displacement exceeds 35 studs, vertical displacement exceeds 25 studs, if character/dimension/boss checks fail, or when Stop is pressed. On stop, the original Anchored state is restored and velocities are zeroed. Automatic rejoin is disabled.

Anchoring and CFrame updates are client-side operations. This does not guarantee server-side positioning, damage immunity, or that the game will accept every skill while anchored. Verify replication and attack damage before treating this as a reliable farm.

### Broly unified auto farm

- Start it from **Kurama tab > Broly Unified Auto Farm**, or from **Broly tab > Start Auto Farm**.
- Requires the player to be in Dimension 2. It does not automatically switch dimensions.
- Prefers the observed `Workspace.BossArena.ClickBox.Prompt` native join prompt. It approaches the ClickBox, sends the normal E interaction, then uses `fireproximityprompt` only as a fallback when available.
- Confirms joining only after the player is within the verified `Workspace.BossArena.PlayerSpawn` proximity range. It does not equip slot 5.
- Reads the arena center dynamically from `Workspace.BossArena.BossSpawn`. The target height is 60 studs above that part's Y coordinate.
- Uses the verified mass-scaled `ApplyImpulse` lift with a 1-stud capture window. After capture, V99 anchors the avatar at BossSpawn+60 and faces directly down. It reasserts the fixed overhead CFrame between inputs and records root/character Anchored changes.
- V99 sets `brolySkillsEnabled = true` and continuously repeats E -> R -> F at the existing 0.45-second inter-key gap. No X/Palm or slot-equip input is sent.
- Reads Broli's displayed HP after each cast. V99 disables automatic rejoin after the current Broli is defeated.
- If a farm worker aborts for any reason other than a confirmed boss defeat/disappearance, the controller disarms. Restart it manually after checking the failure; it does not relaunch or rejoin automatically.
- Temporary force/orientation objects are destroyed on stop, failure, defeat, or character replacement.
- Kurama Unified Auto Boss Farm and Broly Unified Auto Farm are mutually exclusive.

### Important constraints

- The automatic controller does not change dimensions. Enter Dimension 2 before enabling it.
- If the arena's `BossSpawn` horizontal move is rejected, the controller suspends. It also suspends after a post-start farm worker failure instead of relaunching.
- `ApplyImpulse`, `VectorForce`, and executor key input are client-side operations. The second account must verify that the lift and attacks replicate. A local log alone does not prove the server accepted the movement or damage.
- The script does not guarantee damage immunity or that every E/R/F cast will damage Broli. The logs report confirmed HP changes when the displayed HP source is readable.

### V99 overhead E/R/F procedure

1. Stop all previous OG AFS executions before running V99.
2. Run the pinned V99 loader below and confirm the panel header/startup log say **v99**.
3. Enter Dimension 2 with health near full, then start **Broly Unified Auto Farm** from the Kurama tab or **Start Auto Farm** from the Broly tab.
4. Do not touch movement controls. Keep other character-moving scripts disabled.
5. V99 lifts to BossSpawn+60, anchors the avatar facing straight down, then continuously cycles E -> R -> F.
6. Save the log from `BROLY V99 OVERHEAD HOLD START` onward, especially `BROLY AUTO FARM HIT/NO DAMAGE`, `BROLY ROOT ANCHORED CHANGE`, `BROLY V99 HOLD SAMPLE`, `BROLY PLAYER DAMAGE EVENT`, and `BROLY V99 HP SAFETY STOP`.
7. Stop with **Stop Auto Farm** when needed. The script also stops at the 60% starting-HP floor or another safety failure.
8. Stopping restores the original Anchored state and zeros assembly velocities. Do not manually anchor/unanchor the character.

### v90 verification

V87 should pass the previous v86 failure point and log `BROLY AUTO CONTROLLER FIRST TICK RESULT` with the player's `PlayerSpawn` distance and live-Broli status. If outside the arena, it should proceed to `BROLY JOIN ATTEMPT ENTERED` and `BROLY JOIN APPROACH`. A `TICK ERROR`, `FATAL ERROR`, or `SCHEDULE ERROR` line still identifies any later failing stage.

## Execute

Use the version-specific pinned loader:

```lua
loadstring(game:HttpGet("https://raw.githubusercontent.com/sera-spec/OG-AFS-Scripts/045a1d3fd6d438d9f91309fb2d0d21ba6f7f3545/loader_v99.lua"))()
```

The V99 loader uses immutable source commit:

1a016f480b8b9f1e7218dba4cd7e68557cdbee98

The default `loader.lua` also points to v99. Use `loader_v99.lua` to avoid stale executor caches.

## Previous releases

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
