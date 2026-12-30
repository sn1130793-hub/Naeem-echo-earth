# ECHO EARTH production roadmap

## Phase 0 — source audit
- Preserve the existing Three.js prototype.
- Audit input, camera, combat, enemy behavior, HUD and mobile layout.
- Remove duplicate DOM IDs and fix gameplay/UI issues before adding features.

## Phase 1 — playable 3D vertical slice
- Unity LTS project for Windows and Android.
- Third-person character controller and camera.
- One small abandoned-city level with collision and navigation.
- One enemy type, one weapon, health/ammo/loot loop.
- Icon-first HUD and touch controls.
- Placeholder assets allowed only during this phase.

## Phase 2 — visual production
- Rigged survivor and zombie models with locomotion/combat animations.
- PBR materials, baked lighting where appropriate, sky/fog and environment dressing.
- Modular buildings, props, vegetation and debris.
- PC Ultra / High / Medium and Android Low / Medium presets.
- LODs, occlusion culling, texture compression and profiling.

## Phase 3 — content and release
- Inventory, crafting, survival meters, missions and save system.
- Audio, effects, settings, localization and accessibility.
- Device testing, performance budgets, QA and release builds.

## Definition of done for the first slice
- Runs on Windows and a representative Android device.
- Stable third-person movement and camera.
- One complete combat encounter and one collectible objective.
- No duplicate HTML IDs in the web reference prototype.
- HUD communicates core state primarily through icons.
