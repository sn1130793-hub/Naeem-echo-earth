using UnityEngine;
using UnityEngine.Events;

namespace EchoEarth
{
    public sealed class EchoGameManager : MonoBehaviour
    {
        public static EchoGameManager Instance { get; private set; }
        [Header("Survival")]
        [SerializeField, Min(1)] private int maxHealth = 100;
        [SerializeField, Min(0)] private int startingScrap = 0;
        [SerializeField] private UnityEvent onPlayerDeath;
        [SerializeField] private UnityEvent<int> onHealthChanged;
        [SerializeField] private UnityEvent<int> onScrapChanged;
        public int Health { get; private set; }
        public int Scrap { get; private set; }
        public int Wave { get; private set; } = 1;
        public bool IsDead => Health <= 0;
        private void Awake()
        {
            if (Instance != null && Instance != this) { Destroy(gameObject); return; }
            Instance = this; Health = maxHealth; Scrap = startingScrap;
        }
        public void DamagePlayer(int amount)
        {
            if (IsDead || amount <= 0) return;
            Health = Mathf.Max(0, Health - amount);
            onHealthChanged?.Invoke(Health);
            if (IsDead) onPlayerDeath?.Invoke();
        }
        public void HealPlayer(int amount)
        {
            if (IsDead || amount <= 0) return;
            Health = Mathf.Min(maxHealth, Health + amount);
            onHealthChanged?.Invoke(Health);
        }
        public void AddScrap(int amount)
        {
            if (amount <= 0) return;
            Scrap += amount; onScrapChanged?.Invoke(Scrap);
        }
        public bool SpendScrap(int amount)
        {
            if (amount <= 0 || Scrap < amount) return false;
            Scrap -= amount; onScrapChanged?.Invoke(Scrap); return true;
        }
        public void SetWave(int wave) { Wave = Mathf.Max(1, wave); }
        public void RestartRun()
        {
            Health = maxHealth; Scrap = startingScrap; Wave = 1;
            onHealthChanged?.Invoke(Health); onScrapChanged?.Invoke(Scrap);
        }
    }
}