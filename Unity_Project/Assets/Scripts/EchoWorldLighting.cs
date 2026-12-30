using UnityEngine;

namespace EchoEarth.Rendering
{
    /// <summary>
    /// Scene-level lighting bootstrap. Assign a licensed HDRI skybox material and
    /// a Reflection Probe in the Inspector. For production volumetrics and planar
    /// reflections, add URP-compatible renderer features in the Unity project.
    /// </summary>
    [DisallowMultipleComponent]
    public sealed class EchoWorldLighting : MonoBehaviour
    {
        [Header("Environment")]
        [SerializeField] private Material hdrSkybox;
        [SerializeField] private Color ambientTint = new Color(0.42f, 0.48f, 0.58f);
        [SerializeField, Range(0f, 2f)] private float ambientIntensity = 0.8f;
        [SerializeField] private bool enableFog = true;
        [SerializeField] private Color fogColor = new Color(0.48f, 0.53f, 0.58f);
        [SerializeField, Min(0f)] private float fogStart = 35f;
        [SerializeField, Min(1f)] private float fogEnd = 220f;

        [Header("Sun")]
        [SerializeField] private Light sun;
        [SerializeField] private bool softShadows = true;
        [SerializeField, Range(0f, 2f)] private float shadowStrength = 0.82f;
        [SerializeField, Min(0f)] private float shadowDistance = 150f;

        [Header("Reflections")]
        [SerializeField] private ReflectionProbe environmentProbe;
        [SerializeField] private bool refreshProbeOnStart = true;

        private void Awake()
        {
            if (hdrSkybox != null) RenderSettings.skybox = hdrSkybox;
            RenderSettings.ambientMode = UnityEngine.Rendering.AmbientMode.Skybox;
            RenderSettings.ambientLight = ambientTint;
            RenderSettings.ambientIntensity = ambientIntensity;

            RenderSettings.fog = enableFog;
            RenderSettings.fogMode = FogMode.Linear;
            RenderSettings.fogColor = fogColor;
            RenderSettings.fogStartDistance = fogStart;
            RenderSettings.fogEndDistance = Mathf.Max(fogStart + 1f, fogEnd);

            QualitySettings.shadows = ShadowQuality.All;
            QualitySettings.shadowDistance = shadowDistance;
            QualitySettings.shadowResolution = ShadowResolution.VeryHigh;
            QualitySettings.shadowCascades = 4;

            if (sun != null)
            {
                sun.shadows = softShadows ? LightShadows.Soft : LightShadows.Hard;
                sun.shadowStrength = shadowStrength;
                sun.shadowBias = 0.05f;
                sun.shadowNormalBias = 0.35f;
            }

            if (environmentProbe != null)
            {
                environmentProbe.mode = ReflectionProbeMode.Realtime;
                environmentProbe.refreshMode = ReflectionProbeRefreshMode.ViaScripting;
            }
        }

        private void Start()
        {
            if (refreshProbeOnStart && environmentProbe != null)
                environmentProbe.RenderProbe();
        }
    }
}