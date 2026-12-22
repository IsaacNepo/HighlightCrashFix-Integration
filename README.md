# Highlight Crash Fix

Stops the `componentactions.lua` crash "attempt to index a nil value" in Don't Starve Together. Workshop: https://steamcommunity.com/sharedfiles/filedetails/?id=3800597775

`UnregisterComponentActions` and `HasActionComponent` index the result of `CheckModComponentIds`, which is nil when a mod has no component actions registered on that side. [modmain.lua](modmain.lua) replaces that shared local through `debug.setupvalue`, so a missing table counts as empty. It also adds a thin wrapper to `RegisterComponentActions` for mods that have no replicated list on the entity. The game functions stay in place, so wrappers from other mods keep working.

If a game update renames these internals, nothing is changed and the log says `Fix NOT applied`.

The mod named in "Mod component actions are out of sync for mod X" is where the mismatch was noticed. It is not necessarily the cause.

## License

[MIT](LICENSE). Anyone may use, change and distribute this code, including inside other mods, as long as the copyright and license notice stays with it.

The Workshop item also contains icons and a preview image, which are left out of this repository.

Fan project, not affiliated with Klei or with the authors of the supported mods.
