# OG AFS Scripts

Versioned client-side scripts for **Original Anime Fighting Simulator (OG AFS)**.

## Current release: V119 Skill-Anchor Hold

**V119 contains four tabs: Kurama, Broly, Fruits, and Logs.** It builds on V118's safe launch clearance and corrects the skill-cast anchoring failure shown in V118 runtime logs.

- Source: [OG AFS Panel V119 Skill-Anchor Hold](releases/v119/OG_AFS_Panel_v119.lua)
- Version loader: [loader_v119.lua](loader_v119.lua)
- Previous release: [OG AFS Panel V118 Safe-Distance](releases/v118/OG_AFS_Panel_v118.lua)
- Previous physics build: [OG AFS Panel V117 Physics Hold](releases/v117/OG_AFS_Panel_v117.lua)
- Previous focused build: [OG AFS Panel V116 Focused](releases/v116/OG_AFS_Panel_v116.lua)

### Included features

- **Kurama:** unified join/fight/repeat controller, Palm Rotation, aerial E/R/F burst, cooldown detection, session metrics, and join/power scans.
- **Broly:** Auto Farm, 200 Damage + Reset and Normal modes, automatic join/rejoin, overhead E/R/F/T rotation, Palm X in Normal mode, compact boss-status scan, and player HP/damage logs.
- **Broly Safe-Distance changes:** launch-point clearance is at least 150 horizontal studs from live Broli and never closer than the player's initial live-boss distance. Launch positioning uses Humanoid MoveTo. The controller skips the ineffective client-only Broli freeze. The overhead hold uses ApplyImpulse plus VectorForce while the character is unanchored.
- **Damage Reset mode:** rotates overhead E, R, F, then T until 200 confirmed boss damage, then performs the existing grounded Humanoid death-reset approach. Palm X is disabled in this mode to avoid dropping the player into close range during the overhead damage phase.
- **Skill-anchor handling:** if a skill temporarily anchors the player's HumanoidRootPart, V119 pauses VectorForce without stopping the worker. It continues validating horizontal and vertical drift, and resumes VectorForce after the game unanchors the character.
- **Normal mode:** retains the grounded Palm X approach. The unanchored physics hold is re-enabled to recover overhead afterward, with stronger horizontal recovery and additional horizontal-force telemetry.
- **Fruits:** automatic collection, one-time collection, nearest-fruit teleport, scan, interval, and maximum-distance settings.
- **Logs:** session output, copy and clear controls, and quick Kurama/Broly/Fruit/join scans.

The old Broly model/interaction/arena-geometry reconnaissance, deep AoE trace, damage-surface inventory, and standalone local-freeze, idle-hold, replication, nudge, and vertical-lift experiments remain removed. Training, quests, cases, dimension travel, ESP, graphics optimizer, and spawned-mob grinder systems are not included. Fruit collection pauses while Kurama or Broly automation owns character movement.

**Physics limitation:** An unanchored VectorForce keeps the character in the normal physics simulation path, but it cannot guarantee immunity from server-side attacks or guarantee that the game accepts every client physics update. If the game leaves the character anchored at an unsafe position, V119's drift checks can still stop the worker. V119 has static source and loader verification only; it has not been runtime-tested in Roblox.

### Run V119 Skill-Anchor Hold

1. Stop any older OG AFS execution.
2. Run the pinned V119 loader below.
3. Use the four navigation tabs. The default panel opens on Kurama.

```lua
loadstring(game:HttpGet("https://raw.githubusercontent.com/sera-spec/OG-AFS-Scripts/53eba4fe17ce44de345068789963d6d6591d4390/loader_v119.lua"))()
```

The default `loader.lua` also points to V119 Skill-Anchor Hold. To use the previous Safe-Distance build, run the pinned [V118 loader](loader_v118.lua).

## Previous releases

- [OG AFS Panel V118 Safe-Distance](releases/v118/OG_AFS_Panel_v118.lua)
- [OG AFS Panel V117 Physics Hold](releases/v117/OG_AFS_Panel_v117.lua)
- [OG AFS Panel V116 Focused](releases/v116/OG_AFS_Panel_v116.lua)
- [OG AFS Panel V115 Lite](releases/v115/OG_AFS_Panel_v115.lua)
- [OG AFS Panel V114](releases/v114/OG_AFS_Panel_v114.lua)
- [OG AFS Panel V113](releases/v113/OG_AFS_Panel_v113.lua)
- [OG AFS Panel V112](releases/v112/OG_AFS_Panel_v112.lua)
- [OG AFS Panel V111](releases/v111/OG_AFS_Panel_v111.lua)
- [OG AFS Panel V110](releases/v110/OG_AFS_Panel_v110.lua)
- [OG AFS Panel V109](releases/v109/OG_AFS_Panel_v109.lua)
- [OG AFS Panel V108](releases/v108/OG_AFS_Panel_v108.lua)
- [OG AFS Panel V107](releases/v107/OG_AFS_Panel_v107.lua)

Older releases: [V99](releases/v99/OG_AFS_Panel_v99.lua), [V98](releases/v98/OG_AFS_Panel_v98.lua), [V97](releases/v97/OG_AFS_Panel_v97.lua), [V96](releases/v96/OG_AFS_Panel_v96.lua), [V95](releases/v95/OG_AFS_Panel_v95.lua), [V94](releases/v94/OG_AFS_Panel_v94.lua), [V93](releases/v93/OG_AFS_Panel_v93.lua), [V86](releases/v86/OG_AFS_Panel_v86.lua), [V85](releases/v85/OG_AFS_Panel_v85.lua), [V84](releases/v84/OG_AFS_Panel_v84.lua), [V83](releases/v83/OG_AFS_Panel_v83.lua), [V82](releases/v82/OG_AFS_Panel_v82.lua), [V81](releases/v81/OG_AFS_Panel_v81.lua), [V79](releases/v79/OG_AFS_Panel_v79.lua), and [V73](releases/v73/OG_AFS_Panel_v73.lua).

## Notes

- Stop an older OG AFS script execution before starting a new version.
- The loader reports download, compilation, and runtime errors.
- Hosting the script remotely does not reduce the amount of Lua code the executor must compile.
- The repository is public. Never place Roblox session cookies, passwords, access tokens, or other secrets in it.
