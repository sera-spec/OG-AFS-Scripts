# OG AFS Scripts

This repository hosts versioned OG AFS client-side scripts.

## Current release: v62

Source: [OG AFS Panel v62](releases/v62/OG_AFS_Panel_v62.lua)

v62 adds a reversible 10-second local Broli freeze experiment:

- The test sets the locally replicated Broli HumanoidRootPart to Anchored and sets local Humanoid movement properties to zero.
- It monitors the root's CFrame drift and logs whether the Anchored property is reset during the test.
- It restores the saved local root anchoring/velocity and Humanoid movement properties afterward. A Restore Broli button is also available.
- This is a client-side experiment only. It cannot guarantee that the server's NPC AI stops moving or attacking, and it does not prevent server-side damage.
- Existing v61 350/500-stud idle range tests, full replicated remote inventory, v60 damage monitoring, arena scan, E/R/F loop, Palm X, and Kurama systems are retained.

Use Freeze Broli 10s, then check Logs for BROLY LOCAL FREEZE DRIFT, Anchored resets, and the final result. A stable local root does not prove the server-side boss stopped.

Loader pins v62 to immutable source commit:
`ed90f723a439a72fcd05b0a9ede756382933c636`

## Previous releases

- [OG AFS Panel v61](releases/v61/OG_AFS_Panel_v61.lua)

- [OG AFS Panel v60](releases/v60/OG_AFS_Panel_v60.lua)

- [OG AFS Panel v59](releases/v59/OG_AFS_Panel_v59.lua)

- [OG AFS Panel v58](releases/v58/OG_AFS_Panel_v58.lua)

- [OG AFS Panel v57](releases/v57/OG_AFS_Panel_v57.lua)
- [OG AFS Panel v56](releases/v56/OG_AFS_Panel_v56.lua)
- [OG AFS Panel v55](releases/v55/OG_AFS_Panel_v55.lua)
- [OG AFS Panel v54](releases/v54/OG_AFS_Panel_v54.lua)
- [OG AFS Panel v53](releases/v53/OG_AFS_Panel_v53.lua)

## Execute

```lua
loadstring(game:HttpGet("https://raw.githubusercontent.com/sera-spec/OG-AFS-Scripts/main/loader.lua"))()
```

## Notes

- The loader checks download, compilation, and runtime errors.
- Hosting the script remotely does not reduce the amount of Lua code the executor must compile.
- The repository is public. Never place Roblox session cookies, passwords, access tokens, or other secrets in it.


## Execute

```lua
loadstring(game:HttpGet("https://raw.githubusercontent.com/sera-spec/OG-AFS-Scripts/main/loader.lua"))()
```

## Notes

- The loader checks download, compilation, and runtime errors.
- Hosting the script remotely does not reduce the amount of Lua code the executor must compile.
- The repository is public. Never place Roblox session cookies, passwords, access tokens, or other secrets in it.

## Execute

```lua
loadstring(game:HttpGet("https://raw.githubusercontent.com/sera-spec/OG-AFS-Scripts/main/loader.lua"))()
```

## Notes

- The loader checks download, compilation, and runtime errors.
- Hosting the script remotely does not reduce the amount of Lua code the executor must compile.
- The repository is public. Never place Roblox session cookies, passwords, access tokens, or other secrets in it.

## Execute

```lua
loadstring(game:HttpGet("https://raw.githubusercontent.com/sera-spec/OG-AFS-Scripts/main/loader.lua"))()
```

## Notes

- The loader checks download, compilation, and runtime errors.
- Hosting the script remotely does not reduce the amount of Lua code the executor must compile.
- The repository is public. Never place Roblox session cookies, passwords, access tokens, or other secrets in it.