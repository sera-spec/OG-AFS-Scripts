# OG AFS Scripts

Versioned client-side scripts for **Original Anime Fighting Simulator (OG AFS)**.

## Current release: v76

Source: [OG AFS Panel v76](releases/v76/OG_AFS_Panel_v76.lua)

v76 retains the passive normal-movement replication test from v75 and adds a controlled **6-stud unanchored CFrame probe**.

The new **Nudge +6** button:
- Requires a living character with an unanchored HumanoidRootPart.
- Requests one 6-stud horizontal displacement relative to the character's current facing direction.
- Leaves the root unanchored and does not modify velocity, WalkSpeed, JumpPower, JumpHeight, or AutoRotate.
- Does not invoke remotes or change server scripts.
- Observes the local position for 3 seconds and reports whether it remains near the requested target or drifts away.

**This is a client-side diagnostic, not proof of server acceptance.** The script cannot read another client's copy of your avatar. Have the second account watch the character during the nudge and report whether it visibly moves approximately 6 studs. A local position that remains at the target is not sufficient evidence by itself.

### v76 test procedure

1. Stop any older OG AFS execution and run the v76 loader.
2. Confirm the panel header and Logs say **v76**.
3. Test in a safe area, away from Broly, with the second account watching your avatar.
4. Press **Nudge +6** once. Do not press it repeatedly.
5. Check whether the second account sees one small horizontal step.
6. Send the nudge diagnostic log lines and tell me what the second account saw.

Do not use the v74 anchored idle hold during this test. Do not combine the nudge with E/R/F, Palm, other teleports, or movement scripts. If the second account does not see movement, do not repeat the test rapidly.

The **Walk Test** remains available to confirm ordinary movement replication. The **Stop Test** button stops either active diagnostic monitor; it does not move the character back.

## Execute

Use the version-specific loader:

```lua
loadstring(game:HttpGet("https://raw.githubusercontent.com/sera-spec/OG-AFS-Scripts/main/loader_v76.lua"))()
```

The loader pins the script to immutable source commit:

772e8bfc49c024637ca2aa954de9821efc9c109d

The default loader.lua also points to v76. Use loader_v76.lua when avoiding stale executor caches.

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
