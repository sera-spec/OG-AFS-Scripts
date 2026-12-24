# OG AFS Scripts

Versioned client-side scripts for **Original Anime Fighting Simulator (OG AFS)**.

## Current release: v100 auto-rejoining overhead E/R/F farm

Source: [OG AFS Panel v100](releases/v100/OG_AFS_Panel_v100.lua)

Previous V97 original upload retained: [OG AFS Panel v97](releases/OG_AFS_Panel_v97.lua)

Version loader: [loader_v100.lua](loader_v100.lua)

V100 is the continuous overhead E/R/F build. It preserves the V99 lift to **60 studs above BossSpawn**, then anchors the avatar facing straight down and reasserts the overhead position between skill inputs. It continuously cycles E -> R -> F.

There is **no HP-percentage stop**. Damage monitoring remains active from before centering and lift, but the loop stops only on player death, boss completion, manual Stop, or existing character, dimension, boss, and position validation failures.

Automatic rejoin is enabled. After player death, the controller waits for a new living character and rejoins Dimension 2's boss arena. After Broli is defeated, it requests the next round. Failed next-round join attempts retain their pending state and retry with a three-second cooldown. Automatic rejoin depends on the game's native ClickBox prompt and arena flow.

Anchoring and CFrame updates are client-side operations. This does not guarantee server-side positioning, damage immunity, or that the game will accept every skill while anchored. The HP monitor records damage; removing the percentage cutoff means the character can die before the controller can recover.

### Broly unified auto farm

- Start it from **Kurama tab > Broly Unified Auto Farm**, or from **Broly tab > Start Auto Farm**.
- Requires the player to be in Dimension 2. It does not automatically switch dimensions.
- Prefers the observed `Workspace.BossArena.ClickBox.Prompt` native join prompt. It approaches the ClickBox, sends the normal E interaction, then uses `fireproximityprompt` only as a fallback when available.
- Confirms joining only after the player is within the verified `Workspace.BossArena.PlayerSpawn` proximity range. It does not equip slot 5.
- Reads the arena center dynamically from `Workspace.BossArena.BossSpawn`. The target height is 60 studs above that part's Y coordinate.
- Uses the verified mass-scaled `ApplyImpulse` lift with a 1-stud capture window. After capture, V99 anchors the avatar at BossSpawn+60 and faces directly down. It reasserts the fixed overhead CFrame between inputs and records root/character Anchored changes.
- V100 sets `brolySkillsEnabled = true` and continuously repeats E -> R -> F at the existing 0.45-second inter-key gap. No X/Palm or slot-equip input is sent.
- Reads Broli's displayed HP after each cast. V100 automatically rejoins after boss defeat or player respawn.
- If a farm worker aborts for any reason other than a confirmed boss defeat/disappearance, the controller disarms. Restart it manually after checking the failure; it does not relaunch or rejoin automatically.
- Temporary force/orientation objects are destroyed on stop, failure, defeat, or character replacement.
- Kurama Unified Auto Boss Farm and Broly Unified Auto Farm are mutually exclusive.

### Important constraints

- The automatic controller does not change dimensions. Enter Dimension 2 before enabling it.
- If the arena's `BossSpawn` horizontal move is rejected, the controller suspends. It also suspends after a post-start farm worker failure instead of relaunching.
- `ApplyImpulse`, `VectorForce`, and executor key input are client-side operations. The second account must verify that the lift and attacks replicate. A local log alone does not prove the server accepted the movement or damage.
- The script does not guarantee damage immunity or that every E/R/F cast will damage Broli. The logs report confirmed HP changes when the displayed HP source is readable.

### V100 auto-rejoin overhead E/R/F procedure

1. Stop all previous OG AFS executions before running V100.
2. Run the pinned V100 loader below and confirm the panel header/startup log say **v100**.
3. Enter Dimension 2 with health near full, then start **Broly Unified Auto Farm** from the Kurama tab or **Start Auto Farm** from the Broly tab.
4. Do not touch movement controls. Keep other character-moving scripts disabled.
5. V99 lifts to BossSpawn+60, anchors the avatar facing straight down, then continuously cycles E -> R -> F.
6. Save logs containing `BROLY V100 HP MONITOR`, `BROLY AUTO FARM HIT/NO DAMAGE`, `BROLY ROOT ANCHORED CHANGE`, `BROLY PLAYER DAMAGE EVENT`, `BROLY AUTO CONTROLLER: respawn ready`, and `BROLY AUTO CONTROLLER: next-round join confirmed`.
7. The script no longer stops at an HP percentage. It stops if you die, the boss is defeated, a position/character/dimension safety check fails, or you press Stop.
8. After death or boss defeat, let the controller rejoin. Stopping manually restores the original Anchored state and zeros assembly velocities.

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
