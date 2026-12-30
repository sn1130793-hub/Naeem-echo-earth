# ECHO EARTH engine and AI workflow decision

## Chosen direction
- **Runtime engine:** Godot 4 — open-source 3D engine with Windows and Android export paths.
- **AI game-development workbench:** Funplay — optional local desktop agent workspace with a documented Godot 4 adapter/MCP bridge.
- **Source of truth:** this GitHub repository; the project files are committed under `Godot_Project/`.

## Why this combination
Funplay is not itself a game engine. It is an AI workbench that edits and inspects real engine projects. Its public README documents Godot 4 project onboarding, bridge installation and diagnostics, alongside Unity and Cocos support. Godot is the actual runtime/editor that opens, runs and exports the game.

## Important boundary
A GitHub connection does not launch a desktop engine or install Funplay on the user's computer. Funplay and Godot must be installed and connected locally. This assistant can create and commit project files in GitHub, but cannot claim to have operated a local editor, generated a local APK/EXE, or validated a runtime without the corresponding execution results.

## X Engine
The name “X Engine” is ambiguous. No specific authoritative game-engine product matching that exact name was established during this review, so it is not selected as the foundation. If the user supplies its exact product link, it can be evaluated against Godot and Funplay.

## Production quality
The current Godot milestone is a playable greybox foundation. High-fidelity character models, animation, environment art, audio, complete inventory/save systems, QA and platform builds remain required before calling the game production-ready.
