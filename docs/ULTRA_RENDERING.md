# ECHO EARTH rendering implementation notes

## Current committed building blocks
- `Unity_Source/EchoQualitySettings.cs`: scalable Android and PC quality tiers.
- `Unity_Source/EchoWorldLighting.cs`: HDRI skybox slot, ambient lighting, linear fog, soft directional shadows and realtime reflection-probe refresh.
- `Unity_Source/IconHudBinder.cs`: icon-first status HUD binding.
- `Kaggle/ECHO_EARTH_GPU_SETUP.ipynb`: CUDA verification and procedural PBR starter texture generation.

## Unity scene setup
1. Create a Unity LTS project with URP installed and add scripts under `Assets/EchoEarth/Scripts/`.
2. Assign a licensed HDRI skybox material, directional sun and Reflection Probe to `EchoWorldLighting`.
3. Bake lightmaps for static city geometry. Use soft shadow maps and device-specific shadow distance.
4. Import Kaggle PBR maps. Use BaseColor as Albedo, convert Roughness to Smoothness (`smoothness = 1 - roughness`), and set Normal texture type to Normal Map.
5. Planar reflections and true volumetric fog require URP renderer features/shaders; they are not provided by the bootstrap script and must be profiled carefully on Android.
6. Add LOD Groups, GPU instancing, occlusion culling, baked lighting and ASTC texture compression for Android.

## Quality targets
- PC Ultra: 4 cascades, high/very-high shadows, reflection probes, higher LOD bias and volumetric effects on capable hardware.
- Android: scalable shadow distance, baked lighting, reflection probes disabled on lower tiers, ASTC textures and a 30/60 FPS cap based on device.

## Important limitations
This repository is not yet a complete Unity project. HDRI files, character rigs, animation clips, production textures, URP renderer assets, planar-reflection feature and volumetric-fog shader are not all included. A finished PC/Android game requires those assets, scenes, packages, integration and device testing.
