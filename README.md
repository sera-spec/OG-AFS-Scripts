# OG AFS Scripts

This repository hosts versioned OG AFS client-side scripts.

## v50

Source: [OG AFS Panel v50](releases/v50/OG_AFS_Panel_v50.lua)

The loader downloads the v50 source from an immutable commit SHA rather than tracking a moving branch.

## Execute

Run this in an executor that supports `game:HttpGet` and `loadstring`:

```lua
loadstring(game:HttpGet("https://raw.githubusercontent.com/sera-spec/OG-AFS-Scripts/main/loader.lua"))()
```

## Notes

- The loader checks download, compilation, and runtime errors.
- Hosting the script remotely does not reduce the amount of Lua code the executor must compile.
- The repository is public. Anyone can read or copy its contents.
- Never place Roblox session cookies, passwords, access tokens, or other secrets in this repository.
