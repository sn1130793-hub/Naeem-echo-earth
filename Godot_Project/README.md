# ECHO EARTH — Godot Edition

Godot 4 is the primary engine target for the cross-platform ECHO EARTH project. The earlier Unity source remains in the repository as a legacy archive.

## Run the project
1. Install Godot 4.3 or newer.
2. Import `Godot_Project/project.godot`.
3. Press F6/F5 (or Play).
4. Desktop: WASD move, Shift sprint, mouse look, left mouse fire, R reload, Esc releases the mouse.
5. Touch: use the on-screen movement, sprint, fire and reload controls; swipe the right side to look.

## Implemented prototype systems
- Third-person survivor controller and follow camera.
- Procedural survivor silhouette with clothing, backpack, rifle and muzzle flash.
- Hitscan firearm with magazine, reserve ammunition and timed reload.
- Health, damage, healing and game-over state.
- Procedural zombie humanoid silhouettes, glowing eyes, hit flash and simple attack motion.
- Zombie chase/attack AI with health scaling across waves.
- Procedural blockout city with building collision, facade windows, road markings, shadows, filmic tonemapping, glow and atmospheric fog.
- Collectible ammunition and medkit pickups.
- HUD with health, wave, eliminations and ammunition.
- Desktop controls and a basic touch-control foundation.
- GitHub Actions headless import/launch check (check the Actions tab for actual run status).

## Production status — read honestly
This is an expanding playable prototype, **not yet a finished AAA release**. The survivor and zombie visuals are procedural placeholder meshes, not final scanned or professionally rigged characters. Authored PBR texture sets, detailed environment assets, full animation sets, sound design, advanced navigation/pathfinding, full mobile UX, save/load, optimization and verified Windows/Android exports remain production tasks. No APK or EXE is claimed until a real export is built and tested.

## Platform exports
Windows and Android export require Godot export templates. Android additionally requires the Android SDK/JDK and configured export presets. See [Funplay setup](FUNPLAY_SETUP.md) for optional local AI-assisted development.
