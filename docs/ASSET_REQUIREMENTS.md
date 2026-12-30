# ECHO EARTH asset production checklist

The repository contains gameplay source and greybox generation tools. To reach the intended high-fidelity survival game, add properly licensed production assets:

- Survivor: realistic full-body mesh, face, hair, clothing layers, skeleton, locomotion/aim/melee/reload/death animations.
- Zombies: multiple silhouettes, skin/material variants, locomotion, attack, hit reaction and death animation sets.
- Weapons: first/third-person meshes, attachments, reload animations, muzzle flash and impact effects.
- World: modular buildings, roads, debris, vegetation, interiors, decals, terrain and collision meshes.
- Rendering: calibrated PBR base-color/normal/roughness/AO maps, HDRI or authored sky, baked/reflection probes, shadow tuning, post-processing and mobile fallback.
- Audio: ambience, footsteps, weapons, zombie vocals, UI feedback and mix snapshots.
- UI: inventory, health/stamina, ammo, map, pause/settings, touch joystick and action buttons.
- QA: performance budgets, memory tests, input tests, save/load tests, and device coverage.

Use assets with redistribution rights compatible with the game. A GPU can help generate/bake textures and train models, but it does not automatically produce a rigged, animated, production-ready game character.
