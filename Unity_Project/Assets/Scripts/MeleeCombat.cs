using UnityEngine;
public sealed class MeleeCombat : MonoBehaviour {
 [SerializeField] Transform origin; [SerializeField] float range=2.1f,damage=35,cooldown=.55f; [SerializeField] LayerMask hitMask=~0; float next;
 public bool Attack(){if(Time.time<next||!origin)return false;next=Time.time+cooldown;if(Physics.SphereCast(origin.position,.35f,origin.forward,out var hit,range,hitMask)){var d=hit.collider.GetComponentInParent<IDamageable>();if(d!=null)d.TakeDamage(damage);}return true;}
}