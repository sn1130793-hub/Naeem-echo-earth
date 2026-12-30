using UnityEngine;
[RequireComponent(typeof(Collider))]
public sealed class LootPickup : MonoBehaviour {
 [SerializeField] string itemId="scrap"; [SerializeField] int amount=1;
 void Reset(){GetComponent<Collider>().isTrigger=true;}
 void OnTriggerEnter(Collider other){var inv=other.GetComponentInParent<InventorySystem>();if(inv&&inv.Add(itemId,amount))Destroy(gameObject);}
}