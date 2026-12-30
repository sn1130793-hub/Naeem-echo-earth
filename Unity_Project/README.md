# ECHO EARTH — Unity project

Unity editor target: **2022.3 LTS**. Open this folder (not the repository root) with Unity Hub.

## First launch
1. Open `Unity_Project` in Unity 2022.3 LTS.
2. Wait for Package Manager to resolve URP, Input System, AI Navigation, Timeline and Cinemachine.
3. From the Unity menu choose **ECHO EARTH → Build Starter Scene**.
4. Open `Assets/Scenes/EchoEarth_Prototype.unity` and press Play.
5. To test NavMesh zombies, add/bake a NavMesh surface using AI Navigation.

## Included
- Cross-platform gameplay source: player health/movement, PC input provider, mobile input data provider, inventory, loot, melee, zombie navigation/health, wave manager, camera and world lighting.
- A procedural greybox city builder and Editor scene-generation command.
- Quality tiers and rendering setup helpers.

## Current limitations
This is a source project and greybox prototype scaffold, not a finished commercial game. Realistic human/zombie meshes, facial rigs, clothing, motion-captured animations, weapon art, authored environment assets, UI prefabs, audio assets and final lighting/post-processing still need to be integrated. Mobile touch UI wiring and device-specific performance validation are also outstanding. No APK/EXE has been built or tested by this repository automation.
