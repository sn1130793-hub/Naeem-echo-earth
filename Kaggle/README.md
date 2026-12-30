# Kaggle GPU workflow

1. Open `ECHO_EARTH_GPU_SETUP.ipynb` in Kaggle.
2. In Notebook Settings, choose **Accelerator: GPU** and restart the session.
3. Run all cells. Confirm `CUDA available: True` and a GPU name appears.
4. Download `ECHO_EARTH_PBR_Starter.zip` from the notebook Output panel.
5. Import BaseColor, Roughness, Height and Normal maps into Unity. Set Normal.png to Texture Type = Normal Map.

Kaggle is an offline asset-generation workspace. It does not remotely attach its GPU to the Unity editor or to a player's device. Unity real-time rendering uses the target PC/Android device GPU.
