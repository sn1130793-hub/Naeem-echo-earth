# ECHO EARTH — Godot 4.8

Godot 4.8 is the active engine for the cross-platform ECHO EARTH project. The earlier Unity source and browser prototype remain in the repository as legacy/reference material.

## Run the project

1. Install **Godot 4.8**.
2. Import Godot_Project/project.godot.
3. Press F6/F5 (or Play).
4. Desktop: WASD move, Shift sprint, mouse look, left mouse fire, R reload, Esc releases the mouse.
5. Touch: use the on-screen movement, sprint, fire and reload controls; swipe the right side to look.

## Implemented prototype systems

- Third-person survivor controller and follow camera.
- Procedural survivor silhouette with clothing, backpack, rifle and muzzle flash.
- Hitscan firearm with magazine, reserve ammunition and timed reload.
- Health, damage, healing and game-over state.
- Procedural zombie silhouettes, glowing eyes, hit flash and simple attack motion.
- Zombie chase/attack AI with obstacle avoidance and wave-based health scaling.
- Mutant boss encounter on every fifth wave, with a larger silhouette, higher health and heavier melee damage.
- Procedural blockout city with building collision, facade windows, road markings, shadows, filmic tonemapping, glow and atmospheric fog.
- Collectible ammunition and medkit pickups.
- HUD with health, wave, eliminations and ammunition.
- Desktop controls and a basic touch-control foundation.
- GitHub Actions headless import/launch check and Web export/deployment.

## Production status — read honestly

This is an expanding playable prototype, **not yet a finished AAA release**. Survivor and zombie visuals are procedural placeholder meshes, not final scanned or professionally rigged characters. Authored PBR texture sets, detailed environment assets, full animation sets, sound design, advanced navigation/pathfinding, full mobile UX, save/load, profiling and verified Windows/Android exports remain production tasks.

## Platform exports

- Windows and Web export presets are present.
- Android export is **not yet configured**. Follow [Android export setup](ANDROID_EXPORT.md), create the Android preset in Godot 4.8, install the matching export templates and SDK/JDK, then run and verify an actual APK export.
- Never report an APK/EXE as ready until a real export has completed and been device-tested.
