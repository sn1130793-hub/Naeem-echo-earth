# ECHO EARTH

A third-person survival game targeting Android and PC.

## Current source
- `Web_Game/index.html`: Three.js browser prototype.
- `Unity_Source/`: early Unity C# gameplay scripts (movement, input, zombie AI, inventory, health, combat and city blockout).

## Target
A polished 3D survival experience with a PUBG-inspired third-person camera and icon-first HUD. This is an original game direction, not a copy of PUBG assets or branding.

## Development direction
1. Stabilize the existing browser prototype and preserve it as a playable reference.
2. Build the production game in Unity: third-person controller, camera, animation-ready character rig, modular environment, combat, survival loop and mobile/desktop input.
3. Replace placeholder cubes with licensed or original rigged 3D assets; add animation, PBR materials, lighting and optimized LODs.
4. Use icon-only HUD controls with accessible tooltips/settings where needed.
5. Profile on target Android and PC hardware. Ultra-quality settings are intended for capable PCs; Android needs scalable quality presets.

## Tooling
- Unity LTS for the main cross-platform game.
- Blender for original 3D models, rigs and environment assets.
- GitHub for source control and releases.
- Kaggle GPU is optional for AI/model experiments and asset-generation workflows; it does not remotely render or accelerate the running game.

## Important
The uploaded source archive currently contains scripts and a browser prototype, not a complete Unity project. Unity scenes, project settings, packages, character models, animations, textures and audio still need to be added before a Unity build can be produced.


## Unity project

The Unity 2022.3 LTS project scaffold is in [Unity_Project](Unity_Project/README.md). It contains the gameplay scripts, an Editor command to generate a greybox starter scene, and Windows/Android build menu commands. See [project structure](docs/UNITY_PROJECT_STRUCTURE.md), [build pipeline](docs/BUILD_PIPELINE.md), and [asset requirements](docs/ASSET_REQUIREMENTS.md).

**Status:** source scaffold and build tooling are committed. The starter scene is generated inside Unity Editor; no APK/EXE has yet been built or device-tested. Production character models, animation, environment art, full UI and final audio remain to be integrated.


## New primary project: Godot 4

ECHO EARTH is now moving to a Godot 4 cross-platform project under [Godot_Project](Godot_Project/README.md). The first playable greybox foundation includes a third-person survivor, mouse/touch look, movement, shooting, chasing zombies, health, waves, procedural city blocks and HUD. The previous Unity scaffold is retained as a legacy archive, not the primary direction.

[Engine and AI workflow decision](docs/ENGINE_DECISION.md) · [Funplay setup](Godot_Project/FUNPLAY_SETUP.md)

**Build status:** Godot project files are committed; runtime execution and Windows/Android exports still require Godot installed and must be tested locally.
