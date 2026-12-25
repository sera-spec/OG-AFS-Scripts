# OG AFS Chikara Collector

## V8.1

The full V8 panel with the Quick Spin tab updated to target the reward interface confirmed by the diagnostic:

`Players.LocalPlayer.PlayerGui.Main.ObtainGranted.Champions`

Quick Spin now attempts to shorten matching local animations created through both `TweenService:Create` and the legacy `GuiObject` tween methods (`TweenPosition`, `TweenSize`, and `TweenSizeAndPosition`). The rest of the V8 collector, multi-key Auto Skill, fruit scanner, searchable entity list, and responsive mobile scaling are preserved.

### Use

Copy [OG_AFS_CHIKARA_CRATE_AUTO_COLLECTOR_V8_1.lua](https://raw.githubusercontent.com/sera-spec/OG-AFS-Scripts/main/chikara/OG_AFS_CHIKARA_CRATE_AUTO_COLLECTOR_V8_1.lua) and execute it in place of V8.

Open the **QUICK SPIN** tab, select a speed, and enable it before doing a normal X10 spin. The scan output should show **CHAMPION REWARD UI: FOUND** and the shortened tween counters should increase when the reward popup animates.

### Limits

This only changes local presentation animations. It does not change the server's roll sequence, award results, odds, cost, currency, or cooldown. The approximately four-second gaps between the reward text updates seen in the diagnostic may remain because those gaps are not proven to be tween duration.

Executor support for `hookfunction` and `newcclosure` is required. This script has been reviewed against the supplied logs and source, but has not been runtime-tested inside Roblox.
