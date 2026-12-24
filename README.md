# OG AFS Scripts

Versioned client-side scripts for **Original Anime Fighting Simulator (OG AFS)**.

## Current release: V117 Physics Hold

**V117 contains four tabs: Kurama, Broly, Fruits, and Logs.** It retains the V116 focused feature set and changes Broly's aerial movement so the player is not held overhead by an anchored root and repeated CFrame corrections.

- Source: [OG AFS Panel V117 Physics Hold](releases/v117/OG_AFS_Panel_v117.lua)
- Version loader: [loader_v117.lua](loader_v117.lua)
- Previous focused build: [OG AFS Panel V116 Focused](releases/v116/OG_AFS_Panel_v116.lua)
- Earlier focused build: [OG AFS Panel V115 Lite](releases/v115/OG_AFS_Panel_v115.lua)
- Previous full-panel build: [OG AFS Panel V114](releases/v114/OG_AFS_Panel_v114.lua)

### Included features

- **Kurama:** unified join/fight/repeat controller, Palm Rotation, aerial E/R/F burst, cooldown detection, session metrics, and join/power scans.
- **Broly:** Auto Farm, 200 Damage + Reset and Normal modes, automatic join/rejoin, Palm X, overhead E/R/F, active boss movement freeze, compact boss-status scan, and player HP/damage logs.
- **Broly movement change:** uses Humanoid MoveTo for launch-point positioning, ApplyImpulse for ascent, and an unanchored VectorForce feedback hold for the overhead phase. Palm temporarily suspends the hold force and uses it to recover to the overhead point.
- **Fruits:** automatic collection, one-time collection, nearest-fruit teleport, scan, interval, and maximum-distance settings.
- **Logs:** session output, copy and clear controls, and quick Kurama/Broly/Fruit/join scans.

The old Broly model/interaction/arena-geometry reconnaissance, deep AoE trace, damage-surface inventory, and standalone local-freeze, idle-hold, replication, nudge, and vertical-lift experiments remain removed. Training, quests, cases, dimension travel, ESP, graphics optimizer, and spawned-mob grinder systems are not included. Fruit collection pauses while Kurama or Broly automation owns character movement.

**Physics limitation:** This build keeps the character unanchored during the overhead hold and uses a physical force rather than a fixed anchored CFrame. Roblox normally gives clients network ownership of nearby unanchored character physics, but a game server can still override or validate movement. This does not guarantee immunity from Broly damage or prove the server accepted every position update. Test in-game and inspect the V117 physics-hold logs.

### Run V117 Physics Hold

1. Stop any older OG AFS execution.
2. Run the pinned V117 loader below.
3. Use the four navigation tabs. The default panel opens on Kurama.

```lua
loadstring(game:HttpGet("https://raw.githubusercontent.com/sera-spec/OG-AFS-Scripts/cc15c32ae8ed6f75864cedd05ca1222f871c64f8/loader_v117.lua"))()
```

The default `loader.lua` also points to V117 Physics Hold. To use the previous focused build, run the pinned [V116 loader](loader_v116.lua). To use the previous full panel, run the pinned [V114 loader](loader_v114.lua).

## Previous releases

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
