using System.Collections;
using UnityEngine;
using UnityEngine.Events;

namespace EchoEarth
{
    public sealed class EchoWeapon : MonoBehaviour
    {
        [SerializeField] private Camera aimCamera;
        [SerializeField] private Transform muzzle;
        [SerializeField] private ParticleSystem muzzleFlash;
        [SerializeField] private AudioSource shotAudio;
        [SerializeField] private int magazineSize = 30;
        [SerializeField] private float fireRate = 8f;
        [SerializeField] private float range = 100f;
        [SerializeField] private int damage = 25;
        [SerializeField] private float reloadSeconds = 1.5f;
        [SerializeField] private LayerMask hitMask = ~0;
        [SerializeField] private UnityEvent<int, int> onAmmoChanged;
        public int Ammo { get; private set; }
        public int ReserveAmmo { get; private set; } = 90;
        private float nextShot;
        private bool reloading;
        private void Awake()
        {
            if (aimCamera == null) aimCamera = Camera.main;
            Ammo = magazineSize; NotifyAmmo();
        }
        public void TryFire()
        {
            if (reloading || Time.time < nextShot) return;
            if (Ammo <= 0) { StartCoroutine(ReloadRoutine()); return; }
            nextShot = Time.time + 1f / Mathf.Max(0.1f, fireRate);
            Ammo--; NotifyAmmo();
            if (muzzleFlash != null) muzzleFlash.Play();
            if (shotAudio != null) shotAudio.Play();
            if (aimCamera == null) return;
            Ray ray = aimCamera.ViewportPointToRay(new Vector3(.5f, .5f, 0));
            if (Physics.Raycast(ray, out RaycastHit hit, range, hitMask, QueryTriggerInteraction.Ignore))
            {
                EchoZombieHealth target = hit.collider.GetComponentInParent<EchoZombieHealth>();
                if (target != null) target.TakeDamage(damage);
            }
        }
        public void AddAmmo(int amount) { ReserveAmmo += Mathf.Max(0, amount); }
        public void Reload()
        {
            if (!reloading && Ammo < magazineSize && ReserveAmmo > 0) StartCoroutine(ReloadRoutine());
        }
        private IEnumerator ReloadRoutine()
        {
            reloading = true; yield return new WaitForSeconds(reloadSeconds);
            int needed = magazineSize - Ammo, loaded = Mathf.Min(needed, ReserveAmmo);
            Ammo += loaded; ReserveAmmo -= loaded; reloading = false; NotifyAmmo();
        }
        private void NotifyAmmo() => onAmmoChanged?.Invoke(Ammo, ReserveAmmo);
    }
}