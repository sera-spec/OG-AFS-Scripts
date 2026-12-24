# OG AFS Scripts

Versioned client-side scripts for **Original Anime Fighting Simulator (OG AFS)**.

## Current release: v78

Source: [OG AFS Panel v78](releases/v78/OG_AFS_Panel_v78.lua)

v78 retains the passive walk test, horizontal Nudge +6, and one-shot Up +10 probes. It adds **Lift-Hold**, a short unanchored 10-stud vertical lift with incremental CFrame corrections.

The Lift-Hold test:
- Requires a living character with an unanchored HumanoidRootPart.
- Requests one initial 10-stud upward displacement.
- For up to 1.5 seconds, checks position about every 0.025 seconds and applies an upward CFrame correction when the character falls more than 0.35 studs below the target.
- Caps each correction at 5 studs and records correction count, maximum correction, vertical rise, target error, and vertical velocity.
- Does not anchor the character or write assembly velocity, WalkSpeed, JumpPower, JumpHeight, or AutoRotate.
- Does not invoke remotes or change server-side scripts.

**This is a short replication diagnostic, not a damage-evasion guarantee.** The second account must verify whether it sees the initial lift and each correction. Local position samples alone cannot prove server acceptance. Normal gravity remains active, so the character may visibly bob or fall between corrections, and the test stops after 1.5 seconds.

### v78 test procedure

1. Stop any older OG AFS execution and run the v78 loader.
2. Confirm the panel header and Logs say **v78**.
3. Test in a safe, flat area away from Broly. Have the second account keep your avatar in view.
4. Press **Lift-Hold** exactly once. Do not use Walk, Nudge +6, Up +10, E/R/F, Palm, or other movement scripts at the same time.
5. Watch whether the second account sees the initial 10-stud rise and the smaller upward corrections over the next 1.5 seconds.
6. Send the `BROLY UNANCHORED LIFT-HOLD` START, REQUEST, IMMEDIATE, CORRECTION, SAMPLE, and RESULT lines, and describe what the second account saw.

The shared **Stop Test** button ends the active observation. It does not restore the character to its starting position. Normal gravity continues after the test ends.

## Execute

Use the version-specific loader:

```lua
loadstring(game:HttpGet("https://raw.githubusercontent.com/sera-spec/OG-AFS-Scripts/main/loader_v78.lua"))()
```

The loader pins the script to immutable source commit:

613dd23c26a40f8445f0810f23fb9942e45279e6

The default `loader.lua` also points to v78. Use `loader_v78.lua` to avoid stale executor caches.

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
