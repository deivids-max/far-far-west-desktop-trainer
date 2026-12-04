# Far Far West — In-game Trainer (0.5.0)

[简体中文](README.zh-CN.md) · Download 0.5.0 from the Files tab of the Nexus page · [Full installation guide](INSTALL.en.md)

This release updates the trainer by Tranquilly0122 (Nexus mod 116) for game 0.4.0.0, under its MIT licence.

Use the [Far Far West Nexus player framework (mod 2)](https://www.nexusmods.com/farfarwest/mods/2?tab=files). Install the UE4SS-FarFarWest 3.0.1.1183 Frostburn player Main File, file 242. Game 0.4.0.0 (3 December update) also needs the [UE4SS hotfix, Nexus mod 133](https://www.nexusmods.com/farfarwest/mods/133): copy its signature files and set `HookProcessInternal = 0` as its readme says. This content package does not overwrite framework files. [UE4SS upstream](https://github.com/UE4SS-RE/RE-UE4SS) is credited as the source project.

F2 opens the trainer. F4 opens Chinese/English Joker search. Edit local permanent progress in the saloon: select an entry, enter the target total as digits and press Apply/F1 once. Read the result and verify persistence after the game's normal save and a reload. See the full guide for exact folders, first installation, migration, enable/disable, keys and rollback.

Before installation or progress edits, fully exit the game and privately back up `%LOCALAPPDATA%\FarFarWest\Saved\SaveGames` through File Explorer. Keep a separate backup of the mod's Data folder. The full guide includes a same-value Apply check and separate steps for startup crashes and unavailable writes.

Features: gold, souls, blueprints, quest tokens, tickets, fishcoins and jingle bells; character, weapon and magic-school levels; 188 Jokers including the game 0.4.0.0 Luck jokers; ground or direct Joker mode in Settings, activated by F3 in missions.

If the target input cannot be read, Apply is cancelled and the panel shows the reason. Apply errors identify the failed stage so you can follow the troubleshooting steps in the installation guide. Permanent progress changes require your local character and save to be ready in the saloon.

Original code/documentation use [MIT](LICENSE); game material and dependencies retain their respective rights. See [third-party notices](THIRD-PARTY-NOTICES.md).

The 2026-11-04 audit passed 120 native Lua test files and two Wasmoon fixture tests across the three-mod source tree. The standalone candidate passed 46/46 native Lua test files and 48/48 Wasmoon test files (including both fixture tests). This release adds regressions for apply selection, preview caching, level-one ownership, settings recovery and package mapping. Native UObject and save boundaries in these tests are simulated; this release has no new live gameplay, FPS or disk-durability validation.
