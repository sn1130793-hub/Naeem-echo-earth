# ECHO EARTH — Production Roadmap

This is the active production plan for the Godot 4.8 project. The target is a third-person zombie-survival game for Windows PC and Android. "AAA quality" is the visual and gameplay ambition, not a claim about the current build.

## Release gates

### Gate 1 — Stable playable vertical slice
- [x] Third-person movement, camera, shooting, ammunition and reload
- [x] Zombie chase/attack, wave progression and kill tracking
- [x] Health, pickups, restart and basic touch controls
- [x] Procedural city blockout, lighting, fog, road props and abandoned vehicles
- [x] Sprint stamina drain/recovery and HUD meter
- [x] Live remaining-hostile counter in the survival HUD (CI passed on commit 7e4e653f)
- [x] Add next-wave intermission countdown to the HUD (Godot, Windows/Web export, and Android APK workflows passed on commit 428ed0fa; Pages deploy was still running at last check)
- [x] Show the live wave objective and area-secured state in the HUD (verified by successful Godot, Windows/Web, Android and Pages workflows on commit 2196e1a4)
- [x] Show short pickup feedback for ammo and actual health restored (verified by successful Godot, Windows/Web, Android and Pages workflows on commit 2196e1a4)
- [x] Add HUD feedback for reload start/completion and empty-ammo states (Godot, Windows/Web, Android and Pages workflows passed on commit 8fd10ee5; runs 53085696852, 53085696800, 53085696829 and 53085696949)
- [x] Verify latest Godot headless import and main-scene launch after stamina and pause-menu changes (GitHub Actions passed)
- [ ] Playtest desktop controls and touch controls on real devices
- [x] Add cross-platform pause/resume menu (GitHub Actions passed); [x] release held movement/fire inputs when pausing (commit 466fd47b; Godot, Windows/Web, Android and Pages workflows passed on commit 31e1cbfa); [ ] settings and tutorial flow remain

### Gate 2 — Production art
- [ ] Replace survivor placeholder with a licensed rigged character and locomotion/aim/reload/death animations
- [x] Generate an original procedural Blender survivor GLB as a CI artifact (first successful export on commit 4034da03; artifact retained for 30 days); [ ] inspect in Blender/Godot, rig/animate, and integrate into gameplay
- [x] Add procedural zombie leg gait animation synced to movement (commit e3042e26; CI validation pending)
- [ ] Add at least three distinct rigged zombie variants and hit/death animations
- [ ] Replace blockout buildings, road props and vehicles with modular production assets
- [ ] Add weapon meshes, muzzle/impact effects and animation
- [x] Generate first 2K PBR base-colour, normal, roughness and height maps on Kaggle CUDA (Tesla T4 x2; output artifact from run 53161966558); [ ] art review, AO map, material tuning and in-engine integration remain
- [ ] Add ambience, footsteps, weapons, zombie vocals and UI audio

### Gate 3 — Game systems
- [ ] Inventory, weapon switching, loot interaction and healing feedback
- [ ] Navigation/pathfinding and robust zombie obstacle handling
- [ ] Save/load, settings, audio controls and quality presets
- [x] Add a one-time wave-clear survival reward (+24 reserve ammo and up to +10 health) during each intermission (commit 31e1cbfa; Godot, Windows/Web, Android and Web deploy workflows passed)
- [ ] Expand mission/objective loop and balance wave progression

### Gate 4 — Platform release
- [x] Windows export artifact generated and retained by GitHub Actions; [ ] launch/smoke-test on a real Windows machine
- [x] Android preset, matching export templates, SDK/JDK and debug APK exported by GitHub Actions (debug-signed); [ ] install and test on a physical device
- [ ] Touch UX, aspect ratios, thermal and performance tests on physical Android devices
- [ ] Mobile renderer/effects scalability and memory profiling
- [ ] Release signing stored outside source control

## Build and verification policy
- GitHub Actions headless import/launch must pass after every gameplay code change.
- Web and Windows exports must be generated as real artifacts before being called ready.
- Android is not ready until a real APK is exported and installed/tested on a device.
- Kaggle T4 is an optional asset-processing resource. Count GPU work only after confirming CUDA execution and inspecting downloadable outputs; the 2027-01-01 run 53161966558 confirmed CUDA on two Tesla T4 GPUs and produced four 2048×2048 PBR maps plus a starter ZIP (artifact 18411300148). The generated maps are not yet integrated into Godot.
- Use only original or properly licensed redistributable assets. Never commit API tokens, passwords, signing keys or keystores.

