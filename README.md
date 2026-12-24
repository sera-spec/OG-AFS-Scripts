# OG AFS Scripts

Versioned client-side scripts for **Original Anime Fighting Simulator (OG AFS)**.

## Current release: v77

Source: [OG AFS Panel v77](releases/v77/OG_AFS_Panel_v77.lua)

v77 retains the passive normal-movement test and horizontal **Nudge +6** test, and adds **Up +10**, a one-shot 10-stud vertical CFrame request.

The vertical probe:
- Requires a living character with an unanchored HumanoidRootPart.
- Requests one 10-stud upward displacement while preserving the current orientation.
- Does not anchor the root or set velocity, WalkSpeed, JumpPower, JumpHeight, or AutoRotate.
- Does not invoke remotes or alter server-side scripts.
- Observes the local character for 3 seconds while normal gravity and physics continue.
- Logs local vertical rise, target error, displacement, velocity, and any anchoring-state change.

**A locally stable or moved position does not prove server acceptance.** Use the second account's live view to verify whether it sees the upward movement. The character may begin falling again under normal gravity during the 3-second observation, so look for the initial upward step rather than expecting the avatar to hover.

### v77 test procedure

1. Stop any older OG AFS execution and run the v77 loader.
2. Confirm the panel header and Logs say **v77**.
3. Test in a safe area away from Broly. Have the second account keep your avatar in view.
4. Press **Up +10** exactly once. Do not press it repeatedly.
5. Check whether the second account sees one upward movement of approximately 10 studs. It may see the character begin falling afterward.
6. Send the `BROLY UNANCHORED VERTICAL` log lines and tell me exactly what the second account saw.

Run only one diagnostic at a time. Do not combine Up +10 with Nudge +6, Walk, E/R/F, Palm, or another movement script. The shared Stop button ends the observation; it does not move the character back.

## Execute

Use the version-specific loader:

```lua
loadstring(game:HttpGet("https://raw.githubusercontent.com/sera-spec/OG-AFS-Scripts/main/loader_v77.lua"))()
```

The loader pins the script to immutable source commit:

0fa7059aaf2f4cca78c79d3a13d0ef82bfccd9a7

The default `loader.lua` also points to v77. Use `loader_v77.lua` to avoid stale executor caches.

## Previous releases

- [OG AFS Panel v73](releases/v73/OG_AFS_Panel_v73.lua)
- [OG AFS Panel v72](releases/v72/OG_AFS_Panel_v72.lua)
- [OG AFS Panel v71](releases/v71/OG_AFS_Panel_v71.lua)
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
