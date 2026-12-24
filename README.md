# OG AFS Scripts

Versioned client-side scripts for **Original Anime Fighting Simulator (OG AFS)**.

## Current release: v72

Source: [OG AFS Panel v72](releases/v72/OG_AFS_Panel_v72.lua)

v72 replaces the overlapping +/-3-second event dumps with one compact report per player HP-loss event. Each report captures a focused window from 1.0 second before to 0.55 seconds after damage, then emits at most 12 detail rows plus a short context line.

The report retains:
- Action animation IDs and their timing relative to the HP loss.
- HitPart creation/destruction and nearby Woosh events.
- Ball and Explosion lifecycle events, size milestones, and the nearest controlled Ball sample.
- Ball/HitPart contacts grouped by object instance, with callback count, first/last offsets, minimum center-to-root distance, and contacted body-part names.
- Player HP loss, boss distance, and player/boss positions at the damage event.

Repeated property-change and sample records remain available internally for correlation but are no longer printed individually. The trace automatically stops shortly after player defeat, allowing the final damage-centered report to flush. The trace remains read-only and cannot establish which server-side handler applied damage.

### v72 test procedure

1. Stop any older OG AFS execution, then execute the pinned loader.
2. Confirm the panel header and Logs say **v72**.
3. Enter Dimension 2, let Broli finish loading, and press **Trace AoE 30s**.
4. Do not press **Freeze Broli**. We need the unmodified attack sequence.
5. Let the trace capture damage or player defeat. Avoid moving during the trace where practical.
6. Copy the Logs output. Prioritize:
   - `BROLY AOE DAMAGE REPORT`
   - `BROLY AOE DETAIL`
   - `BROLY AOE TRACE END`

Each BALL-## and HITPART-## ID identifies one object instance for the duration of a trace. Client-side Touched events support contact on that client, but do not prove that contact caused server-side damage. Server-only damage handlers are not visible to this client diagnostic.

## Execute

Use this loader command in the executor:

```lua
loadstring(game:HttpGet("https://raw.githubusercontent.com/sera-spec/OG-AFS-Scripts/main/loader.lua"))()
```

The loader pins the script to immutable source commit:

`e0d09df54f2dcb2ad630a6955fe6896deb3f2971`

## Previous releases

- [OG AFS Panel v71](releases/v71/OG_AFS_Panel_v71.lua)\n- [OG AFS Panel v70](releases/v70/OG_AFS_Panel_v70.lua)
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
