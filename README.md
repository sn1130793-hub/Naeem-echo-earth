# ECHO EARTH

A third-person zombie-survival game targeting Windows PC and Android.

## Current engine

**Godot 4.8 is the active game project** in [Godot_Project](Godot_Project/README.md). The older Unity source and browser prototype are retained as reference/legacy material; they are not the active production runtime.

## Play the current web build

https://sn1130793-hub.github.io/Naeem-echo-earth/

## Current prototype systems

- Third-person survivor controller, camera, keyboard/mouse and touch input foundation.
- Hitscan shooting, ammunition, reload, health and damage.
- Zombie chase/attack AI, waves, loot pickups and HUD.
- Procedural greybox city, road markings, building collision, lighting and atmospheric effects.
- GitHub Actions headless import/launch check and Web export/deployment.

## Build and test

1. Install **Godot 4.8**.
2. Open Godot_Project/project.godot.
3. Run the main scene with F6/F5.
4. Review the [GitHub Actions](https://github.com/sn1130793-hub/Naeem-echo-earth/actions) results for automated checks and Web exports.

See:
- [Godot project guide](Godot_Project/README.md)
- [Android export setup](Godot_Project/ANDROID_EXPORT.md)
- [Build pipeline](docs/BUILD_PIPELINE.md)
- [Asset requirements](docs/ASSET_REQUIREMENTS.md)

## Honest production status

This is a playable greybox prototype, **not a finished AAA release**. Character and zombie meshes are procedural placeholders. Production character models, animation sets, authored PBR materials, detailed environment art, sound, advanced navigation, polished mobile controls, save/load, device profiling and verified Windows/Android release builds remain to be completed.

GitHub Actions has successfully generated Windows/Web exports and an Android debug APK; these are CI artifacts, not yet verified on physical devices. A Kaggle CUDA run using two Tesla T4 GPUs generated 2048×2048 base-colour, normal, roughness and height maps (artifact retained in Actions). Those maps still require art review and integration into Godot. The procedural survivor GLB also remains unreviewed, unrigged and unintegrated. Physical Windows/Android testing and production art are still outstanding.

## Platform and performance direction

- Windows: keyboard/mouse, higher visual-quality settings.
- Android: touch-first controls, scalable effects and mobile renderer.
- Keep gameplay shared across platforms; profile on real target devices before setting final quality defaults.

## Asset licensing

Only use original assets or assets with licenses that permit the intended distribution. Do not commit private signing keys, keystores, passwords or API tokens.
