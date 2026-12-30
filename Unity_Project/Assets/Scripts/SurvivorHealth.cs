using UnityEngine;
public sealed class SurvivorHealth : MonoBehaviour, IDamageable {
 [SerializeField] float maxHealth=100f; public float Current {get; private set;} public float Max=>maxHealth;
 void Awake()=>Current=maxHealth;
 public void TakeDamage(float amount){ if(amount<=0||Current<=0)return; Current=Mathf.Max(0,Current-amount); if(Current<=0) SendMessage("OnPlayerDeath",SendMessageOptions.DontRequireReceiver); }
 public void Heal(float amount)=>Current=Mathf.Min(maxHealth,Current+Mathf.Max(0,amount));
}