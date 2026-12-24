# OG AFS Scripts

Versioned client-side scripts for **Original Anime Fighting Simulator (OG AFS)**.

## Current release: v70

Source: [OG AFS Panel v70](releases/v70/OG_AFS_Panel_v70.lua)

v70 adds a read-only `Touched` observer for `Workspace.MouseIgnore.Ball`, synchronous Ball/contact-part/player-root position snapshots, aggregated contact logs, controlled size/transparency sampling, 50/100/150/200 size milestones, and Ball-specific HP correlation. It retains v69's HitPart, animation, Blast, HitBox, Explosion, and +/-3-second damage-window diagnostics, plus v68's trace readiness wait and visible version indicator.

v67 adds the visible version label to the panel header and Logs.

v66 narrows the Broli AoE diagnostic trace to the exact `Workspace.MouseIgnore.HitPart` object, based on the v65 test logs.

- Tracks the target HitPart when it already exists or is added directly under `Workspace.MouseIgnore`. Unrelated NPC, mob, crystal, and weapon HitParts are ignored.
- Records creation/observation, CFrame movement, parent/ancestry changes, and destruction.
- Records position relative to the local player and Broli, plus `Size`, `CanTouch`, `CanCollide`, `Transparency`, and `Anchored`, including property changes.
- Listens for `Touched` events involving the local character. This is observational only and does not change collision or guarantee that the engine will report a touch.
- Tracks `Woosh` sounds only when they are descendants of the exact target HitPart.
- Retains Action-priority animation start/stop events and local player health-loss correlation.
- Does not invoke remotes, modify the HitPart, suppress attacks, or provide invulnerability.

### v70 test procedure

1. Stop any older OG AFS execution, then execute the pinned loader.
2. Confirm the panel header and Logs say **v70**.
3. Enter Dimension 2, let Broli finish loading, and press **Trace AoE 30s**.
4. Do not press **Freeze Broli** during this test. We need the unmodified attack sequence.
5. Let the trace capture one or more HP-loss events.
6. Copy the Logs output. Prioritize `BROLY AOE BALL WATCH START`, `BROLY AOE BALL CONTACT AGGREGATE`, `size milestone`, `BROLY AOE RECENT BALL`, and `BROLY AOE DAMAGE +/-3s WINDOW`.

The trace is observational only. It does not invoke remotes, modify hitboxes, suppress attacks, or provide invulnerability.

The key unanswered question is whether `MouseIgnore.Ball` contact events consistently coincide with HP loss, and whether the separate `HitPart` contacts are part of the same attack or a different attack. A client-side `Touched` event supports physical contact on that client, but does not by itself prove that contact caused server-side damage.

## Execute

Use this single loader command in the executor:

```lua
loadstring(game:HttpGet("https://raw.githubusercontent.com/sera-spec/OG-AFS-Scripts/main/loader.lua"))()
```

The loader pins the script to immutable source commit:

`6a1e470f962e30c04b775d5b09e5ecafb169d137`

## Previous releases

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