## Current honest status
The repository contains a Godot 4.8 survival prototype with five generated rigged hero GLBs, a rigged zombie and boss GLB, and an original Blender-authored animation set (Idle, Walk, Run, Attack, Hit, Death and Reload). The GLB assets were regenerated and committed by the Blender asset workflow on 2027-01-02 (commit `2e3e526f570d`). The current gameplay code commit `062b4535` passed Godot project check, Windows/Web builds, Android APK export and Web deployment. These CI results confirm automated import/build/export/deployment only; they do not prove the animation quality in a live play session or physical-device readiness. The art is still stylized procedural work and is not photorealistic AAA production art. Historical baseline was commit 2196e1a4228fa14504c4418fae27de2e031ef03d: Godot headless import/main-scene launch passed (run 53075934518), Windows/Web exports passed (run 53075934495), Android debug APK export passed (run 53075934496), and GitHub Pages deployment passed (run 53075934525). A subsequent reload/empty-ammo feedback improvement was committed in 00dec2fd, f1161190 and 8fd10ee5; those earlier validation workflows were later superseded by newer successful runs. Subsequent asset-pipeline commits 6c7d0526, 14fe3e7e, c8cb4eb9 and 4034da03 do not change Godot gameplay files; the 3D Survivor workflow initially failed on 14fe3e7e, then passed on 4034da03 after installing NumPy, producing artifact ECHO-EARTH-3D-SURVIVOR (372,989 bytes, artifact ID 18378010506). The latest retained Windows/Web artifact is ECHO-EARTH-WINDOWS-AND-WEB (run 53075934495); the latest retained Android artifact is ECHO-EARTH-ANDROID-DEBUG-APK (run 53075934496). Pickup feedback for ammo and health is implemented. The Windows executable still needs a real-machine smoke test; the Android debug APK still needs physical-device installation, touch UX and performance testing. The survivor/zombies and city are still procedural placeholders. An original procedural Blender survivor GLB has now been generated successfully and retained as a GitHub Actions artifact; it is not rigged or animated, has not yet been reviewed in-engine, and is not integrated into gameplay. Mission flow, settings/tutorial, production art and full zombie navigation remain unfinished. No finished AAA release is claimed.


## Latest gameplay update
- Wave-clear intermissions now grant +24 reserve ammo and restore up to 10 health exactly once per cleared wave. The reward is sent through existing HUD signals. Commit: `31e1cbfad6a196ee17b9a4fa8a303fd5a7a05229`. Automated validation is pending; do not treat this feature as verified until Godot, Windows/Web and Android workflows pass.


## Latest verified progress
- Commit `31e1cbfad6a196ee17b9a4fa8a303fd5a7a05229` passed Godot project check (run 53127086370), Web deployment (53127086320), Android APK export (53127086295), and Windows/Web builds (53127086294). The wave-clear reward is validated by those workflows.
- Commit `e3042e26878dfe651b1222e8634318f18388a8fd` adds a simple leg gait to the procedural zombies. Its automated validation is pending; this is not a rigged animation system.


## Latest validation refresh — 2027-01-01
- Procedural zombie leg gait commit `e3042e26878dfe651b1222e8634318f18388a8fd`: Godot check `53127347903`, Windows/Web build `53127347881`, Android APK `53127347984`, and Web deployment `53127347882` all completed successfully.
- Documentation/packaging commit `ed4ad64c8805f7f30ece6b053ee637214d5af370`: Auto Package run `53127354364` completed successfully.
- These automated workflows confirm import/build/export/deployment steps only; they do not replace in-game playtesting or physical-device tests. The project remains a greybox prototype, not a finished AAA release.


