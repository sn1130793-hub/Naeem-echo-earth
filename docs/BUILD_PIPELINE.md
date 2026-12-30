# Build pipeline

The Unity Editor menu includes:
- **ECHO EARTH → Build Starter Scene** — generates a primitive greybox scene and starter materials.
- **ECHO EARTH → Build → Windows 64-bit** — builds the generated scene to `Builds/Windows/EchoEarth.exe`.
- **ECHO EARTH → Build → Android** — switches to Android and builds `Builds/Android/EchoEarth.apk`.

Requirements:
- Unity 2022.3 LTS.
- Install Windows Build Support (IL2CPP) for Windows builds.
- Install Android Build Support, Android SDK & NDK Tools, and OpenJDK for Android builds.
- Bake NavMesh data before testing agents that use Unity NavMeshAgent.

These scripts define build steps; they do not mean builds have already run. Builds must be executed in Unity on a configured machine, then tested on actual Windows and Android devices.
