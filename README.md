# OG AFS Scripts

Versioned client-side scripts for **Original Anime Fighting Simulator (OG AFS)**.

## Current release: v83

Source: [OG AFS Panel v83](releases/v83/OG_AFS_Panel_v83.lua)

v83 adds a Broly E/R/F-only auto-farm loop. It positions the unanchored character at the fixed arena center, 250 studs above the scanned combat-plane reference by default, then uses AlignPosition and AlignOrientation constraints to hold position and face downward while repeating E -> R -> F.

The Physics Lift diagnostic remains available: 
- Requires a living character with an unanchored HumanoidRootPart and a finite assembly mass.
- Applies one mass-scaled upward impulse calculated for an approximately 20-stud ballistic rise.
- Requires observable upward movement before accepting the apex, then cancels residual vertical velocity with a small counter-impulse.
- Creates a temporary world-relative VectorForce at the assembly center of mass to counter gravity for up to 5 seconds.
- Ends the hold early if the character, Humanoid, root, force, or attachment is removed or replaced; if the root becomes anchored; or if drift from the hold position exceeds 3 studs.
- Keeps the character unanchored and does not set AssemblyLinearVelocity, WalkSpeed, JumpPower, JumpHeight, or AutoRotate.
- Removes the temporary VectorForce and Attachment on completion, manual stop, early abort, or script shutdown.
- Does not invoke remotes or change server-side scripts.

Roblox documents ApplyImpulse as an instantaneous assembly impulse and notes that a client-side call has no effect when the assembly is server-owned. VectorForce applies constant force to an assembly; this test uses it briefly to counter gravity near the apex. The second account must verify whether the movement and five-second hold replicate. A local result alone does not prove server acceptance.

### v83 Broly auto-farm test procedure

1. Stop any older OG AFS execution and run the v83 loader.
2. Confirm the panel header and Logs say **v83**.
3. Test in a safe, flat area away from Broly. Have the second account keep your avatar in view.
4. In the Broly tab, keep Height at 250 and Key gap at 0.45 initially. Press **Start E/R/F Farm** once. The farm sends only E, R, and F. Do not start other movement diagnostics at the same time.
5. Have the second account verify that your avatar appears at the arena-center target and remains there while E -> R -> F repeats. Use **Stop Farm** to remove the constraints and release the hold.
6. Send the `BROLY AUTO FARM` START, CAST, CYCLE, HIT/NO DAMAGE, OFF, or ERROR lines. State what the second account saw and whether the avatar stayed at the target.

The **Stop Farm** button removes the temporary AlignPosition/AlignOrientation constraints and restores the original local movement-rotation settings.
## Execute

Use the version-specific loader:

```lua
loadstring(game:HttpGet("https://raw.githubusercontent.com/sera-spec/OG-AFS-Scripts/main/loader_v83.lua"))()
```

The loader pins the script to immutable source commit:

36eec842e838541de8ce7dc1ca53f532447f1e43

The default `loader.lua` also points to v83. Use `loader_v83.lua` to avoid stale executor caches.


### v83 limitations

- The arena reference is fixed at X=-1639.40, Z=-2034.91, base Y=860.15. At the default height of 250 studs, the target Y is 1110.15.
- The height field remains configurable from 25 to 300 studs. The key gap is configurable from 0.25 to 1.5 seconds.
- The loop only sends E, R, and F. It does not queue Palm Rotation X or equip a slot.
- The player remains unanchored. The script makes one CFrame position request and then uses temporary AlignPosition/AlignOrientation constraints. It does not continuously rewrite CFrame or directly assign assembly velocity.
- The constraints are local client-created objects. A second account must verify the movement and hold; local success alone does not prove server acceptance or damage immunity.
- The loop stops if the character dies or changes, the player leaves Dimension 2, Broli disappears, a hold constraint is removed, or position drift exceeds 20 studs.

## Previous releases

- [OG AFS Panel v82](releases/v82/OG_AFS_Panel_v82.lua)
- [OG AFS Panel v81](releases/v81/OG_AFS_Panel_v81.lua)
- [OG AFS Panel v81](releases/v81/OG_AFS_Panel_v81.lua)
- [OG AFS Panel v79](releases/v79/OG_AFS_Panel_v79.lua)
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
