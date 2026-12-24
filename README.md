# OG AFS Scripts

Versioned client-side scripts for **Original Anime Fighting Simulator (OG AFS)**.

## Current release: v73

Source: [OG AFS Panel v73](releases/v73/OG_AFS_Panel_v73.lua)

v73 adds a damage-time geometry snapshot to every HP-loss report. It records up to four active or recently removed Ball objects and four HitParts, including their class, shape, size, position, touch/collision settings, transparency, anchoring, and distance from the player root.

For a uniformly sized `Shape=Ball` Part, the diagnostic calculates the sphere's radius and its minimum geometric gap to the oriented bounding boxes of the character's direct body parts. A negative `minSphereBoxGap` indicates geometric overlap with at least one measured body-part box at the snapshot time. This is geometric evidence only, not proof that the Ball caused server-side damage. Non-spherical or non-uniform objects are reported without a sphere-overlap calculation.

HitPart snapshots include the nearest character body-part center. Existing compact damage-centered reports, animation offsets, lifecycle/contact correlation, and automatic stop after player defeat remain.

### v73 test procedure

1. Stop any older OG AFS execution, then execute the pinned loader.
2. Confirm the panel header and Logs say **v73**.
3. Enter Dimension 2, let Broli finish loading, and press **Trace AoE 30s**.
4. Do not press **Freeze Broli**. Keep the attack sequence unmodified.
5. Let the trace capture damage or player defeat. Avoid moving during the trace where practical.
6. Copy the Logs output. Prioritize:
   - `BROLY AOE DAMAGE REPORT`
   - `BROLY AOE GEOMETRY`
   - `BROLY AOE DETAIL`
   - `BROLY AOE TRACE END`

A negative sphere-to-body-box gap establishes local geometric overlap at the client snapshot. It does not establish which server-side handler applied damage or whether server collision/overlap validation used the same state.

## Execute

Use this loader command in the executor:

```lua
loadstring(game:HttpGet("https://raw.githubusercontent.com/sera-spec/OG-AFS-Scripts/main/loader.lua"))()
```

The loader pins the script to immutable source commit:

`b189a897e3bc4e496d17a2e28718212b7eadf54f`

## Previous releases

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
