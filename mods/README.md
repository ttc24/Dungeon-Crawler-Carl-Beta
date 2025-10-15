# Mods

Drop JSON files into this folder to override or extend the game's core data.

Files should share the same names as those in `res://data/`. For example,
adding a file named `enemy.json` here will modify enemy templates while
`player.json` affects the player data.

When a mod file is present, its contents are merged with the original data:

- **Dictionaries**: keys in the mod file replace or add to the base data.
- **Arrays**: entries in the mod file are appended to the base data.

If a matching file is not found in this folder, the game falls back to the
original file in `res://data/`.
