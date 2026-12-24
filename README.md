# OG AFS Scripts

Versioned client-side scripts for **Original Anime Fighting Simulator (OG AFS)**.

## Current release: V116 Focused

**V116 Focused contains only four tabs: Kurama, Broly, Fruits, and Logs.** It is a clean-up of the V115 Lite build that removes the large collection of obsolete Broly reconnaissance and experimental probes while retaining the active farming controller.

- Source: [OG AFS Panel V116 Focused](releases/v116/OG_AFS_Panel_v116.lua)
- Version loader: [loader_v116.lua](loader_v116.lua)
- Previous focused build: [OG AFS Panel V115 Lite](releases/v115/OG_AFS_Panel_v115.lua)
- Previous full-panel build: [OG AFS Panel V114](releases/v114/OG_AFS_Panel_v114.lua)
- Previous full-panel loader: [loader_v114.lua](loader_v114.lua)

### Included features

- **Kurama:** unified join/fight/repeat controller, Palm Rotation, aerial E/R/F burst, cooldown detection, session metrics, and join/power scans.
- **Broly:** Auto Farm, 200 Damage + Reset and Normal modes, automatic join/rejoin, Palm X, overhead E/R/F, the active movement-freeze controller, a compact boss-status scan, and player HP/damage logs.
- **Fruits:** automatic collection, one-time collection, nearest-fruit teleport, scan, interval, and maximum-distance settings.
- **Logs:** session output, copy and clear controls, and quick Kurama/Broly/Fruit/join scans.

The old Broly model/interaction/arena-geometry reconnaissance, deep AoE trace, damage-surface inventory, and standalone local-freeze, idle-hold, replication, nudge, and vertical-lift experiments are removed. The active Broly farm's movement-freeze logic is retained. Training, quests, cases, dimension travel, ESP, graphics optimizer, and spawned-mob grinder systems are not included. Fruit collection pauses while Kurama or Broly automation owns character movement.

### Run V116 Focused

1. Stop any older OG AFS execution.
2. Run the pinned V116 Focused loader below.
3. Use the four navigation tabs. The default panel opens on Kurama.

```lua
loadstring(game:HttpGet("https://raw.githubusercontent.com/sera-spec/OG-AFS-Scripts/149de9e7e240af139ed10b5f354c6bc2053d75c0/loader_v116.lua"))()
```

The default `loader.lua` also points to V116 Focused. To use the previous full panel instead, run the pinned [V114 loader](loader_v114.lua).

## Previous releases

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
