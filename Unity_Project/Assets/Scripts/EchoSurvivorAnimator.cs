using UnityEngine;
[RequireComponent(typeof(Animator))]
public sealed class EchoSurvivorAnimator : MonoBehaviour {
 [SerializeField] Animator animator; [SerializeField] CharacterController controller;
 static readonly int Speed=Animator.StringToHash("Speed"),Grounded=Animator.StringToHash("Grounded");
 void Reset(){animator=GetComponent<Animator>();controller=GetComponentInParent<CharacterController>();}
 void Update(){if(!animator)return;animator.SetFloat(Speed,controller?controller.velocity.magnitude:0,.12f,Time.deltaTime);animator.SetBool(Grounded,!controller||controller.isGrounded);}
}