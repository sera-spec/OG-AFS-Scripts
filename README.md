# OG AFS Scripts

Versioned client-side scripts for **Original Anime Fighting Simulator (OG AFS)**.

## Independent Demon reconnaissance

The Demon project starts from a separate, standalone diagnostic source. It does not import the Broly panel or any previous combat controller. **Demon Recon v1 is read-only:** it inventories Demon/BossArena Humanoid models, arena/spawn/join objects, named geometry, prompts, remotes, attributes, animation tracks, and 30 seconds of live player/boss telemetry. It does not move the player, freeze the boss, activate prompts, fire remotes, or use combat skills.

- Source: [OG AFS Demon Recon v1](demon/recon/v1/OG_AFS_Demon_Recon_v1.lua)
- Pinned loader: [Demon Recon loader v1](demon/recon/loader_v1.lua)

Run the standalone diagnostic:

```lua
loadstring(game:HttpGet("https://raw.githubusercontent.com/sera-spec/OG-AFS-Scripts/8752009bfd8eb58a5ea47fd2f0d8e4194a0dc891/demon/recon/loader_v1.lua"))()
```

Press **FULL SCAN** first. Keep the Demon present and press **WATCH 30S** to capture movement and health telemetry. Then press **COPY REPORT** and send the output back for analysis.


## Current release: V123 Stationary Launch Offset Fix

**V123 contains four tabs: Kurama, Broly, Fruits, and Logs.** It retains V122's stationary launch and removes the incorrect 180-stud BossSpawn offset cap that blocked valid PlayerSpawn positions.

- Source: [OG AFS Panel V122 Stationary Launch](releases/v123/OG_AFS_Panel_v123.lua)
- Version loader: [loader_v123.lua](loader_v122.lua)
- Previous release: [OG AFS Panel V121 Palm Opener Fix](releases/v121/OG_AFS_Panel_v121.lua)
- Previous Palm release: [OG AFS Panel V120 Palm Damage Reset](releases/v120/OG_AFS_Panel_v120.lua)
- Previous skill-anchor release: [OG AFS Panel V119 Skill-Anchor Hold](releases/v119/OG_AFS_Panel_v119.lua)
- Previous Safe-Distance release: [OG AFS Panel V118 Safe-Distance](releases/v118/OG_AFS_Panel_v118.lua)
- Previous physics build: [OG AFS Panel V117 Physics Hold](releases/v117/OG_AFS_Panel_v117.lua)
- Previous focused build: [OG AFS Panel V116 Focused](releases/v116/OG_AFS_Panel_v116.lua)

### Included features

- **Kurama:** unified join/fight/repeat controller, Palm Rotation, aerial E/R/F burst, cooldown detection, session metrics, and join/power scans.
- **Broly:** Auto Farm, 200 Damage + Reset and Normal modes, automatic join/rejoin, overhead E/R/F/T rotation, Palm X in both modes, compact boss-status scan, and player HP/damage logs.
- **Broly Safe-Distance changes:** V123 keeps the player's current X/Z position during lift setup. It validates at least 150 live horizontal studs from Broli immediately before launch and again after stabilization. It never uses Humanoid MoveTo or a moving clearance-ring target for lift positioning. BossSpawn offset is logged for diagnostics only and is not used as an artificial maximum, because valid PlayerSpawn positions can be more than 180 studs from BossSpawn. If live Broli clearance is below 150 studs, it blocks the lift instead of walking. The controller skips the ineffective client-only Broli freeze. The overhead hold uses ApplyImpulse plus VectorForce while the character is unanchored.
- **Damage Reset mode:** rotates overhead E, R, F, then T and uses Palm Rotation X whenever its cooldown is ready. It runs one full overhead E/R/F/T cycle before the first Palm attempt. After a missed melee approach it retargets Broli's current position up to three times, then waits six seconds before retrying instead of repeatedly interrupting the skill loop. Damage from Palm X contributes to the same 200-damage counter. Palm uses a close melee approach and returns to overhead hold after its cast/cooldown window, so this mode intentionally accepts brief close-range exposure in exchange for faster damage. At 200 confirmed damage, it performs the existing grounded Humanoid death-reset approach.
- **Skill-anchor handling:** if a skill temporarily anchors the player's HumanoidRootPart, V119 pauses VectorForce without stopping the worker. It continues validating horizontal and vertical drift, and resumes VectorForce after the game unanchors the character.
- **Normal mode:** retains the verified grounded Palm X approach. The unanchored physics hold is re-enabled to recover overhead afterward, with stronger horizontal recovery and additional horizontal-force telemetry.
- **Fruits:** automatic collection, one-time collection, nearest-fruit teleport, scan, interval, and maximum-distance settings.
- **Logs:** session output, copy and clear controls, and quick Kurama/Broly/Fruit/join scans.

The old Broly model/interaction/arena-geometry reconnaissance, deep AoE trace, damage-surface inventory, and standalone local-freeze, idle-hold, replication, nudge, and vertical-lift experiments remain removed. Training, quests, cases, dimension travel, ESP, graphics optimizer, and spawned-mob grinder systems are not included. Fruit collection pauses while Kurama or Broly automation owns character movement.

**Physics limitation:** An unanchored VectorForce cannot guarantee immunity from server-side attacks or guarantee that the game accepts every client physics update. Palm X intentionally moves close to Broli in Damage Reset mode, which increases exposure to boss attacks. If the game leaves the character anchored at an unsafe position, the drift checks can still stop the worker. V122 has static source and loader verification only; it has not been runtime-tested in Roblox.

### Run V123 Stationary Launch Offset Fix

1. Stop any older OG AFS execution.
2. Run the pinned V121 loader below.
3. Use the four navigation tabs. The default panel opens on Kurama.

```lua
loadstring(game:HttpGet("https://raw.githubusercontent.com/sera-spec/OG-AFS-Scripts/1ccb4a56d05c7c2eda77ed9f6e35eaf20ffd2b84/loader_v123.lua"))()
```

The default `loader.lua` also points to V123 Stationary Launch Offset Fix. V122 is retained as the previous stationary-launch release. To use V120's original Palm behavior, run the pinned [V120 loader](loader_v120.lua).

## Previous releases

- [OG AFS Panel V123 Stationary Launch Offset Fix](releases/v123/OG_AFS_Panel_v123.lua)
- [OG AFS Panel V122 Stationary Launch](releases/v122/OG_AFS_Panel_v122.lua)
- [OG AFS Panel V121 Palm Opener Fix](releases/v121/OG_AFS_Panel_v121.lua)
- [OG AFS Panel V120 Palm Damage Reset](releases/v120/OG_AFS_Panel_v120.lua)
- [OG AFS Panel V119 Skill-Anchor Hold](releases/v119/OG_AFS_Panel_v119.lua)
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
