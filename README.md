# OG AFS Scripts

Versioned client-side scripts for **Original Anime Fighting Simulator (OG AFS)**.

## Current release: v71

Source: [OG AFS Panel v71](releases/v71/OG_AFS_Panel_v71.lua)

v71 assigns stable per-trace IDs to every observed Ball and HitPart instance. Raw local-character contact timestamps are retained internally, but repeated touch callbacks are summarized by object ID and contacted body part instead of producing a line for every callback.

For each HP-loss event, the delayed +/-3-second timeline combines:
- Action animation start/stop events.
- Ball, HitPart, HitBox, Blast, and Explosion lifecycle/property events.
- Grouped Ball and HitPart contacts, including instance ID, body part, callback count, first/last time relative to damage, and minimum center-to-root/contact distances.

v70's controlled Ball size/transparency sampling, movement samples, and 50/100/150/200 size milestones remain unchanged. v68's trace readiness wait and visible version label are retained.

### v71 test procedure

1. Stop any older OG AFS execution, then execute the pinned loader.
2. Confirm the panel header and Logs say **v71**.
3. Enter Dimension 2, let Broli finish loading, and press **Trace AoE 30s**.
4. Do not press **Freeze Broli**. We need the unmodified attack sequence.
5. Let the trace capture one or more HP-loss events. Avoid moving during the trace where practical, so object-to-player distances are easier to interpret.
6. Copy the Logs output. Prioritize:
   - BROLY AOE HITPART lines containing id=HITPART-##
   - BROLY AOE TARGET lines containing id=BALL-## or id=EXPLOSION-##
   - BROLY AOE RECENT CONTACT
   - BROLY AOE BALL CONTACT AGGREGATE
   - BROLY AOE DAMAGE +/-3s WINDOW

Each BALL-## and HITPART-## ID identifies one object instance for the duration of a trace. Contact rows are grouped by instance and body part to reduce output volume while preserving timing. A client-side Touched event supports contact on that client, but does not prove that contact caused server-side damage. Server-only damage handlers are not visible to this client diagnostic.

## Execute

Use this loader command in the executor:

```lua
loadstring(game:HttpGet("https://raw.githubusercontent.com/sera-spec/OG-AFS-Scripts/main/loader.lua"))()
```

The loader pins the script to immutable source commit:

`f4267115997cdc3b06b81d2e901be093ecaaf13c`

## Previous releases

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
