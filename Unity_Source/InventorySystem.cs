using System.Collections.Generic; using UnityEngine;
[System.Serializable] public class InventoryStack { public string id; public int count; }
public sealed class InventorySystem : MonoBehaviour {
 [SerializeField] int capacity=24; readonly List<InventoryStack> items=new();
 public IReadOnlyList<InventoryStack> Items=>items;
 public bool Add(string id,int amount=1){if(string.IsNullOrWhiteSpace(id)||amount<=0)return false;var s=items.Find(x=>x.id==id);if(s!=null){s.count+=amount;return true;}if(items.Count>=capacity)return false;items.Add(new InventoryStack{id=id,count=amount});return true;}
 public bool Consume(string id,int amount=1){var s=items.Find(x=>x.id==id);if(s==null||amount<=0||s.count<amount)return false;s.count-=amount;if(s.count==0)items.Remove(s);return true;}
}