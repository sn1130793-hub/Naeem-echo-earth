# Unity project setup

The current archive is a source-code starter pack, not a complete Unity project. Create a new Unity LTS 3D project before importing these scripts.

## Recommended project configuration
- Unity LTS, Universal Render Pipeline (URP).
- Platforms: Windows x86-64 and Android (IL2CPP, ARM64).
- Input: keep the existing `InputRouter` abstraction and configure desktop and touch providers.
- Android: start with Vulkan where supported and retain OpenGL ES fallback testing.
- PC: create a separate Ultra quality profile; do not force Ultra settings on mobile.

## Import sequence
1. Create a Unity 3D URP project.
2. Copy the contents of `Unity_Source/` into `Assets/EchoEarth/Scripts/`.
3. Resolve compile errors and assign serialized references in the Inspector.
4. Create a test scene with a ground plane, colliders, a player object with CharacterController, InputRouter and SurvivorMotor, plus a camera rig.
5. Add enemy prefabs with colliders, navigation setup and the project's ZombieAI dependencies.
6. Add the IconHudBinder and connect UI Images/Sliders.
7. Add a licensed or original rigged humanoid character and configure its Animator. The current archive does not include character meshes or animations.
8. Build and profile Windows and Android separately.

## Icon-first HUD
Use recognizable icons for health, stamina, hunger, thirst, inventory, map, interact and combat. Use bars/rings for continuous values. Avoid putting essential gameplay information only in color; provide shape/state changes and optional accessibility descriptions.

`IconHudBinder.cs` supplies a small binding component for health, stamina, hunger and thirst bars. It intentionally does not create the Canvas or invent icon artwork; assign your own sprites in the Inspector.

## Visual quality plan
- Replace blockout geometry with modular environment meshes and PBR materials.
- Use a rigged survivor and enemy with authored locomotion, idle, attack and hit animations.
- Use baked lighting for static interiors and limited real-time lights for dynamic gameplay.
- Add LOD groups, occlusion culling, texture compression and GPU/CPU profiling.
- Provide scalable quality levels: PC Ultra/High/Medium and Android High/Medium/Low.

## Asset licensing
Use original assets or assets whose licenses permit commercial game distribution. Do not extract PUBG models, sounds, maps, logos or other proprietary content.
