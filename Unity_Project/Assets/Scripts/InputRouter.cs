using UnityEngine;
public sealed class InputRouter : MonoBehaviour {
 [SerializeField] PCInputProvider pc; [SerializeField] MobileTouchInputProvider mobile;
 public PlayerInputState Current {get;private set;}
 void Update(){ Current=Application.isMobilePlatform&&mobile?mobile.Read():pc?pc.Read():default; }
}