# OG AFS Scripts

Versioned client-side scripts for **Original Anime Fighting Simulator (OG AFS)**.

## Current release: v79

Source: [OG AFS Panel v79](releases/v79/OG_AFS_Panel_v79.lua)

v79 retains the passive movement, horizontal nudge, vertical nudge, and CFrame Lift-Hold diagnostics. It adds **Physics Lift**, a short physics-based vertical test.

The Physics Lift test:
- Requires a living character with an unanchored HumanoidRootPart and a finite assembly mass.
- Applies one mass-scaled upward impulse calculated for an approximately 10-stud ballistic rise.
- Waits until upward velocity approaches the apex. It requires observable upward movement before declaring an apex, so a rejected impulse is not mistaken for a successful launch.
- At the apex, cancels residual vertical velocity with a small counter-impulse, then creates a temporary world-relative VectorForce at the assembly center of mass to counter gravity for 0.8 seconds.
- Keeps the character unanchored and does not set AssemblyLinearVelocity, WalkSpeed, JumpPower, JumpHeight, or AutoRotate.
- Removes the temporary VectorForce and Attachment when the test completes, is manually stopped, or the script shuts down.
- Does not invoke remotes or change server-side scripts.

Roblox documents ApplyImpulse as an instantaneous assembly impulse and notes that a client-side call has no effect when the assembly is server-owned. VectorForce applies constant force to an assembly; this test uses it briefly to counter gravity near the apex. The second account must verify whether the movement and short hold replicate. A local result alone does not prove server acceptance.

### v79 test procedure

1. Stop any older OG AFS execution and run the v79 loader.
2. Confirm the panel header and Logs say **v79**.
3. Test in a safe, flat area away from Broly. Have the second account keep your avatar in view.
4. Press **Physics Lift** exactly once. Do not run Walk, Nudge +6, Up +10, Lift-Hold, E/R/F, Palm, or other movement scripts simultaneously.
5. Watch whether the second account sees a short upward arc followed by a brief near-stationary hold, then a fall after the force is removed.
6. Send the `BROLY PHYSICS LIFT` START, REQUEST, IMPULSE, ASCENT, APEX, HOLD START, HOLD SAMPLE, and RESULT lines. State what the second account saw.

The shared **Stop** button ends the active test and removes its temporary force objects. Normal gravity resumes immediately after stopping.

## Execute

Use the version-specific loader:

```lua
loadstring(game:HttpGet("https://raw.githubusercontent.com/sera-spec/OG-AFS-Scripts/main/loader_v79.lua"))()
```

The loader pins the script to immutable source commit:

c92f728eddcc98701f75be07972ea6d61de7ebc5

The default `loader.lua` also points to v79. Use `loader_v79.lua` to avoid stale executor caches.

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
