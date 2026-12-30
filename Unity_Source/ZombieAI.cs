using UnityEngine; using UnityEngine.AI;
[RequireComponent(typeof(NavMeshAgent))]
public sealed class ZombieAI : MonoBehaviour, IDamageable {
 [SerializeField] float health=100,attackDamage=12,attackRange=1.7f,attackCooldown=1.2f; NavMeshAgent agent; Transform target; float nextAttack;
 void Awake(){agent=GetComponent<NavMeshAgent>();var p=GameObject.FindGameObjectWithTag("Player");if(p)target=p.transform;}
 void Update(){if(!target)return;float d=Vector3.Distance(transform.position,target.position);if(d>attackRange)agent.SetDestination(target.position);else if(Time.time>=nextAttack){var h=target.GetComponentInParent<SurvivorHealth>();if(h)h.TakeDamage(attackDamage);nextAttack=Time.time+attackCooldown;}}
 public void TakeDamage(float amount){health-=Mathf.Max(0,amount);if(health<=0)Destroy(gameObject);}
}