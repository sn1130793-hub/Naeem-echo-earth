# Ultra rendering and cross-platform graphics plan

## Pipeline decision
Use **URP** for the shared Android + Windows game. HDRP is not the shared target because it is not suitable for the Android build. A PC-only HDRP experiment can be maintained later if the project splits its rendering pipeline.

## Feature implementation matrix

| Feature | Windows Ultra | Android |
|---|---|---|
| PBR materials | Full metallic/roughness maps, high texture resolution | Compressed maps, reduced resolution |
| Soft shadows | High-resolution cascaded main-light shadows | Short distance, lower resolution |
| HDRI | Skybox/cubemap plus reflection probes | Baked environment lighting and probes |
| Planar reflections | Selected water/mirror surfaces only | Prefer reflection probes or cubemap |
| Volumetric fog | URP-compatible volumetric solution/custom renderer feature, profile GPU cost | Height fog / layered particle fog |
| Particles | GPU-friendly VFX/particles with collision budgets | Reduced count, simpler shaders |
| Color grading | URP Volume: Tonemapping, Color Adjustments, White Balance, Bloom | Same artistic grade with lower-cost overrides |

## URP setup
1. Install the Universal RP package using Package Manager.
2. Create separate URP Pipeline Assets: Android Low, Android Medium, Android High, PC High and PC Ultra.
3. Assign the correct assets in Project Settings > Graphics and Quality.
4. Set the main directional light to use soft shadows on PC; use short-distance shadows on mobile.
5. Create a Global Volume and add Tonemapping (ACES), Color Adjustments, White Balance and restrained Bloom.
6. Use an HDRI/cubemap skybox and Reflection Probes. Bake static environment lighting where possible.
7. Add planar reflections only to a small number of visible surfaces. They are expensive and should be disabled on mobile.
8. URP does not provide the same built-in volumetric-fog workflow as HDRP. For the shared game, use a URP-compatible solution and a cheaper height-fog/particle fallback on Android.
9. Use Particle Systems for dust, rain, muzzle flashes, sparks and smoke; cap particle counts per quality tier.
10. Profile GPU time, CPU time, memory and thermal behavior on real target devices.

## Quality controller
Add `Unity_Source/EchoQualitySettings.cs` to a bootstrap GameObject. It applies conservative runtime limits based on the selected tier. Also configure the matching URP Pipeline Asset in the Editor: runtime QualitySettings alone cannot change every URP renderer feature or volume override.

## Art direction
Aim for grounded, cinematic survival visuals: physically plausible roughness, restrained saturation, cool ambient shadows, warm practical lights, readable silhouettes and fog that improves depth without hiding enemies or navigation cues.

## Performance rule
Ultra is a PC preset, not a universal default. Android must remain playable under sustained load; test thermal throttling and battery use. Planar reflections, volumetrics, high-resolution shadows and dense particles must be independently scalable.
