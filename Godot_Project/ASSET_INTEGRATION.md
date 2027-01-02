# ECHO EARTH 3D Asset Integration

The procedural Blender asset pipeline generates the first integrated character and environment batch.

## Character assets

- `assets/characters/hero_rookie.glb`
- `assets/characters/hero_medic.glb`
- `assets/characters/hero_scout.glb`
- `assets/characters/hero_vanguard.glb`
- `assets/characters/hero_engineer.glb`
- `assets/characters/zombie_walker.glb`
- `assets/characters/boss_brute.glb`

The player controller loads the matching hero GLB by `hero_id`, and falls back to its procedural survivor when an asset is unavailable. The zombie controller selects the walker or boss model and retains its procedural fallback.

The Blender exporter creates Idle, Walk, and Run animation actions for each rig. The Godot runtime selects movement animations when an imported AnimationPlayer is available.

## Environment props

- `assets/environment/echo_city_props.glb`

The main scene adds this generated prop set to the existing procedural city dressing. This is an incremental environment-art pass; it does not replace the full city layout.

## Validation

The 3D asset workflow must finish successfully before treating generated GLBs as committed assets. Godot import/headless launch, Windows/Web exports, Android APK export, and Pages deployment are validated by their respective GitHub Actions workflows.
