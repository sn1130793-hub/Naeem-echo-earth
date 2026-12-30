using System.Collections;
using UnityEngine;
using UnityEngine.Events;

namespace EchoEarth
{
    public sealed class EchoWaveSpawner : MonoBehaviour
    {
        [SerializeField] private EchoZombieHealth zombiePrefab;
        [SerializeField] private Transform[] spawnPoints;
        [SerializeField, Min(1)] private int baseCount = 5;
        [SerializeField, Min(0)] private float spawnDelay = .7f;
        [SerializeField] private float interWaveDelay = 5f;
        [SerializeField] private UnityEvent<int> onWaveStarted;
        private int wave = 1;
        private int alive;
        private bool running;
        private void Start() { StartCoroutine(RunWaves()); }
        private IEnumerator RunWaves()
        {
            while (zombiePrefab != null && spawnPoints != null && spawnPoints.Length > 0)
            {
                running = true; alive = baseCount + (wave - 1) * 3;
                if (EchoGameManager.Instance != null) EchoGameManager.Instance.SetWave(wave);
                onWaveStarted?.Invoke(wave);
                int count = alive;
                for (int i = 0; i < count; i++)
                {
                    Transform point = spawnPoints[Random.Range(0, spawnPoints.Length)];
                    EchoZombieHealth zombie = Instantiate(zombiePrefab, point.position, point.rotation);
                    alive--;
                    EchoZombieHealthCounter counter = zombie.gameObject.AddComponent<EchoZombieHealthCounter>();
                    counter.Initialize(this);
                    yield return new WaitForSeconds(spawnDelay);
                }
                while (FindObjectsOfType<EchoZombieHealth>().Length > 0) yield return new WaitForSeconds(.5f);
                running = false; wave++; yield return new WaitForSeconds(interWaveDelay);
            }
        }
        public void NotifyZombieRemoved() { alive = Mathf.Max(0, alive - 1); }
    }
    public sealed class EchoZombieHealthCounter : MonoBehaviour
    {
        private EchoWaveSpawner owner;
        public void Initialize(EchoWaveSpawner spawner) { owner = spawner; }
        private void OnDestroy() { if (owner != null) owner.NotifyZombieRemoved(); }
    }
}