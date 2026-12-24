# OG AFS Scripts

This repository hosts versioned OG AFS client-side scripts.

## Current release: v60

Source: [OG AFS Panel v60](releases/v60/OG_AFS_Panel_v60.lua)

v60 adds two controlled diagnostics for the Dimension 2 Broli encounter:

- **Idle hold test:** moves the player to the same fixed arena anchor and selected height used by E/R/F, anchors the character, sends no skill inputs, and monitors player health for 15 seconds. It restores the original player position and movement state afterward.
- **Read-only damage/protection scan:** lists client-visible replicated RemoteEvents/RemoteFunctions and relevant ModuleScripts, inspects local character protection-like objects and attributes, and lists direct children of RSPackage.Events.
- The scan does not invoke or modify remotes. Server Script source and server-side handlers are not visible to this client scan.
- The v59 automatic health-event monitor remains active for the normal E/R/F loop.
- Existing arena scanner, E/R/F controller, manual Palm X, Kurama automation, and other systems are retained.

The purpose is to determine whether Broli damages the player at the exact E/R/F anchor even when no attacks are being sent, and to identify client-visible game systems that may implement legitimate protection. This release does not claim or implement godmode.

Loader pins v60 to immutable source commit:
`f4f3f186e0db70a1cb82486f7e23162efcb5483a`

## Previous releases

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