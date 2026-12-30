# ECHO EARTH — Unity project structure

`Unity_Project/` is the Unity 2022.3 LTS project root.

- `Assets/Scripts/` — gameplay, player, inventory, loot, zombie, combat, camera, audio and quality scripts.
- `Assets/Editor/EchoEarthProjectBuilder.cs` — editor command that generates a playable greybox starter scene and basic materials.
- `Assets/Scenes/` — generated starter scene location.
- `Assets/Materials/` — generated starter material location.
- `Packages/manifest.json` — URP, Input System, AI Navigation, Timeline and Cinemachine package declarations.
- `ProjectSettings/ProjectVersion.txt` — Unity editor version pin.

## Build the starter scene

1. Open `Unity_Project` in Unity 2022.3 LTS.
2. Allow packages to resolve.
3. Use **ECHO EARTH → Build Starter Scene**.
4. Open `Assets/Scenes/EchoEarth_Prototype.unity`.
5. Bake a NavMesh before enabling zombie navigation.
6. Configure Android and Windows build targets and test on devices.

The builder creates a greybox scene using Unity primitives. It does not create realistic human characters, final animation, voice acting, authored city art, or finished platform builds. Those require licensed art assets and actual Unity build/test runs.