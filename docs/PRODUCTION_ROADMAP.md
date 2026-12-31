# ECHO EARTH — Production Roadmap

This is the active production plan for the Godot 4.8 project. The target is a third-person zombie-survival game for Windows PC and Android. "AAA quality" is the visual and gameplay ambition, not a claim about the current build.

## Release gates

### Gate 1 — Stable playable vertical slice
- [x] Third-person movement, camera, shooting, ammunition and reload
- [x] Zombie chase/attack, wave progression and kill tracking
- [x] Health, pickups, restart and basic touch controls
- [x] Procedural city blockout, lighting, fog, road props and abandoned vehicles
- [x] Sprint stamina drain/recovery and HUD meter
- [ ] Verify latest Godot headless import and main-scene launch after stamina changes
- [ ] Playtest desktop controls and touch controls on real devices
- [ ] Add pause/settings and objective/tutorial flow

### Gate 2 — Production art
- [ ] Replace survivor placeholder with a licensed rigged character and locomotion/aim/reload/death animations
- [ ] Add at least three distinct rigged zombie variants and hit/death animations
- [ ] Replace blockout buildings, road props and vehicles with modular production assets
- [ ] Add weapon meshes, muzzle/impact effects and animation
- [ ] Author PBR base-colour, normal, roughness and AO materials
- [ ] Add ambience, footsteps, weapons, zombie vocals and UI audio

### Gate 3 — Game systems
- [ ] Inventory, weapon switching, loot interaction and healing feedback
- [ ] Navigation/pathfinding and robust zombie obstacle handling
- [ ] Save/load, settings, audio controls and quality presets
- [ ] Mission/objective loop and balanced wave progression

### Gate 4 — Platform release
- [ ] Windows export artifact verified and smoke-tested
- [ ] Android preset, matching export templates, SDK/JDK and debug APK
- [ ] Touch UX, aspect ratios, thermal and performance tests on physical Android devices
- [ ] Mobile renderer/effects scalability and memory profiling
- [ ] Release signing stored outside source control

## Build and verification policy
- GitHub Actions headless import/launch must pass after every gameplay code change.
- Web and Windows exports must be generated as real artifacts before being called ready.
- Android is not ready until a real APK is exported and installed/tested on a device.
- Kaggle T4 is an optional asset-processing resource. A successful Kaggle notebook run does not mean GPU work was performed on the game or that assets were produced; verify output artifacts before counting that work.
- Use only original or properly licensed redistributable assets. Never commit API tokens, passwords, signing keys or keystores.

## Current honest status
The repository currently contains a playable greybox prototype and a Web deployment. The survivor/zombies and city are still procedural placeholders. A Windows export workflow exists, but each build must be verified from its artifact. Android export is not configured yet. No finished AAA release or Android APK is claimed.
