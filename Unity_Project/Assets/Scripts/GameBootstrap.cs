using UnityEngine;
public sealed class GameBootstrap : MonoBehaviour {
 [SerializeField] GameObject playerPrefab,zombiePrefab; [SerializeField] Transform playerSpawn; [SerializeField] int initialZombies=8;
 void Start(){if(playerPrefab&&!GameObject.FindGameObjectWithTag("Player"))Instantiate(playerPrefab,playerSpawn?playerSpawn.position:Vector3.zero,Quaternion.identity);if(zombiePrefab)for(int i=0;i<initialZombies;i++){Vector2 p=Random.insideUnitCircle.normalized*Random.Range(18,38);Instantiate(zombiePrefab,new Vector3(p.x,0,p.y),Quaternion.identity);}}
}