# ECHO EARTH — Unity gameplay integration

This repository currently contains source components and a browser prototype, not a complete Unity project. Create a Unity 2022.3 LTS or Unity 6 project and copy the scripts in `Unity_Source/` into `Assets/EchoEarth/Scripts/`.

## Minimum scene setup
1. Create a scene named `SurvivalCity`; add a ground plane, colliders, lighting, and a baked or realtime navigation surface.
2. Create a Player object tagged `Player` with a CharacterController, camera rig, and the existing movement/input scripts. Add `EchoWeapon` to the weapon object and assign the camera, muzzle, optional effects, and hit layers.
3. Add `EchoGameManager` to a scene-level GameObject. Connect its health/scrap/death UnityEvents to the HUD and game-over panel.
4. Make a Zombie prefab with collider, Animator, navigation/movement AI, and `EchoZombieHealth`. Ensure the AI stops and the object is destroyed when health reaches zero.
5. Add `EchoWaveSpawner` to a scene object; assign the zombie prefab and at least four spawn-point transforms outside the player's starting area.
6. Make loot prefabs with trigger colliders and `EchoLootPickup`. Set the type and amount in the Inspector.
7. Add mobile UI buttons wired to `EchoWeapon.TryFire` and `EchoWeapon.Reload`; connect movement UI to the mobile input provider.

## Important integration notes
- `EchoWeapon` uses a center-screen camera raycast. Put the player camera on the correct layer and configure `hitMask` to include zombie hit colliders.
- `EchoLootPickup` requires the player root to have the configured tag (default: Player). Ammo pickups find an EchoWeapon in the player's children.
- `EchoWaveSpawner` expects zombie prefabs to destroy themselves after death. `EchoZombieHealth` does this automatically.
- Use URP for the shared Android/PC renderer. Enable HDR and soft shadows on PC; use scalable shadow distance, render scale, and post-processing on Android.
- Use licensed or original character, animation, audio, environment, and texture assets. The scripts do not include those assets.

## Current completion status
The repository includes a playable Three.js browser prototype, Unity gameplay scripts, quality/lighting/HUD scripts, a Kaggle procedural PBR starter notebook, and GitHub source packaging automation. A shippable Android APK/Windows build still requires a real Unity project, imported assets, scene/prefab wiring, platform SDKs, and Editor build/test passes.
