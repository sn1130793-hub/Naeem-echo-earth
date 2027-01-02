# ECHO EARTH — Kaggle GPU asset pipeline

This notebook is a separate GPU-assisted texture-generation stage. It does not run Godot or make the Kaggle GPU available to the live game.

1. Open `ECHO_EARTH_GPU_SETUP.ipynb` in Kaggle.
2. In Notebook Settings, select **Accelerator: GPU** and restart the session.
3. Run all cells and verify that the output reports `CUDA available: True` plus the actual NVIDIA device name. If it reports `False`, the notebook has fallen back to CPU and GPU acceleration is not confirmed.
4. Download `ECHO_EARTH_PBR_Starter.zip` from the notebook Output panel, or use the optional secure GitHub sync configured through Kaggle Secrets.
5. Import the BaseColor, Roughness, Height and Normal maps into Godot as textures. Assign them to a `StandardMaterial3D` using albedo, roughness, normal and height-related material settings as appropriate.

The current notebook creates a 2048×2048 procedural weathered-concrete starter material. It is not a scanned production texture or a finished character-texture set. The target device GPU handles real-time rendering in the game; Kaggle GPU is used only for offline asset generation.