## Latest GPU asset pipeline — 2027-01-01
- Kaggle GPU workflow `53161966558` completed successfully on commit `6cd3d6f4dca55c6094db9d4a1e2916678cf0c736`; both Tesla T4 devices were visible, PyTorch reported CUDA available, and the notebook saved 2048×2048 BaseColor, Height, Normal and Roughness maps using the CUDA device.
- GitHub Actions retained output artifact `ECHO-EARTH-KAGGLE-GPU-OUTPUT` (artifact ID `18411300148`, approximately 41.3 MB; expires 2027-01-08). The generated PBR maps still need art review, AO/quality refinement and integration into the Godot materials; this is not a finished environment-art pass.

## Latest boss HUD hardening — 2027-01-02
- Commit `c357e290e3cc0fe381530af29814c80f1e019062` clamps the mutant boss HUD maximum to at least 1 and current health to the valid 0..maximum range, preventing invalid bar values or an over-maximum display.
- Godot check, Windows/Web export, Android APK export and Web deployment were queued for this commit at the time of this update (runs 53244289081, 53244289095, 53244289167 and 53244289078). Do not mark this change verified until those runs complete successfully.
- The prior boss-health implementation on commit `45961624531f03ba5ffa7489b6796aa80a8e55d6` passed all four workflows: Godot 53243082451, Windows/Web 53243082507, Android 53243082372 and Web deployment 53243082522.

## Latest code audit — 2027-01-02
- Confirmed the current Godot scene still creates five visually distinct procedural survivor variants and includes a lightweight sine-wave walk/run limb animation in `Godot_Project/scripts/player.gd`; the zombie script also includes a simple procedural gait. These are primitive placeholder meshes/animations, not imported rigged character assets or production animation clips.
- The standalone Blender survivor GLB generated by the asset workflow is still not present in the Godot project tree and is not integrated into gameplay. The asset workflow currently uploads it as a CI artifact only.
- Important release blocker found during source inspection: the current `Godot_Project/scripts/player.gd` ends after its visual `_process` animation code and does not define a `_physics_process`, firing/reload handlers, or the capsule helper methods called by `_build_survivor_visual`. A successful headless import/export alone does not prove the player can move, shoot, or instantiate its visual correctly. The next highest-impact task is to restore/verify the complete player controller and its visual helper functions before integrating the standalone GLB. Do not claim the game is fully playable until this is corrected and exercised in-game.
- Latest boss HUD safety change commit `c357e290e3cc0fe381530af29814c80f1e019062` passed Godot check (run 53244289081), Windows/Web build (53244289095), Android APK (53244289167), and Web deploy (53244289078). Documentation/packaging commit `0edbf1b0459505114b85c432c8cb1a0082ed6854` passed Auto Package run 53244298611.

## 2027-01-02 controller restoration

- Commit `79d4d6f` restores the missing player-controller methods in `Godot_Project/scripts/player.gd`: procedural capsule/material helpers, mouse/touch camera look, physics movement, sprint stamina, hitscan firing, reload, ammo/health pickups, and player damage/death handling.
- This addresses the missing-method and missing-`_physics_process` source audit recorded above. It does not establish a verified playable release until the headless Godot check and platform build/deploy workflows complete successfully and gameplay is exercised.
- Validation at commit time: Godot project check, Windows/Web game builds, Android APK, and Web deployment were triggered and observed running. Record final outcomes only after inspecting their completed workflow runs.
- 3D asset status remains unchanged: the repository tree still has no committed `.glb`/`.gltf` model; the separately generated Blender survivor artifact is not yet integrated into the Godot scene. Rigged animation and final character integration remain outstanding.


## Latest automated animation pass — 2027-01-02
- Commit `9d35afbbdf7f2ed5a987bb378f0c393564293177` improved the original Blender animation authoring for all generated characters: stronger idle breathing and posture sway, clearer walk/run stride and knee lift, and multi-stage attack anticipation/impact/recovery, hit reaction, death collapse and reload handling.
- GitHub Actions Blender workflow `53318694840` completed successfully and committed regenerated GLB assets in commit `2e3e526f570d`. This updates the five hero models, zombie and boss models, and the city asset bundle using the improved animation generator.
- Previous gameplay commit `062b45358f222e6221ce770f8eebd05c79360a06` passed all four checks: Godot project check `53287118064`, Android APK `53287118096`, Windows/Web builds `53287118097`, and Web deployment `53287118134`.
- The asset-regeneration workflow succeeded, but the regenerated GLBs still require in-engine animation preview and real gameplay review. Do not describe the art as photorealistic or AAA-complete, and do not treat CI export success as a real-device playtest.
- Kaggle GPU is not used by this Blender GitHub Actions run; this specific asset generation used the Blender workflow on a GitHub-hosted runner. Only count Kaggle GPU execution when a fresh Kaggle run confirms CUDA and output artifacts.


