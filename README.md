# OG AFS Scripts

Versioned client-side scripts for **Original Anime Fighting Simulator (OG AFS)**.

## Current release: v75

Source: [OG AFS Panel v75](releases/v75/OG_AFS_Panel_v75.lua)

v75 adds a **passive normal-movement replication diagnostic** to investigate why the earlier elevated idle-hold test appeared airborne on the local screen but remained at the original position when viewed from another account.

The diagnostic does not teleport the player, set or clear Anchored, change CFrame, change velocity, alter WalkSpeed/JumpPower/JumpHeight, invoke remotes, or attempt to bypass server authority. It observes normal movement performed by the player using the game's controls and logs local position, displacement, movement input, velocity, Humanoid state, floor material, and Anchored state. It also probes network-ownership and ping APIs through protected calls; an unavailable result is not treated as proof of ownership.

**Important limitation:** the script runs on the local client and cannot read the second client's character position or prove that the server received a movement update. The second account's live view is the independent comparison.

### v75 test procedure

1. Stop any older OG AFS execution, then run the v75 loader.
2. Confirm the panel header and Logs say **v75**.
3. Use a safe area away from Broly so incoming damage does not interrupt the test.
4. Have the second account keep your avatar in view.
5. Press **Start 15s Test**, then walk and jump normally using the game's controls for the full 15 seconds. Do not use executor teleports or movement scripts during this test.
6. Compare the `BROLY REPLICATION SAMPLE` local positions with what the second account saw. Send the complete diagnostic output and state whether the other account saw your normal walking and jumping.

Interpretation:
- If both clients see normal walking/jumping, ordinary character movement is replicating; the previous anchored CFrame repositioning was likely local-only or rejected.
- If the local position changes but the second client does not see the movement, there is a broader replication/authority issue to investigate.
- If the local position does not change, the test did not capture actual movement input and should not be interpreted as a replication failure.

The diagnostic result deliberately does not label replication as passed or failed because only another client can verify the remote view.

## Execute

Use the version-specific loader in the executor:

```lua
loadstring(game:HttpGet("https://raw.githubusercontent.com/sera-spec/OG-AFS-Scripts/main/loader_v75.lua"))()
```

The loader pins the script to immutable source commit:

`9765d3d0b58cd4a3fff7608b87ef8c309a0640c6`

The default `loader.lua` also points to v75. The version-specific `loader_v75.lua` is preferred when bypassing stale executor caches.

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
