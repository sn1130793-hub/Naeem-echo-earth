using UnityEngine;
[RequireComponent(typeof(CharacterController))]
public sealed class SurvivorMotor : MonoBehaviour {
 [SerializeField] InputRouter input; [SerializeField] Transform cameraPivot; [SerializeField] float walkSpeed=3.8f,sprintSpeed=6.2f,gravity=-22f,turnRate=14f;
 CharacterController controller; float vertical;
 void Awake()=>controller=GetComponent<CharacterController>();
 void Update(){var s=input?input.Current:default; Vector3 forward=cameraPivot?Vector3.ProjectOnPlane(cameraPivot.forward,Vector3.up).normalized:transform.forward; Vector3 right=cameraPivot?Vector3.ProjectOnPlane(cameraPivot.right,Vector3.up).normalized:transform.right; Vector3 move=forward*s.Move.y+right*s.Move.x; if(move.sqrMagnitude>1)move.Normalize(); float speed=s.Sprint?sprintSpeed:walkSpeed; if(move.sqrMagnitude>.01f)transform.rotation=Quaternion.Slerp(transform.rotation,Quaternion.LookRotation(move),turnRate*Time.deltaTime); if(controller.isGrounded&&vertical<0)vertical=-2f; vertical+=gravity*Time.deltaTime; controller.Move((move*speed+Vector3.up*vertical)*Time.deltaTime);}
}