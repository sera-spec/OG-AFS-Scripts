# OG AFS Scripts

Versioned client-side scripts for **Original Anime Fighting Simulator (OG AFS)**.

## Current release: v68

Source: [OG AFS Panel v68](releases/v68/OG_AFS_Panel_v68.lua)

v68 adds a 10-second readiness wait before starting the Broli AoE trace. It reports which required object is missing, tolerates a missing Broli Animator while retaining HitPart/HP monitoring, and prints the version in the panel header and Logs. The v67 visible version label and all v66 diagnostics are retained.

v67 adds the visible version label to the panel header and Logs.

v66 narrows the Broli AoE diagnostic trace to the exact `Workspace.MouseIgnore.HitPart` object, based on the v65 test logs.

- Tracks the target HitPart when it already exists or is added directly under `Workspace.MouseIgnore`. Unrelated NPC, mob, crystal, and weapon HitParts are ignored.
- Records creation/observation, CFrame movement, parent/ancestry changes, and destruction.
- Records position relative to the local player and Broli, plus `Size`, `CanTouch`, `CanCollide`, `Transparency`, and `Anchored`, including property changes.
- Listens for `Touched` events involving the local character. This is observational only and does not change collision or guarantee that the engine will report a touch.
- Tracks `Woosh` sounds only when they are descendants of the exact target HitPart.
- Retains Action-priority animation start/stop events and local player health-loss correlation.
- Does not invoke remotes, modify the HitPart, suppress attacks, or provide invulnerability.

### v66 test procedure

1. Enter Dimension 2 and open the Broli tab.
2. Press **Trace AoE 30s**.
3. Optionally press **Freeze Broli 10s** after starting the trace, as in the previous test.
4. Let the trace capture one or more damage events.
5. Copy the Logs tab output. Prioritize lines beginning with `BROLY AOE HITPART`, `BROLY AOE HITPART WOOSH`, `BROLY AOE DAMAGE CORRELATION`, and `BROLY AOE RECENT HITPART`.

The key unanswered question is whether the observed HitPart physically contacts the character or is only a visual/positional effect. A logged `Touched` event would support contact, but absence of that event would not by itself prove that the part is unrelated to damage.

## Execute

Use this single loader command in the executor:

```lua
loadstring(game:HttpGet("https://raw.githubusercontent.com/sera-spec/OG-AFS-Scripts/main/loader.lua"))()
```

The loader pins the script to immutable source commit:

`4216da88ad76f9876bc7d8e6d2e9fc02b182e9a2`

## Previous releases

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
