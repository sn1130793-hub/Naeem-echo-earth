using UnityEngine;

namespace EchoEarth
{
    public sealed class EchoLootPickup : MonoBehaviour
    {
        public enum LootType { Scrap, Health, Ammo }
        [SerializeField] private LootType type = LootType.Scrap;
        [SerializeField, Min(1)] private int amount = 5;
        [SerializeField] private string playerTag = "Player";
        private void OnTriggerEnter(Collider other)
        {
            if (!other.CompareTag(playerTag)) return;
            switch (type)
            {
                case LootType.Scrap:
                    if (EchoGameManager.Instance != null) EchoGameManager.Instance.AddScrap(amount);
                    break;
                case LootType.Health:
                    if (EchoGameManager.Instance != null) EchoGameManager.Instance.HealPlayer(amount);
                    break;
                case LootType.Ammo:
                    EchoWeapon weapon = other.GetComponentInChildren<EchoWeapon>();
                    if (weapon != null) weapon.AddAmmo(amount);
                    break;
            }
            Destroy(gameObject);
        }
    }
}