# OG AFS Chikara Collector

## V8.2

V8.2 preserves the V8.1 collector and Quick Spin features, and adds a **TRAIN** tab for teleporting to detected training locations in OG Anime Fighting Simulator (PlaceId `96421233158026`).

### Download

[OG_AFS_CHIKARA_CRATE_AUTO_COLLECTOR_V8_2.lua](https://raw.githubusercontent.com/sera-spec/OG-AFS-Scripts/main/chikara/OG_AFS_CHIKARA_CRATE_AUTO_COLLECTOR_V8_2.lua)

### Training tab

- Press **TRAIN** and then **SCAN**.
- The scanner checks client-visible training folders, CollectionService tags, training-related attributes, and explicit training/equipment object names.
- Search the discovered list, then select a destination to teleport.
- The list refreshes while the TRAIN tab is open.

The scanner intentionally does not copy coordinates or a training-area list from a different Anime Fighting Simulator experience. It only uses map objects currently replicated to the client. If a location is missing from the list, send the **TRAINING SCAN** line from the panel log so its actual map hierarchy can be added precisely.

### Quick Spin

Quick Spin targets the diagnostic-confirmed reward interface:

`Players.LocalPlayer.PlayerGui.Main.ObtainGranted.Champions`

It shortens matching local presentation animations. It does not change server roll timing, results, odds, currency, costs, or cooldowns. The roughly four-second reward-update intervals may remain if those are driven by server-side sequencing rather than local tweens.

### Requirements and limits

Executor support for `fireclickdetector` is required for crate collection. Auto Skill requires `keypress` and `keyrelease`, or `keytap`. Quick Spin hook support depends on `hookfunction` and `newcclosure`.

The script has been checked against the saved source and diagnostic logs, but has not been runtime-tested inside Roblox.