## Latest character animation verification gate — 2027-01-02
- Confirmed all seven character GLBs are committed under `Godot_Project/assets/characters/`: five heroes, one zombie and one boss.
- Added `Godot_Project/tests/character_asset_smoke_test.gd` to load each GLB and verify that an AnimationPlayer exposes non-empty Idle, Walk, Run, Attack, Hit, Death and Reload clips.
- Added this smoke test to `.github/workflows/godot-check.yml` after project import and main-scene headless launch. Test implementation commit: `eeb66630a88f25ce2e39ab51fad0e57b2ae02f79`; workflow integration commit: `bc3d2cd7c65f4efae07b683dedd1ea7b9e50f357`.
- Validation is pending on the latest commit. The earlier four workflows passed on `3ab364a5`; the new animation smoke test has not yet passed. Even a passing smoke test proves clip presence and non-zero duration, not visual quality or correct in-game blending. Real gameplay preview and desktop/Android device testing remain release gates.

## Stage 1 focus — 2027-01-02
- Scope decision: pause work on stages 2–5. All development effort is focused on completing and validating Stage 1 (Abandoned City) before any later-stage production begins.
- Stage 1 completion gates: (1) five selectable heroes load correctly in the live scene; (2) imported hero, zombie and boss GLBs display and play their authored clips in-game; (3) zombie wave combat, boss encounter, pickups, reload, death/restart and pause flow work in a real play session; (4) city collision/navigation and mission objective are reliable; (5) mobile touch controls and PC controls are playtested; (6) Windows, Web and Android builds are generated and smoke-tested on target devices.
- Current automation evidence: animation-clip smoke test passed in Godot project check run 53332609839 on commit bc3d2cd7. Windows/Web game build run 53332596193, Android APK run 53332595964, and Web deployment run 53332595915 completed successfully for commit eeb66630. These are CI/import/export/deploy checks only; they do not prove visual animation quality or actual device gameplay.
- The five hero, zombie and boss GLBs and their authored clips are present, but in-engine visual review and real gameplay/device validation remain open. Stage 1 is not declared complete.
- Tooling policy: use the existing GitHub Actions Blender asset pipeline for repeatable asset generation and GitHub Actions for Godot checks/exports. Use Kaggle T4×2 only for tasks explicitly run in the Kaggle notebook with CUDA confirmed; GitHub-hosted Actions do not inherit Kaggle GPU access. Do not add unrelated integrations until a concrete asset or build task needs them.


## Latest validation — 2027-01-02 (commit 872906be)
- Fixed the hostile objective counter so it counts only still-valid enemy instances, for both normal waves and mutant boss waves. Commit: `872906be344c4b6908df19934e35f5591f325c8d`.
- All four workflows passed on this commit: Godot project check `53347156737`, Windows/Web game builds `53347156740`, Android debug APK `53347156715`, and GitHub Pages deployment `53347156701`.
- Verified retained build artifacts: `ECHO-EARTH-WINDOWS-AND-WEB` (53,775,409 bytes; artifact 18485391713), `ECHO-EARTH-ANDROID-DEBUG-APK` (57,855,033 bytes; artifact 18485885495), and Pages web export `echo-earth-web-pages` (12,648,613 bytes; artifact 18485815781). These confirm exports, not physical device playtests.
- Retrieved and reviewed the previously generated Kaggle PBR package (artifact 18411300148): it contains 2048×2048 BaseColor, Height, Normal and Roughness maps for weathered concrete. The maps remain outside the Godot project and have not been integrated or accepted as production-quality textures; visual review is still required before use.
- Current Stage 1 blockers remain: verify character animation visually in a live gameplay session, replace/upgrade stylized procedural character and city art to production quality, complete environment PBR material integration, and perform physical Windows/Android device tests. No AAA or release-ready claim is made.
