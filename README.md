# OG AFS Scripts

Versioned client-side scripts for **Original Anime Fighting Simulator (OG AFS)**.

## Current release: v84

Source: [OG AFS Panel v84](releases/v84/OG_AFS_Panel_v84.lua)

v84 replaces the v83 constraint-based Broly position hold after the avatar repeatedly fell or was snapped away from the elevated target. The new farm uses a mass-scaled `ApplyImpulse` to reach the 250-stud target, then a temporary world-relative `VectorForce` to counter gravity. The character is kept upright, and the old `AlignPosition` hold and upside-down facing frame are removed.

### Broly E/R/F auto farm

- Fixed arena reference: X=-1639.40, Z=-2034.91, base Y=860.15.
- Fixed target: 250 studs above the combat plane, Y=1110.15.
- Repeating inputs: E -> R -> F only. No X/Palm, slot equip, or unknown remotes.
- Uses one horizontal centering request while preserving current Y, then a mass-scaled impulse for the required vertical rise.
- At the apex, a temporary `VectorForce` counters gravity. A temporary `AlignOrientation` holds the character upright. If the old farm left the Humanoid in `FallingDown`, v84 requests the `GettingUp` state before the lift.
- Does not set `Anchored=true`, continuously rewrite CFrame, or directly assign assembly velocity.
- Stops on character replacement/death, leaving Dimension 2, missing Broli/hold objects, anchoring changes, or excessive horizontal/vertical drift.
- Stops and destroys the temporary force/attachment/orientation objects when manually stopped or when a safety check fails.
- The auto controller suspends after unexpected safety failures rather than repeatedly restarting into the same failure.

### Kurama-tab auto-start

The Kurama tab has a separate **Broly Auto Farm** toggle. When enabled, it waits until the player is alive in Dimension 2 and an active `Workspace.BossArena.Broli` model is present, then starts the E/R/F farm. If the player is defeated, it waits for a new character before checking again.

This toggle detects an active Broli. It does **not** activate an unknown portal or perform an unverified join interaction. After a respawn outside Dimension 2, enter the Broli arena again. Kurama Unified Auto Boss Farm and Broly Auto Farm are mutually exclusive.

### First test procedure

1. Stop any older OG AFS execution and run the v84 loader.
2. Confirm the panel header and Logs say **v84**.
3. Enter Dimension 2 and join an active Broli arena normally.
4. In the Kurama tab, enable **Broly Auto Farm**, or use **Start Farm** in the compact Broly tab.
5. Have the second account watch whether the avatar rises to the 250-stud target, remains upright, and stays near the fixed arena center while E -> R -> F repeats.
6. Use **Stop Farm** or disable the Kurama-tab toggle to stop. Send the `BROLY AUTO FARM` LIFT START, IMPULSE, ASCENT, APEX, HOLD START, CAST, CYCLE, HIT/NO DAMAGE, OFF, or ERROR lines.

**Important limitation:** `ApplyImpulse` and `VectorForce` are client-side physics operations. A local log does not prove that the server accepted the movement. A second account must verify replication. This farm is not a damage-immunity feature and may still take Broli damage.

## Execute

Use the version-specific pinned loader:

```lua
loadstring(game:HttpGet("https://raw.githubusercontent.com/sera-spec/OG-AFS-Scripts/main/loader_v84.lua"))()
```

The pinned loader uses immutable source commit:

2b86e5f911ad4a2e28db47150fc73fb1e06fef7a

The default `loader.lua` also points to v84. Use `loader_v84.lua` to avoid stale executor caches.

## Previous releases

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
