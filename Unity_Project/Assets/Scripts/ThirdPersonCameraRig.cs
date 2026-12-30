using UnityEngine;
public sealed class ThirdPersonCameraRig : MonoBehaviour {
 [SerializeField] Transform target; [SerializeField] Vector3 offset=new Vector3(0,2.2f,-4.2f); [SerializeField] float smooth=12f; [SerializeField] LayerMask obstruction=~0;
 void LateUpdate(){if(!target)return;Vector3 desired=target.TransformPoint(offset);if(Physics.Linecast(target.position+Vector3.up*1.5f,desired,out var hit,obstruction))desired=hit.point+hit.normal*.18f;transform.position=Vector3.Lerp(transform.position,desired,smooth*Time.deltaTime);transform.LookAt(target.position+Vector3.up*1.45f);}
}