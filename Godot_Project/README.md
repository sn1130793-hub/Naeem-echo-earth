# ECHO EARTH — Godot Edition

Godot 4 is the primary engine target for the cross-platform ECHO EARTH project. The earlier Unity source remains in the repository as a legacy archive.

## Run the project
1. Install Godot 4.3 or newer.
2. Import `Godot_Project/project.godot`.
3. Press F6/F5 (or Play).
4. Desktop: WASD move, Shift sprint, mouse look, left mouse fire, R reload, Esc releases the mouse.
5. Touch: use the on-screen movement, sprint, fire and reload controls; swipe the right side to look.

## Current playable systems
- Third-person survivor controller and follow camera.
- Hitscan firearm with magazine, reserve ammunition and timed reload.
- Health, damage and game-over state.
- Zombie chase/attack AI with health scaling across waves.
- Procedural blockout city with collision, building facades, road markings, shadows and filmic tonemapping.
- Collectible ammunition and medkit pickups.
- HUD with health, wave, eliminations and ammunition.
- Desktop controls and a basic touch-control foundation.
- GitHub Actions headless import/launch check.

## Honest production status
This is an expanding playable prototype, not yet a finished AAA release. Character models, rigging, animation, authored PBR materials, detailed level art, sound design, advanced navigation, full mobile UX, save/load, optimization and tested Windows/Android exports remain production tasks. No APK or EXE is claimed until a real export is built and tested.

## Platform exports
Windows and Android export require Godot export templates. Android additionally requires the Android SDK/JDK and configured export presets. See [Funplay setup](FUNPLAY_SETUP.md) for optional local AI-assisted development.
