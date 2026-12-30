using UnityEngine;

namespace EchoEarth.Rendering
{
    /// <summary>
    /// Runtime quality tiers for the cross-platform game.
    /// Pair these tiers with matching URP Pipeline Assets in Project Settings.
    /// This component does not create render-pipeline assets at runtime.
    /// </summary>
    public sealed class EchoQualitySettings : MonoBehaviour
    {
        public enum Tier { AndroidLow, AndroidMedium, AndroidHigh, PcHigh, PcUltra }

        [SerializeField] private Tier startupTier = Tier.PcHigh;
        [SerializeField] private bool autoDetectPlatform = true;

        private void Awake()
        {
            Apply(autoDetectPlatform ? DetectTier() : startupTier);
        }

        public void Apply(Tier tier)
        {
            bool mobile = tier == Tier.AndroidLow || tier == Tier.AndroidMedium || tier == Tier.AndroidHigh;
            int shadowDistance;
            int lodBias;
            int aa;
            int textureLimit;

            switch (tier)
            {
                case Tier.AndroidLow:
                    shadowDistance = 18; lodBias = 1; aa = 0; textureLimit = 2;
                    QualitySettings.shadows = ShadowQuality.HardOnly;
                    QualitySettings.shadowResolution = ShadowResolution.Low;
                    QualitySettings.realtimeReflectionProbes = false;
                    break;
                case Tier.AndroidMedium:
                    shadowDistance = 32; lodBias = 1; aa = 2; textureLimit = 1;
                    QualitySettings.shadows = ShadowQuality.HardOnly;
                    QualitySettings.shadowResolution = ShadowResolution.Medium;
                    QualitySettings.realtimeReflectionProbes = false;
                    break;
                case Tier.AndroidHigh:
                    shadowDistance = 48; lodBias = 1.4f; aa = 2; textureLimit = 0;
                    QualitySettings.shadows = ShadowQuality.All;
                    QualitySettings.shadowResolution = ShadowResolution.Medium;
                    QualitySettings.realtimeReflectionProbes = false;
                    break;
                case Tier.PcUltra:
                    shadowDistance = 180; lodBias = 2.5f; aa = 4; textureLimit = 0;
                    QualitySettings.shadows = ShadowQuality.All;
                    QualitySettings.shadowResolution = ShadowResolution.VeryHigh;
                    QualitySettings.realtimeReflectionProbes = true;
                    break;
                default:
                    shadowDistance = 100; lodBias = 1.8f; aa = 2; textureLimit = 0;
                    QualitySettings.shadows = ShadowQuality.All;
                    QualitySettings.shadowResolution = ShadowResolution.High;
                    QualitySettings.realtimeReflectionProbes = true;
                    break;
            }

            QualitySettings.shadowDistance = shadowDistance;
            QualitySettings.lodBias = lodBias;
            QualitySettings.antiAliasing = aa;
            QualitySettings.masterTextureLimit = textureLimit;
            QualitySettings.vSyncCount = mobile ? 0 : 1;
            Application.targetFrameRate = mobile ? 60 : -1;
        }

        private static Tier DetectTier()
        {
            if (Application.isMobilePlatform)
                return SystemInfo.graphicsMemorySize >= 6000 ? Tier.AndroidHigh :
                       SystemInfo.graphicsMemorySize >= 3500 ? Tier.AndroidMedium : Tier.AndroidLow;

            return SystemInfo.graphicsMemorySize >= 8000 ? Tier.PcUltra : Tier.PcHigh;
        }
    }
}