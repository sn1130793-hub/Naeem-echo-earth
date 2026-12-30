# Optional AI workflow with Funplay

Funplay is an AI game-development desktop workbench, not a game engine itself. Its public project describes a real Godot 4 adapter, project opening, bridge installation, and diagnostics. It can be used to inspect and extend this Godot project after the folder is downloaded to a computer with Godot installed.

1. Download/install Funplay from https://funplay.top/ (check its current platform support and release notes).
2. Install Godot 4 and import `Godot_Project/project.godot`.
3. In Funplay, create/import a local project and select the Godot workflow.
4. Complete its Godot bridge/MCP onboarding and configure an AI provider you have access to.
5. Ask the agent to inspect the current project before making changes; review diffs and run the project after each task.

Funplay runs locally and requires installation and user-side setup. A GitHub repository connection alone does not install or run the Funplay desktop application or control a local Godot editor.
