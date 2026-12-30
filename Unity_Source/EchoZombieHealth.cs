using UnityEngine;
using UnityEngine.Events;

namespace EchoEarth
{
    public sealed class EchoZombieHealth : MonoBehaviour
    {
        [SerializeField] private int maxHealth = 100;
        [SerializeField] private GameObject deathEffect;
        [SerializeField] private UnityEvent onDeath;
        private int health;
        private bool dead;
        private void Awake() { health = maxHealth; }
        public void TakeDamage(int amount)
        {
            if (dead || amount <= 0) return;
            health = Mathf.Max(0, health - amount);
            if (health == 0) Die();
        }
        private void Die()
        {
            if (dead) return; dead = true;
            if (deathEffect != null) Instantiate(deathEffect, transform.position, Quaternion.identity);
            onDeath?.Invoke();
            if (EchoGameManager.Instance != null) EchoGameManager.Instance.AddScrap(Random.Range(1, 4));
            Destroy(gameObject);
        }
    }
}