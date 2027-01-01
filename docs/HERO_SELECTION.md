# Hero selection and team-ready roster

The Godot game now opens with a five-hero selection screen before the match starts.

| Hero | Role | Gameplay profile |
|---|---|---|
| Rookie | Balanced survivor | Standard health and damage |
| Medic | Support | Higher health |
| Scout | Mobility | Faster movement, lower health |
| Vanguard | Heavy assault | Highest health and stronger shots |
| Engineer | Ammo specialist | Larger magazine and reserve |

The selection is currently a local single-player choice. Online multiplayer, player accounts, party matchmaking, and each network player's independent hero selection require a separate authoritative networking/backend implementation and are not claimed as complete.

The Kaggle character images are not yet imported. Once the dataset archive is provided and its formats are inspected, the five roster entries can be connected to approved character models/textures. Until then, the game uses its existing procedural survivor mesh with per-hero colour and stat differences.
