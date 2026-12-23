# OG AFS Scripts

This repository hosts versioned OG AFS client-side scripts.

## Current release: v51

Source: [OG AFS Panel v51](releases/v51/OG_AFS_Panel_v51.lua)

v51 replaces the Dimension 6 Demon reconnaissance page with a Dimension 2 Broly reconnaissance page. It inspects candidate boss models, health sources, attributes, prompts, interaction objects, and player HP changes.

**Broly automation is not implemented yet.** The reconnaissance output is required before adding boss-specific joining, positioning, or combat logic. Existing Kurama and other systems are preserved from v50.

The loader pins the v51 source to an immutable commit SHA:
`d85d59d626ae370a2b76146a5b8138de17122943`

## Previous release

- [OG AFS Panel v50](releases/v50/OG_AFS_Panel_v50.lua)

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
