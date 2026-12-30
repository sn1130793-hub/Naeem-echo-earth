using UnityEngine;
using UnityEngine.UI;

namespace EchoEarth.UI
{
    /// <summary>
    /// Icon-first HUD binder. Assign sprites and UI Images/Sliders in the Inspector.
    /// No visible text labels are required; use tooltips/accessibility descriptions
    /// in the surrounding UI for clarity.
    /// </summary>
    public sealed class IconHudBinder : MonoBehaviour
    {
        [Header("Status bars")]
        [SerializeField] private Slider healthBar;
        [SerializeField] private Slider staminaBar;
        [SerializeField] private Slider hungerBar;
        [SerializeField] private Slider thirstBar;

        [Header("Icon states")]
        [SerializeField] private Image healthIcon;
        [SerializeField] private Sprite healthySprite;
        [SerializeField] private Sprite warningSprite;
        [SerializeField] private Sprite criticalSprite;
        [SerializeField, Range(0f, 1f)] private float warningAt = 0.35f;
        [SerializeField, Range(0f, 1f)] private float criticalAt = 0.15f;

        public void SetHealth(float current, float maximum)
        {
            float value = Normalize(current, maximum);
            SetBar(healthBar, value);
            if (healthIcon != null)
                healthIcon.sprite = value <= criticalAt ? criticalSprite :
                                    value <= warningAt ? warningSprite : healthySprite;
        }

        public void SetStamina(float current, float maximum) =>
            SetBar(staminaBar, Normalize(current, maximum));

        public void SetHunger(float current, float maximum) =>
            SetBar(hungerBar, Normalize(current, maximum));

        public void SetThirst(float current, float maximum) =>
            SetBar(thirstBar, Normalize(current, maximum));

        private static float Normalize(float current, float maximum) =>
            maximum <= 0f ? 0f : Mathf.Clamp01(current / maximum);

        private static void SetBar(Slider bar, float value)
        {
            if (bar != null) bar.SetValueWithoutNotify(value);
        }
    }
}